-- TavernScribe: Roads Shared. Who we spend time with outside dungeons, kept apart from runs and cards:
--   the road:          time grouped with someone nearby, outside any instance, and the zones it was spent in
--                      (zone names come from the game, so any zone Forever adds is known without a list)
--   quests:            quests turned in while they were on the same quest, or that their TavernScribe confirmed
--                      they turned in too. Accepting the same quest is not counted.
--   battlegrounds:     the people I queued with and the adventurers I already remember: which battleground,
--                      victory or defeat, and what the scoreboard shows for them. Random teammates are not stored.
-- Everything is recorded only on this computer and never sent to anyone, apart from a quest's ID going to the
-- party when I turn one in, so a companion's TavernScribe can confirm we finished it together.
local ADDON, TS = ...

local MIN_OUTING = 300      -- five minutes together before it counts as an outing
local OUTING_GAP = 600      -- apart (or ungrouped) this long and the outing is over
local TICK = 30
local QUEST_WINDOW = 120    -- seconds either side for a companion's TavernScribe to confirm the same quest
local KEEP_QUESTS, KEEP_OUTINGS, KEEP_BATTLES = 12, 6, 8

local function db() return TS.db end
local function on(key) return db() and db().settings[key] ~= false end

-- someone's road record (created when asked)
function TS:Road(name, create)
    local roads = self.db.roads
    if not roads then roads = {}; self.db.roads = roads end
    local r = roads[name]
    if not r and create then
        r = { secs = 0, outings = 0, zones = {}, sub = {}, quests = {}, questN = 0, recentOutings = {},
              bg = { n = 0, won = 0, lost = 0, left = 0, premade = 0, maps = {}, last = {} } }
        roads[name] = r
    end
    return r
end

local function zoneNow()
    local z = GetRealZoneText and GetRealZoneText()
    if not z or z == "" or TS.secret(z) then return nil end
    local s = GetSubZoneText and GetSubZoneText()
    if not s or s == "" or TS.secret(s) or s == z then s = nil end
    return z, s
end

local function inInstance()
    if not IsInInstance then return false, "none" end
    local inside, itype = IsInInstance()
    return inside and true or false, itype
end

-- is this group member near me? Visible units only (the game shows players roughly within a hundred yards)
local function nearby(unit)
    if UnitIsConnected and not UnitIsConnected(unit) then return false end
    if UnitIsVisible then
        local v = UnitIsVisible(unit)
        if TS.secret(v) then return false end
        return v and true or false
    end
    if UnitInRange then
        local v, checked = UnitInRange(unit)
        if TS.secret(v) then return false end
        return checked ~= false and v and true or false
    end
    return false
end
TS.RoadNearby = nearby

------------------------------------------------------------------------
-- The road: outdoor time together
------------------------------------------------------------------------
local live = {}           -- [name] = { start, last, secs, zones = {} } for the outing in progress
TS.roadLive = live

local function closeOuting(name, o)
    if o.secs > 0 and o.secs < MIN_OUTING then
        -- a brief meeting: counted as crossing paths, never as an outing (nor toward familiarity)
        local r = TS:Road(name, true)
        r.crossed = (r.crossed or 0) + 1
    end
    if o.secs >= MIN_OUTING then
        local r = TS:Road(name, true)
        r.outings = r.outings + 1
        local best, bestS = nil, 0
        for z, s in pairs(o.zones) do if s > bestS then best, bestS = z, s end end
        table.insert(r.recentOutings, 1, { t = o.start, stop = o.last, secs = o.secs, zone = best })
        while #r.recentOutings > KEEP_OUTINGS do table.remove(r.recentOutings) end
        if not r.met then r.met = { t = o.start, where = best, how = "road" } end
    end
    live[name] = nil
end

