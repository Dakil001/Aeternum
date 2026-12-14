local _, ns = ...

ns.UI = ns.UI or {}

local FRAME_NAME = "AeternumMainFrame"
local FRAME_WIDTH = 920
local FRAME_HEIGHT = 540
local MIN_FRAME_WIDTH = 780
local MIN_FRAME_HEIGHT = 420
local MAX_FRAME_WIDTH = 1200
local MAX_FRAME_HEIGHT = 1000
local TAB_BAR_MARGIN_X = 18
local TAB_BAR_GAP = 6
local MAX_TAB_BAR_WIDTH = MIN_FRAME_WIDTH - (TAB_BAR_MARGIN_X * 2) - 36
local MAX_TRANSPARENCY = 0.5

local mainFrame
local backdropRegistry = {}
local tabButtons = {}
local moduleFrames = {}
local modulesById = {}
local activeTabId
local statsText
local headerStatsByTab = {}

function ns.UI:GetTransparency()
    local t = type(AeternumDB) == "table" and tonumber(AeternumDB.transparency) or 0
    return math.max(0, math.min(MAX_TRANSPARENCY, t or 0))
end

function ns.UI:GetOpacity()
    return 1 - self:GetTransparency()
end

function ns.UI:RegisterBackdrop(frame, r, g, b)
    if frame and type(frame.SetBackdropColor) == "function" then
        table.insert(backdropRegistry, { frame = frame, r = r, g = g, b = b })
    end
end

function ns.UI:ApplyOpacity()
    local a = self:GetOpacity()
    for _, entry in ipairs(backdropRegistry) do
        entry.frame:SetBackdropColor(entry.r, entry.g, entry.b, a)
    end
    if self.headerBg then
        self.headerBg:SetVertexColor(0.17, 0.15, 0.09, a)
    end
    if self.tabStripBg then
        self.tabStripBg:SetVertexColor(0.16, 0.14, 0.08, a)
    end
end

function ns.UI:SetTransparency(value)
    local t = math.max(0, math.min(MAX_TRANSPARENCY, tonumber(value) or 0))
    if type(AeternumDB) == "table" then
        AeternumDB.transparency = t
    end
    self:ApplyOpacity()
end

function ns.UI:ShowAddonTooltip(owner, chars)
    if not GameTooltip or type(chars) ~= "table" then
        return
    end
    GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
    GameTooltip:ClearLines()
    GameTooltip:AddLine("Aeternum-Addon", 1, 0.85, 0.30)
    local ownName = type(ns.GetOwnName) == "function" and ns:GetOwnName() or ""
    for _, name in ipairs(chars) do
        local version, seenAt = ns.Sync:GetAddonVersion(name)
        local line
        if version then
            line = version
            if name == ownName then
                line = line .. " (du)"
            elseif seenAt and seenAt > 0 and type(date) == "function" then
                line = line .. " (gemeldet " .. date("%d.%m.%Y", seenAt) .. ")"
            end
            if #chars == 1 then
                GameTooltip:AddLine(line, 0.55, 0.85, 0.55)
            else
                GameTooltip:AddDoubleLine(name, line, 0.9, 0.9, 0.9, 0.55, 0.85, 0.55)
            end
        else
            if #chars == 1 then
                GameTooltip:AddLine("Version unbekannt", 0.70, 0.70, 0.70)
            else
                GameTooltip:AddDoubleLine(name, "Version unbekannt", 0.9, 0.9, 0.9, 0.70, 0.70, 0.70)
            end
        end
    end
    GameTooltip:Show()
end

function ns.UI:HideAddonTooltip()
    if GameTooltip then
        GameTooltip:Hide()
    end
end

local function EnsureSpecialFrame()
    if type(UISpecialFrames) ~= "table" then
        return
    end
    for _, name in ipairs(UISpecialFrames) do
        if name == FRAME_NAME then
            return
        end
    end
    table.insert(UISpecialFrames, FRAME_NAME)
