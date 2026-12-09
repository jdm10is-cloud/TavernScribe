-- TavernScribe: addon messages on its own channel (never GuildWorks'), plus a table serializer
local ADDON, TS = ...

TS.PREFIX = "TavScribe1"
TS.handlers = {}
TS.stats = { sent = 0, received = 0, dropped = 0 }

------------------------------------------------------------------------
-- Serializer: tables of strings, numbers and booleans to one safe line
------------------------------------------------------------------------
local ESC = { ["\\"] = "\\\\", ["|"] = "\\p", ["{"] = "\\o", ["}"] = "\\c", [";"] = "\\s", ["="] = "\\e", ["\n"] = "\\n", ["\0"] = "" }
local UNESC = { ["\\"] = "\\", p = "|", o = "{", c = "}", s = ";", e = "=", n = "\n" }

local function enc(v)
    local t = type(v)
    if t == "number" then return "n" .. tostring(v)
    elseif t == "boolean" then return v and "t" or "f"
    elseif t == "string" then return "s" .. v:gsub("[\\|{};=\n%z]", ESC)
    elseif t == "table" then
        local parts = {}
        for k, x in pairs(v) do
            local kt = type(k)
            if (kt == "string" or kt == "number") and type(x) ~= "function" then
                parts[#parts + 1] = enc(k) .. "=" .. enc(x)
            end
        end
        return "{" .. table.concat(parts, ";") .. "}"
    end
    return "f"
end
TS.Serialize = enc

local function dec(s, i)
    local c = s:sub(i, i)
    if c == "n" or c == "s" then
        local j = i + 1
        local buf = {}
        while j <= #s do
            local ch = s:sub(j, j)
            if ch == "\\" then
                buf[#buf + 1] = UNESC[s:sub(j + 1, j + 1)] or ""
                j = j + 2
            elseif ch == "=" or ch == ";" or ch == "}" then
                break
            else
                buf[#buf + 1] = ch
                j = j + 1
            end
        end
        local str = table.concat(buf)
        if c == "n" then return tonumber(str), j end
        return str, j
    elseif c == "t" then return true, i + 1
    elseif c == "f" then return false, i + 1
    elseif c == "{" then
        local t, j = {}, i + 1
        if s:sub(j, j) == "}" then return t, j + 1 end
        while j <= #s do
            local k, v
            k, j = dec(s, j)
            if s:sub(j, j) ~= "=" then error("bad table at " .. j) end
            v, j = dec(s, j + 1)
            if k ~= nil then t[k] = v end
            local ch = s:sub(j, j)
            if ch == ";" then j = j + 1
            elseif ch == "}" then return t, j + 1
            else error("bad separator at " .. j) end
        end
        error("unterminated table")
    end
    error("bad value at " .. i)
end
function TS.Deserialize(s)
    local ok, v = pcall(dec, s or "", 1)
    if ok then return v end
    TS.Debug("deserialize failed:", v)
    return nil
end

------------------------------------------------------------------------
-- Sending: chunked, queued and paced
------------------------------------------------------------------------
local CHUNK = 230
local queue = {}
local msgId = 0
local pumping

if C_ChatInfo and C_ChatInfo.RegisterAddonMessagePrefix then
    C_ChatInfo.RegisterAddonMessagePrefix(TS.PREFIX)
end

local function rawSend(text, channel, target)
    if not (C_ChatInfo and C_ChatInfo.SendAddonMessage) then return false end
    local ok, res = pcall(C_ChatInfo.SendAddonMessage, TS.PREFIX, text, channel, target)
    if not ok then return false end
    if res == nil or res == true or res == 0 then return true end
    if type(res) == "number" and res ~= 0 then return false end
    return res and true or false
end

local function pump()
    if #queue == 0 then pumping = false; return end
    local m = queue[1]
    if rawSend(m.text, m.channel, m.target) then
        table.remove(queue, 1)
        TS.stats.sent = TS.stats.sent + 1
    else
        m.tries = (m.tries or 0) + 1
        if m.tries > 20 then
            table.remove(queue, 1)
            TS.stats.dropped = TS.stats.dropped + 1
        end
    end
    C_Timer.After(0.12, pump)
end

------------------------------------------------------------------------
-- (0.44.14) Who we talk to: only our own group and our own guild, never anyone else out in the world
------------------------------------------------------------------------
TS.ALLOWED_CHANNELS = { GUILD = true, PARTY = true, RAID = true, INSTANCE_CHAT = true, GROUP = true, WHISPER = true }

function TS:InMyGroup(name)
    name = name and TS.full(name)
    if not name or not (IsInGroup and IsInGroup()) then return false end
    for _, u in ipairs(self:GroupUnits()) do
        if u ~= "player" and TS.UnitFull(u) == name then return true end
    end
    return false
end

-- true when this player is in our party/raid right now, or on our guild's roster
function TS:GroupOrGuild(name)
    if not name or TS.secret(name) then return false end
    if self:InMyGroup(name) then return true end
    return (IsInGuild and IsInGuild() and self:IsGuildmate(name)) and true or false
end

-- a message we accept: the sender is in our group or guild. The game only delivers GUILD messages from
-- guildmates, so while our guild roster hasn't loaded yet (right after login) the GUILD channel stands in for it.
function TS:AcceptSender(sender, channel)
    if self:GroupOrGuild(sender) then return true end
    if channel == "GUILD" and IsInGuild and IsInGuild() and not next(TS.guildRoster or {}) then return true end
    return false
end

-- kind: 2-letter message type; payload: string
function TS:Send(kind, payload, channel, target)
    if not TS.ALLOWED_CHANNELS[channel] then TS.stats.refused = (TS.stats.refused or 0) + 1; return end
    if channel == "WHISPER" and not self:GroupOrGuild(target) then TS.stats.refused = (TS.stats.refused or 0) + 1; return end
    if channel == "GUILD" and not IsInGuild() then return end
    if (channel == "PARTY" or channel == "RAID") and not IsInGroup() then return end
    if channel == "GROUP" then
        if not IsInGroup() then return end
        channel = IsInRaid() and "RAID" or "PARTY"
    end
    payload = payload or ""
    msgId = (msgId + 1) % 1296
    local id = TS.b36(msgId)
    -- chunks end between characters, never inside one (a "·" or an accented name is two bytes or more)
    local parts, pos = {}, 1
    repeat
        local stop = math.min(#payload, pos + CHUNK - 1)
        while stop < #payload and stop > pos do
            local b = payload:byte(stop + 1)
            if b and b >= 0x80 and b <= 0xBF then stop = stop - 1 else break end
        end
        parts[#parts + 1] = payload:sub(pos, stop)
        pos = stop + 1
    until pos > #payload
    local n = #parts
    for i = 1, n do
        queue[#queue + 1] = { text = kind .. "^" .. id .. "^" .. i .. "^" .. n .. "^" .. parts[i], channel = channel, target = target }
    end
    if not pumping then pumping = true; pump() end
end

function TS:QueueLength() return #queue end

------------------------------------------------------------------------
-- Receiving
------------------------------------------------------------------------
local partial = {}
TS:RegisterEvent("CHAT_MSG_ADDON", function(self, prefix, text, channel, sender)
    if prefix ~= TS.PREFIX or not text or TS.secret(text) then return end
    sender = TS.full(sender)
    if not sender or sender == self.me then return end
    -- (0.44.14) strangers out in the world are ignored: nothing they send is read or remembered
    if not self:AcceptSender(sender, channel) then self.stats.ignored = (self.stats.ignored or 0) + 1; return end
    local kind, id, i, n, part = text:match("^(%w%w)%^(%w+)%^(%d+)%^(%d+)%^(.*)$")
    if not kind then return end
    i, n = tonumber(i), tonumber(n)
    local key = sender .. ":" .. id
    local p = partial[key]
    if not p then
        p = { parts = {}, got = 0, n = n, t = GetTime() }
        partial[key] = p
    end
    if not p.parts[i] then
        p.parts[i] = part
        p.got = p.got + 1
    end
    if p.got < p.n then return end
    partial[key] = nil
    local payload = table.concat(p.parts)
    self.stats.received = self.stats.received + 1
    local h = self.handlers[kind]
    if h then
        local ok, err = pcall(h, self, payload, sender, channel)
        if not ok then self.CaptureError("msg " .. kind, err) end
    end
end)

-- forget half-received messages after a while
C_Timer.After(60, function()
    local function sweep()
        local now = GetTime()
        for k, p in pairs(partial) do if now - p.t > 120 then partial[k] = nil end end
        C_Timer.After(60, sweep)
    end
    sweep()
end)
