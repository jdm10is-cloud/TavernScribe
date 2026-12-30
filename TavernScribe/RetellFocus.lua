-- TavernScribe 0.45.20: a focused Another Telling of Wailing Caverns for four picked voices (Nara, Nalpak, Shaw,
-- Tyrande). One person's deed carries the tale, the bosses get one breath, and each voice has its own way in or out:
--   Shaw (rival)     an agent in Ratchet and the loose brick in Old Town (how the news reached him)
--   Tyrande (rival)  a Sentinel on the ridge who saw only who went in and who came out
--   Nara (not rival) a safe-return close, only for a finished run with no one fallen
--   Nalpak           his own thanks when Mutanus the Devourer is recorded killed
-- Only an explicit pick of one of these voices for a recorded Wailing Caverns run changes anything. Every name, number
-- and outcome comes from the run record; the agent, the brick, the Sentinel and the scenery are invented framing.
-- Variants are drawn fresh each telling (no memory of earlier picks). The vote roll call is not told here.
local ADDON, TS = ...
local Plan = TS.NarrativePlan
local FORMS = TS.COMPOSE_FORMS
local Beat = TS.COMPOSE_BEATS
if not (Plan and FORMS and Beat) then return end

local VOICES = { nara = true, nalpak = true, shaw = true, tyrande = true }
local WORDS = { "one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten" }
local function word(n) return WORDS[n] or tostring(n) end
local function cap(s) return (s:gsub("^%l", string.upper)) end
local function fmt(n) return TS.FormatNumber and TS.FormatNumber(n) or tostring(n) end

local L = {}
TS.RETELL_FOCUS = L
-- [NUM] the company's size; [C]/[CHE]/[CHIS]/[CHIM] the central person; [NK] [NH] [NT] [ND] their recorded figures
L.open = {
    shaw = {
        -- (everyone went in and came out, and the run was finished)
        safe = { "Our man in Ratchet heard the story twice. First the Horde party bought a round over it. Then the same [NUM] argued about who owed for the ale. His note was under the loose brick in Old Town by morning, with the record folded inside." },
        any = { "The note was under the loose brick in Old Town, in the hand of our man in Ratchet. He had sat two stools down from a Horde party fresh out of Wailing Caverns and wrote down what they said. Then he got the record, because what they said and what happened are rarely the same.",
                "Our man in Ratchet doesn't drink, which is why he hears things. A Horde party came in off the Barrens road smelling of cavern water, and by morning his account of them was under the loose brick in Old Town." },
    },
    tyrande = {
        safe = { "My Sentinel counted [NUM] Horde going in. She stayed until dusk. [NUMCAP] came out.",
                 "A Sentinel on the ridge above the caverns marked [NUM] Horde at the mouth when the light was new. She was still there at dusk when the same [NUM] climbed out." },
        any = { "A Sentinel on the ridge counted [NUM] Horde going into the caverns. What happened below, she could not see. What follows is their own record, not her eyes.",
                "My Sentinel watched the cavern mouth from the ridge while [NUM] Horde went down into it. She saw nothing of the fighting. For that I have only the record they left." },
    },
}
L.deed = {
    kicks = { "[C] watched for the moment a spell began and ended it there. The casters below spent the run starting sentences [CHE] would not let them finish.",
              "Every caster in those tunnels learned to hate [C]'s timing. A hand would rise, a word would start, and [C] was already there." },
    heal = { "Most of the company's wounds ended up being [C]'s to answer. [C] worked through the whole descent with wet hands and a steady voice.",
             "[C] carried the heaviest work of the run: keeping everyone else in it." },
    tankSafe = { "[C] stood where the caverns hit hardest and kept standing there, boss after boss, with the water around [CHIS] boots.",
                 "The blows meant for the company found [C] first." },
    tank = { "The blows meant for the company found [C] first.",
             "[C] stood where the caverns hit hardest, up to [CHIS] boots in their water." },
    damage = { "When something in those tunnels needed to stop moving, it was usually [C] who stopped it.",
               "[C] set the pace of the fighting, and the things in the caverns could not keep up." },
}
L.payoff = {
    kicks = { "By the record, [NK] spells were cut off before they landed. Not one of those reached the company.",
              "The count says [NK]. That is [NK] spells that never got to finish." },
    healSafe = { "[NH] points of healing went out by the count, and nobody fell while [C] was working.",
                 "Nobody in the company fell. The count of [C]'s healing came to [NH]." },
    heal = { "The count of [C]'s healing came to [NH]. The caverns took a great deal, and [C] gave most of it back." },
    tankSafe = { "By the count [CHE] took [NT] in blows and walked out under [CHIS] own power." },
    tank = { "By the count [CHE] took [NT] in blows. The caverns tried hard to get past [CHIM]." },
    damage = { "The count had [C] at the top, [ND] in damage by the end." },
    damagePug = { "[C] came in as a stranger to the guild and finished at the top of the count, [ND] in damage." },
}
L.bosses = {
    all = { "[KILLSCAP] of the caverns' masters fell on the way through, [LAST] last.",
            "They went through all [KILLS] of them, down to [LAST]." },
    some = { "[KILLSCAP] of the caverns' masters fell before the company left. [LEFT] were still down there.",
             "They got as far as [LAST]. [LEFT] never saw them." },
}
L.close = {
    nara = { "All [NUM] came back up into the light with the cavern damp still in their cloaks. That is the best thing anyone can bring out of that place.",
             "Every one of them came home. I'll put the kettle on and not ask for more than that." },
    nalpak = { "Mutanus is dead. I have waited a long time to say that to someone who did it. Thank you.",
               "You brought down Mutanus. I will say it plainly, since there is no better way: thank you, all of you." },
}

