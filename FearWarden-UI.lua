-- FearWarden-UI.lua: UI Styling System
-- Inspired by ShaguPlatesX's modern flat design
-- This file must be loaded before FearWarden.lua

-------------------------------
--      UI Color Scheme      --
-------------------------------

FearWarden_UI = {
    -- Primary colors
    accent = {r = 0.2, g = 1.0, b = 0.8},        -- Cyan - primary interactive color
    gold = {r = 1.0, g = 0.82, b = 0.0},         -- Gold - slider thumbs, emphasis

    -- Background colors
    background = {r = 0.05, g = 0.05, b = 0.05, a = 0.92},
    border = {r = 0.3, g = 0.3, b = 0.3, a = 1.0},
    borderHighlight = {r = 0.4, g = 0.4, b = 0.4, a = 1.0},

    -- Text colors
    text = {r = 1.0, g = 1.0, b = 1.0},
    textDim = {r = 0.6, g = 0.6, b = 0.6},

    -- State colors
    hover = {r = 0.2, g = 1.0, b = 0.8, a = 0.15},

    -- Sizes
    borderSize = 1,
    shadowSize = 4,

    -- Font
    font = "Fonts\\FRIZQT__.TTF",
    fontSize = 11,
}

local UI = FearWarden_UI

-------------------------------
--      Backdrop Templates   --
-------------------------------

-- Modern backdrop template (thin borders)
local function GetBackdrop()
    return {
        bgFile = "Interface\\BUTTONS\\WHITE8X8",
        edgeFile = "Interface\\BUTTONS\\WHITE8X8",
        tile = false,
        tileSize = 0,
        edgeSize = UI.borderSize,
        insets = {left = 0, right = 0, top = 0, bottom = 0},
    }
end

-------------------------------
--      Core Styling Funcs   --
-------------------------------

-- Create a modern styled backdrop on a frame
function FearWarden_UI.CreateBackdrop(frame, inset)
    if not frame then return end

    inset = inset or 0

    -- Remove any existing backdrop
    if frame:GetBackdrop() then
        frame:SetBackdrop(nil)
    end

    -- Create backdrop frame if it doesn't exist
    if not frame.backdrop then
        frame.backdrop = CreateFrame("Frame", nil, frame)
        frame.backdrop:SetFrameLevel(math.max(0, frame:GetFrameLevel() - 1))
    end

    -- Position backdrop with optional inset
    frame.backdrop:ClearAllPoints()
    frame.backdrop:SetPoint("TOPLEFT", frame, "TOPLEFT", -UI.borderSize + inset, UI.borderSize - inset)
    frame.backdrop:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", UI.borderSize - inset, -UI.borderSize + inset)

    -- Apply backdrop
    frame.backdrop:SetBackdrop(GetBackdrop())
    frame.backdrop:SetBackdropColor(UI.background.r, UI.background.g, UI.background.b, UI.background.a)
    frame.backdrop:SetBackdropBorderColor(UI.border.r, UI.border.g, UI.border.b, UI.border.a)

    return frame.backdrop
end

-- Create a drop shadow effect
function FearWarden_UI.CreateBackdropShadow(frame)
    if not frame or frame.shadow then return end

    local anchor = frame.backdrop or frame

    frame.shadow = CreateFrame("Frame", nil, anchor)
    frame.shadow:SetFrameStrata("BACKGROUND")
    frame.shadow:SetFrameLevel(0)
    frame.shadow:SetPoint("TOPLEFT", anchor, "TOPLEFT", -UI.shadowSize, UI.shadowSize)
    frame.shadow:SetPoint("BOTTOMRIGHT", anchor, "BOTTOMRIGHT", UI.shadowSize, -UI.shadowSize)

    frame.shadow:SetBackdrop({
        bgFile = "Interface\\BUTTONS\\WHITE8X8",
        edgeFile = "Interface\\BUTTONS\\WHITE8X8",
        tile = false,
        edgeSize = UI.shadowSize,
        insets = {left = UI.shadowSize, right = UI.shadowSize, top = UI.shadowSize, bottom = UI.shadowSize},
    })
    frame.shadow:SetBackdropColor(0, 0, 0, 0.5)
    frame.shadow:SetBackdropBorderColor(0, 0, 0, 0.4)

    return frame.shadow
