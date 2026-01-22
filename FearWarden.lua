-- FearWarden: Priority-based Fear Ward management for Priests
-- Requires SuperWoW for buff detection on all units
--
-- Dependencies:
--   Required: SuperWoW (for UnitBuff spell ID detection)
--   Optional: Nampower (for BUFF_ADDED/REMOVED events - precise buff tracking)
--   Optional: UnitXP (for accurate distance/LoS checks)

-- Explicit global declaration for clarity and linting
FearWarden = FearWarden or {}

-------------------------------
--      Local Variables      --
-------------------------------

local ADDON_NAME = "FearWarden"
local VERSION_MAJOR = 1
local VERSION_MINOR = 3
local VERSION_PATCH = 0
local VERSION = VERSION_MAJOR .. "." .. VERSION_MINOR .. "." .. VERSION_PATCH
local CONFIG_VERSION = 2  -- Increment when config structure changes

-- Fear Ward spell info
local FEAR_WARD_NAME = "Fear Ward"
local FEAR_WARD_DURATION = 600  -- 10 minutes in seconds
local FEAR_WARD_RANGE = 30      -- 30 yards

-- Debug test NPCs (detected as fear mobs when debug mode is enabled)
local DEBUG_TEST_NPCS = {
    ["Carla Granger"] = true,           -- Stormwind Cloth Armor Merchant
    ["Thomas Miller"] = true,           -- Stormwind Baker
    ["Innkeeper Allison"] = true,       -- Stormwind Innkeeper
    ["Training Dummy"] = true,          -- Generic training dummy
    ["Apprentice Training Dummy"] = true,  -- Stormwind training dummy
    ["Expert Training Dummy"] = true,      -- Stormwind training dummy
    ["Heroic Training Dummy"] = true,      -- Stormwind training dummy
}

-- Sound files
local ALERT_SOUND = "Sound\\Doodad\\BellTollTribal.wav"

-- Update throttling
local UPDATE_INTERVAL = 0.2
local lastUpdate = 0

-- Mob scan throttling (slower than general update)
local MOB_SCAN_INTERVAL = 2.0
local lastMobScan = 0

-- Aliases for utility functions
local Print = FearWarden_Utils.Print
local Debug = FearWarden_Utils.Debug
local DeepCopy = FearWarden_Utils.DeepCopy
local ClassColors = FearWarden_ClassColors
local StatusColors = FearWarden_StatusColors

-------------------------------
--      Addon Table          --
-------------------------------

-- Initialize addon state (FearWarden declared at top of file)
FearWarden.initialized = false
FearWarden.hasSuperWoW = false
FearWarden.hasNampower = false
FearWarden.hasUnitXP = false

-- Fear mob tracking
FearWarden.fearMobActive = false
FearWarden.activeFearMob = nil
FearWarden.activeFearMobGuid = nil

-- Cast tracking (for duration estimation)
FearWarden.castTimes = {}

-- UI references (set by XML OnLoad handlers)
FearWarden.mainFrame = nil
FearWarden.priorityFrame = nil
FearWarden.optionsFrame = nil
FearWarden.buttons = {}

-- Alert state
FearWarden.hasPlayedSound = false

-- Cache
FearWarden.spellID = nil
FearWarden.fearWardSpellId = 6346  -- Fear Ward spell ID

-------------------------------
--      Default Config       --
-------------------------------

local DefaultConfig = {
    -- Priority List (ordered array)
    priorityList = {},

    -- Frame Position
    position = {
        point = "CENTER",
        relativePoint = "CENTER",
        x = 0,
        y = 0,
    },

    -- UI Options
    scale = 0.85,
    opacity = 1.0,
    showBackdrop = true,
    showHeader = true,
    lockPosition = false,

    -- Behavior Options
    playSound = true,
    flashWarning = true,
    rebuffTime = 120,
    scanForMobs = true,  -- Scan raid targets for fear mobs
    hideOkTargets = false,  -- Hide targets that already have Fear Ward

    -- Debug Options
    testMode = false,
    debugMessages = false,

    -- Rinse Integration
    lastRinseSync = 0,  -- Timestamp of last sync from Rinse
}

-------------------------------
--      Static Popups        --
-------------------------------

StaticPopupDialogs["FEARWARDEN_NO_SUPERWOW"] = {
    text = "|cFF00FF00FearWarden|r requires |cFFFFFF00SuperWoW|r to detect buffs on raid members.\n\nGet SuperWoW from:\nhttps://github.com/balakethelock/SuperWoW",
    button1 = TEXT(OKAY),
    timeout = 0,
    whileDead = 1,
    hideOnEscape = 1,
    showAlert = 1,
}

-------------------------------
--      Core Functions       --
-------------------------------

-- Check if SuperWoW is available
function FearWarden:CheckSuperWoW()
    if SUPERWOW_VERSION then
        self.hasSuperWoW = true
        Debug("SuperWoW detected: v" .. tostring(SUPERWOW_VERSION))
        return true
    elseif SpellInfo then
        -- Old SuperWoW without version
        self.hasSuperWoW = true
        Debug("SuperWoW detected (legacy)")
        return true
    else
        self.hasSuperWoW = false
        return false
    end
end

-- Check if Nampower is available
function FearWarden:CheckNampower()
    if GetNampowerVersion then
        local major, minor, patch = GetNampowerVersion()
        self.hasNampower = true
        Debug("Nampower detected: v" .. major .. "." .. minor .. "." .. patch)
        return true
    elseif QueueSpellByName then
        self.hasNampower = true
        Debug("Nampower detected (legacy)")
        return true
    else
        self.hasNampower = false
        return false
    end
end

-- Check if UnitXP is available
function FearWarden:CheckUnitXP()
    if UnitXP then
        self.hasUnitXP = true
        Debug("UnitXP detected")
        return true
    else
        self.hasUnitXP = false
        return false
    end
end

-- Get distance to unit using UnitXP if available
function FearWarden:GetDistanceToUnit(unit)
    if not unit or not UnitExists(unit) then
        return 100  -- Far/unknown
    end

    if self.hasUnitXP and UnitXP then
        local dist = UnitXP("distanceBetween", "player", unit, "ranged")
        if dist then return dist end
    end

    -- Fallback: use CheckInteractDistance (rough estimate)
    if CheckInteractDistance(unit, 4) then
        return 28  -- Roughly in range
    elseif CheckInteractDistance(unit, 1) then
        return 10  -- Close
    end
    return 100  -- Far/unknown
end

-- Check line of sight to unit using UnitXP if available
function FearWarden:HasLineOfSight(unit)
    if not unit or not UnitExists(unit) then
        return false
    end

    if self.hasUnitXP and UnitXP then
        local inSight = UnitXP("inSight", "player", unit)
        if inSight ~= nil then
            return inSight
        end
    end

    -- Fallback: assume LoS if visible (not perfect but best we can do)
    return UnitIsVisible(unit)
