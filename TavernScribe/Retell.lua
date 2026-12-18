-- TavernScribe 0.45.8: Another Telling through any of 26 voices (10 Horde, 10 Alliance, 6 neutral).
-- (0.45.12: the roster is the picker's own 26, and each may add one line of its own the run record confirms)
-- A voice picked by name is told in one of two places and one of four attitudes:
--   mode      home: the run was in one of the narrator's own dungeons (Thrall and Magni through their aliases too)
--             visiting: anywhere else; the voice's _visiting lines, the dungeon's own factual beats
--   attitude  ally: same faction as the run   rival: the other faction (the voice's _rival lines, home or away)
--             neutral: a voice with no faction (never rival)   unknown: the run's faction was never recorded
--             (ordinary framing, with every line that assumes whose side the company was on left out)
-- Only an explicit pick from the curated roster changes anything: Automatic and the sealed company tale are as before.
local ADDON, TS = ...
local Plan = TS.NarrativePlan
local BANK = TS.RETELL_BANK or { visiting = {}, rival = {}, middle = {} }
local C = TS.COMPOSE

local function copy(t)
    if type(t) ~= "table" then return t end
    local r = {}
    for k, v in pairs(t) do r[k] = copy(v) end
    return r
end

------------------------------------------------------------------------
-- The roster: the bank's 26 voices, grouped by the faction the shipped narrator data gives them
------------------------------------------------------------------------
TS.RETELL_GROUPS = { "Horde", "Alliance", "Neutral" }
function TS:RetellRoster()
    if TS.retellRoster then return TS.retellRoster end
    local groups, set = { Horde = {}, Alliance = {}, Neutral = {} }, {}
    -- (0.45.12) the picker's own 26 (Data/PickerNarrators.lua); the 0.45.8 bank list only if that file is missing.
    -- The dungeon narrators who left the picker still tell their own dungeons, and still show under "Also of this place".
    local PR = TS.PICKER_ROSTER
    local function put(key, g)
        local n = TS.NARRATORS and TS.NARRATORS[key]
        if n and not set[key] then
            g = g or ((n.faction == "Horde" or n.faction == "Alliance") and n.faction or "Neutral")
            table.insert(groups[g], key)
            set[key] = g
        end
    end
    if PR then
        for _, g in ipairs(TS.RETELL_GROUPS) do for _, key in ipairs(PR[g] or {}) do put(key, g) end end
    else
        for _, key in ipairs(BANK.visiting) do put(key) end
    end
    for _, list in pairs(groups) do
        table.sort(list, function(a, b) return (TS.NARRATORS[a].name or a) < (TS.NARRATORS[b].name or b) end)
    end
    -- (0.45.12) the 0.45.8 voices that left the picker keep their visiting and rival framing when asked for by name
    -- (from "Also of this place", or a saved retell): voice is the roster plus those
    local voice = {}
    for k, g in pairs(set) do voice[k] = g end
    for _, key in ipairs(BANK.visiting or {}) do
        local n = TS.NARRATORS and TS.NARRATORS[key]
        if n and not voice[key] then voice[key] = (n.faction == "Horde" or n.faction == "Alliance") and n.faction or "Neutral" end
    end
    TS.retellRoster = { groups = groups, set = set, voice = voice }
    return TS.retellRoster
end

------------------------------------------------------------------------
-- The run's faction, for rivalry only (the planner's own self.faction default is left alone)
------------------------------------------------------------------------
-- Saved on every run since 0.45.8. An older save: the factions its members were recorded with, when they agree.
-- (A party shares one faction in this client: assumption, not verified on Forever.) Nothing recorded, or a
-- disagreement: unknown.
function TS:RunFaction(run)
    if not run then return nil end
    local f = run.faction
    if f == "Horde" or f == "Alliance" then return f end
    local seen
    for _, m in pairs(run.members or {}) do
        local mf = type(m) == "table" and m.faction
        if mf == "Horde" or mf == "Alliance" then
            if seen and seen ~= mf then return nil end
            seen = mf
        end
    end
    return seen
end

------------------------------------------------------------------------
-- Is this the narrator's own dungeon? (by canonical profile: Thrall is home in Ragefire through thrallRFC,
-- Magni in the Hall of Thanes through magniThanes)
------------------------------------------------------------------------
function Plan:retellIsHome(key)
    local n = TS.NARRATORS[key]
    if not n then return false end
    local prof = n.profile or key
    for k, e in pairs(TS.NARRATORS) do
        if (e.profile or k) == prof then
            for _, d in ipairs(e.dungeons or {}) do
                if TS:CanonicalDungeon(d) == self.canon or d == self.run.dungeon then return true end
            end
        end
    end
    return false
