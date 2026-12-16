local _, ns = ...

local ROW_HEIGHT = 28

local MAX_CELLS = 3
local NAME_X = 26
local ADDON_ICON_SIZE = 16
local CELL_ICON_SIZE = 16
local CELL_BUTTON_SIZE = 14
local CELL_SKILL_WIDTH = 34
local CELL_MAXICON_SIZE = 14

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
    cooking = {
        label = "Kochen",
        icon = "Interface\\Icons\\INV_Misc_Food_15",
        order = 10,
    },
}

ns.ProfessionMeta = PROFESSIONS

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

local rootFrame
local classDropdown
local scrollFrame
local scrollChild
local statusText
local emptyText
local rowPool = {}

local headerFrame
local nameHeaderText
local addonHeaderBtn
local specHeaderText
local headerGroups = {}
local sortButtons = { prof = {}, skill = {}, spec = nil }

local selectedProfession = "all"
local searchQuery = ""
local classFilter = nil
local sortKey = nil
local sortAsc = true
local onlineOnly = false
local maxSkillOnly = true
local lastRenderKey = nil
local currentAvailWidth = 854

local function Msg(text)
    if DEFAULT_CHAT_FRAME then
        DEFAULT_CHAT_FRAME:AddMessage("|cff00ccffAeternum:|r " .. tostring(text))
    end
end

local function WhisperPlayer(player)
    if player and type(player.name) == "string" and player.name ~= "" and type(ChatFrame_SendTell) == "function" then
        ChatFrame_SendTell(player.name)
    end
end

local function OpenProfessionWindow(player, entry)
    if not player or not entry or not ns.Professions then
        return
    end
    if not ns.Professions:HasRecipeWindow(entry.profKey) then
        return
    end
    if not entry.hasLink then
        if not player.addonSeen then
            Msg(player.name .. " hat das Aeternum-Addon bisher nicht gemeldet (nicht gesehen).")
        elseif not player.addonCraft then
            Msg(player.name .. " hat das Addon, aber noch keine Berufe gemeldet (ältere Version ohne Berufe-Funktion?).")
        else
            Msg(player.name .. " hat für " .. entry.profLabel .. " noch keinen Rezept-Link gemeldet (Berufefenster muss einmal geöffnet werden).")
        end
        return
    end
    ns.Professions:OpenRecipes(player.name, entry.profKey, player.isOnline)
end

local function ComputeLayout(availWidth)
    local w = (type(availWidth) == "number" and availWidth > 200) and availWidth or 854
    local nameW = math.floor(math.max(170, math.min(250, w * 0.25)))
    local cellsX = NAME_X + nameW + 10
    local cellsW = math.max(300, w - cellsX - 4)
    local singleProf = selectedProfession ~= "all"
    local colW = singleProf and math.min(280, math.floor(cellsW * 0.48)) or math.floor(cellsW / MAX_CELLS)
    local specX = cellsX + colW + 14
    local specW = math.max(100, w - specX - 8)
    return {
        availWidth = w,
        nameW = nameW,
        cellsX = cellsX,
        cellsW = cellsW,
        colW = colW,
        singleProf = singleProf,
        specX = specX,
        specW = specW,
    }
end