end

-- Nampower buff event handlers for precise Fear Ward tracking
-- NOTE: These events (BUFF_ADDED_SELF, BUFF_ADDED_OTHER, BUFF_REMOVED_SELF, BUFF_REMOVED_OTHER)
-- are Nampower-specific, not standard WoW 1.12 events. They are only registered if Nampower is detected.
-- See: PostInitialize() where these are conditionally registered
function FearWarden:OnBuffAdded(guid, slot, spellId, stacks, auraLevel)
    if not spellId then return end

    -- Check if this is Fear Ward (spell ID 6346)
    if spellId == self.fearWardSpellId then
        local unitName = UnitName(guid)
        if unitName then
            self.castTimes[unitName] = GetTime()
            Debug("Fear Ward applied to " .. unitName .. " (via Nampower event)")
            if self.mainFrame and self.mainFrame:IsVisible() then
                self:UpdateMainDisplay()
            end
        end
    end
end

function FearWarden:OnBuffRemoved(guid, slot, spellId, stacks, auraLevel)
    if not spellId then return end

    -- Check if Fear Ward was removed
    if spellId == self.fearWardSpellId then
        local unitName = UnitName(guid)
        if unitName then
            self.castTimes[unitName] = nil
            Debug("Fear Ward removed from " .. unitName .. " (via Nampower event)")
            if self.mainFrame and self.mainFrame:IsVisible() then
                self:UpdateMainDisplay()
            end
        end
    end
end

-- Convert player name to unit ID
-- Returns: unit ID string (e.g., "raid5", "party2", "player") or nil if not found
-- Note: Returns nil for offline players, players not in group, or unknown names.
--       Callers should handle nil return appropriately.
function FearWarden:NameToUnitID(name)
    if not name then return nil end

    -- Check target first (common case optimization)
    if UnitName("target") == name then
        return "target"
    end

    -- Check player
    if UnitName("player") == name then
        return "player"
    end

    -- Check raid members
    local numRaid = GetNumRaidMembers()
    if numRaid > 0 then
        for i = 1, numRaid do
            if UnitName("raid" .. i) == name then
                return "raid" .. i
            end
        end
    else
        -- Check party members (only when not in raid)
        for i = 1, 4 do
            if UnitName("party" .. i) == name then
                return "party" .. i
            end
        end
    end

    -- Player not found in current group
    return nil
end

-- Check if unit has Fear Ward buff (requires SuperWoW)
function FearWarden:HasFearWard(unit)
    if not self.hasSuperWoW then
        return false, 0
    end

    if not UnitExists(unit) then
        return false, 0
    end

    -- Scan buffs using SuperWoW extended API
    for i = 1, 32 do
        local texture, stacks, spellID = UnitBuff(unit, i)
        if not texture then break end

        if spellID then
            local buffName = SpellInfo(spellID)
            if buffName == FEAR_WARD_NAME then
                -- Calculate time remaining
                local timeLeft = self:GetFearWardTimeLeft(unit)
                return true, timeLeft
            end
        end
    end

    return false, 0
end

-- Get estimated time left on Fear Ward
function FearWarden:GetFearWardTimeLeft(unit)
    local name = UnitName(unit)
    if name and self.castTimes[name] then
        local elapsed = GetTime() - self.castTimes[name]
        return math.max(0, FEAR_WARD_DURATION - elapsed)
    end
    -- Has buff but we don't know when cast - assume half duration (conservative)
    return FEAR_WARD_DURATION / 2
end

-- Record a Fear Ward cast
function FearWarden:RecordFearWardCast(targetName, broadcast)
    if targetName then
        self.castTimes[targetName] = GetTime()
        Debug("Recorded FW cast on " .. targetName)

        -- Broadcast to raid via BigWigs CommonAuras sync if this is our cast
        if broadcast and BigWigs and BigWigs.SendSync then
            BigWigs:SendSync("BWCAFW " .. targetName)
            Debug("Broadcast FW sync for " .. targetName)
        end
    end
end

-- Get status for a priority target
-- Returns: status ("good", "warning", "need"), hasBuff, timeLeft
function FearWarden:GetTargetStatus(unit)
    if not UnitExists(unit) then
        return "need", false, 0
    end

    if UnitIsDeadOrGhost(unit) then
        return "need", false, 0
    end

    local hasBuff, timeLeft = self:HasFearWard(unit)

    if not hasBuff or timeLeft < 30 then
        return "need", hasBuff, timeLeft
    elseif timeLeft <= FearWarden_Config.rebuffTime then
        return "warning", hasBuff, timeLeft
    else
        return "good", hasBuff, timeLeft
    end
end

-- Find the next priority target that needs Fear Ward
function FearWarden:GetNextPriorityTarget()
    if not FearWarden_Config then
        return nil, nil
    end

    local targetList = FearWarden_Config.priorityList

    -- If priority list is empty, use auto tank list
    if table.getn(targetList) == 0 then
        targetList = self:BuildAutoTankList()
    end

    for i, entry in ipairs(targetList) do
        local unit = self:NameToUnitID(entry.name)
        if unit then
            local status, hasBuff, timeLeft = self:GetTargetStatus(unit)

            if status == "need" then
                -- Check if valid target for casting (including range and LoS)
                if UnitExists(unit) and not UnitIsDeadOrGhost(unit) and UnitIsConnected(unit) then
                    local distance = self:GetDistanceToUnit(unit)
                    local inRange = distance <= FEAR_WARD_RANGE
                    local hasLoS = self:HasLineOfSight(unit)

                    if inRange and hasLoS then
                        return unit, entry.name
                    end
                end
            end
        end
    end

    return nil, nil
end

-- Get Fear Ward spell ID from spellbook
function FearWarden:GetFearWardSpellID()
    if self.spellID then return self.spellID end

    local i = 1
    while true do
        local spellName = GetSpellName(i, BOOKTYPE_SPELL)
        if not spellName then break end
        if spellName == FEAR_WARD_NAME then
            self.spellID = i
            return i
        end
        i = i + 1
    end
    return nil
end