end

------------------------------------------------------------------------
-- Lines that assume whose side the company was on, or that belong to the narrator's own dungeon
------------------------------------------------------------------------
local SIDE = { "Horde", "Alliance", "Warchief", "Lok'tar", "Lok'Tar", "Throm%-ka", "For the Alliance" }
local OURS = { "%f[%a][Oo]ur%f[%A]", "%f[%a][Oo]urs%f[%A]" }
-- friendly hospitality a rival would not offer
local WARM = { "[Ff]irst round", "on the house", "round's on me", "drinks are on", "[Pp]roud of", "one of ours", "our own" }

local function guardPatterns(self)
    local pats = {}
    local att = self.retellAttitude
    -- (0.45.12) a new neutral picker voice borrows a factional library: nothing in it may take a side either
    local newNeutral = att == "neutral" and (TS.NARRATORS[self.narratorKey] or {}).picker
    if att == "rival" or att == "unknown" or newNeutral then
        for _, p in ipairs(SIDE) do pats[#pats + 1] = p end
        for _, p in ipairs(OURS) do pats[#pats + 1] = p end
    end
    if att == "rival" or att == "unknown" then for _, p in ipairs(WARM) do pats[#pats + 1] = p end end
    if self.retellMode == "visiting" then
        -- the narrator's own dungeons and the bosses they watch there
        local n = TS.NARRATORS[self.narratorKey] or {}
        local prof = n.profile or self.narratorKey
        local words = {}
        for k, e in pairs(TS.NARRATORS) do
            if (e.profile or k) == prof then for _, d in ipairs(e.dungeons or {}) do if type(d) == "string" then words[#words + 1] = d end end end
        end
        local base = TS.PROFILES[prof] or {}
        local function bossesOf(p)
            for _, b in ipairs(p.focus and p.focus.bosses or {}) do if type(b) == "string" then words[#words + 1] = b elseif type(b) == "table" and type(b.name) == "string" then words[#words + 1] = b.name end end
            for b, v in pairs(p.bosses or {}) do
                if type(b) == "string" then words[#words + 1] = b elseif type(v) == "string" then words[#words + 1] = v end
            end
        end
        bossesOf(base)
        for _, over in pairs(base.dungeon or {}) do bossesOf(over) end
        for _, w in ipairs(words) do
            -- (the current dungeon's own name is never a home word: a visitor names where the company went)
            if w ~= "" and w ~= self.dname and w ~= self.run.dungeon and w ~= self.canon then
                pats[#pats + 1] = w:gsub("[%^%$%(%)%%%.%[%]%*%+%-%?]", "%%%0")
            end
        end
    end
    return pats
end

local function bad(line, pats)
    if type(line) ~= "string" then return false end
    for _, p in ipairs(pats) do if line:find(p) then return true end end
    return false
end
TS.RetellLineBad = bad

-- a copy of a pool tree with the guarded lines left out; a list left empty is removed (the shared fallback answers)
local function filtered(t, pats)
    if type(t) ~= "table" then return t end
    if t[1] ~= nil then
        local keep = {}
        for _, x in ipairs(t) do
            if type(x) == "string" then
                if not bad(x, pats) then keep[#keep + 1] = x end
            elseif type(x) == "table" then
                -- a short-form telling: kept whole or not at all
                local any = false
                for _, v in pairs(x) do
                    if type(v) == "string" and bad(v, pats) then any = true end
                    if type(v) == "table" then for _, s in ipairs(v) do if bad(s, pats) then any = true end end end
                end
                if not any then keep[#keep + 1] = x end
            else
                keep[#keep + 1] = x
            end
        end
        return #keep > 0 and keep or nil
    end
    local r = {}
    for k, v in pairs(t) do r[k] = filtered(v, pats) end
    return r
end
TS.RetellFiltered = filtered

------------------------------------------------------------------------
-- Setting the voice up (called by chooseNarrator once the narrator is known)
------------------------------------------------------------------------
local SLOTS = { "open", "verdict", "deaths", "wipes", "sign" }
function Plan:applyRetell()
    self.retellMode, self.retellAttitude, self.retellGuard, self.retellOver = nil, nil, nil, nil
    self.retellPickerTold = nil
    TS.lastRetell, TS.lastPicker = nil, nil
    local want = self.opts and self.opts.narrator
    local key = self.narratorKey
    if not want or want ~= key or self.opts.shared then return end
    if not TS:RetellRoster().voice[key] then return end
    local n = TS.NARRATORS[key]
    local prof = n.profile or key
    self.runFaction = TS:RunFaction(self.run)
    self.retellMode = self:retellIsHome(key) and "home" or "visiting"
    self.retellAttitude = (not n.faction and "neutral") or (not self.runFaction and "unknown")
        or (self.runFaction == n.faction and "ally") or "rival"
    local over
    if self.retellAttitude == "rival" then over = TS.PROFILES[prof .. "_rival"] end
    if not over and self.retellMode == "visiting" then over = TS.PROFILES[prof .. "_visiting"] end
    local np = {}
    for k, v in pairs(self.np or {}) do np[k] = v end
    np.dungeon = nil
    if over then
        -- the mode's own lines only: home slots never mix into a visitor's or a rival's telling
        for _, s in ipairs(SLOTS) do np[s] = nil end
        for k, v in pairs(over) do np[k] = v end
        self.retellOver = true
    end
    if self.retellMode == "visiting" or self.retellAttitude == "rival" then
        -- judged by the run itself (finished / partial / nothing), not by the home objective; titles are generic
        np.focus, np.titles = nil, nil
    end
    -- a home boss line belongs to the narrator's own dungeon
    if self.retellMode == "visiting" then np.bosses = nil end
    local pats = guardPatterns(self)
    if #pats > 0 then
        self.retellGuard = pats
        -- the authored rival lines are written for this; everything inherited is checked
        for k, v in pairs(np) do
            if type(v) == "table" and not (self.retellAttitude == "rival" and over and over[k] == v) then
                np[k] = filtered(v, pats)
            end
        end
    end
    self.np = np
    self.serious = np.serious
    -- (for /ts diagnostics and the tests: how the last retell voice was set up)
    TS.lastRetell = { key = key, mode = self.retellMode, attitude = self.retellAttitude, runFaction = self.runFaction, over = self.retellOver or false }
end

-- the composer's library for this telling: the guarded lines left out of a copy (cached per voice and stance)
local libCache = setmetatable({}, { __mode = "k" })
function Plan:retellLib(lib)
    if not self.retellGuard or type(lib) ~= "table" then return lib end
    local id = (self.narratorKey or "?") .. "|" .. (self.retellMode or "") .. "|" .. (self.retellAttitude or "") .. "|" .. (self.canon or "")
    libCache[lib] = libCache[lib] or {}
    local c = libCache[lib][id]
    if not c then c = filtered(lib, self.retellGuard) or {}; libCache[lib][id] = c end
    return c
end
function Plan:retellPool(pool)
    if not self.retellGuard or type(pool) ~= "table" then return pool end
    return filtered(pool, self.retellGuard) or {}
end

------------------------------------------------------------------------
-- (0.45.12) The picker voice's own line (Data/PickerVoices.lua): one per telling, only when the saved run confirms
-- everything the line says. Nothing confirmed: no line (the beat is skipped). Never in a sealed or automatic telling.
--   visiting lines: a visitor of any stance but rival   rival lines: a rival only   either lines: a neutral voice
------------------------------------------------------------------------
-- the party's top interrupter (a guildmate when one ties), and how many casts they stopped
function Plan:pickerKicker()
    local best, bv = nil, 0
    for _, n in ipairs(self.names or {}) do
        local m = self.members[n]
        local k = m and m.stats and tonumber(m.stats.kicks) or 0
        if k > bv or (k == bv and k > 0 and best and self:isPug(best) and not self:isPug(n)) then best, bv = n, k end
    end
    return best, bv
end
-- a boss that wiped the party and was killed later (wipes on that boss)
function Plan:pickerComeback()
    local best
    for _, b in ipairs(self.run.bosses or {}) do
        local w = tonumber(b.wipes) or 0
        if b.killed and w > 0 and (not best or w < best) then best = w end
    end
    return best
end
function Plan:pickerGuildmates()
    local c = 0
    for _, n in ipairs(self.names or {}) do if not self:isPug(n) then c = c + 1 end end
    return c
end
-- is this line's premise confirmed? returns the line as it will be told, or nil
function Plan:pickerLine(e)
    local p, text = e.premise, e.text
    if e.guilds and self:pickerGuildmates() < 2 then return nil end
    if p == "interrupt" or p == "interrupt2" then
        local who, k = self:pickerKicker()
        if not who or k < (p == "interrupt2" and 2 or 1) then return nil end
        local m = self.members[who]
        if e.textM and not (m and (m.sex == 2 or m.sex == 3)) then return nil end   -- written "her": needs the recorded sex
        if e.textM and m.sex == 2 then text = e.textM end
        if self:isPug(who) then
            -- a pickup player's own deed: told by name, never as "your guildmate"
            if not text:find("[Yy]our guildmate") then return text, who end
            local first = TS.first(who)
            text = text:gsub("^Your guildmate", first):gsub("([%.!?] )Your guildmate", "%1" .. first):gsub("your guildmate", first)
        end
        return text, who
    elseif p == "wipekill" or p == "wipekill1" then
        local w = self:pickerComeback()
        if not w or (p == "wipekill1" and w ~= 1) then return nil end
        return text
    elseif p == "finished" then
        if self.finished ~= true or (self.kills or 0) == 0 then return nil end
        return text
    end
    return nil   -- a premise this build doesn't know: never told
end
function Plan:retellPickerBeat()
    if self.retellPickerTold ~= nil then return end
    self.retellPickerTold = false
    if not self.retellAttitude or self.opts.shared or self.focusMode then return end
    -- at home, a dungeon narrator keeps their own dungeon's lines
    if self.retellMode == "home" and self.retellAttitude ~= "rival" then return end
    local lines = TS.PICKER_LINES and TS.PICKER_LINES[self.narratorKey]
    if not lines then return end
    local att = self.retellAttitude
    local pool = {}
    for _, e in ipairs(lines) do
        local fits = (e.slot == "rival" and att == "rival") or (e.slot == "either" and att == "neutral")
            or (e.slot == "visiting" and att ~= "rival")
        if fits then
            local text, who = self:pickerLine(e)
            if text then pool[#pool + 1] = { text = text, who = who, e = e } end
        end
    end
    if #pool == 0 then return end
    local c = pool[math.floor(self.r() * #pool) + 1] or pool[1]
    if self:appendForeign({ whole = c.text }, "picker") > 0 then
        self.retellPickerTold = true
        TS.lastPicker = { key = self.narratorKey, label = c.e.label, premise = c.e.premise, slot = c.e.slot, who = c.who, text = c.text }
    end
end

------------------------------------------------------------------------
-- Install: Nalpak's and Cavindra's own middle lines over the shared mystic library; Shaw's two inherited lines
------------------------------------------------------------------------
local function addLines(node, add)
    for k, v in pairs(add) do
        if type(v) == "table" and v[1] ~= nil then
            node[k] = node[k] or {}
            local have = {}
            for _, x in ipairs(node[k]) do have[x] = true end
            -- the narrator's own lines first in the pool (the shared ones stay as the factual fallback)
            for i = #v, 1, -1 do if not have[v[i]] then table.insert(node[k], 1, v[i]) end end
        elseif type(v) == "table" then
            node[k] = node[k] or {}
            addLines(node[k], v)
        end
    end
end
function TS:ApplyRetellBank()
    if TS.retellApplied or not C then return end
    TS.retellApplied = true
    for key, add in pairs(BANK.middle or {}) do
        local n = TS.NARRATORS and TS.NARRATORS[key]
        local base = C.lib[key] or (n and C.lib[C.voiceLib[n.voice or ""] or ""])
        if base then
            local own = copy(base)
            own.short = nil   -- a borrowed library's short tellings stay its owner's
            addLines(own, add)
            C.lib[key] = own
        end
    end
    -- Shaw's copy of the cynic's library: the two lines that served the Horde
    local fix = BANK.shawFix
    local function swap(t)
        for k, v in pairs(t) do
            if type(v) == "table" and v[1] ~= nil then
                for i, x in ipairs(v) do
                    if type(x) == "string" then
                        if x:find("serve the Horde", 1, true) then v[i] = fix[1] end
                        if x:find("mention it to the Warchief", 1, true) then v[i] = fix[2] end
                    end
                end
            elseif type(v) == "table" then swap(v) end
        end
    end
    if fix and C.lib.shaw then
        if C.lib.shaw == C.lib.cynic or C.lib.shaw == C.lib.neeru then C.lib.shaw = copy(C.lib.shaw) end
        swap(C.lib.shaw)
    end
end
TS:ApplyRetellBank()
