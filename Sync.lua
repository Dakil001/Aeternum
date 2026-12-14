local _, ns = ...

ns.Sync = ns.Sync or {}

local PREFIX = "AETERNUM1"
local PROTOCOL_VERSION = 1
local SEND_INTERVAL = 0.4
local MAX_MESSAGE_BYTES = 255
local MAX_DISCORD_LEN = 32
local FUTURE_TS_TOLERANCE = 300
local ID_CHARS = "abcdefghijklmnopqrstuvwxyz0123456789"
local PROFILE_ID_LEN = 8
local VREQ_COOLDOWN = 60

local syncInitialized = false
local driverFrame
local eventFrame
local sendQueue = {}
local sendCooldown = 0
local timers = {}
local handlers = {}
local vreqCooldowns = {}

local collectingHave = false
local helloSinceTs = 0
local bestHaveTs = 0
local bestHaveSender = nil

local function RegisterPrefix(prefix)
    if C_ChatInfo and type(C_ChatInfo.RegisterAddonMessagePrefix) == "function" then
        C_ChatInfo.RegisterAddonMessagePrefix(prefix)
    elseif type(RegisterAddonMessagePrefix) == "function" then
        RegisterAddonMessagePrefix(prefix)
    end
end

local function RawSendAddonMessage(prefix, message, channel, target)
    if C_ChatInfo and type(C_ChatInfo.SendAddonMessage) == "function" then
        return C_ChatInfo.SendAddonMessage(prefix, message, channel, target)
    elseif type(SendAddonMessage) == "function" then
        return SendAddonMessage(prefix, message, channel, target)
    end
end

local function TrimUTF8Bytes(str, maxBytes)
    if type(str) ~= "string" then
        return ""
    end
    if not maxBytes or #str <= maxBytes then
        return str
    end

    local i = maxBytes
    while i > 0 do
        local nextByte = string.byte(str, i + 1)
        if not nextByte or nextByte < 0x80 or nextByte >= 0xC0 then
            break
        end
        i = i - 1
    end
    return str:sub(1, i)
end

local function TrimUTF8Chars(str, maxChars)
    if type(str) ~= "string" then
        return ""
    end
    if not maxChars or maxChars <= 0 then
        return ""
    end

    local count = 0
    local pos = 1
    local len = #str
    while pos <= len do
        local b = string.byte(str, pos)
        local charLen = 1
        if b >= 0xF0 then
            charLen = 4
        elseif b >= 0xE0 then
            charLen = 3
        elseif b >= 0xC0 then
            charLen = 2
        end
        count = count + 1
        if count > maxChars then
            return str:sub(1, pos - 1)
        end
        pos = pos + charLen
    end
    return str
end

local function SanitizeField(str, maxChars, maxBytes)
    if type(str) ~= "string" then
        return ""
    end
    local cleaned = str:gsub("%c", ""):gsub("[|,]", "")
    cleaned = cleaned:match("^%s*(.-)%s*$") or ""
    if maxChars then
        cleaned = TrimUTF8Chars(cleaned, maxChars)
    end
    if maxBytes then
        cleaned = TrimUTF8Bytes(cleaned, maxBytes)
    end
    return cleaned
end

local function SplitExact(str, sep)
    local fields = {}
    if type(str) ~= "string" then
        return fields
    end

    local start = 1
    while true do
        local idx = str:find(sep, start, true)
        if not idx then
            table.insert(fields, str:sub(start))
            break
        end
        table.insert(fields, str:sub(start, idx - 1))
        start = idx + #sep
    end
    return fields
end

local function NormalizeTwinks(twinksList, fallbackName)
    local result = {}
    local seen = {}

    if type(twinksList) == "table" then
        for _, rawName in ipairs(twinksList) do
            local cleanName = SanitizeField(ns:StripRealm(rawName), nil, 48)
            if cleanName ~= "" and not seen[cleanName] then
                seen[cleanName] = true
                table.insert(result, cleanName)
            end
        end
    end

    local cleanFallback = SanitizeField(ns:StripRealm(fallbackName), nil, 48)
    if #result == 0 and cleanFallback ~= "" then
        seen[cleanFallback] = true
        table.insert(result, cleanFallback)
    end

    table.sort(result)
    return result
