-- TavernScribe: the storyteller.
-- A tale is planned before a single sentence is chosen: who tells it (a real quest giver of your
-- faction for that dungeon, or your capital's innkeeper), the mood, who each companion is in this
-- story (from what they actually did), one or two running threads that start early and pay off at the
-- end, the dungeon's acts, and what the company remembers from earlier visits. Then five paragraphs are
-- written from that plan, in the narrator's voice. Nothing is invented: every claim comes from the record.
local ADDON, TS = ...
local P = TS.PHRASES
local classicStory = TS.Story

------------------------------------------------------------------------
-- Randomness that reads the same every time a tale is opened, and avoids repeating itself
------------------------------------------------------------------------
local function rng(seed)
    local s = seed % 2147483647
    if s <= 0 then s = s + 2147483646 end
    return function(n)
        s = (s * 16807) % 2147483647
        if not n then return s / 2147483647 end
        return (s % n) + 1
    end
end

local Plan = {}
Plan.__index = Plan

local function untag(line) return line and (line:gsub("^!c ", "")) end

-- 0.38: a line may name the fact it needs before it can be said ("!req:roster ", "!req:kill:Jammal'an ",
-- "!req:roster,after "). A line whose fact the record doesn't hold is left out; the tag never reaches the tale.
function Plan:gateOK(g)
    local run = self.run or {}
    local kill = g:match("^kill:(.+)$")
    if kill then
        for _, b in ipairs(run.bosses or {}) do if b.killed and b.name and b.name:find(kill, 1, true) then return true end end
        return false
    end
    if g == "roster" then
        -- the same company as the last visit here: all but one of them were there last time too
        local prev
        for _, other in pairs(TS.db.runs or {}) do
            if other ~= run and other.dungeon == run.dungeon and (other.stop or 0) < (run.start or TS.now()) and (not prev or (other.stop or 0) > (prev.stop or 0)) then prev = other end
        end
        if not prev or not prev.members then return false end
        local n, shared = 0, 0
        for name in pairs(run.members or {}) do n = n + 1; if prev.members[name] then shared = shared + 1 end end
        return n > 0 and shared >= math.max(n - 1, 2)
    end
    if g == "after" then
        -- someone left, and the company still beat a boss after it
        for _, m in pairs(run.members or {}) do
            if m.left then
                for _, b in ipairs(run.bosses or {}) do if b.killed and b.t and b.t > m.left then return true end end
            end
        end
        return false
    end
    if g == "finished" then return self.finished ~= false end
    -- (0.40) the line calls its subject "the druid": only when no one else in the company shares the class
    if g == "uniqueclass" then
        local m = self.gateSubject
        if not (m and m.class) then return false end
        local n = 0
        for _, o in pairs(run.members or {}) do if o.class == m.class then n = n + 1 end end
        return n == 1
    end
    if g == "noleaver" then
        for _, m in pairs(run.members or {}) do if TS:LeftEarly(run, m) then return false end end
        return true
    end
    local T = self.ctheme
    local c = T and T.central
    if g == "cdeathless" then return c ~= nil and c.deaths == 0 and next(c.m.stats or {}) ~= nil end
    if g == "pairstayed" then return c ~= nil and T.partner ~= nil and not c.left and not T.partner.left end
    if g == "xkinds" then
        local x = self.cfacts and self.cfacts.prepared
        return x ~= nil and x.m.stats and x.m.stats.consumBy ~= nil and next(x.m.stats.consumBy) ~= nil
    end
    return false
end
function Plan:gated(list)
    local out, any = {}, false
    for _, l in ipairs(list) do
        local req, rest = l:match("^!req:(%S+)%s+(.*)$")
        if req then
            any = true
            local ok = true
            for g in req:gmatch("[^,]+") do if not self:gateOK(g) then ok = false end end
            if ok then out[#out + 1] = rest end
        else
            out[#out + 1] = l
        end
    end
    return any and out or list
end
-- (0.45.10) A narrator's own variants for a shared line (TS.VOICE_VARIANTS, Data/VoiceVariants.lua), found by the
-- shared list itself: "magni" for every telling in Magni's voice, "magni:rival" for a rival telling only (preferred).
-- Three times in four the narrator's own; otherwise the shared lines, so a narrator doesn't say it the same way
-- every time. Nothing registered: the shared list, as before.
function Plan:voicePool(list)
    local reg = TS.VOICE_POOLS and TS.VOICE_POOLS[list]
    if not reg or not self.narratorKey then return list end
    local own = (self.retellAttitude == "rival" and reg[self.narratorKey .. ":rival"]) or reg[self.narratorKey]
    if not own or #own == 0 then return list end
    if self.r() < 0.75 then return own end
    return list
end
function Plan:pick(list)
    if type(list) ~= "table" or #list == 0 then return nil end
    local ownFact = self:ownFactPool() == list
    list = self:voicePool(list)
    list = self:gated(list)
    if #list == 0 then return nil end
    if not ownFact then list = self:dropToldFacts(list) end
    if #list == 0 then return nil end
    if self.serious then
        local plain = {}
        for _, l in ipairs(list) do if not l:find("^!c ") then plain[#plain + 1] = l end end
        if #plain == 0 then self.omitted = (self.omitted or 0) + 1; return nil end -- nothing but jokes: a serious narrator leaves the beat out
        list = plain
    end
    if self.formal and #list > 1 then
        local clean = {}
        for _, l in ipairs(list) do
            local low, bad = l:lower(), false
            for _, w in ipairs(TS.SLANG or {}) do if low:find(w) then bad = true break end end
            if not bad then clean[#clean + 1] = l end
        end
        if #clean > 0 then list = clean end
    end
    if self.tone == "light" and #list > 1 then
        local jokes = {}
        for _, l in ipairs(list) do if l:find("^!c ") then jokes[#jokes + 1] = l end end
        if #jokes > 0 and self.r() < 0.75 then list = jokes end
    end
    return untag(self:pickRaw(list))
end
-- Which idea a line expresses ("the healer kept them alive", "nothing got past the tank"...): the same idea is
-- said once a tale, however it's worded, and an idea used in many recent tales is rested a while
-- (0.45.10: matched without regard to case, so "No one fell" and "no one fell" are one idea)
local function conceptOf(line)
    local low = line:lower()
    for key, pats in pairs(TS.CONCEPTS or {}) do
        for _, p in ipairs(pats) do if low:find(p:lower(), 1, true) then return key end end
    end
end
-- (0.45.10) A fact of the record ("nobody died") is told once a tale. Once said, other lines saying it are left
-- out, and a beat whose every choice would say it again is left out whole (pick returns nothing).
TS.ONCE_FACTS = TS.ONCE_FACTS or { noneFell = true }
-- The narrator's own line for it (a voice's "nobody died", rival or not) is the one told: shared lines saying the
-- same give way to it, wherever they come first. An opening whose every choice says it keeps one (a tale needs its
-- opening); then the narrator's own line is still told, the one place two can meet.
function Plan:ownFactPool()
    if self.deaths ~= 0 or not self.np then return nil end
    local p = self:say("deaths", "none")
    return type(p) == "table" and p[1] and p or nil
end
function Plan:dropToldFacts(list)
    local reserved = self:ownFactPool() and not (self.concepts and self.concepts.noneFell) and { noneFell = true } or nil
    if not self.concepts and not reserved then return list end
    local keep, dropped = {}, false
    for _, l in ipairs(list) do
        local c = conceptOf(untag(l))
        if c and TS.ONCE_FACTS[c] and ((self.concepts and self.concepts[c]) or (reserved and reserved[c])) then dropped = true else keep[#keep + 1] = l end
    end
    if dropped and #keep == 0 and reserved and not (self.concepts and self.concepts.noneFell) and tostring(self.cpath or ""):find("^open") then return list end
    return dropped and keep or list
end
function Plan:conceptOK(line, strict)
    local c = conceptOf(line)
    if not c then return true end
    if self.concepts and self.concepts[c] then return false end
    if strict then
        local n = 0
        for _, set in ipairs(TS.db.recentConcepts or {}) do if set[c] then n = n + 1 end end
        if n >= 3 then return false end
    end
    return true
end
-- Openings and endings are the most memorable lines of a tale: they're remembered over the last 30 tales
-- (not just recent lines in general), and one told in that time is only used again when nothing else fits
function Plan:toldRecently(line)
    local mem = TS.db.memorable or {}
    for _, l in ipairs(mem) do if l == line then return true end end
    return false
end
function Plan:pickMemorable(list)
    if type(list) ~= "table" or #list == 0 then return nil end
    local fresh = {}
    for _, l in ipairs(list) do if not self:toldRecently(l) then fresh[#fresh + 1] = l end end
    local line = self:pick(#fresh > 0 and fresh or list)
    -- remember the raw line (before names), so "...Garrick found it..." and "...Mira found it..." count as one
    for _, l in ipairs(list) do if untag(l) == line or l == line then self.memorableUsed = self.memorableUsed or {}; table.insert(self.memorableUsed, l) end end
    return line
end
-- like pick, but for a line the tale can do without: nothing is said if every choice repeats an idea
function Plan:pickOptional(list)
    if type(list) ~= "table" then return nil end
    list = self:voicePool(list)
    local ok = {}
    for _, l in ipairs(list) do if self:conceptOK(untag(l)) then ok[#ok + 1] = l end end
    if #ok == 0 then return nil end
    return self:pick(ok)
end
function Plan:pickRaw(list)
    -- prefer lines whose idea is fresh in this tale and in recent ones, then fresh in this tale, then anything
    local fresh, newHere = {}, {}
    for _, l in ipairs(list) do
        local u = untag(l)
        if self:conceptOK(u, true) then fresh[#fresh + 1] = l end
        if self:conceptOK(u) then newHere[#newHere + 1] = l end
    end
    if #fresh > 0 then list = fresh elseif #newHere > 0 then list = newHere end
    local line = self:pickRaw0(list)
    local c = line and conceptOf(untag(line))
    if c then self.concepts = self.concepts or {}; self.concepts[c] = true end
    return line
end
function Plan:pickRaw0(list)
    local recent = TS.db.recent or {}
    local start = self.r(#list)
    for i = 0, #list - 1 do
        local line = list[(start + i - 1) % #list + 1]
        if not self.used[line] and not recent[line] then
            self.used[line] = true
            return line
        end
    end
    -- (0.45.10) every choice was told recently: the one told longest ago, so two tales in a row don't share a line
    -- when the list has another
    local age = {}
    for i, l in ipairs(TS.db.recentList or {}) do age[l] = i end
    local best, bestAge
    for i = 0, #list - 1 do
        local line = list[(start + i - 1) % #list + 1]
        if not self.used[line] and (not best or (age[line] or 0) < bestAge) then best, bestAge = line, age[line] or 0 end
    end
    if best then self.used[best] = true; return best end
    return list[start]
end

local function rememberConcepts(set)
    local db = TS.db
    db.recentConcepts = db.recentConcepts or {}
    table.insert(db.recentConcepts, set or {})
    while #db.recentConcepts > 6 do table.remove(db.recentConcepts, 1) end
end
local function remember(lines)
    local db = TS.db
    db.recent = db.recent or {}
    db.recentList = db.recentList or {}
    for line in pairs(lines) do
        -- (0.45.10) a line told again moves to the end: its older entry would otherwise age out and clear it from
        -- db.recent while it is still among the newest, letting it back into the very next tale
        if db.recent[line] then
            for i = #db.recentList, 1, -1 do if db.recentList[i] == line then table.remove(db.recentList, i) end end
        end
        db.recent[line] = TS.now()
        table.insert(db.recentList, line)
    end
    while #db.recentList > 120 do
        local old = table.remove(db.recentList, 1)
        db.recent[old] = nil
    end
end

local NUMBERS = { "one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten" }
local function number(n) return NUMBERS[n] or tostring(n) end
local function cap(s) return (s:gsub("^%l", string.upper)) end
local function times(n) return n == 1 and "once" or n == 2 and "twice" or (number(n) .. " times") end
local ORDINAL = { "first", "second", "third", "fourth", "fifth", "sixth", "seventh", "eighth", "ninth", "tenth", "eleventh", "twelfth" }
local TENS = { [20] = "twenty", [30] = "thirty", [40] = "forty", [50] = "fifty", [60] = "sixty", [70] = "seventy", [80] = "eighty", [90] = "ninety" }
local TEENS = { [11] = "eleven", [12] = "twelve", [13] = "thirteen", [14] = "fourteen", [15] = "fifteen", [16] = "sixteen", [17] = "seventeen", [18] = "eighteen", [19] = "nineteen" }
local function words(n)
    if n <= 10 then return number(n) end
    if TEENS[n] then return TEENS[n] end
    if n < 100 then
        local t, u = math.floor(n / 10) * 10, n % 10
        return TENS[t] .. (u > 0 and ("-" .. number(u)) or "")
    end
    return tostring(n)
end
local function ordinal(n)
    if ORDINAL[n] then return ORDINAL[n] end
    local w = words(n)
    if w:find("%-") then
        local head, tail = w:match("^(.-)%-(.+)$")
        for i, o in ipairs(ORDINAL) do if NUMBERS[i] == tail then return head .. "-" .. o end end
    end
    if w:sub(-1) == "y" then return w:sub(1, -2) .. "ieth" end
    return n .. "th"
end
local function deathsWord(n) return number(n) .. (n == 1 and " death" or " deaths") end
local function every(n) return n > 1 and " every time" or " again" end
-- every sentence starts with a capital, whatever the filled-in words were
local function sentenceCase(text)
    text = text:gsub("^(%s*)(%l)", function(a, b) return a .. b:upper() end)
    return (text:gsub("([%.!?][\"]?%s+)(%l)", function(a, b) return a .. b:upper() end))
end
local function esc(s) return (s:gsub("(%W)", "%%%1")) end

local function joinList(items, useSemi)
    local n = #items
    if n == 0 then return "" end
    if n == 1 then return items[1] end
    local sep = useSemi and "; " or ", "
    if n == 2 then return items[1] .. (useSemi and ", and " or " and ") .. items[2] end
    return table.concat(items, sep, 1, n - 1) .. sep .. "and " .. items[n]
end
local function hasComma(items) for _, s in ipairs(items) do if s:find(",") then return true end end return false end

------------------------------------------------------------------------
-- Filling tokens
------------------------------------------------------------------------
-- pronouns from the character's recorded sex (2 male, 3 female); unknown: they / their / them
function TS.Pronouns(m)
    local sex = m and m.sex
    if sex == 3 then return "she", "her", "her" end
    if sex == 2 then return "he", "his", "him" end
    return "they", "their", "them"
end
-- "they was" -> "they were", and the like, after a neutral pronoun is filled in
function TS.TheyAgree(s)
    return (s:gsub("([Tt]hey) was(%W)", "%1 were%2"):gsub("([Tt]hey) wasn't", "%1 weren't"):gsub("([Tt]hey) is(%W)", "%1 are%2")
        :gsub("([Tt]hey) has(%W)", "%1 have%2"):gsub("([Tt]hey) does(%W)", "%1 do%2"):gsub("([Tt]hey) doesn't", "%1 don't")
        :gsub("([Tt]hey) needs(%W)", "%1 need%2"):gsub("themself", "themselves"))
end

function Plan:fill(line, m, extra)
    if not line then return "" end
    extra = extra or {}
    local he, his, him = TS.Pronouns(m)
    local subs = {
        P = m and TS.first(m.name) or extra.P or "the company",
        HE = he, HIS = his, HIM = him,
        D = self.dname or self.run.dungeon or "the dungeon",
        Z = self.zone or "the wilds",
        FINAL = self.finalName and self:theName(self.finalName) or "the last of them",
        B = self.finalName or "the enemy",
        LEAD = self.leadName or "the leader",
        GUILD = self.guildName or "the guild",
        COUNT = number(self.count),
        TIME = self.time, TIMELOW = self.timeLow,
        N = extra.N and tostring(extra.N) or "",
        TIMES = extra.TIMES or "", DEATHS = extra.DEATHS or "", EVERY = extra.EVERY or "", ALL = extra.ALL or "all",
        FINALT = self:titledFinal(),
        ST = extra.ST or "", CARD = extra.CARD or "", LIST = extra.LIST or "", NTIMES = extra.NTIMES or "",
        FRIENDS = extra.FRIENDS or "", OTHERS = extra.OTHERS or "", BOSSES = extra.BOSSES or "",
        WEAPON = m and P.weapon[m.class or ""] or "shield",
        CLASS = m and P.classNames[m.class or ""] or "adventurer",
        IDENT = m and self:ident(m) or "",
    }
    -- what this person fights with, in their class's (or spec's) own imagery
    if m and (line:find("[MEANS]", 1, true) or line:find("[WEAPONS]", 1, true)) then
        local im = (m.spec and TS.SPEC_IMAGERY[(m.class or "?") .. ":" .. m.spec]) or TS.CLASS_IMAGERY[m.class or ""] or { means = { "skill" }, weapons = "weapons" }
        local means = im.means[math.floor(self.r() * #im.means) + 1]
        subs.MEANS = means:gsub("%[HIS%]", subs.HIS)
        subs.WEAPONS = im.weapons
    end
    for k, v in pairs(extra) do if subs[k] == nil and type(v) == "string" then subs[k] = v end end
    local out = line:gsub("%[(%u+)%]", function(k) return subs[k] or ("[" .. k .. "]") end)
    out = TS.TheyAgree(out)
    if self.count == 1 then out = out:gsub("([Oo]ne %a+)s([%s%p])", "%1%2") end
    -- "the Deadmines's defenders" -> "the Deadmines' defenders"
    local d = subs.D
    if d:sub(-1) == "s" then out = out:gsub(d:gsub("%p", "%%%0") .. "'s", (d:gsub("%%", "%%%%")) .. "'") end
    return out
end

-- "Shade of Eranikus" -> "the Shade of Eranikus" (a title, not a name)
function Plan:theName(n)
    if n:find("^%u%l+ of ") and not n:find("^[Tt]he ") then return "the " .. n end
    return n
end
-- "Princess Theradras" -> "The Princess"; "Archaedas" -> "Archaedas" (for titles)
local RANKS = { Princess = 1, Prince = 1, Lord = 1, Lady = 1, King = 1, Emperor = 1, Archmage = 1, Overlord = 1, Warchief = 1,
    General = 1, Baron = 1, Baroness = 1, Captain = 1, Chief = 1, Darkmaster = 1, Mekgineer = 1, Commander = 1, Highlord = 1 }
function Plan:titledFinal()
    local n = self.finalName
    if not n then return "The Deep" end
    local first = n:match("^(%a+) ")
    if first and RANKS[first] then return "The " .. first end
    return n
end

------------------------------------------------------------------------
-- Who someone is: "a troll shaman", "a Skyborne druid", "a Forsaken Fury warrior"
------------------------------------------------------------------------
function Plan:ident(m)
    local race = m.race == "Skyborne" and { adj = "Skyborne" } or P.races[m.race or ""]
    local cls = P.classNames[m.class or ""] or "adventurer"
    -- a pure spec by name ("Fury"), a hybrid by its own ("Spiritfang"); an unknown hybrid says nothing
    local sname = TS.SpecIdentity and TS.SpecIdentity(m)
    local spec = (sname and sname ~= "Hybrid" and sname ~= "Three-tree hybrid") and (sname .. " ") or ""
    local who = (race and race.adj and (race.adj .. " ") or "") .. spec .. cls
    return (who:match("^[aeiouAEIOU]") and "an " or "a ") .. who
end

------------------------------------------------------------------------
-- Facts from the record
------------------------------------------------------------------------
-- The game may name a place "The Hall of Thanes", "Excavation Site: Wetlands" or "Scarlet Monastery Graveyard";
-- all of these find the right profile, narrators and final boss.
local function norm(name)
    name = (name or ""):lower():gsub("^the ", ""):gsub("[%p]", " "):gsub("%s+", " ")
    return (name:gsub("^%s+", ""):gsub("%s+$", ""))
end
local index
function TS:CanonicalDungeon(name)
    if not name then return nil end
    if not index then
        index = {}
        for key, p in pairs(TS.DUNGEONS) do index[norm(key)] = type(p) == "string" and p or key end
        for key in pairs(TS.PHRASES.finalBoss) do index[norm(key)] = index[norm(key)] or key end
    end
    local n = norm(name)
    if index[n] then return index[n] end
    local best, bl = nil, 0
    for k, canon in pairs(index) do
        if #k > bl and n:sub(1, #k + 1) == k .. " " then best, bl = canon, #k end
    end
    return best or name
end
-- (0.44.16) Blackrock Spire is one instance on this client, so the game's name doesn't say which wing was run.
-- The bosses met decide: Upper, Lower, or both (the whole Spire). Only a plain "Blackrock Spire" is re-read; a name
-- that already says Lower or Upper is kept. Nothing saved is changed: this is read from the run's bosses each time.
local SPIRE_UPPER = { "Emberseer", "Solakar", "Rend Blackhand", "Gyth", "The Beast", "Drakkisath", "Jed Runewatcher", "Goraluk" }
local SPIRE_LOWER = { "Omokk", "Vosh'gajin", "Voone", "Smolderweb", "Urok", "Zigris", "Halycon", "Gizrul", "Wyrmthalak" }
function TS:SpireWing(run)
    if not run or norm(run.dungeon) ~= "blackrock spire" then return nil end
    local up, low = false, false
    for _, b in ipairs(run.bosses or {}) do
        local n = b.name
        if type(n) == "string" and not TS.secret(n) then
            for _, k in ipairs(SPIRE_UPPER) do if n:find(k, 1, true) then up = true end end
            for _, k in ipairs(SPIRE_LOWER) do if n:find(k, 1, true) then low = true end end
        end
    end
    if up and low then return "Blackrock Spire", "Upper Blackrock Spire" end   -- the whole Spire: told to its top
    if up then return "Upper Blackrock Spire", "Upper Blackrock Spire" end
    if low then return "Lower Blackrock Spire", "Lower Blackrock Spire" end
    return nil
end
local function profileFor(name)
    local p = TS.DUNGEONS[TS:CanonicalDungeon(name) or ""]
    if type(p) == "string" then p = TS.DUNGEONS[p] end
    return p
end
-- finished? works for every spelling too
function TS:RunFinished(run)
    local P = TS.PHRASES
    local finals = P.finalBoss[run.dungeon or ""] or P.finalBoss[self:CanonicalDungeon(run.dungeon) or ""]
    if not finals then return nil end
    for _, b in ipairs(run.bosses or {}) do
        if b.killed and b.name and not TS.secret(b.name) then
            for _, f in ipairs(finals) do if b.name:find(f, 1, true) then return true end end
        end
    end
    return false
end

-- (0.42) did this member leave before the end? Leaving after the final boss (any wing's last boss, as in Dire
-- Maul) or after the run's last kill on a finished run is going home, not leaving early. A minute's grace as before.
function TS:LeftEarly(run, m)
    if type(m) == "string" then m = run.members and run.members[m] end
    if not (m and m.left) then return false end
    local stop = run.stop or TS.now()
    if (stop - m.left) <= 60 then return false end
    local finals = TS.PHRASES.finalBoss[run.dungeon or ""] or TS.PHRASES.finalBoss[self:CanonicalDungeon(run.dungeon) or ""]
    local lastKill
    for _, b in ipairs(run.bosses or {}) do
        if b.killed and b.t then
            if not lastKill or b.t > lastKill then lastKill = b.t end
            if b.t <= m.left and finals and b.name and not TS.secret(b.name) then
                for _, f in ipairs(finals) do if b.name:find(f, 1, true) then return false end end
            end
        end
    end
    if lastKill and m.left >= lastKill and self:RunFinished(run) == true then return false end
    return true
end

-- a key may be a list of spellings for one boss (0.45.4: "Blazeroar" or "Zarla"); it still counts as one
local function bossMatches(name, key)
    if type(key) == "table" then
        for _, k in ipairs(key) do if bossMatches(name, k) then return true end end
        return false
    end
    return name and key and name:find(key, 1, true) ~= nil
end

function Plan:gather()
    local run = self.run
    local me = TS.me
    -- the company (people whose names never loaded are left out)
    -- (someone who was in the group but took no recorded part in the run isn't part of its story)
    self.members, self.names = {}, {}
    for name, m in pairs(run.members or {}) do
        local sh = TS.short(name)
        local part = name ~= me and TS.Participation and TS:Participation(run, name)
        if sh ~= "Unknown" and sh ~= (UNKNOWNOBJECT or "Unknown") and part ~= "roster" then
            self.members[name] = m
            self.names[#self.names + 1] = name
        end
    end
    table.sort(self.names)
    -- who began, who joined along the way, who left before the end
    self.startNames, self.lateNames, self.leftNames = {}, {}, {}
    local start, stop = run.start or 0, run.stop or TS.now()
    for _, n in ipairs(self.names) do
        local m = self.members[n]
        if m.joined and (m.joined - start) > 120 then self.lateNames[#self.lateNames + 1] = n else self.startNames[#self.startNames + 1] = n end
        if TS:LeftEarly(run, m) then self.leftNames[#self.leftNames + 1] = n end
    end
    self.total = #self.names
    self.isRaid = run.itype == "raid"
    -- "five went in": the company that began (everyone, when nobody came or went)
    self.count = (#self.startNames > 0) and #self.startNames or #self.names
    -- whose story: me if I was there, else the first guildmate
    local myGuild = run.guildName or TS:MyGuild()
    self.guildName = myGuild
    self.lead = self.members[me] and me
    if not self.lead then
        for _, n in ipairs(self.names) do if self.members[n].guild == myGuild then self.lead = n break end end
    end
    self.lead = self.lead or self.names[1]
    self.leadName = self.lead and TS.first(self.lead) or "someone"
    local lm = self.members[self.lead] or {}
    self.faction = lm.faction or (UnitFactionGroup and UnitFactionGroup("player")) or nil
    if TS.secret(self.faction) then self.faction = nil end
    if not self.faction then
        local hordeRaces = { Orc = 1, Troll = 1, Tauren = 1, Scourge = 1 }
        self.faction = hordeRaces[lm.race or ""] and "Horde" or "Alliance"
    end
    self.zone = (run.zone and run.zone ~= run.dungeon) and run.zone or nil

    -- outcome
    self.kills = run.kills or 0
    self.finished = TS:RunFinished(run)
    if run.conclusion == "defeat" then self.finished = false end
    self.partial = self.kills > 0 and self.finished == false
    self.wipes = 0
    self.killed = {}
    for _, b in ipairs(run.bosses or {}) do
        self.wipes = self.wipes + (b.wipes or 0)
        if b.killed and b.name then self.killed[#self.killed + 1] = b.name end
    end
    self.deaths, self.topDier, self.topDeaths = 0, nil, 0
    for _, n in ipairs(self.names) do
        local d = (self.members[n].stats or {}).deaths or 0
        self.deaths = self.deaths + d
        if d > self.topDeaths then self.topDier, self.topDeaths = n, d end
    end
    self.canon = TS:CanonicalDungeon(run.dungeon)
    self.profile = profileFor(run.dungeon)
    self.dname = (self.profile and self.profile.call) or self.canon or run.dungeon
    -- (0.44.16) a plain "Blackrock Spire" is told as the wing its bosses show (was always "Lower")
    local wingName, wingProfile = TS:SpireWing(run)
    if wingName then
        self.canon, self.profile = wingProfile, profileFor(wingProfile)
        self.dname = wingName
    end
    -- the final boss: the profile's, else the last one killed on a finished run
    local fin = self.profile and self.profile.final
    for _, bn in ipairs(self.killed) do
        if fin and ((fin.match and bossMatches(bn, fin.match)) or (fin.matchAny and (function()
            for _, k in ipairs(fin.matchAny) do if bossMatches(bn, k) then return true end end
        end)())) then self.finalName = bn end
    end
    if not self.finalName and #self.killed > 0 and self.finished ~= false then self.finalName = self.killed[#self.killed] end

    -- time of day
    local hour = tonumber(date("%H", run.start or TS.now())) or 20
    local slot = (hour >= 21 or hour < 5) and "night" or (hour < 12 and "morning") or (hour < 17 and "afternoon") or "evening"
    local t = self:pick(TS.TIMES[slot]) or "One evening"
    self.time, self.timeLow = t, t:sub(1, 1):lower() .. t:sub(2)

    -- memory: earlier visits by the lead
    self.visits, self.prevUnfinished, self.bestTime, self.shared = 1, false, nil, {}
    local prev
    for _, other in pairs(TS.db.runs or {}) do
        if other ~= run and other.dungeon == run.dungeon and other.members and other.members[self.lead]
            and (other.stop or 0) < (run.stop or run.start or 0) then
            self.visits = self.visits + 1
            if not prev or (other.stop or 0) > (prev.stop or 0) then prev = other end
            if (other.kills or 0) > 0 and TS:RunFinished(other) ~= false then self.prevFinished = (self.prevFinished or 0) + 1
            else self.prevUnfinishedN = (self.prevUnfinishedN or 0) + 1 end
            if TS:RunFinished(other) ~= false and (other.kills or 0) > 0 and other.stop and other.start then
                local d = other.stop - other.start
                if not self.bestTime or d < self.bestTime then self.bestTime = d end
            end
        end
        if other ~= run and other.members and other.members[self.lead] and (other.stop or 0) < (run.stop or run.start or 0) then
            for n in pairs(other.members) do self.shared[n] = (self.shared[n] or 0) + 1 end
        end
    end
    if prev then self.prevUnfinished = (prev.kills or 0) == 0 or TS:RunFinished(prev) == false end
    self.duration = (run.stop or TS.now()) - (run.start or TS.now())
    self.record = self.finished and self.bestTime and self.duration < self.bestTime

    -- mood
    if self.kills == 0 then self.mood = "unfinished"
    elseif self.partial then self.mood = "partial"
    elseif self.deaths >= 4 or self.wipes >= 2 then self.mood = "costly"
    elseif self.deaths == 0 then self.mood = "flawless"
    else self.mood = "steady" end
end

------------------------------------------------------------------------
-- Choosing the narrator
------------------------------------------------------------------------
local VOICE_SIGN = {
    tavern = { "And that's the tale." }, veteran = { "Good run. Don't get cocky." },
    cynic = { "Azeroth saved again. It'll need saving tomorrow." }, mystic = { "The spirits have seen. That is enough." },
    historian = { "So it was recorded, and so it shall be remembered." }, folklore = { "And the land remembered them." },
    gossip = { "But you didn't hear it from me." }, bard = { "And that is how it happened. Roughly." },
}

function Plan:chooseNarrator()
    -- (0.43.1) the company's sealed tale: never from anyone's settings
    local shared = self.opts and self.opts.shared
    local mode = shared and "auto" or (TS.db.settings.narrator or "auto")
    local cands, total = {}, 0
    local function add(key, w) if w > 0 then cands[#cands + 1] = { key = key, w = w }; total = total + w end end
    local innKey = self.faction == "Horde" and "gryshka" or "allison"
    if mode ~= "innkeepers" then
        local keys = {}
        for key in pairs(TS.NARRATORS) do keys[#keys + 1] = key end
        table.sort(keys)
        for _, key in ipairs(keys) do
            local n = TS.NARRATORS[key]
            if not n.inn and (not n.faction or n.faction == self.faction) and not self:profileOf(key).pending then
                for _, d in ipairs(n.dungeons or {}) do
                    if TS:CanonicalDungeon(d) == self.canon then
                        local w = 3
                        -- the run's mood finds the narrator whose temperament fits it
                        local tones = {}
                        for _, t in ipairs(self:profileOf(key).tones or {}) do tones[t] = true end
                        if self.mood == "costly" and (tones.solemn or tones.gritty) then w = w * 2 end
                        if self.mood == "flawless" and (tones.celebratory or tones.heroic) then w = w * 2 end
                        if (self.mood == "partial" or self.mood == "unfinished") and tones.reflective then w = w * 1.5 end
                        add(key, w)
                    end
                end
            end
        end
    end
    if mode ~= "questgivers" or #cands == 0 then add(innKey, self.run.kind == "guild" and 3 or 1) end
    self.cands = cands
    -- asked for by name (Another Telling): any narrator this run could have had
    local want = self.opts and self.opts.narrator
    if want then
        for _, c in ipairs(cands) do if c.key == want then self.narratorKey = c.key end end
        if not self.narratorKey and (want == "gryshka" or want == "allison") then self.narratorKey = want end
        -- (0.45.8) any of the 26 retell voices, whatever the dungeon or faction
        if not self.narratorKey and TS.RetellRoster and TS:RetellRoster().voice[want] and TS.NARRATORS[want] then self.narratorKey = want end
    end
    local roll = self.narratorKey and 0 or self.r() * total
    -- (0.43.1) a sealed tale's narrator is picked from the run id alone
    if shared and not self.narratorKey then roll = (TS.hash((self.run.id or "") .. ":narrator") % 100000) / 100000 * total end
    if not self.narratorKey then
        for _, c in ipairs(cands) do
            roll = roll - c.w
            if roll <= 0 then self.narratorKey = c.key break end
        end
    end
    self.narratorKey = self.narratorKey or (cands[#cands] and cands[#cands].key) or innKey
    self.narrator = TS.NARRATORS[self.narratorKey] or { name = "the innkeeper", voice = "tavern" }
    self.voice = TS.VOICES[self.narrator.voice] or TS.VOICES.tavern
    self.np = self:profileOf(self.narratorKey)
    self.serious = self.np.serious
    -- (0.45.8) a voice picked from the retell roster: home or visiting, ally, rival, neutral or unknown
    if self.applyRetell then self:applyRetell() end
    -- In What Spirit? solemn: no jokes, no slang; light: the lighter lines where a narrator has them
    self.tone = (self.opts and self.opts.tone) or "natural"
    if self.tone == "solemn" then self.serious = true end
    self.lens = TS.LENS_BY_NARRATOR[self.narratorKey] or TS.LENS_BY_VOICE[self.narrator.voice or ""] or "record"
    -- soldiers and leaders speak plainly, without the adventurers' slang ("wiped", "pickup crew")
    self.formal = self.serious or self.lens == "soldier" or self.lens == "honor"
    if self.tone == "light" then self.serious = false end
    self:judge()
end

-- the narrator's profile for this dungeon: their own fields, with any per-dungeon overrides on top
function Plan:profileOf(key)
    local n = TS.NARRATORS[key] or {}
    local base = TS.PROFILES and TS.PROFILES[n.profile or key] or {}
    local over = base.dungeon and (base.dungeon[self.canon or ""] or base.dungeon[self.run.dungeon or ""])
    if not over then return base end
    local merged = {}
    for k, v in pairs(base) do merged[k] = v end
    for k, v in pairs(over) do merged[k] = v end
    return merged
end

-- what the company won when the narrator's own target still stands (a narrator without a line of their own)
TS.VERDICT_PROGRESS = {
    "[N] foes of note fell, though not the one that mattered most. [D] was wounded, not conquered.",
    "Much was won below, but not all of it. There would be another day.",
    "The company took real ground in [D], even if what waited at its heart still stands.",
}
-- how the narrator sees the run: did what THEY cared about happen?
function Plan:judge()
    local focus = self.np.focus
    if focus and focus.bosses then
        local hit = 0
        for _, key in ipairs(focus.bosses) do
            for _, bn in ipairs(self.killed) do if bossMatches(bn, key) then hit = hit + 1 break end end
        end
        -- every narrator's verdict follows how much of what they cared about fell: all, some, none
        -- (what they came for still stands, but the company won ground elsewhere: "progress", not "none")
        self.verdict = (hit == #focus.bosses and "good") or (hit > 0 and "some") or ((self.kills or 0) > 0 and "progress") or "none"
        self.focusHit, self.focusTotal = hit, #focus.bosses
    else
        self.verdict = (self.kills == 0 and "none") or (self.partial and "some") or "good"
    end
end

-- a narrator's own line for a moment, else the voice's
function Plan:say(slot, sub, fallback)
    local np = self.np or {}
    local pool = np[slot]
    if sub and type(pool) == "table" and not pool[1] then pool = pool[sub] end
    if type(pool) == "table" and pool[1] then return pool end
    return fallback
end

------------------------------------------------------------------------
-- Who each person is in this story
------------------------------------------------------------------------
local function stat(m, k)
    -- healing means healing for others: one's own Ice Barrier or Victory Rush never makes a healer
    if k == "heal" and TS.HealForOthers then return TS.HealForOthers(m) end
    return (m.stats and tonumber(m.stats[k])) or 0
end

function Plan:castMembers()
    self.arch = {}
    local names = self.names
    local function topBy(fn, filter)
        local best, bv = nil, 0
        for _, n in ipairs(names) do
            local m = self.members[n]
            if not self.arch[n] and (not filter or filter(m)) then
                local v = fn(m)
                if v > bv then best, bv = n, v end
            end
        end
        return best, bv
    end
    local maxLevel = 0
    for _, n in ipairs(names) do maxLevel = math.max(maxLevel, self.members[n].level or 0) end
    local topHeal, topDmg = 0, 0
    for _, n in ipairs(names) do topHeal = math.max(topHeal, stat(self.members[n], "heal")); topDmg = math.max(topDmg, stat(self.members[n], "dmg")) end

    if self.topDier and self.topDeaths >= 3 then self.arch[self.topDier] = "floor" end
    local tank, taken = topBy(function(m) return stat(m, "taken") end, function(m) return stat(m, "deaths") == 0 end)
    if tank and taken > 0 then self.arch[tank] = "bulwark" end
    local healer, healed = topBy(function(m) return stat(m, "heal") end)
    if healer and healed > 0 and healed >= topHeal * 0.99 then self.arch[healer] = "lifeline" end
    for _, n in ipairs(names) do
        local m = self.members[n]
        if not self.arch[n] and (m.spec == "Hybrid" or (topHeal > 0 and topDmg > 0 and stat(m, "heal") >= topHeal * 0.25 and stat(m, "dmg") >= topDmg * 0.5)) then
            self.arch[n] = "twohanded"
        end
    end
    local quiet, qv = topBy(function(m) return stat(m, "kicks") + stat(m, "dispels") end)
    if quiet and qv >= 5 then self.arch[quiet] = "quiet" end
    -- "hit harder than anyone" only for the one who really did
    local wreck, wv = nil, 0
    for _, n in ipairs(names) do local v = stat(self.members[n], "dmg"); if v > wv then wreck, wv = n, v end end
    if wreck and wv > 0 and not self.arch[wreck] then self.arch[wreck] = "wrecker" end
    for _, n in ipairs(names) do
        local m = self.members[n]
        if not self.arch[n] and maxLevel - (m.level or maxLevel) >= 5 then self.arch[n] = "rookie" end
    end
    for _, n in ipairs(names) do
        if not self.arch[n] and n ~= self.lead and (self.shared[n] or 0) >= 3 then self.arch[n] = "oldhand" end
    end
end

------------------------------------------------------------------------
-- Threads: at most two, from what really happened
------------------------------------------------------------------------
-- (a seriously judged companion keeps no running thread: their skill is told once, against their conduct)
function Plan:chooseThreads()
    self:chooseThreadsRaw()
    self.skillOf = {}
    local SKILL_OF = { kicker = "kicks", denier = "kicks", cleanser = "dispels", purger = "dispels", dispeller = "dispels",
        patience = "heal", risen = "heal", shield = "tank" }
    local keep = {}
    for _, t in ipairs(self.threads or {}) do
        if self:isSerious(t.name) then self.skillOf[t.name] = self.skillOf[t.name] or SKILL_OF[t.key] or "dmg"
        else keep[#keep + 1] = t end
    end
    self.threads = keep
end
function Plan:chooseThreadsRaw()
    local c = {}
    local function add(key, name, n, strength) c[#c + 1] = { key = key, name = name, N = n, s = strength + self.r() } end
    for n, a in pairs(self.arch) do
        local m = self.members[n]
        if a == "bulwark" and stat(m, "taken") > 0 then add("shield", n, TS.FormatNumber(stat(m, "taken")), 3) end
        if a == "lifeline" and stat(m, "heal") > 0 then add("patience", n, TS.FormatNumber(stat(m, "heal")), 3) end
        if a == "floor" then
            -- the one who fell most was also the company's healer: their falls and their mending are one story
            local topHeal = 0
            for _, o in ipairs(self.names) do topHeal = math.max(topHeal, stat(self.members[o], "heal")) end
            if topHeal > 0 and stat(m, "heal") >= topHeal then add("risen", n, stat(m, "deaths"), 3.2)
            else add("regular", n, stat(m, "deaths"), 2.5) end
        end
    end
    local cleanser, cv = nil, 0
    local kicker, kv = nil, 0
    for _, n in ipairs(self.names) do
        local m = self.members[n]
        if stat(m, "dispels") > cv then cleanser, cv = n, stat(m, "dispels") end
        if stat(m, "kicks") > kv then kicker, kv = n, stat(m, "kicks") end
        if (m.level or 0) > (m.startLevel or m.level or 0) and self.arch[n] == "rookie" then add("rookie", n, m.level, 2.5) end
    end
    -- what the dispels removed: the enemy's own enchantments (a purge), afflictions (a cleanse), or both
    if cleanser and cv >= 8 then
        local purged, cleansed = TS.DispelKinds(self.members[cleanser].stats.dispelBy)
        local key = (purged > cleansed * 2 and purged >= 5 and "purger") or (purged >= 5 and cleansed >= 5 and "dispeller") or "cleanser"
        add(key, cleanser, cv, 2)
    end
    -- interrupts that cut off the enemy's healing
    if kicker and kv >= 5 then
        local heals = TS.InterruptedHeals(self.members[kicker].stats.kickBy)
        if heals >= 2 then add("denier", kicker, kv, 2.2); self.denierHeals = heals
        else add("kicker", kicker, kv, 2) end
    end
    -- (0.41) the company's sharpest blade, woven through the dungeon by the ability they actually fought with
    do
        local best, bv = nil, 0
        for _, n in ipairs(self.names) do
            local a = self.arch[n]
            local d = stat(self.members[n], "dmg")
            if a ~= "bulwark" and a ~= "lifeline" and d > bv then best, bv = n, d end
        end
        local ability = best and TS.SignatureAbility(self.members[best])
        if ability then c[#c + 1] = { key = "blade", name = best, N = TS.FormatNumber(bv), A = ability, s = 1.9 + self.r() } end
    end
    local bias = (self.np and self.np.threads) or {}
    for _, t in ipairs(c) do t.s = t.s * (bias[t.key] or 1) end
    table.sort(c, function(a, b) return a.s > b.s end)
    self.threads = {}
    local taken = {}
    local cap = (#self.names >= 4) and 3 or 2
    for _, t in ipairs(c) do
        if #self.threads < cap and not taken[t.name] then
            taken[t.name] = true
            self.threads[#self.threads + 1] = t
        end
    end
end

------------------------------------------------------------------------
-- Narrative significance: who the tale is about (see Data/Focus.lua)
------------------------------------------------------------------------
function Plan:favors()
    return (TS.NARRATOR_FAVORS or {})[self.narratorKey or ""] or (TS.LENS_FAVORS or {})[self.lens or ""] or {}
end
-- a card this person had never earned before (only for people we know)
function Plan:firstCard(n, c)
    local p = TS.db.players and TS.db.players[n]
    if not p or not p.cards then return false end
    for _, o in ipairs(p.cards) do if o.c == c.c and o.r ~= self.run.id then return false end end
    return true
end
function Plan:cardsOf(n)
    local list = {}
    for _, c in ipairs(self.run.cards or {}) do if c.who == n then list[#list + 1] = c end end
    table.sort(list, function(a, b) return (a.q or 1) > (b.q or 1) end)
    return list
end
function Plan:bestCardOf(n) return self:cardsOf(n)[1] end

-- someone from outside the guild (votes are only ever about them)
function Plan:isPug(n)
    local m = self.members[n]
    if not m or n == self.lead then return false end
    if self.run.guildName then return m.guild ~= self.run.guildName end
    return true
end
-- the guild's verdict on someone; the First Telling is told without the votes
function Plan:guildVerdict(n)
    if self.noVotes then return nil end
    return TS:VoteVerdict(self.run, n)
end

function Plan:significance()
    self:significanceRaw()
    for _, n in ipairs(self.names) do
        if self:isSerious(n) then self.sig[n] = math.min(self.sig[n] or 0, 0.3) end
    end
end
function Plan:significanceRaw()
    local fav = self:favors()
    local QW = TS.SIG_QUALITY or { 1, 2, 4, 7, 12 }
    self.sig, self.sigWhy, self.voteOf = {}, {}, {}
    local function cardWeight(c)
        local def = TS.CARDS[c.c] or {}
        local v = QW[TS:ShownQ(c)] or 1
        if (fav.cards and fav.cards[c.c]) or (fav.kinds and fav.kinds[def.kind or ""]) then v = v * 1.5 end
        return v, def.ladder or c.c
    end
    for _, n in ipairs(self.names) do
        local m = self.members[n]
        local s, w = 0, {}
        local function add(v, reason) if v ~= 0 then s = s + v; w[#w + 1] = string.format("%s %+.1f", reason, v) end end
        -- rarity counts; a ladder (10/20/35 foes...) counts once; more deeds make an eventful run, not a greater one
        local fam, deeds = {}, 0
        for _, c in ipairs(self:cardsOf(n)) do
            local v, family = cardWeight(c)
            if not fam[family] then
                fam[family] = true
                deeds = deeds + 1
                add(v, c.c)
                if c.s then add(1, "shiny") end
                if self:firstCard(n, c) then add(1, "first " .. c.c) end
            end
        end
        if deeds > 1 then add(0.4 * (deeds - 1), deeds .. " deeds") end
        if (m.level or 0) > (m.startLevel or m.level or 0) then
            add(1.5, "level " .. m.level)
            if m.level % 10 == 0 then add(1, "milestone") end
        end
        for _, t in ipairs(self.threads) do
            if t.name == n and (t.key == "shield" or t.key == "patience") then add(1, t.key) end
        end
        -- the guild's word on a pug: praise raises them, a warning makes them a contrast
        local v = self:guildVerdict(n)
        local top = v and ((v.serious and v.serious[1]) or v.picks[1])
        if top and TS.VOTE_INFO[top.v] then
            local info = TS.VOTE_INFO[top.v]
            local share = top.n / math.max(1, v.voters)
            local base = (info.tier == "praise" and 2.5) or (info.tier == "neutral" and 1) or 1.5
            if fav.votes and fav.votes[top.v] then base = base * 1.5 end
            add(base * share + ((top.all and v.voters >= 2) and 1 or 0), "vote " .. top.v)
            self.voteOf[n] = top.v
            -- with any number of picks, several praises for the same thing don't stack: only praise in
            -- different kinds of row counts a little, and praise with a warning beside it makes a contrast
            local rows, warnPick = {}, nil
            for _, pk in ipairs(v.picks) do
                local pi = TS.VOTE_INFO[pk.v]
                if pi and pk.n / math.max(1, v.voters) >= 0.5 then
                    if pi.tier == "praise" and pk.v ~= top.v then rows[pi.row] = true end
                    if (pi.tier == "warning") and not warnPick then warnPick = pk.v end
                end
            end
            local extra = 0
            for _ in pairs(rows) do extra = extra + 1 end
            if extra > 0 then add(math.min(0.9, 0.3 * extra), "varied praise") end
            if warnPick and info.tier ~= "warning" and info.tier ~= "serious" then
                add(1, "mixed verdict " .. top.v .. "/" .. warnPick)
                self.warnOf = self.warnOf or {}
                self.warnOf[n] = warnPick
            end
            -- the guild's word and a card that agree (Bulwark and the tank's card)
            for _, tp in ipairs(TS.TITLE_PAIRS or {}) do
                if tp.vote == top.v and tp.card then
                    for _, c in ipairs(self:cardsOf(n)) do if c.c == tp.card then add(1, "vote and card agree"); break end end
                    break
                end
            end
        end
        if n ~= self.lead and (self.shared[n] or 0) >= 10 then add(0.5, "history") end
        self.sig[n], self.sigWhy[n] = s, w
    end
    -- the company's own deeds
    local g, fam = 0, {}
    for _, c in ipairs(self.run.cards or {}) do
        if c.who == "group" then
            local v, family = cardWeight(c)
            if not fam[family] then fam[family] = true; g = g + v end
        end
    end
    self.groupSig = g
end

-- two people whose deeds are linked: one's buff did its work through the other (the shaman's wind behind
-- the warrior's blows, a druid's thorns on the tank), by the recorded amounts
function Plan:linked(a, b)
    local function through(x, y)
        local st = self.members[x] and self.members[x].stats or {}
        for _, to in pairs(st.givenTo or {}) do if (to[y] or 0) > 0 then return true end end
        -- the Windfury card names the fighters it helped most
        for _, c in ipairs(self.run.cards or {}) do
            if c.c == "windfury" and c.who == x then
                local _, detail = TS.StatParts(c)
                if detail and detail:find(TS.first(y), 1, true) then return true end
            end
        end
        return false
    end
    return through(a, b) or through(b, a)
end

-- runs these two have been on together (as far as this computer knows), this one included
function Plan:together(a, b)
    self.togetherCache = self.togetherCache or {}
    local key = a < b and (a .. "|" .. b) or (b .. "|" .. a)
    if self.togetherCache[key] then return self.togetherCache[key] end
    local n = 0
    for _, r in pairs(TS.db.runs or {}) do
        if r.members and r.members[a] and r.members[b] and (r == self.run or (r.stop or 0) <= (self.run.stop or r.stop or 0)) then n = n + 1 end
    end
    if not (TS.db.runs or {})[self.run.id or ""] then n = n + 1 end
    self.togetherCache[key] = n
    return n
end

-- the talent trees someone trained in: { "Enhancement", "Restoration" } for a hybrid, { "Arms" } otherwise
function Plan:trees(n)
    local m = self.members[n]
    if not m or not m.spec then return nil end
    if m.spec ~= "Hybrid" then return { m.spec } end
    local t = TS.SpecTrees(m)
    if t then return t end
    local order = P.specOrder[m.class or ""]
    if order and type(m.specPts) == "table" then
        local idx = { 1, 2, 3 }
        table.sort(idx, function(x, y) return (m.specPts[x] or 0) > (m.specPts[y] or 0) end)
        return { order[idx[1]], order[idx[2]] }
    end
    return nil
end

-- What binds two people in this run, scored, so the strongest bond wins (none of them is always first):
--   a buff that worked through the other, tank and healer, a run-together milestone, cards or votes that
--   agree, and complementary roles. Returns the score and the strongest kind.
function Plan:bond(a, b)
    local kinds = {}
    local function add(k, v) kinds[#kinds + 1] = { k = k, v = v } end
    if self:linked(a, b) then add("wind", 4) end
    local ka, kb = self:kindOf(a), self:kindOf(b)
    if (ka == "tank" and kb == "heal") or (ka == "heal" and kb == "tank") then add("steel", 3) end
    local together = self:together(a, b)
    if together == 50 or together == 25 or together == 10 then add("history", 3 + (together >= 25 and 2 or 0))
    elseif together >= 10 then add("history", 1) end
    local va, vb = self.voteOf[a], self.voteOf[b]
    if va and vb and TS.VOTE_INFO[va] and TS.VOTE_INFO[vb] and TS.VOTE_INFO[va].tier == "praise" and TS.VOTE_INFO[vb].tier == "praise" then add("votes", 1.5) end
    if ka ~= kb then add("roles", 1) end
    if self:trees(a) and self:trees(b) then add("spec", 0.5) end
    local total, best = 0, nil
    for _, x in ipairs(kinds) do total = total + x.v; if not best or x.v > best.v then best = x end end
    return total, best and best.k, together
end

function Plan:chooseFocus()
    self:significance()
    local cands = {}
    local function add(kind, w, who) if w > 0 then cands[#cands + 1] = { kind = kind, w = w, who = who or {} } end end
    local ranked = {}
    for _, n in ipairs(self.names) do ranked[#ranked + 1] = n end
    table.sort(ranked, function(a, b) if self.sig[a] ~= self.sig[b] then return self.sig[a] > self.sig[b] end return a < b end)
    local top = ranked[1] and self.sig[ranked[1]] or 0
    for _, n in ipairs(ranked) do
        local s = self.sig[n]
        if s >= 2 then
            local vote = self.voteOf[n]
            local info = vote and TS.VOTE_INFO[vote]
            local best = self:bestCardOf(n)
            -- great deeds, but the guild's word was a warning: their tale is a contrast, told with the guild's view as the guild's
            local warned = (info and (info.tier == "warning" or info.tier == "serious")) or (self.warnOf and self.warnOf[n])
            if warned and best and (best.q or 1) >= 2 then
                add("contrast", s ^ 1.4, { n })
            else
                add("individual", s ^ 1.4, { n })
            end
        end
    end
    -- two people, only when something binds them (not just the two highest scores)
    for i = 1, math.min(4, #ranked) do
        for j = i + 1, math.min(4, #ranked) do
            local a, b = ranked[i], ranked[j]
            if self.sig[a] >= 2 and self.sig[b] >= 2 then
                local bond, why, together = self:bond(a, b)
                if bond >= 3 then
                    add("pair", (((self.sig[a] + self.sig[b]) ^ 1.4) * 0.2) * (1 + bond / 4), { a, b })
                    cands[#cands].bond, cands[#cands].together = why, together
                end
            end
        end
    end
    local strong = {}
    for _, n in ipairs(ranked) do if self.sig[n] >= math.max(2, top * 0.5) then strong[#strong + 1] = n end end
    if #strong >= 3 then add("ensemble", ((top * #strong) ^ 1.2) * 0.25, strong) end
    local friends, old = 0, 0
    for _, n in ipairs(self.names) do
        local m = self.members[n]
        if m.guild and m.guild == self.guildName then friends = friends + 1 end
        if n ~= self.lead and (self.shared[n] or 0) >= 3 then old = old + 1 end
    end
    if self.run.kind == "guild" and friends >= 3 then add("fellowship", 1.5 + old) end
    add("dungeon", 2.5 + (top < 3 and 3 or 0) + self.groupSig * 0.8)
    -- a retelling looks somewhere new
    local total = 0
    for _, c in ipairs(cands) do
        c.key = c.kind .. (#c.who > 0 and (":" .. table.concat(c.who, "+")) or "")
        if self.avoid and self.avoid[c.key] then c.w = c.w * 0.15 end
        total = total + c.w
    end
    local roll = self.r() * total
    local pick
    for _, c in ipairs(cands) do
        roll = roll - c.w
        if roll <= 0 then pick = c break end
    end
    self.focus = pick or cands[#cands]
    self.focusCands = cands
    -- Another Telling: the subject asked for (any adventurer may be chosen, even without standout deeds)
    local o = self.opts or {}
    local want = o.subject
    if o.card and o.card.who then want = (o.card.who == "group") and "dungeon" or ("individual:" .. o.card.who) end
    if o.vote and o.vote.pug then
        local info = TS.VOTE_INFO[o.vote.v or ""]
        local warn = info and (info.tier == "warning" or info.tier == "serious")
        want = (warn and "contrast:" or "individual:") .. o.vote.pug
    end
    if want then
        local found
        for _, c in ipairs(cands) do if c.key == want then found = c end end
        if not found then
            local kind, who = want:match("^(%a+):?(.*)$")
            local list = {}
            for nm in (who or ""):gmatch("[^+]+") do if self.members[nm] then list[#list + 1] = nm end end
            if kind == "pair" and #list == 2 then
                local _, why, together = self:bond(list[1], list[2])
                found = { kind = "pair", who = list, key = want, w = 0, bond = why, together = together }
            elseif (kind == "individual" or kind == "contrast") and #list == 1 then
                found = { kind = kind, who = list, key = want, w = 0 }
            elseif kind == "dungeon" or kind == "ensemble" or kind == "fellowship" then
                found = { kind = kind, who = kind == "ensemble" and ranked or {}, key = want, w = 0 }
            end
        end
        if found then self.focus = found end
    end
end

------------------------------------------------------------------------
-- The theme: what this tale is about, and how long the telling is
------------------------------------------------------------------------
local HERO_ORDER = { "pull5", "chain5", "comeback", "natural100", "pull4", "chain4", "windfury", "pull3", "chain3", "deathless" }

function Plan:chooseTheme()
    local cards = {}
    for _, c in ipairs(self.run.cards or {}) do cards[c.c] = cards[c.c] or c end
    local f = self.focus or { kind = "dungeon", who = {} }
    local cand = {}
    local function add(key, w, extra) cand[#cand + 1] = { key = key, w = w + self.r() * 0.5, extra = extra } end
    if self.mood == "unfinished" or self.mood == "partial" then
        add("unfinished", 10, { who = f.who[1] })
    elseif f.kind == "individual" or f.kind == "contrast" then
        local n = f.who[1]
        local vote = self.voteOf[n]
        local info = vote and TS.VOTE_INFO[vote]
        local warn = info and (info.tier == "warning" or info.tier == "serious")
        -- a contrast is told through the guild's warning (their top word, or the one beside their praise)
        if f.kind == "contrast" and not warn and self.warnOf and self.warnOf[n] then vote, warn = self.warnOf[n], true end
        local vt = vote and TS.VOTE_THEMES[vote]
        self.contrastVote = (f.kind == "contrast") and vote or nil
        if f.kind == "contrast" and vt and warn then
            add(vt, 10, { who = n })
        else
            -- their standout card, if it has its own telling
            for i, id in ipairs(HERO_ORDER) do
                if cards[id] and cards[id].who == n and TS.HERO[id] then add("hero", 8 - i * 0.2, { card = id, who = n }) break end
            end
            if vt and not warn then add(vt, 7, { who = n }) end
            local best = self:bestCardOf(n)
            local ct = best and TS.CARD_THEMES[best.c]
            if ct then add(ct, 6, { who = n }) end
            for _, t in ipairs(self.threads) do if t.key == "rookie" and t.name == n then add("growth", 6.5, { who = n }) end end
            add("expedition", 1, { who = n })
        end
    elseif f.kind == "pair" then
        add("partnership", 10, { who = f.who[1], partner = f.who[2] })
    elseif f.kind == "ensemble" then
        add("ensemble", 10)
    elseif f.kind == "fellowship" then
        add("fellowship", 10)
    else
        -- the place, or the company as a whole
        if self.wipes >= 1 or self.deaths >= 5 then add("perseverance", 5 + self.wipes + self.deaths * 0.3) end
        for i, id in ipairs(HERO_ORDER) do
            local c = cards[id]
            if c and TS.HERO[id] and c.who == "group" then add("hero", 6 - i * 0.2, { card = id }) break end
        end
        if self.visits == 1 and self.count > 1 then add("discovery", 3.5) end
        if self.visits >= 4 and self.wipes == 0 and self.deaths <= 1 then add("routine", 4) end
        add("expedition", 2)
    end
    -- Another Telling: a card, a vote or a theme asked for
    local o = self.opts or {}
    local subject = f.who[1]
    if o.card and o.card.c then
        if TS.HERO[o.card.c] then add("hero", 100, { card = o.card.c, who = o.card.who ~= "group" and o.card.who or nil })
        elseif TS.CARD_THEMES[o.card.c] then add(TS.CARD_THEMES[o.card.c], 100, { who = subject }) end
    end
    if o.vote and o.vote.v and TS.VOTE_THEMES[o.vote.v] then
        add(TS.VOTE_THEMES[o.vote.v], 100, { who = o.vote.pug })
        local vi = TS.VOTE_INFO[o.vote.v]
        if vi and (vi.tier == "warning" or vi.tier == "serious") then self.contrastVote = o.vote.v end
    end
    if o.theme and (TS.THEMES[o.theme] or o.theme == "expedition") and o.theme ~= "hero" then
        add(o.theme, 200, { who = subject, partner = f.kind == "pair" and f.who[2] or nil })
    end
    table.sort(cand, function(a, b) return a.w > b.w end)
    local pick = cand[1]
    self.theme = pick.key
    self.themeData = pick.extra or {}
    self.hero = self.themeData.who
    self.partner = self.themeData.partner
    self:chooseCentral()
    self:chooseMotif()
    -- how the tale is built
    local hard = (self.wipes >= 2 or self.deaths >= 6)
    if self.theme == "routine" then self.form = "anecdote"
    elseif self.theme == "unfinished" then self.form = (self.lens == "soldier" and self.kills > 0) and "military" or "tale"
    elseif f.kind == "fellowship" then self.form = "fellowship"
    elseif f.kind == "ensemble" then self.form = "chronicle"
    elseif f.kind == "pair" then self.form = "tale"
    elseif self.hero and (self.theme == "hero" or f.kind == "contrast" or (self.sig[self.hero] or 0) >= 4) then self.form = "portrait"
    elseif self.theme == "perseverance" and hard and self.lens ~= "warm" and self.lens ~= "gossip" then self.form = "lament"
    elseif self.lens == "soldier" and (self.theme == "expedition" or self.theme == "discovery" or self.theme == "perseverance") then self.form = "military"
    elseif self.theme == "perseverance" and hard then self.form = "chronicle"
    elseif self.theme == "hero" and (TS.CARDS[self.themeData.card] or {}).quality and TS.CARDS[self.themeData.card].quality >= 4 then self.form = "chronicle"
    elseif self.theme == "discovery" and self.deaths >= 3 then self.form = "chronicle"
    elseif self.visits >= 4 and self.r() < 0.35 then self.form = "anecdote"
    else self.form = "tale" end
    -- an ordinary farming visit stays short even among old friends; the long fellowship telling waits for
    -- a milestone (the 10th, 25th, 50th run together) or a rare deed
    if self.form == "fellowship" and self.visits >= 4 then
        local milestone = false
        for i, a in ipairs(self.names) do
            for j = i + 1, #self.names do
                local t = self:together(a, self.names[j])
                if t == 10 or t == 25 or t == 50 then milestone = true end
            end
        end
        for _, c in ipairs(self.run.cards or {}) do if (c.q or 1) >= 3 then milestone = true end end
        if not milestone then self.form = "anecdote"; self.routineFellowship = true end
    end
    -- Another Telling: the form asked for
    local FORMS_OK = { tale = 1, chronicle = 1, portrait = 1, lament = 1, fellowship = 1, military = 1, anecdote = 1 }
    if o.form and FORMS_OK[o.form] then
        self.form = o.form
        if o.form == "portrait" and not self.hero then self.hero = subject or self.lead; self:chooseCentral() end
    end
    -- how long: brief, standard or a full chronicle
    self.length = o.length or ((self.form == "anecdote") and "brief") or ((self.form == "chronicle" or self.form == "lament") and "chronicle") or "standard"
    if self.length == "brief" and self.form ~= "anecdote" and self.form ~= "military" then self.brief = true end
    -- how many raw numbers the telling may carry (the cards beside the tale have the rest)
    self.figures = (self.length == "brief" and 1) or (self.length == "chronicle" and 3) or 2
end

-- The dungeon's motif that best fits the tale's subject: its own, or one of its alternatives
function Plan:chooseMotif()
    local base = TS.MOTIFS[self.canon or ""] or TS.MOTIFS[self.run.dungeon or ""]
    local alts = (TS.MOTIF_ALTS or {})[self.canon or ""] or (TS.MOTIF_ALTS or {})[self.run.dungeon or ""]
    self.motifDef, self.motifKey = base, base and "main" or nil
    if not alts then return end
    local myCards = {}
    if self.central then for _, c in ipairs(self:cardsOf(self.central)) do myCards[c.c] = true end end
    for _, c in ipairs(self.run.cards or {}) do if c.who == "group" then myCards[c.c] = true end end
    local function has(list, fn) for _, x in ipairs(list or {}) do if fn(x) then return true end end return false end
    local best, bestScore = base, base and (1 + self.r() * 0.8) or -1
    for _, alt in ipairs(alts) do
        local sc = self.r() * 0.8
        if has(alt.cards, function(x) return myCards[x] end) then sc = sc + 3 end
        if self.central and has(alt.kinds, function(x) return x == self.centralKind end) then sc = sc + 1.5 end
        if has(alt.lenses, function(x) return x == self.lens end) then sc = sc + 1.5 end
        if has(alt.themes, function(x) return x == self.theme end) then sc = sc + 2 end
        if self.central and has(alt.votes, function(x) return x == self.voteOf[self.central] end) then sc = sc + 2 end
        if sc > bestScore then best, bestScore = alt, sc end
    end
    self.motifDef, self.motifKey = best, best and (best.key or "main")
end

-- What kind of contribution someone made: heal, tank or fight (fight covers lending others strength too)
function Plan:kindOf(n)
    local a = self.arch[n]
    for _, t in ipairs(self.threads) do
        if t.name == n then
            if t.key == "patience" then return "heal" elseif t.key == "shield" then return "tank" end
        end
    end
    if a == "lifeline" then return "heal" elseif a == "bulwark" then return "tank" end
    local m = self.members[n]
    local st = m and m.stats or {}
    if (st.heal or 0) > (st.dmg or 0) then return "heal" end
    return "fight"
end

-- A serious verdict from the guild (Ninja, Deserter...): the story weighs their conduct above their numbers
function Plan:isSerious(n)
    if self.noVotes or not self:isPug(n) then return false end
    local v = self:guildVerdict(n)
    return v and v.serious and v.serious[1] and v.serious[1].v or false
end

-- the most significant companion without a serious verdict
function Plan:bestStanding(except)
    local best, bs
    for _, n in ipairs(self.names) do
        if n ~= except and not self:isSerious(n) then
            local v = self.sig and self.sig[n] or 0
            if not best or v > bs then best, bs = n, v end
        end
    end
    return best
end

-- A hybrid's two sides, when this run's numbers show both: healing for the company (a real share of it) and
-- support or damage beside it. Only then: a hybrid build alone earns no praise for versatility.
function Plan:hybridLine(n)
    local m = self.members[n]
    if not m or m.spec ~= "Hybrid" then return nil end
    local id = TS.SpecIdentity(m)
    local pool = id and TS.IDENTITY.HYBRID[(m.class or "") .. ":" .. id]
    if not pool then return nil end
    local heal, party, topDmg, taken = stat(m, "heal"), 0, 0, 0
    for _, o in ipairs(self.names) do
        party = party + stat(self.members[o], "heal"); topDmg = math.max(topDmg, stat(self.members[o], "dmg")); taken = taken + stat(self.members[o], "taken")
    end
    -- a real share of the company's healing, and healing that mattered against what the company took
    local healSide = party > 0 and heal >= party * 0.25 and (taken == 0 and heal >= 20000 or heal >= taken * 0.1)
    local wf = m.stats and m.stats.given and (m.stats.given.wf or 0) or 0
    local otherSide = wf > 0 or (topDmg > 0 and stat(m, "dmg") >= topDmg * 0.4) or stat(m, "taken") > 0 and TS:VoteRole(self.run, n) == "tank"
    if not (healSide and otherSide) then return nil end
    local line = self:fill(self:pick(pool), m)
    local own = TS.IDENTITY.VERSATILE_NARRATOR[self.narratorKey or ""]
    if own and self.r() < 0.5 then line = line .. " " .. self:fill(own, m) end
    return line
end

-- The tale's central character: the theme's hero, else whoever the theme is really about
function Plan:chooseCentral()
    local who
    if self.hero then
        who = self.hero
    elseif self.theme == "hero" then
        who = self.hero
    elseif self.theme == "growth" then
        who = self.themeData.who
    elseif self.theme == "perseverance" or self.theme == "expedition" or self.theme == "discovery" then
        -- in a costly run the one who kept them alive, else the one who took the blows
        for _, key in ipairs({ "patience", "shield" }) do
            for _, t in ipairs(self.threads) do if not who and t.key == key then who = t.name end end
        end
    end
    -- someone the guild judged seriously is never the tale's centre, whatever the meter says
    if who and self:isSerious(who) then who = self:bestStanding(who) end
    self.central = who
    self.centralKind = who and self:kindOf(who) or "any"
end

-- The dungeon's motif, at one of its three moments ("open", "middle", or the close by the central's kind)
function Plan:motifLine(part)
    local mo = self.motifDef
    if not mo then return nil end
    local pool = mo[part]
    local m = self.central and self.members[self.central]
    if part == "close" then
        pool = (self.central and mo[self.centralKind]) or mo.any
        if self.central and (self.centralKind == "fight" or self.centralKind == "support") then
            -- an ending that fits the subject: their best deed lifting others, their class, else the place's own
            local best = self:bestCardOf(self.central)
            local def = best and TS.CARDS[best.c]
            local list = {}
            if def and def.kind == "support" then
                for _, l in ipairs(mo.support or TS.MOTIF_SUPPORT_GENERIC) do list[#list + 1] = l end
            end
            for _, l in ipairs((mo.byClass or {})[m.class or ""] or {}) do list[#list + 1] = l end
            for _, l in ipairs(mo.fight or mo.any or {}) do list[#list + 1] = l end
            pool = list
        end
        -- an alternative motif may only have a few endings: fall back to its general one
        if not pool or #pool == 0 then pool = mo.any end
        -- endings are remembered longest: when every one of the place's endings was told recently, the general
        -- ones join in, so the same last line doesn't come back run after run
        if pool and self.central and self.centralKind == "fight" then
            local fresh = false
            for _, l in ipairs(pool) do if not self:toldRecently(l) then fresh = true end end
            if not fresh then
                local more = {}
                for _, l in ipairs(pool) do more[#more + 1] = l end
                for _, l in ipairs(TS.MOTIF_FIGHT_GENERIC or {}) do more[#more + 1] = l end
                pool = more
            end
        end
    end
    if not pool then return nil end
    if part == "close" or part == "open" then return self:fill(self:pickMemorable(pool), m) end
    return self:fill(self:pick(pool), m)
end

-- spend one of the tale's numbers, if any are left
function Plan:useFigure()
    if (self.figures or 0) <= 0 then return false end
    self.figures = self.figures - 1
    return true
end

-- the theme's own line for a moment ("open", "close"), filled with its hero
function Plan:themeLine(part)
    local pool
    if self.theme == "hero" then
        local h = TS.HERO[self.themeData.card]
        pool = h and h[part]
    else
        local t = TS.THEMES[self.theme]
        pool = t and t[part]
    end
    if not pool then return nil end
    local m = self.hero and self.members[self.hero]
    return self:fill(self:pick(pool), m, { Q = self.partner and TS.first(self.partner) or nil })
end

function Plan:threadLine(t, part)
    local def = TS.THREADS[t.key]
    local n = tonumber(t.N)
    local pool = def[part]
    -- a big number in a payoff costs one of the tale's figures; without one, the plain telling
    if part == "payoff" and def.plain and not tonumber(t.N) and not self:useFigure() then pool = def.plain end
    local line
    if part == "setup" or part == "middle" then line = self:pickOptional(pool) else line = self:pick(pool) end
    if not line then return nil end
    return self:fill(line, self.members[t.name], { N = t.N, TIMES = n and times(n), DEATHS = n and deathsWord(n),
        HEALS = t.key == "denier" and tostring(self.denierHeals or 0) or nil, ABILITY = t.A })
end

-- (0.41) "A, B, C, and A" -> "A, B, and C": in a run of names joined by commas and "and", a repeat is dropped.
-- Works on marked names (\1Name\2, as the storyteller writes them) and on plain ones.
function TS.DedupeNameLists(text)
    if type(text) ~= "string" then return text end
    local NAME = "\1[^\1\2]+\2"
    local seps = { ", and ", ", ", " and " }
    local out, pos = {}, 1
    while true do
        local s1, e1 = text:find(NAME, pos)
        if not s1 then break end
        -- collect a run of names joined only by separators
        local names, last = { text:sub(s1, e1) }, e1
        while true do
            local matched = false
            for _, sep in ipairs(seps) do
                if text:sub(last + 1, last + #sep) == sep then
                    local s2, e2 = text:find(NAME, last + #sep + 1)
                    if s2 == last + #sep + 1 then names[#names + 1] = text:sub(s2, e2); last = e2; matched = true; break end
                end
            end
            if not matched then break end
        end
        out[#out + 1] = text:sub(pos, s1 - 1)
        local seen, uniq = {}, {}
        for _, n in ipairs(names) do if not seen[n] then seen[n] = true; uniq[#uniq + 1] = n end end
        if #uniq < #names then
            if #uniq == 1 then out[#out + 1] = uniq[1]
            elseif #uniq == 2 then out[#out + 1] = uniq[1] .. " and " .. uniq[2]
            else out[#out + 1] = table.concat(uniq, ", ", 1, #uniq - 1) .. ", and " .. uniq[#uniq] end
        else
            out[#out + 1] = text:sub(s1, last)
        end
        pos = last + 1
    end
    out[#out + 1] = text:sub(pos)
    return table.concat(out)
end

-- (0.41) the ability someone's damage (or healing) mostly came through, from the run's own breakdown: a named
-- ability that carried a real share of it, never plain weapon swings or another's borrowed wind. nil when unknown.
local GENERIC_ABILITY = { ["Attack"] = true, ["Melee"] = true, ["Auto Shot"] = true, ["Shoot"] = true, ["Auto Attack"] = true,
    ["Melee Swing"] = true, ["Wand"] = true, ["Windfury Attack"] = true, ["Windfury Totem"] = true }
function TS.SignatureAbility(m, kind)
    local st = m and m.stats
    if not st then return nil end
    local heal = kind == "heal"
    local by = st[heal and "healSpells" or "dmgSpells"] or st[heal and "healBy" or "dmgBy"]
    local total = tonumber(st[heal and "heal" or "dmg"]) or 0
    if type(by) ~= "table" or total <= 0 then return nil end
    local best, bv = nil, 0
    for name, v in pairs(by) do
        if type(name) == "string" and type(v) == "number" and not GENERIC_ABILITY[name] and not name:find("Windfury", 1, true)
            and not (TS.NotForOthers and heal and TS.NotForOthers(name)) and (v > bv or (v == bv and best and name < best)) then
            best, bv = name, v
        end
    end
    if best and bv >= total * 0.15 then return (best:gsub("%s+[IVX]+$", "")) end
    return nil
end

-- What dispels removed, by name (from the meter): enemy enchantments vs afflictions on the company.
-- Only names known to be one or the other count; anything unfamiliar is neither.
local BUFFS = { "Power Word: Fortitude", "Frost Armor", "Ice Armor", "Mage Armor", "Demon Skin", "Demon Armor", "Lightning Shield",
    "Bloodlust", "Renew", "Power Word: Shield", "Arcane Intellect", "Mark of the Wild", "Thorns", "Rejuvenation", "Regrowth",
    "Fire Shield", "Shadow Protection", "Divine Spirit", "Inner Fire", "Mana Shield", "Ice Barrier", "Blessing of", "Divine Protection",
    "Holy Shield", "Frenzy", "Enlarge", "Haste", "Shadow Shield", "Fire Ward", "Frost Ward", "Unholy Frenzy", "Heroism",
    -- (0.43.3) from the Scholomance run's /ts dispels: enemy enchantments (a dispel only ever takes a helpful effect
    -- off a foe; Fury of Ragnaros was also removed by a warrior, whose only dispel works on foes)
    "Arcane Focus", "Bone Armor", "Fury of Ragnaros", "Prayer of Fortitude", "Prayer of Spirit", "Seal of Reckoning",
    "Seal of Sacrifice", "Wild Regeneration" }
local HARMS = { "Poison", "Venom", "Plague", "Disease", "Curse", "Hex", "Corruption", "Fever", "Rot", "Sickness", "Blight", "Toxin",
    "Polymorph", "Fear", "Sleep", "Shadow Word: Pain", "Immolate", "Frost Nova", "Frostbolt", "Silence", "Entangling Roots",
    "Hammer of Justice", "Banish", "Mind Control", "Weakness", "Agony", "Infection", "Affliction", "Burn",
    -- (0.43.3) harmful effects, so they were taken off the company (a dispel only ever takes a harmful effect off a friend)
    "Amplify Damage", "Banshee Shriek", "Call of the Grave", "Chains of Ice", "Chilled", "Cone of Cold", "Cripple",
    "Dominate Mind", "Enervate", "Faerie Fire", "Flame Buffet", "Flame Shock", "Frost Shock", "Grasping Vines",
    "Immolation Trap", "Infected Bite", "Noxious Catalyst", "Shrink", "Slow", "Thunderclap", "Veil of Shadow", "Wither" }
-- (0.43.3) left unclassified on purpose, for want of evidence whether each helps or harms its bearer:
-- Chaotic Focus, Disjunction, Intense Pain, Submersion (see HANDOFF.md)
local function anyIn(name, list) for _, w in ipairs(list) do if name:find(w, 1, true) then return true end end return false end
-- (0.39) the two kinds, with what each removed. (0.40) Only names known to be one or the other count. The class
-- proves nothing (a shaman both purges and cures), so an unfamiliar name stays unknown: kept for diagnostics and
-- for growing the catalogue (/ts dispels), never counted toward either card
function TS.DispelSplit(by)
    local purged, cleansed, pBy, cBy, uBy = 0, 0, {}, {}, {}
    for name, n in pairs(by or {}) do
        if type(name) == "string" and type(n) == "number" then
            if anyIn(name, BUFFS) then purged = purged + n; pBy[name] = n
            elseif anyIn(name, HARMS) then cleansed = cleansed + n; cBy[name] = n
            else uBy[name] = n end
        end
    end
    return purged, cleansed, next(pBy) and pBy or nil, next(cBy) and cBy or nil, next(uBy) and uBy or nil
end
function TS.DispelKinds(by)
    local purged, cleansed = 0, 0
    for name, n in pairs(by or {}) do
        if type(name) == "string" then
            if anyIn(name, BUFFS) then purged = purged + n elseif anyIn(name, HARMS) then cleansed = cleansed + n end
        end
    end
    return purged, cleansed
end
-- interrupted spells that were heals
local HEAL_SPELLS = { "Heal", "Holy Light", "Flash of Light", "Healing Wave", "Chain Heal", "Healing Touch", "Regrowth", "Prayer of Healing",
    "Renew", "Rejuvenation", "Mend", "Dark Mending" }
function TS.InterruptedHeals(by)
    local n = 0
    for name, c in pairs(by or {}) do
        if type(name) == "string" and anyIn(name, HEAL_SPELLS) then n = n + c end
    end
    return n
end

-- a place reads differently depending on which side you came from: "settingHorde" lines join the pool
function Plan:withFaction(prof, key)
    if self.retellAttitude == "unknown" then return prof[key] end
    -- (0.45.10) the narrator's own variants, when it has them, stand in for the shared and faction lines
    local voiced = prof[key] and self:voicePool(prof[key])
    if voiced and voiced ~= prof[key] then return voiced end
    local extra = prof[key .. (self.faction or "")]
    if not extra then return prof[key] end
    local pool = {}
    for _, l in ipairs(prof[key] or {}) do pool[#pool + 1] = l end
    for _, l in ipairs(extra) do pool[#pool + 1] = l; pool[#pool + 1] = l end -- faction lines weigh double
    return pool
end

------------------------------------------------------------------------
-- Paragraph 1: the setting
------------------------------------------------------------------------
-- The narrator's way of seeing things, said aside at a few moments (two at most per tale)
function Plan:aside(slot, m, extra)
    if (self.asides or 0) >= 2 then return nil end
    local own = (TS.WORLDVIEW or {})[self.narratorKey or ""]
    local pool = own and own[slot]
    if not pool then
        local lens = (TS.WORLDVIEW_LENS or {})[self.lens or ""]
        pool = lens and lens[slot]
    end
    if not pool then return nil end
    -- not every moment: about two in three
    if self.r() > 0.67 then return nil end
    local line = self:pickOptional(pool)
    if not line then return nil end
    self.asides = (self.asides or 0) + 1
    return self:fill(line, m, extra)
end

-- Numbers for the forms' first lines ("Seven deaths", "Seventy-seven minutes", "seven bosses")
function Plan:formTokens()
    local mins = math.max(1, math.floor((self.duration or 0) / 60 + 0.5))
    local dw = deathsWord(self.deaths)
    return {
        DEATHSCAP = cap(dw), DEATHSLOW = (self.deaths == 0 and "no deaths") or dw,
        MINUTESCAP = cap(words(mins)), BOSSWORD = number(self.kills) .. (self.kills == 1 and " boss" or " bosses"),
        KILLSCAP = cap(number(self.kills)), TIMES = times(math.max(1, self.wipes)),
    }
end

-- Where the form begins: the cost, the objective, the end, its subject, or the company's history
function Plan:formOpening()
    local f, tk = self.form, self:formTokens()
    local m = self.hero and self.members[self.hero]
    if f == "lament" then
        if self.deaths > 0 then return self:fill(self:pick(TS.FORM_LINES.lament.open), nil, tk) end
        if self.wipes > 0 then return self:fill(self:pick(TS.FORM_LINES.lament.openWipes), nil, tk) end
    elseif f == "military" then
        if self.finalName and self.finished ~= false then return self:fill(self:pick(TS.FORM_LINES.military.open), nil, tk) end
        if self.kills > 0 then return self:fill(self:pick(TS.FORM_LINES.military.openPartial), nil, tk) end
    elseif f == "anecdote" then
        if m then return self:fill(self:pick(TS.FORM_LINES.anecdote.openSubject), m, tk) end
        if self.finalName then return self:fill(self:pick(TS.FORM_LINES.anecdote.open), nil, tk) end
    elseif f == "portrait" and m then
        -- great deeds, and a warning from the guild: the guild's view is said first, and said as theirs
        if self.focus and self.focus.kind == "contrast" then
            local line = self:themeLine("open")
            if line then return line end
        end
        return self:fill(self:pick(TS.FORM_LINES.portrait.open), m)
    elseif f == "fellowship" then
        return self:fill(self:pick(TS.FORM_LINES.fellowship.open))
    end
    if self.theme == "partnership" then return self:pairMotif("open") end
end

TS.STOPWORDS = {}
for w in ("that this with from they their them were have been into what when where which there then than would could should " ..
    "still only every each some more most other these those over under down came went once again always never here about " ..
    "after before while upon itself themselves place halls company"):gmatch("%a+") do TS.STOPWORDS[w] = true end

-- Paragraph 1. Its parts compete for a few sentences instead of all being said:
-- the form's own first line, the place's idea (motif), the narrator's purpose, the place itself,
-- what the company remembers, the theme. Lines saying the same thing are left out.
function Plan:writeSetting()
    local prof = self.profile or TS.DUNGEON_NEUTRAL
    local budget = (self.length == "brief" and 2) or (self.length == "chronicle" and 4) or 3
    local lead = self:formOpening()
    local motif = self.form ~= "anecdote" and self.form ~= "military" and self:motifLine("open") or nil
    if motif then self.motif = true end
    -- the narrator's own purpose (their profile); the voice's generic opening only when nothing else opens the tale
    local ownOpen = self.np and self.np.open
    local purpose
    if ownOpen then purpose = self:fill(self:pickMemorable(ownOpen))
    elseif not lead and not motif then purpose = self:fill(self:pick(self.voice.open)) end
    local setting = self:fill(self:pick(self:withFaction(prof, "setting")))
    local tier
    for _, t in ipairs(TS.MEMORY) do if self.visits >= t.at then tier = t end end
    self.tier = tier
    local memory
    if tier and tier.at > 1 then
        memory = self:fill(self:pick(tier.lines), nil, { NTH = ordinal(self.visits), VISITS = words(self.visits), VISITSCAP = cap(words(self.visits)) })
    end
    if self.prevUnfinished and self.visits > 1 then
        local extra = self:fill(self:pick(TS.MEMORY_EXTRA.unfinishedBefore))
        memory = memory and (memory .. " " .. extra) or extra
    end
    local theme = (not motif and not lead) and self:themeLine("open") or nil
    -- priority, highest first; then told in the natural order
    local parts = {
        { k = "lead", t = lead, p = 1, o = 1 },
        { k = "motif", t = motif, p = 2, o = 2 },
        { k = "setting", t = setting, p = 3, o = 4 },
        -- a familiar place: remembering it matters more than describing it again
        { k = "memory", t = memory, p = ((self.form == "anecdote" or self.visits >= 4) and 2.5) or (self.visits >= 3 and 4) or 6, o = 5 },
        { k = "purpose", t = purpose, p = 5, o = 3 },
        { k = "theme", t = theme, p = 7, o = 6 },
    }
    -- a portrait or a lament begins elsewhere: the narrator's errand can wait
    if self.form == "portrait" or self.form == "lament" or self.form == "military" then parts[5].p = 8 end
    local chosen = {}
    table.sort(parts, function(a, b) return a.p < b.p end)
    -- a line that repeats an idea already chosen ("fire and chains", the ruler, the city) is left out, even
    -- when worded differently: two or more of the same key words
    local seen = {}
    local function keys(t)
        local k = {}
        for w in TS.Unmark(t):gmatch("%a+") do
            local l = w:lower()
            if #l >= 4 and not TS.STOPWORDS[l] then k[l:sub(1, 5)] = true end
        end
        local d = (self.dname or self.run.dungeon or ""):lower()
        for w in d:gmatch("%a+") do k[w:sub(1, 5)] = nil end
        return k
    end
    for _, pt in ipairs(parts) do
        if pt.t and pt.t ~= "" and #chosen < budget then
            local k, overlap = keys(pt.t), 0
            for w in pairs(k) do if seen[w] then overlap = overlap + 1 end end
            if overlap < 2 then
                chosen[#chosen + 1] = pt
                for w in pairs(k) do seen[w] = true end
            end
        end
    end
    table.sort(chosen, function(a, b) return a.o < b.o end)
    local out = {}
    for _, pt in ipairs(chosen) do out[#out + 1] = pt.t; self.opened = self.opened or {}; self.opened[pt.k] = true end
    return table.concat(out, " ")
end

------------------------------------------------------------------------
-- Paragraph 2: the company, introduced as characters
------------------------------------------------------------------------
local FORMS = { "[P], [IDENT], [ARCH]", "[IDENT] called [P], [ARCH]", "[P] the [CLASSCAP], [ARCH]" }

-- How the guild remembers a pug: the top portrayal, and a second when the guild clearly shared it
-- ("..., and someone they'd gladly have back besides" / "..., though also slow on her feet, by the same account").
-- Serious verdicts picked by only some of the voters are told as some of the guild's view.
-- The guild's word for someone, as told: a class's own name for the vote when it has one
-- ("Dreadweaver" for a warlock's Champion), with lines of its own or the general ones for its kind
local function withArticle(w) return ((w:find("^[AEIOUaeiou]") and "an ") or "a ") .. w end
TS.VOTE_NAME_LINES = {
    ["Waning Curse"] = { "[P], whose curses, by the company's reckoning, carried little weight that day" },
    ["Stray Arrow"] = { "[P], whose aim, the guild felt, fell short of what they had hoped" },
    ["Fading Spark"] = { "[P], in whose magic the company found more promise than power" },
    ["Stormbringer"] = { "[P], whom the guild remembered as a stormbringer" },
    ["Faint Whisper"] = { "[P], though the company had hoped the shadows would speak with greater force" },
    ["Dull Claw"] = { "[P], whose claws, the guild felt, could have been sharper" },
}
local VOTE_KIND_LINES = {
    praise = { "[P], whom the guild named [AVW]", "[P], [AVW] by the company's reckoning" },
    neutral = { "[P], [AVW] by the guild's account", "[P], whom the company counted [AVW]" },
    warning = { "[P], whom the guild, less kindly, called [AVW]", "[P], [AVW] by the company's word, and not as praise" },
}
-- joining the guild's second word to the first, in a few ways so a company of strangers doesn't all end in "besides"
local JOIN_SAME = { " and [T]", ", and [T] as well", ", and [T] besides" }
local JOIN_MIXED = { ", though also [T]", ", if also [T]", ", though the guild called [HIM] [T] too" }
function Plan:voteWord(v, m)
    local shown = TS:VoteName(v, m)
    return shown, shown ~= v
end
-- "by the guild's account" is said once a tale; after that the words stand on their own
local ATTRIB = { ", by the guild's account,", ", by the company's reckoning,", ", by the guild's account", ", by the company's reckoning",
    " by the guild's account", " by the company's reckoning", ", by the same account", " by the same account", " by the company's word", ", as the guild saw it" }
function Plan:attributeOnce(line)
    if not line then return line end
    local found = false
    for _, a in ipairs(ATTRIB) do if line:find(a, 1, true) then found = true end end
    if not found then return line end
    if not self.attributed then self.attributed = true; return line end
    for _, a in ipairs(ATTRIB) do
        local e = a:gsub("%p", "%%%0")
        line = line:gsub(e, a:sub(-1) == "," and "" or "")
    end
    return line
end
function Plan:voteLine(n)
    if not self:voteBudget()[n] then return nil end
    local line = self:voteLineRaw(n)
    return self:attributeOnce(line)
end
function Plan:voteLineRaw(n)
    local m = self.members[n]
    local v = self:guildVerdict(n)
    if not v then return nil end
    local info = TS.VOTE_INFO
    local first, rest = nil, {}
    if v.serious and v.serious[1] then
        first = v.serious[1]
        for i = 2, #v.serious do rest[#rest + 1] = v.serious[i] end
    else
        first = v.picks[1]
    end
    if not first then return nil end
    local shown, own = self:voteWord(first.v, m)
    local line
    if own then
        local pool = TS.VOTE_NAME_LINES[shown] or VOTE_KIND_LINES[info[first.v].tier] or VOTE_KIND_LINES.neutral
        line = self:fill(self:pick(pool), m, { AVW = withArticle(shown:lower()) })
    elseif P.votes[first.v] then
        line = self:fill(self:pick(P.votes[first.v]), m)
    else
        return nil
    end
    local second = rest[1] or (not v.serious and v.picks[2])
    if second and (second.n >= 2 or v.voters == 1 or second.all) then
        local s2, own2 = self:voteWord(second.v, m)
        local tail = own2 and withArticle(s2:lower()) or (P.voteTail[second.v] and self:fill(P.voteTail[second.v], m))
        if tail then
            local t1, t2 = info[first.v].tier, info[second.v].tier
            local same = (t1 == "warning" or t1 == "serious") == (t2 == "warning" or t2 == "serious")
            local pool = same and JOIN_SAME or JOIN_MIXED
            -- a different joining each time within one tale
            self.joinsUsed = self.joinsUsed or {}
            local pick
            local start = math.floor(self.r() * #pool) + 1
            for k = 0, #pool - 1 do
                local j = pool[(start + k - 1) % #pool + 1]
                if not self.joinsUsed[j] then pick = j break end
            end
            pick = pick or pool[start]
            self.joinsUsed[pick] = true
            line = line .. self:fill(pick, m, { T = tail })
        end
    end
    return line
end

function Plan:archPhrase(n)
    local m = self.members[n]
    -- a pug the guild voted on is painted by the vote
    if self:isPug(n) then
        local line = self:voteLine(n)
        if line then return nil, line end
    end
    local a = self.arch[n]
    if a and TS.ARCHETYPES[a] then return self:fill(self:pick(TS.ARCHETYPES[a]), m) end
    if m.race == "Skyborne" then
        local sk = TS.SKYBORNE
        local line = (sk.classes[m.class or ""] and self.r() < 0.5) and sk.classes[m.class] or self:pick(sk[m.faction or self.faction] or sk.desc)
        return self:fill(line, m)
    end
    if m.spec and P.specs[m.class or ""] and P.specs[m.class][m.spec] then return self:fill(P.specs[m.class][m.spec].desc, m) end
    local race = P.races[m.race or ""]
    if race then
        local d = (m.sex == 3 and P.daughter[m.race]) or self:pick(race.desc)
        if d and not d:lower():find((race.adj or "#"):lower(), 1, true) then return self:fill(d, m) end
    end
    return nil
end

function Plan:intro(n, i)
    local m = self.members[n]
    local whole, arch = self:archPhrase(n)
    if arch then return arch end -- vote portrayal is a whole phrase already
    arch = whole
    if arch == "" then arch = nil end -- a serious narrator passed over every line for this role
    local name = TS.first(n)
    if not arch then return name .. ", " .. self:ident(m) end
    local form = FORMS[((i - 1) % #FORMS) + 1]
    local clsCap = cap(P.classNames[m.class or ""] or "adventurer")
    return (form:gsub("%[P%]", name):gsub("%[IDENT%]", self:ident(m)):gsub("%[ARCH%]", arch):gsub("%[CLASSCAP%]", clsCap))
end

-- The company changing along the way: who began, who left, who took their places, in the narrator's voice.
-- Leaving is never told as desertion unless the guild's verdict says so.
TS.COMPANY_CHANGE = {
    default = {
        stayed = { "The same [START] who began it saw it through together." },
        fewer = { "The company pressed on, fewer in number but no less determined.", "Some turned back before the end; the rest pressed on." },
        joined = { "Along the way the company grew: [JOINED] joined them." },
        one = { "[STARTCAP] began the descent, though one would yield their place to another before the end." },
        many = { "[STARTCAP] went in. By the end, [TOTAL] names had found their way into the account.",
                 "Some turned back, others took their places, and still the company pressed deeper." },
        churn = { "The company changed faces more often than it changed direction." },
    },
    tavern = {
        one = { "[STARTCAP] went in, and somewhere along the way one chair changed hands." },
        many = { "[STARTCAP] went in, [TOTAL] names ended up in the book, and somehow there was always another chair to fill." },
    },
    veteran = {
        fewer = { "The company's ranks thinned along the way. The advance continued anyway." },
        one = { "The company began with [START]. One fell out of the line and another stepped in." },
        many = { "The company began with [START]. Its ranks changed during the campaign, yet the advance continued." },
    },
    cynic = {
        many = { "[STARTCAP] began. The faces changed. The darkness waiting for them did not." },
        fewer = { "Not all who entered remained. The rest went on regardless." },
    },
    historian = {
        many = { "[STARTCAP] began the descent; by its end, [TOTAL] names had entered the record." },
    },
    mystic = {
        many = { "[STARTCAP] set out. Some paths parted, others joined, and the company went on." },
    },
    gossip = {
        many = { "[STARTCAP] began the venture. The personnel changed; the expenses certainly didn't stop." },
    },
}
-- the guild's serious verdicts in the story: the skill acknowledged once, the conduct weighing more, and a
-- desertion told as what was recorded (what it caused only when the player said so)
function Plan:seriousLines()
    if self.noVotes then return nil, false end
    local out, departed = {}, false
    local voice = self.narratorKey or ""
    for _, n in ipairs(self.names) do
        local verdict = self:isSerious(n)
        if verdict then
            local m = self.members[n]
            local skill = self.skillOf and self.skillOf[n]
            if not skill then
                local role = TS.VoteRole and TS:VoteRole(self.run, n)
                skill = (role == "healer" and "heal") or (role == "tank" and "tank") or ((m.stats and (m.stats.kicks or 0) >= 5) and "kicks") or "dmg"
            end
            local pool = TS.IDENTITY.CONDUCT[voice] or TS.IDENTITY.CONDUCT.default
            out[#out + 1] = self:fill(self:pick(pool), m, { SKILL = TS.IDENTITY.SKILL[skill] or TS.IDENTITY.SKILL.dmg })
            local left = false
            for _, l in ipairs(self.leftNames) do if l == n then left = true end end
            if left and verdict == "Deserter" then
                local unfinished = self.mood == "unfinished" or self.mood == "partial" or self.verdict == "progress"
                local confirmed = TS:DepartureEnded(self.run, n)
                if unfinished then
                    out[#out + 1] = self:fill(self:pick(confirmed and TS.IDENTITY.DEPARTED_CAUSE or TS.IDENTITY.DEPARTED), m)
                    departed = true
                end
            end
        end
    end
    return (#out > 0) and table.concat(out, " ") or nil, departed
end

function Plan:companyChange()
    local serious, departed = self:seriousLines()
    self.desertion = departed
    local change = self:companyChangeRaw(departed)
    if serious and change then return serious .. " " .. change end
    return serious or change
end
function Plan:companyChangeRaw(departed)
    local L, J = #self.leftNames, #self.lateNames
    -- a desertion already told: no second line about people leaving
    if departed then L = 0 end
    local kind
    if J == 0 and L == 0 then
        if self.r() < 0.3 and self.count >= 3 then kind = "stayed" end
    elseif J == 0 then kind = "fewer"
    elseif L == 0 then kind = "joined"
    elseif J >= 3 and self.r() < 0.4 then kind = "churn"
    elseif J == 1 then kind = "one"
    else kind = "many" end
    if not kind then return nil end
    local voice = TS.COMPANY_CHANGE[self.narrator.voice or ""] or {}
    local pool = voice[kind] or TS.COMPANY_CHANGE.default[kind]
    local joined = {}
    for _, n in ipairs(self.lateNames) do joined[#joined + 1] = TS.first(n) end
    local line = self:fill(self:pick(pool), nil, { START = words(self.count), STARTCAP = cap(words(self.count)), TOTAL = words(self.total),
        JOINED = joinList(joined) })
    if self.isRaid then line = line:gsub("company", "warband"):gsub("descent", "assault") end
    local out = { line }
    -- someone who joined along the way and earned a card
    for _, n in ipairs(self.lateNames) do
        for _, c in ipairs(self.run.cards or {}) do
            if c.who == n then
                out[#out + 1] = self:fill("[P] joined along the way, and [HIS] arrival would prove consequential.", self.members[n])
                break
            end
        end
        if #out > 1 then break end
    end
    return table.concat(out, " ")
end

-- How many of the guild's words a tale tells (the rest stay in the vote window): serious verdicts always
function Plan:voteBudget()
    if self.voteAllowed then return self.voteAllowed end
    local budget = (self.length == "brief" and 2) or (self.length == "chronicle" and 6) or 4
    local list = {}
    for _, n in ipairs(self.names) do
        local v = self:isPug(n) and self:guildVerdict(n)
        if v then list[#list + 1] = { n = n, serious = v.serious and v.serious[1] and 1 or 0, voters = v.voters or 0, subject = (n == self.central or n == self.hero) and 1 or 0 } end
    end
    table.sort(list, function(a, b)
        if a.serious ~= b.serious then return a.serious > b.serious end
        if a.subject ~= b.subject then return a.subject > b.subject end
        if a.voters ~= b.voters then return a.voters > b.voters end
        return a.n < b.n
    end)
    self.voteAllowed = {}
    for i, e in ipairs(list) do if i <= budget or e.serious == 1 then self.voteAllowed[e.n] = true end end
    return self.voteAllowed
end

-- The company paragraph built around the tale's subject: who they were, where they stood in the company,
-- what the guild called them (in the Company's Account), and then their companions
function Plan:writeCompanyAround(c)
    local m = self.members[c]
    local out = {}
    local name = TS.first(c)
    local arch = self.arch[c] and TS.ARCHETYPES[self.arch[c]] and self:fill(self:pick(TS.ARCHETYPES[self.arch[c]]), m)
    if arch == "" then arch = nil end
    local guildies = 0
    for _, n in ipairs(self.names) do
        if n ~= c and self.guildName and self.members[n].guild == self.guildName then guildies = guildies + 1 end
    end
    local rel
    if self.guildName and m.guild == self.guildName then
        rel = guildies > 0 and ("one of " .. number(guildies + 1) .. " from " .. self.guildName) or nil
    elseif guildies > 0 then
        rel = guildies == 1 and ("a stranger to " .. self.guildName) or ("a stranger among " .. number(guildies) .. " from " .. self.guildName)
    end
    -- the guild's word for them joins the introduction ("..., whom the guild found too quick to rush in")
    local vote = self:isPug(c) and self:voteLine(c)
    local rest = vote and vote:gsub("^%c?[^,%c]-%c?, ", "", 1)
    if rest == vote then rest = nil end
    if rest then
        out[#out + 1] = name .. " was " .. self:ident(m) .. (rel and (", " .. rel) or "") .. ", " .. rest .. "."
    else
        out[#out + 1] = name .. " was " .. self:ident(m) .. (rel and (", " .. rel) or "") .. (arch and (", " .. arch) or "") .. "."
        if vote then out[#out + 1] = vote .. "." end
    end
    -- the rest of the company: briefly, by name and a word, the lead among them like anyone else
    local others, i = {}, 0
    for _, n in ipairs(self.names) do
        if n ~= c then
            i = i + 1
            -- a pug the guild voted on is always named with the guild's word for them
            local vl = self:isPug(n) and self:voteLine(n)
            others[#others + 1] = vl or ((self.form == "portrait" or self.brief or #self.names > 4) and TS.first(n)) or self:intro(n, i)
        end
    end
    if #others > 0 then
        local his = (m.sex == 3) and "her" or "his"
        out[#out + 1] = (#others == 1 and ("Beside " .. (m.sex == 3 and "her" or "him") .. " went ") or ("Among " .. his .. " companions: "))
            .. joinList(others, hasComma(others)) .. "."
    end
    if not self.brief then
        for _, t in ipairs(self.threads) do out[#out + 1] = self:threadLine(t, "setup") end
    end
    -- the subject's own people and this place, if their lore meets here
    local key = m.race == "Scourge" and "Scourge" or m.race
    local places = TS.RACE_PLACES[key or ""]
    local lines = places and (places[self.canon or ""] or places[self.run.dungeon or ""])
    if lines and not self.brief then out[#out + 1] = self:fill(self:pick(lines), m) end
    return table.concat(out, " ")
end

function Plan:writeCompany()
    local out = {}
    local friends, others, plainNames = {}, {}, {}
    local i = 0
    local short = self.form == "anecdote"
    -- a soldier's report names the unit by what each did
    if self.form == "military" then
        local roles, order = {}, { tank = 1, heal = 2, fight = 3 }
        local list = {}
        for _, n in ipairs(self.names) do list[#list + 1] = { n = n, k = self:kindOf(n) } end
        table.sort(list, function(a, b) if order[a.k] ~= order[b.k] then return order[a.k] < order[b.k] end return a.n < b.n end)
        for _, e in ipairs(list) do
            local w = (e.k == "tank" or e.k == "heal") and TS.ROLE_WORDS[e.k] or "[P]"
            roles[#roles + 1] = self:fill(w, self.members[e.n])
        end
        local out2 = { self:fill(self:pick(TS.FORM_LINES.military.company), nil, { ROLES = joinList(roles) }) }
        for _, t in ipairs(self.threads) do out2[#out2 + 1] = self:threadLine(t, "setup") end
        return table.concat(out2, " ")
    end
    -- the tale is about someone else than whoever kept the record: they come first, and the company around them
    if self.central and self.central ~= self.lead and not short then
        return self:writeCompanyAround(self.central)
    end
    -- a portrait introduces its subject fully, the rest by name
    local brief = self.form == "portrait" or self.brief
    for _, n in ipairs(self.names) do
        if n ~= self.lead then
            i = i + 1
            local m = self.members[n]
            local line = (short or (brief and n ~= self.hero)) and TS.first(n) or self:intro(n, i)
            if self.guildName and m.guild == self.guildName then friends[#friends + 1] = line else others[#others + 1] = line end
        end
    end
    local v = self.voice
    local company
    if #friends == 0 and #others == 0 then
        company = { self:fill(self:pick(v.solo)) }
    elseif #friends > 0 then
        company = { self:fill(self:pick(v.guild), nil, { FRIENDS = joinList(friends, hasComma(friends)) }) }
        if #others > 0 then company[#company + 1] = self:fill(self:pick(v.others), nil, { OTHERS = joinList(others, hasComma(others)) }) end
    else
        company = { self:fill(self:pick(v.pug), nil, { OTHERS = joinList(others, hasComma(others)) }) }
    end
    if short then return table.concat(company, " ") end
    -- the lead, as a character: said first, so the company line can follow with "she" instead of the name again
    local lead = self.members[self.lead]
    local leadLine
    if lead then
        local arch = self.arch[self.lead] and self:fill(self:pick(TS.ARCHETYPES[self.arch[self.lead]]), lead)
        if not arch and lead.race == "Skyborne" then arch = select(1, self:archPhrase(self.lead)) end
        if arch and arch ~= "" then leadLine = self.leadName .. " was " .. self:ident(lead) .. ", " .. arch .. "." end
    end
    local after
    if leadLine then
        local first = company[1]
        local name = self.leadName
        local he = (lead.sex == 3) and "She" or "He"
        -- the company line names the lead somewhere in the middle: it goes first, the lead's own line after
        if first:sub(1, #name) ~= name and first:find(name, 1, true) then
            after = he .. leadLine:sub(#name + 1)
        else
            out[#out + 1] = leadLine
        end
        if first:sub(1, #name + 5) == name .. " and " then
            company[1] = ((lead.sex == 3) and "She" or "He") .. " went in with " .. first:sub(#name + 6)
        elseif first:sub(1, #name + 1) == name .. " " then
            local he = (lead.sex == 3) and "She" or "He"
            company[1] = he .. first:sub(#name + 1)
        elseif first:sub(1, #name + 2) == name .. "'s" then
            company[1] = ((lead.sex == 3) and "Her" or "His") .. first:sub(#name + 3)
        end
    end
    for _, c in ipairs(company) do out[#out + 1] = c end
    if after then out[#out + 1] = after end
    -- thread setups
    for _, t in ipairs(self.threads) do out[#out + 1] = self:threadLine(t, "setup") end
    -- one race moment, where the place means something to someone's people (else a Skyborne moment)
    local moment
    for _, n in ipairs(self.names) do
        local m = self.members[n]
        local key = m.race == "Scourge" and "Scourge" or m.race
        local places = TS.RACE_PLACES[key or ""]
        local lines = places and (places[self.canon or ""] or places[self.run.dungeon or ""])
        if lines then moment = self:fill(self:pick(lines), m) break end
    end
    if not moment then
        for _, n in ipairs(self.names) do
            local m = self.members[n]
            if m.race == "Skyborne" and self.r() < 0.6 then
                local sk = TS.SKYBORNE.moments
                local pool = (self.visits >= 5 and sk.farm) or (self.profile and self.profile.elven and sk.elven)
                    or (self.profile and self.profile.underground and self.r() < 0.5 and sk.underground) or sk[m.faction or self.faction] or sk.all
                moment = self:fill(self:pick(pool), m)
                break
            end
        end
    end
    if moment then out[#out + 1] = moment end
    return table.concat(out, " ")
end

------------------------------------------------------------------------
-- Paragraph 3: the acts of the dungeon
------------------------------------------------------------------------
function Plan:writeActs()
    if #self.killed == 0 then return nil end
    local prof = self.profile or TS.DUNGEON_NEUTRAL
    local out = {}
    local placed = {}
    -- bosses in the order they fell: their own beats where the profile has one, the others grouped
    -- between them ("Dreamscythe and Weaver fell, and Morphaz dreamed no more")
    local function clausesFor(bosses)
        local cl, plain, beats = {}, {}, 0
        local function flush()
            if #plain > 0 then
                local pool = #plain == 1 and TS.FELL1 or TS.FELL
                cl[#cl + 1] = self:fill(self:pick(pool), nil, { LIST = joinList(plain) })
                plain = {}
            end
        end
        for _, bn in ipairs(bosses) do
            local beat
            local enc = TS.ENCOUNTER_LINES and TS.ENCOUNTER_LINES[bn]
            if enc then
                flush()
                cl[#cl + 1] = self:pick(enc)
            end
            if enc then
            else
            for key, lines in pairs((self.np and self.np.bosses) or {}) do
                if bossMatches(bn, key) then beat = self:pick(lines) break end
            end
            if not beat then
                for key, lines in pairs(prof.beats or {}) do
                    if bossMatches(bn, key) then beat = self:pick(lines) break end
                end
            end
            if beat and beats < 3 then
                flush()
                cl[#cl + 1] = beat
                beats = beats + 1
            else
                plain[#plain + 1] = bn
            end
            end
        end
        flush()
        if #cl == 0 then return nil end
        local s = joinList(cl, hasComma(cl))
        return cap(s) .. "."
    end
    -- a short telling: straight to the end
    if self.form == "anecdote" then
        local others = #self.killed - (self.finalName and 1 or 0)
        if others > 0 then
            out[#out + 1] = self:fill(self:pick({ "The usual faces fell in the usual order.", "By now, the way down was familiar ground.",
                "Nothing in there gave them much trouble on the way down." }))
        end
        if self.finalName then
            local fin = prof.final and prof.final.lines
            if not (fin and ((prof.final.match and bossMatches(self.finalName, prof.final.match)) or prof.final.matchAny)) then fin = TS.FINAL_GENERIC end
            out[#out + 1] = self:fill(self:pick(fin))
        end
        return self.wantParts and out or table.concat(out, " ")
    end
    local function finalLine()
        if not self.finalName then return nil end
        for key, lines in pairs((self.np and self.np.bosses) or {}) do
            if bossMatches(self.finalName, key) then return cap(self:fill(self:pick(lines))) .. "." end
        end
        local fin = prof.final and prof.final.lines
        if not (fin and ((prof.final.match and bossMatches(self.finalName, prof.final.match)) or prof.final.matchAny)) then fin = TS.FINAL_GENERIC end
        return self:fill(self:pick(fin))
    end
    local function wipeLine()
        if self.wipes > 0 then
            self.retellWipeTold = true
            return self:fill(self:pick(self:say("wipes", nil, self.voice.wipes)), nil, { N = number(self.wipes), TIMES = times(self.wipes), EVERY = every(self.wipes) })
        end
    end
    -- a portrait, a lament or a report doesn't walk through every act: the bosses in one breath, then the end
    if self.form == "portrait" or self.form == "lament" or self.form == "military" or self.brief then
        local rest = {}
        for _, bn in ipairs(self.killed) do if bn ~= self.finalName then rest[#rest + 1] = bn end end
        if #rest > 0 then out[#out + 1] = clausesFor(rest) end
        if self.motif and self.form ~= "military" then
            self.motifMid = true
            out[#out + 1] = self:motifLine("middle")
        end
        for _, t in ipairs(self.threads) do
            if t.name == self.central then out[#out + 1] = self:threadLine(t, "middle"); self.midTold = t end
        end
        out[#out + 1] = wipeLine()
        out[#out + 1] = finalLine()
        return self.wantParts and out or table.concat(out, " ")
    end
    local threadMid = 1
    -- (0.39) the acts in the order the company reached them: by the first boss of each to fall. A boss no act knows
    -- (the Ring of Law, say) is told where it fell, under the dungeon's general words, not swept to the end
    local actOf, order = {}, {}
    for _, bn in ipairs(self.killed) do
        if bn ~= self.finalName then
            local found
            for ai, act in ipairs(prof.acts or {}) do
                for _, key in ipairs(act.match or {}) do if bossMatches(bn, key) then found = ai break end end
                if found then break end
            end
            local k = found or ("misc" .. #order)
            if not actOf[k] then actOf[k] = {}; order[#order + 1] = k end
            table.insert(actOf[k], bn)
            placed[bn] = true
        end
    end
    -- merge runs of consecutive unknown groups
    local groups = {}
    for _, k in ipairs(order) do
        local last = groups[#groups]
        if type(k) == "string" and last and type(last.k) == "string" then
            for _, bn in ipairs(actOf[k]) do table.insert(last.bosses, bn) end
        else
            groups[#groups + 1] = { k = k, bosses = actOf[k] }
        end
    end
    for _, g in ipairs(groups) do
        local act = type(g.k) == "number" and prof.acts[g.k] or nil
        local here = g.bosses
        if #here > 0 then
            out[#out + 1] = self:fill(self:pick(act and act.intro or (prof.misc or TS.DUNGEON_NEUTRAL.misc)))
            out[#out + 1] = clausesFor(here)
            if self.motif and not self.motifMid then
                self.motifMid = true
                local mid = self:motifLine("middle")
                if mid then out[#out + 1] = mid end
            end
            if self.threads[threadMid] then
                out[#out + 1] = self:threadLine(self.threads[threadMid], "middle")
                threadMid = threadMid + 1
            end
        end
    end
    -- (every boss has its place above)
    for i = threadMid, #self.threads do out[#out + 1] = self:threadLine(self.threads[i], "middle") end
    out[#out + 1] = wipeLine()
    local bp = self.run.bestPull
    if bp and (bp.n or 0) >= 6 and self.r() < 0.6 then
        local lines = (bp.deaths or 0) == 0
            and { "At one point they took on [N] at once, which is either brave or a mistake, depending on who you ask.",
                  "One fight brought [N] of the locals down on them at once. Nobody fell, which settles the argument." }
            or { "At one point [N] of the locals came at them at once, and it cost them.",
                 "One fight brought [N] foes down on them at once. Not everyone was standing at the end of it." }
        out[#out + 1] = self:fill(self:pick(lines), nil, { N = number(bp.n) })
    end
    out[#out + 1] = finalLine()
    return self.wantParts and out or table.concat(out, " ")
end

------------------------------------------------------------------------
-- Paragraph 4: the toll and the deeds (cards woven in)
------------------------------------------------------------------------
local THREAD_CARD = { blade = "damage", shield = "tank", patience = "healing", regular = "floor", cleanser = "dispels", kicker = "kicks",
    purger = "dispels", dispeller = "dispels", denier = "kicks", risen = "healing" }

function Plan:writeDeeds()
    local out = {}
    local threadOf = {}
    for _, t in ipairs(self.threads) do
        threadOf[t.name .. "|" .. (THREAD_CARD[t.key] or "")] = true
        if t.key == "blade" then threadOf[t.name .. "|bringdown"], threadOf[t.name .. "|cleansweep"] = true, true end
        if t.key == "patience" or t.key == "risen" then threadOf[t.name .. "|upright"] = true end
        if t.key == "risen" then threadOf[t.name .. "|floor"] = true end -- their falls are already in the passage
    end
    local regularThread = false
    for _, t in ipairs(self.threads) do if (t.key == "regular" or t.key == "risen") then regularThread = true end end
    local statsRecorded = false
    for _, n in ipairs(self.names) do if next((self.members[n] or {}).stats or {}) then statsRecorded = true end end
    if self.deaths == 0 and self.kills > 0 and (statsRecorded or not self.retellMode) then
        out[#out + 1] = self:fill(self:pick(self:say("deaths", "none", self.voice.deathsNone)), nil, { })
    elseif self.deaths > 0 and not regularThread and not (self.retellOver and self.retellWipeTold) then
        out[#out + 1] = self:fill(self:pick(self:say("deaths", "some", self.voice.deathsSome)), nil, { N = number(self.deaths), TIMES = times(self.deaths), DEATHS = deathsWord(self.deaths), EVERY = every(self.deaths) })
    end
    -- the narrator's aside on the toll, unless their own line about it already said it their way
    if self.kills > 0 and not (self.np and self.np.deaths) then
        out[#out + 1] = self:aside(self.deaths > 0 and "deaths" or "clean", nil, { DEATHS = deathsWord(self.deaths), N = number(self.deaths) })
    end
    local short = self.form == "anecdote"
    local shown, told, toldCard = 0, {}, {}
    -- (a seriously judged companion's deeds were acknowledged once already, against their conduct)
    for _, n in ipairs(self.names) do if self:isSerious(n) then told[n] = true end end
    -- the shaman's wind, told through the weapon it helped most (a link between two people, from the numbers)
    for _, c in ipairs(self.run.cards or {}) do
        -- shared between shamans, or nobody confirmed who dropped it: say exactly that
        if c.c == "windfury" and c.who == "group" and not short then
            local names = c.by and c.by:match("^The shamans: (.+)$")
            out[#out + 1] = names and ("The wind was at their backs, and " .. names .. " had both called it. It answered through the company's weapons.")
                or "The wind was at their backs: Windfury answered through the company's weapons, though whose totem called it, I could not say."
            toldCard[c] = true
            shown = shown + 1
        end
        if c.c == "windfury" and self.members[c.who] and not short then
            local m = self.members[c.who]
            local _, detail = TS.StatParts(c)
            local topFirst = detail and detail:match("^([^%s,]+)")
            local top
            for _, n in ipairs(self.names) do if TS.first(n) == topFirst then top = n end end
            local line
            -- a hybrid who showed both sides: the healing and the wind are one story
            local hy = self:hybridLine(c.who)
            if hy then
                line = hy
                if top and top ~= c.who and self.r() < 0.6 then
                    line = line .. " " .. self:fill(self:pick(TS.IDENTITY.PAIR_WIND), m, { Q = TS.first(top) })
                end
            elseif top and top ~= c.who and self.r() < 0.4 then
                line = self:fill(self:pick(TS.IDENTITY.PAIR_WIND), m, { Q = TS.first(top) })
            elseif top and top ~= c.who then
                local tm = self.members[top]
                local his = (tm.sex == 3) and "her" or "his"
                line = self:fill(self:pick(TS.LINKS.wind), m):gsub("%[TOP%]", TS.first(top)):gsub("%[TOPHIS%]", his)
                -- the top hitter's own damage card is told by this line
                for _, d in ipairs(self.run.cards or {}) do if (d.c == "damage" or d.c == "bringdown" or d.c == "cleansweep") and d.who == top then toldCard[d] = true; told[top] = true end end
            elseif top == c.who then
                line = self:fill(self:pick(TS.LINKS.windSelf), m)
            else
                line = self:fill(self:pick(TS.LINKS.windPlain), m)
            end
            out[#out + 1] = line
            toldCard[c] = true
            told[c.who] = true
            shown = shown + 1
        end
    end
    -- cards: why they were earned (the payoff already covers a thread's own card)
    -- one card per person in the telling (the best one they earned); the central character's first,
    -- and fewer of the rest when the tale is about someone or something in particular
    local cardList = {}
    for _, c in ipairs(TS.TaleCards(self.run)) do cardList[#cardList + 1] = c end
    if self.central then
        table.sort(cardList, function(a, b)
            local ca, cb = a.who == self.central, b.who == self.central
            if ca ~= cb then return ca end
            return false
        end)
    end
    local maxCards = short and 1 or (self.brief and 2) or (self.form == "portrait" and 2) or (self.form == "military" and 3) or (self.length == "chronicle" and 5) or 4
    -- (0.45.10) a role card (Clean Sweep, Bring It Down, Everyone's Upright) is held by everyone in the role, each at
    -- their own rarity. Only the top copy can be told: when its holder's deed is already in the tale (their thread),
    -- a lesser copy isn't told in its place.
    local topCopy = TS.TopRoleCopies and TS.TopRoleCopies(TS.TaleCards(self.run)) or {}
    for _, c in ipairs(cardList) do
        local def = TS.CARDS[c.c]
        if def and c.c == "deathless" and self.deaths == 0 then toldCard[c] = true end
        if def and def.rate and topCopy[c.c] and topCopy[c.c] ~= c then toldCard[c] = true end
        if def and shown < maxCards and not toldCard[c] and not told[c.who] and not threadOf[(c.who or "") .. "|" .. c.c]
            and (c.who == "group" or self.members[c.who]) then
            told[c.who] = true
            local m = self.members[c.who]
            local title = TS:CardTitle(def, m and m.class)
            local lines = (c.c == "pharmacy" and TS.IDENTITY.PHARMACY) or TS.CARD_LINES[c.c] or TS.CARD_LINE_FALLBACK
            lines = self:voicePool(lines) -- (0.45.10) before the copy below loses which list it was
            -- (0.40) a line that opens on the bare number ("34 cleanses. Poison and...") reads like a notice:
            -- the number goes inside the sentence instead, when the card has such a line
            do
                local woven = {}
                for _, x in ipairs(lines) do if not x:find("^%[ST%]%.") then woven[#woven + 1] = x end end
                if #woven > 0 then lines = woven end
            end
            -- the company's leading damage, in the class's (or spec's, or hybrid's) own voice
            if c.c == "damage" and m and self.r() < 0.6 then
                local id = TS.SpecIdentity and TS.SpecIdentity(m)
                local spec = id and TS.IDENTITY.SPEC[(m.class or "") .. ":" .. id]
                local cl = TS.IDENTITY.CLASS[m.class or ""]
                lines = (spec and spec.damage) or (cl and cl.damage) or lines
            end
            -- in the tale only the headline of the stat ("34 cleanses"); the breakdown lives on the card
            local head = TS.StatParts(c)
            if c.c == "repair" and head then head = head:find("%d") and TS.MoneyTextWords(head) or head:lower() end
            local line = self:pick(lines)
            -- a number costs one of the tale's figures; without one, the line is told without it
            if line and line:find("[ST]", 1, true) and head and head:find("%d") and c.c ~= "repair" and not self:useFigure() then
                local bare = line:gsub(":%s*%[ST%]", ""):gsub("%s*%(%[ST%]%)", "")
                if bare:find("[ST]", 1, true) then
                    bare = nil
                    for _, l in ipairs(lines) do if not l:find("[ST]", 1, true) then bare = untag(l) end end
                end
                line = bare
            end
            if line then
                local nst = head and tonumber((head:match("^([%d,]+)") or ""):gsub(",", ""), 10)
                out[#out + 1] = self:fill(line, m, { ST = head or def.label or "", CARD = title, P = (c.who == "group") and "The company" or nil,
                    NTIMES = nst and times(nst) or nil })
                shown = shown + 1
                -- what the narrator makes of the subject's deed
                if c.who == self.central and m then out[#out + 1] = self:aside(self.centralKind, m) end
            end
        end
    end
    if short then return #out > 0 and table.concat(out, " ") or nil end
    -- threads that don't end the tale are resolved here
    for _, t in ipairs(self:payoffPlan().early) do out[#out + 1] = self:threadLine(t, "payoff") end
    if self:payoffPlan().where == "deeds" then out[#out + 1] = self:mainPayoff() end
    if self.brief then return #out > 0 and table.concat(out, " ") or nil end
    -- the number this narrator notices
    local st = self.np and self.np.stat
    if st and st.key and (self.figures or 0) > 0 then
        local who, best = nil, 0
        for _, n in ipairs(self.names) do
            local v = stat(self.members[n], st.key)
            if v > best then who, best = n, v end
        end
        local covered = false
        for _, t in ipairs(self.threads) do if t.name == who then covered = true end end
        if who and best > 0 and not covered and self:useFigure() then
            out[#out + 1] = self:fill(self:pick(st.lines), self.members[who], { N = TS.FormatNumber(best) })
        end
    end
    -- level-ups, together
    local ups = {}
    for _, n in ipairs(self.names) do
        local m = self.members[n]
        if (m.level or 0) > (m.startLevel or m.level or 0) and not (self.threadNames and self.threadNames[n] == "rookie") then
            ups[#ups + 1] = n
        end
    end
    local rookieThread = false
    for _, t in ipairs(self.threads) do if t.key == "rookie" then rookieThread = t.name end end
    local list = {}
    for _, n in ipairs(ups) do if n ~= rookieThread then list[#list + 1] = n end end
    if #list == 1 then
        out[#out + 1] = self:fill(self:pick(TS.TOLL.levels1), self.members[list[1]], { N = self.members[list[1]].level })
    elseif #list > 1 then
        local parts = {}
        for _, n in ipairs(list) do parts[#parts + 1] = TS.first(n) .. " (" .. self.members[n].level .. ")" end
        out[#out + 1] = self:fill(self:pick(TS.TOLL.levelsMany), nil, { LIST = joinList(parts), ALL = #parts == 2 and "both" or "all" })
    end
    -- the lead's spoils and bill
    local lead = self.members[self.lead]
    if lead then
        if stat(lead, "newGear") >= 3 and self.r() < 0.6 then out[#out + 1] = self:fill(self:pick(TS.TOLL.gear), lead, { N = number(stat(lead, "newGear")) }) end
        local copper = stat(lead, "repairCopper")
        local hasRepairCard = false
        for _, c in ipairs(self.run.cards or {}) do if c.c == "repair" then hasRepairCard = true end end
        if copper >= 100 and not hasRepairCard and self.r() < 0.5 then
            out[#out + 1] = self:fill(self:pick(TS.TOLL.repair), lead, { ST = TS.MoneyWords(copper) })
        end
    end
    if #out == 0 then return nil end
    return self.wantParts and out or table.concat(out, " ")
end

------------------------------------------------------------------------
-- Paragraph 5: the ending, the payoffs, the narrator's last word
------------------------------------------------------------------------
-- Great deeds, a warning from the guild: the narrator's own way of holding both
function Plan:contrastClose()
    local n, vote = self.hero, self.contrastVote
    if not n or not vote then return nil end
    local pool = TS.CONTRAST_CLOSE[self.lens or ""] or TS.CONTRAST_CLOSE.warm
    local best = self:bestCardOf(n)
    local strength = best and TS.STRENGTH_WORDS[best.c] or "deeds"
    local m = self.members[n]
    local word = self:fill(TS.VOTE_WORDS[vote] or vote:lower(), m)
    return self:fill(self:pick(pool), m, { STRENGTH = strength, VOTELOW = word })
end

-- Which thread ends the tale, and which are resolved earlier (in the deeds), so none is left hanging
function Plan:payoffPlan()
    if self.payoffs then return self.payoffs end
    local shield, patience, mine
    for _, t in ipairs(self.threads) do
        if t.key == "shield" then shield = t elseif t.key == "patience" then patience = t end
        if t.name == self.central then mine = t end
    end
    local plan = { early = {} }
    if shield and patience and shield.name ~= patience.name and (not mine or mine == shield or mine == patience) then
        plan.pair = true
    else
        plan.close = mine or ((not self.central) and self.threads[1]) or nil
    end
    for _, t in ipairs(self.threads) do
        local inClose = (plan.pair and (t == shield or t == patience)) or t == plan.close
        if not inClose then plan.early[#plan.early + 1] = t end
    end
    -- when the tale has its own ending (the motif, the form's or theme's last word), the payoff is told with the
    -- deeds instead, so the ending is one idea and not several
    local res = false
    if self.mood ~= "unfinished" and self.mood ~= "partial" and self.form ~= "anecdote" then
        local th = self.theme == "hero" and TS.HERO[self.themeData.card or ""] or TS.THEMES[self.theme or ""]
        res = self.motif or self.form == "military" or self.form == "lament" or self.form == "fellowship"
            or (self.theme ~= "expedition" and th and th.close ~= nil) or false
    end
    plan.where = res and "deeds" or "close"
    self.payoffs = plan
    return plan
end

-- the main payoff: the tank and the healer told together, or the subject's thread
function Plan:mainPayoff()
    local plan = self:payoffPlan()
    if plan.pair then
        local shield, patience
        for _, t in ipairs(self.threads) do
            if t.key == "shield" then shield = t elseif t.key == "patience" then patience = t end
        end
        local h = self.members[patience.name]
        local pool = (TS.LENS_LINES.steelAndMending[self.lens or ""]) or TS.LINKS.steelAndMending
        local line = self:fill(self:pick(pool), self.members[shield.name], { })
        return (line:gsub("%[T%]", TS.first(shield.name)):gsub("%[H%]", TS.first(patience.name))
            :gsub("%[SOURCE%]", TS.HEAL_SOURCE[h.class or ""] or "mending"))
    elseif plan.close then
        return self:threadLine(plan.close, "payoff")
    end
end

-- One strong ending, not five: the subject's payoff, then a single resolution (the motif through the subject,
-- else the form's or the theme's own last word), the narrator's short verdict, and the sign-off.
function Plan:writeClose()
    local text = self:writeCloseRaw()
    if self.desertion then
        local pool = TS.IDENTITY.REMAINED[self.narratorKey or ""] or TS.IDENTITY.REMAINED.default
        text = (text and text ~= "" and (text .. " ") or "") .. self:fill(self:pick(pool))
    end
    return text
end
function Plan:writeCloseRaw()
    local out = {}
    local short = self.form == "anecdote"
    local shield, patience
    for _, t in ipairs(self.threads) do
        if t.key == "shield" then shield = t elseif t.key == "patience" then patience = t end
    end
    -- the payoff: the subject's thread, else one other (the tank and healer told together when both have one)
    if not short and self:payoffPlan().where == "close" then out[#out + 1] = self:mainPayoff() end
    local v = self.voice
    local own = self:say("verdict", self.verdict, nil)
    if not own and self.verdict == "progress" then
        -- their own word for it: a line for this case, else what they say when their target still stands; a line
        -- of the scribe's own only when they have neither
        own = self:say("verdict", "none", nil) or TS.VERDICT_PROGRESS
    end
    local ownLine = own and self:fill(self:pick(own), nil, { N = number(self.kills or 0) })
    if self.mood == "unfinished" or self.mood == "partial" then
        if self.form == "military" then
            out[#out + 1] = self:fill(self:pick(TS.FORM_LINES.military.closePartial))
        end
        out[#out + 1] = ownLine or self:fill(self:pick(self.mood == "unfinished" and v.unfinished or v.partial))
    else
        -- the resolution: one line
        local resolution
        if self.focus and self.focus.kind == "contrast" then resolution = self:contrastClose() or self:themeLine("close") end
        if not resolution and self.theme == "partnership" and self.r() < 0.6 then resolution = self:pairMotif("close") end
        if not resolution and not short and self.motif then resolution = self:motifLine("close") end
        if not resolution and self.form == "military" then resolution = self:fill(self:pick(TS.FORM_LINES.military.close)) end
        if not resolution and (self.form == "lament" or self.form == "fellowship") then
            local pool = TS.LENS_LINES[self.form][self.lens or ""]
            if pool then resolution = self:fill(self:pick(pool)) end
        end
        if not resolution and not short and self.theme ~= "expedition" then resolution = self:themeLine("close") end
        if not resolution then
            -- nothing particular to resolve: the place's own last word, now and then
            local prof = self.profile or TS.DUNGEON_NEUTRAL
            if prof.outro and not short and self.r() < 0.6 then resolution = self:fill(self:pick(self:withFaction(prof, "outro"))) end
        end
        if resolution then out[#out + 1] = resolution end
        -- the narrator's verdict, short; the voice's stock victory line only when nothing else ended it
        if ownLine then out[#out + 1] = ownLine
        elseif not resolution then out[#out + 1] = self:fill(self:pick(v.win)) end
        if self.record then out[#out + 1] = self:fill(self:pick(TS.MEMORY_EXTRA.record)) end
    end
    local sign = (self.np and self.np.sign) or self.narrator.sign or VOICE_SIGN[self.narrator.voice] or VOICE_SIGN.tavern
    local last = self:fill(self:pick(sign))
    -- a stage direction ("~ Gryshka wiped down the bar...") is kept apart from the telling
    if last:find("^~ ") then self.stage = last else out[#out + 1] = last end
    return table.concat(out, " ")
end

------------------------------------------------------------------------
-- The dungeon is named once per paragraph; after that it is "the caverns", "the place", ...
------------------------------------------------------------------------
function Plan:oneName(text)
    local d = self.dname or self.run.dungeon
    if not d or d == "" then return text end
    local prof = self.profile or {}
    local others = prof.short or (prof.underground and { "the caverns", "the depths", "the place" }) or { "the place", "those halls", "the place" }
    local bare = d:gsub("^[Tt]he ", "")
    local out, pos, seen, k = {}, 1, false, 0
    while true do
        local a, b = text:find(bare, pos, true)
        if not a then break end
        -- take in a "the " right before it, so "the Scarlet Monastery" never becomes "the the place"
        local start, cap = a, false
        local before = text:sub(math.max(1, a - 4), a - 1)
        if before == "the " or before == "The " then start = a - 4; cap = before == "The " end
        local atStart = start == 1 or text:sub(1, start - 1):match("[%.!?]%s*$")
        out[#out + 1] = text:sub(pos, start - 1)
        if not seen then
            seen = true
            out[#out + 1] = text:sub(start, b)
        else
            k = k + 1
            local alt = others[(k - 1) % #others + 1]
            if atStart then alt = alt:gsub("^%l", string.upper) end
            -- "the caverns's defenders" -> "the caverns' defenders"
            if alt:sub(-1) == "s" and text:sub(b + 1, b + 2) == "'s" then alt = alt .. "'"; b = b + 2 end
            -- "the caverns was" -> "the caverns were"
            if alt:sub(-1) == "s" and not alt:find("place$") then
                local verb = text:sub(b + 1):match("^ (%a+) ")
                local plural = { was = "were", is = "are", has = "have" }
                if verb and plural[verb] then
                    alt = alt .. " " .. plural[verb]
                    b = b + #verb + 1
                end
            end
            out[#out + 1] = alt
        end
        pos = b + 1
    end
    out[#out + 1] = text:sub(pos)
    return table.concat(out)
end

------------------------------------------------------------------------
-- Two people: their classes and specs as keys into Data/Focus.lua
------------------------------------------------------------------------
local function sortedKey(x, y) return (x < y) and (x .. "+" .. y) or (y .. "+" .. x) end
function Plan:classPair(a, b)
    local ca, cb = self.members[a].class or "?", self.members[b].class or "?"
    return sortedKey(ca, cb)
end
-- the pair's title candidates, each with how strongly this run supports it
function Plan:pairTitlePools(a, b)
    local pools = {}
    local function add(list, w, why) if list and #list > 0 then pools[#pools + 1] = { list = list, w = w, why = why } end end
    local f = self.focus or {}
    local bondW = { wind = 4, steel = 3, history = ((f.together == 10 or f.together == 25 or f.together == 50) and 5) or 1.5, votes = 1.5 }
    if f.bond and TS.BOND_TITLES[f.bond] then add(TS.BOND_TITLES[f.bond], bondW[f.bond] or 1, "bond " .. f.bond) end
    local ma, mb = self.members[a], self.members[b]
    local ta, tb = self:trees(a), self:trees(b)
    if ta and tb then
        -- a hybrid counts with both trees: first as a hybrid, then each tree, the one that fits their role in this run first
        local function key(m, t) return (m.class or "?") .. ":" .. table.concat(t, "/") end
        add(TS.HYBRID_PAIR_TITLES[sortedKey(key(ma, ta), key(mb, tb))], 3, "hybrid")
        local function ordered(n, t)
            if #t < 2 then return t end
            local healTree = { Restoration = 1, Holy = 1, Discipline = 1 }
            local healer = self:kindOf(n) == "heal"
            local list = {}
            for _, x in ipairs(t) do if (healTree[x] ~= nil) == healer then table.insert(list, 1, x) else list[#list + 1] = x end end
            return list
        end
        local done = false
        for _, x in ipairs(ordered(a, ta)) do
            for _, y in ipairs(ordered(b, tb)) do
                local k = sortedKey((ma.class or "?") .. ":" .. x, (mb.class or "?") .. ":" .. y)
                if not done and TS.SPEC_PAIR_TITLES[k] then add(TS.SPEC_PAIR_TITLES[k], 2.5, "specs " .. x .. "/" .. y); done = true end
            end
        end
    end
    local cp = self:classPair(a, b)
    local place = TS.PAIR_PLACE_TITLES[cp] and (TS.PAIR_PLACE_TITLES[cp][self.canon or ""] or TS.PAIR_PLACE_TITLES[cp][self.run.dungeon or ""])
    if type(place) == "table" then place = self:pick(place) end
    if place then add({ place }, 3, "pair and place") end
    add(TS.CLASS_PAIR_TITLES[cp], 1, "classes")
    add({ "[P] and [Q]", "Two Against [D]" }, 0.5, "names")
    return pools
end
function Plan:pairTitle(a, b)
    local pools = self:pairTitlePools(a, b)
    local total = 0
    for _, p in ipairs(pools) do total = total + p.w end
    local roll = self.r() * total
    for _, p in ipairs(pools) do
        roll = roll - p.w
        if roll <= 0 then
            self.titleWhy = "pair: " .. p.why
            return self:fill(self:pick(p.list), self.members[a], { Q = TS.first(b) })
        end
    end
end
-- the pair's own imagery, opening or closing
function Plan:pairMotif(part)
    if not (self.theme == "partnership" and self.hero and self.partner) then return nil end
    local pm = TS.PAIR_MOTIFS[self:classPair(self.hero, self.partner)]
    if not pm or not pm[part] then return nil end
    return self:fill(self:pick(pm[part]), self.members[self.hero], { Q = TS.first(self.partner) })
end

------------------------------------------------------------------------
-- The title: the most memorable thing, not just the place
------------------------------------------------------------------------
-- (0.39) a title from the place or the narrator alone: the dungeon's own titles, the narrator's for this verdict
function Plan:placeTitle()
    local prof = self.profile or {}
    local own = self:say("titles", self.verdict, nil)
    local pool = (self.r() < 0.5 and own) or prof.titles or own
    local t = pool and self:pick(pool)
    t = t and self:fill(t)
    if t and not t:find("%[") then return t end
end
function Plan:writeTitle()
    local prof = self.profile or {}
    local function try(pool, m)
        local line = pool and self:pick(pool)
        return line and self:fill(line, m) or nil
    end
    local own = self:say("titles", self.verdict, nil) or (self.verdict == "progress" and self:say("titles", "none", nil)) or nil
    -- a boss beaten after wipes is what the run is remembered for
    for _, b in ipairs(self.run.bosses or {}) do
        if b.killed and (b.wipes or 0) >= 2 and self.r() < 0.6 then
            local NTH = { "Second", "Third", "Fourth", "Fifth", "Sixth" }
            local t = self:pick(TS.IDENTITY.COMEBACK_TITLES)
            t = t:gsub("%[WIPES%]", cap(words(b.wipes))):gsub("%[NTH%]", NTH[b.wipes] or "Last")
            self.titleWhy = "comeback " .. b.name
            return t
        end
    end
    -- great deeds with a warning beside them, with a title of their own ("Fury Without Rein")
    if self.contrastVote and self.hero then
        for _, c in ipairs(self:cardsOf(self.hero)) do
            for _, ct in ipairs(TS.CONTRAST_TITLES or {}) do
                if ct.card == c.c and ct.vote == self.contrastVote and self.r() < 0.7 then
                    self.titleWhy = "contrast " .. c.c .. " + " .. ct.vote
                    return self:pick(ct.titles)
                end
            end
        end
    end
    -- the guild's word and a card that agree name the tale ("Where the Shield Held": Bulwark + the tank's card)
    if self.hero and self.voteOf[self.hero] and self.mood ~= "unfinished" and self.theme ~= "partnership" then
        local mine, group = {}, {}
        for _, c in ipairs(self:cardsOf(self.hero)) do mine[c.c] = true end
        for _, c in ipairs(self.run.cards or {}) do
            if c.who == "group" then group[c.c] = true; local def = TS.CARDS[c.c]; if def and def.ladder then group[def.ladder] = true end end
        end
        for _, tp in ipairs(TS.TITLE_PAIRS or {}) do
            if tp.vote == self.voteOf[self.hero] and ((tp.card and mine[tp.card]) or (tp.group and group[tp.group])) and self.r() < 0.8 then
                self.titleWhy = "vote " .. tp.vote .. " + card " .. (tp.card or tp.group)
                return self:fill(self:pick(tp.titles), self.members[self.hero])
            end
        end
    end
    -- two people: what binds them names the tale (their bond, their specs, their classes, the place)
    if self.theme == "partnership" and self.partner and self.r() < 0.85 then
        local t = self:pairTitle(self.hero, self.partner)
        if t and not t:find("%[") then return t end
    end
    -- the theme names the tale most of the time
    if self.theme and self.theme ~= "expedition" and self.theme ~= "unfinished" and self.r() < 0.75 then
        local pool
        if self.theme == "hero" then
            local h = TS.HERO[self.themeData.card] or {}
            pool = (prof.underground and h.underground and self.r() < 0.5) and h.underground or h.titles
        else
            pool = TS.THEMES[self.theme] and TS.THEMES[self.theme].titles
        end
        local m = self.hero and self.members[self.hero]
        if pool and (m or not table.concat(pool, " "):find("[P]", 1, true)) then
            local line = self:pick(pool)
            local tt = line and self:fill(line, m, { Q = self.partner and TS.first(self.partner) or nil })
            if tt and not tt:find("%[") then return tt end
        end
    end
    local t = own and self.r() < 0.5 and try(own)
    if t then return t end
    if self.mood == "unfinished" then return try(P.titles.unfinished) or try(own) or self.run.dungeon end
    if self.mood == "partial" then return try(P.partialTitles) or try(own) or self.run.dungeon end
    if self.threads[1] and self.r() < 0.6 then
        local th = self.threads[1]
        t = try(TS.THREADS[th.key].title, self.members[th.name])
        if t then return t end
    end
    if self.tier and self.tier.at > 1 and self.r() < 0.6 then t = try(self.tier.titles); if t then return t end end
    return try(prof.titles) or try(own) or try(P.titles.win) or ("A Tale of " .. (self.run.dungeon or "the Deep"))
end

------------------------------------------------------------------------
-- The tale
------------------------------------------------------------------------
-- A stock phrase ("was dealt with", "along the way") is said once; later it is said differently
function Plan:swapStock(paras)
    local lead = self.members[self.lead]
    for _, sw in ipairs(TS.STOCK_SWAPS or {}) do
        local phrase, alts = sw[1], sw[2]
        local seen, k = 0, 0
        for i, text in ipairs(paras) do
            local out, pos = {}, 1
            while true do
                local a, b = text:find(phrase, pos, true)
                if not a then break end
                seen = seen + 1
                out[#out + 1] = text:sub(pos, a - 1)
                if seen == 1 then out[#out + 1] = text:sub(a, b)
                else
                    k = k + 1
                    out[#out + 1] = self:fill(alts[(k - 1) % #alts + 1], lead)
                end
                pos = b + 1
            end
            out[#out + 1] = text:sub(pos)
            paras[i] = table.concat(out)
        end
    end
end

-- Write one telling. opts (all optional):
--   kind     "first" (what happened, without the guild's votes), "company" (with them), "alt" (another telling)
--   salt     makes another telling differ        avoid  { focusKey = true }: subjects told before
--   narrator a narrator key   subject  a focus key ("individual:Name", "pair:A+B", "dungeon"...)
--   card     { c = id, who = name }   vote { pug = name, v = vote }   form   theme   length ("brief"/"standard"/"chronicle")
--   tone     "natural" / "solemn" / "light"
-- the planner, for the composer (Compose.lua), which writes tales from the same plan
TS.NarrativePlan = Plan
TS.NarrativeHelpers = { number = number, cap = cap, words = words, times = times, ordinal = ordinal, stat = stat,
    sentenceCase = sentenceCase, joinList = joinList, conceptOf = conceptOf, untag = untag }

function TS:NarrativeStory(run, opts)
    local before = TS.markNames
    TS.markNames = true
    local ok, res = pcall(TS.WithStoryNames, run and run.members, TS.NarrativeStoryInScope, self, run, opts)
    TS.markNames = before
    if not ok then error(res, 0) end
    -- names are marked only in the telling itself; the title, subtitle, "about" and diagnostics are plain
    local function clean(t, depth)
        if type(t) ~= "table" or depth > 3 then return end
        for k, v in pairs(t) do
            if type(v) == "string" then t[k] = TS.Unmark(v) else clean(v, depth + 1) end
        end
    end
    if run then clean(run.storyDiag, 0) end
    if type(res) == "table" then
        -- (0.39) every telling has its own id, kept with it: a notice, a link or a shared copy names exactly this one
        TS.tidCount = (TS.tidCount or 0) + 1
        res.tid = res.tid or string.format("%x%x", TS.hash((run and run.id or "") .. "|" .. tostring(opts and opts.kind) .. "|" .. tostring(opts and opts.salt)) % 0xFFFFFF, (TS.now() * 16 + TS.tidCount) % 0xFFFFFFF)
        res.title, res.subtitle, res.about = TS.Unmark(res.title), TS.Unmark(res.subtitle), TS.Unmark(res.about)
        if res.paras then
            for i, para in ipairs(res.paras) do
                -- a stray marker never survives unpaired
                local o, c = select(2, para:gsub("\1", "")), select(2, para:gsub("\2", ""))
                if o ~= c then res.paras[i] = TS.Unmark(para) end
            end
        end
    end
    return res
end
function TS:NarrativeStoryInScope(run, opts)
    opts = type(opts) == "table" and opts or {}
    local kind = opts.kind or "company"
    local sig = "n7|" .. kind .. "|" .. (kind == "first" and "" or self:VoteSignature(run)) .. "|" .. (opts.shared and "shared" or (self.db.settings.narrator or "auto"))
        .. "|" .. #TS.TaleCards(run) .. "|" .. tostring(opts.salt or "")
    -- (0.41) the canonical tale: the company's judgment enriches the first telling, from the same plan (the same
    -- seed, narrator and form; a serious verdict may still reshape it, as the voting rules say) and keeps its title
    local canon = opts.canonOf
    local seed = sig
    if canon then
        seed = canon.sig or sig
        opts.narrator = opts.narrator or canon.narratorKey
        if not self:HasSeriousVerdict(run) then opts.form = opts.form or canon.form end
    end
    local plan = setmetatable({ run = run, used = {}, r = rng(TS.hash((run.id or "") .. seed)), opts = opts,
        noVotes = kind == "first", avoid = opts.avoid }, Plan)
    plan:gather()
    plan:chooseNarrator()
    plan:castMembers()
    plan:chooseThreads()
    plan:chooseFocus()
    plan:chooseTheme()
    -- the composer writes the tale from the plan (theme, approach, form, passages that build on each other); the
    -- sentence-by-sentence writer below is kept for tellings asked to follow one subject, card or vote, and as a fallback
    local paras = plan.Compose and plan:wantsComposer() and plan:Compose() or nil
    if paras then plan.composed = true end
    paras = paras or {}
    -- (0.45.1) the sentence writer never writes a short telling: its anecdote is a couple of sentences, a fragment
    -- shown as a finished tale. When it writes (composer off, a named theme, or the composer failed), it writes a
    -- standard tale of the same run, narrator and focus.
    local writerShort
    if not plan.composed and (plan.form == "anecdote" or plan.length == "brief" or plan.brief) then
        writerShort = plan.form .. "/" .. tostring(plan.length)
        if plan.form == "anecdote" then plan.form = "tale" end
        plan.length, plan.brief, plan.figures = "standard", nil, 2
    end
    for _, fn in ipairs(plan.composed and {} or { "writeSetting", "writeCompany", "writeActs", "writeDeeds", "writeClose" }) do
        local text = plan[fn](plan)
        if fn == "writeCompany" then
            local change = plan:companyChange()
            if change then text = (text and text ~= "" and (text .. " ") or "") .. change end
        end
        if text and text ~= "" then
            text = text:gsub("%s%s+", " "):gsub("^%s+", ""):gsub("%s+$", "")
            if text ~= "" then paras[#paras + 1] = sentenceCase(plan:oneName(text)) end
        end
    end
    -- (0.45.1) how much prose the writer managed, before any stage line (a sparse record can still come up short:
    -- the diagnostics say so rather than pass it off as a full telling)
    local writerCount
    if not plan.composed and TS.ComposeProseCount then
        local n, w = TS.ComposeProseCount(paras)
        writerCount = { paras = n, words = w, upgraded = writerShort, thin = (n < 3 or w < 70) or nil }
    end
    if plan.stage then paras[#paras + 1] = plan.stage end
    if not plan.composed then plan:swapStock(paras) end
    -- (0.41) a list of names never holds the same person twice ("Elowen, Corwin, Mira, and Elowen")
    for i, text in ipairs(paras) do paras[i] = TS.DedupeNameLists(text) end
    -- "into The Temple of...", "and The Questioner": a "The" in the middle of a sentence is lower case
    for i, text in ipairs(paras) do paras[i] = text:gsub("([%a,;:]) The (%u)", "%1 the %2"):gsub("([%a,;:]) The company", "%1 the company") end
    local title = plan.composedTitle or plan:writeTitle()
    if title then title = title:gsub("(%a) The (%u)", "%1 the %2") end
    if canon and canon.title then title = canon.title end
    local subtitle = string.format("%s · %s · %d minutes · %s · told by %s",
        run.dungeon or "?", (plan.total > plan.count) and (plan.count .. " in the company, " .. plan.total .. " in all") or (plan.count .. " in the company"), math.max(1, math.floor(plan.duration / 60 + 0.5)),
        plan.kills > 0 and (plan.kills .. (plan.kills == 1 and " boss" or " bosses") .. (plan.partial and ", left early" or "")) or "unfinished",
        plan.narrator.name)
    remember(plan.used)
    rememberConcepts(plan.concepts)
    TS.db.memorable = TS.db.memorable or {}
    for _, l in ipairs(plan.memorableUsed or {}) do
        table.insert(TS.db.memorable, l)
        while #TS.db.memorable > 30 do table.remove(TS.db.memorable, 1) end
    end
    -- diagnostics, kept with the run (not shown in the window): what the storyteller saw and chose
    local diag = {
        engine = "Narrative " .. tostring(TS.version), at = TS.now(),
        dungeon = run.dungeon, matchedAs = plan.canon, profile = plan.profile and true or false,
        narrator = plan.narrator.name, narratorKey = plan.narratorKey, setting = self.db.settings.narrator or "auto",
        candidates = {}, outcome = plan.mood, finished = plan.finished, kills = plan.kills, finalBoss = plan.finalName,
        verdict = plan.verdict, focus = plan.focusTotal and (plan.focusHit .. "/" .. plan.focusTotal) or "none (judged by the run)",
        comedy = not plan.serious, tones = plan.np and plan.np.tones and table.concat(plan.np.tones, ", ") or "voice: " .. tostring(plan.narrator.voice),
        omittedJokes = plan.omitted or 0, threads = {}, roles = {}, visits = plan.visits, deaths = plan.deaths, wipes = plan.wipes,
        composer = plan.composeDiag, fallback = false, seq = (function() TS.diagSeq = (TS.diagSeq or 0) + 1; return TS.diagSeq end)(), theme = plan.theme .. (plan.themeData.card and (":" .. plan.themeData.card) or ""), form = plan.form,
    }
    for _, c in ipairs(plan.cands or {}) do diag.candidates[#diag.candidates + 1] = c.key .. "=" .. c.w end
    -- why the tale is about who it's about
    local f = plan.focus or { kind = "?", who = {} }
    local whoNames = {}
    for i, n in ipairs(f.who or {}) do whoNames[i] = TS.first(n) end
    diag.protagonist = f.kind .. (#whoNames > 0 and (": " .. table.concat(whoNames, " and ")) or "")
        .. (plan.motifKey and (" · motif " .. plan.motifKey) or "") .. (plan.titleWhy and (" · title from " .. plan.titleWhy) or "")
    diag.significance = {}
    local ranked = {}
    for _, n in ipairs(plan.names) do ranked[#ranked + 1] = n end
    table.sort(ranked, function(a, b) return (plan.sig[a] or 0) > (plan.sig[b] or 0) end)
    for _, n in ipairs(ranked) do
        if (plan.sig[n] or 0) > 0 then
            diag.significance[#diag.significance + 1] = string.format("%s %.1f (%s)", TS.first(n), plan.sig[n], table.concat(plan.sigWhy[n] or {}, ", "))
        end
    end
    if (plan.groupSig or 0) > 0 then diag.significance[#diag.significance + 1] = string.format("the company %.1f", plan.groupSig) end
    diag.focusOptions = {}
    for _, c in ipairs(plan.focusCands or {}) do
        local nm = {}
        for i, n in ipairs(c.who) do nm[i] = TS.first(n) end
        diag.focusOptions[#diag.focusOptions + 1] = string.format("%s%s %.1f", c.kind, #nm > 0 and (" " .. table.concat(nm, "+")) or "", c.w)
    end
    local fav = plan:favors()
    local favList = {}
    for k in pairs(fav.cards or {}) do favList[#favList + 1] = k end
    for k in pairs(fav.votes or {}) do favList[#favList + 1] = k end
    table.sort(favList)
    diag.narratorFavors = #favList > 0 and table.concat(favList, ", ") or "none"
    for _, t in ipairs(plan.threads or {}) do diag.threads[#diag.threads + 1] = t.key .. ":" .. TS.first(t.name) end
    for _, n in ipairs(plan.names) do
        local m = plan.members[n]
        local pts = m.specPts and (" " .. table.concat(m.specPts, "/")) or ""
        diag.roles[#diag.roles + 1] = string.format("%s: %s %s %s%s -> %s", TS.first(n), tostring(m.race), tostring(m.class),
            tostring(m.spec or "?"), pts, plan.arch[n] or "-")
    end
    diag.kind = kind
    diag.asked = (function()
        local t = {}
        for _, k in ipairs({ "narrator", "subject", "form", "theme", "length", "tone" }) do if opts[k] then t[#t + 1] = k .. "=" .. tostring(opts[k]) end end
        if opts.card then t[#t + 1] = "card=" .. tostring(opts.card.c) end
        if opts.vote then t[#t + 1] = "vote=" .. tostring(opts.vote.v) end
        return #t > 0 and table.concat(t, ", ") or "nothing (all automatic)"
    end)()
    diag.writer = writerCount
    run.storyDiag = diag
    return { sig = sig, title = title, subtitle = subtitle, paras = paras, narrator = plan.narrator.name, verdict = plan.verdict,
        narratorPlace = plan.narrator.place, narratorKey = plan.narratorKey, focus = f.key, kind = kind, made = TS.now(), version = TS.version,
        canon = canon and true or nil,
        about = (#whoNames > 0 and table.concat(whoNames, " and ")) or (f.kind == "dungeon" and "the dungeon") or ("the " .. f.kind),
        form = plan.form, theme = plan.theme, tone = plan.tone, length = plan.length, voteSig = kind == "company" and self:VoteSignature(run) or nil }
end

------------------------------------------------------------------------
-- The tellings of a run
--   first    the First Telling: what happened, written once and kept forever
--   company  the Company's Account: with the guild's votes. It follows the votes while voting is open
--            (the first day), then it is kept as it stands
--   alt      other tellings, asked for with Another Telling (kept on this computer only)
-- run.tellings.show says which one the tale page shows: "first", "company" or an alt's number.
------------------------------------------------------------------------
local VOTE_WINDOW = 86400
-- (0.41) did the company's votes reach a serious verdict on anyone in this run (the finalized 0.27 rules)?
function TS:HasSeriousVerdict(run)
    for pug in pairs(run.votes or {}) do
        local c = self.VoteVerdict and self:VoteVerdict(run, pug)
        if type(c) == "table" and c.serious and #c.serious > 0 then return true end
    end
    return false
end

local function hasVotes(run)
    for _, byVoter in pairs(run.votes or {}) do if next(byVoter) then return true end end
    return false
end

-- tellings from before 0.22: run.tale (and run.tales from Retell) become the First Telling and alternates
local function migrate(run)
    if run.tellings then return run.tellings end
    local T = { alt = {} }
    if run.tales and run.tales[1] then
        T.first = run.tales[1]
        for i = 2, #run.tales do T.alt[#T.alt + 1] = run.tales[i] end
    elseif run.tale then
        T.first = run.tale
    end
    if T.first then T.first.kind = "first"; T.first.kept = true end
    for _, a in ipairs(T.alt) do a.kind = "alt" end
    run.tellings = T
    run.tale, run.tales, run.taleIndex = nil, nil, nil
    return T
end
TS.MigrateTellings = migrate

-- every telling of a run, in order: First Telling, Company's Account, then the others.
-- (0.41) A canonical run (finished by 0.41 or later) has one tale: the company's judgment enriches it in place, and
-- the version written before any votes is kept in its history.
function TS:TellingList(run)
    local T = migrate(run)
    local list = {}
    -- (0.43.1) the company's sealed tale always comes first; any other telling here is this player's own
    if run.sealed then
        if T.first then list[#list + 1] = { key = "first", tale = T.first, label = "The Tale" } end
        for i, a in ipairs(T.alt or {}) do list[#list + 1] = { key = i, tale = a, label = "Your Own Telling" .. (a.fav and " (worth remembering)" or "") } end
        return list
    end
    if run.judging then return list end
    if run.canon then
        if T.company then
            list[#list + 1] = { key = "company", tale = T.company, label = "The Tale" .. (T.company.kept and "" or " (judgment still coming in)") }
            if T.first then list[#list + 1] = { key = "first", tale = T.first, label = "Before the company's judgment" } end
        elseif T.first then list[#list + 1] = { key = "first", tale = T.first, label = "The Tale" } end
        for i, a in ipairs(T.alt or {}) do list[#list + 1] = { key = i, tale = a, label = "Another Telling" .. (a.fav and " (worth remembering)" or "") } end
        return list
    end
    if T.first then list[#list + 1] = { key = "first", tale = T.first, label = "The First Telling" } end
    if T.company then list[#list + 1] = { key = "company", tale = T.company, label = "The Company's Account" .. (T.company.kept and "" or " (votes still coming in)") } end
    for i, a in ipairs(T.alt or {}) do list[#list + 1] = { key = i, tale = a, label = "Another Telling" .. (a.fav and " (worth remembering)" or "") } end
    return list
end

-- make sure the First Telling and the Company's Account exist and are current; return the one to show
function TS:Tellings(run)
    local T = migrate(run)
    T.alt = T.alt or {}
    -- (0.43.1) a sealed tale is never rewritten here; one still being judged isn't written yet
    if run.sealed then
        if T.preview then return T.preview end
        if type(T.show) == "number" and T.alt[T.show] then return T.alt[T.show] end
        if T.first then return T.first end
    elseif run.judging then
        local mins = math.max(1, math.floor(((run.stop or TS.now()) + (TS.SEAL_AFTER or 900) - TS.now()) / 60 + 0.5))
        return { title = "The Company's Judgment Is Still Coming In", pending = true, narrator = "", kind = "pending",
            subtitle = tostring(run.dungeon or "?"),
            paras = { "No tale is written until the company's votes are in. It is written once, for everyone, when the judgment is sealed: "
                .. "when every TavernScribe user in the company has voted or skipped, or in about " .. mins .. (mins == 1 and " minute." or " minutes.") } }
    end
    if not T.first then
        T.first = self:NarrativeStory(run, { kind = "first" })
        T.first.kept = true
    end
    if hasVotes(run) then
        local open = TS.now() - (run.stop or 0) <= VOTE_WINDOW
        if T.company and not open then T.company.kept = true end
        if not T.company or (not T.company.kept and T.company.voteSig ~= self:VoteSignature(run)) then
            local wasNew = T.company == nil
            T.company = self:NarrativeStory(run, { kind = "company", canonOf = run.canon and T.first or nil })
            if not open then T.company.kept = true end
            -- (0.39) the Company's Account is announced too, by its own title, when it is first written for a recent run
            if wasNew and open and self.db.settings.storyNotice and not self.quietTellings then self:TaleNotice(run, "company") end
        end
    end
    if T.preview then return T.preview end
    local show = T.show
    if show == "first" then return T.first end
    if show == "company" and T.company then return T.company end
    if type(show) == "number" and T.alt[show] then return T.alt[show] end
    return T.company or T.first
end

-- (0.39) A chat notice that names the telling exactly ("The First Telling", "The Company's Account") with its own
-- title as a link: clicking it opens the chronicle at that telling.
function TS:TellingByTid(tid)
    for _, run in pairs(self.db.runs or {}) do
        local T = run.tellings
        if T then
            if T.first and T.first.tid == tid then return run, "first", T.first end
            if T.company and T.company.tid == tid then return run, "company", T.company end
            for i, a in ipairs(T.alt or {}) do if a.tid == tid then return run, i, a end end
        end
    end
end
function TS:TaleLink(tale)
    if not tale then return "" end
    local title = tostring(tale.title or "a tale"):gsub("|", "")
    if not tale.tid then return "|cffffd200" .. title .. "|r" end
    return "|cffffd200|Haddon:TavernScribe:tale:" .. tale.tid .. "|h[" .. title .. "]|h|r"
end
function TS:TaleNotice(run, key)
    local T = run and run.tellings
    local tale = T and T[key]
    if not tale then return end
    -- (0.41) a canonical tale is one tale: its first notice names it; the votes' arrival is an enrichment, not a new tale
    if run.canon then
        if key == "company" then
            TS.Print("The company's judgment has been added to " .. self:TaleLink(tale) .. ". Click it to read, or type /ts.")
        else
            TS.Print("The tale of " .. (run.dungeon or "the run") .. " is written: " .. self:TaleLink(tale) .. ". Click it to read, or type /ts.")
        end
        return
    end
    local what = key == "first" and "The First Telling" or "The Company's Account"
    TS.Print(what .. " of " .. (run.dungeon or "the run") .. " is written: " .. self:TaleLink(tale) .. ". Click it to read, or type /ts.")
end
function TS:OpenTelling(tid)
    local run, key = self:TellingByTid(tid)
    if not run then TS.Print("That telling isn't in your chronicle any more.") return end
    self:ShowTelling(run, key, false)
    if self.SelectTale then self:SelectTale(run.id) end
    if self.ShowUI then self:ShowUI("tales") end
end
local function onLink(link)
    local tid = type(link) == "string" and link:match("^addon:TavernScribe:tale:(%w+)")
    if tid then TS.Safe("tale link", TS.OpenTelling, TS, tid) end
end
if EventRegistry and EventRegistry.RegisterCallback then
    EventRegistry:RegisterCallback("SetItemRef", function(_, link) onLink(link) end, TS)
elseif hooksecurefunc then
    hooksecurefunc("SetItemRef", function(link) onLink(link) end)
end
TS.OnTaleLink = onLink

-- Another Telling: written and shown as a preview; Commit to Parchment keeps it
function TS:AnotherTelling(run, opts)
    if not run then return end
    -- (0.43.1) not before the company's tale is sealed
    if run.judging and not run.sealed then return nil, "The company's tale isn't sealed yet." end
    local T = migrate(run)
    self:Tellings(run)
    opts = opts or {}
    opts.kind = "alt"
    T.made = (T.made or 0) + 1
    opts.salt = (opts.salt or "") .. "#" .. T.made
    opts.avoid = {}
    for _, e in ipairs(self:TellingList(run)) do if e.tale.focus and not opts.subject then opts.avoid[e.tale.focus] = true end end
    -- (0.43.1) on a sealed tale: the sealed verdicts, with my own late votes for my version only
    local ok, tale
    if run.sealed and self.WithMyLateVotes then
        ok, tale = pcall(self.WithMyLateVotes, self, run, self.NarrativeStory, self, run, opts)
    else
        ok, tale = pcall(self.NarrativeStory, self, run, opts)
    end
    if not ok or not tale then TS.CaptureError("another telling", tale); return nil, tale end
    if run.sealed then tale.mine = true end
    T.preview = tale
    self:Fire("TALES_CHANGED")
    return tale
end
function TS:CommitTelling(run)
    local T = migrate(run)
    if not T.preview then return end
    T.alt = T.alt or {}
    T.preview.kept = true
    T.alt[#T.alt + 1] = T.preview
    T.preview = nil
    T.show = #T.alt
    self:Fire("TALES_CHANGED")
    return #T.alt
end
function TS:DiscardPreview(run)
    local T = migrate(run)
    T.preview = nil
    self:Fire("TALES_CHANGED")
end
-- show a telling ("first", "company" or an alt's number); remember = make it the one this run opens to
function TS:ShowTelling(run, key, remember)
    local T = migrate(run)
    T.preview = nil
    if key == "first" or (key == "company" and T.company) or (type(key) == "number" and T.alt and T.alt[key]) then
        T.show = key
        if remember then T.default = key end
    end
    self:Fire("TALES_CHANGED")
end
function TS:ShownTellingKey(run)
    local T = migrate(run)
    if T.preview then return "preview" end
    if T.show then return T.show end
    return T.company and "company" or "first"
end
-- the next or previous telling
function TS:StepTelling(run, dir)
    local list = self:TellingList(run)
    if #list < 2 then return end
    local cur, idx = self:ShownTellingKey(run), 1
    for i, e in ipairs(list) do if e.key == cur then idx = i end end
    idx = (idx - 1 + dir) % #list + 1
    self:ShowTelling(run, list[idx].key)
end
function TS:ToggleFavoriteTelling(run, key)
    local T = migrate(run)
    local t = (key == "first" and T.first) or (key == "company" and T.company) or (type(key) == "number" and T.alt[key])
    if t then t.fav = not t.fav or nil end
    self:Fire("TALES_CHANGED")
end
-- discard another telling (the First Telling and the Company's Account are never discarded)
function TS:DiscardTelling(run, i)
    local T = migrate(run)
    if type(i) ~= "number" or not (T.alt and T.alt[i]) then return false end
    table.remove(T.alt, i)
    if type(T.show) == "number" then
        if T.show == i then T.show = nil elseif T.show > i then T.show = T.show - 1 end
    end
    if type(T.default) == "number" then
        if T.default == i then T.default = nil elseif T.default > i then T.default = T.default - 1 end
    end
    self:Fire("TALES_CHANGED")
    return true
end
-- 0.21's Retell: now a quick Another Telling, kept right away
function TS:RetellTale(run)
    if self:AnotherTelling(run, {}) then self:CommitTelling(run) end
end

------------------------------------------------------------------------
-- What Another Telling can offer for a run: only what the record supports
------------------------------------------------------------------------
TS.THEME_NAMES = {
    perseverance = "Perseverance", discovery = "Discovery", growth = "Growth", fellowship = "Fellowship", routine = "Routine",
    endurance = "Endurance", preservation = "Lives kept", triumph = "Triumph", excellence = "Excellence",
    sharedStrength = "Shared strength", experience = "Experience", ingenuity = "Ingenuity", momentum = "Momentum",
    loyalty = "Loyalty", fortune = "Fortune", misfortune = "Misfortune", partnership = "Partnership", ensemble = "The whole company",
    haste = "Strength without restraint", fragility = "Doubt", discord = "Discord", brokenTrust = "Broken trust",
}
TS.FORM_NAMES = { { "tale", "A tale" }, { "chronicle", "A chronicle" }, { "portrait", "A character portrait" }, { "lament", "A lament" },
    { "fellowship", "A fellowship tale" }, { "military", "A military account" }, { "anecdote", "A tavern anecdote" },
    { "cautionary", "A cautionary tale" }, { "tragedy", "A tragedy" }, { "satire", "A satirical account" } }

function TS:TellingOptions(run)
    return TS.WithStoryNames(run and run.members, TS.TellingOptionsInScope, self, run)
end
function TS:TellingOptionsInScope(run)
    local plan = setmetatable({ run = run, used = {}, r = rng(1), opts = {} }, Plan)
    plan:gather()
    plan:chooseNarrator()
    plan:castMembers()
    plan:chooseThreads()
    plan:significance()
    local o = { narrators = {}, subjects = {}, inspirations = {}, themes = {}, forms = {} }
    -- (0.45.8) the 26 retell voices, grouped Horde, Alliance, Neutral (a group's label is not a choice); then the
    -- other narrators this run could have had, as before
    local seenN = {}
    local R = TS:RetellRoster()
    local function entry(key)
        local n = TS.NARRATORS[key]
        if n and not seenN[key] then seenN[key] = true; o.narrators[#o.narrators + 1] = { value = key, text = n.name .. (n.place and (" (" .. n.place .. ")") or "") } end
    end
    for _, g in ipairs(TS.RETELL_GROUPS) do
        if #R.groups[g] > 0 then
            o.narrators[#o.narrators + 1] = { header = true, value = "header:" .. g, text = g }
            for _, key in ipairs(R.groups[g]) do entry(key) end
        end
    end
    local more = {}
    for _, c in ipairs(plan.cands or {}) do
        local n = TS.NARRATORS[c.key]
        -- (an alias of a roster voice, thrallRFC or magniThanes, is that voice)
        if n and not seenN[c.key] and not R.set[c.key] and not R.set[n.profile or ""] then more[#more + 1] = c.key end
    end
    if #more > 0 then
        o.narrators[#o.narrators + 1] = { header = true, value = "header:place", text = "Also of this place" }
        for _, key in ipairs(more) do entry(key) end
    end
    -- whose story: anyone, two people something binds, the company, the fellowship, the place
    for _, n in ipairs(plan.names) do o.subjects[#o.subjects + 1] = { value = "individual:" .. n, text = TS.first(n) } end
    for i, a in ipairs(plan.names) do
        for j = i + 1, #plan.names do
            local b = plan.names[j]
            local bond, why = plan:bond(a, b)
            if bond >= 3 then
                local words = { wind = "one's wind behind the other", steel = "the shield and the mending", history = "old companions",
                    votes = "both praised by the guild", roles = "complementary", spec = "their specs" }
                o.subjects[#o.subjects + 1] = { value = "pair:" .. a .. "+" .. b, text = TS.first(a) .. " and " .. TS.first(b) .. " (" .. (words[why] or why or "together") .. ")" }
            end
        end
    end
    if #plan.names >= 3 then o.subjects[#o.subjects + 1] = { value = "ensemble", text = "The whole company" } end
    local friends = 0
    for _, n in ipairs(plan.names) do if plan.members[n].guild and plan.members[n].guild == plan.guildName then friends = friends + 1 end end
    if friends >= 3 then o.subjects[#o.subjects + 1] = { value = "fellowship", text = "The fellowship of " .. (plan.guildName or "the guild") } end
    o.subjects[#o.subjects + 1] = { value = "dungeon", text = "The dungeon itself" }
    -- a card or a guild vote to tell it through
    for i, c in ipairs(run.cards or {}) do
        local def = TS.CARDS[c.c]
        if def then
            local m = run.members[c.who]
            o.inspirations[#o.inspirations + 1] = { value = "card:" .. i, text = TS:CardTitle(def, m and m.class) .. " (" .. (c.who == "group" and "the company" or TS.first(c.who)) .. ")",
                card = { c = c.c, who = c.who } }
        end
    end
    for _, pug in ipairs(self:PugsAll(run)) do
        local v = self:VoteVerdict(run, pug)
        local seen = {}
        for _, pk in ipairs(v and v.picks or {}) do
            if not seen[pk.v] then
                seen[pk.v] = true
                o.inspirations[#o.inspirations + 1] = { value = "vote:" .. pug .. ":" .. pk.v, text = "Guild vote: " .. pk.v .. " (" .. TS.first(pug) .. ")", vote = { pug = pug, v = pk.v } }
            end
        end
    end
    -- themes and forms this run can carry
    local function addTheme(k) if TS.THEME_NAMES[k] then o.themes[#o.themes + 1] = { value = k, text = TS.THEME_NAMES[k] } end end
    for _, k in ipairs({ "perseverance", "discovery", "fellowship", "endurance", "preservation", "triumph", "sharedStrength", "momentum", "fortune", "growth", "loyalty", "misfortune", "ensemble" }) do
        local ok = true
        if k == "perseverance" and plan.wipes == 0 and plan.deaths < 3 then ok = false end
        if k == "discovery" and plan.visits > 1 then ok = false end
        if k == "fellowship" and friends < 2 then ok = false end
        if k == "misfortune" and plan.deaths == 0 then ok = false end
        if ok then addTheme(k) end
    end
    for _, f in ipairs(TS.FORM_NAMES) do
        local ok = true
        if f[1] == "lament" and plan.deaths == 0 and plan.wipes == 0 then ok = false end
        if f[1] == "military" and plan.kills == 0 then ok = false end
        if f[1] == "fellowship" and friends < 2 then ok = false end
        -- a cautionary tale needs someone the guild judged seriously (or a warning the record supports)
        if f[1] == "cautionary" then
            local any = false
            for _, n in ipairs(plan.names) do if plan:isSerious(n) then any = true end end
            ok = any
        end
        if f[1] == "tragedy" and plan.deaths < 3 and plan.finished ~= false then
            local any = false
            for _, n in ipairs(plan.names) do if plan:isSerious(n) then any = true end end
            ok = any
        end
        if ok then o.forms[#o.forms + 1] = { value = f[1], text = f[2] } end
    end
    return o
end

function TS:Story(run)
    local ok, tale = pcall(self.Tellings, self, run)
    if ok and tale then return tale end
    TS.CaptureError("story", tale)
    -- the old storyteller can write a believable tale and hide the problem; say so in the diagnostics
    run.storyDiag = { engine = "classic fallback", at = TS.now(), fallback = true, error = tostring(tale), dungeon = run.dungeon }
    return TS.WithStoryNames(run and run.members, classicStory, self, run)
end

-- /ts diag: the last tale's diagnostics, in chat
function TS:PrintStoryDiag()
    local newest
    for _, r in pairs(self.db.runs or {}) do
        -- the tale told most recently
        if r.storyDiag and (not newest or (r.storyDiag.seq or 0) > (newest.storyDiag.seq or 0)) then newest = r end
    end
    if not newest then self.Print("No tale has been written yet. Open a tale in the window first.") return end
    local d = newest.storyDiag
    local function line(k, v) if v ~= nil then self.Print(k .. ": " .. (type(v) == "table" and table.concat(v, "; ") or tostring(v))) end end
    self.Print("Story diagnostics for " .. tostring(d.dungeon) .. (d.fallback and " (FALLBACK USED)" or ""))
    for _, k in ipairs({ "engine", "error", "matchedAs", "narrator", "setting", "candidates", "outcome", "finalBoss", "verdict", "focus",
                         "kind", "asked", "comedy", "tones", "omittedJokes", "theme", "form", "protagonist", "significance", "focusOptions", "narratorFavors",
                         "threads", "roles", "visits", "deaths", "wipes" }) do line(k, d[k]) end
end