-- Cast Fear Ward on the specified unit
-- Returns: success (boolean), error (string or nil)
-- Possible error strings:
--   "no superwow"     - SuperWoW not detected (required for unit targeting)
--   "no spell"        - Fear Ward not found in spellbook (wrong class or not learned)
--   "cooldown"        - Spell is on cooldown
--   "invalid target"  - Unit doesn't exist or is dead
--   "out of range"    - Target is beyond 30 yard range
--   "no line of sight"- No LoS to target (requires UnitXP for accurate detection)
function FearWarden:CastFearWard(unit)
    if not self.hasSuperWoW then
        Print("Cannot cast - SuperWoW required")
        return false, "no superwow"
    end

    -- Check if we have the spell
    local spellID = self:GetFearWardSpellID()
    if not spellID then
        Debug("Fear Ward not found in spellbook")
        return false, "no spell"
    end

    -- Check cooldown first (most common reason to fail)
    local start, duration = GetSpellCooldown(spellID, BOOKTYPE_SPELL)
    if start > 0 and duration > 1.5 then
        local remaining = math.ceil(duration - (GetTime() - start))
        Debug("Fear Ward on cooldown: " .. remaining .. "s remaining")
        return false, "cooldown"
    end

    -- Check if unit is valid
    if not UnitExists(unit) or UnitIsDeadOrGhost(unit) then
        return false, "invalid target"
    end

    -- Check range
    local distance = self:GetDistanceToUnit(unit)
    if distance > FEAR_WARD_RANGE then
        return false, "out of range"
    end

    -- Check line of sight
    if not self:HasLineOfSight(unit) then
        return false, "no line of sight"
    end

    -- Cast using SuperWoW's direct targeting
    local targetName = UnitName(unit)
    CastSpellByName(FEAR_WARD_NAME, unit)

    -- Record the cast
    self:RecordFearWardCast(targetName)

    Debug("Cast Fear Ward on " .. targetName)
    return true, nil
end

-- Cast on next priority target (for keybind)
function FearWarden:CastOnNextPriority()
    local unit, name = self:GetNextPriorityTarget()
    if unit then
        local success, err = self:CastFearWard(unit)
        if not success then
            if err == "cooldown" then
                Print("Fear Ward is on cooldown")
            elseif err == "out of range" then
                Print(name .. " is out of range")
            elseif err == "no line of sight" then
                Print(name .. " is not in line of sight")
            elseif err == "invalid target" then
                Print(name .. " is not a valid target")
            end
        end
    else
        Print("No priority targets need Fear Ward")
    end
end

-------------------------------
--      Priority List        --
-------------------------------

-- Add a player to the priority list
function FearWarden:AddToPriorityList(name, class)
    if not name or name == "" then return false end

    -- Check for duplicates
    for _, entry in ipairs(FearWarden_Config.priorityList) do
        if entry.name == name then
            Print(name .. " is already in the priority list")
            return false
        end
    end

    -- Add to list
    table.insert(FearWarden_Config.priorityList, {
        name = name,
        class = class or "UNKNOWN",
    })

    Print("Added " .. name .. " to priority list")
    self:UpdatePriorityListDisplay()
    self:UpdateMainDisplay()
    return true
end

-- Add current target to priority list
function FearWarden:AddTargetToPriorityList()
    if not UnitExists("target") then
        Print("No target selected")
        return false
    end

    if not UnitIsPlayer("target") then
        Print("Target is not a player")
        return false
    end

    local name = UnitName("target")
    local _, class = UnitClass("target")

    return self:AddToPriorityList(name, class)
end

-- Add all players of a class to priority list
function FearWarden:AddClassToPriorityList(class)
    local numRaid = GetNumRaidMembers()
    local added = 0

    if numRaid > 0 then
        for i = 1, numRaid do
            local unit = "raid" .. i
            local _, unitClass = UnitClass(unit)
            if unitClass == class then
                local name = UnitName(unit)
                if self:AddToPriorityList(name, class) then
                    added = added + 1
                end
            end
        end
    else
        -- Party
        -- Check player
        local _, playerClass = UnitClass("player")
        if playerClass == class then
            if self:AddToPriorityList(UnitName("player"), class) then
                added = added + 1
            end
        end
        -- Check party members
        for i = 1, 4 do
            local unit = "party" .. i
            if UnitExists(unit) then
                local _, unitClass = UnitClass(unit)
                if unitClass == class then
                    local name = UnitName(unit)
                    if self:AddToPriorityList(name, class) then
                        added = added + 1
                    end
                end
            end
        end
    end

    if added == 0 then
        Print("No " .. class .. " players found to add")
    end
end

-- Add all players in a raid group to priority list
function FearWarden:AddGroupToPriorityList(group)
    local numRaid = GetNumRaidMembers()
    local added = 0

    if numRaid > 0 then
        for i = 1, numRaid do
            local _, _, subgroup = GetRaidRosterInfo(i)
            if subgroup == group then
                local unit = "raid" .. i
                local name = UnitName(unit)
                local _, class = UnitClass(unit)
                if self:AddToPriorityList(name, class) then
                    added = added + 1
                end
            end
        end
    end

    if added == 0 then
        Print("No players found in group " .. group)
    end
end

-- Remove a player from priority list by name
function FearWarden:RemoveFromPriorityList(name)
    for i, entry in ipairs(FearWarden_Config.priorityList) do
        if entry.name == name then
            table.remove(FearWarden_Config.priorityList, i)
            Print("Removed " .. name .. " from priority list")
            self:UpdatePriorityListDisplay()
            self:UpdateMainDisplay()
            return true
        end
    end
    Print(name .. " not found in priority list")
    return false
end

-- Remove by index
function FearWarden:RemoveFromPriorityListByIndex(index)
    if FearWarden_Config.priorityList[index] then
        local name = FearWarden_Config.priorityList[index].name
        table.remove(FearWarden_Config.priorityList, index)
        Print("Removed " .. name .. " from priority list")
        self:UpdatePriorityListDisplay()
        self:UpdateMainDisplay()
        return true
    end
    return false
end

-- Clear the entire priority list
function FearWarden:ClearPriorityList()
    FearWarden_Config.priorityList = {}
    Print("Priority list cleared")
    self:UpdatePriorityListDisplay()
    self:UpdateMainDisplay()
end

-------------------------------
--      BigWigs Integration  --
-------------------------------

-- Scan for nearby fear mobs by checking raid/party targets
function FearWarden:ScanForFearMobs()
    -- In debug mode, allow friendly NPCs for testing
    local isDebugMode = FearWarden_Config and FearWarden_Config.debugMessages

    -- Check player's target first
    if UnitExists("target") then
        local isFriendly = UnitIsFriend("player", "target")
        -- Allow friendly targets only in debug mode (for test NPCs)
        if not isFriendly or isDebugMode then
            local targetName = UnitName("target")
            if targetName and self:IsFearMob(targetName) then
                Debug("Found fear mob on player target: " .. targetName)
                return true, targetName
            end
        end
    end

    -- Check raid members' targets
    local numRaid = GetNumRaidMembers()
    if numRaid > 0 then
        for i = 1, numRaid do
            local unit = "raid" .. i .. "target"
            if UnitExists(unit) then
                local isFriendly = UnitIsFriend("player", unit)
                if not isFriendly or isDebugMode then
                    local targetName = UnitName(unit)
                    if targetName and self:IsFearMob(targetName) then
                        Debug("Found fear mob on raid" .. i .. " target: " .. targetName)
                        return true, targetName
                    end
                end
            end
        end
    else
        -- Check party members' targets
        for i = 1, 4 do
            local unit = "party" .. i .. "target"
            if UnitExists(unit) then
                local isFriendly = UnitIsFriend("player", unit)
                if not isFriendly or isDebugMode then
                    local targetName = UnitName(unit)
                    if targetName and self:IsFearMob(targetName) then
                        Debug("Found fear mob on party" .. i .. " target: " .. targetName)
                        return true, targetName
                    end
                end
            end
        end
    end

    return false, nil