end

local function SavePosition()
    if not mainFrame then
        return
    end
    local point, _, relativePoint, x, y = mainFrame:GetPoint()
    if type(AeternumDB) == "table" and point then
        AeternumDB.point = {
            point = point,
            relativePoint = relativePoint or point,
            x = math.floor((x or 0) + 0.5),
            y = math.floor((y or 0) + 0.5),
        }
    end
end

local function ClampSize(width, height)
    width = math.max(MIN_FRAME_WIDTH, math.min(MAX_FRAME_WIDTH, tonumber(width) or FRAME_WIDTH))
    height = math.max(MIN_FRAME_HEIGHT, math.min(MAX_FRAME_HEIGHT, tonumber(height) or FRAME_HEIGHT))
    return math.floor(width + 0.5), math.floor(height + 0.5)
end

local function SaveSize()
    if not mainFrame or type(AeternumDB) ~= "table" then
        return
    end
    local width, height = ClampSize(mainFrame:GetWidth(), mainFrame:GetHeight())
    AeternumDB.size = { w = width, h = height }
end

local function ApplySavedSize()
    if not mainFrame then
        return
    end
    local saved = type(AeternumDB) == "table" and AeternumDB.size or nil
    if type(saved) == "table" then
        mainFrame:SetSize(ClampSize(saved.w, saved.h))
    else
        mainFrame:SetSize(FRAME_WIDTH, FRAME_HEIGHT)
    end
end

local function ApplySavedPosition()
    if not mainFrame then
        return
    end

    mainFrame:ClearAllPoints()
    local saved = type(AeternumDB) == "table" and AeternumDB.point or nil
    if type(saved) == "table" and type(saved.point) == "string" and type(saved.x) == "number" and type(saved.y) == "number" then
        local relPoint = type(saved.relativePoint) == "string" and saved.relativePoint or saved.point
        mainFrame:SetPoint(saved.point, UIParent, relPoint, saved.x, saved.y)
    else
        mainFrame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
    end
end

local function CreateDivider(parent, anchorPoint, x1, y1, anchorPoint2, x2, y2)
    local line = parent:CreateTexture(nil, "ARTWORK")
    line:SetTexture("Interface\\Buttons\\WHITE8x8")
    line:SetVertexColor(0.35, 0.35, 0.40, 0.75)
    line:SetHeight(ns:PixelSize(line))
    line:SetPoint(anchorPoint, parent, anchorPoint, x1, y1)
    line:SetPoint(anchorPoint2, parent, anchorPoint2, x2, y2)
    return line
end

local function StyleTabButton(btn, isActive)
    if isActive then
        btn.bg:SetVertexColor(0.24, 0.20, 0.10, 1)
        btn.topBorder:SetVertexColor(0.95, 0.78, 0.25, 1)
        btn.bottomBorder:SetVertexColor(0.95, 0.78, 0.25, 1)
        btn.leftBorder:SetVertexColor(0.95, 0.78, 0.25, 1)
        btn.rightBorder:SetVertexColor(0.95, 0.78, 0.25, 1)
        btn.label:SetTextColor(1, 0.85, 0.30)
    else
        btn.bg:SetVertexColor(0.12, 0.13, 0.17, 1)
        btn.topBorder:SetVertexColor(0.35, 0.37, 0.42, 1)
        btn.bottomBorder:SetVertexColor(0.35, 0.37, 0.42, 1)
        btn.leftBorder:SetVertexColor(0.35, 0.37, 0.42, 1)
        btn.rightBorder:SetVertexColor(0.35, 0.37, 0.42, 1)
        btn.label:SetTextColor(0.78, 0.78, 0.80)
    end
end

