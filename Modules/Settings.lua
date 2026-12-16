local _, ns = ...

local SLIDER_NAME = "AeternumTransparencySlider"

local sliderRef
local labelRef
local initializing = false

if type(StaticPopupDialogs) == "table" then
    StaticPopupDialogs["AETERNUM_CONFIRM_RESET_SETTINGS"] = {
        text = "Alle Aeternum-Einstellungen (Filter, Fensterbreite und -position, Transparenz, Minimap-Button) auf Standard zurücksetzen? Gespeicherte Daten bleiben erhalten.",
        button1 = "Ja",
        button2 = "Nein",
        OnAccept = function()
            ns:ResetUISettings()
        end,
        timeout = 0,
        whileDead = true,
        hideOnEscape = true,
        preferredIndex = 3,
    }
end

local function SyncSlider()
    if not sliderRef or not labelRef then
        return
    end
    local current = math.floor(ns.UI:GetTransparency() * 100 + 0.5)
    initializing = true
    sliderRef:SetValue(current)
    labelRef:SetText(string.format("Transparenz des Fensters: %d %%", current))
    initializing = false
end

local function Build(parent)
    local title = parent:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", parent, "TOPLEFT", 8, -8)
    title:SetText("Einstellungen")
    title:SetTextColor(0.72, 0.77, 0.63)

    labelRef = parent:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    labelRef:SetPoint("TOPLEFT", parent, "TOPLEFT", 8, -48)
    labelRef:SetTextColor(0.87, 0.89, 0.83)

    local slider = CreateFrame("Slider", SLIDER_NAME, parent, "OptionsSliderTemplate")
    slider:SetPoint("TOPLEFT", parent, "TOPLEFT", 12, -84)
    slider:SetWidth(280)
    slider:SetMinMaxValues(0, 50)
    slider:SetValueStep(1)
    if type(slider.SetObeyStepOnDrag) == "function" then
        slider:SetObeyStepOnDrag(true)
    end
    sliderRef = slider

    local low = _G[SLIDER_NAME .. "Low"]
    local high = _G[SLIDER_NAME .. "High"]
    local text = _G[SLIDER_NAME .. "Text"]
    if low then
        low:SetText("0 %")
    end
    if high then
        high:SetText("50 %")
    end
    if text then
        text:SetText("")
    end

    local hint = parent:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    hint:SetPoint("TOPLEFT", parent, "TOPLEFT", 8, -124)
    hint:SetTextColor(0.75, 0.78, 0.70)
    hint:SetText("0 % = undurchsichtig (Standard), höchstens 50 % durchsichtig.")

    slider:SetScript("OnValueChanged", function(_, value)
        local percent = math.floor((tonumber(value) or 0) + 0.5)
        labelRef:SetText(string.format("Transparenz des Fensters: %d %%", percent))
        if not initializing then
            ns.UI:SetTransparency(percent / 100)
        end
    end)

    local resetTitle = parent:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    resetTitle:SetPoint("TOPLEFT", parent, "TOPLEFT", 8, -172)
    resetTitle:SetTextColor(0.87, 0.89, 0.83)
    resetTitle:SetText("Alle Einstellungen zurücksetzen")

    local resetHint = parent:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    resetHint:SetPoint("TOPLEFT", parent, "TOPLEFT", 8, -194)
    resetHint:SetTextColor(0.75, 0.78, 0.70)
    resetHint:SetText("Setzt Filter, Fensterbreite/-höhe, Position, Transparenz und Minimap-Button auf Standard.")

    local resetButton = CreateFrame("Button", "AeternumResetSettingsButton", parent, "UIPanelButtonTemplate")
    resetButton:SetSize(200, 24)
    resetButton:SetPoint("TOPLEFT", parent, "TOPLEFT", 8, -222)
    resetButton:SetText("Auf Standard zurücksetzen")
    resetButton:SetScript("OnClick", function()
        if type(StaticPopup_Show) == "function" then
            StaticPopup_Show("AETERNUM_CONFIRM_RESET_SETTINGS")
        end
    end)

    SyncSlider()
end

ns:RegisterUIReset(function()
    SyncSlider()
end)

local function OnShow()
    SyncSlider()
end

ns:RegisterModule({
    id = "settings",
    title = "Einstellungen",
    order = 100,
    gear = true,
    Build = Build,
    OnShow = OnShow,
})
