local _, ns = ...

local CONTAINER_WIDTH = 548
local ROW_WIDTH = 512
local ROW_HEIGHT = 24
local FILTER_ROW_HEIGHT = 22
local FILTER_GAP_X = 4
local FILTER_GAP_Y = 4

local PROFESSIONS = {
    alchemy = {
        label = "Alchemie",
        icon = "Interface\\Icons\\Trade_Alchemy",
        order = 1,
    },
    blacksmithing = {
        label = "Schmiedekunst",
        icon = "Interface\\Icons\\Trade_BlackSmithing",
        order = 2,
    },
    enchanting = {
        label = "Verzauberkunst",
        icon = "Interface\\Icons\\Trade_Engraving",
        order = 3,
    },
    engineering = {
        label = "Ingenieurskunst",
        icon = "Interface\\Icons\\Trade_Engineering",
        order = 4,
    },
    herbalism = {
        label = "Kräuterkunde",
        icon = "Interface\\Icons\\Trade_Herbalism",
        order = 5,
    },
    leatherworking = {
        label = "Lederverarbeitung",
        icon = "Interface\\Icons\\INV_Misc_ArmorKit_17",
        order = 6,
    },
    mining = {
        label = "Bergbau",
        icon = "Interface\\Icons\\Trade_Mining",
        order = 7,
    },
    skinning = {
        label = "Kürschnerei",
        icon = "Interface\\Icons\\INV_Misc_Pelt_Wolf_01",
        order = 8,
    },
    tailoring = {
        label = "Schneiderei",
        icon = "Interface\\Icons\\Trade_Tailoring",
        order = 9,
    },
}

local UTF8_UPPER_TO_LOWER = {
    ["Ä"] = "ä",
    ["Ö"] = "ö",
    ["Ü"] = "ü",
    ["Á"] = "á",
    ["É"] = "é",
    ["Í"] = "í",
    ["Ó"] = "ó",
    ["Ú"] = "ú",
}

local function LowerUTF8(text)
    if type(text) ~= "string" then
        return ""
    end
    local lowered = string.lower(text)
    for upperChar, lowerChar in pairs(UTF8_UPPER_TO_LOWER) do
        lowered = lowered:gsub(upperChar, lowerChar)
    end
    return lowered
end

local function GetProfessionMeta(key)
    local meta = PROFESSIONS[key]
    if meta then
        return meta
    end

    local fallbackLabel = tostring(key or "Unbekannt")
    if fallbackLabel ~= "" then
        fallbackLabel = string.upper(fallbackLabel:sub(1, 1)) .. fallbackLabel:sub(2)
    end

    return {
        label = fallbackLabel,
        icon = "Interface\\Icons\\INV_Misc_QuestionMark",
        order = 999,
    }
end

local function GetClassColor(classToken)
    if type(RAID_CLASS_COLORS) == "table" and type(classToken) == "string" then
        local color = RAID_CLASS_COLORS[classToken]
        if color then
            return color.r or 1, color.g or 1, color.b or 1
        end
    end
    return 1, 1, 1
end

local rootFrame
local filterButtons = {}
local scrollFrame
local scrollChild
local statusText
local emptyText
local rowPool = {}

local selectedProfession = "all"
local searchQuery = ""
local onlineOnly = false

local function StyleFilterButton(btn, isActive)
    if isActive then
        btn.bg:SetVertexColor(0.26, 0.21, 0.10, 0.95)
        btn.borderTop:SetVertexColor(0.95, 0.78, 0.25, 1)
        btn.borderBottom:SetVertexColor(0.95, 0.78, 0.25, 1)
        btn.borderLeft:SetVertexColor(0.95, 0.78, 0.25, 1)
        btn.borderRight:SetVertexColor(0.95, 0.78, 0.25, 1)
        btn.label:SetTextColor(1, 0.86, 0.30)
    else
        btn.bg:SetVertexColor(0.12, 0.13, 0.17, 0.90)
        btn.borderTop:SetVertexColor(0.32, 0.34, 0.38, 0.85)
        btn.borderBottom:SetVertexColor(0.32, 0.34, 0.38, 0.85)
        btn.borderLeft:SetVertexColor(0.32, 0.34, 0.38, 0.85)
        btn.borderRight:SetVertexColor(0.32, 0.34, 0.38, 0.85)
        btn.label:SetTextColor(0.84, 0.84, 0.86)
    end
