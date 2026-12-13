local addonName, ns = ...

ns.addonName = addonName
ns.SUPPORTED_SCHEMA_VERSION = 1
ns.GUILD_NAME = "Ordo Aeternum"
ns.Modules = {}
ns.UI = ns.UI or {}
ns.syncListeners = {}
ns.initialized = false

local DEFAULT_MINIMAP_ANGLE = 225
local DEFAULT_TAB_ID = "crafters"

local guildMembersCache = {}
local guildRosterLoaded = false

function ns:StripRealm(name)
    if type(name) ~= "string" or name == "" then
        return ""
    end
    return name:match("^[^-]+") or name
end

local function RefreshGuildMembersCache()
    if type(GetNumGuildMembers) ~= "function" or type(GetGuildRosterInfo) ~= "function" then
        return
    end

    local numMembers = GetNumGuildMembers() or 0
    if numMembers <= 0 then
        return
    end

    local updated = {}
    for i = 1, numMembers do
        local fullName = GetGuildRosterInfo(i)
        if type(fullName) == "string" and fullName ~= "" then
            local shortName = ns:StripRealm(fullName)
            if shortName ~= "" then
                updated[shortName] = true
            end
        end
    end

    guildMembersCache = updated
    guildRosterLoaded = true
end

function ns:IsGuildMember(charName)
    local shortName = self:StripRealm(charName)
    if shortName == "" then
        return false
    end

    if not guildRosterLoaded then
        RefreshGuildMembersCache()
    end

    if not guildRosterLoaded then
        return false
    end

    return guildMembersCache[shortName] == true
end

function ns:RegisterSyncListener(fn)
    if type(fn) ~= "function" then
        return
    end
    for _, existing in ipairs(self.syncListeners) do
        if existing == fn then
            return
        end
    end
    table.insert(self.syncListeners, fn)
end

function ns:NotifySyncUpdated()
    for _, fn in ipairs(self.syncListeners) do
        pcall(fn)
    end
end

function ns:RegisterModule(mod)
    if type(mod) ~= "table" then
        return
    end
    if type(mod.id) ~= "string" or mod.id == "" then
        return
    end
    if type(mod.title) ~= "string" or mod.title == "" then
        return
    end
    if type(mod.order) ~= "number" then
        return
    end
    if type(mod.Build) ~= "function" then
        return
    end

    for _, existing in ipairs(self.Modules) do
        if existing.id == mod.id then
            return
        end
    end

    table.insert(self.Modules, mod)
end

function ns:GetDataSchemaVersion()
    local data = self.Data
    if type(data) ~= "table" then
        return nil
    end

    local version = (type(data.meta) == "table" and data.meta.schemaVersion) or data.schemaVersion
    if type(version) == "number" then
        return version
    end

    return tonumber(version)
end

function ns:GetDataUpdatedAtDisplay()
    local data = self.Data
    if type(data) ~= "table" then
        return "Keine Daten"
    end

    local meta = type(data.meta) == "table" and data.meta or nil
    local display = (meta and meta.updatedAtDisplay) or data.updatedAtDisplay
    if type(display) == "string" and display ~= "" then
        return display
    end

    local rawUpdated = (meta and meta.updatedAt) or data.updatedAt
    if type(rawUpdated) == "string" and rawUpdated ~= "" then
        local year, month, day, hour, minute = rawUpdated:match("^(%d%d%d%d)%-(%d%d)%-(%d%d)T(%d%d):(%d%d)")
        if year and month and day and hour and minute then
            return string.format("%s.%s.%s %s:%s UTC", day, month, year, hour, minute)
        end
        return rawUpdated
    end

    return "Keine Daten"
end

function ns:RequestGuildRoster()
    if C_GuildInfo and type(C_GuildInfo.GuildRoster) == "function" then
        C_GuildInfo.GuildRoster()
    elseif type(GuildRoster) == "function" then
        GuildRoster()
    end
end