end

-------------------------------
--      Widget Skinning      --
-------------------------------

-- Skin a checkbox to modern style
function FearWarden_UI.SkinCheckbox(checkbox, size)
    if not checkbox then return end

    size = size or 16

    -- Strip Blizzard textures
    checkbox:SetNormalTexture("")
    checkbox:SetPushedTexture("")
    checkbox:SetHighlightTexture("")

    -- Resize
    checkbox:SetWidth(size)
    checkbox:SetHeight(size)

    -- Create modern backdrop
    FearWarden_UI.CreateBackdrop(checkbox, 2)

    -- Style the check mark
    local check = checkbox:GetCheckedTexture()
    if check then
        check:SetTexture("Interface\\BUTTONS\\UI-CheckBox-Check")
        check:SetVertexColor(UI.accent.r, UI.accent.g, UI.accent.b)
        check:ClearAllPoints()
        check:SetPoint("CENTER", checkbox, "CENTER", 0, 0)
        check:SetWidth(size + 4)
        check:SetHeight(size + 4)
    end

    -- Hover effect
    checkbox:SetScript("OnEnter", function()
        if this.backdrop then
            this.backdrop:SetBackdropBorderColor(UI.accent.r, UI.accent.g, UI.accent.b, 1)
        end
    end)

    checkbox:SetScript("OnLeave", function()
        if this.backdrop then
            this.backdrop:SetBackdropBorderColor(UI.border.r, UI.border.g, UI.border.b, 1)
        end
    end)
end

-- Skin a slider to modern style
function FearWarden_UI.SkinSlider(slider)
    if not slider then return end

    local name = slider:GetName()

    -- Get sub-elements
    local thumb = slider:GetThumbTexture()
    local low = name and getglobal(name .. "Low")
    local high = name and getglobal(name .. "High")
    local text = name and getglobal(name .. "Text")

    -- Strip background texture
    local bg = name and getglobal(name .. "Background")
    if bg then bg:Hide() end

    -- Create modern backdrop for track
    slider:SetBackdrop({
        bgFile = "Interface\\BUTTONS\\WHITE8X8",
        edgeFile = "Interface\\BUTTONS\\WHITE8X8",
        tile = false,
        edgeSize = 1,
        insets = {left = 0, right = 0, top = 0, bottom = 0},
    })
    slider:SetBackdropColor(0.1, 0.1, 0.1, 1)
    slider:SetBackdropBorderColor(UI.border.r, UI.border.g, UI.border.b, 1)

    -- Resize slider track
    slider:SetHeight(8)

    -- Style the thumb with gold color
    if thumb then
        thumb:SetTexture(UI.gold.r, UI.gold.g, UI.gold.b)
        thumb:SetHeight(14)
        thumb:SetWidth(10)
    end

    -- Style the labels
    if low then
        low:SetFont(UI.font, UI.fontSize - 1, "OUTLINE")
        low:SetTextColor(UI.textDim.r, UI.textDim.g, UI.textDim.b)
        low:ClearAllPoints()
        low:SetPoint("TOPLEFT", slider, "BOTTOMLEFT", 2, -2)
    end

    if high then
        high:SetFont(UI.font, UI.fontSize - 1, "OUTLINE")
        high:SetTextColor(UI.textDim.r, UI.textDim.g, UI.textDim.b)
        high:ClearAllPoints()
        high:SetPoint("TOPRIGHT", slider, "BOTTOMRIGHT", -2, -2)
    end

    if text then
        text:SetFont(UI.font, UI.fontSize, "OUTLINE")
        text:SetTextColor(UI.text.r, UI.text.g, UI.text.b)
        text:ClearAllPoints()
        text:SetPoint("BOTTOM", slider, "TOP", 0, 4)
    end

    -- Hover effect
    slider:SetScript("OnEnter", function()
        this:SetBackdropBorderColor(UI.accent.r, UI.accent.g, UI.accent.b, 1)
    end)

    slider:SetScript("OnLeave", function()
        this:SetBackdropBorderColor(UI.border.r, UI.border.g, UI.border.b, 1)
    end)