-- the person who carries the tale: a guildmate's verified deed first; a stranger only for a clear standout
local function central(self, F)
    local list, pool = {}, {}
    for _, p in ipairs(F.list or {}) do
        if p.first and p.first ~= "" and p.m and not p.left then list[#list + 1] = p end
    end
    local function add(p, kind, w)
        if p and p.first then pool[#pool + 1] = { p = p, kind = kind, w = (p.pug and 0.5 or 1) * w } end
    end
    local kick, kickN = nil, 0
    for _, p in ipairs(list) do if (p.kicks or 0) >= 3 and p.kicks > kickN and not p.pug then kick, kickN = p, p.kicks end end
    add(kick, "kicks", 1.2)
    if F.healer and not F.healer.pug and (F.healer.heal or 0) > 0 then add(F.healer, "heal", 1) end
    if F.tank and not F.tank.pug and (F.tank.taken or 0) > 0 then add(F.tank, "tank", 1) end
    local top, second = nil, 0
    for _, p in ipairs(list) do if not top or (p.dmg or 0) > (top.dmg or 0) then top = p end end
    for _, p in ipairs(list) do if p ~= top and (p.dmg or 0) > second then second = p.dmg end end
    if top and (top.dmg or 0) > 0 then
        -- (a stranger carries the tale only when the count puts them clear of everyone: a third more than the next)
        if not top.pug then add(top, "damage", 0.8)
        elseif (top.dmg or 0) >= second * 1.33 then add(top, "damage", 1)
        else
            -- (a stranger near the top but not clear of it: the best guildmate's damage is the deed instead)
            local best
            for _, p in ipairs(list) do if not p.pug and (p.dmg or 0) > 0 and (not best or p.dmg > best.dmg) then best = p end end
            add(best, "damage", 0.8)
        end
    end
    if #pool == 0 then return nil end
    local total = 0
    for _, c in ipairs(pool) do total = total + c.w end
    local roll = self.r() * total
    for _, c in ipairs(pool) do roll = roll - c.w; if roll <= 0 then return c end end
    return pool[#pool]
end

-- is this telling one of the four, on a recorded Wailing Caverns run with something to tell?
function Plan:retellFocusSetup(T, F)
    self.rfocus = nil
    TS.lastRetellFocus = nil
    local key = self.narratorKey
    if not VOICES[key] or not self.retellAttitude or self.focusMode then return end
    if (self.canon or (TS.CanonicalDungeon and TS:CanonicalDungeon(self.run.dungeon))) ~= "Wailing Caverns" then return end
    if not F.recorded or (F.kills or 0) == 0 then return end
    local c = central(self, F)
    if not c then return end
    local n = #(F.list or {})
    local left = false
    for _, p in ipairs(F.list or {}) do if p.left then left = true end end
    local mutanus = false
    for _, b in ipairs(F.bosses or {}) do if b.killed and (b.name or ""):find("^Mutanus") then mutanus = true end end
    self.rfocus = { key = key, c = c, n = n, safe = F.deaths == 0 and not F.unfinished and not left and n > 0, mutanus = mutanus }
    T.central = c.p
    self.cform = "focusRetell"
    -- (for /ts diagnostics and the tests)
    TS.lastRetellFocus = { key = key, central = c.p.first, kind = c.kind, pug = c.p.pug or false, safe = self.rfocus.safe, mutanus = mutanus }
    return true
end

local function say(self, pool, m, extra)
    if not pool or #pool == 0 then return false end
    if self:emit("rf.line", m, extra, pool) then return true end
    -- (an authored line the editor turned down: kept whole when it fills)
    local line = self:fill(self:pick(pool), m, self:personTokens(self.cfacts, extra))
    return line ~= "" and not line:find("%[%u+%]") and self:appendForeign({ whole = line }, "rf") > 0
end
local function tokens(self)
    local r, F = self.rfocus, self.cfacts
    local p = r.c.p
    local st = p.m and p.m.stats or {}
    local t = { NUM = word(r.n), NUMCAP = cap(word(r.n)), NK = fmt(p.kicks or 0), NH = fmt(p.heal or 0), NT = fmt(p.taken or 0), ND = fmt(p.dmg or 0) }
    local killed, rest = {}, {}
    for _, b in ipairs(F.bosses or {}) do if b.killed then killed[#killed + 1] = b.name else rest[#rest + 1] = b.name end end
    t.LAST = killed[#killed]
    t.LEFT = #rest > 0 and TS.NarrativeHelpers.joinList(rest) or nil
    return t
end

-- the way in: how a rival voice heard of it, in place of the rival's usual opener
local baseOpen = Beat.open
function Beat.rfOpen(self, T, F)
    local r = self.rfocus
    local pools = r and self.retellAttitude == "rival" and L.open[r.key]
    if pools and self:RunFactionIs("Horde") then
        local pool = r.safe and r.n <= #WORDS and (self.r() < 0.6 and pools.safe) or pools.any
        if say(self, pool, nil, tokens(self)) then
            -- (the provenance is the whole opening: the rival's opener pool and the company count are not repeated)
            self.retellOpenTold = true
            return
        end
    end
    baseOpen(self, T, F)
end
function Plan:RunFactionIs(f) return (self.runFaction or TS:RunFaction(self.run)) == f end

function Beat.rfDeed(self, T, F)
    local r = self.rfocus
    local c, kind = r.c.p, r.c.kind
    local t = tokens(self)
    self:identityLine(c)
    local key = kind
    local dkey = (kind == "tank" and (c.deaths or 0) == 0) and "tankSafe" or kind
    say(self, L.deed[dkey], c.m, t)
    if kind == "heal" and r.safe then key = "healSafe" end
    if kind == "tank" and (c.deaths or 0) == 0 and not F.unfinished then key = "tankSafe" end
    if kind == "damage" and c.pug then key = "damagePug" end
    if not self:emit("payoff.rf", c.m, t, L.payoff[key]) then say(self, L.payoff[key], c.m, t) end
    self.ctold = self.ctold or {}
    self.ctold[c.n] = true
end

function Beat.rfBosses(self, T, F)
    local t = tokens(self)
    t.KILLS = word(F.kills); t.KILLSCAP = cap(word(F.kills))
    local pool = (t.LEFT and L.bosses.some) or (not F.unfinished and L.bosses.all) or nil
    if pool then say(self, pool, nil, t) end
    self.cset.adventureTold = true
end

-- the ending: the voice's own line when the run supports it, then the usual close (verdict, sign, rival mark)
function Beat.rfClose(self, T, F)
    local r = self.rfocus
    if r.key == "nara" and r.safe and self.retellAttitude ~= "rival" then say(self, L.close.nara, nil, tokens(self)) end
    if r.key == "nalpak" and r.mutanus then say(self, L.close.nalpak, nil, tokens(self)) end
    local tyr = r.key == "tyrande" and self.retellAttitude == "rival"
    if tyr and not F.unfinished then
        -- her judgment of a finished run is her own Elune line (the rival profile's), told first
        local elune = {}
        local v = self.np and self.np.verdict
        for _, pool in pairs(type(v) == "table" and v or {}) do
            for _, l in ipairs(type(pool) == "table" and pool or {}) do
                if type(l) == "string" and l:find("Elune", 1, true) then elune[#elune + 1] = l end
            end
        end
        table.sort(elune)
        if #elune > 0 and say(self, elune, nil, tokens(self)) then self.cset.verdict = true end
    end
    Beat.close(self, T, F)
    if self.retellRivalMark then self:retellRivalMark() end
    -- Tyrande's ending is both halves: her judgment of a finished run, then the watch order
    if tyr then
        local said = table.concat(self.cpara or {}, " ")
        local pool, has = self.np and self.np.sign or {}, false
        for _, l in ipairs(pool) do if type(l) == "string" and l ~= "" and said:find(l, 1, true) then has = true end end
        if not has then
            -- (her closing watch order, verbatim: the last words even when the editor would trim the passage)
            local watch
            for _, l in ipairs(pool) do if type(l) == "string" and l:find("Watch the roads", 1, true) then watch = l end end
            if watch and self:appendForeign({ whole = watch }, "sign") == 0 then
                for sentence in watch:gmatch("[^%.!?]+[%.!?]+") do self:append((sentence:gsub("^%s+", "")), "sign") end
            end
        end
    end
end

FORMS.focusRetell = { { "rfOpen", "setting" }, { "rfDeed" }, { "rfBosses" }, { "rfClose" } }
