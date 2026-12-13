local addonName, ns = ...

local TARGET_GUILD = "Ordo Aeternum"

ns.addonName = addonName
ns.Modules = {}
ns.ModulesByName = {}
ns.isInitialized = false
ns.isGuildMember = false

function ns:RegisterModule(mod)
    if type(mod) ~= "table" then
        return
    end

    table.insert(self.Modules, mod)

    if type(mod.name) == "string" and mod.name ~= "" then
        self.ModulesByName[mod.name] = mod
    end
end

function ns:IsGuildMember()
    return GetGuildInfo("player") == TARGET_GUILD
end

local function InitializeAddon()
    if ns.isInitialized then
        return
    end

    AeternumDB = AeternumDB or {}
    ns.db = AeternumDB
    ns.isInitialized = true

    for _, mod in ipairs(ns.Modules) do
        if type(mod.OnInit) == "function" then
            mod:OnInit()
        end
    end
end

local function EvaluateGuildState()
    local allowed = ns:IsGuildMember()
    ns.isGuildMember = allowed

    if allowed then
        InitializeAddon()
    end
end

local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("PLAYER_LOGIN")
eventFrame:RegisterEvent("PLAYER_GUILD_UPDATE")

eventFrame:SetScript("OnEvent", function(_, event, unit)
    if event == "PLAYER_LOGIN" then
        EvaluateGuildState()
    elseif event == "PLAYER_GUILD_UPDATE" then
        if unit == nil or unit == "player" then
            EvaluateGuildState()
        end
    end
end)