end

-- Skin a button to modern style
function FearWarden_UI.SkinButton(button, useAccentColor)
    if not button then return end

    -- Strip Blizzard textures
    button:SetNormalTexture("")
    button:SetHighlightTexture("")
    button:SetPushedTexture("")
    if button.SetDisabledTexture then
        button:SetDisabledTexture("")
    end

    -- Create modern backdrop
    FearWarden_UI.CreateBackdrop(button, 0)

    -- Store colors for hover
    if useAccentColor then
        button.hoverR, button.hoverG, button.hoverB = UI.accent.r, UI.accent.g, UI.accent.b
    else
        button.hoverR, button.hoverG, button.hoverB = UI.gold.r, UI.gold.g, UI.gold.b
    end

    -- Style text
    local text = button:GetFontString()
    if text then
        text:SetFont(UI.font, UI.fontSize, "OUTLINE")
        text:SetTextColor(UI.text.r, UI.text.g, UI.text.b)
    end

    -- Hover effect (vanilla WoW: save and wrap existing handlers)
    local oldOnEnter = button:GetScript("OnEnter")
    button:SetScript("OnEnter", function()
        if oldOnEnter then oldOnEnter() end
        if this.backdrop then
            this.backdrop:SetBackdropBorderColor(this.hoverR or UI.accent.r, this.hoverG or UI.accent.g, this.hoverB or UI.accent.b, 1)
            this.backdrop:SetBackdropColor(0.1, 0.1, 0.1, 1)
        end
    end)

    local oldOnLeave = button:GetScript("OnLeave")
    button:SetScript("OnLeave", function()
        if oldOnLeave then oldOnLeave() end
        if this.backdrop then
            this.backdrop:SetBackdropBorderColor(UI.border.r, UI.border.g, UI.border.b, 1)
            this.backdrop:SetBackdropColor(UI.background.r, UI.background.g, UI.background.b, UI.background.a)
        end
    end)

    -- Click effect
    local oldOnMouseDown = button:GetScript("OnMouseDown")
    button:SetScript("OnMouseDown", function()
        if oldOnMouseDown then oldOnMouseDown() end
        if this.backdrop then
            this.backdrop:SetBackdropColor(0.15, 0.15, 0.15, 1)
        end
    end)

    local oldOnMouseUp = button:GetScript("OnMouseUp")
    button:SetScript("OnMouseUp", function()
        if oldOnMouseUp then oldOnMouseUp() end
        if this.backdrop then
            this.backdrop:SetBackdropColor(UI.background.r, UI.background.g, UI.background.b, UI.background.a)
        end
    end)
end

-- Skin a close button (X button)
function FearWarden_UI.SkinCloseButton(button)
    if not button then return end

    button:SetNormalTexture("")
    button:SetHighlightTexture("")
    button:SetPushedTexture("")
    button:SetDisabledTexture("")

    -- Resize to be smaller
    button:SetWidth(16)
    button:SetHeight(16)

    -- Create backdrop
    FearWarden_UI.CreateBackdrop(button, 0)

    -- Create X texture
    if not button.icon then
        button.icon = button:CreateTexture(nil, "OVERLAY")
        button.icon:SetTexture("Interface\\BUTTONS\\UI-StopButton")
        button.icon:SetVertexColor(0.8, 0.2, 0.2, 1)
        button.icon:SetPoint("CENTER", 0, 0)
        button.icon:SetWidth(10)
        button.icon:SetHeight(10)
    end

    button:SetScript("OnEnter", function()
        if this.backdrop then
            this.backdrop:SetBackdropBorderColor(1, 0.3, 0.3, 1)
        end
        if this.icon then
            this.icon:SetVertexColor(1, 0.3, 0.3, 1)
        end
    end)

    button:SetScript("OnLeave", function()
        if this.backdrop then
            this.backdrop:SetBackdropBorderColor(UI.border.r, UI.border.g, UI.border.b, 1)
        end
        if this.icon then
            this.icon:SetVertexColor(0.8, 0.2, 0.2, 1)
        end
    end)
