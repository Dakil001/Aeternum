local _, ns = ...

local ROW_HEIGHT = 26
local MAX_TOOLTIP_PLAYERS = 15

local SIZE_FILTERS = {
    { key = "all", label = "Alle", size = nil, width = 48 },
    { key = "10", label = "10er", size = 10, width = 50 },
    { key = "20", label = "20er", size = 20, width = 50 },
    { key = "40", label = "40er", size = 40, width = 50 },
}

local rootFrame
local scrollFrame
local scrollChild
local headerFrame
local raidHeaderText
local bossHeaderText
local killsHeaderText
local playersHeaderText
local statusLeftText
local statusRightText
local emptyText

local filterButtons = {}
local rowPool = {}

local selectedSize = "all"
local searchQuery = ""
local currentAvailWidth = 854

local function ComputeLayout(availWidth)
    local w = (type(availWidth) == "number" and availWidth > 200) and availWidth or 854
    local raidW = math.floor(math.max(170, math.min(240, w * 0.28)))
    local killsW = 64
    local playersW = 64
    local sizeBadgeW = 46
    local bossX = 6 + raidW + 10
    local playersRight = 6
    local killsRight = playersRight + playersW + 10
    local rightEdgeX = w - killsRight - killsW - 10
    local bossW = math.max(120, rightEdgeX - bossX)
    return {
        availWidth = w,
        sizeBadgeW = sizeBadgeW,
        raidW = raidW,
        bossX = bossX,
        bossW = bossW,
        killsW = killsW,
        killsRight = killsRight,
        playersW = playersW,
        playersRight = playersRight,
    }
end

local function StyleSizeButton(btn, isActive)
    if isActive then
        btn.bg:SetVertexColor(0.30, 0.34, 0.31, 1)
        btn.bottomBorder:SetHeight(3)
        btn.bottomBorder:SetVertexColor(0.66, 0.70, 0.58, 1)
        btn.label:SetTextColor(0.93, 0.94, 0.89)
    else
        btn.bg:SetVertexColor(0.14, 0.17, 0.16, 1)
        btn.bottomBorder:SetHeight(ns:PixelSize(btn.bottomBorder))
        btn.bottomBorder:SetVertexColor(0.29, 0.33, 0.31, 0.80)
        btn.label:SetTextColor(0.64, 0.67, 0.60)
    end
end

local function UpdateSizeButtonStyles()
    for _, btn in ipairs(filterButtons) do
        StyleSizeButton(btn, btn.filterKey == selectedSize)
    end
end

local function CreateSizeButton(parent, opt)
    local btn = CreateFrame("Button", nil, parent)
    btn:SetSize(opt.width, 24)
    btn:RegisterForClicks("LeftButtonUp")

    btn.bg = btn:CreateTexture(nil, "BACKGROUND")
    btn.bg:SetTexture("Interface\\Buttons\\WHITE8x8")
    btn.bg:SetAllPoints(btn)

    local function BorderLine()
        local t = btn:CreateTexture(nil, "BORDER")
        t:SetTexture("Interface\\Buttons\\WHITE8x8")
        t:SetVertexColor(0.29, 0.33, 0.31, 0.80)
        return t
    end

    local top = BorderLine()
    local px = ns:PixelSize(top)
    top:SetHeight(px)
    top:SetPoint("TOPLEFT", btn, "TOPLEFT", 0, 0)
    top:SetPoint("TOPRIGHT", btn, "TOPRIGHT", 0, 0)

    local left = BorderLine()
    left:SetWidth(px)
    left:SetPoint("TOPLEFT", btn, "TOPLEFT", 0, 0)
    left:SetPoint("BOTTOMLEFT", btn, "BOTTOMLEFT", 0, 0)

    local right = BorderLine()
    right:SetWidth(px)
    right:SetPoint("TOPRIGHT", btn, "TOPRIGHT", 0, 0)
    right:SetPoint("BOTTOMRIGHT", btn, "BOTTOMRIGHT", 0, 0)

    btn.bottomBorder = btn:CreateTexture(nil, "BORDER")
    btn.bottomBorder:SetTexture("Interface\\Buttons\\WHITE8x8")
    btn.bottomBorder:SetPoint("BOTTOMLEFT", btn, "BOTTOMLEFT", 0, 0)
    btn.bottomBorder:SetPoint("BOTTOMRIGHT", btn, "BOTTOMRIGHT", 0, 0)

    local hl = btn:CreateTexture(nil, "HIGHLIGHT")
    hl:SetTexture("Interface\\Buttons\\WHITE8x8")
    hl:SetVertexColor(1, 1, 1, 0.08)
    hl:SetAllPoints(btn)

    btn.label = btn:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    btn.label:SetPoint("CENTER", btn, "CENTER", 0, 0)
    btn.label:SetText(opt.label)
    btn.filterKey = opt.key

    return btn