end

-- Handle BigWigs sync messages
function FearWarden:OnBigWigsSync(sync, rest, nick)
    -- Safety check for FearSyncs table
    if not FearWarden_FearSyncs then
        return
    end

    -- Check for fear-related syncs
    for pattern, mobName in pairs(FearWarden_FearSyncs) do
        if string.find(sync, pattern) then
            self:OnFearMobActive(mobName)
            return
        end
    end

    -- Track Fear Ward casts from other priests via CommonAuras
    if sync == "BWCAFW" and rest then
        self:RecordFearWardCast(rest)
        self:UpdateMainDisplay()
        Debug("Received FW sync: " .. nick .. " cast on " .. rest)
    end
end

-- Called when a fear mob becomes active
function FearWarden:OnFearMobActive(mobName, guid)
    if not self.fearMobActive then
        Debug("Fear mob active: " .. mobName .. (guid and (" [" .. guid .. "]") or ""))
    end
    self.fearMobActive = true
    self.activeFearMob = mobName
    self.activeFearMobGuid = guid
    self:UpdateVisibility()
end

-- Called when fear mob is no longer active
function FearWarden:OnFearMobInactive()
    if self.fearMobActive then
        Debug("Fear mob inactive: " .. (self.activeFearMob or "unknown"))
    end
    self.fearMobActive = false
    self.activeFearMob = nil
    self.activeFearMobGuid = nil
    self:UpdateVisibility()
end

-------------------------------
--      Proactive Detection  --
-------------------------------

-- Known fear spell names to detect in combat log
local FearSpellNames = {
    ["Panic"] = true,
    ["Fear"] = true,
    ["Bellowing Roar"] = true,
    ["Terrifying Roar"] = true,
    ["Terrifying Screech"] = true,
    ["Psychic Scream"] = true,
    ["Intimidating Shout"] = true,
    ["Intimidating Roar"] = true,
    ["Howl of Terror"] = true,
    ["Dreadful Fright"] = true,
    ["Terrifying Presence"] = true,
    ["Shadowbane Roar"] = true,
}

-- Handle PLAYER_TARGET_CHANGED event - immediate target detection
function FearWarden:OnTargetChanged()
    if not UnitExists("target") then return end

    local targetName = UnitName("target")
    if not targetName then return end

    -- In debug mode, allow friendly NPCs for testing
    local isDebugMode = FearWarden_Config and FearWarden_Config.debugMessages

    -- Skip friendly targets unless in debug mode
    if UnitIsFriend("player", "target") and not isDebugMode then
        return
    end

    -- Check if this is a known fear mob
    if self:IsFearMob(targetName) then
        Debug("Detected fear mob via target change: " .. targetName)
        self:OnFearMobActive(targetName)
    end
end

-- Handle UNIT_MODEL_CHANGED event - proactive mob detection
function FearWarden:OnUnitModelChanged(guid)
    if not guid then return end

    -- Only process mob GUIDs (starts with 0xF) - skip for debug mode to allow NPC testing
    local isDebugMode = FearWarden_Config and FearWarden_Config.debugMessages
    if not isDebugMode then
        if string.sub(guid, 3, 3) ~= "F" then return end
    end

    -- Get mob name
    local mobName = UnitName(guid)
    if not mobName then return end

    -- Check if this is a known fear mob (includes debug test NPCs when debug enabled)
    if self:IsFearMob(mobName) then
        Debug("Detected fear mob via model load: " .. mobName .. " [" .. guid .. "]")
        self:OnFearMobActive(mobName, guid)
    end
end

-- Handle UNIT_CASTEVENT from SuperWoW - detect fear spell casts directly
function FearWarden:OnUnitCastEvent(casterGuid, targetGuid, eventType, spellId, castTime)
    if not spellId or spellId == 0 then return end

    -- Only interested in CAST (successful cast) events
    if eventType ~= "CAST" then return end

    -- Only process mob GUIDs
    if not casterGuid or string.sub(casterGuid, 3, 3) ~= "F" then return end

    -- Check if this spell ID is a known fear spell
    local spellName = SpellInfo and SpellInfo(spellId)
    if spellName and FearSpellNames[spellName] then
        local mobName = UnitName(casterGuid)
        if mobName then
            Debug("Detected fear cast via UNIT_CASTEVENT: " .. mobName .. " cast " .. spellName)
            self:LearnFearMob(mobName, spellName)
            self:OnFearMobActive(mobName, casterGuid)
        end
    end
end

-- Parse combat log for fear spell casts to learn new fear mobs
function FearWarden:OnCombatLogFear(msg)
    if not msg then return end

    for spellName in pairs(FearSpellNames) do
        local mobName = string.match(msg, "^(.+)'s " .. spellName)
        if mobName then
            self:LearnFearMob(mobName, spellName)
            return
        end
    end
end

-- Learn a new fear mob from observed combat
function FearWarden:LearnFearMob(mobName, spellName)
    if not mobName or mobName == "" then return end

    -- Skip if already in our static database
    if FearWarden_FearMobs and FearWarden_FearMobs[mobName] then
        return
    end

    -- Initialize learned mobs table if needed
    if not FearWarden_LearnedMobs then
        FearWarden_LearnedMobs = {}
    end

    -- Skip if already learned
    if FearWarden_LearnedMobs[mobName] then
        return
    end

    -- Learn this mob
    FearWarden_LearnedMobs[mobName] = {
        ability = spellName,
        learnedAt = time(),
        zone = GetRealZoneText(),
    }

    Print("Learned new fear mob: |cFFFFFF00" .. mobName .. "|r (uses " .. spellName .. ")")
    Debug("Added " .. mobName .. " to learned fear mobs")

    -- If this mob is currently loaded, activate
    self:OnFearMobActive(mobName)
end

-- Check if a mob is a known fear mob (static, learned, or debug test NPC)
function FearWarden:IsFearMob(mobName)
    if not mobName then return false end

    if FearWarden_FearMobs and FearWarden_FearMobs[mobName] then
        return true
    end

    if FearWarden_LearnedMobs and FearWarden_LearnedMobs[mobName] then
        return true
    end

    -- Check debug test NPCs when debug mode is enabled
    if FearWarden_Config and FearWarden_Config.debugMessages then
        if DEBUG_TEST_NPCS[mobName] then
            Debug("Debug test NPC detected: " .. mobName)
            return true
        end
    end

    return false