end

local function UpdateFilterButtonStyles()
    for _, btn in ipairs(filterButtons) do
        StyleFilterButton(btn, btn.profKey == selectedProfession)
    end
end

local function CreateFilterButton(parent, key, labelText, iconPath)
    local btn = CreateFrame("Button", nil, parent)
    btn:SetHeight(FILTER_ROW_HEIGHT)

    btn.bg = btn:CreateTexture(nil, "BACKGROUND")
    btn.bg:SetTexture("Interface\\Buttons\\WHITE8x8")
    btn.bg:SetAllPoints(btn)

    btn.borderTop = btn:CreateTexture(nil, "BORDER")
    btn.borderTop:SetTexture("Interface\\Buttons\\WHITE8x8")
    btn.borderTop:SetHeight(1)
    btn.borderTop:SetPoint("TOPLEFT", btn, "TOPLEFT", 0, 0)
    btn.borderTop:SetPoint("TOPRIGHT", btn, "TOPRIGHT", 0, 0)

    btn.borderBottom = btn:CreateTexture(nil, "BORDER")
    btn.borderBottom:SetTexture("Interface\\Buttons\\WHITE8x8")
    btn.borderBottom:SetHeight(1)
    btn.borderBottom:SetPoint("BOTTOMLEFT", btn, "BOTTOMLEFT", 0, 0)
    btn.borderBottom:SetPoint("BOTTOMRIGHT", btn, "BOTTOMRIGHT", 0, 0)

    btn.borderLeft = btn:CreateTexture(nil, "BORDER")
    btn.borderLeft:SetTexture("Interface\\Buttons\\WHITE8x8")
    btn.borderLeft:SetWidth(1)
    btn.borderLeft:SetPoint("TOPLEFT", btn, "TOPLEFT", 0, 0)
    btn.borderLeft:SetPoint("BOTTOMLEFT", btn, "BOTTOMLEFT", 0, 0)

    btn.borderRight = btn:CreateTexture(nil, "BORDER")
    btn.borderRight:SetTexture("Interface\\Buttons\\WHITE8x8")
    btn.borderRight:SetWidth(1)
    btn.borderRight:SetPoint("TOPRIGHT", btn, "TOPRIGHT", 0, 0)
    btn.borderRight:SetPoint("BOTTOMRIGHT", btn, "BOTTOMRIGHT", 0, 0)

    local highlight = btn:CreateTexture(nil, "HIGHLIGHT")
    highlight:SetTexture("Interface\\Buttons\\WHITE8x8")
    highlight:SetVertexColor(1, 1, 1, 0.08)
    highlight:SetAllPoints(btn)

    btn.label = btn:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    btn.label:SetText(labelText)

    local textWidth = btn.label:GetStringWidth() or 40
    local btnWidth

    if iconPath then
        local icon = btn:CreateTexture(nil, "ARTWORK")
        icon:SetTexture(iconPath)
        icon:SetSize(14, 14)
        icon:SetPoint("LEFT", btn, "LEFT", 6, 0)
        icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

        btn.label:SetPoint("LEFT", icon, "RIGHT", 4, 0)
        btnWidth = math.max(72, math.floor(textWidth + 32))
    else
        btn.label:SetPoint("CENTER", btn, "CENTER", 0, 0)
        btnWidth = math.max(44, math.floor(textWidth + 18))
    end

    btn:SetWidth(btnWidth)
    btn.profKey = key
    StyleFilterButton(btn, key == selectedProfession)
    return btn
