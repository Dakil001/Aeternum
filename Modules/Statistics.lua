local _, ns = ...

-- Statistik: nur Zahlen, die sich exakt aus den vorhandenen Daten ergeben (Gildenliste und Berufsdaten)

local MAX_LEVEL = 60
local ROW_H = 20
local LABEL_PAD = 8
local COLS = 3
local GAP = 20

local rootFrame
local scrollFrame
local content
local cols = {}
local lastKey

local function NewColumn(parent, title)
    local col = { rows = {} }
    col.frame = CreateFrame("Frame", nil, parent)
    col.title = col.frame:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    col.title:SetPoint("TOPLEFT", col.frame, "TOPLEFT", 0, 0)
    col.title:SetText(title)
    col.title:SetTextColor(0.93, 0.94, 0.89)
    col.line = col.frame:CreateTexture(nil, "ARTWORK")
    col.line:SetTexture("Interface\\Buttons\\WHITE8x8")
    col.line:SetVertexColor(0.66, 0.70, 0.58, 0.55)
    col.line:SetHeight(ns:PixelSize(col.line))
    col.line:SetPoint("TOPLEFT", col.frame, "TOPLEFT", 0, -24)
    col.line:SetPoint("TOPRIGHT", col.frame, "TOPRIGHT", 0, -24)
    return col
end

local function GetRow(col, index)
    local row = col.rows[index]
    if row then
        return row
    end
    row = {}
    row.label = col.frame:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    row.label:SetJustifyH("LEFT")
    row.label:SetWordWrap(false)
    row.bar = col.frame:CreateTexture(nil, "ARTWORK")
    row.bar:SetTexture("Interface\\Buttons\\WHITE8x8")
    row.value = col.frame:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    row.value:SetJustifyH("RIGHT")
    row.value:SetWordWrap(false)
    col.rows[index] = row
    return row
end

-- Setzt eine Zeile: Bezeichnung, optional Balken (Anteil 0..1), Wert rechts
local function SetRow(col, index, label, valueText, fraction, r, g, b, colW, valueW)
    local valueSpace = valueW or 40
    local maxLabel = fraction and math.max(50, colW - valueSpace - 24) or math.max(50, colW - valueSpace - 8)
    local labelW = math.min(col.labelW or 110, maxLabel)
    local row = GetRow(col, index)
    local y = -32 - (index - 1) * ROW_H
    row.label:ClearAllPoints()
    row.label:SetPoint("TOPLEFT", col.frame, "TOPLEFT", 0, y - 3)
    row.label:SetWidth(labelW)
    row.label:SetText(label)
    row.label:SetTextColor(r or 0.87, g or 0.89, b or 0.83)

    row.value:ClearAllPoints()
    row.value:SetPoint("TOPRIGHT", col.frame, "TOPRIGHT", 0, y - 3)
    row.value:SetWidth(valueSpace)
    row.value:SetText(valueText or "")
    row.value:SetTextColor(0.87, 0.89, 0.83)
    row.label:Show()
    row.value:Show()

    if fraction then
        local maxW = math.max(10, colW - labelW - valueSpace - 12)
        row.bar:ClearAllPoints()
        row.bar:SetPoint("TOPLEFT", col.frame, "TOPLEFT", labelW + 6, y - 5)
        row.bar:SetHeight(10)
        row.bar:SetWidth(math.max(1, math.floor(maxW * math.min(1, math.max(0, fraction)))))
        row.bar:SetVertexColor(r or 0.66, g or 0.70, b or 0.58, 0.85)
        row.bar:Show()
    else
        row.bar:Hide()
    end
end

-- Breite der längsten Bezeichnung einer Spalte
local measureFs
local function SetLabelWidth(col, labels)
    measureFs = measureFs or rootFrame:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    measureFs:Hide()
    local widest = 60
    for _, text in ipairs(labels) do
        measureFs:SetText(text)
        local w = measureFs:GetStringWidth() or 0
        if w > widest then
            widest = w
        end
    end
    col.labelW = math.ceil(widest) + LABEL_PAD
end

local function HideRowsFrom(col, first)
    for i = first, #col.rows do
        local row = col.rows[i]
        row.label:Hide()
        row.value:Hide()
        row.bar:Hide()
    end