end

-- List all learned fear mobs
function FearWarden:ListLearnedMobs()
    if not FearWarden_LearnedMobs or not next(FearWarden_LearnedMobs) then
        Print("No learned fear mobs.")
        return
    end

    Print("Learned fear mobs:")
    local count = 0
    for mobName, info in pairs(FearWarden_LearnedMobs) do
        count = count + 1
        local zone = info.zone or "unknown zone"
        local ability = info.ability or "unknown ability"
        Print("  " .. count .. ". |cFFFFFF00" .. mobName .. "|r - " .. ability .. " (" .. zone .. ")")
    end
end

-- Forget a learned mob
function FearWarden:ForgetLearnedMob(mobName)
    if not FearWarden_LearnedMobs then
        Print("No learned mobs to forget.")
        return
    end

    if FearWarden_LearnedMobs[mobName] then
        FearWarden_LearnedMobs[mobName] = nil
        Print("Forgot learned mob: " .. mobName)
    else
        Print("Mob not found in learned list: " .. mobName)
    end
end

-- Clear all learned mobs
function FearWarden:ClearLearnedMobs()
    FearWarden_LearnedMobs = {}
    Print("Cleared all learned fear mobs.")
end

-------------------------------
--      Rinse Integration    --
-------------------------------

-- Check if Rinse is available and has a priority list
function FearWarden:CanSyncFromRinse()
    return RINSE_CONFIG and RINSE_CONFIG.PRIO_ARRAY and table.getn(RINSE_CONFIG.PRIO_ARRAY) > 0
end

-- Sync priority list from Rinse
function FearWarden:SyncFromRinse()
    if not self:CanSyncFromRinse() then
        Print("Rinse not found or priority list is empty")
        return false
    end

    -- Copy Rinse's priority list
    FearWarden_Config.priorityList = {}
    for i, entry in ipairs(RINSE_CONFIG.PRIO_ARRAY) do
        table.insert(FearWarden_Config.priorityList, {
            name = entry.name,
            class = entry.class,
        })
    end

    -- Record sync time
    FearWarden_Config.lastRinseSync = time()

    Print("Synced " .. table.getn(FearWarden_Config.priorityList) .. " players from Rinse")
    self:UpdatePriorityListDisplay()
    self:UpdateMainDisplay()
    return true
end

-- Auto-sync from Rinse on login if our list is empty
function FearWarden:AutoSyncFromRinse()
    local timeSinceSync = time() - (FearWarden_Config.lastRinseSync or 0)

    if table.getn(FearWarden_Config.priorityList) == 0 then
        if self:CanSyncFromRinse() then
            Debug("Auto-syncing from Rinse (empty priority list)")
            self:SyncFromRinse()
        end
    elseif timeSinceSync > 3600 then
        if self:CanSyncFromRinse() and table.getn(RINSE_CONFIG.PRIO_ARRAY) > table.getn(FearWarden_Config.priorityList) then
            Debug("Rinse has more entries than FearWarden")
        end
    end
end

-------------------------------
--      UI Functions         --
-------------------------------

-- Update main frame visibility based on state
function FearWarden:UpdateVisibility()
    if not self.mainFrame then return end

    -- Show if test mode OR fear mob is active
    if FearWarden_Config.testMode or self.fearMobActive then
        self.mainFrame:Show()
        self:UpdateMainDisplay()
    else
        self.mainFrame:Hide()
    end
end

-- Build automatic tank list (Warriors, Paladins, Druids)
function FearWarden:BuildAutoTankList()
    local autoList = {}
    local tankClasses = {WARRIOR = true, PALADIN = true, DRUID = true}

    local numRaid = GetNumRaidMembers()
    if numRaid > 0 then
        for i = 1, numRaid do
            local unit = "raid" .. i
            if UnitExists(unit) then
                local _, class = UnitClass(unit)
                if tankClasses[class] then
                    table.insert(autoList, {
                        name = UnitName(unit),
                        class = class,
                    })
                end
            end
        end
    else
        -- Check player
        local _, playerClass = UnitClass("player")
        if tankClasses[playerClass] then
            table.insert(autoList, {
                name = UnitName("player"),
                class = playerClass,
            })
        end
        -- Check party members
        for i = 1, 4 do
            local unit = "party" .. i
            if UnitExists(unit) then
                local _, class = UnitClass(unit)
                if tankClasses[class] then
                    table.insert(autoList, {
                        name = UnitName(unit),
                        class = class,
                    })
                end
            end
        end
    end

    return autoList
end

-- Update the main display with current status
function FearWarden:UpdateMainDisplay()
    if not self.mainFrame or not self.mainFrame:IsVisible() then return end

    local needsFW = false
    local displayList = FearWarden_Config.priorityList

    -- If priority list is empty, use auto tank list
    if table.getn(displayList) == 0 then
        displayList = self:BuildAutoTankList()
    end

    -- Build filtered list if hideOkTargets is enabled
    local filteredList = {}
    if FearWarden_Config.hideOkTargets then
        for _, entry in ipairs(displayList) do
            local unit = self:NameToUnitID(entry.name)
            if unit then
                local status = self:GetTargetStatus(unit)
                if status ~= "good" then
                    table.insert(filteredList, entry)
                end
            else
                -- Include offline/not-in-group players
                table.insert(filteredList, entry)
            end
        end
    else
        filteredList = displayList
    end

    -- Update each button
    for i, button in ipairs(self.buttons) do
        local entry = filteredList[i]

        if entry then
            local unit = self:NameToUnitID(entry.name)
            local status, hasBuff, timeLeft = "need", false, 0
            local distance = nil
            local inRange = false
            local hasLoS = false

            if unit then
                status, hasBuff, timeLeft = self:GetTargetStatus(unit)
                distance = self:GetDistanceToUnit(unit)
                inRange = distance and distance <= FEAR_WARD_RANGE
                hasLoS = self:HasLineOfSight(unit)
            end

            -- Set name with class color
            local classInfo = ClassColors[entry.class] or ClassColors["PRIEST"]
            button.nameText:SetText(i .. ". " .. classInfo.hex .. entry.name .. "|r")

            -- Set status icon and color with distance/LoS info
            local statusText = ""
            local suffix = ""

            -- Add distance and LoS info if we have UnitXP for accurate measurement
            if self.hasUnitXP and unit then
                if distance and distance < 100 then
                    suffix = " |cFF888888" .. math.floor(distance) .. "yd"
                    if not hasLoS then
                        suffix = suffix .. " LoS|r"
                    else
                        suffix = suffix .. "|r"
                    end
                elseif not hasLoS then
                    suffix = " |cFF888888LoS|r"
                end
            end

            if status == "good" then
                statusText = "OK"
                button.statusText:SetText(statusText .. suffix)
                button.statusText:SetTextColor(StatusColors.good.r, StatusColors.good.g, StatusColors.good.b)
                self:StopFlash(button)
            elseif status == "warning" then
                statusText = "LOW"
                button.statusText:SetText(statusText .. suffix)
                button.statusText:SetTextColor(StatusColors.warning.r, StatusColors.warning.g, StatusColors.warning.b)
                self:StopFlash(button)
            else
                statusText = "NEED"
                button.statusText:SetText(statusText .. suffix)
                button.statusText:SetTextColor(StatusColors.need.r, StatusColors.need.g, StatusColors.need.b)
                needsFW = true
                if FearWarden_Config.flashWarning then
                    self:StartFlash(button)
                end
            end

            -- Dim if out of range or no LoS (use accurate checks if UnitXP available)
            if unit then
                if self.hasUnitXP then
                    if inRange and hasLoS then
                        button:SetAlpha(1.0)
                    else
                        button:SetAlpha(0.5)
                    end
                else
                    if UnitIsVisible(unit) then
                        button:SetAlpha(1.0)
                    else
                        button:SetAlpha(0.5)
                    end
                end
            else
                button:SetAlpha(0.5)
            end

            -- Store unit reference for clicking
            button.unit = unit
            button.playerName = entry.name

            button:Show()
        else
            button:Hide()
        end
    end

    -- Play sound if someone needs FW (once per alert cycle)
    if needsFW and not self.hasPlayedSound and FearWarden_Config.playSound then
        PlaySoundFile(ALERT_SOUND)
        self.hasPlayedSound = true
    elseif not needsFW then
        self.hasPlayedSound = false
    end
