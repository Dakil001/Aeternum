local _, ns = ...

local DISCORD_URL = "https://discord.gg/WuK9mzfZun"
local ROW_WIDTH = 512
local ROW_HEIGHT = 24

local CONTACT_RANK_ORDER = {
    ["Gildenmeister"] = 1,
    ["Offizier"] = 2,
    ["Raid-Lead"] = 3,
    ["Gildenbanker"] = 4,
}

local INFO_LINES = {
    "|cffffd84dGildenmeetings:|r Sonntags, 20 Uhr im Discord",
    "|cffffd84dDiscord-Nickname:|r bitte an Spielernamen anpassen (/nick xy)",
    "|cffffd84dTwinks:|r in der Gilde willkommen, bitte in der Char-Notiz vermerken",
    "|cffffd84dGildenbank:|r Fach 1 für alle Gildis offen, weitere Infos siehe dort",
    "|cffffd84dRaids:|r für Aufnahme in den Raid-Kader bei Interesse bitte melden",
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

local function ResolveClassToken(classFileName, localizedClass)
    if type(classFileName) == "string" and classFileName ~= "" then
        return classFileName
    end
    if type(localizedClass) == "string" and localizedClass ~= "" then
        if type(LOCALIZED_CLASS_NAMES_MALE) == "table" then
            for token, label in pairs(LOCALIZED_CLASS_NAMES_MALE) do
                if label == localizedClass then
                    return token
                end
            end
        end
        if type(LOCALIZED_CLASS_NAMES_FEMALE) == "table" then
            for token, label in pairs(LOCALIZED_CLASS_NAMES_FEMALE) do
                if label == localizedClass then
                    return token
                end
            end
        end
    end
    return nil
end

local function GetClassColor(classFileName, localizedClass)
    local token = ResolveClassToken(classFileName, localizedClass)
    if type(RAID_CLASS_COLORS) == "table" and type(token) == "string" then
        local color = RAID_CLASS_COLORS[token]
        if color then
            return color.r or 1, color.g or 1, color.b or 1
        end
    end
    return 1, 1, 1
end

local rootFrame
local scrollFrame
local scrollChild
local countText
local emptyText
local rowPool = {}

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
    row.onlineDot:SetTexture("Interface\\FriendsFrame\\StatusIcon-Online")

    row.nameText = row:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    row.nameText:SetPoint("LEFT", row, "LEFT", 24, 0)
    row.nameText:SetWidth(276)
    row.nameText:SetJustifyH("LEFT")
    row.nameText:SetWordWrap(false)

    row.rankText = row:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    row.rankText:SetPoint("LEFT", row, "LEFT", 306, 0)
    row.rankText:SetWidth(198)
    row.rankText:SetJustifyH("RIGHT")
    row.rankText:SetWordWrap(false)
    row.rankText:SetTextColor(0.88, 0.86, 0.76)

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
        local r, g, b = GetClassColor(item.classFileName, item.localizedClass)

        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:ClearLines()
        GameTooltip:AddLine(item.name, r, g, b)
        GameTooltip:AddLine("Rang: " .. item.rank, 0.90, 0.88, 0.78)
        GameTooltip:AddLine("Status: Online", 0.25, 0.90, 0.25)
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

local function CollectOnlineContacts()
    local contacts = {}
    if type(GetNumGuildMembers) ~= "function" or type(GetGuildRosterInfo) ~= "function" then
        return contacts
    end

    local numMembers = GetNumGuildMembers() or 0
    for i = 1, numMembers do
        local fullName, rank, _, _, localizedClass, _, _, _, isOnline, _, classFileName = GetGuildRosterInfo(i)
        local rankOrder = type(rank) == "string" and CONTACT_RANK_ORDER[rank] or nil
        if type(fullName) == "string" and fullName ~= "" and isOnline and rankOrder then
            local shortName = ns:StripRealm(fullName)
            if shortName ~= "" then
                table.insert(contacts, {
                    name = shortName,
                    nameLower = LowerUTF8(shortName),
                    rank = rank,
                    rankOrder = rankOrder,
                    classFileName = classFileName,
                    localizedClass = localizedClass,
                })
            end
        end
    end

    table.sort(contacts, function(a, b)
        if a.rankOrder ~= b.rankOrder then
            return a.rankOrder < b.rankOrder
        end
        return a.nameLower < b.nameLower
    end)

    return contacts
end

local function RefreshContacts(resetScroll)
    if not scrollFrame or not scrollChild then
        return
    end

    local items = CollectOnlineContacts()
    local count = #items

    for i = 1, count do
        local item = items[i]
        local row = GetOrCreateRow(i)
        row.entry = item

        local r, g, b = GetClassColor(item.classFileName, item.localizedClass)
        row.nameText:SetText(item.name)
        row.nameText:SetTextColor(r, g, b)
        row.rankText:SetText(item.rank)
        row:Show()
    end

    for i = count + 1, #rowPool do
        rowPool[i].entry = nil
        rowPool[i]:Hide()
    end

    scrollChild:SetHeight(math.max(1, count * ROW_HEIGHT))

    if emptyText then
        if count == 0 then
            emptyText:Show()
        else
            emptyText:Hide()
        end
    end

    if countText then
        countText:SetText(string.format("%d online", count))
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

local function Build(parent)
    rootFrame = parent

    local panelTemplate = BackdropTemplateMixin and "BackdropTemplate" or nil
    local infoPanel = CreateFrame("Frame", nil, parent, panelTemplate)
    infoPanel:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, 0)
    infoPanel:SetPoint("TOPRIGHT", parent, "TOPRIGHT", 0, 0)
    infoPanel:SetHeight(162)

    if type(infoPanel.SetBackdrop) == "function" then
        infoPanel:SetBackdrop({
            bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
            edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
            tile = true,
            tileSize = 16,
            edgeSize = 16,
            insets = { left = 4, right = 4, top = 4, bottom = 4 },
        })
        infoPanel:SetBackdropColor(0.07, 0.08, 0.11, 0.90)
        infoPanel:SetBackdropBorderColor(0.42, 0.42, 0.48, 0.90)
    end

    local discordLabel = infoPanel:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    discordLabel:SetPoint("TOPLEFT", infoPanel, "TOPLEFT", 12, -12)
    discordLabel:SetText("Discord:")
    discordLabel:SetTextColor(1, 0.85, 0.30)

    local discordBox = CreateFrame("EditBox", "AeternumInfoDiscordBox", infoPanel, "InputBoxTemplate")
    discordBox:SetSize(225, 20)
    discordBox:SetPoint("LEFT", discordLabel, "RIGHT", 10, 0)
    discordBox:SetAutoFocus(false)
    discordBox:SetText(DISCORD_URL)

    local isRestoringUrl = false

    discordBox:SetScript("OnEditFocusGained", function(self)
        self:HighlightText()
    end)

    discordBox:SetScript("OnMouseUp", function(self)
        self:HighlightText()
    end)

    discordBox:SetScript("OnEscapePressed", function(self)
        self:ClearFocus()
    end)

    discordBox:SetScript("OnEnterPressed", function(self)
        self:ClearFocus()
    end)

    discordBox:SetScript("OnTextChanged", function(self)
        if isRestoringUrl then
            return
        end
        if (self:GetText() or "") ~= DISCORD_URL then
            isRestoringUrl = true
            self:SetText(DISCORD_URL)
            self:HighlightText()
            isRestoringUrl = false
        end
    end)

    local hintText = infoPanel:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    hintText:SetPoint("TOPLEFT", infoPanel, "TOPLEFT", 12, -33)
    hintText:SetText("Klicken & Strg+C zum Kopieren — Freischaltcode ingame in der Gildeninfo")
    hintText:SetTextColor(0.72, 0.76, 0.82)

    local divider = infoPanel:CreateTexture(nil, "ARTWORK")
    divider:SetTexture("Interface\\Buttons\\WHITE8x8")
    divider:SetVertexColor(0.35, 0.35, 0.40, 0.75)
    divider:SetHeight(1)
    divider:SetPoint("TOPLEFT", infoPanel, "TOPLEFT", 10, -50)
    divider:SetPoint("TOPRIGHT", infoPanel, "TOPRIGHT", -10, -50)

    for idx, lineText in ipairs(INFO_LINES) do
        local line = infoPanel:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
        line:SetPoint("TOPLEFT", infoPanel, "TOPLEFT", 12, -57 - ((idx - 1) * 20))
        line:SetWidth(524)
        line:SetJustifyH("LEFT")
        line:SetWordWrap(false)
        line:SetTextColor(0.90, 0.90, 0.93)
        line:SetText(lineText)
    end

    local contactsHeading = parent:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    contactsHeading:SetPoint("TOPLEFT", parent, "TOPLEFT", 2, -170)
    contactsHeading:SetText("Aktuell online (Ansprechpartner)")
    contactsHeading:SetTextColor(1, 0.85, 0.30)

    countText = parent:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    countText:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -2, -170)
    countText:SetJustifyH("RIGHT")
    countText:SetTextColor(0.75, 0.78, 0.82)

    local listPanel = CreateFrame("Frame", nil, parent, panelTemplate)
    listPanel:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, -188)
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

    scrollFrame = CreateFrame("ScrollFrame", "AeternumInfoContactsScrollFrame", listPanel, "UIPanelScrollFrameTemplate")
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
    emptyText:SetText("Aktuell keine Ansprechpartner online.")
    emptyText:Hide()

    local rosterFrame = CreateFrame("Frame", nil, parent)
    rosterFrame:RegisterEvent("GUILD_ROSTER_UPDATE")
    rosterFrame:SetScript("OnEvent", function()
        if rootFrame and rootFrame:IsVisible() then
            RefreshContacts(false)
        end
    end)

    RefreshContacts(true)
end

local function OnShow()
    ns:RequestGuildRoster()
    RefreshContacts(false)
end

ns:RegisterModule({
    id = "info",
    title = "Info",
    order = 5,
    Build = Build,
    OnShow = OnShow,
})
