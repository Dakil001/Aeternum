local _, ns = ...

ns.UI = ns.UI or {}

local FRAME_NAME = "AeternumMainFrame"
local FRAME_WIDTH = 580
local FRAME_HEIGHT = 440
local TAB_BAR_MARGIN_X = 18
local TAB_BAR_GAP = 6
local MAX_TAB_BAR_WIDTH = FRAME_WIDTH - (TAB_BAR_MARGIN_X * 2)

local mainFrame
local tabButtons = {}
local moduleFrames = {}
local modulesById = {}
local activeTabId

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
    line:SetHeight(1)
    line:SetPoint(anchorPoint, parent, anchorPoint, x1, y1)
    line:SetPoint(anchorPoint2, parent, anchorPoint2, x2, y2)
    return line
end

local function StyleTabButton(btn, isActive)
    if isActive then
        btn.bg:SetVertexColor(0.24, 0.20, 0.10, 0.95)
        btn.topBorder:SetVertexColor(0.95, 0.78, 0.25, 1)
        btn.bottomBorder:SetVertexColor(0.95, 0.78, 0.25, 1)
        btn.leftBorder:SetVertexColor(0.95, 0.78, 0.25, 1)
        btn.rightBorder:SetVertexColor(0.95, 0.78, 0.25, 1)
        btn.label:SetTextColor(1, 0.85, 0.30)
    else
        btn.bg:SetVertexColor(0.12, 0.13, 0.17, 0.85)
        btn.topBorder:SetVertexColor(0.35, 0.37, 0.42, 0.8)
        btn.bottomBorder:SetVertexColor(0.35, 0.37, 0.42, 0.8)
        btn.leftBorder:SetVertexColor(0.35, 0.37, 0.42, 0.8)
        btn.rightBorder:SetVertexColor(0.35, 0.37, 0.42, 0.8)
        btn.label:SetTextColor(0.78, 0.78, 0.80)
    end
end