end

-- Update priority list editor display
function FearWarden:UpdatePriorityListDisplay()
    if not self.priorityFrame or not self.priorityFrame:IsVisible() then return end

    -- Update scroll frame
    local offset = FauxScrollFrame_GetOffset(FearWardenPriorityScrollFrame) or 0
    local maxButtons = 10

    for i = 1, maxButtons do
        local button = getglobal("FearWardenPriorityButton" .. i)
        if button then
            local index = offset + i
            local entry = FearWarden_Config.priorityList[index]

            if entry then
                local classInfo = ClassColors[entry.class] or ClassColors["PRIEST"]
                button.text:SetText(index .. ". " .. classInfo.hex .. entry.name .. "|r")
                button.index = index
                button:Show()
            else
                button:Hide()
            end
        end
    end

    -- Update scroll bar
    FauxScrollFrame_Update(FearWardenPriorityScrollFrame,
        table.getn(FearWarden_Config.priorityList), maxButtons, 16)
end

-- Start flashing a button
function FearWarden:StartFlash(button)
    if not button.flashing then
        button.flashing = true
        button.flashTime = 0
    end
end

-- Stop flashing a button
function FearWarden:StopFlash(button)
    if button.flashing then
        button.flashing = false
        button.nameText:SetAlpha(1)
    end
end

-- Handle flash animation (called from OnUpdate)
function FearWarden:UpdateFlash(button, elapsed)
    if button.flashing then
        button.flashTime = (button.flashTime or 0) + elapsed
        local alpha = 0.5 + 0.5 * math.sin(button.flashTime * 6)
        button.nameText:SetAlpha(alpha)
    end
end

-- Toggle options frame
function FearWarden:ToggleOptionsFrame()
    if self.optionsFrame then
        if self.optionsFrame:IsVisible() then
            self.optionsFrame:Hide()
        else
            self:UpdateOptionsFrame()
            self.optionsFrame:Show()
        end
    end
end

-- Toggle priority list frame
function FearWarden:TogglePriorityFrame()
    if self.priorityFrame then
        if self.priorityFrame:IsVisible() then
            self.priorityFrame:Hide()
        else
            self:UpdatePriorityListDisplay()
            self.priorityFrame:Show()
        end
    end
end

-- Update options frame checkboxes to match config
function FearWarden:UpdateOptionsFrame()
    if not self.optionsFrame then return end

    -- Update checkboxes
    FearWardenOptionsBackdrop:SetChecked(FearWarden_Config.showBackdrop)
    FearWardenOptionsHeader:SetChecked(FearWarden_Config.showHeader)
    FearWardenOptionsLock:SetChecked(FearWarden_Config.lockPosition)
    FearWardenOptionsSound:SetChecked(FearWarden_Config.playSound)
    FearWardenOptionsFlash:SetChecked(FearWarden_Config.flashWarning)
    FearWardenOptionsScanMobs:SetChecked(FearWarden_Config.scanForMobs)
    FearWardenOptionsHideOk:SetChecked(FearWarden_Config.hideOkTargets)
    FearWardenOptionsTestMode:SetChecked(FearWarden_Config.testMode)
    FearWardenOptionsDebug:SetChecked(FearWarden_Config.debugMessages)

    -- Update sliders
    FearWardenOptionsScale:SetValue(FearWarden_Config.scale)
    FearWardenOptionsOpacity:SetValue(FearWarden_Config.opacity or 1.0)
    FearWardenOptionsRebuffTime:SetValue(FearWarden_Config.rebuffTime or 120)
end

-- Apply UI options
function FearWarden:ApplyUIOptions()
    if not self.mainFrame then return end

    local UI = FearWarden_UI

    -- Apply scale
    self.mainFrame:SetScale(FearWarden_Config.scale)

    -- Apply opacity
    self.mainFrame:SetAlpha(FearWarden_Config.opacity or 1.0)

    -- Apply backdrop visibility (using modern styled backdrop)
    if self.mainFrame.backdrop then
        if FearWarden_Config.showBackdrop then
            self.mainFrame.backdrop:Show()
            if self.mainFrame.shadow then
                self.mainFrame.shadow:Show()
            end
        else
            self.mainFrame.backdrop:Hide()
            if self.mainFrame.shadow then
                self.mainFrame.shadow:Hide()
            end
        end
    end

    -- Apply header visibility
    if FearWardenMainHeader then
        if FearWarden_Config.showHeader then
            FearWardenMainHeader:Show()
        else
            FearWardenMainHeader:Hide()
        end
    end

    -- Apply lock - visual feedback on lock state
    self.mainFrame:SetMovable(not FearWarden_Config.lockPosition)
    self.mainFrame:EnableMouse(not FearWarden_Config.lockPosition or FearWarden_Config.showHeader)

    -- Update border color to indicate lock state
    if self.mainFrame.backdrop and UI then
        if FearWarden_Config.lockPosition then
            self.mainFrame.backdrop:SetBackdropBorderColor(UI.border.r, UI.border.g, UI.border.b, 0.5)
        else
            self.mainFrame.backdrop:SetBackdropBorderColor(UI.border.r, UI.border.g, UI.border.b, 1)
        end
    end