local function CreateTabButton(parent, mod)
    local btn = CreateFrame("Button", nil, parent)
    btn:SetHeight(26)

    btn.bg = btn:CreateTexture(nil, "BACKGROUND")
    btn.bg:SetTexture("Interface\\Buttons\\WHITE8x8")
    btn.bg:SetAllPoints(btn)

    btn.topBorder = btn:CreateTexture(nil, "BORDER")
    btn.topBorder:SetTexture("Interface\\Buttons\\WHITE8x8")
    btn.topBorder:SetHeight(ns:PixelSize(btn.topBorder))
    btn.topBorder:SetPoint("TOPLEFT", btn, "TOPLEFT", 0, 0)
    btn.topBorder:SetPoint("TOPRIGHT", btn, "TOPRIGHT", 0, 0)

    btn.bottomBorder = btn:CreateTexture(nil, "BORDER")
    btn.bottomBorder:SetTexture("Interface\\Buttons\\WHITE8x8")
    btn.bottomBorder:SetHeight(ns:PixelSize(btn.bottomBorder))
    btn.bottomBorder:SetPoint("BOTTOMLEFT", btn, "BOTTOMLEFT", 0, 0)
    btn.bottomBorder:SetPoint("BOTTOMRIGHT", btn, "BOTTOMRIGHT", 0, 0)

    btn.leftBorder = btn:CreateTexture(nil, "BORDER")
    btn.leftBorder:SetTexture("Interface\\Buttons\\WHITE8x8")
    btn.leftBorder:SetWidth(ns:PixelSize(btn.leftBorder))
    btn.leftBorder:SetPoint("TOPLEFT", btn, "TOPLEFT", 0, 0)
    btn.leftBorder:SetPoint("BOTTOMLEFT", btn, "BOTTOMLEFT", 0, 0)

    btn.rightBorder = btn:CreateTexture(nil, "BORDER")
    btn.rightBorder:SetTexture("Interface\\Buttons\\WHITE8x8")
    btn.rightBorder:SetWidth(ns:PixelSize(btn.rightBorder))
    btn.rightBorder:SetPoint("TOPRIGHT", btn, "TOPRIGHT", 0, 0)
    btn.rightBorder:SetPoint("BOTTOMRIGHT", btn, "BOTTOMRIGHT", 0, 0)

    local highlight = btn:CreateTexture(nil, "HIGHLIGHT")
    highlight:SetTexture("Interface\\Buttons\\WHITE8x8")
    highlight:SetVertexColor(1, 1, 1, 0.08)
    highlight:SetAllPoints(btn)

    btn.label = btn:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    btn.label:SetPoint("CENTER", btn, "CENTER", 0, 0)
    btn.label:SetText(mod.title)

    local width = math.max(96, math.floor((btn.label:GetStringWidth() or 60) + 28))
    btn:SetWidth(width)

    btn.moduleId = mod.id
    btn:SetScript("OnClick", function()
        ns.UI:SelectTab(mod.id)
    end)

    StyleTabButton(btn, false)
    return btn
end

function ns.UI:SetHeaderStats(tabId, text)
    if type(tabId) ~= "string" or tabId == "" then
        return
    end
    headerStatsByTab[tabId] = type(text) == "string" and text or ""
    if statsText and activeTabId == tabId then
        statsText:SetText(headerStatsByTab[tabId])
    end
end

function ns.UI:SelectTab(id)
    if not mainFrame or #ns.Modules == 0 then
        return
    end

    local targetMod = modulesById[id] or ns.Modules[1]
    if not targetMod then
        return
    end

    if activeTabId and moduleFrames[activeTabId] then
        moduleFrames[activeTabId]:Hide()
    end

    for _, btn in ipairs(tabButtons) do
        StyleTabButton(btn, btn.moduleId == targetMod.id)
    end

    local targetFrame = moduleFrames[targetMod.id]
    if targetFrame then
        targetFrame:Show()
    end

    activeTabId = targetMod.id
    if type(AeternumDB) == "table" and not targetMod.gear then
        AeternumDB.lastTab = targetMod.id
    end

    if statsText then
        statsText:SetText(headerStatsByTab[targetMod.id] or "")
    end

    if mainFrame:IsShown() and type(targetMod.OnShow) == "function" then
        targetMod.OnShow()
    end