end

local function GetOrCreateRow(index)
    local row = rowPool[index]
    if row then
        return row
    end

    row = CreateFrame("Button", nil, scrollChild)
    row:SetSize(ROW_WIDTH, ROW_HEIGHT)
    row:SetPoint("TOPLEFT", scrollChild, "TOPLEFT", 0, -((index - 1) * ROW_HEIGHT))
    row:RegisterForClicks("LeftButtonUp")

    row.bg = row:CreateTexture(nil, "BACKGROUND")
    row.bg:SetTexture("Interface\\Buttons\\WHITE8x8")
    row.bg:SetAllPoints(row)
    if index % 2 == 0 then
        row.bg:SetVertexColor(0.14, 0.15, 0.19, 0.35)
    else
        row.bg:SetVertexColor(0.08, 0.09, 0.12, 0.20)
    end

    local highlight = row:CreateTexture(nil, "HIGHLIGHT")
    highlight:SetTexture("Interface\\Buttons\\WHITE8x8")
    highlight:SetVertexColor(0.95, 0.78, 0.25, 0.12)
    highlight:SetAllPoints(row)

    row.onlineDot = row:CreateTexture(nil, "ARTWORK")
    row.onlineDot:SetSize(12, 12)
    row.onlineDot:SetPoint("LEFT", row, "LEFT", 6, 0)

    row.nameText = row:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    row.nameText:SetPoint("LEFT", row, "LEFT", 24, 0)
    row.nameText:SetJustifyH("LEFT")
    row.nameText:SetWordWrap(false)

    row.profIcon = row:CreateTexture(nil, "ARTWORK")
    row.profIcon:SetSize(14, 14)
    row.profIcon:SetPoint("LEFT", row, "LEFT", 210, 0)
    row.profIcon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

    row.profText = row:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    row.profText:SetPoint("LEFT", row.profIcon, "RIGHT", 4, 0)
    row.profText:SetWidth(116)
    row.profText:SetJustifyH("LEFT")
    row.profText:SetWordWrap(false)
    row.profText:SetTextColor(0.85, 0.85, 0.88)

    row.skillText = row:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    row.skillText:SetWidth(56)
    row.skillText:SetJustifyH("RIGHT")
    row.skillText:SetWordWrap(false)
    row.skillText:SetTextColor(0.95, 0.85, 0.45)

    row.specText = row:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    row.specText:SetJustifyH("LEFT")
    row.specText:SetWordWrap(false)
    row.specText:SetTextColor(0.68, 0.74, 0.82)

    row:SetScript("OnClick", function(self, button)
        if button == "LeftButton" and self.entry and type(self.entry.name) == "string" and self.entry.name ~= "" then
            if type(ChatFrame_SendTell) == "function" then
                ChatFrame_SendTell(self.entry.name)
            end
        end
    end)

    row:SetScript("OnEnter", function(self)
        if not self.entry or not GameTooltip then
            return
        end
        local item = self.entry
        local r, g, b = GetClassColor(item.class)

        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:ClearLines()
        GameTooltip:AddLine(item.name, r, g, b)
        GameTooltip:AddLine(string.format("%s (%d/%d)", item.profLabel, item.skill, item.maxSkill), 1, 1, 1)
        if item.spec ~= "" then
            GameTooltip:AddLine("Spezialisierung: " .. item.spec, 0.75, 0.82, 0.90)
        end
        if item.isOnline then
            GameTooltip:AddLine("Status: Online", 0.25, 0.90, 0.25)
        else
            GameTooltip:AddLine("Status: Offline", 0.65, 0.65, 0.65)
        end
        GameTooltip:AddLine("Linksklick zum Anflüstern", 1, 0.85, 0.30)
        GameTooltip:Show()
    end)

    row:SetScript("OnLeave", function()
        if GameTooltip then
            GameTooltip:Hide()
        end
    end)

    rowPool[index] = row
    return row