end

-- Save frame position
function FearWarden:SavePosition()
    if not self.mainFrame then return end

    local point, relativeTo, relativePoint, x, y = self.mainFrame:GetPoint()
    FearWarden_Config.position = {
        point = point,
        relativePoint = relativePoint,
        x = x,
        y = y,
    }
end

-- Restore frame position
function FearWarden:RestorePosition()
    if not self.mainFrame then return end

    local pos = FearWarden_Config.position
    if pos and pos.point then
        self.mainFrame:ClearAllPoints()
        self.mainFrame:SetPoint(pos.point, UIParent, pos.relativePoint, pos.x, pos.y)
    end
end

-------------------------------
--      Slash Commands       --
-------------------------------

SLASH_FEARWARDEN1 = "/fw"
SLASH_FEARWARDEN2 = "/fearwarden"

SlashCmdList["FEARWARDEN"] = function(msg)
    local cmd, arg = string.match(msg or "", "^(%S*)%s*(.*)$")
    cmd = string.lower(cmd or "")

    if cmd == "" or cmd == "config" or cmd == "options" then
        FearWarden:ToggleOptionsFrame()

    elseif cmd == "priority" or cmd == "list" then
        FearWarden:TogglePriorityFrame()

    elseif cmd == "add" then
        if arg and arg ~= "" then
            FearWarden:AddToPriorityList(arg, "UNKNOWN")
        else
            FearWarden:AddTargetToPriorityList()
        end

    elseif cmd == "remove" and arg ~= "" then
        FearWarden:RemoveFromPriorityList(arg)

    elseif cmd == "clear" then
        FearWarden:ClearPriorityList()

    elseif cmd == "show" then
        if FearWarden.mainFrame then
            FearWarden.mainFrame:Show()
            FearWarden:UpdateMainDisplay()
        end

    elseif cmd == "hide" then
        if FearWarden.mainFrame then
            FearWarden.mainFrame:Hide()
        end

    elseif cmd == "test" then
        FearWarden_Config.testMode = not FearWarden_Config.testMode
        if FearWarden_Config.testMode then
            Print("Test mode |cFF00FF00ENABLED|r - Frame will always show")
        else
            Print("Test mode |cFFFF0000DISABLED|r - Frame shows only when fear mobs active")
        end
        FearWarden:UpdateVisibility()
        FearWarden:UpdateOptionsFrame()

    elseif cmd == "debug" then
        FearWarden_Config.debugMessages = not FearWarden_Config.debugMessages
        Print("Debug messages " .. (FearWarden_Config.debugMessages and "|cFF00FF00ON|r" or "|cFFFF0000OFF|r"))
        FearWarden:UpdateOptionsFrame()

    elseif cmd == "status" then
        Print("Priority List Status:")
        if table.getn(FearWarden_Config.priorityList) == 0 then
            Print("  (empty)")
        else
            for i, entry in ipairs(FearWarden_Config.priorityList) do
                local unit = FearWarden:NameToUnitID(entry.name)
                local status = "offline"
                if unit then
                    local s, hasBuff, timeLeft = FearWarden:GetTargetStatus(unit)
                    if s == "good" then
                        status = "|cFF00FF00OK|r (" .. math.floor(timeLeft) .. "s)"
                    elseif s == "warning" then
                        status = "|cFFFFCC00LOW|r (" .. math.floor(timeLeft) .. "s)"
                    else
                        status = "|cFFFF0000NEED|r"
                    end
                end
                Print("  " .. i .. ". " .. entry.name .. " - " .. status)
            end
        end
        Print("Fear mob active: " .. (FearWarden.fearMobActive and ("|cFF00FF00YES|r (" .. (FearWarden.activeFearMob or "unknown") .. ")") or "|cFFFF0000NO|r"))

    elseif cmd == "sync" or cmd == "rinse" then
        FearWarden:SyncFromRinse()

    elseif cmd == "learned" then
        FearWarden:ListLearnedMobs()

    elseif cmd == "forget" and arg ~= "" then
        FearWarden:ForgetLearnedMob(arg)

    elseif cmd == "clearlearned" then
        FearWarden:ClearLearnedMobs()

    else
        -- Print help
        Print("Commands:")
        Print("  /fw - Toggle options")
        Print("  /fw priority - Edit priority list")
        Print("  /fw add [name] - Add player (or target)")
        Print("  /fw remove <name> - Remove player")
        Print("  /fw clear - Clear list")
        Print("  /fw sync - Sync priority list from Rinse")
        Print("  /fw test - Toggle test mode")
        Print("  /fw debug - Toggle debug messages")
        Print("  /fw status - Show current status")
        Print("  /fw learned - List learned fear mobs")
        Print("  /fw forget <name> - Forget a learned mob")
        Print("  /fw clearlearned - Clear all learned mobs")
        Print("")
        Print("Tip: If priority list is empty, all Warriors/Paladins/Druids are shown automatically")
    end
end

-------------------------------
--      Event Handlers       --
-------------------------------

function FearWarden:OnLoad()
    -- Register events
    this:RegisterEvent("ADDON_LOADED")
    this:RegisterEvent("PLAYER_LOGIN")
    this:RegisterEvent("PLAYER_ENTERING_WORLD")
    this:RegisterEvent("PLAYER_REGEN_ENABLED")
    this:RegisterEvent("RAID_ROSTER_UPDATE")
    this:RegisterEvent("PARTY_MEMBERS_CHANGED")
    this:RegisterEvent("UNIT_AURA")
    this:RegisterEvent("SPELLCAST_STOP")
    this:RegisterEvent("CHAT_MSG_ADDON")
    this:RegisterEvent("SPELLS_CHANGED")
    this:RegisterEvent("LEARNED_SPELL_IN_TAB")
    this:RegisterEvent("UNIT_MODEL_CHANGED")
    this:RegisterEvent("UNIT_CASTEVENT")
    this:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE")
    this:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_PARTY_DAMAGE")
    this:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE")
    this:RegisterEvent("PLAYER_TARGET_CHANGED")
end

