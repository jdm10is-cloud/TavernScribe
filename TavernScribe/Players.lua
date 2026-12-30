-- TavernScribe: the adventurers we remember (guildmates and pugs alike)
local ADDON, TS = ...

function TS:Player(name, create)
    if not name then return nil end
    local p = self.db.players[name]
    if not p and create then
        p = { cards = {}, votes = {}, runs = 0, withMe = 0 }
        self.db.players[name] = p
    end
    return p
end

------------------------------------------------------------------------
-- Group helpers
------------------------------------------------------------------------
function TS:GroupUnits()
    local units = { "player" }
    if IsInRaid and IsInRaid() then
        units = {}
        for i = 1, (GetNumGroupMembers() or 0) do units[#units + 1] = "raid" .. i end
    elseif IsInGroup and IsInGroup() then
        for i = 1, (GetNumSubgroupMembers and GetNumSubgroupMembers() or (GetNumGroupMembers() - 1)) do
            units[#units + 1] = "party" .. i
        end
    end
    return units
end

-- My guild's member list, so guildmates are recognized even when the game hasn't told us
-- their guild yet (it often hasn't, right after they join the group)
TS.guildRoster = {}
local function rosterKey(name) return name and TS.short(name):lower() end
function TS:RefreshGuildRoster()
    if not (GetNumGuildMembers and GetGuildRosterInfo) then return end
    local n = GetNumGuildMembers()
    if TS.secret(n) or not n or n == 0 then return end
    local list = {}
    for i = 1, n do
        local ok, name = pcall(GetGuildRosterInfo, i)
        if ok and name and not TS.secret(name) then
            list[rosterKey(name)] = true
            list[name:lower()] = true
            -- (0.45.11) and the name as the group knows it: on Forever the roster's "Name Surname-Realm" (or
            -- "Name-Surname") never matched the group's "Name Surname", so a guildmate whose guild the game
            -- hadn't sent yet was taken for a pug
            local full = TS.full(name)
            if full then list[full:lower()] = true end
        end
    end
    TS.guildRoster = list
    -- (0.45.20) joins held while the roster loaded are decided now (UI/Recognition.lua)
    TS.guildRosterReady = true
    TS.guildRosterLate = nil
    if TS.ResolveHeldRecognition then TS:ResolveHeldRecognition() end
end
-- (0.45.20) a guildmate by either source: the roster, or the guild the game sent for them
function TS:IsGuildmateNow(name, p)
    if self:IsGuildmate(name) then return true end
    local g = self:MyGuild()
    p = p or self:Player(name)
    return (g and p and p.guild == g) and true or false
end
-- (0.45.20) still in my group right now
function TS:InGroupNow(name)
    for _, unit in ipairs(self:GroupUnits()) do
        local info = self:UnitInfo(unit)
        if info and info.name == name then return true end
    end
    return false
end
function TS:IsGuildmate(name)
    if not name then return false end
    local r = TS.guildRoster
    if r[name:lower()] or r[rosterKey(name)] then return true end
    local full = TS.full(name)
    return full and r[full:lower()] or false
end
TS:RegisterEvent("GUILD_ROSTER_UPDATE", function(self) TS.Debounce("roster", 1, function() TS:RefreshGuildRoster() end) end)
TS:On("RUN_STARTED", function(self)
    if C_GuildInfo and C_GuildInfo.GuildRoster then pcall(C_GuildInfo.GuildRoster) end
    C_Timer.After(2, function() TS:RefreshGuildRoster() end)
end)
TS:On("READY", function(self)
    if C_GuildInfo and C_GuildInfo.GuildRoster then pcall(C_GuildInfo.GuildRoster) elseif GuildRoster then pcall(GuildRoster) end
    C_Timer.After(3, function() TS:RefreshGuildRoster() end)
end)

function TS:MyGuild()
    local g = GetGuildInfo and GetGuildInfo("player")
    if TS.secret(g) then return nil end
    return g
end

-- Who this unit is, for the record and the story
function TS:UnitInfo(unit)
    local name = TS.UnitFull(unit)
    if not name then return nil end
    local short = TS.short(name)
    if short == (UNKNOWNOBJECT or "Unknown") or short == "Unknown" or short == "" then return nil end -- still loading
    local _, class = UnitClass(unit)
    local _, race = UnitRace(unit)
    local guild = GetGuildInfo and GetGuildInfo(unit)
    if TS.secret(guild) then guild = nil end
    if not guild and self:IsGuildmate(name) then guild = self:MyGuild() end
    local faction = UnitFactionGroup and UnitFactionGroup(unit)
    if TS.secret(faction) then faction = nil end
    return {
        name = name, class = class, race = race, sex = UnitSex and UnitSex(unit) or 2,
        level = UnitLevel(unit), guild = guild, faction = faction,
    }
end

------------------------------------------------------------------------
-- Specs: from my own talents, from guildmates' TavernScribe, or by inspecting
------------------------------------------------------------------------
local function tabInfoPoints(i, inspect)
    if not GetTalentTabInfo then return nil end
    local a, b, c, d, e = GetTalentTabInfo(i, inspect)
    if type(a) == "number" and type(b) == "string" then return tonumber(e) end -- newer: id, name, desc, icon, points
    return tonumber(c)                                                         -- classic: name, icon, points
end
-- Count ranks talent by talent. Works whatever order GetTalentTabInfo returns things in.
local function rankPoints(i, inspect)
    if not GetNumTalents or not GetTalentInfo then return nil end
    local n = GetNumTalents(i, inspect)
    if type(n) ~= "number" or n == 0 then return nil end
    local total = 0
    for j = 1, n do
        local r = { GetTalentInfo(i, j, inspect) }
        local rank = r[5]                                      -- name, icon, tier, column, rank, maxRank
        if type(r[1]) == "number" and type(r[2]) == "string" then rank = r[6] end -- id first: shifted by one
        if type(rank) == "number" then total = total + rank end
    end
    return total
end
local function tabPoints(i, inspect)
    local a = tabInfoPoints(i, inspect)
    local b = rankPoints(i, inspect)
    if b and b > 0 then return b end
    return a
end
TS.tabPoints, TS.tabInfoPoints, TS.rankPoints = tabPoints, tabInfoPoints, rankPoints

function TS:SpecFromTalents(class, inspect)
    local order = TS.PHRASES.specOrder[class]
    if not order then return nil end
    local pts = {}
    for i = 1, 3 do
        local ok, n = pcall(tabPoints, i, inspect)
        pts[i] = (ok and tonumber(n)) or 0
    end
    local best, second = 1, nil
    for i = 2, 3 do if pts[i] > pts[best] then best = i end end
    for i = 1, 3 do if i ~= best and (not second or pts[i] > pts[second]) then second = i end end
    if pts[best] < 11 then return nil end
    -- Hybrids are hybrids: two trees close to each other, at any level (11/10, 21/18, 31/20...)
    if pts[second] >= 8 and pts[second] >= pts[best] * 0.6 then return "Hybrid" end
    return order[best]
end

function TS:MySpec()
    local _, class = UnitClass("player")
    return self:SpecFromTalents(class, false)
end

-- Inspect group members we don't know the spec of (out of combat only, gently)
local inspectQueue, inspecting = {}, nil
function TS:QueueInspect(unit, name)
    if not NotifyInspect or not CanInspect then return end
    local p = self:Player(name)
    if p and p.spec and p.specAt and TS.now() - p.specAt < 3600 then return end
    inspectQueue[#inspectQueue + 1] = { unit = unit, name = name }
    TS.Debounce("inspect", 2, function() TS:NextInspect() end)
end
function TS:NextInspect()
    if inspecting or InCombatLockdown() then return end
    local q = table.remove(inspectQueue, 1)
    if not q then return end
    if not UnitExists(q.unit) or TS.UnitFull(q.unit) ~= q.name or not CanInspect(q.unit) then
        return TS:NextInspect()
    end
    inspecting = q
    pcall(NotifyInspect, q.unit)
    C_Timer.After(5, function()
        if inspecting == q then inspecting = nil; TS:NextInspect() end
    end)
end
TS:RegisterEvent("INSPECT_READY", function(self)
    local q = inspecting
    if not q then return end
    inspecting = nil
    local _, class = UnitClass(q.unit)
    local spec, trees = self:SpecFromTalents(class, true)
    if spec then
        local p = self:Player(q.name, true)
        p.spec, p.specAt, p.specTrees = spec, TS.now(), trees
        if self.run and self.run.members[q.name] then self.run.members[q.name].spec = spec; self.run.members[q.name].specTrees = trees end
    end
    if ClearInspectPlayer then pcall(ClearInspectPlayer) end
    C_Timer.After(2, function() TS:NextInspect() end)
end)

------------------------------------------------------------------------
-- Remembering people we group with, and telling me when someone known joins
------------------------------------------------------------------------
local seenInGroup = {}
-- (0.45.20) after a login or /reload everyone already in the group counts as known, not as just joined
local QUIET = 10
local quietUntil = (GetTime and GetTime() or 0) + QUIET
function TS:ScanGroup(baseline)
    local quiet = baseline or (GetTime and GetTime() < quietUntil)
    local now = {}
    local myGuild = self:MyGuild()
    for _, unit in ipairs(self:GroupUnits()) do
        local info = self:UnitInfo(unit)
        if info and info.name ~= self.me then
            now[info.name] = true
            local p = self:Player(info.name, true)
            local prevSeen = p.lastSeen
            p.class, p.race, p.sex, p.level = info.class, info.race, info.sex, info.level
            -- the levels we were at when we first met (theirs, mine): kept once, for growing up together later
            if not p.metLevel and type(info.level) == "number" and info.level > 0 then
                p.metLevel = info.level
                local my = UnitLevel and UnitLevel("player")
                if type(my) == "number" and not TS.secret(my) then p.metMyLevel = my end
                p.metAt = p.metAt or TS.now()
            end
            p.guild = info.guild
            p.lastSeen = TS.now()
            if not seenInGroup[info.name] then
                seenInGroup[info.name] = true
                self:QueueInspect(unit, info.name)
                -- someone we remember: a notice, only to me (UI/Recognition.lua)
                if self.QueueRecognition and not quiet then self:QueueRecognition(info.name, prevSeen, true) end
            end
        end
    end
    for name in pairs(seenInGroup) do if not now[name] then seenInGroup[name] = nil end end
    self:Fire("GROUP_CHANGED")
end
TS:RegisterEvent("GROUP_ROSTER_UPDATE", function(self) TS.Debounce("group", 1, function() TS:ScanGroup() end) end)
-- (0.45.20) the group present at load is the baseline, even if no roster update arrives
TS:On("READY", function(self) TS:ScanGroup(true) end)

------------------------------------------------------------------------
-- Reputation text: "Ran with the guild 3 times · Hero ×2 · Cards: Floor Inspector, The Kicker"
------------------------------------------------------------------------


function TS:ReputationText(name, short)
    local p = self:Player(name)
    if not p then return "" end
    local parts = {}
    if (p.runs or 0) > 0 and not short then parts[#parts + 1] = "ran with the guild " .. p.runs .. (p.runs == 1 and " time" or " times") end
    -- serious verdicts first and always shown; then the rest, most votes first. In the short form (the roster)
    -- two at most and a count of the rest, so a long list is never cut off mid-word
    local list = {}
    for i, v in ipairs(TS.VOTE_ORDER) do
        local n = p.votes and p.votes[v]
        if n and n > 0 then
            local serious = TS.VOTE_INFO[v] and TS.VOTE_INFO[v].tier == "serious"
            list[#list + 1] = { v = v, n = n, s = serious, i = i }
        end
    end
    table.sort(list, function(a, b)
        if a.s ~= b.s then return a.s end
        if a.n ~= b.n then return a.n > b.n end
        return a.i < b.i
    end)
    local shown = 0
    for _, e in ipairs(list) do
        if short and shown >= 2 and not e.s then
            parts[#parts + 1] = "|cffaaaaaa+" .. (#list - shown) .. " more|r"
            break
        end
        parts[#parts + 1] = TS.VoteColor(e.v) .. self:VoteName(e.v, p) .. (e.n > 1 and (" x" .. e.n) or "") .. "|r"
        shown = shown + 1
    end
    local cards = {}
    local seen = {}
    for i = #(p.cards or {}), 1, -1 do
        local c = p.cards[i]
        local def = TS.CARDS[c.c]
        if def and not seen[c.c] and #cards < (short and 2 or 3) and not (self.CardSuperseded and self:CardSuperseded(c, name)) then
            seen[c.c] = true
            cards[#cards + 1] = TS.QUALITY[TS:ShownQ(c, name)].hex .. TS:CardTitle(def, p.class) .. "|r"
        end
    end
    if #cards > 0 and not short then parts[#parts + 1] = "cards: " .. table.concat(cards, ", ") end
    if short and (p.runs or 0) > 0 then parts[#parts + 1] = "|cffaaaaaa" .. p.runs .. (p.runs == 1 and " run|r" or " runs|r") end
    -- (0.40) your newest journal entry, shown only on your own screen
    local j = p.journal and p.journal[#p.journal]
    if j and j.text and not short then parts[#parts + 1] = "\"" .. (#j.text > 80 and (j.text:sub(1, 77) .. "...") or j.text) .. "\"" end
    return table.concat(parts, " · ")
end

------------------------------------------------------------------------
-- Tooltips on players
------------------------------------------------------------------------
if TooltipDataProcessor and Enum and Enum.TooltipDataType and Enum.TooltipDataType.Unit then
    TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Unit, function(tt)
        if tt ~= GameTooltip or not TS.db or not TS.db.settings.tooltip then return end
        local _, unit = tt:GetUnit()
        if not unit or TS.secret(unit) or not UnitIsPlayer(unit) then return end
        local name = TS.UnitFull(unit)
        if not name or name == TS.me then return end
        local text = TS:ReputationText(name, true)
        if text ~= "" then tt:AddLine("|cffc8a165TavernScribe:|r " .. text, 1, 1, 1, true) end
    end)
end

------------------------------------------------------------------------
-- (0.40) Your Private Journal: dated entries about someone, kept on this computer only. Never sent to anyone,
-- never shared with the guild, never read by the storyteller. The single note of earlier versions becomes the
-- first entry, marked as an earlier note (its date was never recorded, so none is invented).
------------------------------------------------------------------------
TS.JOURNAL_MAX = 2000
function TS:MigrateJournal(pl)
    if not pl then return end
    if pl.note and pl.note ~= "" then
        pl.journal = pl.journal or {}
        table.insert(pl.journal, 1, { id = 1, text = pl.note, earlier = true })
    end
    pl.note = nil
end
TS:On("READY", function(self)
    for _, pl in pairs(self.db.players or {}) do if pl.note ~= nil then self:MigrateJournal(pl) end end
end)
function TS:Journal(name)
    local pl = self:Player(name)
    if not pl then return {} end
    if pl.note ~= nil then self:MigrateJournal(pl) end
    pl.journal = pl.journal or {}
    return pl.journal
end
-- add (id nil), edit (id given) or remove (text empty) an entry
function TS:SaveJournal(name, id, text)
    local list = self:Journal(name)
    text = (text or ""):gsub("^%s+", ""):gsub("%s+$", "")
    text = text:sub(1, TS.JOURNAL_MAX)
    if id then
        for i, e in ipairs(list) do
            if e.id == id then
                if text == "" then table.remove(list, i) else e.text = text; e.edited = TS.now() end
                return true
            end
        end
        return false
    end
    if text == "" then return false end
    local maxId = 0
    for _, e in ipairs(list) do if (e.id or 0) > maxId then maxId = e.id end end
    -- the expedition it follows: the most recent run you shared with them, if it was within the last day
    local recent
    for _, run in pairs(self.db.runs or {}) do
        if run.members and run.members[name] and run.members[self.me] and TS.now() - (run.stop or 0) < 86400 and (not recent or (run.stop or 0) > (recent.stop or 0)) then recent = run end
    end
    table.insert(list, { id = maxId + 1, t = TS.now(), text = text, dungeon = recent and recent.dungeon or nil })
    return true
end
function TS:DeleteJournal(name, id) return self:SaveJournal(name, id, "") end