end

local function CollectFilteredEntries()
    local results = {}
    local craftersData = ns.Data and ns.Data.crafters
    if type(craftersData) ~= "table" then
        return results
    end

    local onlineMembers = ns:GetOnlineGuildMembers()
    local needle = LowerUTF8((searchQuery or ""):match("^%s*(.-)%s*$"))

    local function ProcessProfession(profKey, entries)
        if type(entries) ~= "table" then
            return
        end
        local profMeta = GetProfessionMeta(profKey)
        for _, entry in ipairs(entries) do
            if type(entry) == "table" and type(entry.name) == "string" and entry.name ~= "" then
                local isOnline = onlineMembers[entry.name] == true
                if not onlineOnly or isOnline then
                    local specStr = type(entry.spec) == "string" and entry.spec or ""
                    local matchesSearch = true
                    if needle ~= "" then
                        local nameMatch = LowerUTF8(entry.name):find(needle, 1, true)
                        local specMatch = specStr ~= "" and LowerUTF8(specStr):find(needle, 1, true)
                        matchesSearch = (nameMatch ~= nil) or (specMatch ~= nil)
                    end

                    if matchesSearch then
                        table.insert(results, {
                            name = entry.name,
                            nameLower = LowerUTF8(entry.name),
                            class = entry.class,
                            skill = tonumber(entry.skill) or 0,
                            maxSkill = tonumber(entry.maxSkill) or 300,
                            spec = specStr,
                            profKey = profKey,
                            profLabel = profMeta.label,
                            profIcon = profMeta.icon,
                            profOrder = profMeta.order,
                            isOnline = isOnline,
                        })
                    end
                end
            end
        end
    end

    if selectedProfession == "all" then
        for profKey, entries in pairs(craftersData) do
            ProcessProfession(profKey, entries)
        end
    else
        ProcessProfession(selectedProfession, craftersData[selectedProfession])
    end

    table.sort(results, function(a, b)
        if a.isOnline ~= b.isOnline then
            return a.isOnline
        end
        if a.nameLower ~= b.nameLower then
            return a.nameLower < b.nameLower
        end
        return a.profOrder < b.profOrder
    end)

    return results
end

local function RefreshList(resetScroll)
    if not scrollFrame or not scrollChild then
        return
    end

    local items = CollectFilteredEntries()
    local count = #items
    local showProfessionCol = (selectedProfession == "all")

    for i = 1, count do
        local item = items[i]
        local row = GetOrCreateRow(i)
        row.entry = item

        if item.isOnline then
            row.onlineDot:SetTexture("Interface\\FriendsFrame\\StatusIcon-Online")
        else
            row.onlineDot:SetTexture("Interface\\FriendsFrame\\StatusIcon-Offline")
        end

        local r, g, b = GetClassColor(item.class)
        row.nameText:SetText(item.name)
        row.nameText:SetTextColor(r, g, b)

        if showProfessionCol then
            row.nameText:SetWidth(180)
            row.profIcon:SetTexture(item.profIcon)
            row.profIcon:Show()
            row.profText:SetText(item.profLabel)
            row.profText:Show()

            row.skillText:ClearAllPoints()
            row.skillText:SetPoint("LEFT", row, "LEFT", 350, 0)

            row.specText:ClearAllPoints()
            row.specText:SetPoint("LEFT", row, "LEFT", 414, 0)
            row.specText:SetWidth(92)
        else
            row.nameText:SetWidth(230)
            row.profIcon:Hide()
            row.profText:Hide()

            row.skillText:ClearAllPoints()
            row.skillText:SetPoint("LEFT", row, "LEFT", 262, 0)

            row.specText:ClearAllPoints()
            row.specText:SetPoint("LEFT", row, "LEFT", 326, 0)
            row.specText:SetWidth(180)
        end

        row.skillText:SetText(string.format("%d/%d", item.skill, item.maxSkill))
        row.specText:SetText(item.spec)
        row:Show()
    end

    for i = count + 1, #rowPool do
        rowPool[i].entry = nil
        rowPool[i]:Hide()
    end

    local totalHeight = math.max(1, count * ROW_HEIGHT)
    scrollChild:SetHeight(totalHeight)

    if emptyText then
        if count == 0 then
            emptyText:Show()
        else
            emptyText:Hide()
        end
    end

    if statusText then
        statusText:SetText(string.format("%d Handwerker angezeigt", count))
    end

    if resetScroll then
        scrollFrame:SetVerticalScroll(0)
    else
        local maxScroll = scrollFrame:GetVerticalScrollRange() or 0
        local current = scrollFrame:GetVerticalScroll() or 0
        if current > maxScroll then
            scrollFrame:SetVerticalScroll(maxScroll)
        end
    end