end

local function ContainsTwink(twinksList, targetName)
    if type(twinksList) ~= "table" or type(targetName) ~= "string" or targetName == "" then
        return false
    end
    for _, name in ipairs(twinksList) do
        if name == targetName then
            return true
        end
    end
    return false
end

local function GenerateProfileId()
    local chars = {}
    local poolLen = #ID_CHARS
    for i = 1, PROFILE_ID_LEN do
        local idx = math.random(1, poolLen)
        chars[i] = ID_CHARS:sub(idx, idx)
    end
    return table.concat(chars)
end

local function GetBasePlayerName()
    if type(UnitName) ~= "function" then
        return ""
    end
    return SanitizeField(ns:StripRealm(UnitName("player")), nil, 48)
end

local function GetPlayerName()
    return SanitizeField(ns:GetOwnName(), nil, 48)
end

local function GetLocalMaxTimestamp()
    local cache = type(AeternumDB) == "table" and AeternumDB.syncCache or nil
    if type(cache) ~= "table" then
        return 0
    end

    local maxTs = 0
    for _, entry in pairs(cache) do
        if type(entry) == "table" then
            local ts = tonumber(entry.updatedAt) or 0
            if ts > maxTs then
                maxTs = ts
            end
        end
    end
    return maxTs
end

local function SerializeProfile(profileId, profile)
    if type(profile) ~= "table" then
        return nil
    end

    local id = SanitizeField(profileId, PROFILE_ID_LEN, 16)
    local updatedAt = math.floor(tonumber(profile.updatedAt) or 0)
    local mainName = SanitizeField(ns:StripRealm(profile.main), nil, 48)
    local discordName = SanitizeField(profile.discord or "", MAX_DISCORD_LEN, 64)
    local twinks = NormalizeTwinks(profile.twinks, mainName)

    if id == "" or mainName == "" or updatedAt <= 0 then
        return nil
    end

    local header = string.format("PROF|%s|%d|%s|%s|", id, updatedAt, mainName, discordName)
    if #header > MAX_MESSAGE_BYTES then
        local maxDiscordBytes = math.max(0, #discordName - (#header - MAX_MESSAGE_BYTES))
        discordName = TrimUTF8Bytes(discordName, maxDiscordBytes)
        header = string.format("PROF|%s|%d|%s|%s|", id, updatedAt, mainName, discordName)
    end

    local budget = MAX_MESSAGE_BYTES - #header
    if budget <= 0 then
        return header:sub(1, MAX_MESSAGE_BYTES)
    end

    local twinkParts = {}
    local usedBytes = 0
    for _, twinkName in ipairs(twinks) do
        local sepBytes = (#twinkParts > 0) and 1 or 0
        if usedBytes + sepBytes + #twinkName <= budget then
            table.insert(twinkParts, twinkName)
            usedBytes = usedBytes + sepBytes + #twinkName
        else
            break
        end
    end

    return header .. table.concat(twinkParts, ",")
end

local function OnDriverUpdate(self, elapsed)
    if sendCooldown > 0 then
        sendCooldown = sendCooldown - elapsed
    end

    if sendCooldown <= 0 then
        if #sendQueue > 0 then
            local nextMsg = table.remove(sendQueue, 1)
            RawSendAddonMessage(PREFIX, nextMsg.message, nextMsg.channel, nextMsg.target)
            sendCooldown = SEND_INTERVAL
        else
            sendCooldown = 0
        end
    end

    if #timers > 0 then
        local fired = {}
        local i = 1
        while i <= #timers do
            local t = timers[i]
            t.remaining = t.remaining - elapsed
            if t.remaining <= 0 then
                table.remove(timers, i)
                table.insert(fired, t.fn)
            else
                i = i + 1
            end
        end
        for _, fn in ipairs(fired) do
            pcall(fn)
        end
    end

    if sendCooldown <= 0 and #sendQueue == 0 and #timers == 0 then
        self:SetScript("OnUpdate", nil)
    end
end

local function EnsureDriverRunning()
    if driverFrame and (sendCooldown > 0 or #sendQueue > 0 or #timers > 0) then
        driverFrame:SetScript("OnUpdate", OnDriverUpdate)
    end
end

local function ScheduleAfter(delay, fn)
    if type(fn) ~= "function" then
        return
    end
    table.insert(timers, {
        remaining = math.max(0, tonumber(delay) or 0),
        fn = fn,
    })
    EnsureDriverRunning()
end

local function EnqueueMessage(message, channel, target)
    if type(message) ~= "string" or message == "" then
        return
    end
    if #message > MAX_MESSAGE_BYTES then
        return
    end
    if channel == "WHISPER" and (type(target) ~= "string" or target == "") then
        return
    end

    if sendCooldown <= 0 and #sendQueue == 0 then
        RawSendAddonMessage(PREFIX, message, channel, target)
        sendCooldown = SEND_INTERVAL
    else
        table.insert(sendQueue, {
            message = message,
            channel = channel,
            target = target,
        })
    end
    EnsureDriverRunning()
end

local function HandleProfileMessage(parts)
    local profileId = parts[2]
    local incomingTs = tonumber(parts[3])
    local rawMain = parts[4]
    local rawDiscord = parts[5]
    local rawTwinksCsv = parts[6]

    if type(profileId) ~= "string" or not profileId:match("^[a-zA-Z0-9_-]+$") or #profileId > 32 then
        return
    end
    if not incomingTs or incomingTs <= 0 then
        return
    end
    incomingTs = math.floor(incomingTs)

    local now = type(time) == "function" and time() or 0
    if now > 0 and incomingTs > (now + FUTURE_TS_TOLERANCE) then
        return
    end

    local mainName = SanitizeField(ns:StripRealm(rawMain), nil, 48)
    if mainName == "" then
        return
    end

    local cache = AeternumDB.syncCache
    local existing = cache[profileId]
    if type(existing) == "table" and incomingTs <= (tonumber(existing.updatedAt) or 0) then
        return
    end

    local discordName = SanitizeField(rawDiscord or "", MAX_DISCORD_LEN, 64)
    local twinkItems = SplitExact(rawTwinksCsv or "", ",")
    local twinks = NormalizeTwinks(twinkItems, mainName)

    cache[profileId] = {
        main = mainName,
        discord = discordName,
        twinks = twinks,
        updatedAt = incomingTs,
    }

    ns:NotifySyncUpdated()
end

local function HandleHelloMessage(parts, sender)
    local ver = tonumber(parts[2])
    local incomingMaxTs = tonumber(parts[3])
    if ver ~= PROTOCOL_VERSION or not incomingMaxTs or incomingMaxTs < 0 then
        return
    end

    local localMaxTs = GetLocalMaxTimestamp()
    if localMaxTs > incomingMaxTs then
        EnqueueMessage(string.format("HAVE|%d", localMaxTs), "WHISPER", sender)
    end
end

local function HandleHaveMessage(parts, channel, sender)
    if not collectingHave or channel ~= "WHISPER" then
        return
    end
    local peerMaxTs = tonumber(parts[2])
    if peerMaxTs and peerMaxTs > (bestHaveTs or 0) then
        bestHaveTs = peerMaxTs
        bestHaveSender = sender
    end
end

local function HandleReqMessage(parts, channel, sender)
    if channel ~= "WHISPER" then
        return
    end
    local sinceTs = tonumber(parts[2])
    if not sinceTs or sinceTs < 0 then
        return
    end

    local cache = AeternumDB.syncCache
    if type(cache) ~= "table" then
        return
    end

    local pending = {}
    for profileId, entry in pairs(cache) do
        if type(entry) == "table" and (tonumber(entry.updatedAt) or 0) > sinceTs then
            table.insert(pending, {
                id = profileId,
                entry = entry,
                updatedAt = tonumber(entry.updatedAt) or 0,
            })
        end
    end

    table.sort(pending, function(a, b)
        if a.updatedAt ~= b.updatedAt then
            return a.updatedAt < b.updatedAt
        end
        return tostring(a.id) < tostring(b.id)
    end)

    for _, item in ipairs(pending) do
        local serialized = SerializeProfile(item.id, item.entry)
        if serialized then
            EnqueueMessage(serialized, "WHISPER", sender)
        end
    end
end

local function OnAddonMessage(prefix, message, channel, sender)
    if not ns.initialized or prefix ~= PREFIX then
        return
    end
    if type(message) ~= "string" or type(sender) ~= "string" then
        return
    end

    local shortSender = ns:StripRealm(sender)
    local playerName = GetPlayerName()
    local basePlayerName = GetBasePlayerName()
    if shortSender == "" or shortSender == playerName or (basePlayerName ~= "" and shortSender == basePlayerName) then
        return
    end

    if channel == "WHISPER" and not ns:IsGuildMember(shortSender) then
        return
    end

    if type(AeternumDB) == "table" then
        if type(AeternumDB.addonUsers) ~= "table" then
            AeternumDB.addonUsers = {}
        end
        local firstSeen = AeternumDB.addonUsers[shortSender] == nil
        AeternumDB.addonUsers[shortSender] = type(time) == "function" and time() or 0
        if firstSeen then
            ns:NotifySyncUpdated()
        end
    end

    local parts = SplitExact(message, "|")
    local msgType = parts[1]

    if msgType == "PROF" then
        HandleProfileMessage(parts)
    elseif msgType == "HELLO" then
        HandleHelloMessage(parts, sender)
    elseif msgType == "HAVE" then
        HandleHaveMessage(parts, channel, sender)
    elseif msgType == "REQ" then
        HandleReqMessage(parts, channel, sender)
    elseif type(handlers[msgType]) == "function" then
        pcall(handlers[msgType], parts, channel, shortSender, sender)
    end
end

function ns.Sync:RegisterHandler(msgType, fn)
    if type(msgType) == "string" and msgType ~= "" and type(fn) == "function" then
        handlers[msgType] = fn
    end
end

function ns.Sync:Enqueue(message, channel, target)
    EnqueueMessage(message, channel, target)
end

function ns.Sync:After(delay, fn)
    ScheduleAfter(delay, fn)
end

local function CleanVersion(v)
    if type(v) ~= "string" then
        return nil
    end
    v = v:match("^%s*(.-)%s*$") or ""
    if v == "" or #v > 16 or not v:match("^[%w%.%-_]+$") then
        return nil
    end
    return v
end

local function StoreVersion(name, version)
    version = CleanVersion(version)
    if not version or type(name) ~= "string" or name == "" or type(AeternumDB) ~= "table" then
        return
    end
    local resolved = ns:ResolveGuildMemberName(name) or ns:StripRealm(name)
    if resolved == "" then
        return
    end
    if type(AeternumDB.addonVersions) ~= "table" then
        AeternumDB.addonVersions = {}
    end
    local old = AeternumDB.addonVersions[resolved]
    AeternumDB.addonVersions[resolved] = {
        v = version,
        t = type(time) == "function" and time() or 0,
    }
    if not (type(old) == "table" and old.v == version) then
        ns:NotifySyncUpdated()
    end
end

function ns.Sync:GetAddonVersion(name)
    name = ns:StripRealm(name)
    if name == "" then
        return nil
    end
    if name == GetPlayerName() then
        local own = CleanVersion(ns:GetVersion())
        return own, nil
    end
    local versions = type(AeternumDB) == "table" and type(AeternumDB.addonVersions) == "table"
        and AeternumDB.addonVersions or nil
    if not versions then
        return nil
    end
    local rec = versions[name]
    if type(rec) ~= "table" then
        local resolved = ns:ResolveGuildMemberName(name)
        if resolved then
            rec = versions[resolved]
        end
    end
    if type(rec) == "table" and type(rec.v) == "string" then
        return rec.v, tonumber(rec.t)
    end
    return nil
end

handlers["VER"] = function(parts, _, shortSender)
    StoreVersion(shortSender, parts[2])
end

handlers["VREQ"] = function(parts, _, shortSender, sender)
    StoreVersion(shortSender, parts[2])
    local nowClock = type(GetTime) == "function" and GetTime() or 0
    if (vreqCooldowns[shortSender] or 0) > nowClock then
        return
    end
    vreqCooldowns[shortSender] = nowClock + VREQ_COOLDOWN
    local own = CleanVersion(ns:GetVersion())
    if own then
        ScheduleAfter(1 + math.random() * 9, function()
            EnqueueMessage("VER|" .. own, "WHISPER", sender)
        end)
    end
end

function ns.Sync:GetAllProfiles()
    if type(AeternumDB) == "table" and type(AeternumDB.syncCache) == "table" then
        return AeternumDB.syncCache
    end
    return {}
end

function ns.Sync:MigrateOwnName()
    if type(AeternumDB) ~= "table" or type(AeternumDB.syncCache) ~= "table" then
        return false
    end
    local pid = AeternumDB.myProfileId
    local entry = pid and AeternumDB.syncCache[pid] or nil
    local fullName = GetPlayerName()
    local baseName = GetBasePlayerName()
    if type(entry) ~= "table" or fullName == "" or baseName == "" or fullName == baseName then
        return false
    end

    local changed = false
    local newMain = entry.main
    if entry.main == baseName then
        newMain = fullName
        changed = true
    end

    local newTwinks = {}
    for _, name in ipairs(entry.twinks or {}) do
        if name == baseName then
            name = fullName
            changed = true
        end
        table.insert(newTwinks, name)
    end

    if changed then
        self:UpdateOwnProfile(entry.discord or "", newMain, newTwinks)
    end
    return changed
end

function ns.Sync:GetOwnProfile()
    if type(AeternumDB) ~= "table" or type(AeternumDB.syncCache) ~= "table" then
        return nil, nil, GetPlayerName()
    end
    local pid = AeternumDB.myProfileId
    local entry = pid and AeternumDB.syncCache[pid] or nil
    return entry, pid, GetPlayerName()
end

function ns.Sync:BroadcastOwnProfile()
    if not syncInitialized or type(AeternumDB) ~= "table" then
        return
    end
    local pid = AeternumDB.myProfileId
    local entry = pid and AeternumDB.syncCache and AeternumDB.syncCache[pid] or nil
    if type(entry) ~= "table" then
        return
    end

    local payload = SerializeProfile(pid, entry)
    if payload then
        EnqueueMessage(payload, "GUILD")
    end
end

function ns.Sync:UpdateOwnProfile(discord, main, twinks)
    if type(AeternumDB) ~= "table" then
        AeternumDB = {}
    end
    if type(AeternumDB.myProfileId) ~= "string" or not AeternumDB.myProfileId:match("^[a-zA-Z0-9_-]+$") then
        AeternumDB.myProfileId = GenerateProfileId()
    end
    if type(AeternumDB.syncCache) ~= "table" then
        AeternumDB.syncCache = {}
    end

    local playerName = GetPlayerName()
    local existing = AeternumDB.syncCache[AeternumDB.myProfileId]

    local cleanMain = SanitizeField(ns:StripRealm(main), nil, 48)
    if cleanMain == "" then
        cleanMain = (type(existing) == "table" and existing.main) or playerName
    end

    local cleanDiscord = SanitizeField(discord or "", MAX_DISCORD_LEN, 64)
    local sourceTwinks = twinks
    if type(sourceTwinks) ~= "table" then
        sourceTwinks = (type(existing) == "table" and existing.twinks) or { cleanMain }
    end
    local cleanTwinks = NormalizeTwinks(sourceTwinks, cleanMain)

    AeternumDB.syncCache[AeternumDB.myProfileId] = {
        main = cleanMain,
        discord = cleanDiscord,
        twinks = cleanTwinks,
        updatedAt = type(time) == "function" and time() or 0,
    }

    self:BroadcastOwnProfile()
    ns:NotifySyncUpdated()
end

function ns.Sync:Init()
    if syncInitialized then
        return
    end
    syncInitialized = true

    if type(AeternumDB) ~= "table" then
        AeternumDB = {}
    end
    if type(AeternumDB.myProfileId) ~= "string" or not AeternumDB.myProfileId:match("^[a-zA-Z0-9_-]+$") then
        AeternumDB.myProfileId = GenerateProfileId()
    end
    if type(AeternumDB.syncCache) ~= "table" then
        AeternumDB.syncCache = {}
    end

    RegisterPrefix(PREFIX)

    driverFrame = CreateFrame("Frame")
    eventFrame = CreateFrame("Frame")
    eventFrame:RegisterEvent("CHAT_MSG_ADDON")
    eventFrame:SetScript("OnEvent", function(_, _, prefix, message, channel, sender)
        OnAddonMessage(prefix, message, channel, sender)
    end)

    ns:RegisterRosterListener(function()
        self:MigrateOwnName()
    end)

    local playerName = GetPlayerName()
    local myId = AeternumDB.myProfileId
    local own = AeternumDB.syncCache[myId]
    local ownChanged = false

    if playerName ~= "" then
        if type(own) ~= "table" then
            own = {
                main = playerName,
                discord = "",
                twinks = { playerName },
                updatedAt = type(time) == "function" and time() or 0,
            }
            AeternumDB.syncCache[myId] = own
            ownChanged = true
        else
            local cleanMain = SanitizeField(ns:StripRealm(own.main), nil, 48)
            if cleanMain == "" then
                cleanMain = playerName
            end
            own.main = cleanMain
            own.discord = SanitizeField(own.discord or "", MAX_DISCORD_LEN, 64)
            own.twinks = NormalizeTwinks(own.twinks, cleanMain)

            if not ContainsTwink(own.twinks, playerName) then
                table.insert(own.twinks, playerName)
                own.twinks = NormalizeTwinks(own.twinks, cleanMain)
                own.updatedAt = type(time) == "function" and time() or 0
                ownChanged = true
            elseif type(own.updatedAt) ~= "number" or own.updatedAt <= 0 then
                own.updatedAt = type(time) == "function" and time() or 0
                ownChanged = true
            end
        end
    end

    self:MigrateOwnName()

    if ownChanged then
        if ns:HasResolvedOwnName() then
            self:BroadcastOwnProfile()
            ns:NotifySyncUpdated()
        else
            ScheduleAfter(4, function()
                if not self:MigrateOwnName() then
                    self:BroadcastOwnProfile()
                    ns:NotifySyncUpdated()
                end
            end)
        end
    end

    local helloDelay = math.random(5, 12)
    ScheduleAfter(helloDelay, function()
        local localMaxTs = GetLocalMaxTimestamp()
        collectingHave = true
        helloSinceTs = localMaxTs
        bestHaveTs = localMaxTs
        bestHaveSender = nil

        EnqueueMessage(string.format("HELLO|%d|%d", PROTOCOL_VERSION, localMaxTs), "GUILD")

        local ownVersion = CleanVersion(ns:GetVersion())
        if ownVersion then
            if type(AeternumDB.addonVersions) ~= "table" or next(AeternumDB.addonVersions) == nil then
                EnqueueMessage("VREQ|" .. ownVersion, "GUILD")
            else
                EnqueueMessage("VER|" .. ownVersion, "GUILD")
            end
        end

        ScheduleAfter(2.0, function()
            collectingHave = false
            if bestHaveSender then
                EnqueueMessage(string.format("REQ|%d", helloSinceTs), "WHISPER", bestHaveSender)
                bestHaveSender = nil
            end
        end)
    end)
end
