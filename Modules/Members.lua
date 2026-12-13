local _, ns = ...

local ROW_WIDTH = 512
local ROW_HEIGHT = 24
local FEEDBACK_DURATION = 3.5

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

local function TruncateUTF8(text, maxChars)
    if type(text) ~= "string" or text == "" then
        return ""
    end
    if not maxChars or maxChars <= 0 then
        return ""
    end

    local count = 0
    local pos = 1
    local len = #text
    local cutPos = nil

    while pos <= len do
        local b = string.byte(text, pos)
        local charLen = 1
        if b >= 0xF0 then
            charLen = 4
        elseif b >= 0xE0 then
            charLen = 3
        elseif b >= 0xC0 then
            charLen = 2
        end
        count = count + 1
        if count == maxChars - 2 then
            cutPos = pos - 1
        end
        if count > maxChars then
            local safeEnd = cutPos or (pos - 1)
            return text:sub(1, safeEnd) .. "..."
        end
        pos = pos + charLen
    end

    return text
end

local function FormatTimestamp(ts)
    local num = tonumber(ts) or 0
    if num > 0 and type(date) == "function" then
        return date("%d.%m.%Y %H:%M", num)
    end
    return "Unbekannt"
end

local function StyleButton(btn, isGold, isEnabled)
    if not isEnabled then
        btn.bg:SetVertexColor(0.10, 0.10, 0.13, 0.65)
        btn.borderTop:SetVertexColor(0.25, 0.25, 0.28, 0.65)
        btn.borderBottom:SetVertexColor(0.25, 0.25, 0.28, 0.65)
        btn.borderLeft:SetVertexColor(0.25, 0.25, 0.28, 0.65)
        btn.borderRight:SetVertexColor(0.25, 0.25, 0.28, 0.65)
        btn.label:SetTextColor(0.45, 0.45, 0.48)
    elseif isGold then
        btn.bg:SetVertexColor(0.26, 0.21, 0.10, 0.95)
        btn.borderTop:SetVertexColor(0.95, 0.78, 0.25, 1)
        btn.borderBottom:SetVertexColor(0.95, 0.78, 0.25, 1)
        btn.borderLeft:SetVertexColor(0.95, 0.78, 0.25, 1)
        btn.borderRight:SetVertexColor(0.95, 0.78, 0.25, 1)
        btn.label:SetTextColor(1, 0.86, 0.30)
    else
        btn.bg:SetVertexColor(0.14, 0.15, 0.20, 0.92)
        btn.borderTop:SetVertexColor(0.36, 0.38, 0.44, 0.90)
        btn.borderBottom:SetVertexColor(0.36, 0.38, 0.44, 0.90)
        btn.borderLeft:SetVertexColor(0.36, 0.38, 0.44, 0.90)
        btn.borderRight:SetVertexColor(0.36, 0.38, 0.44, 0.90)
        btn.label:SetTextColor(0.88, 0.88, 0.90)
    end
end

local function CreateActionButton(parent, width, height, text, isGold)
    local btn = CreateFrame("Button", nil, parent)
    btn:SetSize(width, height)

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
    btn.label:SetPoint("CENTER", btn, "CENTER", 0, 0)
    btn.label:SetText(text)
    btn.isGold = isGold and true or false

    function btn:SetEnabledState(enabled)
        if enabled then
            self:Enable()
        else
            self:Disable()
        end
        StyleButton(self, self.isGold, enabled)
    end

    btn:SetEnabledState(true)
    return btn
end

local rootFrame
local profilePanel
local discordBox
local mainLabel
local twinksLabel
local setMainBtn
local feedbackText
local feedbackRemaining = 0

local scrollFrame
local scrollChild
local statusText
local emptyText
local rowPool = {}

local searchQuery = ""
local onlineOnly = false
local isEditingDiscord = false
local lastSyncedOwnUpdatedAt = nil

local function ShowFeedback(msg)
    if not feedbackText or not profilePanel then
        return
    end
    feedbackText:SetText(msg or "")
    feedbackRemaining = FEEDBACK_DURATION
    profilePanel:SetScript("OnUpdate", function(self, elapsed)
        feedbackRemaining = feedbackRemaining - elapsed
        if feedbackRemaining <= 0 then
            feedbackRemaining = 0
            feedbackText:SetText("")
            self:SetScript("OnUpdate", nil)
        end
    end)