end

local function BuildProfessionFilters(parent)
    local presentKeys = {}
    local craftersData = ns.Data and ns.Data.crafters
    if type(craftersData) == "table" then
        for profKey, entries in pairs(craftersData) do
            if type(entries) == "table" and #entries > 0 then
                table.insert(presentKeys, profKey)
            end
        end
    end

    table.sort(presentKeys, function(a, b)
        local metaA = GetProfessionMeta(a)
        local metaB = GetProfessionMeta(b)
        if metaA.order ~= metaB.order then
            return metaA.order < metaB.order
        end
        return a < b
    end)

    local specs = {
        { key = "all", label = "Alle", icon = nil },
    }
    for _, profKey in ipairs(presentKeys) do
        local meta = GetProfessionMeta(profKey)
        table.insert(specs, {
            key = profKey,
            label = meta.label,
            icon = meta.icon,
        })
    end

    local x = 0
    local y = 0
    local rows = 1

    for _, spec in ipairs(specs) do
        local btn = CreateFilterButton(parent, spec.key, spec.label, spec.icon)
        local btnWidth = btn:GetWidth()
        if x > 0 and (x + btnWidth) > CONTAINER_WIDTH then
            x = 0
            y = y - (FILTER_ROW_HEIGHT + FILTER_GAP_Y)
            rows = rows + 1
        end

        btn:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)
        btn:SetScript("OnClick", function()
            selectedProfession = spec.key
            UpdateFilterButtonStyles()
            RefreshList(true)
        end)

        x = x + btnWidth + FILTER_GAP_X
        table.insert(filterButtons, btn)
    end

    return rows * FILTER_ROW_HEIGHT + (rows - 1) * FILTER_GAP_Y
end

