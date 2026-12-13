local _, ns = ...

ns.UI = ns.UI or {}

local BUTTON_NAME = "AeternumMinimapButton"
local RADIUS = 80
local DEFAULT_ANGLE = 225

local minimapButton
local isDragging = false

function ns.UI:UpdateMinimapButtonPosition()
    if not minimapButton or not Minimap then
        return
    end

    local angle = (type(AeternumDB) == "table" and type(AeternumDB.minimapAngle) == "number")
        and AeternumDB.minimapAngle
        or DEFAULT_ANGLE

    local rad = math.rad(angle)
    local x = math.cos(rad) * RADIUS
    local y = math.sin(rad) * RADIUS

    minimapButton:ClearAllPoints()
    minimapButton:SetPoint("CENTER", Minimap, "CENTER", x, y)
end

function ns.UI:InitMinimapButton()
    if minimapButton then
        return minimapButton
    end
    if not Minimap then
        return nil
    end

    minimapButton = CreateFrame("Button", BUTTON_NAME, Minimap)
    minimapButton:SetSize(32, 32)
    minimapButton:SetFrameStrata("MEDIUM")
    minimapButton:SetFrameLevel(8)
    minimapButton:EnableMouse(true)
    minimapButton:RegisterForClicks("LeftButtonUp")
    minimapButton:RegisterForDrag("LeftButton")

    local background = minimapButton:CreateTexture(nil, "BACKGROUND")
    background:SetTexture("Interface\\Minimap\\UI-Minimap-Background")
    background:SetSize(20, 20)
    background:SetPoint("CENTER", minimapButton, "CENTER", 0, 0)
    background:SetVertexColor(0, 0, 0, 0.7)

    local icon = minimapButton:CreateTexture(nil, "ARTWORK")
    icon:SetTexture("Interface\\Icons\\INV_Misc_Book_09")
    icon:SetSize(20, 20)
    icon:SetPoint("CENTER", minimapButton, "CENTER", 0, 1)
    icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

    local border = minimapButton:CreateTexture(nil, "OVERLAY")
    border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
    border:SetSize(53, 53)
    border:SetPoint("TOPLEFT", minimapButton, "TOPLEFT", 0, 0)

    minimapButton:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight", "ADD")

    minimapButton:SetScript("OnMouseDown", function()
        icon:SetPoint("CENTER", minimapButton, "CENTER", 1, 0)
    end)

    minimapButton:SetScript("OnMouseUp", function()
        icon:SetPoint("CENTER", minimapButton, "CENTER", 0, 1)
    end)

    minimapButton:SetScript("OnClick", function(_, button)
        if isDragging then
            return
        end
        if button == "LeftButton" and type(ns.UI.ToggleMainFrame) == "function" then
            ns.UI:ToggleMainFrame()
        end
    end)

    minimapButton:SetScript("OnDragStart", function(self)
        isDragging = true
        if GameTooltip then
            GameTooltip:Hide()
        end

        self:SetScript("OnUpdate", function()
            local mx, my = Minimap:GetCenter()
            local cx, cy = GetCursorPosition()
            if not mx or not my or not cx or not cy then
                return
            end

            local scale = Minimap:GetEffectiveScale() or 1
            cx = cx / scale
            cy = cy / scale

            local angle = math.deg(math.atan2(cy - my, cx - mx))
            if angle < 0 then
                angle = angle + 360
            end

            if type(AeternumDB) == "table" then
                AeternumDB.minimapAngle = angle
            end
            ns.UI:UpdateMinimapButtonPosition()
        end)
    end)

    minimapButton:SetScript("OnDragStop", function(self)
        self:SetScript("OnUpdate", nil)
        isDragging = false
        icon:SetPoint("CENTER", minimapButton, "CENTER", 0, 1)
    end)

    minimapButton:SetScript("OnEnter", function(self)
        if isDragging or not GameTooltip then
            return
        end
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        GameTooltip:ClearLines()
        GameTooltip:AddLine("Aeternum", 1, 0.85, 0.30)
        GameTooltip:AddLine("Linksklick: Fenster öffnen/schließen", 1, 1, 1)
        GameTooltip:AddLine("Ziehen: Position am Minimap-Rand ändern", 0.80, 0.80, 0.80)
        GameTooltip:Show()
    end)

    minimapButton:SetScript("OnLeave", function()
        if GameTooltip then
            GameTooltip:Hide()
        end
    end)

    self:UpdateMinimapButtonPosition()
    return minimapButton
end