end

function ns.UI:InitMainFrame()
    if mainFrame then
        return mainFrame
    end

    local template = BackdropTemplateMixin and "BackdropTemplate" or nil
    mainFrame = CreateFrame("Frame", FRAME_NAME, UIParent, template)
    mainFrame:SetFrameStrata("DIALOG")
    mainFrame:SetMovable(true)
    mainFrame:SetResizable(true)
    if type(mainFrame.SetResizeBounds) == "function" then
        mainFrame:SetResizeBounds(MIN_FRAME_WIDTH, MIN_FRAME_HEIGHT, MAX_FRAME_WIDTH, MAX_FRAME_HEIGHT)
    else
        if type(mainFrame.SetMinResize) == "function" then
            mainFrame:SetMinResize(MIN_FRAME_WIDTH, MIN_FRAME_HEIGHT)
        end
        if type(mainFrame.SetMaxResize) == "function" then
            mainFrame:SetMaxResize(MAX_FRAME_WIDTH, MAX_FRAME_HEIGHT)
        end
    end
    mainFrame:SetClampedToScreen(true)
    mainFrame:EnableMouse(true)
    mainFrame:Hide()

    if type(mainFrame.SetBackdrop) == "function" then
        mainFrame:SetBackdrop({
            bgFile = "Interface\\Buttons\\WHITE8x8",
            edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
            tile = true,
            tileSize = 32,
            edgeSize = 32,
            insets = { left = 11, right = 12, top = 12, bottom = 11 },
        })
        mainFrame:SetBackdropColor(0.08, 0.09, 0.12, ns.UI:GetOpacity())
        ns.UI:RegisterBackdrop(mainFrame, 0.08, 0.09, 0.12)
    end

    ApplySavedSize()
    ApplySavedPosition()
    EnsureSpecialFrame()

    local header = CreateFrame("Frame", nil, mainFrame)
    header:SetPoint("TOPLEFT", mainFrame, "TOPLEFT", 12, -12)
    header:SetPoint("TOPRIGHT", mainFrame, "TOPRIGHT", -12, -12)
    header:SetHeight(32)
    header:EnableMouse(true)
    header:RegisterForDrag("LeftButton")
    header:SetScript("OnDragStart", function()
        mainFrame:StartMoving()
    end)
    header:SetScript("OnDragStop", function()
        mainFrame:StopMovingOrSizing()
        SavePosition()
        ApplySavedPosition()
    end)

    local headerBg = header:CreateTexture(nil, "BACKGROUND")
    headerBg:SetAllPoints(header)
    headerBg:SetTexture("Interface\\Buttons\\WHITE8x8")
    headerBg:SetVertexColor(0.17, 0.15, 0.09, ns.UI:GetOpacity())
    ns.UI.headerBg = headerBg

    local headerLine = header:CreateTexture(nil, "BORDER")
    headerLine:SetTexture("Interface\\Buttons\\WHITE8x8")
    headerLine:SetVertexColor(1, 0.85, 0.30, 0.55)
    headerLine:SetHeight(ns:PixelSize(headerLine))
    headerLine:SetPoint("BOTTOMLEFT", header, "BOTTOMLEFT", 0, 0)
    headerLine:SetPoint("BOTTOMRIGHT", header, "BOTTOMRIGHT", 0, 0)

    local titleIcon = header:CreateTexture(nil, "ARTWORK")
    titleIcon:SetSize(24, 24)
    titleIcon:SetPoint("LEFT", header, "LEFT", 8, 0)
    titleIcon:SetTexture("Interface\\Icons\\INV_Misc_Book_09")
    titleIcon:SetTexCoord(0.07, 0.93, 0.07, 0.93)

    local titleText = header:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    titleText:SetPoint("LEFT", titleIcon, "RIGHT", 8, 0)
    titleText:SetText("Aeternum – " .. ns.GUILD_NAME)
    titleText:SetTextColor(1, 0.85, 0.30)

    local versionText = header:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    versionText:SetPoint("BOTTOMLEFT", titleText, "BOTTOMRIGHT", 6, 1)
    versionText:SetTextColor(0.75, 0.68, 0.45)
    local ver = ns:GetVersion()
    versionText:SetText(ver ~= "" and ver or "dev")

    statsText = header:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    statsText:SetPoint("RIGHT", header, "RIGHT", -38, 0)
    statsText:SetJustifyH("RIGHT")
    statsText:SetTextColor(0.90, 0.88, 0.80)

    local closeBtn = CreateFrame("Button", nil, mainFrame, "UIPanelCloseButton")
    closeBtn:SetPoint("TOPRIGHT", mainFrame, "TOPRIGHT", -8, -10)
    closeBtn:SetFrameLevel(header:GetFrameLevel() + 5)

    local tabStrip = mainFrame:CreateTexture(nil, "BACKGROUND", nil, 1)
    tabStrip:SetTexture("Interface\\Buttons\\WHITE8x8")
    tabStrip:SetPoint("TOPLEFT", mainFrame, "TOPLEFT", 12, -44)
    tabStrip:SetPoint("TOPRIGHT", mainFrame, "TOPRIGHT", -12, -44)
    tabStrip:SetHeight(36)
    tabStrip:SetVertexColor(0.16, 0.14, 0.08, ns.UI:GetOpacity())
    ns.UI.tabStripBg = tabStrip

    local stripLine = mainFrame:CreateTexture(nil, "BORDER")
    stripLine:SetTexture("Interface\\Buttons\\WHITE8x8")
    stripLine:SetVertexColor(1, 0.85, 0.30, 0.55)
    stripLine:SetHeight(ns:PixelSize(stripLine))
    stripLine:SetPoint("TOPLEFT", tabStrip, "BOTTOMLEFT", 0, 0)
    stripLine:SetPoint("TOPRIGHT", tabStrip, "BOTTOMRIGHT", 0, 0)

    local contentContainer = CreateFrame("Frame", nil, mainFrame)
    contentContainer:SetPoint("TOPLEFT", mainFrame, "TOPLEFT", 16, -88)
    contentContainer:SetPoint("BOTTOMRIGHT", mainFrame, "BOTTOMRIGHT", -16, 36)

    local rawButtonSum = 0
    local gearBtn = nil
    for _, mod in ipairs(ns.Modules) do
        local tabBtn = CreateTabButton(mainFrame, mod)
        if mod.gear then
            gearBtn = tabBtn
            tabBtn.label:Hide()
            tabBtn:SetWidth(28)
            tabBtn.topBorder:Hide()
            tabBtn.bottomBorder:Hide()
            tabBtn.leftBorder:Hide()
            tabBtn.rightBorder:Hide()

            local icon = tabBtn:CreateTexture(nil, "ARTWORK")
            icon:SetSize(18, 18)
            icon:SetPoint("CENTER", tabBtn, "CENTER", 0, 0)
            icon:SetTexture("Interface\\Icons\\INV_Misc_Gear_01")
            icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)

            tabBtn:HookScript("OnEnter", function(self)
                if GameTooltip then
                    GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
                    GameTooltip:SetText("Einstellungen")
                    GameTooltip:Show()
                end
            end)
            tabBtn:HookScript("OnLeave", function()
                if GameTooltip then
                    GameTooltip:Hide()
                end
            end)
        else
            rawButtonSum = rawButtonSum + tabBtn:GetWidth()
            table.insert(tabButtons, tabBtn)
        end

        local child = CreateFrame("Frame", nil, contentContainer)
        child:SetAllPoints(contentContainer)
        child:Hide()

        moduleFrames[mod.id] = child
        modulesById[mod.id] = mod
        mod.Build(child)
    end

    local numTabs = #tabButtons
    if numTabs > 0 then
        local totalGaps = (numTabs - 1) * TAB_BAR_GAP
        local availableForButtons = MAX_TAB_BAR_WIDTH - totalGaps
        if rawButtonSum > availableForButtons and rawButtonSum > 0 then
            local scale = availableForButtons / rawButtonSum
            for _, tabBtn in ipairs(tabButtons) do
                tabBtn:SetWidth(math.max(56, math.floor(tabBtn:GetWidth() * scale)))
            end
        end

        local tabX = TAB_BAR_MARGIN_X
        for _, tabBtn in ipairs(tabButtons) do
            tabBtn:SetPoint("TOPLEFT", mainFrame, "TOPLEFT", tabX, -49)
            tabX = tabX + tabBtn:GetWidth() + TAB_BAR_GAP
        end
    end

    if gearBtn then
        gearBtn:SetPoint("TOPRIGHT", mainFrame, "TOPRIGHT", -TAB_BAR_MARGIN_X, -49)
        table.insert(tabButtons, gearBtn)
    end

    CreateDivider(mainFrame, "BOTTOMLEFT", 16, 34, "BOTTOMRIGHT", -16, 34)

    local footerStatus = mainFrame:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    footerStatus:SetPoint("BOTTOMLEFT", mainFrame, "BOTTOMLEFT", 20, 12)
    footerStatus:SetTextColor(0.72, 0.72, 0.75)
    footerStatus:SetText("Datenstand: " .. ns:GetDataUpdatedAtDisplay())

    local schemaVersion = ns:GetDataSchemaVersion()
    if type(schemaVersion) == "number" and schemaVersion > ns.SUPPORTED_SCHEMA_VERSION then
        local updateWarn = mainFrame:CreateFontString(nil, "ARTWORK", "GameFontNormal")
        updateWarn:SetPoint("BOTTOMRIGHT", mainFrame, "BOTTOMRIGHT", -32, 12)
        updateWarn:SetTextColor(1, 0.25, 0.25)
        updateWarn:SetText("Addon-Update erforderlich")
    end

    local grip = CreateFrame("Button", nil, mainFrame)
    grip:SetSize(16, 16)
    grip:SetPoint("BOTTOMRIGHT", mainFrame, "BOTTOMRIGHT", -6, 6)
    grip:SetFrameLevel(mainFrame:GetFrameLevel() + 10)
    grip:SetNormalTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
    grip:SetPushedTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Down")
    grip:SetHighlightTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight")
    grip:SetScript("OnMouseDown", function(_, button)
        if button == "LeftButton" then
            mainFrame:StartSizing("BOTTOMRIGHT")
        end
    end)
    grip:SetScript("OnMouseUp", function()
        mainFrame:StopMovingOrSizing()
        SaveSize()
        SavePosition()
        ApplySavedSize()
        ApplySavedPosition()
    end)

    mainFrame:SetScript("OnShow", function()
        if statsText and activeTabId then
            statsText:SetText(headerStatsByTab[activeTabId] or "")
        end
        local mod = modulesById[activeTabId] or ns.Modules[1]
        if mod and type(mod.OnShow) == "function" then
            mod.OnShow()
        end
    end)

    local initialTab = type(AeternumDB) == "table" and AeternumDB.lastTab or nil
    if #ns.Modules > 0 then
        self:SelectTab(initialTab)
    end

    return mainFrame
end

function ns.UI:ToggleMainFrame()
    if not mainFrame then
        self:InitMainFrame()
    end
    if not mainFrame then
        return
    end

    if mainFrame:IsShown() then
        mainFrame:Hide()
    else
        mainFrame:Show()
    end
end

function ns.UI:ResetPosition()
    if type(AeternumDB) == "table" then
        AeternumDB.point = nil
        AeternumDB.size = nil
    end
    if mainFrame then
        ApplySavedSize()
        ApplySavedPosition()
    end
end