function FearWarden:OnEvent(event)
    if event == "ADDON_LOADED" and arg1 == ADDON_NAME then
        self:Initialize()

    elseif event == "PLAYER_LOGIN" then
        self:PostInitialize()

    elseif event == "PLAYER_ENTERING_WORLD" then
        if self.fearMobActive then
            if self.activeFearMobGuid and not UnitExists(self.activeFearMobGuid) then
                self:OnFearMobInactive()
            end
        end

    elseif event == "PLAYER_REGEN_ENABLED" then
        if self.fearMobActive and self.activeFearMobGuid then
            if not UnitExists(self.activeFearMobGuid) or UnitIsDead(self.activeFearMobGuid) then
                self:OnFearMobInactive()
            end
        end

    elseif event == "RAID_ROSTER_UPDATE" or event == "PARTY_MEMBERS_CHANGED" then
        self:UpdateMainDisplay()

    elseif event == "UNIT_AURA" then
        if self.mainFrame and self.mainFrame:IsVisible() then
            self:UpdateMainDisplay()
        end

    elseif event == "CHAT_MSG_ADDON" then
        if arg1 == "BigWigs" then
            self:OnBigWigsSync(arg2, arg3, arg4)
        end

    elseif event == "SPELLS_CHANGED" or event == "LEARNED_SPELL_IN_TAB" then
        self.spellID = nil

    elseif event == "UNIT_MODEL_CHANGED" then
        self:OnUnitModelChanged(arg1)

    elseif event == "UNIT_CASTEVENT" then
        self:OnUnitCastEvent(arg1, arg2, arg3, arg4, arg5)

    elseif event == "CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE" or
           event == "CHAT_MSG_SPELL_CREATURE_VS_PARTY_DAMAGE" or
           event == "CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE" then
        self:OnCombatLogFear(arg1)

    elseif event == "PLAYER_TARGET_CHANGED" then
        self:OnTargetChanged()

    elseif event == "BUFF_ADDED_SELF" or event == "BUFF_ADDED_OTHER" then
        self:OnBuffAdded(arg1, arg2, arg3, arg4, arg5)

    elseif event == "BUFF_REMOVED_SELF" or event == "BUFF_REMOVED_OTHER" then
        self:OnBuffRemoved(arg1, arg2, arg3, arg4, arg5)
    end
end

function FearWarden:OnUpdate(elapsed)
    -- Throttle updates
    lastUpdate = lastUpdate + elapsed
    if lastUpdate < UPDATE_INTERVAL then return end
    lastUpdate = 0

    -- Skip all processing if main frame is hidden (performance optimization)
    local frameVisible = self.mainFrame and self.mainFrame:IsVisible()

    -- Update main display if visible
    if frameVisible then
        self:UpdateMainDisplay()

        -- Update flash animations only when visible
        for _, button in ipairs(self.buttons) do
            if button.flashing then
                self:UpdateFlash(button, UPDATE_INTERVAL)
            end
        end
    end

    -- Periodic fallback scan for fear mobs
    if not FearWarden_Config.testMode and FearWarden_Config.scanForMobs then
        local currentTime = GetTime()
        if (currentTime - lastMobScan) >= MOB_SCAN_INTERVAL then
            lastMobScan = currentTime

            if self.fearMobActive and self.activeFearMobGuid then
                if not UnitExists(self.activeFearMobGuid) or UnitIsDead(self.activeFearMobGuid) then
                    self:OnFearMobInactive()
                end
            end

            if not self.fearMobActive then
                local isActive, mobName = self:ScanForFearMobs()
                if isActive then
                    self:OnFearMobActive(mobName)
                end
            end
        end
    end
end

-- Migrate config from older versions
function FearWarden:MigrateConfig()
    local configVersion = FearWarden_Config.configVersion or 1

    if configVersion < 2 then
        if FearWarden_Config.position and not FearWarden_Config.position.relativePoint then
            FearWarden_Config.position.relativePoint = "CENTER"
        end
        Debug("Migrated config from v1 to v2")
    end

    FearWarden_Config.configVersion = CONFIG_VERSION
end

function FearWarden:Initialize()
    -- Check for SuperWoW (required for buff detection)
    if not self:CheckSuperWoW() then
        StaticPopup_Show("FEARWARDEN_NO_SUPERWOW")
    end

    -- Check for Nampower (optional)
    self:CheckNampower()

    -- Check for UnitXP (optional)
    self:CheckUnitXP()

    -- Initialize saved variables
    if not FearWarden_Config then
        FearWarden_Config = DeepCopy(DefaultConfig)
        FearWarden_Config.configVersion = CONFIG_VERSION
        Debug("Created default config")
    else
        -- Merge in any missing default values
        for k, v in pairs(DefaultConfig) do
            if FearWarden_Config[k] == nil then
                FearWarden_Config[k] = DeepCopy(v)
            end
        end
        self:MigrateConfig()
    end

    self.initialized = true
    Debug("Initialized")
end

function FearWarden:PostInitialize()
    -- Initialize status buttons (main display)
    for i = 1, 6 do
        local button = getglobal("FearWardenStatusButton" .. i)
        if button then
            button.nameText = getglobal(button:GetName() .. "Name")
            button.statusText = getglobal(button:GetName() .. "Status")
            button.flashing = false
            button.flashTime = 0
            table.insert(self.buttons, button)
        end
    end
    Debug("Initialized " .. table.getn(self.buttons) .. " status buttons")

    -- Initialize priority list buttons
    for i = 1, 10 do
        local button = getglobal("FearWardenPriorityButton" .. i)
        if button then
            button.text = getglobal(button:GetName() .. "Text")
        end
    end
    Debug("Initialized priority list buttons")

    -- Register Nampower buff events if available
    if self.hasNampower and self.mainFrame then
        self.mainFrame:RegisterEvent("BUFF_ADDED_SELF")
        self.mainFrame:RegisterEvent("BUFF_ADDED_OTHER")
        self.mainFrame:RegisterEvent("BUFF_REMOVED_SELF")
        self.mainFrame:RegisterEvent("BUFF_REMOVED_OTHER")
        Debug("Registered Nampower buff events")
    end

    -- Apply modern UI styling
    FearWarden_UI.ApplyAllStyles(self)

    -- Apply saved position
    self:RestorePosition()

    -- Apply UI options
    self:ApplyUIOptions()

    -- Auto-sync from Rinse if available
    self:AutoSyncFromRinse()

    -- Initial visibility check
    self:UpdateVisibility()

    -- Print loaded message
    local apiInfo = ""
    if self.hasNampower then apiInfo = apiInfo .. " +Nampower" end
    if self.hasUnitXP then apiInfo = apiInfo .. " +UnitXP" end
    Print("v" .. VERSION .. " loaded." .. apiInfo .. " Type /fw for options.")
end

-------------------------------
--      Keybind Functions    --
-------------------------------

BINDING_HEADER_FEARWARDEN = "FearWarden"
BINDING_NAME_FEARWARDEN_CAST = "Cast Fear Ward on Priority Target"
BINDING_NAME_FEARWARDEN_CONFIG = "Toggle Options"

function FearWarden_CastOnPriority()
    FearWarden:CastOnNextPriority()
end

function FearWarden_ToggleOptions()
    FearWarden:ToggleOptionsFrame()
end