end

local function CollectFilteredBosses()
    local blizz = type(ns.BlizzData) == "table" and ns.BlizzData or nil
    local raids = (blizz and type(blizz.raids) == "table") and blizz.raids or {}
    local q = ns:LowerUTF8((searchQuery or ""):match("^%s*(.-)%s*$") or "")
    local wantedSize = tonumber(selectedSize)

    local entries = {}
    local totalBosses = 0

    for _, raid in ipairs(raids) do
        if type(raid) == "table" and type(raid.bosses) == "table" then
            local rName = tostring(raid.name or "")
            local rSize = tonumber(raid.size) or 0
            local rSizeLabel = rSize > 0 and (tostring(rSize) .. "er") or ""
            local rNameLow = ns:LowerUTF8(rName)
            local rSizeLow = ns:LowerUTF8(rSizeLabel)
            local sizeMatches = (not wantedSize) or (rSize == wantedSize)

            for _, boss in ipairs(raid.bosses) do
                if type(boss) == "table" then
                    totalBosses = totalBosses + 1
                    if sizeMatches then
                        local bName = tostring(boss.name or "")
                        local bPlayers = type(boss.players) == "table" and boss.players or {}
                        local match = true

                        if q ~= "" then
                            match = false
                            if rNameLow:find(q, 1, true)
                                or rSizeLow:find(q, 1, true)
                                or ns:LowerUTF8(bName):find(q, 1, true)
                            then
                                match = true
                            else
                                for _, pl in ipairs(bPlayers) do
                                    if type(pl) == "table" and ns:LowerUTF8(tostring(pl.name or "")):find(q, 1, true) then
                                        match = true
                                        break
                                    end
                                end
                            end
                        end

                        if match then
                            entries[#entries + 1] = {
                                raidId = tonumber(raid.id) or 0,
                                raidName = rName,
                                size = rSize,
                                sizeLabel = rSizeLabel ~= "" and ("[" .. rSizeLabel .. "]") or "",
                                bossId = tonumber(boss.id) or 0,
                                bossName = bName,
                                totalKills = tonumber(boss.totalKills) or 0,
                                players = bPlayers,
                            }
                        end
                    end
                end
            end
        end
    end

    local generatedAt = blizz and tonumber(blizz.generatedAt) or nil
    return entries, totalBosses, generatedAt
end

local function FormatGeneratedTimestamp(ts)
    if type(ts) == "number" and ts > 0 and type(date) == "function" then
        local ok, formatted = pcall(date, "%d.%m.%Y %H:%M", ts)
        if ok and type(formatted) == "string" and formatted ~= "" then
            return "Stand: " .. formatted
        end
    end
    return "Stand: —"
end