local function CreateTabButton(parent, mod)
    local btn = CreateFrame("Button", nil, parent)
    btn:SetHeight(24)

    btn.bg = btn:CreateTexture(nil, "BACKGROUND")
    btn.bg:SetTexture("Interface\\Buttons\\WHITE8x8")
    btn.bg:SetAllPoints(btn)

    btn.topBorder = btn:CreateTexture(nil, "BORDER")
    btn.topBorder:SetTexture("Interface\\Buttons\\WHITE8x8")
    btn.topBorder:SetHeight(1)
    btn.topBorder:SetPoint("TOPLEFT", btn, "TOPLEFT", 0, 0)
    btn.topBorder:SetPoint("TOPRIGHT", btn, "TOPRIGHT", 0, 0)

    btn.bottomBorder = btn:CreateTexture(nil, "BORDER")
    btn.bottomBorder:SetTexture("Interface\\Buttons\\WHITE8x8")
    btn.bottomBorder:SetHeight(1)
    btn.bottomBorder:SetPoint("BOTTOMLEFT", btn, "BOTTOMLEFT", 0, 0)
    btn.bottomBorder:SetPoint("BOTTOMRIGHT", btn, "BOTTOMRIGHT", 0, 0)

    btn.leftBorder = btn:CreateTexture(nil, "BORDER")
    btn.leftBorder:SetTexture("Interface\\Buttons\\WHITE8x8")
    btn.leftBorder:SetWidth(1)
    btn.leftBorder:SetPoint("TOPLEFT", btn, "TOPLEFT", 0, 0)
    btn.leftBorder:SetPoint("BOTTOMLEFT", btn, "BOTTOMLEFT", 0, 0)

    btn.rightBorder = btn:CreateTexture(nil, "BORDER")
    btn.rightBorder:SetTexture("Interface\\Buttons\\WHITE8x8")
    btn.rightBorder:SetWidth(1)
    btn.rightBorder:SetPoint("TOPRIGHT", btn, "TOPRIGHT", 0, 0)
    btn.rightBorder:SetPoint("BOTTOMRIGHT", btn, "BOTTOMRIGHT", 0, 0)

    local highlight = btn:CreateTexture(nil, "HIGHLIGHT")
    highlight:SetTexture("Interface\\Buttons\\WHITE8x8")
    highlight:SetVertexColor(1, 1, 1, 0.08)
    highlight:SetAllPoints(btn)

    btn.label = btn:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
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
    if type(AeternumDB) == "table" then
        AeternumDB.lastTab = targetMod.id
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
    mainFrame:SetSize(FRAME_WIDTH, FRAME_HEIGHT)
    mainFrame:SetFrameStrata("DIALOG")
    mainFrame:SetMovable(true)
    mainFrame:SetClampedToScreen(true)
    mainFrame:EnableMouse(true)
    mainFrame:RegisterForDrag("LeftButton")
    mainFrame:Hide()

    if type(mainFrame.SetBackdrop) == "function" then
        mainFrame:SetBackdrop({
            bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
            edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
            tile = true,
            tileSize = 32,
            edgeSize = 32,
            insets = { left = 11, right = 12, top = 12, bottom = 11 },
        })
        mainFrame:SetBackdropColor(0.08, 0.09, 0.12, 0.95)
    end

    mainFrame:SetScript("OnDragStart", function(self)
        self:StartMoving()
    end)

    mainFrame:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        local point, _, relativePoint, x, y = self:GetPoint()
        if type(AeternumDB) == "table" and point then
            AeternumDB.point = {
                point = point,
                relativePoint = relativePoint or point,
                x = math.floor((x or 0) + 0.5),
                y = math.floor((y or 0) + 0.5),
            }
        end
    end)

    ApplySavedPosition()
    EnsureSpecialFrame()

    local titleText = mainFrame:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    titleText:SetPoint("TOPLEFT", mainFrame, "TOPLEFT", 20, -18)
    titleText:SetText("Aeternum – " .. ns.GUILD_NAME)
    titleText:SetTextColor(1, 0.85, 0.30)

    local closeBtn = CreateFrame("Button", nil, mainFrame, "UIPanelCloseButton")
    closeBtn:SetPoint("TOPRIGHT", mainFrame, "TOPRIGHT", -8, -8)

    CreateDivider(mainFrame, "TOPLEFT", 16, -70, "TOPRIGHT", -16, -70)

    local contentContainer = CreateFrame("Frame", nil, mainFrame)
    contentContainer:SetPoint("TOPLEFT", mainFrame, "TOPLEFT", 16, -74)
    contentContainer:SetPoint("BOTTOMRIGHT", mainFrame, "BOTTOMRIGHT", -16, 36)

    local rawButtonSum = 0
    for _, mod in ipairs(ns.Modules) do
        local tabBtn = CreateTabButton(mainFrame, mod)
        rawButtonSum = rawButtonSum + tabBtn:GetWidth()
        table.insert(tabButtons, tabBtn)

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
            tabBtn:SetPoint("TOPLEFT", mainFrame, "TOPLEFT", tabX, -44)
            tabX = tabX + tabBtn:GetWidth() + TAB_BAR_GAP
        end
    end

    CreateDivider(mainFrame, "BOTTOMLEFT", 16, 34, "BOTTOMRIGHT", -16, 34)

    local footerStatus = mainFrame:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    footerStatus:SetPoint("BOTTOMLEFT", mainFrame, "BOTTOMLEFT", 20, 14)
    footerStatus:SetTextColor(0.72, 0.72, 0.75)
    footerStatus:SetText("Datenstand: " .. ns:GetDataUpdatedAtDisplay())

    local schemaVersion = ns:GetDataSchemaVersion()
    if type(schemaVersion) == "number" and schemaVersion > ns.SUPPORTED_SCHEMA_VERSION then
        local updateWarn = mainFrame:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
        updateWarn:SetPoint("BOTTOMRIGHT", mainFrame, "BOTTOMRIGHT", -20, 14)
        updateWarn:SetTextColor(1, 0.25, 0.25)
        updateWarn:SetText("Addon-Update erforderlich")
    end

    mainFrame:SetScript("OnShow", function()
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
    end
    if mainFrame then
        ApplySavedPosition()
    end
end