function TS:RoadTick(dt)
    dt = dt or TICK
    local now = TS.now()
    local inside = inInstance()
    if on("roads") and not inside and not self.run and IsInGroup and IsInGroup() then
        local z, s = zoneNow()
        for _, unit in ipairs(self:GroupUnits()) do
            if unit ~= "player" and nearby(unit) then
                local name = TS.UnitFull(unit)
                if name and name ~= self.me and not self.db.my[name] then
                    local o = live[name]
                    if o and now - o.last > OUTING_GAP then closeOuting(name, o); o = nil end
                    if not o then o = { start = now, last = now, secs = 0, zones = {} }; live[name] = o end
                    o.secs = o.secs + dt
                    o.last = now
                    local r = self:Road(name, true)
                    r.secs = r.secs + dt
                    -- levels as we go, theirs and mine: a line each time either changes (for growing up together)
                    local lv = UnitLevel and UnitLevel(unit)
                    local my = UnitLevel and UnitLevel("player")
                    if type(lv) == "number" and type(my) == "number" and not TS.secret(lv) and not TS.secret(my) and lv > 0 then
                        r.levels = r.levels or {}
                        local last = r.levels[#r.levels]
                        if not last or last.them ~= lv or last.me ~= my then
                            r.levels[#r.levels + 1] = { t = now, them = lv, me = my, zone = z }
                            while #r.levels > 120 do table.remove(r.levels, 1) end
                        end
                    end
                    r.lastAt = now
                    r.firstAt = r.firstAt or now
                    if z then
                        o.zones[z] = (o.zones[z] or 0) + dt
                        r.zones[z] = (r.zones[z] or 0) + dt
                        if s then
                            local k = z .. "|" .. s
                            r.sub[k] = (r.sub[k] or 0) + dt
                        end
                    end
                end
            end
        end
    end
    for name, o in pairs(live) do
        if now - o.last > OUTING_GAP then closeOuting(name, o) end
    end
end

-- everything in progress, closed (logout)
function TS:CloseOutings()
    for name, o in pairs(live) do closeOuting(name, o) end
end
TS:RegisterEvent("PLAYER_LOGOUT", function(self) self:CloseOutings() end)
TS:On("READY", function(self)
    self.db.roads = self.db.roads or {}
    if C_Timer.NewTicker then
        C_Timer.NewTicker(TICK, function() TS.Safe("roads", TS.RoadTick, TS, TICK) end)
    end
end)

------------------------------------------------------------------------
-- Quests completed together
------------------------------------------------------------------------
local onQuest = {}        -- [questID] = { [name] = when they were last seen on it, nearby }
local myTurnIns = {}      -- [questID] = { t, title, zone }, recent, for a companion's confirmation
local questTitle = {}

function TS:QuestCheckAvailable()
    return (C_QuestLog and C_QuestLog.IsUnitOnQuest) and true or false
end

local function titleFor(id)
    if questTitle[id] then return questTitle[id] end
    local t = C_QuestLog and C_QuestLog.GetTitleForQuestID and C_QuestLog.GetTitleForQuestID(id)
    if t and not TS.secret(t) and t ~= "" then return t end
    return nil
end

-- who nearby is on the quests in my log: checked whenever the log changes, so someone who turns in a moment
-- before me is still known to have been on it
function TS:ScanQuestParty()
    if not (on("roads") and self:QuestCheckAvailable() and IsInGroup and IsInGroup()) then return end
    if not (C_QuestLog.GetNumQuestLogEntries and C_QuestLog.GetInfo) then return end
    local now = TS.now()
    local n = C_QuestLog.GetNumQuestLogEntries() or 0
    for i = 1, n do
        local info = C_QuestLog.GetInfo(i)
        local id = info and not info.isHeader and info.questID
        if id and not TS.secret(id) then
            if info.title and not TS.secret(info.title) then questTitle[id] = info.title end
            for _, unit in ipairs(self:GroupUnits()) do
                if unit ~= "player" and nearby(unit) then
                    local ok, yes = pcall(C_QuestLog.IsUnitOnQuest, unit, id)
                    if ok and yes and not TS.secret(yes) then
                        local name = TS.UnitFull(unit)
                        if name then
                            onQuest[id] = onQuest[id] or {}
                            onQuest[id][name] = now
                            -- shared quest activity: both on the same quest (not a completion)
                            local r = self:Road(name, true)
                            r.onSame = r.onSame or {}
                            if not r.onSame[id] then
                                r.onSame[id] = true
                                r.onSameN = (r.onSameN or 0) + 1
                            end
                        end
                    end
                end
            end
        end
    end
end
TS:RegisterEvent("QUEST_LOG_UPDATE", function(self) TS.Debounce("questParty", 2, function() TS.Safe("questParty", TS.ScanQuestParty, TS) end) end)
TS:RegisterEvent("QUEST_COMPLETE", function(self)
    -- the turn-in window: its title, and one last look at who is on it
    local t = GetTitleText and GetTitleText()
    local id = GetQuestID and GetQuestID()
    if id and t and not TS.secret(t) and not TS.secret(id) and t ~= "" then questTitle[id] = t end
    TS.Safe("questParty", TS.ScanQuestParty, TS)
end)

local function recordQuest(name, id, title, zone, how)
    local r = TS:Road(name, true)
    for _, q in ipairs(r.quests) do
        if q.id == id then
            if how == "confirmed" then q.how = "confirmed" end
            return
        end
    end
    r.questN = r.questN + 1
    table.insert(r.quests, 1, { id = id, t = TS.now(), title = title, zone = zone, how = how })
    while #r.quests > KEEP_QUESTS do table.remove(r.quests) end
    if not r.met then r.met = { t = TS.now(), where = zone, how = "quest" } end
end

local theirTurnIns = {}   -- [sender] = { [id] = t }: a companion's turn-in that came before mine
function TS:OnQuestTurnedIn(id)
    if not id or TS.secret(id) or not on("roads") then return end
    if inInstance() then return end -- dungeon quests belong to the run
    local now = TS.now()
    local title = titleFor(id)
    local zone = zoneNow()
    myTurnIns[id] = { t = now, title = title, zone = zone }
    for k, v in pairs(myTurnIns) do if now - v.t > 600 then myTurnIns[k] = nil end end
    if not (IsInGroup and IsInGroup()) then return end
    -- on the quest when I turned it in (or a few minutes before, nearby)
    local seen = onQuest[id] or {}
    for _, unit in ipairs(self:GroupUnits()) do
        if unit ~= "player" then
            local name = TS.UnitFull(unit)
            if name and name ~= self.me then
                local yes = false
                if nearby(unit) and self:QuestCheckAvailable() then
                    local ok, r = pcall(C_QuestLog.IsUnitOnQuest, unit, id)
                    yes = ok and r and not TS.secret(r) or false
                end
                -- on it as I turned it in: a probable shared completion (only their TavernScribe can confirm it)
                if yes or (seen[name] and now - seen[name] < 600) then recordQuest(name, id, title, zone, "probable") end
            end
        end
    end
    onQuest[id] = nil
    -- a companion's TavernScribe told us moments ago they turned in the same quest
    for sender, list in pairs(theirTurnIns) do
        local t = list[id]
        if t and math.abs(now - t) <= QUEST_WINDOW then recordQuest(sender, id, title, zone, "confirmed") end
        list[id] = nil
    end
    -- and tell the party's TavernScribe, so they can confirm we finished it together
    self:Send("QT", tostring(id), "GROUP")
end
TS:RegisterEvent("QUEST_TURNED_IN", function(self, id) TS.Safe("questTurnIn", TS.OnQuestTurnedIn, TS, id) end)

-- a companion's TavernScribe says they turned in a quest: if I turned in the same one moments ago, it's confirmed
-- (and if I turn it in moments later, my own message confirms it for them)
TS.handlers.QT = function(self, data, sender)
    local id = tonumber(data)
    if not id or not on("roads") then return end
    local now = TS.now()
    local mine = myTurnIns[id]
    if mine and math.abs(now - mine.t) <= QUEST_WINDOW then
        recordQuest(sender, id, mine.title, mine.zone, "confirmed")
    else
        theirTurnIns[sender] = theirTurnIns[sender] or {}
        theirTurnIns[sender][id] = now
    end
end
------------------------------------------------------------------------
-- Battlegrounds
------------------------------------------------------------------------
local homeParty = {}      -- the people in my group before I entered (queued together)
local bg                  -- the battleground in progress: { map, t, members = { [name] = premade? }, done }

-- my outdoor party, remembered so I know who I queued with
TS:On("GROUP_CHANGED", function(self)
    if inInstance() then return end
    local now = {}
    for _, unit in ipairs(self:GroupUnits()) do
        if unit ~= "player" then
            local n = TS.UnitFull(unit)
            if n then now[n] = true end
        end
    end
    homeParty = now
end)

local function scoreRows()
    local out = {}
    local n = GetNumBattlefieldScores and GetNumBattlefieldScores() or 0
    if TS.secret(n) then return out end
    local function val(v) if v == nil or TS.secret(v) then return nil end return v end
    for i = 1, n do
        local row
        if C_PvP and C_PvP.GetScoreInfo then
            local s = C_PvP.GetScoreInfo(i)
            if s and val(s.name) then
                row = { name = s.name, kb = val(s.killingBlows), hk = val(s.honorableKills), deaths = val(s.deaths),
                        dmg = val(s.damageDone), heal = val(s.healingDone), team = val(s.faction), obj = {} }
                for _, st in ipairs(s.stats or {}) do
                    local label, v = val(st.name), val(st.pvpStatValue)
                    if label and v then row.obj[#row.obj + 1] = { label, v } end
                end
            end
        elseif GetBattlefieldScore then
            -- the older scoreboard: the first four values and the team are in the same place on every client;
            -- damage and healing are not, so they're left out rather than guessed
            local name, kb, hk, deaths, _, team = GetBattlefieldScore(i)
            if val(name) then
                row = { name = name, kb = val(kb), hk = val(hk), deaths = val(deaths), team = val(team), obj = {} }
                local cols = GetNumBattlefieldStats and GetNumBattlefieldStats() or 0
                for c = 1, (TS.secret(cols) and 0 or cols) do
                    local label = GetBattlefieldStatInfo and GetBattlefieldStatInfo(c)
                    local v = GetBattlefieldStatData and GetBattlefieldStatData(i, c)
                    if val(label) and val(v) then row.obj[#row.obj + 1] = { label, v } end
                end
            end
        end
        if row then out[TS.full(row.name) or row.name] = row end
    end
    return out
end
TS.BattleScoreRows = scoreRows

function TS:StartBattle()
    local map = GetInstanceInfo and GetInstanceInfo()
    if not map or TS.secret(map) then return end
    bg = { map = map, t = TS.now(), members = {} }
    self:ScanBattleMembers()
end

-- my team: who I queued with, and anyone I already remember. Nobody else is kept.
function TS:ScanBattleMembers()
    if not bg then return end
    for _, unit in ipairs(self:GroupUnits()) do
        if unit ~= "player" then
            local info = self:UnitInfo(unit)
            local name = info and info.name
            if name and name ~= self.me and bg.members[name] == nil then
                local premade = homeParty[name] and true or false
                local known = self:Player(name) ~= nil and (#self:AdventurerRuns(name) > 0 or self:Road(name) ~= nil
                    or next(self:Player(name).votes or {}) ~= nil)
                if premade or known then
                    bg.members[name] = premade
                    if premade then
                        local p = self:Player(name, true)
                        p.class, p.race, p.level = info.class, info.race, info.level
                        p.guild = info.guild or p.guild
                        p.lastSeen = TS.now()
                    end
                end
            end
        end
    end
end

-- the match is over (or I left it): what each companion did, and whether we won
function TS:FinishBattle(result)
    if not bg or bg.done then return end
    bg.done = true
    -- the scoreboard is read only while still inside: after leaving it may be empty, or the last match's
    local inside, itype = inInstance()
    local rows = (inside and itype == "pvp") and scoreRows() or {}
    local mineRow = rows[self.me]
    local winner = GetBattlefieldWinner and GetBattlefieldWinner()
    if TS.secret(winner) then winner = nil end
    if not result then
        if winner ~= nil then
            local team = mineRow and mineRow.team
            if team == nil and UnitFactionGroup then
                local f = UnitFactionGroup("player")
                team = (f == "Horde" and 0) or (f == "Alliance" and 1) or nil
            end
            if team ~= nil then result = (team == winner) and "won" or "lost" end
        end
        result = result or "left"
    end
    for name, premade in pairs(bg.members) do
        local r = self:Road(name, true)
        local b = r.bg
        b.n = b.n + 1
        if result == "won" then b.won = b.won + 1 elseif result == "lost" then b.lost = b.lost + 1 else b.left = b.left + 1 end
        if premade then b.premade = b.premade + 1 end
        b.maps[bg.map] = (b.maps[bg.map] or 0) + 1
        local row = rows[name]
        local e = { t = bg.t, map = bg.map, res = result, premade = premade }
        if row then e.kb, e.hk, e.deaths, e.dmg, e.heal, e.obj = row.kb, row.hk, row.deaths, row.dmg, row.heal, row.obj end
        table.insert(b.last, 1, e)
        while #b.last > KEEP_BATTLES do table.remove(b.last) end
        if not r.met then r.met = { t = bg.t, where = bg.map, how = "bg" } end
    end
    bg = nil
end

function TS:CheckBattle()
    local inside, itype = inInstance()
    if inside and itype == "pvp" then
        if not on("battles") then return end
        if not bg then self:StartBattle() end
    elseif bg then
        self:FinishBattle(nil)
    end
end
TS:RegisterEvent("PLAYER_ENTERING_WORLD", function(self) C_Timer.After(1.5, function() TS.Safe("battle", TS.CheckBattle, TS) end) end)
TS:RegisterEvent("ZONE_CHANGED_NEW_AREA", function(self) C_Timer.After(1.5, function() TS.Safe("battle", TS.CheckBattle, TS) end) end)
TS:RegisterEvent("GROUP_ROSTER_UPDATE", function(self) if bg then TS.Debounce("battleMembers", 2, function() TS.Safe("battle", TS.ScanBattleMembers, TS) end) end end)
TS:RegisterEvent("UPDATE_BATTLEFIELD_SCORE", function(self)
    if not bg or bg.done then return end
    local w = GetBattlefieldWinner and GetBattlefieldWinner()
    if w ~= nil and not TS.secret(w) then TS.Safe("battle", TS.FinishBattle, TS, nil) end
end)
function TS:CurrentBattle() return bg end

------------------------------------------------------------------------
-- Reading it back
------------------------------------------------------------------------
local function dur(s)
    s = math.floor(s or 0)
    if s >= 3600 then
        local h, m = math.floor(s / 3600), math.floor((s % 3600) / 60)
        return h .. "h" .. (m > 0 and (" " .. m .. "m") or "")
    end
    return math.max(1, math.floor(s / 60)) .. "m"
end
TS.RoadDuration = dur

local function topKeys(t, k)
    local list = {}
    for key, v in pairs(t or {}) do list[#list + 1] = { k = key, v = v } end
    table.sort(list, function(a, b) if a.v ~= b.v then return a.v > b.v end return a.k < b.k end)
    local out = {}
    for i = 1, math.min(k, #list) do out[i] = list[i] end
    return out
end
TS.RoadTop = topKeys

-- how many times we've been together: dungeon runs, outings and battlegrounds (quests happen on outings)
function TS:TimesTogether(name)
    local r = self:Road(name)
    local n = #self:AdventurerRuns(name)
    if r then n = n + (r.outings or 0) + (r.bg and r.bg.n or 0) end
    return n
end

-- quests completed together, by evidence: confirmed by both TavernScribes, or probable (they were on it
-- when I turned it in); and quests we were both on (activity, not completion)
function TS:QuestCounts(name)
    local r = self:Road(name)
    if not r then return 0, 0, 0 end
    local confirmed, probable = 0, 0
    for _, q in ipairs(r.quests or {}) do if q.how == "confirmed" then confirmed = confirmed + 1 else probable = probable + 1 end end
    -- older entries beyond the kept list were counted in questN without their kind: treat them as probable
    local kept = #(r.quests or {})
    probable = probable + math.max(0, (r.questN or 0) - kept)
    return confirmed, probable, r.onSameN or 0
end

-- the short version for the roster: "2h on the road · 5 quests · 3 battlegrounds"
function TS:RoadShort(name, max)
    local r = self:Road(name)
    if not r then return nil end
    local parts = {}
    if (r.secs or 0) >= MIN_OUTING then parts[#parts + 1] = dur(r.secs) .. " on the road" end
    if (r.questN or 0) > 0 then parts[#parts + 1] = r.questN .. (r.questN == 1 and " quest" or " quests") .. " together" end
    if r.bg and r.bg.n > 0 then parts[#parts + 1] = r.bg.n .. (r.bg.n == 1 and " battleground" or " battlegrounds") end
    if #parts == 0 then return nil end
    max = max or #parts
    return table.concat(parts, " · ", 1, math.min(max, #parts))
end

-- the profile's section, as lines
function TS:RoadLines(name)
    local r = self:Road(name)
    local out = {}
    if not r then return out end
    if (r.secs or 0) >= 60 then
        local z = topKeys(r.zones, 3)
        local where = {}
        for _, e in ipairs(z) do where[#where + 1] = e.k .. " (" .. dur(e.v) .. ")" end
        out[#out + 1] = "Grouped nearby for " .. dur(r.secs) .. (r.outings > 0 and (" over " .. r.outings .. (r.outings == 1 and " outing" or " outings")) or "")
            .. (#where > 0 and (", mostly in " .. table.concat(where, ", ")) or "") .. "."
        local s = topKeys(r.sub, 1)[1]
        if s and s.v >= MIN_OUTING then
            local zone, sub = s.k:match("^(.-)|(.+)$")
            if sub then out[#out + 1] = "Most often around " .. sub .. ", " .. zone .. "." end
        end
    end
    local confirmed, probable, onSame = self:QuestCounts(name)
    if confirmed + probable > 0 then
        local q = r.quests[1]
        local kinds = {}
        if confirmed > 0 then kinds[#kinds + 1] = confirmed .. " confirmed" end
        if probable > 0 then kinds[#kinds + 1] = probable .. " probable" end
        out[#out + 1] = "Quests completed together: " .. table.concat(kinds, ", ") .. (q and (", most recently " .. (q.title or "a quest") .. (q.zone and (" in " .. q.zone) or "")
            .. ", " .. date("%b %d", q.t)) or "") .. "."
            .. "  |cffaaaaaa(confirmed: both TavernScribes saw it turned in; probable: they were on it when you turned it in)|r"
    end
    if onSame > 0 then out[#out + 1] = "On the same quests: " .. onSame .. (onSame == 1 and " quest" or " quests") .. " in both your logs at once." end
    if (r.crossed or 0) > 0 then out[#out + 1] = "Crossed paths briefly " .. r.crossed .. (r.crossed == 1 and " time." or " times.") end
    if r.levels and #r.levels >= 2 then
        local a, b = r.levels[1], r.levels[#r.levels]
        if b.them > a.them or b.me > a.me then
            out[#out + 1] = string.format("Levels on the road: they went from %d to %d, you from %d to %d.", a.them, b.them, a.me, b.me)
        end
    end
    local b = r.bg
    if b and b.n > 0 then
        local top = topKeys(b.maps, 2)
        local m = top[1] and top[1].v > 1 and (not top[2] or top[2].v < top[1].v) and top[1] or nil
        local res = {}
        if b.won > 0 then res[#res + 1] = b.won .. " won" end
        if b.lost > 0 then res[#res + 1] = b.lost .. " lost" end
        if b.left > 0 then res[#res + 1] = b.left .. " left early" end
        out[#out + 1] = "Battlegrounds together: " .. b.n .. " (" .. table.concat(res, ", ") .. ")" .. (m and (", most often " .. m.k) or "")
            .. (b.premade > 0 and (b.premade == b.n and ", always queued together" or (", queued together " .. b.premade .. " times")) or "") .. "."
        local e = b.last[1]
        if e then
            local bits = {}
            for _, o in ipairs(e.obj or {}) do if (tonumber(o[2]) or 0) > 0 and #bits < 2 then bits[#bits + 1] = o[2] .. " " .. o[1]:lower() end end
            if e.kb and e.kb > 0 then bits[#bits + 1] = e.kb .. (e.kb == 1 and " killing blow" or " killing blows") end
            if e.heal and e.heal > 0 and #bits < 3 then bits[#bits + 1] = (TS.FormatNumber or tostring)(e.heal) .. " healing" end
            local word = (e.res == "won" and "won") or (e.res == "lost" and "lost") or "left before the end"
            out[#out + 1] = "Last: " .. e.map .. ", " .. word .. ", " .. date("%b %d", e.t) .. (#bits > 0 and (", " .. table.concat(bits, ", ")) or "") .. "."
        end
    end
    return out
end

-- for /ts status
function TS:RoadStatus()
    local n, secs = 0, 0
    for _, r in pairs(self.db.roads or {}) do n = n + 1; secs = secs + (r.secs or 0) end
    local q = self:QuestCheckAvailable() and "the game tells whether party members are on a quest" or "the game doesn't say who is on a quest, so only companions' TavernScribe can confirm one"
    return string.format("Roads shared: %d companions outside dungeons, %s grouped nearby. Shared quests: %s.%s",
        n, dur(secs), q, bg and (" In " .. bg.map .. " now.") or "")
end