end

-------------------------------
--      Title Styling        --
-------------------------------

-- Style the main header title
function FearWarden_UI.StyleTitle(fontString, text, isSubtitle)
    if not fontString then return end

    if isSubtitle then
        fontString:SetFont(UI.font, UI.fontSize, "OUTLINE")
        fontString:SetTextColor(UI.textDim.r, UI.textDim.g, UI.textDim.b)
    else
        fontString:SetFont(UI.font, UI.fontSize + 2, "OUTLINE")
        fontString:SetTextColor(UI.accent.r, UI.accent.g, UI.accent.b)
    end

    if text then
        fontString:SetText(text)
    end
end

-------------------------------
--      Frame Skinning       --
-------------------------------

-- Skin a main frame (options, priority, main display)
function FearWarden_UI.SkinFrame(frame)
    if not frame then return end

    -- Remove existing backdrop and set new one
    frame:SetBackdrop(nil)
    FearWarden_UI.CreateBackdrop(frame, 0)
    FearWarden_UI.CreateBackdropShadow(frame)

    return frame.backdrop
end

-------------------------------
--      Apply All Styling    --
-------------------------------

-- Apply modern UI styling to all FearWarden frames
-- Called from FearWarden:PostInitialize()
function FearWarden_UI.ApplyAllStyles(addon)
    if not addon then return end

    local Debug = FearWarden_Utils.Debug
    Debug("Applying UI styling...")

    -- Style main frame
    if addon.mainFrame then
        FearWarden_UI.SkinFrame(addon.mainFrame)

        -- Style main frame header buttons
        local priorityBtn = FearWardenMainPriorityBtn
        local optionsBtn = FearWardenMainOptionsBtn
        local closeBtn = FearWardenMainCloseBtn

        if priorityBtn then
            FearWarden_UI.CreateBackdrop(priorityBtn, 2)
            priorityBtn:SetScript("OnEnter", function()
                if this.backdrop then
                    this.backdrop:SetBackdropBorderColor(UI.accent.r, UI.accent.g, UI.accent.b, 1)
                end
                GameTooltip:SetOwner(this, "ANCHOR_TOPRIGHT", 0, 0)
                GameTooltip:SetText("Priority List")
                GameTooltip:Show()
            end)
            priorityBtn:SetScript("OnLeave", function()
                if this.backdrop then
                    this.backdrop:SetBackdropBorderColor(UI.border.r, UI.border.g, UI.border.b, 1)
                end
                GameTooltip:Hide()
            end)
        end

        if optionsBtn then
            FearWarden_UI.CreateBackdrop(optionsBtn, 2)
            optionsBtn:SetScript("OnEnter", function()
                if this.backdrop then
                    this.backdrop:SetBackdropBorderColor(UI.accent.r, UI.accent.g, UI.accent.b, 1)
                end
                GameTooltip:SetOwner(this, "ANCHOR_TOPRIGHT", 0, 0)
                GameTooltip:SetText("Options")
                GameTooltip:Show()
            end)
            optionsBtn:SetScript("OnLeave", function()
                if this.backdrop then
                    this.backdrop:SetBackdropBorderColor(UI.border.r, UI.border.g, UI.border.b, 1)
                end
                GameTooltip:Hide()
            end)
        end

        if closeBtn then
            FearWarden_UI.SkinCloseButton(closeBtn)
        end

        -- Style header title
        local title = FearWardenMainTitle
        if title then
            FearWarden_UI.StyleTitle(title, "|cFF33FFCCFear|r|cFFFFFFFFWarden|r")
        end
    end

    -- Style status buttons (main display)
    for i, button in ipairs(addon.buttons) do
        FearWarden_UI.CreateBackdrop(button, 0)
        if button.backdrop then
            button.backdrop:SetBackdropColor(0, 0, 0, 0.4)
        end

        -- Style the text
        if button.nameText then
            button.nameText:SetFont(UI.font, UI.fontSize, "OUTLINE")
        end
        if button.statusText then
            button.statusText:SetFont(UI.font, UI.fontSize, "OUTLINE")
        end

        -- Add hover effect
        button:SetScript("OnEnter", function()
            if this.backdrop then
                this.backdrop:SetBackdropBorderColor(UI.accent.r, UI.accent.g, UI.accent.b, 1)
                this.backdrop:SetBackdropColor(0.1, 0.1, 0.1, 0.6)
            end
            if this.playerName then
                GameTooltip:SetOwner(this, "ANCHOR_RIGHT")
                GameTooltip:SetText(this.playerName)
                if this.unit then
                    local status, hasBuff, timeLeft = FearWarden:GetTargetStatus(this.unit)
                    if hasBuff then
                        GameTooltip:AddLine("Fear Ward: " .. math.floor(timeLeft) .. "s remaining", 0.2, 1, 0.2)
                    else
                        GameTooltip:AddLine("Fear Ward: NONE", 1, 0.2, 0.2)
                    end
                else
                    GameTooltip:AddLine("Not in group", 0.5, 0.5, 0.5)
                end
                GameTooltip:AddLine("Click to cast Fear Ward", 0.7, 0.7, 0.7)
                GameTooltip:Show()
            end
        end)

        button:SetScript("OnLeave", function()
            if this.backdrop then
                this.backdrop:SetBackdropBorderColor(UI.border.r, UI.border.g, UI.border.b, 1)
                this.backdrop:SetBackdropColor(0, 0, 0, 0.4)
            end
            GameTooltip:Hide()
        end)
    end

    -- Style priority frame
    if addon.priorityFrame then
        FearWarden_UI.SkinFrame(addon.priorityFrame)

        -- Find and style close button (may be unnamed UIPanelCloseButton)
        for _, child in ipairs({addon.priorityFrame:GetChildren()}) do
            if child:GetObjectType() == "Button" then
                local name = child:GetName()
                -- Check for named close button or detect by position (top-right corner)
                if (name and string.find(name, "Close")) then
                    FearWarden_UI.SkinCloseButton(child)
                else
                    -- Check if it's a close button by its position (top-right)
                    local _, _, _, xOfs, yOfs = child:GetPoint()
                    if xOfs and yOfs and xOfs < 0 and yOfs < 0 then
                        local w, h = child:GetWidth(), child:GetHeight()
                        if w and h and w <= 32 and h <= 32 then
                            FearWarden_UI.SkinCloseButton(child)
                        end
                    end
                end
            end
        end

        -- Style priority list title
        for _, region in ipairs({addon.priorityFrame:GetRegions()}) do
            if region:GetObjectType() == "FontString" then
                local text = region:GetText()
                if text and string.find(text, "Priority") then
                    FearWarden_UI.StyleTitle(region, "|cFF33FFCCPriority|r |cFFFFFFFFList|r")
                end
            end
        end

        -- Style add buttons
        FearWarden_UI.SkinButton(FearWardenPriorityAddTarget, true)
        FearWarden_UI.SkinButton(FearWardenPriorityAddGroup, true)
        FearWarden_UI.SkinButton(FearWardenPriorityAddClass, true)
        FearWarden_UI.SkinButton(FearWardenPriorityClear, false)  -- Use gold for Clear button

        -- Style priority list buttons
        for i = 1, 10 do
            local button = getglobal("FearWardenPriorityButton" .. i)
            if button then
                FearWarden_UI.CreateBackdrop(button, 0)
                if button.backdrop then
                    button.backdrop:SetBackdropColor(0, 0, 0, 0.3)
                end

                -- Style text
                if button.text then
                    button.text:SetFont(UI.font, UI.fontSize, "OUTLINE")
                end

                -- Hover effect
                button:SetScript("OnEnter", function()
                    if this.backdrop then
                        this.backdrop:SetBackdropBorderColor(1, 0.3, 0.3, 1)
                        this.backdrop:SetBackdropColor(0.15, 0.05, 0.05, 0.5)
                    end
                    GameTooltip:SetOwner(this, "ANCHOR_RIGHT")
                    GameTooltip:SetText("Click to remove")
                    GameTooltip:Show()
                end)

                button:SetScript("OnLeave", function()
                    if this.backdrop then
                        this.backdrop:SetBackdropBorderColor(UI.border.r, UI.border.g, UI.border.b, 1)
                        this.backdrop:SetBackdropColor(0, 0, 0, 0.3)
                    end
                    GameTooltip:Hide()
                end)
            end
        end
    end

    -- Style options frame
    if addon.optionsFrame then
        FearWarden_UI.SkinFrame(addon.optionsFrame)

        -- Find and style close button (may be unnamed UIPanelCloseButton)
        for _, child in ipairs({addon.optionsFrame:GetChildren()}) do
            if child:GetObjectType() == "Button" then
                local name = child:GetName()
                -- Check for named close button or detect by position (top-right corner)
                if (name and string.find(name, "Close")) then
                    FearWarden_UI.SkinCloseButton(child)
                else
                    -- Check if it's a close button by its position (top-right)
                    local _, _, _, xOfs, yOfs = child:GetPoint()
                    if xOfs and yOfs and xOfs < 0 and yOfs < 0 then
                        local w, h = child:GetWidth(), child:GetHeight()
                        if w and h and w <= 32 and h <= 32 then
                            FearWarden_UI.SkinCloseButton(child)
                        end
                    end
                end
            end
        end

        -- Style options title
        for _, region in ipairs({addon.optionsFrame:GetRegions()}) do
            if region:GetObjectType() == "FontString" then
                local text = region:GetText()
                if text and string.find(text, "Options") then
                    FearWarden_UI.StyleTitle(region, "|cFF33FFCCFear|r|cFFFFFFFFWarden|r Options")
                end
            end
        end

        -- Style sliders
        FearWarden_UI.SkinSlider(FearWardenOptionsScale)
        FearWarden_UI.SkinSlider(FearWardenOptionsOpacity)
        FearWarden_UI.SkinSlider(FearWardenOptionsRebuffTime)

        -- Style checkboxes
        local checkboxes = {
            FearWardenOptionsBackdrop,
            FearWardenOptionsHeader,
            FearWardenOptionsLock,
            FearWardenOptionsSound,
            FearWardenOptionsFlash,
            FearWardenOptionsScanMobs,
            FearWardenOptionsHideOk,
            FearWardenOptionsTestMode,
            FearWardenOptionsDebug,
        }

        for _, checkbox in ipairs(checkboxes) do
            if checkbox then
                FearWarden_UI.SkinCheckbox(checkbox, 14)

                -- Style the label text
                local label = getglobal(checkbox:GetName() .. "Text")
                if label then
                    label:SetFont(UI.font, UI.fontSize, "OUTLINE")
                    label:SetTextColor(UI.text.r, UI.text.g, UI.text.b)
                end
            end
        end

        -- Style bottom buttons
        FearWarden_UI.SkinButton(FearWardenOptionsPriorityBtn, true)
        FearWarden_UI.SkinButton(FearWardenOptionsSyncBtn, true)
    end

    Debug("UI styling applied")
end