end

local function RefreshOwnProfileUI(forceDiscord)
    if not ns.Sync or type(ns.Sync.GetOwnProfile) ~= "function" then
        return
    end

    local own, _, currentPlayer = ns.Sync:GetOwnProfile()
    local mainName = (type(own) == "table" and type(own.main) == "string" and own.main ~= "")
        and own.main
        or (currentPlayer ~= "" and currentPlayer or "-")
    local twinks = (type(own) == "table" and type(own.twinks) == "table")
        and own.twinks
        or (currentPlayer ~= "" and { currentPlayer } or {})
    local ownUpdatedAt = (type(own) == "table" and own.updatedAt) or 0

    if mainLabel then
        mainLabel:SetText("Main: |cffffd84d" .. TruncateUTF8(mainName, 34) .. "|r")
    end

    if twinksLabel then
        local twinksJoined = (#twinks > 0) and table.concat(twinks, ", ") or "-"
        twinksLabel:SetText("Twinks: |cffd8dde6" .. TruncateUTF8(twinksJoined, 52) .. "|r")
    end

    if setMainBtn then
        local canPromote = (currentPlayer ~= "" and mainName ~= currentPlayer)
        setMainBtn:SetEnabledState(canPromote)
    end

    if discordBox and (forceDiscord or (not isEditingDiscord and ownUpdatedAt ~= lastSyncedOwnUpdatedAt)) then
        local discordValue = (type(own) == "table" and type(own.discord) == "string") and own.discord or ""
        discordBox:SetText(discordValue)
        lastSyncedOwnUpdatedAt = ownUpdatedAt
    end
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

    row.mainText = row:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    row.mainText:SetPoint("LEFT", row, "LEFT", 24, 0)
    row.mainText:SetWidth(194)
    row.mainText:SetJustifyH("LEFT")
    row.mainText:SetWordWrap(false)

    row.discordText = row:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    row.discordText:SetPoint("LEFT", row, "LEFT", 224, 0)
    row.discordText:SetWidth(122)
    row.discordText:SetJustifyH("LEFT")
    row.discordText:SetWordWrap(false)

    row.twinksText = row:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    row.twinksText:SetPoint("LEFT", row, "LEFT", 352, 0)
    row.twinksText:SetWidth(154)
    row.twinksText:SetJustifyH("LEFT")
    row.twinksText:SetWordWrap(false)
    row.twinksText:SetTextColor(0.75, 0.78, 0.84)

    row:SetScript("OnClick", function(self, button)
        if button == "LeftButton" and self.entry then
            local target = self.entry.onlineChar or self.entry.main
            if type(target) == "string" and target ~= "" and type(ChatFrame_SendTell) == "function" then
                ChatFrame_SendTell(target)
            end
        end
    end)

    row:SetScript("OnEnter", function(self)
        if not self.entry or not GameTooltip then
            return
        end
        local item = self.entry

        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:ClearLines()
        GameTooltip:AddLine(item.main, 1, 0.85, 0.30)

        if item.isOnline then
            GameTooltip:AddLine("Status: Online als " .. item.onlineChar, 0.25, 0.90, 0.25)
        else
            GameTooltip:AddLine("Status: Offline", 0.65, 0.65, 0.65)
        end

        GameTooltip:AddLine("Discord: " .. (item.discord ~= "" and item.discord or "-"), 0.62, 0.80, 1.0)
        GameTooltip:AddLine("Twinks: " .. (#item.twinks > 0 and table.concat(item.twinks, ", ") or "-"), 0.88, 0.88, 0.92, true)
        GameTooltip:AddLine("Aktualisiert: " .. FormatTimestamp(item.updatedAt), 0.65, 0.65, 0.70)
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

local function CollectFilteredProfiles()
    local results = {}
    local onlineCount = 0

    local profiles = (ns.Sync and type(ns.Sync.GetAllProfiles) == "function")
        and ns.Sync:GetAllProfiles()
        or {}
    if type(profiles) ~= "table" then
        return results, 0
    end

    local onlineMembers = ns:GetOnlineGuildMembers()
    local needle = LowerUTF8((searchQuery or ""):match("^%s*(.-)%s*$"))

    for profileId, entry in pairs(profiles) do
        if type(entry) == "table" and type(entry.main) == "string" and entry.main ~= "" then
            local twinks = type(entry.twinks) == "table" and entry.twinks or { entry.main }
            local discordStr = type(entry.discord) == "string" and entry.discord or ""

            local onlineChar = nil
            if onlineMembers[entry.main] then
                onlineChar = entry.main
            else
                for _, twinkName in ipairs(twinks) do
                    if onlineMembers[twinkName] then
                        onlineChar = twinkName
                        break
                    end
                end
            end

            local isOnline = onlineChar ~= nil
            if not onlineOnly or isOnline then
                local matchesSearch = true
                if needle ~= "" then
                    matchesSearch = (LowerUTF8(entry.main):find(needle, 1, true) ~= nil)
                        or (discordStr ~= "" and LowerUTF8(discordStr):find(needle, 1, true) ~= nil)

                    if not matchesSearch then
                        for _, twinkName in ipairs(twinks) do
                            if LowerUTF8(twinkName):find(needle, 1, true) ~= nil then
                                matchesSearch = true
                                break
                            end
                        end
                    end
                end

                if matchesSearch then
                    local otherTwinks = {}
                    for _, twinkName in ipairs(twinks) do
                        if twinkName ~= entry.main then
                            table.insert(otherTwinks, twinkName)
                        end
                    end

                    if isOnline then
                        onlineCount = onlineCount + 1
                    end

                    table.insert(results, {
                        id = profileId,
                        main = entry.main,
                        mainLower = LowerUTF8(entry.main),
                        discord = discordStr,
                        twinks = twinks,
                        otherTwinks = otherTwinks,
                        updatedAt = tonumber(entry.updatedAt) or 0,
                        isOnline = isOnline,
                        onlineChar = onlineChar,
                    })
                end
            end
        end
    end

    table.sort(results, function(a, b)
        if a.isOnline ~= b.isOnline then
            return a.isOnline
        end
        if a.mainLower ~= b.mainLower then
            return a.mainLower < b.mainLower
        end
        return tostring(a.id) < tostring(b.id)
    end)

    return results, onlineCount
end

local function RefreshList(resetScroll)
    if not scrollFrame or not scrollChild then
        return
    end

    local items, onlineCount = CollectFilteredProfiles()
    local count = #items

    for i = 1, count do
        local item = items[i]
        local row = GetOrCreateRow(i)
        row.entry = item

        if item.isOnline then
            row.onlineDot:SetTexture("Interface\\FriendsFrame\\StatusIcon-Online")
            row.mainText:SetTextColor(1, 0.94, 0.72)
        else
            row.onlineDot:SetTexture("Interface\\FriendsFrame\\StatusIcon-Offline")
            row.mainText:SetTextColor(0.82, 0.82, 0.86)
        end

        if item.isOnline and item.onlineChar and item.onlineChar ~= item.main then
            row.mainText:SetText(string.format("%s |cff40d840(online: %s)|r", item.main, item.onlineChar))
        else
            row.mainText:SetText(item.main)
        end

        if item.discord ~= "" then
            row.discordText:SetText(TruncateUTF8(item.discord, 18))
            row.discordText:SetTextColor(0.58, 0.76, 0.98)
        else
            row.discordText:SetText("-")
            row.discordText:SetTextColor(0.50, 0.50, 0.54)
        end

        if #item.otherTwinks > 0 then
            row.twinksText:SetText(TruncateUTF8(table.concat(item.otherTwinks, ", "), 24))
            row.twinksText:SetTextColor(0.76, 0.79, 0.85)
        else
            row.twinksText:SetText("-")
            row.twinksText:SetTextColor(0.50, 0.50, 0.54)
        end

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

    if statusText then
        local noun = (count == 1) and "Profil" or "Profile"
        statusText:SetText(string.format("%d %s angezeigt (%d online)", count, noun, onlineCount))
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

local function SaveDiscordChanges()
    if not ns.Sync or type(ns.Sync.UpdateOwnProfile) ~= "function" then
        return
    end
    local own = ns.Sync:GetOwnProfile()
    local discordVal = discordBox and discordBox:GetText() or ""
    ns.Sync:UpdateOwnProfile(discordVal, own and own.main, own and own.twinks)
    lastSyncedOwnUpdatedAt = nil
    RefreshOwnProfileUI(true)
    ShowFeedback("Gespeichert & gesendet")
end

local function Build(parent)
    rootFrame = parent

    local panelTemplate = BackdropTemplateMixin and "BackdropTemplate" or nil
    profilePanel = CreateFrame("Frame", nil, parent, panelTemplate)
    profilePanel:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, 0)
    profilePanel:SetPoint("TOPRIGHT", parent, "TOPRIGHT", 0, 0)
    profilePanel:SetHeight(88)

    if type(profilePanel.SetBackdrop) == "function" then
        profilePanel:SetBackdrop({
            bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
            edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
            tile = true,
            tileSize = 16,
            edgeSize = 16,
            insets = { left = 4, right = 4, top = 4, bottom = 4 },
        })
        profilePanel:SetBackdropColor(0.07, 0.08, 0.11, 0.90)
        profilePanel:SetBackdropBorderColor(0.42, 0.42, 0.48, 0.90)
    end

    local profileTitle = profilePanel:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    profileTitle:SetPoint("TOPLEFT", profilePanel, "TOPLEFT", 10, -10)
    profileTitle:SetText("Mein Profil")
    profileTitle:SetTextColor(1, 0.85, 0.30)

    local discordLabel = profilePanel:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    discordLabel:SetPoint("TOPLEFT", profilePanel, "TOPLEFT", 86, -10)
    discordLabel:SetText("Discord:")
    discordLabel:SetTextColor(0.90, 0.90, 0.92)

    discordBox = CreateFrame("EditBox", "AeternumMembersDiscordBox", profilePanel, "InputBoxTemplate")
    discordBox:SetSize(150, 20)
    discordBox:SetPoint("LEFT", discordLabel, "RIGHT", 8, 0)
    discordBox:SetAutoFocus(false)
    discordBox:SetMaxLetters(32)

    discordBox:SetScript("OnEditFocusGained", function()
        isEditingDiscord = true
    end)

    discordBox:SetScript("OnEditFocusLost", function()
        isEditingDiscord = false
    end)

    discordBox:SetScript("OnEnterPressed", function(self)
        self:ClearFocus()
        SaveDiscordChanges()
    end)

    discordBox:SetScript("OnEscapePressed", function(self)
        self:ClearFocus()
    end)

    local saveBtn = CreateActionButton(profilePanel, 114, 20, "Speichern & Sync", true)
    saveBtn:SetPoint("TOPRIGHT", profilePanel, "TOPRIGHT", -10, -7)
    saveBtn:SetScript("OnClick", function()
        if discordBox then
            discordBox:ClearFocus()
        end
        SaveDiscordChanges()
    end)

    feedbackText = profilePanel:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    feedbackText:SetPoint("RIGHT", saveBtn, "LEFT", -8, 0)
    feedbackText:SetTextColor(0.35, 0.90, 0.35)
    feedbackText:SetText("")

    mainLabel = profilePanel:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    mainLabel:SetPoint("TOPLEFT", profilePanel, "TOPLEFT", 10, -37)
    mainLabel:SetWidth(365)
    mainLabel:SetJustifyH("LEFT")
    mainLabel:SetWordWrap(false)

    setMainBtn = CreateActionButton(profilePanel, 152, 20, "Aktueller Char als Main", false)
    setMainBtn:SetPoint("TOPRIGHT", profilePanel, "TOPRIGHT", -10, -34)
    setMainBtn:SetScript("OnClick", function()
        if not ns.Sync then
            return
        end
        local own, _, currentPlayer = ns.Sync:GetOwnProfile()
        if currentPlayer == "" then
            return
        end
        local discordVal = discordBox and discordBox:GetText() or ""
        ns.Sync:UpdateOwnProfile(discordVal, currentPlayer, own and own.twinks)
        lastSyncedOwnUpdatedAt = nil
        RefreshOwnProfileUI(true)
        ShowFeedback("Main aktualisiert")
    end)

    twinksLabel = profilePanel:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    twinksLabel:SetPoint("TOPLEFT", profilePanel, "TOPLEFT", 10, -63)
    twinksLabel:SetWidth(385)
    twinksLabel:SetJustifyH("LEFT")
    twinksLabel:SetWordWrap(false)

    local resetTwinksBtn = CreateActionButton(profilePanel, 132, 18, "Twinks zurücksetzen", false)
    resetTwinksBtn:SetPoint("TOPRIGHT", profilePanel, "TOPRIGHT", -10, -60)
    resetTwinksBtn:SetScript("OnClick", function()
        if not ns.Sync then
            return
        end
        local _, _, currentPlayer = ns.Sync:GetOwnProfile()
        if currentPlayer == "" then
            return
        end
        local discordVal = discordBox and discordBox:GetText() or ""
        ns.Sync:UpdateOwnProfile(discordVal, currentPlayer, { currentPlayer })
        lastSyncedOwnUpdatedAt = nil
        RefreshOwnProfileUI(true)
        ShowFeedback("Twinks zurückgesetzt")
    end)
    resetTwinksBtn:SetScript("OnEnter", function(self)
        if not GameTooltip then
            return
        end
        GameTooltip:SetOwner(self, "ANCHOR_TOPLEFT")
        GameTooltip:ClearLines()
        GameTooltip:AddLine("Twinks zurücksetzen", 1, 0.85, 0.30)
        GameTooltip:AddLine("Setzt die eigene Twink-Liste und den Main auf den aktuell eingeloggten Charakter zurück.", 0.9, 0.9, 0.9, true)
        GameTooltip:Show()
    end)
    resetTwinksBtn:SetScript("OnLeave", function()
        if GameTooltip then
            GameTooltip:Hide()
        end
    end)

    local controlsY = -96

    local searchLabel = parent:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    searchLabel:SetPoint("TOPLEFT", parent, "TOPLEFT", 2, controlsY - 5)
    searchLabel:SetText("Suche:")
    searchLabel:SetTextColor(0.90, 0.90, 0.92)

    local searchBox = CreateFrame("EditBox", "AeternumMembersSearchBox", parent, "InputBoxTemplate")
    searchBox:SetSize(200, 22)
    searchBox:SetPoint("LEFT", searchLabel, "RIGHT", 10, 0)
    searchBox:SetAutoFocus(false)
    searchBox:SetMaxLetters(50)

    local searchPlaceholder = searchBox:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    searchPlaceholder:SetPoint("LEFT", searchBox, "LEFT", 4, 0)
    searchPlaceholder:SetText("Name, Twink oder Discord...")

    searchBox:SetScript("OnEditFocusGained", function()
        searchPlaceholder:Hide()
    end)

    searchBox:SetScript("OnEditFocusLost", function(self)
        if (self:GetText() or "") == "" then
            searchPlaceholder:Show()
        end
    end)

    searchBox:SetScript("OnTextChanged", function(self)
        local text = self:GetText() or ""
        if text == "" then
            searchPlaceholder:Show()
        else
            searchPlaceholder:Hide()
        end
        searchQuery = text
        RefreshList(true)
    end)

    searchBox:SetScript("OnEscapePressed", function(self)
        self:ClearFocus()
    end)

    local onlineCheck = CreateFrame("CheckButton", "AeternumMembersOnlineOnlyCheck", parent, "UICheckButtonTemplate")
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

    local listPanel = CreateFrame("Frame", nil, parent, panelTemplate)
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

    scrollFrame = CreateFrame("ScrollFrame", "AeternumMembersScrollFrame", listPanel, "UIPanelScrollFrameTemplate")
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
    emptyText:SetText("Keine passenden Profile gefunden.")
    emptyText:Hide()

    local rosterFrame = CreateFrame("Frame", nil, parent)
    rosterFrame:RegisterEvent("GUILD_ROSTER_UPDATE")
    rosterFrame:SetScript("OnEvent", function()
        if rootFrame and rootFrame:IsVisible() then
            RefreshList(false)
        end
    end)

    if type(ns.RegisterSyncListener) == "function" then
        ns:RegisterSyncListener(function()
            if rootFrame and rootFrame:IsVisible() then
                RefreshOwnProfileUI(false)
                RefreshList(false)
            end
        end)
    end

    RefreshOwnProfileUI(true)
    RefreshList(true)
end

local function OnShow()
    ns:RequestGuildRoster()
    RefreshOwnProfileUI(false)
    RefreshList(false)
end

ns:RegisterModule({
    id = "members",
    title = "Mitglieder",
    order = 20,
    Build = Build,
    OnShow = OnShow,
})