local function CreateCell(row)
    local cell = CreateFrame("Button", nil, row)
    cell:SetHeight(ROW_HEIGHT)
    cell:RegisterForClicks("LeftButtonUp", "RightButtonUp")

    local cellHighlight = cell:CreateTexture(nil, "HIGHLIGHT")
    cellHighlight:SetTexture("Interface\\Buttons\\WHITE8x8")
    cellHighlight:SetVertexColor(0.66, 0.70, 0.58, 0.12)
    cellHighlight:SetAllPoints(cell)

    cell:SetScript("OnEnter", function(self)
        row.hoverEntry = self.entry
        local onEnter = row:GetScript("OnEnter")
        if onEnter then
            onEnter(row)
        end
    end)
    cell:SetScript("OnLeave", function()
        row.hoverEntry = nil
        if GameTooltip then
            GameTooltip:Hide()
        end
    end)
    cell:SetScript("OnClick", function(self, button)
        if button == "RightButton" then
            OpenProfessionWindow(row.player, self.entry)
        else
            WhisperPlayer(row.player)
        end
    end)

    cell.icon = cell:CreateTexture(nil, "ARTWORK")
    cell.icon:SetSize(CELL_ICON_SIZE, CELL_ICON_SIZE)
    cell.icon:SetPoint("LEFT", cell, "LEFT", 0, 0)
    cell.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

    cell.label = cell:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    cell.label:SetPoint("LEFT", cell.icon, "RIGHT", 4, 0)
    cell.label:SetJustifyH("LEFT")
    cell.label:SetWordWrap(false)
    cell.label:SetTextColor(0.87, 0.89, 0.83)

    local btn = CreateFrame("Button", nil, cell)
    btn:SetSize(CELL_BUTTON_SIZE, CELL_BUTTON_SIZE)
    btn:SetPoint("RIGHT", cell, "RIGHT", -2, 0)
    btn:RegisterForClicks("LeftButtonUp")
    btn.icon = btn:CreateTexture(nil, "ARTWORK")
    btn.icon:SetAllPoints(btn)
    btn.icon:SetTexture("Interface\\Icons\\INV_Scroll_03")
    btn.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

    local btnHighlight = btn:CreateTexture(nil, "HIGHLIGHT")
    btnHighlight:SetTexture("Interface\\Buttons\\WHITE8x8")
    btnHighlight:SetVertexColor(1, 1, 1, 0.20)
    btnHighlight:SetAllPoints(btn)
    cell.btn = btn

    cell.skill = cell:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    cell.skill:SetPoint("RIGHT", btn, "LEFT", -2, 0)
    cell.skill:SetWidth(CELL_SKILL_WIDTH)
    cell.skill:SetJustifyH("RIGHT")
    cell.skill:SetWordWrap(false)
    cell.skill:SetTextColor(0.87, 0.89, 0.83)

    cell.maxIcon = cell:CreateTexture(nil, "ARTWORK")
    cell.maxIcon:SetSize(CELL_MAXICON_SIZE, CELL_MAXICON_SIZE)
    cell.maxIcon:SetPoint("RIGHT", btn, "LEFT", -4, 0)
    cell.maxIcon:SetTexture("Interface\\RaidFrame\\ReadyCheck-Ready")

    btn:SetScript("OnClick", function(self)
        local player = row.player
        local entry = cell.entry
        if player and entry and self.canOpen and ns.Professions then
            ns.Professions:OpenRecipes(player.name, entry.profKey, player.isOnline)
        end
    end)
    btn:SetScript("OnEnter", function(self)
        local player = row.player
        local entry = cell.entry
        if not player or not entry or not GameTooltip then
            return
        end
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        GameTooltip:ClearLines()
        GameTooltip:AddLine("Rezepte anzeigen", 0.72, 0.77, 0.63)
        if self.canOpen then
            GameTooltip:AddLine(player.name .. " – " .. entry.profLabel, 1, 1, 1)
        else
            GameTooltip:AddLine("Offline – Rezept-Link wurde noch nicht geladen", 0.80, 0.80, 0.80)
        end
        GameTooltip:Show()
    end)
    btn:SetScript("OnLeave", function()
        if GameTooltip then
            GameTooltip:Hide()
        end
    end)

    return cell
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
    row:RegisterForClicks("LeftButtonUp")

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

    row.onlineDot = row:CreateTexture(nil, "ARTWORK")
    row.onlineDot:SetSize(14, 14)
    row.onlineDot:SetPoint("LEFT", row, "LEFT", 6, 0)

    row.nameText = row:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    row.nameText:SetPoint("LEFT", row, "LEFT", NAME_X, 0)
    row.nameText:SetJustifyH("LEFT")
    row.nameText:SetWordWrap(false)

    row.addonIcon = row:CreateTexture(nil, "ARTWORK")
    row.addonIcon:SetSize(ADDON_ICON_SIZE, ADDON_ICON_SIZE)
    row.addonIcon:SetTexture("Interface\\AddOns\\Aeternum\\Media\\Emblem.tga")

    row.addonHit = CreateFrame("Button", nil, row)
    row.addonHit:SetAllPoints(row.addonIcon)
    row.addonHit:RegisterForClicks("LeftButtonUp")
    row.addonHit:SetScript("OnEnter", function()
        if row.player and row.player.addonSeen then
            ns.UI:ShowAddonTooltip(row.addonHit, { row.player.name })
        end
    end)
    row.addonHit:SetScript("OnLeave", function()
        ns.UI:HideAddonTooltip()
    end)
    row.addonHit:SetScript("OnClick", function(_, button)
        if button == "LeftButton" then
            WhisperPlayer(row.player)
        end
    end)

    row.cells = {}
    for i = 1, MAX_CELLS do
        row.cells[i] = CreateCell(row)
    end

    row.specText = row:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    row.specText:SetPoint("RIGHT", row, "RIGHT", -8, 0)
    row.specText:SetJustifyH("LEFT")
    row.specText:SetWordWrap(false)
    row.specText:SetTextColor(0.75, 0.78, 0.70)
    row.specText:Hide()

    row:SetScript("OnClick", function(self, button)
        if button == "LeftButton" then
            WhisperPlayer(self.player)
        end
    end)

    row:SetScript("OnEnter", function(self)
        local player = self.player
        if not player or not GameTooltip then
            return
        end
        local r, g, b = ns:GetClassColor(player.class)

        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:ClearLines()
        GameTooltip:AddLine(player.name, r, g, b)
        for _, entry in ipairs(player.profs) do
            local line = entry.skillKnown
                and string.format("%s (%d/%d)", entry.profLabel, entry.skill, entry.maxSkill)
                or entry.profLabel
            if entry.atMax then
                line = line .. " – Maximalskill"
            end
            if entry.spec ~= "" then
                line = line .. " – " .. entry.spec
            end
            GameTooltip:AddLine(line, 1, 1, 1)
            if entry.source == "live" then
                GameTooltip:AddLine("   Quelle: Live-Meldung (Addon)", 0.55, 0.85, 0.55)
            elseif entry.source == "club" then
                GameTooltip:AddLine("   Quelle: Server (nur Beruf, ohne Skill)", 0.55, 0.75, 0.95)
            else
                GameTooltip:AddLine("   Quelle: Datenbestand", 0.65, 0.65, 0.65)
            end
        end

        if player.addonSeen then
            if player.isSelf then
                GameTooltip:AddLine("Aeternum-Addon: ja (du)", 0.66, 0.70, 0.58)
            elseif type(date) == "function" and player.addonSeen > 0 then
                GameTooltip:AddLine("Aeternum-Addon: ja (zuletzt gesehen " .. date("%d.%m.%Y", player.addonSeen) .. ")", 0.66, 0.70, 0.58)
            else
                GameTooltip:AddLine("Aeternum-Addon: ja", 0.66, 0.70, 0.58)
            end
            if not player.isSelf and not player.addonCraft then
                GameTooltip:AddLine("   hat bisher keine Berufe gemeldet", 0.80, 0.80, 0.80)
            end
        else
            GameTooltip:AddLine("Aeternum-Addon: nicht gesehen", 0.65, 0.65, 0.65)
        end

        if player.isOnline then
            GameTooltip:AddLine("Status: Online", 0.25, 0.90, 0.25)
        else
            GameTooltip:AddLine("Status: Offline", 0.65, 0.65, 0.65)
        end
        GameTooltip:AddLine("Linksklick zum Anflüstern", 0.72, 0.77, 0.63)

        local hovered = self.hoverEntry
        if hovered and hovered.hasLink and ns.Professions and ns.Professions:HasRecipeWindow(hovered.profKey) then
            GameTooltip:AddLine("Rechtsklick: Rezepte anzeigen", 0.72, 0.77, 0.63)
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

local function GetCraftersData()
    if ns.Professions and type(ns.Professions.GetEntries) == "function" then
        return ns.Professions:GetEntries()
    end
    return ns.Data and ns.Data.crafters
end

local function CountTotalCrafters(craftersData)
    if type(craftersData) ~= "table" then
        return 0
    end
    local seen = {}
    local total = 0
    for _, entries in pairs(craftersData) do
        if type(entries) == "table" then
            for _, e in ipairs(entries) do
                if type(e) == "table" and type(e.name) == "string" and e.name ~= "" and not seen[e.name] then
                    seen[e.name] = true
                    total = total + 1
                end
            end
        end
    end
    return total
end

local function UpdateCraftersHeaderStat()
    if not ns.UI or type(ns.UI.SetHeaderStats) ~= "function" then
        return
    end
    local total = CountTotalCrafters(GetCraftersData())
    ns.UI:SetHeaderStats("crafters", string.format("Handwerker gesamt: %d", total))
end

local function IsSortKeyVisible(key)
    if not key then
        return false
    end
    if key == "name" then
        return true
    end
    local singleProf = selectedProfession ~= "all"
    if key == "spec" then
        return singleProf
    end
    local kind, col = key:match("^(%a+)(%d)$")
    local colNum = tonumber(col)
    if not colNum or colNum < 1 or colNum > MAX_CELLS then
        return false
    end
    if singleProf and colNum > 1 then
        return false
    end
    if kind == "skill" and maxSkillOnly then
        return false
    end
    return kind == "prof" or kind == "skill"
end

local function SanitizeSortKey()
    if sortKey and not IsSortKeyVisible(sortKey) then
        sortKey = nil
        sortAsc = true
        ns:SetFilterString("crafters", "sortKey", nil)
        ns:SetFilter("crafters", "sortAsc", true)
    end
end

local function CollectFilteredEntries()
    local results = {}
    local craftersData = GetCraftersData()
    if type(craftersData) ~= "table" then
        return results, 0
    end

    local totalUnique = CountTotalCrafters(craftersData)
    local onlineMembers = ns:GetOnlineGuildMembers()
    local guildClasses = ns:GetGuildClasses()
    local needle = ns:LowerUTF8((searchQuery or ""):match("^%s*(.-)%s*$"))
    local maxThreshold = ns.MAX_PROFESSION_SKILL or 300
    local players = {}

    local function ProcessProfession(profKey, entries)
        if type(entries) ~= "table" then
            return
        end
        local profMeta = GetProfessionMeta(profKey)
        for _, entry in ipairs(entries) do
            if type(entry) == "table" and type(entry.name) == "string" and entry.name ~= "" then
                local isOnline = onlineMembers[entry.name] == true
                local skillNum = tonumber(entry.skill)
                local entryAtMax = skillNum ~= nil and skillNum >= maxThreshold
                local classOk = true
                if classFilter then
                    classOk = (guildClasses[entry.name] or entry.class) == classFilter
                end
                if classOk and (not onlineOnly or isOnline) and (not maxSkillOnly or entryAtMax) then
                    local player = players[entry.name]
                    if not player then
                        player = {
                            name = entry.name,
                            nameLower = ns:LowerUTF8(entry.name),
                            class = entry.class,
                            isOnline = isOnline,
                            profs = {},
                        }
                        if ns.Professions and type(ns.Professions.GetAddonLastSeen) == "function" then
                            player.addonSeen, player.isSelf = ns.Professions:GetAddonLastSeen(entry.name)
                            player.addonCraft = ns.Professions:HasProfessionReport(entry.name)
                        end
                        players[entry.name] = player
                    end
                    if not player.class then
                        player.class = entry.class
                    end
                    table.insert(player.profs, {
                        profKey = profKey,
                        profLabel = profMeta.label,
                        profLabelLower = ns:LowerUTF8(profMeta.label),
                        profIcon = profMeta.icon,
                        profOrder = profMeta.order,
                        skill = skillNum or 0,
                        skillKnown = skillNum ~= nil,
                        maxSkill = tonumber(entry.maxSkill) or maxThreshold,
                        spec = type(entry.spec) == "string" and entry.spec or "",
                        source = entry.source,
                        hasLink = entry.hasLink == true,
                        atMax = entryAtMax,
                    })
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

    for _, player in pairs(players) do
        table.sort(player.profs, function(a, b)
            return a.profOrder < b.profOrder
        end)

        local matches = true
        if needle ~= "" then
            matches = player.nameLower:find(needle, 1, true) ~= nil
            if not matches then
                for _, prof in ipairs(player.profs) do
                    if prof.profLabelLower:find(needle, 1, true)
                        or (prof.spec ~= "" and ns:LowerUTF8(prof.spec):find(needle, 1, true)) then
                        matches = true
                        break
                    end
                end
            end
        end

        if matches then
            local topSkill = -1
            local bestTier = 0
            for _, prof in ipairs(player.profs) do
                if prof.skillKnown then
                    if prof.skill > topSkill then
                        topSkill = prof.skill
                    end
                    local tier = prof.atMax and 2 or 1
                    if tier > bestTier then
                        bestTier = tier
                    end
                end
            end
            player.topSkill = topSkill
            player.bestTier = bestTier
            table.insert(results, player)
        end
    end

    local singleProfession = selectedProfession ~= "all"
    if sortKey and IsSortKeyVisible(sortKey) then
        local function Value(player)
            if sortKey == "name" then
                return player.nameLower
            elseif sortKey == "spec" then
                local prof = player.profs[1]
                if not prof or prof.spec == "" then
                    return nil
                end
                return ns:LowerUTF8(prof.spec)
            end
            local kind, col = sortKey:match("^(%a+)(%d)$")
            local prof = player.profs[tonumber(col) or 0]
            if not prof then
                return nil
            end
            if kind == "prof" then
                return prof.profLabelLower
            end
            if prof.skillKnown then
                return prof.skill
            end
            return nil
        end
        table.sort(results, function(a, b)
            local va, vb = Value(a), Value(b)
            if va ~= vb then
                if va == nil then
                    return false
                elseif vb == nil then
                    return true
                end
                if sortAsc then
                    return va < vb
                end
                return va > vb
            end
            return a.nameLower < b.nameLower
        end)
        return results, totalUnique
    end
    table.sort(results, function(a, b)
        if a.isOnline ~= b.isOnline then
            return a.isOnline
        end
        if singleProfession then
            if a.topSkill ~= b.topSkill then
                return a.topSkill > b.topSkill
            end
        else
            if a.bestTier ~= b.bestTier then
                return a.bestTier > b.bestTier
            end
        end
        return a.nameLower < b.nameLower
    end)

    return results, totalUnique
end

local function UpdateHeaders(layout)
    if not headerFrame then
        return
    end
    local showSkillCol = not maxSkillOnly
    local headerSkillW = math.max(46, CELL_SKILL_WIDTH)

    if nameHeaderText then
        nameHeaderText:SetWidth(math.max(40, layout.nameW - ADDON_ICON_SIZE - 4))
        ns.UI:ApplySortLabel(nameHeaderText, "Name", sortKey == "name", sortAsc)
    end
    if addonHeaderBtn then
        addonHeaderBtn:ClearAllPoints()
        addonHeaderBtn:SetPoint("LEFT", headerFrame, "LEFT", NAME_X + layout.nameW - ADDON_ICON_SIZE, 0)
    end

    for column, group in pairs(headerGroups) do
        local visible = (column == 1) or not layout.singleProf
        local base = layout.cellsX + (column - 1) * layout.colW
        local skillReserve = showSkillCol and (headerSkillW + 4) or 0
        local titleW = math.max(50, layout.colW - CELL_ICON_SIZE - 4 - CELL_BUTTON_SIZE - 4 - skillReserve)

        group.title:ClearAllPoints()
        group.title:SetPoint("LEFT", headerFrame, "LEFT", base + CELL_ICON_SIZE + 4, 0)
        group.title:SetWidth(titleW)
        ns.UI:ApplySortLabel(group.title, layout.singleProf and "Beruf" or ("Beruf " .. column), sortKey == "prof" .. column, sortAsc)
        ns.UI:ApplySortLabel(group.skill, "Skill", sortKey == "skill" .. column, sortAsc)

        group.skill:ClearAllPoints()
        group.skill:SetPoint("LEFT", headerFrame, "LEFT", base + layout.colW - (CELL_BUTTON_SIZE + 4) - headerSkillW, 0)
        group.skill:SetWidth(headerSkillW)

        local titleBtn, skillBtn = sortButtons.prof[column], sortButtons.skill[column]
        if visible then
            group.title:Show()
            if titleBtn then titleBtn:Show() end
            if showSkillCol then
                group.skill:Show()
                if skillBtn then skillBtn:Show() end
            else
                group.skill:Hide()
                if skillBtn then skillBtn:Hide() end
            end
        else
            group.title:Hide()
            group.skill:Hide()
            if titleBtn then titleBtn:Hide() end
            if skillBtn then skillBtn:Hide() end
        end
    end

    if specHeaderText then
        if layout.singleProf then
            specHeaderText:ClearAllPoints()
            specHeaderText:SetPoint("LEFT", headerFrame, "LEFT", layout.specX, 0)
            specHeaderText:SetWidth(layout.specW)
            ns.UI:ApplySortLabel(specHeaderText, "Spezialisierung", sortKey == "spec", sortAsc)
            specHeaderText:Show()
            if sortButtons.spec then sortButtons.spec:Show() end
        else
            specHeaderText:Hide()
            if sortButtons.spec then sortButtons.spec:Hide() end
        end
    end
end

local function RefreshList(resetScroll)
    if not scrollFrame or not scrollChild then
        return
    end

    ns:GetRoster()
    UpdateCraftersHeaderStat()

    local layout = ComputeLayout(currentAvailWidth)
    local renderKey = table.concat({
        ns.rosterVersion or 0,
        ns.syncVersion or 0,
        ns.clubVersion or 0,
        selectedProfession,
        searchQuery or "",
        onlineOnly and "1" or "0",
        maxSkillOnly and "1" or "0",
        tostring(classFilter),
        tostring(sortKey) .. (sortAsc and "a" or "d"),
        layout.availWidth,
    }, "|")

    if not resetScroll and renderKey == lastRenderKey then
        return
    end
    lastRenderKey = renderKey

    UpdateHeaders(layout)

    local items, totalUnique = CollectFilteredEntries()
    local count = #items
    local maxThreshold = ns.MAX_PROFESSION_SKILL or 300

    for i = 1, count do
        local player = items[i]
        local row = GetOrCreateRow(i)
        row.player = player

        if player.isOnline then
            row.onlineDot:SetTexture("Interface\\FriendsFrame\\StatusIcon-Online")
        else
            row.onlineDot:SetTexture("Interface\\FriendsFrame\\StatusIcon-Offline")
        end

        local r, g, b = ns:GetClassColor(player.class)
        row.nameText:SetWidth(math.max(40, layout.nameW - ADDON_ICON_SIZE - 4))
        row.nameText:SetText(player.name)
        row.nameText:SetTextColor(r, g, b)

        row.addonIcon:ClearAllPoints()
        row.addonIcon:SetPoint("LEFT", row, "LEFT", NAME_X + layout.nameW - ADDON_ICON_SIZE, 0)
        if player.addonSeen then
            row.addonIcon:Show()
            row.addonHit:Show()
        else
            row.addonIcon:Hide()
            row.addonHit:Hide()
        end

        local maxCols = layout.singleProf and 1 or MAX_CELLS
        local numCells = math.min(#player.profs, maxCols)

        for c = 1, MAX_CELLS do
            local cell = row.cells[c]
            local entry = c <= numCells and player.profs[c] or nil
            cell.entry = entry
            if entry then
                cell:ClearAllPoints()
                cell:SetPoint("LEFT", row, "LEFT", layout.cellsX + (c - 1) * layout.colW, 0)
                cell:SetWidth(layout.colW)

                cell.icon:SetTexture(entry.profIcon)
                cell.label:SetText(entry.profLabel)

                local showRecipes = entry.hasLink and ns.Professions and ns.Professions:HasRecipeWindow(entry.profKey)
                if showRecipes then
                    local canOpen = ns.Professions:CanOpenRecipes(player.name, entry.profKey, player.isOnline)
                    cell.btn.canOpen = canOpen
                    cell.btn.icon:SetAlpha(canOpen and 1 or 0.35)
                    cell.btn:Show()
                else
                    cell.btn.canOpen = false
                    cell.btn:Hide()
                end

                local skillReserve = 0

                if entry.skillKnown and entry.skill > maxThreshold then
                    cell.skill:SetText(string.format("%d", entry.skill))
                    cell.skill:SetTextColor(0.50, 0.88, 0.50)
                    cell.skill:Show()
                    cell.maxIcon:Hide()
                    skillReserve = CELL_SKILL_WIDTH
                elseif maxSkillOnly then
                    cell.skill:SetText("")
                    cell.skill:Hide()
                    cell.maxIcon:Hide()
                    skillReserve = 0
                elseif entry.atMax then
                    cell.skill:SetText("")
                    cell.skill:Hide()
                    cell.maxIcon:Show()
                    skillReserve = CELL_SKILL_WIDTH
                elseif entry.skillKnown then
                    cell.skill:SetText(string.format("%d", entry.skill))
                    cell.skill:SetTextColor(0.87, 0.89, 0.83)
                    cell.skill:Show()
                    cell.maxIcon:Hide()
                    skillReserve = CELL_SKILL_WIDTH
                else
                    cell.skill:SetText("")
                    cell.skill:Hide()
                    cell.maxIcon:Hide()
                    skillReserve = 0
                end

                local btnReserve = (not maxSkillOnly or showRecipes or skillReserve > 0) and (CELL_BUTTON_SIZE + 4) or 4
                cell.label:SetWidth(math.max(30, layout.colW - CELL_ICON_SIZE - 4 - btnReserve - skillReserve))
                cell:Show()
            else
                cell.btn.canOpen = false
                cell:Hide()
            end
        end

        if layout.singleProf then
            local singleEntry = player.profs[1]
            local spec = (singleEntry and singleEntry.spec ~= "") and singleEntry.spec or "-"
            row.specText:ClearAllPoints()
            row.specText:SetPoint("LEFT", row, "LEFT", layout.specX, 0)
            row.specText:SetPoint("RIGHT", row, "RIGHT", -8, 0)
            row.specText:SetText(spec)
            if spec == "-" then
                row.specText:SetTextColor(0.55, 0.59, 0.50)
            else
                row.specText:SetTextColor(0.75, 0.78, 0.70)
            end
            row.specText:Show()
        else
            row.specText:Hide()
        end

        row:Show()
    end

    for i = count + 1, #rowPool do
        rowPool[i].player = nil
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
        if maxSkillOnly then
            statusText:SetText(string.format("%d von %d angezeigt · Max-Skill (%d)", count, totalUnique, maxThreshold))
        else
            statusText:SetText(string.format("%d von %d angezeigt", count, totalUnique))
        end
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

-- Berufe, die ausgewählt werden können (alphabetisch)
local function GetProfessionOptions()
    local keys = {}
    local seen = {}
    for profKey in pairs(PROFESSIONS) do
        seen[profKey] = true
        keys[#keys + 1] = profKey
    end
    local craftersData = GetCraftersData()
    if type(craftersData) == "table" then
        for profKey, entries in pairs(craftersData) do
            if not seen[profKey] and type(entries) == "table" and #entries > 0 then
                keys[#keys + 1] = profKey
            end
        end
    end

    local list = {}
    for _, profKey in ipairs(keys) do
        local meta = GetProfessionMeta(profKey)
        list[#list + 1] = { key = profKey, label = meta.label, icon = meta.icon }
    end
    table.sort(list, function(x, y)
        return ns:LowerUTF8(x.label) < ns:LowerUTF8(y.label)
    end)
    return list
end

local function Build(parent)
    rootFrame = parent

    local controlsY = -8

    local searchLabel = parent:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    -- zweite Zeile: Suchfeld links, "x von y angezeigt" rechts; erste Zeile nur Filter
    searchLabel:SetPoint("TOPLEFT", parent, "TOPLEFT", 2, controlsY - 35)
    searchLabel:SetText("Suche:")
    searchLabel:SetTextColor(0.87, 0.89, 0.83)

    local searchBox = CreateFrame("EditBox", "AeternumCraftersSearchBox", parent, "InputBoxTemplate")
    searchBox:SetSize(130, 26)
    searchBox:SetPoint("LEFT", searchLabel, "RIGHT", 8, 0)
    searchBox:SetAutoFocus(false)
    searchBox:SetMaxLetters(50)

    local placeholder = searchBox:CreateFontString(nil, "ARTWORK", "GameFontDisable")
    placeholder:SetPoint("LEFT", searchBox, "LEFT", 4, 0)
    placeholder:SetText("Name, Beruf, Spez...")
    -- Suchfeld so breit, dass der Beispieltext nicht darüber hinausgeht
    searchBox:SetWidth(ns.UI:GetSearchBoxWidth(parent))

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

    onlineOnly = ns:GetFilter("crafters", "online", false)
    maxSkillOnly = ns:GetFilter("crafters", "maxSkill", true)

    local onlineCheck = CreateFrame("CheckButton", "AeternumCraftersOnlineOnlyCheck", parent, "UICheckButtonTemplate")
    onlineCheck:SetSize(24, 24)
    onlineCheck:SetPoint("TOPLEFT", parent, "TOPLEFT", 2, controlsY - 1)
    onlineCheck:SetChecked(onlineOnly)

    local onlineLabel = parent:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    onlineLabel:SetPoint("LEFT", onlineCheck, "RIGHT", 2, 0)
    onlineLabel:SetText("Nur Online")
    onlineLabel:SetTextColor(0.87, 0.89, 0.83)

    onlineCheck:SetScript("OnClick", function(self)
        onlineOnly = self:GetChecked() and true or false
        ns:SetFilter("crafters", "online", onlineOnly)
        RefreshList(true)
    end)

    local maxCheck = CreateFrame("CheckButton", "AeternumCraftersMaxOnlyCheck", parent, "UICheckButtonTemplate")
    maxCheck:SetSize(24, 24)
    maxCheck:SetPoint("LEFT", onlineLabel, "RIGHT", 8, 0)
    maxCheck:SetChecked(maxSkillOnly)

    local maxLabel = parent:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    maxLabel:SetPoint("LEFT", maxCheck, "RIGHT", 2, 0)
    maxLabel:SetText("Nur Max-Skill")
    maxLabel:SetTextColor(0.87, 0.89, 0.83)

    classFilter = ns:GetFilterString("crafters", "class")
    do
        local savedProf = ns:GetFilterString("crafters", "profession")
        if savedProf then
            local known = PROFESSIONS[savedProf] ~= nil
            if not known then
                for _, opt in ipairs(GetProfessionOptions()) do
                    if opt.key == savedProf then
                        known = true
                    end
                end
            end
            selectedProfession = known and savedProf or "all"
        end
    end
    do
        local savedSort = ns:GetFilterString("crafters", "sortKey")
        sortKey = savedSort
        sortAsc = ns:GetFilter("crafters", "sortAsc", true)
        SanitizeSortKey()
    end

    maxCheck:SetScript("OnClick", function(self)
        maxSkillOnly = self:GetChecked() and true or false
        ns:SetFilter("crafters", "maxSkill", maxSkillOnly)
        SanitizeSortKey()
        RefreshList(true)
    end)

    local professionDropdown = ns.UI:CreateDropdown(parent, 160, "Alle Berufe",
        selectedProfession ~= "all" and selectedProfession or nil, GetProfessionOptions, function(key)
            selectedProfession = key or "all"
            ns:SetFilterString("crafters", "profession", key)
            SanitizeSortKey()
            RefreshList(true)
        end)
    professionDropdown:SetPoint("LEFT", maxLabel, "RIGHT", 8, 0)

    classDropdown = ns.UI:CreateClassDropdown(parent, 134, classFilter, function(token)
        classFilter = token
        ns:SetFilterString("crafters", "class", token)
        RefreshList(true)
    end)
    classDropdown:SetPoint("LEFT", professionDropdown, "RIGHT", 8, 0)

    statusText = parent:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    statusText:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -4, controlsY - 37)
    statusText:SetJustifyH("RIGHT")
    statusText:SetTextColor(0.75, 0.78, 0.70)

    local listTemplate = BackdropTemplateMixin and "BackdropTemplate" or nil
    local listPanel = CreateFrame("Frame", nil, parent, listTemplate)
    listPanel:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, controlsY - 58)
    listPanel:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", 0, 0)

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

    local function HeaderText(x, width, text, justify)
        local fs = headerFrame:CreateFontString(nil, "ARTWORK", "GameFontNormal")
        fs:SetPoint("LEFT", headerFrame, "LEFT", x, 0)
        fs:SetWidth(width)
        fs:SetJustifyH(justify or "LEFT")
        fs:SetWordWrap(false)
        fs:SetText(text)
        fs:SetTextColor(0.66, 0.70, 0.58)
        return fs
    end

    nameHeaderText = HeaderText(NAME_X, 160, "Name")

    addonHeaderBtn = CreateFrame("Frame", nil, headerFrame)
    addonHeaderBtn:SetSize(ADDON_ICON_SIZE - 2, ADDON_ICON_SIZE - 2)
    addonHeaderBtn:EnableMouse(true)
    local addonHeaderIcon = addonHeaderBtn:CreateTexture(nil, "ARTWORK")
    addonHeaderIcon:SetAllPoints(addonHeaderBtn)
    addonHeaderIcon:SetTexture("Interface\\AddOns\\Aeternum\\Media\\Emblem.tga")
    addonHeaderIcon:SetAlpha(0.85)
    addonHeaderBtn:SetScript("OnEnter", function(self)
        if not GameTooltip then
            return
        end
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:ClearLines()
        GameTooltip:AddLine("Aeternum-Addon", 0.72, 0.77, 0.63)
        GameTooltip:AddLine("Spieler nutzt das Aeternum-Addon", 1, 1, 1)
        GameTooltip:Show()
    end)
    addonHeaderBtn:SetScript("OnLeave", function()
        if GameTooltip then
            GameTooltip:Hide()
        end
    end)

    for column = 1, MAX_CELLS do
        headerGroups[column] = {
            title = HeaderText(0, 110, "Beruf " .. column),
            skill = HeaderText(0, math.max(46, CELL_SKILL_WIDTH), "Skill", "RIGHT"),
        }
    end

    specHeaderText = HeaderText(0, 140, "Spezialisierung")
    specHeaderText:Hide()

    local function SetSort(key)
        if sortKey == key then
            if sortAsc then
                sortAsc = false
            else
                sortKey = nil
                sortAsc = true
            end
        else
            sortKey = key
            sortAsc = true
        end
        ns:SetFilterString("crafters", "sortKey", sortKey)
        ns:SetFilter("crafters", "sortAsc", sortAsc)
        RefreshList(true)
        if currentAvailWidth then
            UpdateHeaders(ComputeLayout(currentAvailWidth))
        end
    end

    ns.UI:AttachSortButton(headerFrame, nameHeaderText, function()
        SetSort("name")
    end)
    for column = 1, MAX_CELLS do
        local group = headerGroups[column]
        sortButtons.prof[column] = ns.UI:AttachSortButton(headerFrame, group.title, function()
            SetSort("prof" .. column)
        end)
        sortButtons.skill[column] = ns.UI:AttachSortButton(headerFrame, group.skill, function()
            SetSort("skill" .. column)
        end)
    end
    sortButtons.spec = ns.UI:AttachSortButton(headerFrame, specHeaderText, function()
        SetSort("spec")
    end)
    sortButtons.spec:Hide()

    local headerLine = listPanel:CreateTexture(nil, "ARTWORK")
    headerLine:SetTexture("Interface\\Buttons\\WHITE8x8")
    headerLine:SetVertexColor(0.29, 0.33, 0.31, 0.75)
    headerLine:SetHeight(ns:PixelSize(headerLine))
    headerLine:SetPoint("TOPLEFT", headerFrame, "BOTTOMLEFT", 0, -1)
    headerLine:SetPoint("TOPRIGHT", headerFrame, "BOTTOMRIGHT", 0, -1)

    scrollFrame = CreateFrame("ScrollFrame", "AeternumCraftersScrollFrame", listPanel, "UIPanelScrollFrameTemplate")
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
    emptyText:SetText("Keine passenden Handwerker gefunden.")
    emptyText:Hide()

    ns:RegisterRosterListener(function()
        if classDropdown and type(classDropdown.Refresh) == "function" then
            classDropdown:Refresh()
        end
        UpdateCraftersHeaderStat()
        if rootFrame and rootFrame:IsVisible() then
            RefreshList(false)
        end
    end)

    if type(ns.RegisterSyncListener) == "function" then
        ns:RegisterSyncListener(function()
            UpdateCraftersHeaderStat()
            if rootFrame and rootFrame:IsVisible() then
                RefreshList(false)
            end
        end)
    end

    ns:RegisterUIReset(function()
        searchQuery = ""
        searchBox:SetText("")
        searchBox:ClearFocus()
        placeholder:Show()
        onlineOnly, maxSkillOnly = false, true
        onlineCheck:SetChecked(false)
        maxCheck:SetChecked(true)
        selectedProfession = "all"
        professionDropdown:SetValue(nil)
        classFilter = nil
        classDropdown:SetValue(nil)
        sortKey, sortAsc = nil, true
        SanitizeSortKey()
        RefreshList(true)
    end)

    RefreshList(true)
end

local function OnShow()
    ns:RequestGuildRoster()
    if classDropdown and type(classDropdown.Refresh) == "function" then
        classDropdown:Refresh()
    end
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
    id = "crafters",
    title = "Handwerker",
    order = 20,
    Build = Build,
    OnShow = OnShow,
})