local function Build(parent)
    rootFrame = parent

    local filterHeight = BuildProfessionFilters(parent)
    local controlsY = -(filterHeight + 8)

    local searchLabel = parent:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    searchLabel:SetPoint("TOPLEFT", parent, "TOPLEFT", 2, controlsY - 5)
    searchLabel:SetText("Suche:")
    searchLabel:SetTextColor(0.90, 0.90, 0.92)

    local searchBox = CreateFrame("EditBox", "AeternumCraftersSearchBox", parent, "InputBoxTemplate")
    searchBox:SetSize(210, 22)
    searchBox:SetPoint("LEFT", searchLabel, "RIGHT", 10, 0)
    searchBox:SetAutoFocus(false)
    searchBox:SetMaxLetters(50)

    local placeholder = searchBox:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    placeholder:SetPoint("LEFT", searchBox, "LEFT", 4, 0)
    placeholder:SetText("Name oder Spezialisierung...")

    searchBox:SetScript("OnEditFocusGained", function()
        placeholder:Hide()
    end)

    searchBox:SetScript("OnEditFocusLost", function(self)
        if (self:GetText() or "") == "" then
            placeholder:Show()
        end
    end)

    searchBox:SetScript("OnTextChanged", function(self)
        local text = self:GetText() or ""
        if text == "" then
            placeholder:Show()
        else
            placeholder:Hide()
        end
        searchQuery = text
        RefreshList(true)
    end)

    searchBox:SetScript("OnEscapePressed", function(self)
        self:ClearFocus()
    end)

    local onlineCheck = CreateFrame("CheckButton", "AeternumCraftersOnlineOnlyCheck", parent, "UICheckButtonTemplate")
    onlineCheck:SetSize(24, 24)
    onlineCheck:SetPoint("LEFT", searchBox, "RIGHT", 12, 0)

    local onlineLabel = parent:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    onlineLabel:SetPoint("LEFT", onlineCheck, "RIGHT", 2, 0)
    onlineLabel:SetText("Nur Online")
    onlineLabel:SetTextColor(0.90, 0.90, 0.92)

    onlineCheck:SetScript("OnClick", function(self)
        onlineOnly = self:GetChecked() and true or false
        RefreshList(true)
    end)

    statusText = parent:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    statusText:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -2, controlsY - 5)
    statusText:SetJustifyH("RIGHT")
    statusText:SetTextColor(0.75, 0.78, 0.82)

    local listTemplate = BackdropTemplateMixin and "BackdropTemplate" or nil
    local listPanel = CreateFrame("Frame", nil, parent, listTemplate)
    listPanel:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, controlsY - 28)
    listPanel:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", 0, 0)

    if type(listPanel.SetBackdrop) == "function" then
        listPanel:SetBackdrop({
            bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
            edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
            tile = true,
            tileSize = 16,
            edgeSize = 16,
            insets = { left = 4, right = 4, top = 4, bottom = 4 },
        })
        listPanel:SetBackdropColor(0.05, 0.05, 0.07, 0.85)
        listPanel:SetBackdropBorderColor(0.40, 0.40, 0.45, 0.90)
    end

    scrollFrame = CreateFrame("ScrollFrame", "AeternumCraftersScrollFrame", listPanel, "UIPanelScrollFrameTemplate")
    scrollFrame:SetPoint("TOPLEFT", listPanel, "TOPLEFT", 6, -6)
    scrollFrame:SetPoint("BOTTOMRIGHT", listPanel, "BOTTOMRIGHT", -28, 6)
    scrollFrame:EnableMouseWheel(true)
    scrollFrame:SetScript("OnMouseWheel", function(self, delta)
        local current = self:GetVerticalScroll() or 0
        local maxScroll = self:GetVerticalScrollRange() or 0
        local nextScroll = current - (delta * ROW_HEIGHT * 3)
        if nextScroll < 0 then
            nextScroll = 0
        elseif nextScroll > maxScroll then
            nextScroll = maxScroll
        end
        self:SetVerticalScroll(nextScroll)
    end)

    scrollChild = CreateFrame("Frame", nil, scrollFrame)
    scrollChild:SetSize(ROW_WIDTH, 1)
    scrollFrame:SetScrollChild(scrollChild)

    emptyText = listPanel:CreateFontString(nil, "ARTWORK", "GameFontDisable")
    emptyText:SetPoint("CENTER", listPanel, "CENTER", -10, 0)
    emptyText:SetText("Keine passenden Handwerker gefunden.")
    emptyText:Hide()

    local rosterFrame = CreateFrame("Frame", nil, parent)
    rosterFrame:RegisterEvent("GUILD_ROSTER_UPDATE")
    rosterFrame:SetScript("OnEvent", function()
        if rootFrame and rootFrame:IsVisible() then
            RefreshList(false)
        end
    end)

    RefreshList(true)
end

local function OnShow()
    ns:RequestGuildRoster()
    RefreshList(false)
end

ns:RegisterModule({
    id = "crafters",
    title = "Handwerker",
    order = 10,
    Build = Build,
    OnShow = OnShow,
})