function ns:GetOnlineGuildMembers()
    local online = {}
    if type(GetNumGuildMembers) ~= "function" or type(GetGuildRosterInfo) ~= "function" then
        return online
    end

    local numMembers = GetNumGuildMembers() or 0
    for i = 1, numMembers do
        local fullName, _, _, _, _, _, _, _, isOnline = GetGuildRosterInfo(i)
        if type(fullName) == "string" and fullName ~= "" and isOnline then
            local shortName = self:StripRealm(fullName)
            if shortName ~= "" then
                online[shortName] = true
            end
        end
    end

    return online
end

local function RegisterSlashCommands()
    SLASH_AETERNUM1 = "/aet"
    SLASH_AETERNUM2 = "/aeternum"

    SlashCmdList["AETERNUM"] = function(msg)
        local cmd = string.lower((msg or ""):match("^%s*(.-)%s*$"))
        if cmd == "" then
            if ns.UI and type(ns.UI.ToggleMainFrame) == "function" then
                ns.UI:ToggleMainFrame()
            end
        elseif cmd == "reset" then
            if type(AeternumDB) ~= "table" then
                AeternumDB = {}
            end
            AeternumDB.minimapAngle = DEFAULT_MINIMAP_ANGLE
            AeternumDB.point = nil

            if ns.UI then
                if type(ns.UI.ResetPosition) == "function" then
                    ns.UI:ResetPosition()
                end
                if type(ns.UI.UpdateMinimapButtonPosition) == "function" then
                    ns.UI:UpdateMinimapButtonPosition()
                end
            end

            if DEFAULT_CHAT_FRAME then
                DEFAULT_CHAT_FRAME:AddMessage("|cff00ccffAeternum:|r Fensterposition und Minimap-Winkel zurückgesetzt.")
            end
        else
            if DEFAULT_CHAT_FRAME then
                DEFAULT_CHAT_FRAME:AddMessage("|cff00ccffAeternum:|r /aet (Fenster öffnen/schließen) | /aet reset (Position zurücksetzen)")
            end
        end
    end
end

function ns:Init()
    if self.initialized then
        return
    end
    self.initialized = true

    if type(AeternumDB) ~= "table" then
        AeternumDB = {}
    end
    if type(AeternumDB.minimapAngle) ~= "number" then
        AeternumDB.minimapAngle = DEFAULT_MINIMAP_ANGLE
    end
    if type(AeternumDB.lastTab) ~= "string" or AeternumDB.lastTab == "" then
        AeternumDB.lastTab = DEFAULT_TAB_ID
    end

    local rosterCacheFrame = CreateFrame("Frame")
    rosterCacheFrame:RegisterEvent("GUILD_ROSTER_UPDATE")
    rosterCacheFrame:SetScript("OnEvent", function()
        RefreshGuildMembersCache()
    end)
    RefreshGuildMembersCache()
    self:RequestGuildRoster()

    if self.Sync and type(self.Sync.Init) == "function" then
        self.Sync:Init()
    end

    table.sort(self.Modules, function(a, b)
        if a.order ~= b.order then
            return a.order < b.order
        end
        return a.id < b.id
    end)

    if self.UI and type(self.UI.InitMainFrame) == "function" then
        self.UI:InitMainFrame()
    end
    if self.UI and type(self.UI.InitMinimapButton) == "function" then
        self.UI:InitMinimapButton()
    end

    RegisterSlashCommands()
end

local guardFrame = CreateFrame("Frame")
guardFrame:RegisterEvent("PLAYER_LOGIN")
guardFrame:RegisterEvent("PLAYER_GUILD_UPDATE")

guardFrame:SetScript("OnEvent", function(self, event, unit)
    if event == "PLAYER_GUILD_UPDATE" and unit ~= nil and unit ~= "player" then
        return
    end

    if type(GetGuildInfo) == "function" and GetGuildInfo("player") == ns.GUILD_NAME then
        self:UnregisterEvent("PLAYER_LOGIN")
        self:UnregisterEvent("PLAYER_GUILD_UPDATE")
        self:SetScript("OnEvent", nil)
        ns:Init()
    end
end)