end

local function ColumnWidth()
    local width = (scrollFrame and scrollFrame:GetWidth()) or (rootFrame and rootFrame:GetWidth()) or 0
    return math.max(120, math.floor((width - 8 - (COLS - 1) * GAP) / COLS))
end

-- Zwei Reihen: oben Gilde/Klassen/Berufe, darunter Rang/Rolle/Discord
local function PositionColumns(colW, rowsA, rowsB)
    local heightA = 32 + rowsA * ROW_H
    local heightB = 32 + rowsB * ROW_H
    local offsetB = 4 + heightA + 18
    for i, col in ipairs(cols) do
        local idx = (i - 1) % COLS
        local y = (i <= COLS) and -4 or -offsetB
        col.frame:ClearAllPoints()
        col.frame:SetPoint("TOPLEFT", content, "TOPLEFT", 8 + idx * (colW + GAP), y)
        col.frame:SetSize(colW, (i <= COLS) and heightA or heightB)
    end
    local total = offsetB + heightB + 8
    content:SetWidth(math.max(1, colW * COLS + (COLS - 1) * GAP + 8))
    content:SetHeight(total)
end

local function Refresh(force)
    if not rootFrame or not rootFrame:IsVisible() then
        return
    end
    local roster = ns:GetRoster()
    local key = table.concat({
        ns.rosterVersion or 0, ns.syncVersion or 0, ns.clubVersion or 0,
        math.floor((scrollFrame and scrollFrame:GetWidth()) or rootFrame:GetWidth() or 0),
    }, ":")
    if not force and key == lastKey then
        return
    end
    lastKey = key
    local colW = ColumnWidth()

    -- Gilde & Klassen
    local total, online, maxLevel = 0, 0, 0
    local classCount, classOnline, classLocal = {}, {}, {}
    for _, name in ipairs(roster.names) do
        total = total + 1
        if roster.online[name] then
            online = online + 1
        end
        local level = roster.level[name]
        if type(level) == "number" and level >= MAX_LEVEL then
            maxLevel = maxLevel + 1
        end
        local token = roster.class[name]
        if type(token) == "string" then
            classCount[token] = (classCount[token] or 0) + 1
            if roster.online[name] then
                classOnline[token] = (classOnline[token] or 0) + 1
            end
            if not classLocal[token] then
                classLocal[token] = roster.classLocal[name]
            end
        end
    end

    local addonUsers = 0
    if type(AeternumDB) == "table" and type(AeternumDB.addonUsers) == "table" then
        for name in pairs(AeternumDB.addonUsers) do
            if ns:IsGuildMember(name) then
                addonUsers = addonUsers + 1
            end
        end
    end

    -- Spalte 2: Klassen (online)
    local tokens = {}
    local maxClass = 0
    for token, n in pairs(classCount) do
        tokens[#tokens + 1] = token
        if n > maxClass then
            maxClass = n
        end
    end
    table.sort(tokens, function(a, b)
        if classCount[a] ~= classCount[b] then
            return classCount[a] > classCount[b]
        end
        return a < b
    end)
    local c = cols[2]
    local classLabels = {}
    for i, token in ipairs(tokens) do
        classLabels[i] = classLocal[token] or token
    end
    SetLabelWidth(c, classLabels)
    for i, token in ipairs(tokens) do
        local r, gr, b = ns:GetClassColor(token, classLocal[token], 0.87, 0.89, 0.83)
        SetRow(c, i, classLabels[i], string.format("%d (%d)", classCount[token], classOnline[token] or 0),
            maxClass > 0 and classCount[token] / maxClass or 0, r, gr, b, colW, 56)
    end
    HideRowsFrom(c, #tokens + 1)

    -- Spalte 3: Berufe (Handwerker je Beruf, davon auf Max-Skill)
    local p = cols[3]
    local entries = (ns.Professions and ns.Professions:GetEntries()) or {}
    local meta = ns.ProfessionMeta or {}
    local maxSkill = ns.MAX_PROFESSION_SKILL or 300
    local list = {}
    local maxCrafters = 0
    local crafterNames = {}
    for profKey, group in pairs(entries) do
        local seen, n, atMax = {}, 0, 0
        for _, e in ipairs(group) do
            if type(e) == "table" and type(e.name) == "string" and not seen[e.name] then
                seen[e.name] = true
                n = n + 1
                crafterNames[e.name] = true
                local skill = tonumber(e.skill)
                if skill and skill >= maxSkill then
                    atMax = atMax + 1
                end
            end
        end
        if n > 0 then
            local m = meta[profKey]
            list[#list + 1] = {
                label = m and m.label or tostring(profKey),
                order = m and m.order or 999,
                count = n,
                atMax = atMax,
            }
            if n > maxCrafters then
                maxCrafters = n
            end
        end
    end
    table.sort(list, function(a, b)
        local la, lb = ns:LowerUTF8(a.label), ns:LowerUTF8(b.label)
        if la ~= lb then
            return la < lb
        end
        return a.order < b.order
    end)
    local profLabels = {}
    for i, item in ipairs(list) do
        profLabels[i] = item.label
    end
    SetLabelWidth(p, profLabels)
    for i, item in ipairs(list) do
        SetRow(p, i, item.label, string.format("%d (%d)", item.count, item.atMax),
            maxCrafters > 0 and item.count / maxCrafters or 0, nil, nil, nil, colW, 64)
    end
    HideRowsFrom(p, #list + 1)

    local crafters = 0
    for _ in pairs(crafterNames) do
        crafters = crafters + 1
    end

    -- Spalte 1: Gilde
    local g = cols[1]
    SetLabelWidth(g, { "Mitglieder", "Charaktere", "Online", "Stufe " .. MAX_LEVEL, "Mit Addon", "Handwerker" })
    local memberPlayerCount = type(ns.GetMemberPlayerCount) == "function" and ns:GetMemberPlayerCount() or nil
    SetRow(g, 1, "Mitglieder", memberPlayerCount and tostring(memberPlayerCount) or "-", nil, nil, nil, nil, colW, colW - g.labelW)
    SetRow(g, 2, "Charaktere", tostring(total), nil, nil, nil, nil, colW, colW - g.labelW)
    SetRow(g, 3, "Online", tostring(online), nil, nil, nil, nil, colW, colW - g.labelW)
    SetRow(g, 4, "Stufe " .. MAX_LEVEL, tostring(maxLevel), nil, nil, nil, nil, colW, colW - g.labelW)
    SetRow(g, 5, "Mit Addon", tostring(addonUsers), nil, nil, nil, nil, colW, colW - g.labelW)
    SetRow(g, 6, "Handwerker", tostring(crafters), nil, nil, nil, nil, colW, colW - g.labelW)
    HideRowsFrom(g, 7)

    -- Zweite Reihe: Rang, Rolle, Discord (je Mitglied = Spieler/Main)
    local memberItems = (type(ns.GetMemberItems) == "function" and ns:GetMemberItems()) or {}
    local memberCount = #memberItems

    local rankCount, rankIdx = {}, {}
    local roleCount = {}
    local withDiscord = 0
    for _, item in ipairs(memberItems) do
        if type(item.rank) == "string" and item.rank ~= "" then
            rankCount[item.rank] = (rankCount[item.rank] or 0) + 1
            if type(item.rankIndex) == "number" then
                rankIdx[item.rank] = item.rankIndex
            end
        end
        local role = (type(item.role) == "string" and item.role ~= "") and item.role or nil
        roleCount[role or "\1none"] = (roleCount[role or "\1none"] or 0) + 1
        if type(item.discord) == "string" and item.discord ~= "" then
            withDiscord = withDiscord + 1
        end
    end

    local ranks = {}
    local maxRank = 0
    for name, n in pairs(rankCount) do
        ranks[#ranks + 1] = name
        if n > maxRank then
            maxRank = n
        end
    end
    table.sort(ranks, function(a, b2)
        local ia, ib = rankIdx[a] or 999, rankIdx[b2] or 999
        if ia ~= ib then
            return ia < ib
        end
        return a < b2
    end)
    local rk = cols[4]
    SetLabelWidth(rk, ranks)
    for i, name in ipairs(ranks) do
        SetRow(rk, i, name, tostring(rankCount[name]), maxRank > 0 and rankCount[name] / maxRank or 0,
            nil, nil, nil, colW, 40)
    end
    HideRowsFrom(rk, #ranks + 1)

    local roles = {}
    local maxRole = 0
    for name, n in pairs(roleCount) do
        roles[#roles + 1] = name
        if n > maxRole then
            maxRole = n
        end
    end
    table.sort(roles, function(a, b2)
        if (a == "\1none") ~= (b2 == "\1none") then
            return b2 == "\1none"
        end
        if roleCount[a] ~= roleCount[b2] then
            return roleCount[a] > roleCount[b2]
        end
        return a < b2
    end)
    local rl = cols[5]
    local roleLabels = {}
    for i, name in ipairs(roles) do
        roleLabels[i] = name == "\1none" and "Keine Angabe" or name
    end
    SetLabelWidth(rl, roleLabels)
    for i, name in ipairs(roles) do
        SetRow(rl, i, roleLabels[i], tostring(roleCount[name]), maxRole > 0 and roleCount[name] / maxRole or 0,
            nil, nil, nil, colW, 40)
    end
    HideRowsFrom(rl, #roles + 1)

    local dc = cols[6]
    SetLabelWidth(dc, { "Eingetragen", "Nicht eingetragen" })
    SetRow(dc, 1, "Eingetragen", tostring(withDiscord),
        memberCount > 0 and withDiscord / memberCount or 0, nil, nil, nil, colW, 40)
    SetRow(dc, 2, "Nicht eingetragen", tostring(memberCount - withDiscord),
        memberCount > 0 and (memberCount - withDiscord) / memberCount or 0, nil, nil, nil, colW, 40)
    HideRowsFrom(dc, 3)

    local rowsA = math.max(#list, #tokens, 6)
    local rowsB = math.max(#ranks, #roles, 2)
    PositionColumns(colW, rowsA, rowsB)

    if ns.UI and type(ns.UI.SetHeaderStats) == "function" then
        ns.UI:SetHeaderStats("statistics", string.format("Charaktere: %d (%d online)", total, online))
    end
end

local function Build(parent)
    rootFrame = parent

    scrollFrame = CreateFrame("ScrollFrame", "AeternumStatisticsScrollFrame", parent, "UIPanelScrollFrameTemplate")
    scrollFrame:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, 0)
    scrollFrame:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", -26, 0)
    scrollFrame:EnableMouseWheel(true)
    scrollFrame:SetScript("OnMouseWheel", function(self, delta)
        local current = self:GetVerticalScroll() or 0
        local maxScroll = self:GetVerticalScrollRange() or 0
        local nextScroll = current - delta * ROW_H * 3
        if nextScroll < 0 then
            nextScroll = 0
        elseif nextScroll > maxScroll then
            nextScroll = maxScroll
        end
        self:SetVerticalScroll(nextScroll)
    end)
    content = CreateFrame("Frame", nil, scrollFrame)
    content:SetSize(1, 1)
    scrollFrame:SetScrollChild(content)

    local maxSkill = ns.MAX_PROFESSION_SKILL or 300
    cols[1] = NewColumn(content, "Gilde")
    cols[2] = NewColumn(content, "Klassen (online)")
    cols[3] = NewColumn(content, string.format("Berufe (Max %d)", maxSkill))
    cols[4] = NewColumn(content, "Rang")
    cols[5] = NewColumn(content, "Rolle")
    cols[6] = NewColumn(content, "Discord")

    parent:SetScript("OnSizeChanged", function()
        Refresh(true)
    end)

    ns:RegisterRosterListener(function()
        Refresh(false)
    end)
    if type(ns.RegisterSyncListener) == "function" then
        ns:RegisterSyncListener(function()
            Refresh(false)
        end)
    end
end

local function OnShow()
    ns:RequestGuildRoster()
    Refresh(true)
end

ns:RegisterModule({
    id = "statistics",
    title = "Statistik",
    order = 90,
    bottom = true, -- ganz unten, direkt über den Einstellungen
    Build = Build,
    OnShow = OnShow,
})