local function GetOrCreateRow(index)
    local row = rowPool[index]
    if row then
        return row
    end

    row = CreateFrame("Button", nil, scrollChild)
    row:SetHeight(ROW_HEIGHT)
    row:SetPoint("TOPLEFT", scrollChild, "TOPLEFT", 0, -((index - 1) * ROW_HEIGHT))
    row:SetPoint("TOPRIGHT", scrollChild, "TOPRIGHT", 0, -((index - 1) * ROW_HEIGHT))
    row:EnableMouse(true)

    row.bg = row:CreateTexture(nil, "BACKGROUND")
    row.bg:SetTexture("Interface\\Buttons\\WHITE8x8")
    row.bg:SetAllPoints(row)
    row.bg:SetVertexColor(0.46, 0.53, 0.47, 0.00)

    row.sepLine = row:CreateTexture(nil, "BORDER")
    row.sepLine:SetTexture("Interface\\Buttons\\WHITE8x8")
    row.sepLine:SetVertexColor(0.55, 0.60, 0.52, 0.28)
    row.sepLine:SetHeight(ns:PixelSize(row.sepLine))
    row.sepLine:SetPoint("BOTTOMLEFT", row, "BOTTOMLEFT", 0, 0)
    row.sepLine:SetPoint("BOTTOMRIGHT", row, "BOTTOMRIGHT", 0, 0)

    local highlight = row:CreateTexture(nil, "HIGHLIGHT")
    highlight:SetTexture("Interface\\Buttons\\WHITE8x8")
    highlight:SetVertexColor(0.66, 0.70, 0.58, 0.12)
    highlight:SetAllPoints(row)

    row.sizeText = row:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    row.sizeText:SetPoint("LEFT", row, "LEFT", 6, 0)
    row.sizeText:SetJustifyH("LEFT")
    row.sizeText:SetWordWrap(false)
    row.sizeText:SetTextColor(0.72, 0.77, 0.63)

    row.raidText = row:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    row.raidText:SetJustifyH("LEFT")
    row.raidText:SetWordWrap(false)
    row.raidText:SetTextColor(0.75, 0.78, 0.70)

    row.bossText = row:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    row.bossText:SetJustifyH("LEFT")
    row.bossText:SetWordWrap(false)
    row.bossText:SetTextColor(0.87, 0.89, 0.83)

    row.killsText = row:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    row.killsText:SetJustifyH("RIGHT")
    row.killsText:SetWordWrap(false)
    row.killsText:SetTextColor(0.93, 0.94, 0.89)

    row.playersText = row:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    row.playersText:SetJustifyH("RIGHT")
    row.playersText:SetWordWrap(false)
    row.playersText:SetTextColor(0.75, 0.78, 0.70)

    row:SetScript("OnEnter", function(self)
        local entry = self.entry
        if not entry or not GameTooltip then
            return
        end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:ClearLines()
        GameTooltip:AddLine(entry.bossName, 0.93, 0.94, 0.89)
        GameTooltip:AddLine(
            string.format("%s %s · %d Kills (%d Gildis)", entry.sizeLabel, entry.raidName, entry.totalKills, #entry.players),
            0.72, 0.77, 0.63
        )

        local totalPlayers = #entry.players
        if totalPlayers > 0 then
            GameTooltip:AddLine(" ")
            local limit = math.min(totalPlayers, MAX_TOOLTIP_PLAYERS)
            for idx = 1, limit do
                local pl = entry.players[idx]
                if type(pl) == "table" then
                    local pname = tostring(pl.name or "")
                    local pkills = tonumber(pl.kills) or 0
                    local r, g, b = ns:GetClassColor(pl.class, nil, 0.87, 0.89, 0.83)
                    local rightTxt = string.format("%d %s", pkills, pkills == 1 and "Kill" or "Kills")
                    local lk = tonumber(pl.lastKill)
                    if lk and lk > 0 and type(date) == "function" then
                        local ok, dstr = pcall(date, "%d.%m.%Y", lk)
                        if ok and type(dstr) == "string" and dstr ~= "" then
                            rightTxt = rightTxt .. " · " .. dstr
                        end
                    end
                    GameTooltip:AddDoubleLine(pname, rightTxt, r, g, b, 0.80, 0.83, 0.76)
                end
            end
            if totalPlayers > MAX_TOOLTIP_PLAYERS then
                GameTooltip:AddLine(
                    string.format("... und %d weitere", totalPlayers - MAX_TOOLTIP_PLAYERS),
                    0.66, 0.70, 0.58
                )
            end
        end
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

local function UpdateHeaders(layout)
    if raidHeaderText then
        raidHeaderText:ClearAllPoints()
        raidHeaderText:SetPoint("LEFT", headerFrame, "LEFT", 6, 0)
        raidHeaderText:SetWidth(layout.raidW)
    end
    if bossHeaderText then
        bossHeaderText:ClearAllPoints()
        bossHeaderText:SetPoint("LEFT", headerFrame, "LEFT", layout.bossX, 0)
        bossHeaderText:SetWidth(layout.bossW)
    end
    if killsHeaderText then
        killsHeaderText:ClearAllPoints()
        killsHeaderText:SetPoint("RIGHT", headerFrame, "RIGHT", -layout.killsRight, 0)
        killsHeaderText:SetWidth(layout.killsW)
    end
    if playersHeaderText then
        playersHeaderText:ClearAllPoints()
        playersHeaderText:SetPoint("RIGHT", headerFrame, "RIGHT", -layout.playersRight, 0)
        playersHeaderText:SetWidth(layout.playersW)
    end
end

local function RefreshList(resetScroll)
    if not scrollChild then
        return
    end

    local layout = ComputeLayout(currentAvailWidth)
    UpdateHeaders(layout)

    local entries, totalBosses, generatedAt = CollectFilteredBosses()
    local count = #entries

    for idx, entry in ipairs(entries) do
        local row = GetOrCreateRow(idx)
        row.entry = entry
        row.bg:SetVertexColor(0.46, 0.53, 0.47, (idx % 2 == 0) and 0.05 or 0.00)

        row.sizeText:SetWidth(layout.sizeBadgeW)
        row.sizeText:SetText(entry.sizeLabel)

        local raidNameX = 6 + layout.sizeBadgeW + 2
        local raidNameW = math.max(80, layout.raidW - layout.sizeBadgeW - 4)
        row.raidText:ClearAllPoints()
        row.raidText:SetPoint("LEFT", row, "LEFT", raidNameX, 0)
        row.raidText:SetWidth(raidNameW)
        row.raidText:SetText(ns:TruncateUTF8(entry.raidName, math.max(14, math.floor(raidNameW / 6.5))))

        row.bossText:ClearAllPoints()
        row.bossText:SetPoint("LEFT", row, "LEFT", layout.bossX, 0)
        row.bossText:SetWidth(layout.bossW)
        row.bossText:SetText(ns:TruncateUTF8(entry.bossName, math.max(16, math.floor(layout.bossW / 6.5))))

        row.killsText:ClearAllPoints()
        row.killsText:SetPoint("RIGHT", row, "RIGHT", -layout.killsRight, 0)
        row.killsText:SetWidth(layout.killsW)
        row.killsText:SetText(tostring(entry.totalKills))

        row.playersText:ClearAllPoints()
        row.playersText:SetPoint("RIGHT", row, "RIGHT", -layout.playersRight, 0)
        row.playersText:SetWidth(layout.playersW)
        row.playersText:SetText(tostring(#entry.players))

        row:Show()
    end

    for idx = count + 1, #rowPool do
        rowPool[idx].entry = nil
        rowPool[idx]:Hide()
    end

    scrollChild:SetHeight(math.max(1, count * ROW_HEIGHT))

    if emptyText then
        if totalBosses == 0 then
            emptyText:SetText("Noch keine Raid-Daten geladen.")
            emptyText:Show()
        elseif count == 0 then
            emptyText:SetText("Keine passenden Bosse gefunden.")
            emptyText:Show()
        else
            emptyText:Hide()
        end
    end

    if statusLeftText then
        statusLeftText:SetText(FormatGeneratedTimestamp(generatedAt))
    end
    if statusRightText then
        if totalBosses == 0 then
            statusRightText:SetText("0 Bosse angezeigt")
        elseif count == totalBosses then
            statusRightText:SetText(string.format("%d Bosse angezeigt", count))
        else
            statusRightText:SetText(string.format("%d von %d Bossen angezeigt", count, totalBosses))
        end
    end

    if ns.UI and type(ns.UI.SetHeaderStats) == "function" then
        if totalBosses > 0 then
            ns.UI:SetHeaderStats("achievements", string.format("%d Bosse erfasst", totalBosses))
        else
            ns.UI:SetHeaderStats("achievements", "")
        end
    end

    if scrollFrame then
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
end

local function Build(parent)
    rootFrame = parent

    local controlsY = -8
    local prevControl

    for _, opt in ipairs(SIZE_FILTERS) do
        local btn = CreateSizeButton(parent, opt)
        if not prevControl then
            btn:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, controlsY)
        else
            btn:SetPoint("LEFT", prevControl, "RIGHT", 4, 0)
        end
        btn:SetScript("OnClick", function(self)
            selectedSize = self.filterKey
            if type(ns.SetFilterString) == "function" then
                ns:SetFilterString("achievements", "size", selectedSize ~= "all" and selectedSize or nil)
            end
            UpdateSizeButtonStyles()
            RefreshList(true)
        end)
        filterButtons[#filterButtons + 1] = btn
        prevControl = btn
    end

    if type(ns.GetFilterString) == "function" then
        local savedSize = ns:GetFilterString("achievements", "size")
        if savedSize == "10" or savedSize == "20" or savedSize == "40" then
            selectedSize = savedSize
        end
    end
    UpdateSizeButtonStyles()

    local searchLabel = parent:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    searchLabel:SetPoint("LEFT", prevControl, "RIGHT", 16, 0)
    searchLabel:SetText("Suche:")
    searchLabel:SetTextColor(0.87, 0.89, 0.83)

    local searchBox = CreateFrame("EditBox", "AeternumAchievementsSearchBox", parent, "InputBoxTemplate")
    searchBox:SetSize(220, 24)
    searchBox:SetPoint("LEFT", searchLabel, "RIGHT", 8, 0)
    searchBox:SetAutoFocus(false)
    searchBox:SetMaxLetters(50)

    local placeholder = searchBox:CreateFontString(nil, "ARTWORK", "GameFontDisable")
    placeholder:SetPoint("LEFT", searchBox, "LEFT", 4, 0)
    placeholder:SetText("Raid, Boss oder Spieler...")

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

    local listTemplate = BackdropTemplateMixin and "BackdropTemplate" or nil
    local listPanel = CreateFrame("Frame", nil, parent, listTemplate)
    listPanel:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, controlsY - 34)
    listPanel:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", 0, 22)

    if type(listPanel.SetBackdrop) == "function" then
        listPanel:SetBackdrop({
            bgFile = "Interface\\Buttons\\WHITE8x8",
            edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
            tile = true,
            tileSize = 16,
            edgeSize = 16,
            insets = { left = 4, right = 4, top = 4, bottom = 4 },
        })
        listPanel:SetBackdropColor(0.09, 0.11, 0.10, ns.UI:GetOpacity())
        ns.UI:RegisterBackdrop(listPanel, 0.09, 0.11, 0.10)
        listPanel:SetBackdropBorderColor(0.29, 0.33, 0.31, 0.90)
    end

    local HEADER_HEIGHT = 20
    headerFrame = CreateFrame("Frame", nil, listPanel)
    headerFrame:SetPoint("TOPLEFT", listPanel, "TOPLEFT", 6, -6)
    headerFrame:SetPoint("TOPRIGHT", listPanel, "TOPRIGHT", -28, -6)
    headerFrame:SetHeight(HEADER_HEIGHT)

    local function HeaderText(text, justify)
        local fs = headerFrame:CreateFontString(nil, "ARTWORK", "GameFontNormal")
        fs:SetJustifyH(justify or "LEFT")
        fs:SetWordWrap(false)
        fs:SetText(text)
        fs:SetTextColor(0.66, 0.70, 0.58)
        return fs
    end

    raidHeaderText = HeaderText("Raid", "LEFT")
    bossHeaderText = HeaderText("Boss", "LEFT")
    killsHeaderText = HeaderText("Kills", "RIGHT")
    playersHeaderText = HeaderText("Gildis", "RIGHT")

    local headerLine = listPanel:CreateTexture(nil, "ARTWORK")
    headerLine:SetTexture("Interface\\Buttons\\WHITE8x8")
    headerLine:SetVertexColor(0.29, 0.33, 0.31, 0.75)
    headerLine:SetHeight(ns:PixelSize(headerLine))
    headerLine:SetPoint("TOPLEFT", headerFrame, "BOTTOMLEFT", 0, -1)
    headerLine:SetPoint("TOPRIGHT", headerFrame, "BOTTOMRIGHT", 0, -1)

    scrollFrame = CreateFrame("ScrollFrame", "AeternumAchievementsScrollFrame", listPanel, "UIPanelScrollFrameTemplate")
    scrollFrame:SetPoint("TOPLEFT", listPanel, "TOPLEFT", 6, -6 - HEADER_HEIGHT - 3)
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
    scrollChild:SetSize(currentAvailWidth, 1)
    scrollFrame:SetScrollChild(scrollChild)
    scrollFrame:SetScript("OnSizeChanged", function(_, width)
        if width and width > 0 then
            local rounded = math.floor(width + 0.5)
            scrollChild:SetWidth(rounded)
            if rounded ~= currentAvailWidth then
                currentAvailWidth = rounded
                RefreshList(false)
            end
        end
    end)

    emptyText = listPanel:CreateFontString(nil, "ARTWORK", "GameFontDisable")
    emptyText:SetPoint("CENTER", listPanel, "CENTER", -10, 0)
    emptyText:SetText("Noch keine Raid-Daten geladen.")
    emptyText:Hide()

    statusLeftText = parent:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    statusLeftText:SetPoint("BOTTOMLEFT", parent, "BOTTOMLEFT", 2, 2)
    statusLeftText:SetJustifyH("LEFT")
    statusLeftText:SetTextColor(0.66, 0.70, 0.58)

    statusRightText = parent:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    statusRightText:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", -4, 2)
    statusRightText:SetJustifyH("RIGHT")
    statusRightText:SetTextColor(0.75, 0.78, 0.70)

    ns:RegisterUIReset(function()
        selectedSize = "all"
        UpdateSizeButtonStyles()
        RefreshList(true)
    end)

    RefreshList(true)
end

local function OnShow()
    if scrollFrame then
        local w = math.floor((scrollFrame:GetWidth() or 0) + 0.5)
        if w > 0 then
            currentAvailWidth = w
            scrollChild:SetWidth(w)
        end
    end
    RefreshList(false)
end

ns:RegisterModule({
    id = "achievements",
    title = "Erfolge",
    order = 30,
    Build = Build,
    OnShow = OnShow,
})
