-- FearWarden-Utils.lua: Utility functions
-- This file must be loaded before FearWarden.lua

-------------------------------
--      Utility Functions    --
-------------------------------

FearWarden_Utils = {}

-- Print a message to chat with addon prefix
function FearWarden_Utils.Print(msg)
    DEFAULT_CHAT_FRAME:AddMessage("|cFF00FF00FearWarden|r: " .. msg)
end

-- Print a debug message (only if debug mode enabled)
function FearWarden_Utils.Debug(msg)
    if FearWarden_Config and FearWarden_Config.debugMessages then
        DEFAULT_CHAT_FRAME:AddMessage("|cFF888888[FW Debug]|r " .. msg)
    end
end

-- Deep copy a table (recursive)
-- NOTE: Does not preserve metatables. Only use for plain data tables (config, etc.)
function FearWarden_Utils.DeepCopy(orig)
    local copy
    if type(orig) == "table" then
        copy = {}
        for k, v in pairs(orig) do
            copy[k] = FearWarden_Utils.DeepCopy(v)
        end
    else
        copy = orig
    end
    return copy
end

-------------------------------
--      Class Colors         --
-------------------------------

-- WoW 1.12 class colors with pre-computed hex codes
FearWarden_ClassColors = {
    ["WARRIOR"] = {r = 0.78, g = 0.61, b = 0.43, hex = "|cFFC79C6E"},
    ["PALADIN"] = {r = 0.96, g = 0.55, b = 0.73, hex = "|cFFF58CBA"},
    ["DRUID"]   = {r = 1.00, g = 0.49, b = 0.04, hex = "|cFFFF7D0A"},
    ["PRIEST"]  = {r = 1.00, g = 1.00, b = 1.00, hex = "|cFFFFFFFF"},
    ["SHAMAN"]  = {r = 0.00, g = 0.44, b = 0.87, hex = "|cFF0070DE"},
    ["MAGE"]    = {r = 0.41, g = 0.80, b = 0.94, hex = "|cFF69CCF0"},
    ["WARLOCK"] = {r = 0.58, g = 0.51, b = 0.79, hex = "|cFF9482C9"},
    ["HUNTER"]  = {r = 0.67, g = 0.83, b = 0.45, hex = "|cFFABD473"},
    ["ROGUE"]   = {r = 1.00, g = 0.96, b = 0.41, hex = "|cFFFFF569"},
}

-------------------------------
--      Status Colors        --
-------------------------------

-- Status indicator colors for Fear Ward state
FearWarden_StatusColors = {
    good = {r = 0.2, g = 1.0, b = 0.2},     -- Green: has FW with time
    warning = {r = 1.0, g = 0.8, b = 0.0},  -- Yellow: FW expiring soon
    need = {r = 1.0, g = 0.2, b = 0.2},     -- Red: needs FW
}
