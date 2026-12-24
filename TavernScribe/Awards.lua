-- TavernScribe: who earned which card.
-- Every member can earn cards: each person keeps their best 1-2, and a 3rd only if it is Rare or better.
-- Nobody gets a card just for showing up; every card is for something that really happened.
-- Whole-company cards: the best one, plus a second if it is Epic or better.
local ADDON, TS = ...

local HEALERS = { PRIEST = true, DRUID = true, SHAMAN = true, PALADIN = true }
local CHAIN = { { 75, "chain5" }, { 50, "chain4" }, { 35, "chain3" }, { 20, "chain2" }, { 10, "chain1" } }
local PULL = { { 20, "pull5" }, { 16, "pull4" }, { 12, "pull3" }, { 8, "pull2" }, { 5, "pull1" } }
TS.CHAIR_STEPS = { { 20, 5 }, { 10, 4 }, { 5, 3 }, { 2, 2 }, { 1, 1 } }
local STREAK = { { 30, "streak7" }, { 20, "streak6" }, { 15, "streak5" }, { 10, "streak4" }, { 8, "streak3" }, { 5, "streak2" }, { 3, "streak1" } }

local function fmt(n)
    n = math.floor(n or 0)
    local s = tostring(n)
    while true do
        local k
        s, k = s:gsub("^(-?%d+)(%d%d%d)", "%1,%2")
        if k == 0 then break end
    end
    return s
end
TS.FormatNumber = fmt
-- (0.40) for the narrow card backs: 171,864 -> "171.9k"; small numbers as they are
function TS.ShortNumber(n)
    n = tonumber(n) or 0
    if n >= 1000000 then return string.format("%.1fm", n / 1000000) end
    if n >= 10000 then return string.format("%.1fk", n / 1000) end
    return fmt(n)
end

-- the member with the highest value of a stat (ties: alphabetical, so every client agrees)
local function top(run, stat, filter)
    local who, best
    local names = {}
    for name in pairs(run.members) do names[#names + 1] = name end
    table.sort(names)
    for _, name in ipairs(names) do
        local m = run.members[name]
        local v = m.stats[stat] or 0
        if (not filter or filter(m)) and v > 0 and (not best or v > best) then who, best = name, v end
    end
    return who, best or 0
end

-- (0.41) every member tied for the highest value (alphabetical), and that value
local function tops(run, stat, filter)
    local best, names = 0, {}
    for name, m in pairs(run.members) do
        local v = m.stats[stat] or 0
        if (not filter or filter(m)) and v > 0 then
            if v > best then best, names = v, { name } elseif v == best then names[#names + 1] = name end
        end
    end
    table.sort(names)
    return names, best
end
-- (0.41) how far a person's number can be trusted for a card: "ok", "min" (a verified minimum: a card, but no
-- personal best) or nil (unverified: no card)
local function trust(run, name, stat)
    local s = TS.Reliability and TS:Reliability(run, name, stat)
    if s == "unverified" then return nil end
    if s == "min" then return "min" end
    return "ok"
end
TS.CardTrust = trust
-- was this member with the company at time t (unix seconds)? Unknown times count as present.
local function presentAt(m, t)
    if not t then return true end
    if m.joined and m.joined > t then return false end
    if m.left and m.left < t then return false end
    -- (0.41) away for a while and back again
    for _, a in ipairs(m.away or {}) do if a[1] and a[2] and t >= a[1] and t <= a[2] then return false end end
    return true
end
TS.PresentAt = presentAt
local function presentList(run, t)
    local list = {}
    for name, m in pairs(run.members) do if presentAt(m, t) then list[#list + 1] = name end end
    table.sort(list)
    return list
end

local function tier(list, n)
    for _, t in ipairs(list) do if n >= t[1] then return t[2] end end
end

-- How many times a card has been earned, across everyone we know (rarer wins ties)
local function timesEarned(cardId)
    local n = 0
    for _, p in pairs(TS.db.players) do
        for _, c in ipairs(p.cards or {}) do if c.c == cardId then n = n + 1 end end
    end
    return n
end

function TS:FirstTimeHere(run, name)
    local p = self:Player(name)
    if name ~= self.me and (not p or (p.runs or 0) == 0) then return false end -- we don't know their history
    for id, r in pairs(self.db.runs) do
        if id ~= run.id and r.dungeon == run.dungeon and r.members and r.members[name] then return false end
    end
    return true
end

-- How battered the gear got, in words (when the bill in gold isn't known)
function TS:WearWords(pct)
    pct = pct or 0
    if pct >= 75 then return "Fighting half naked"
    elseif pct >= 50 then return "More rivet than armor"
    elseif pct >= 25 then return "Armor held together with hope"
    end
    return "A few new dents"
end

------------------------------------------------------------------------
-- Test thresholds: a running, adjustable set of steps for the performance cards. A card's rarity is the
-- highest step its number reaches; under the first step there is no card. Amounts are for a level 60
-- character and scale with level (a level 30 needs half); counts (interrupts, dispels, totems) don't scale.
-- Adjust with /ts threshold <card> <1>,<2>,<3>,<4>,<5>; /ts thresholds lists them; /ts calibrate shows where
-- real results fall. Comedy and luck cards keep their own rarity.
------------------------------------------------------------------------
-- (0.41) proposed Blessed Are the Clean (0.41: Bane of Enchantments) steps, each side; used only once approved (settings.baneTiers)
TS.BANE_STEPS = { 8, 15, 30, 50, 80 }
-- (0.42) harder, provisional steps from the clean 0.41 results (Epic and Legendary especially). The first step (who
-- earns the card at all) is unchanged; only how rare it is got harder. Legendary needs
-- level 60 (below it, Epic is the cap). 0.41 steps, for the record: damage 150k/300k/600k/1M/1.6M, healing
-- 80k/160k/320k/550k/900k, tank 100k/200k/400k/700k/1.1M, windfury 5k/15k/35k/70k/125k, kicks 5/12/25/45/75,
-- dispels and purge 8/20/40/70/110, totems 100/150/225/325/450, pharmacy 3/6/12/20/35.
-- (0.43) the decided steps (user, Dec 4), all round numbers. Two kinds of card:
--   * level-scaled (damage, healing, damage taken, Windfury): the table below is the level-60 table. At 60 a card
--     that reaches the first step is at least Uncommon, and Legendary is reachable. Levels 1-59 use the same table
--     scaled by level/60 (never under a fifth), each step rounded to 5k, Epic the cap. Provisional until tested.
--   * counts (interrupts, cleanses, purges, totems, pharmacy): one flat table at every level, Legendary included.
-- 0.42 steps, for the record: damage 150k/450k/850k/1.5M/2.4M, healing 80k/280k/550k/1M/1.6M, tank
-- 100k/350k/650k/1.2M/1.9M, windfury 5k/40k/90k/180k/300k, kicks 5/18/35/60/100, dispels and purge 8/25/50/85/130,
-- totems 100/200/300/425/600, pharmacy 3/8/15/25/40.
-- (0.44.19) fixed steps (user, Dec 11): no run-length scaling, wider gaps as the rarity rises. 0.44.18 steps, for the
-- record: damage 150k/400k/700k/1M/1.5M, healing 100k/250k/450k/700k/1M, tank 100k/300k/600k/1M/1.5M, windfury
-- 20k/50k/100k/150k/250k, kicks 10/20/35/55/80 (raised by run length), dispels and purge 10/25/50/75/100.
TS.TEST_THRESHOLDS = {
    damage   = { 150000, 400000, 900000, 2000000, 3500000, scale = true },
    healing  = { 100000, 300000, 700000, 1500000, 2500000, scale = true },
    tank     = { 100000, 400000, 900000, 1800000, 3000000, scale = true },
    windfury = { 20000, 75000, 200000, 450000, 800000, scale = true },
    kicks    = { 10, 15, 35, 65, 110 },
    dispels  = { 10, 15, 30, 50, 80 },        -- (0.44.26) was 10/15/40/75/125
    purge    = { 10, 15, 40, 75, 125 },
    totems   = { 25, 75, 125, 200, 300 },    -- counted per run, not per minute
    pharmacy = { 3, 5, 10, 20, 30 },         -- potions, healthstones, bandages used in combat (not food or drink)
}
TS.LEGENDARY_LEVEL = 60
TS.STEPS_VERSION = "0.43"
local function round5k(x) return math.floor(x / 5000 + 0.5) * 5000 end
-- (0.43) a level-scaled card's steps below 60: the level-60 steps times level/60, rounded to 5k, rising
function TS.ScaledSteps(steps, level)
    local f = math.max(0.2, (level or 60) / 60)
    local out, last = {}, 0
    for i = 1, 5 do
        if steps[i] then
            local s = math.max(5000, round5k(steps[i] * f))
            if s <= last then s = last + 5000 end
            out[i], last = s, s
        end
    end
    return out
end
-- the steps a card is judged on at a level (what the number must reach)
function TS.StepsAt(card, steps, level)
    if (TS.TEST_THRESHOLDS[card] or {}).scale and (level or 60) < TS.LEGENDARY_LEVEL then return TS.ScaledSteps(steps, level) end
    return steps
end
-- the rarity a number reaches on given steps at a given level (0: below the first step).
-- Level-scaled cards: Uncommon at least at 60, Epic the cap below it. Counts: no level lock.
function TS.RarityOn(card, v, steps, level)
    level = level or 60
    local scaled = (TS.TEST_THRESHOLDS[card] or {}).scale
    local eff = TS.StepsAt(card, steps, level)
    local q = 0
    for i = 1, 5 do if eff[i] and v >= eff[i] then q = i end end
    if scaled and q > 0 then
        if level >= TS.LEGENDARY_LEVEL then q = math.max(2, q) elseif q >= 5 then q = 4 end
    end
    return q
end
-- (0.43.4) steps that differ by class: a Mage's Counterspell has a much longer cooldown than the other interrupts
TS.CLASS_STEPS = { kicks = { MAGE = { 5, 10, 15, 20, 30 } } }
function TS:Thresholds(card, class)
    local own = self.db.thresholds and self.db.thresholds[card]
    if own then return own end
    local cs = class and TS.CLASS_STEPS[card] and TS.CLASS_STEPS[card][class]
    return cs or TS.TEST_THRESHOLDS[card]
end
-- (0.44.24) steps by the kind of run (user, Dec 15, from MausBot's Warcraft Logs pull: 93 Onyxia runs, 38 Barrow
-- Deeps runs with half the bosses down or more, 150 dungeon runs). Provisional: the user will check them in play.
--   * Onyxia's Lair and Barrow Deeps: their own five steps for the cards listed; no level-60 Uncommon floor there,
--     so Common shows. Cards not listed (Onyxia: interrupts, cleanses, purges) and other raids (Hyjal Summit):
--     the table above, as before.
--   * dungeons below 56: damage, healing and damage taken (and Windfury at 39-46) have a fixed four-step table per
--     level bracket in place of the level/60 scaling (Epic the cap); interrupts, totems and consumables have their
--     own dungeon steps at any level below 56, Legendary included (counts are not level-locked). Levels 56-60 and
--     everything else: as before.
--   * a /ts threshold override still wins everywhere; a Mage's interrupt steps hold except in a raid with its own.
-- Reputation runs get nothing special (user's call).
-- (0.45.19) a step no number reaches: that rarity is withheld for the card (kept a number so saved steps still read)
TS.STEP_WITHHELD = 1000000000
TS.RAID_STEPS = {
    -- (0.44.28) Hyjal Summit (user, Dec 16): an entry raid, week 2, undergeared, not fully cleared, so the best so far
    -- (2.55M damage, 2.31M healing, 1.94M taken, 19 potions) lands Rare; Epic and Legendary wait for better gear
    hyjal = {
        damage   = { 700000, 1400000, 2200000, 3200000, 4500000 },
        healing  = { 600000, 1200000, 2000000, 2900000, 4000000 },
        tank     = { 500000, 1000000, 1700000, 2500000, 3500000 },
        windfury = { 10000, 25000, 50000, 100000, 160000 },
        -- (0.45.19) Common to Epic from the Dec 23 Warcraft Logs pull (30 Hyjal runs, best player per run, runs over
        -- 3x the median left out; p25 / p50 / p75 / p90). Provisional: the logs see every fight, the add-on only
        -- the fights it read. Legendary kept (kicks, pharmacy) or raised above the best run seen (dispels, 191).
        -- Totem Keeper tops out at Rare: placement volume isn't sustained support (no signal for that yet).
        kicks    = { 14, 20, 31, 37, 60 },
        dispels  = { 55, 81, 125, 146, 200 },
        purge    = { 10, 25, 60, 120, 200 },
        totems   = { 122, 178, 209, TS.STEP_WITHHELD, TS.STEP_WITHHELD },
        pharmacy = { 5, 8, 12, 16, 40 },
    },
    onyxia = {
        damage   = { 600000, 850000, 1150000, 1400000, 2250000 },
        healing  = { 275000, 400000, 575000, 700000, 1200000 },
        tank     = { 400000, 575000, 800000, 1100000, 2000000 },
        windfury = { 150000, 200000, 280000, 325000, 550000 },
        totems   = { 35, 45, 65, 80, 150 },
        pharmacy = { 2, 3, 4, 6, 10 },
    },
    barrow = {
        damage   = { 1700000, 2200000, 2450000, 2650000, 3600000 },
        healing  = { 1400000, 1700000, 2000000, 2450000, 3000000 },
        tank     = { 1050000, 1250000, 1550000, 1800000, 2500000 },
        windfury = { 245000, 400000, 475000, 525000, 825000 },
        kicks    = { 8, 11, 14, 20, 25 },
        dispels  = { 35, 50, 85, 110, 160 },
        purge    = { 8, 11, 13, 15, 18 },
        totems   = { 80, 110, 135, 170, 240 },
        pharmacy = { 5, 7, 8, 12, 28 },
    },
}
-- (0.44.27) the whole raid's Windfury Totem damage is a group total: these steps are for 20 players and scale with
-- the raid's size (0.6 of them in Onyxia's Lair)
TS.WF_RAID_STEPS = { 150000, 380000, 630000, 980000, 1500000 }
function TS.FillRaidWindfury(c, run)
    local total, by, shamans, n = 0, {}, {}, 0
    for name, m in pairs(run.members or {}) do
        n = n + 1
        local v = m.stats and m.stats.wf or 0
        if v > 0 then total = total + v; by[#by + 1] = { name, v } end
        if m.class == "SHAMAN" then shamans[#shamans + 1] = name end
    end
    table.sort(by, function(a, b) if a[2] ~= b[2] then return a[2] > b[2] end return a[1] < b[1] end)
    table.sort(shamans)
    local parts, names = {}, {}
    for i = 1, math.min(6, #by) do parts[i] = TS.first(by[i][1]) .. " " .. TS.FormatNumber(math.floor(by[i][2])) end
    for i, s in ipairs(shamans) do names[i] = TS.first(s) end
    local f = math.max(10, math.min(40, n)) / 20 * (TS.RunRaidKey(run) == "onyxia" and 0.6 or 1)
    local steps, q = {}, 0
    for i, s in ipairs(TS.WF_RAID_STEPS) do
        steps[i] = math.floor(s * f / 1000 + 0.5) * 1000
        if total >= steps[i] then q = i end
    end
    c.v = math.floor(total)
    c.st = TS.FormatNumber(c.v) .. " Windfury damage: " .. table.concat(parts, ", ")
    c.by = #names > 0 and ("The raid's shamans: " .. table.concat(names, ", ")) or "The raid's Windfury"
    c.with = shamans
    c.q, c.tq, c.wfRaid = math.max(1, q), true, true
    c.tv = table.concat(steps, "/") .. " wfraid"
    return c
end
-- (0.45.19) the name on a group card's ribbon: short enough to read ("Raid Shamans"); the full list of who shared
-- it stays on the back and in the tooltip
function TS.GroupRibbon(card)
    local by = card and card.by
    if not by then return "The whole company" end
    if by:find("^The raid's shamans") or by == "The raid's Windfury" then return "Raid Shamans" end
    return (by:gsub("^The shamans: ", ""))
end
-- a group card's own flavor line, turning with the run (saved with the card)
function TS.GroupQuote(c, run)
    local def = TS.CARDS[c.c]
    local pool = def and def.groupQuotes
    if not pool or #pool == 0 then return nil end
    return pool[TS.hash(tostring(run and run.id) .. ":" .. c.c .. ":group") % #pool + 1]
end
-- once: a saved raid's Windfury card that counted only one group is given the raid's total (old values kept on it)
function TS:RaidWindfuryFix()
    local db, fixed = self.db, 0
    if not db or db.wfRaidFix then return 0 end
    for id, run in pairs(db.runs or {}) do
        if TS.ClassRunIsRaid(run) and run.unnamedGiven and (run.unnamedGiven.wf or 0) > 0 then
            local card
            for _, ln in ipairs({ "cards", "recorded" }) do
                for _, c in ipairs(run[ln] or {}) do
                    if c.c == "windfury" and (not card or (c.v or 0) > (card.v or 0)) then card = c end
                end
            end
            if card then
                local new = TS.FillRaidWindfury({ c = "windfury" }, run)
                if new.v > (card.v or 0) then
                    local old = { v = card.v, st = card.st, q = card.q, tv = card.tv, by = card.by }
                    for _, p in pairs(db.players or {}) do
                        for _, pc in ipairs(p.cards or {}) do
                            if pc.c == "windfury" and pc.r == id and pc.st == old.st then
                                pc.wfOld = { v = pc.v, st = pc.st, q = pc.q, tv = pc.tv, by = pc.by }
                                pc.v, pc.st, pc.q, pc.tv, pc.by = new.v, new.st, new.q, new.tv, new.by
                            end
                        end
                    end
                    card.wfOld = old
                    card.v, card.st, card.q, card.tv, card.by = new.v, new.st, new.q, new.tv, new.by
                    fixed = fixed + 1
                end
            end
        end
    end
    db.wfRaidFix = fixed
    return fixed
end
TS:RegisterEvent("PLAYER_LOGIN", function(self) TS.Safe("wffix", self.RaidWindfuryFix, self) end)
-- (0.44.28) once: custom steps saved with /ts threshold beat every built-in table, so they are set aside
-- (kept in thresholdsOld); /ts threshold works as before afterwards
function TS:ResetOwnSteps()
    local db = self.db
    if not db or db.stepsReset then return nil end
    db.stepsReset = true
    local names = {}
    for card in pairs(db.thresholds or {}) do names[#names + 1] = card end
    table.sort(names)
    if #names > 0 then
        db.thresholdsOld, db.thresholds = db.thresholds, nil
        TS.Print("Your own card steps (" .. table.concat(names, ", ") .. ") were overriding the built-in ones and have been reset.")
    end
    return #names
end
TS:RegisterEvent("PLAYER_LOGIN", function(self) TS.Safe("stepsreset", self.ResetOwnSteps, self) end)
TS.RAID_MATCH = { { key = "hyjal", match = "hyjal" }, { key = "onyxia", match = "onyxia" }, { key = "barrow", match = "barrow deeps" } }
TS.DUNGEON_TABLE_MAX = 55
TS.DUNGEON_BRACKETS = {
    { lo = 1, hi = 26, damage = { 25000, 55000, 75000, 95000 }, healing = { 15000, 25000, 35000, 45000 }, tank = { 20000, 25000, 30000, 40000 } },
    { lo = 27, hi = 38, damage = { 75000, 115000, 150000, 175000 }, healing = { 30000, 40000, 55000, 75000 }, tank = { 30000, 40000, 50000, 65000 } },
    { lo = 39, hi = 46, damage = { 110000, 130000, 170000, 225000 }, healing = { 40000, 60000, 80000, 105000 }, tank = { 40000, 55000, 65000, 80000 },
      windfury = { 10000, 15000, 25000, 35000 } },
    { lo = 47, hi = 55, damage = { 320000, 360000, 430000, 500000 }, healing = { 120000, 170000, 225000, 275000 }, tank = { 110000, 155000, 200000, 225000 } },
}
-- counts in a dungeon below 56: the four new steps and the current Legendary step
TS.DUNGEON_COUNT_STEPS = { kicks = { 3, 6, 12, 20, 110 }, totems = { 30, 45, 65, 85, 300 }, pharmacy = { 1, 2, 3, 4, 30 } }
-- which raid table a run uses (nil: none of its own)
function TS.RunRaidKey(run)
    local name = run and type(run.dungeon) == "string" and run.dungeon:lower()
    if not name then return nil end
    for _, r in ipairs(TS.RAID_MATCH) do if name:find(r.match, 1, true) then return r.key end end
    return nil
end
-- a dungeon (5-man instance), not a raid or battleground. Old runs without an instance type: 5 or fewer listed.
function TS.RunIsDungeon(run)
    if not run or TS.RunRaidKey(run) then return false end
    if run.itype then return run.itype == "party" end
    local n = 0
    for _ in pairs(run.members or {}) do n = n + 1 end
    return n > 0 and n <= 5
end
function TS.DungeonBracket(level)
    for _, b in ipairs(TS.DUNGEON_BRACKETS) do if level >= b.lo and level <= b.hi then return b end end
    return nil
end
-- the steps a card is judged on in a run, and how: "raid" (own raid table, no floor), "dungeon" (own dungeon
-- table, no level scaling) or nil (the general table, read by TS.RarityOn as before). tag: saved with the award.
-- run may be nil (an old card whose run isn't saved here); then saved tag tells, else the general table.
function TS:RunSteps(card, class, run, level, tag)
    local own = self.db and self.db.thresholds and self.db.thresholds[card]
    if own then return own, nil, nil end
    level = level or 60
    local rk = run and TS.RunRaidKey(run)
    if not run and type(tag) == "string" then rk = tag:match("^raid:(%a+)$") end
    local rt = rk and TS.RAID_STEPS[rk] and TS.RAID_STEPS[rk][card]
    if rt then return rt, "raid", "raid:" .. rk end
    local cs = class and TS.CLASS_STEPS[card] and TS.CLASS_STEPS[card][class]
    if cs then return cs, nil, nil end
    local dungeon
    if run then dungeon = TS.RunIsDungeon(run) else dungeon = type(tag) == "string" and tag:match("^dng") ~= nil end
    if dungeon and level <= TS.DUNGEON_TABLE_MAX then
        local b = TS.DungeonBracket(level)
        if b and b[card] then return b[card], "dungeon", "dng:" .. b.lo .. "-" .. b.hi end
        if TS.DUNGEON_COUNT_STEPS[card] then return TS.DUNGEON_COUNT_STEPS[card], "dungeon", "dng" end
    end
    return TS.TEST_THRESHOLDS[card], nil, nil
end
-- the rarity on steps from TS:RunSteps: its own tables are read as they are (no scaling, no floor), with Epic
-- still the cap below 60 for the level-scaled cards; the general table exactly as TS.RarityOn reads it
function TS.RarityRun(card, v, steps, level, mode)
    if not mode then return TS.RarityOn(card, v, steps, level) end
    local q = 0
    for i = 1, 5 do if steps[i] and v >= steps[i] then q = i end end
    if q >= 5 and (TS.TEST_THRESHOLDS[card] or {}).scale and (level or 60) < TS.LEGENDARY_LEVEL then q = 4 end
    return q
end
-- the first step to earn the card at all, at a level
function TS.FirstStepRun(card, steps, level, mode)
    if not steps or not steps[1] then return nil end
    if mode then return steps[1] end
    return TS.StepsAt(card, steps, level)[1]
end
-- (0.44.8) The Shocker (interrupts): a long run offers more casts to cut off, so steps 2-5 are for a run of up to an
-- hour and grow with its length (minutes / 60, at most 3x), rounded up. The first step (earning the card at all) never
-- moves. The card still shows the true count; only the bar for each rarity rises. Applied when the card is awarded and
-- saved with it (c.tv), so cards already awarded keep their rarity.
-- (0.44.19) retired: every ladder is fixed. Kept (empty) so older saved steps still read.
TS.LENGTH_SCALED = {}
function TS.RunMinutes(run)
    if not run or not run.start then return 0 end
    return math.max(0, ((run.stop or TS.now()) - run.start) / 60)
end
function TS.LengthSteps(card, steps, minutes)
    if not TS.LENGTH_SCALED[card] or not steps then return steps end
    local f = math.min(3, math.max(1, (minutes or 0) / 60))
    if f <= 1 then return steps end
    local out, last = {}, 0
    for i = 1, 5 do
        if steps[i] then
            local s = i == 1 and steps[i] or math.ceil(steps[i] * f - 1e-9)
            if s <= last then s = last + 1 end
            out[i], last = s, s
        end
    end
    return out
end

-- (0.44.8) a combo card takes the place of the cards it is made of, for the same person in the same run:
-- Blessed Are the Clean shows both numbers, so The Cure-All and Power Stripped Away aren't given beside it.
-- Old saved data keeps every award; reading hides the duplicates (TS:VisibleCards), everywhere cards are counted.
TS.SUPERSEDED_BY = { dispels = "dispelboth", purge = "dispelboth" }
function TS:CardSuperseded(c, holder, run)
    local by = c and TS.SUPERSEDED_BY[c.c]
    if not by then return false end
    holder = holder or c.who
    if not holder or holder == "group" then return false end
    local runs = self.db and self.db.runs
    run = run or (c.r and runs and runs[c.r])
    if run then
        for _, o in ipairs(run.cards or {}) do if o.c == by and o.who == holder then return true end end
        for _, o in ipairs(run.recorded or {}) do if o.c == by and o.who == holder then return true end end
    end
    local rid = c.r or (run and run.id)
    local p = self.db and self.db.players and self.db.players[holder]
    if p and rid then
        for _, o in ipairs(p.cards or {}) do if o.c == by and o.r == rid then return true end end
    end
    return false
end
-- the cards of a list that are shown and counted (holder: whose list it is, for a player's own cards)
function TS:VisibleCards(list, holder, run)
    local out = {}
    for _, c in ipairs(list or {}) do if not self:CardSuperseded(c, holder, run) then out[#out + 1] = c end end
    return out
end

------------------------------------------------------------------------
-- (0.45.17) Role tiers for the tanking and healing cards: what the role did in the run, not its raw total.
--   Common    the role's work in at least 3 fights read, and a fifth or more of the company's total
--   Uncommon  carried it: 6+ fights read, in 60% or more of them, and half the company's total (shared fairly
--             when the company had more than one tank or healer, never under a quarter)
--   Rare      Uncommon, on a run verified finished with nobody dead
--   Epic      Rare under sustained pressure, from level 40 (the 40-49 bracket up). Not given yet:
--             TS.ROLE_PRESSURE_EPIC is empty until real 40+ runs calibrate it (/ts calibrate shows the numbers).
-- The raw totals stay on the backs. (0.45.18) The older total ladder no longer rates a newly given card, so a
-- large total can't step past these gates. A role-tiered card is never re-rated by that ladder afterward; older
-- saved cards (no rq) keep the old re-rating.
------------------------------------------------------------------------
TS.ROLE_TIER = { minFights = 3, commonShare = 0.20, carryFights = 6, carryCover = 0.60, carryShare = 0.50, shareFloor = 0.25 }
TS.ROLE_PRESSURE_EPIC = {}   -- e.g. [40] = { tank = { rate = dtps, share = 0.65 }, healing = { rate = hps, party = dtps } }
TS.ROLE_EPIC_LEVEL = 40
function TS:RoleTier(run, name, card)
    local m = run.members[name]
    if not m or not m.stats then return 0 end
    local st = m.stats
    local stat = card == "tank" and "taken" or "healOthers"
    local mine = tonumber(st[stat]) or 0
    local total, partyTaken, inRole = 0, 0, 0
    for n, o in pairs(run.members) do
        local os = o.stats or {}
        total = total + (tonumber(os[stat]) or 0)
        partyTaken = partyTaken + (tonumber(os.taken) or 0)
        local r = self:VoteRole(run, n)
        if (card == "tank" and r == "tank") or (card == "healing" and r == "healer") then inRole = inRole + 1 end
    end
    if mine <= 0 or total <= 0 then return 0 end
    local fights = tonumber(run.fightsRead) or tonumber(run.meterFights) or 0
    local roleFights = tonumber(card == "tank" and st.takenFights or st.healFights) or 0
    local share = mine / total
    local secs = run.roleSecs and tonumber(run.roleSecs.all) or 0
    local info = { f = roleFights, n = fights, sh = math.floor(share * 100 + 0.5), s = math.floor(secs + 0.5),
        rate = secs > 0 and math.floor(mine / secs * 10 + 0.5) / 10 or nil,
        pr = secs > 0 and math.floor(partyTaken / secs * 10 + 0.5) / 10 or nil, k = math.max(1, inRole) }
    local R = TS.ROLE_TIER
    local q = 0
    if TS.VoteRunIsRaid and TS.VoteRunIsRaid(run) then
        -- (0.45.19) a raid: several tanks and many healers, and the raid nearly always loses someone. A share of
        -- the whole raid can't rate them, and the whole raid's deaths shouldn't cap one tank.
        --   tank     Common: a raid tank candidate (1.5x the raid's median taken, a quarter of it melee) in most
        --            fights read; Uncommon: 3x the median, in 60% of the fights; Rare: Uncommon, the raid
        --            verified finished, and the tank never died
        --   healing  Common: a healer with half a fair share (the raid's healing split evenly among its healers);
        --            Uncommon: a full fair share in 60% of the fights; Rare: the same as the tank
        local minF = math.min(R.minFights, math.max(1, fights))
        local cover = fights > 0 and roleFights / fights or 0
        local alive = (tonumber(st.deaths) or 0) == 0
        if card == "tank" then
            local ok, med = TS.RaidTankCandidate(run, name)
            info.med = med and math.floor(med + 0.5) or nil
            if ok and roleFights >= minF then q = 1 end
            if q >= 1 and med and mine >= med * TS.RAID_TANK.carry and cover >= R.carryCover then q = 2 end
        else
            local fair = 1 / math.max(1, inRole)
            if self:VoteRole(run, name) == "healer" and roleFights >= minF and share >= fair * 0.5 then q = 1 end
            if q >= 1 and share >= fair and cover >= R.carryCover then q = 2 end
        end
        if q >= 2 and alive and self:RunFinished(run) == true then q = 3 end
    else
    if roleFights >= R.minFights and share >= R.commonShare then q = 1 end
    local need = math.max(R.shareFloor, R.carryShare / math.max(1, inRole))
    if q >= 1 and fights >= R.carryFights and roleFights / fights >= R.carryCover and share >= need then q = 2 end
    local deaths = 0
    for _, o in pairs(run.members) do deaths = deaths + (tonumber(o.stats and o.stats.deaths) or 0) end
    if q >= 2 and deaths == 0 and self:RunFinished(run) == true then q = 3 end
    end
    -- Epic: a known level of 40 or more, complete capture, and the bracket's calibrated pressure
    local lvl = tonumber(m.level)
    local marks = lvl and lvl >= TS.ROLE_EPIC_LEVEL and TS.ROLE_PRESSURE_EPIC[math.min(60, math.floor(lvl / 10) * 10)]
    local mk = marks and marks[card]
    if q >= 3 and mk and trust(run, name, card == "tank" and "taken" or "heal") == "ok" and not (run.meterMissing and next(run.meterMissing))
        and info.rate and info.rate >= (mk.rate or math.huge) and share >= (mk.share or 0) and (not mk.party or (info.pr or 0) >= mk.party) then
        q = 4
    end
    return q, info
end

-- the quality a card's number earns (nil: not a measured card, or the test thresholds are off; false: below the bar)
function TS:TestQuality(c, run)
    if self.db.settings.testThresholds == false then return nil end
    local m = c.who ~= "group" and run.members[c.who]
    local level = 60
    if m and m.level then level = m.level elseif run.members[self.me] then level = run.members[self.me].level or 60 end
    local base, mode, tag = self:RunSteps(c.c, m and m.class, run, level)
    local steps = TS.LengthSteps(c.c, base, TS.RunMinutes(run))
    if not steps or not c.v then return nil end
    c.lvl = level
    c.stepsUsed, c.stepsTag = base, tag
    local q = TS.RarityRun(c.c, c.v, steps, level, mode)
    return q > 0 and q or false
end

-- (0.44.10) the rarity a card is SHOWN at. Saved awards are never rewritten; a card whose family's ladder was made
-- harder (The Shocker, 0.44.8) is read against the current steps for its run's length, so an old award can show lower
-- than it was saved (never higher). Unknown run length: the base steps. Unknown class (a Mage's steps differ): as saved.
-- (0.44.19) every measured card (the performance ladders and the class cards with steps) is re-rated from its saved
-- number against today's fixed steps, up or down; the saved award and its date are never rewritten. A number now
-- under the first step shows Common. Unknown number: as saved. Interrupts with an unknown class (a Mage's steps
-- differ): as saved.
function TS:ShownQ(c, holder)
    if not c then return 1 end
    local def = TS.CARDS[c.c]
    local q = c.q or (def and def.quality) or 1
    -- (0.44.25) class cards a holder shares (House Special copies) are re-rated too
    local cd = TS.ClassCardDef and TS.ClassCardDef(c.c)
    -- (0.44.26) shared copies of measured cards are re-rated from their number too
    if c.uv and cd then return q end
    local v = tonumber(c.v) or TS.StatNumber(c)
    if not v then return q end
    -- a class card: its own flat steps (the fallback ladder when that is what it was judged on)
    if cd then
        if cd.fixed or not cd.steps then return q end
        -- a raid card: by the saved run, else the place the card names, else the steps the award saved
        local crun = c.r and self.db and self.db.runs and self.db.runs[c.r]
        local raid = false
        if crun then raid = TS.ClassRunIsRaid(crun)
        elseif c.dn and self.RaidTaleRaid and self:RaidTaleRaid(c.dn) then raid = true
        elseif type(c.tv) == "string" then
            raid = c.tv:find(" class raid", 1, true) ~= nil or c.tv:find("/345000 ", 1, true) ~= nil
        end
        local as = (crun and raid and crun) or (raid and { itype = "raid", dungeon = c.dn }) or nil
        local who = holder ~= "group" and (holder or c.who) or nil
        local steps = TS.ClassStepsFor(cd, as, who and self:CardLevel(c, who))
        if cd.castSteps and type(c.tv) == "string" and (c.tv:find(table.concat(cd.castSteps, "/", 1, 4), 1, true) == 1
            or c.tv:find(table.concat(cd.raidCastSteps, "/", 1, 4), 1, true) == 1) then
            steps = raid and cd.raidCastSteps or cd.castSteps
        end
        local now = 0
        for i = 1, 5 do if steps[i] and v >= steps[i] then now = i end end
        -- (0.45.17) a card held to a cap when it was given (Rare below level 40) stays under it
        if tonumber(c.qc) and now > tonumber(c.qc) then now = tonumber(c.qc) end
        return math.max(1, now)
    end
    -- (0.44.27) a raid's Windfury total carries its own group steps
    local wfs = c.c == "windfury" and type(c.tv) == "string" and c.tv:match("^([%d/]+) wfraid")
    if wfs then
        local n, now = 0, 0
        for x in wfs:gmatch("%d+") do n = n + 1; if v >= tonumber(x) then now = n end end
        return math.max(1, now)
    end
    if not TS.TEST_THRESHOLDS[c.c] then return q end
    -- (0.45.17) a role-tiered tanking or healing card: its rarity came from the role, not the total ladder
    if c.rq then return q end
    -- (0.44.28) an unverified award, or the experimental rarity switched off: the saved rarity, but never above
    -- what the card's own number reaches (another player's older add-on may have saved it higher)
    local capped = c.uv or self.db.settings.testThresholds == false
    holder = holder ~= "group" and (holder or c.who) or nil
    local run = c.r and self.db and self.db.runs and self.db.runs[c.r]
    local class
    if holder then
        local m = run and run.members and run.members[holder]
        local p = self.db and self.db.players and self.db.players[holder]
        class = (m and m.class) or (p and p.class)
    end
    -- (0.44.24) read against the run's own raid or dungeon table (the run, else the tag the award saved)
    local level = (holder and self:CardLevel(c, holder)) or 60
    local tag = type(c.tv) == "string" and c.tv:match(" (raid:%a+)") or (type(c.tv) == "string" and c.tv:match(" (dng[%d%-:]*)"))
    -- (0.44.28) a run not saved here (a shared card): the raid the card names picks the table
    local as = run or (c.dn and TS.RunRaidKey({ dungeon = c.dn }) and { dungeon = c.dn, itype = "raid" }) or nil
    local steps, mode = self:RunSteps(c.c, class, as, level, tag)
    if c.c == "kicks" and not class and mode ~= "raid" then return q end
    if not steps then return q end
    local now = math.max(1, TS.RarityRun(c.c, v, steps, level, mode))
    if capped then return math.min(q, now) end
    return now
end
-- a "New Tier" badge only holds while the card still shows the rarity it was celebrated at
function TS:ShownMark(c, holder, mk)
    if mk == "tier" and c and (c.q or 1) > self:ShownQ(c, holder) then return nil end
    return mk
end

-- (0.43) the level a holder earned a card at: their own level in that run (group cards too), else the level the
-- card saved when it was rated. Nil when nothing was saved: a level is never guessed. ("group": no one holder.)
function TS:CardLevel(card, holder)
    if not card or holder == "group" then return nil end
    local run = card.r and self.db and self.db.runs and self.db.runs[card.r]
    local m = run and holder and run.members and run.members[holder]
    if m and tonumber(m.level) then return tonumber(m.level) end
    local l = card.tv and tonumber(card.tv:match("@L(%d+)"))
    return l or tonumber(card.lvl)
end

-- What's new about a card for its holder, against what they earned before this run:
--   mark "first" (never earned this card or its family), "tier" (a higher rarity than ever), "best" (their best result)
--   prev: their previous best number; recent: how many of their last runs showed it; rest: shown too recently
function TS:CardNovelty(run, c)
    local holder = c.who == "group" and self.me or c.who
    local p = self.db.players[holder]
    local def = TS.CARDS[c.c]
    local fam = def and (def.ladder or c.c)
    -- two records: the actual personal best (every improvement), and the last one celebrated (shown with the tale).
    -- A routine best is showcased again only pbMinPct% over the last celebrated one, so small gains add up.
    local seenFam, bestQ, prev, celebrated = false, 0, nil, nil
    for _, o in ipairs(p and p.cards or {}) do
        local od = TS.CARDS[o.c]
        if o.r ~= run.id and od and (od.ladder or o.c) == fam and not o.sh then
            seenFam = true
            bestQ = math.max(bestQ, self:ShownQ(o, holder))
            -- a Legacy award (measured the old way) is history, not a record to beat
            if o.c == c.c and not self:IsLegacyCard(o, holder) and not o.uv then
                local v = TS.StatNumber(o)
                if v and (not prev or v > prev) then prev = v end
                if v and not o.rec and (not celebrated or v > celebrated) then celebrated = v end
            end
        end
    end
    local v = c.v or TS.StatNumber(c)
    local pct = tonumber(self.db.settings.pbMinPct) or 5
    if v and prev and v > prev and not c.lb then c.pb = true end -- an actual new personal best, shown or not (a minimum never is)
    if not seenFam then c.mark = "first"
    elseif (c.q or 1) > bestQ then c.mark = "tier"
    elseif c.pb and v >= (celebrated or prev) * (1 + pct / 100) then c.mark = "best" end
    c.prev = celebrated or prev
    c.actualPrev = prev
    -- shown in their last runs (the tales themselves, newest first, this run left out)
    local mine = {}
    for id, r in pairs(self.db.runs) do
        if id ~= run.id and r.members and r.members[holder] and (r.stop or 0) <= (run.stop or TS.now()) then mine[#mine + 1] = r end
    end
    table.sort(mine, function(a, b) return (a.stop or 0) > (b.stop or 0) end)
    local recent, last3 = 0, false
    for i = 1, math.min(5, #mine) do
        for _, o in ipairs(mine[i].cards or {}) do
            local od = TS.CARDS[o.c]
            if od and (od.ladder or o.c) == fam and (o.who == c.who) then
                recent = recent + 1
                if i <= 3 then last3 = true end
                break
            end
        end
    end
    c.recent = recent
    c.rest = last3 or recent >= 2
end

function TS:ComputeAwards(run)
    return TS.WithStoryNames(run and run.members, TS.ComputeAwardsInScope, self, run)
end
function TS:ComputeAwardsInScope(run)
    local cand = {}
    local function add(cardId, who, stat)
        local def = TS.CARDS[cardId]
        if def then
            local c = { c = cardId, who = who, q = def.quality, st = stat }
            cand[#cand + 1] = c
            return c
        end
    end
    local log = run.logOK
    local meter = run.logOK or run.meterOK   -- totals from the combat log or Blizzard's damage meter

    -- misfortune
    local dier, deaths = top(run, "deaths")
    if dier and deaths >= 2 then
        if run.dungeon == "Scholomance" then add("probation", dier, deaths .. " deaths") else add("floor", dier, deaths .. " deaths") end
    end
    local faller = top(run, "fall")
    if faller then add("gravity", faller, "fell to death") end
    local lava = top(run, "lava")
    if lava then add("lava", lava, "died in lava") end
    local breaker, cc = top(run, "cc")
    if breaker then add("collateral", breaker, cc .. (cc == 1 and " broken sheep" or " broken crowd controls")) end
    for name, m in pairs(run.members) do
        if (m.stats.rolls or 0) >= 3 and (m.stats.won or 0) == 0 then add("badluck", name, m.stats.rolls .. " rolls, none won") end
    end
    local fixer, loss = top(run, "durLoss")
    if fixer and loss >= 15 then
        local copper = run.members[fixer].stats.repairCopper
        add("repair", fixer, copper and ("Repair bill: " .. TS.Money(copper)) or TS:WearWords(loss))
    end

    -- glory and support
    -- (0.41) leadership cards go to every tied leader; a leader whose number is unverified means nobody can be
    -- said to have led, so that card isn't given. A verified minimum still earns its card (marked, never a best).
    local function leaders(cardId, stat, filter, label, statOf)
        local names, v = tops(run, stat, filter)
        if not meter or #names == 0 then return names, v end
        for _, n in ipairs(names) do if not trust(run, n, statOf or stat) then return {}, v end end
        for _, n in ipairs(names) do
            local c = add(cardId, n, fmt(v) .. label)
            if c then c.v = v; c.head = true; if trust(run, n, statOf or stat) == "min" then c.lb = true end end
        end
        return names, v
    end
    -- (0.45) damage and healing per second by role (RoleCards.lua); the older total cards only where those
    -- can't be judged (no one to compare with and no raid number)
    for _, m in pairs(run.members) do m.stats.healOthers = TS.HealForOthers and TS.HealForOthers(m) or m.stats.heal end
    local roleDmg, roleHeal = false, false
    if meter and self.AwardRoleCards then roleDmg, roleHeal = self:AwardRoleCards(run, add, trust, fmt) end
    local dmgNames, dmg
    if roleDmg then dmgNames, dmg = tops(run, "dmg") else dmgNames, dmg = leaders("damage", "dmg", nil, " damage") end
    local dmgWho = dmgNames[1]
    if not roleHeal then leaders("healing", "healOthers", function(m) return HEALERS[m.class] end, " healing", "heal") end
    -- the tanking card goes to whoever actually tanked the run (damage taken alone doesn't make a tank);
    -- (0.41) dying no longer rules it out: enduring the punishment is the deed
    if meter and TS.VoteRunIsRaid(run) then
        -- (0.45.19) a raid has several tanks: each raid tank candidate gets the card (rated by TS:RoleTier),
        -- the most taken heads it
        local tanks, most = {}, 0
        for name, m in pairs(run.members) do
            if self:VoteRole(run, name) == "tank" and trust(run, name, "taken") then
                tanks[#tanks + 1] = name
                most = math.max(most, m.stats.taken or 0)
            end
        end
        table.sort(tanks)
        for _, n in ipairs(tanks) do
            local v = run.members[n].stats.taken or 0
            local c = add("tank", n, fmt(v) .. " damage taken")
            if c then c.v = v; c.head = v == most or nil; if trust(run, n, "taken") == "min" then c.lb = true end end
        end
    else
        leaders("tank", "taken", function(m) return self:VoteRole(run, m.name or "") == "tank" end, " damage taken")
    end

    -- (0.41) interrupts, cleanses and purges: everyone whose own number reaches the card's first step earns it
    -- (with the test thresholds off, a developer setting, only the leader above the old minimum)
    local stepsOn = self.db.settings.testThresholds ~= false
    local function firstStep(cardId, level, class)
        local steps, mode = self:RunSteps(cardId, class, run, level)
        return TS.FirstStepRun(cardId, steps, level or 60, mode)
    end
    local function qualifiers(cardId, stat, trustStat, minOff, label)
        local out = {}
        if not meter then return out end
        if stepsOn then
            for name, m in pairs(run.members) do
                local v = m.stats[stat] or 0
                local need = firstStep(cardId, m.level, m.class)
                if need and v >= need and trust(run, name, trustStat) then out[#out + 1] = { name, v } end
            end
        else
            local names, v = tops(run, stat)
            if v >= minOff then for _, n in ipairs(names) do if trust(run, n, trustStat) then out[#out + 1] = { n, v } end end end
        end
        table.sort(out, function(x, y) if x[2] ~= y[2] then return x[2] > y[2] end return x[1] < y[1] end)
        for _, e in ipairs(out) do
            local c = add(cardId, e[1], label(e[1], e[2]))
            if c then
                c.v = e[2]
                -- (0.42) the top number (and anyone tied with it) heads this award: it's never left resting
                if e[2] == out[1][2] then c.head = true end
                if trust(run, e[1], trustStat) == "min" then c.lb = true end
            end
        end
        return out
    end
    local kickers = qualifiers("kicks", "kicks", "kicks", 3, function(_, v) return v .. " interrupts" end)
    local kicker, kicks = kickers[1] and kickers[1][1], kickers[1] and kickers[1][2] or 0
    -- (0.39) dispels in two kinds: afflictions cleansed from the company, and the enemy's enchantments stripped.
    for _, m in pairs(run.members) do
        local purged, cleansed, pBy, cBy, uBy = TS.DispelSplit(m.stats.dispelBy)
        -- (0.44.9) a player's cleansing totems count as their cleanses: every removal the combat log showed a totem we saw
        -- them drop perform on a party member (each tick that removed an aura; ticks that removed nothing aren't logged).
        -- Listed as "<aura> (totem)" so the split stays visible. Recomputed from the saved logs each time, never added twice.
        local tc = 0
        for aura, n in pairs(m.stats.totemCleanseBy or {}) do
            if type(n) == "number" and n > 0 then cBy = cBy or {}; cBy[aura .. " (totem)"] = n; tc = tc + n end
        end
        cleansed = cleansed + tc
        m.stats.totemCleansed = tc > 0 and tc or nil
        m.stats.cleansed, m.stats.purged, m.stats.cleanseBy, m.stats.purgeBy, m.stats.unknownDispelBy = cleansed, purged, cBy, pBy, uBy
        -- unfamiliar names, gathered for the catalogue
        if uBy and TS.db then
            TS.db.dispelUnknown = TS.db.dispelUnknown or {}
            for name, n in pairs(uBy) do
                local e = TS.db.dispelUnknown[name] or { n = 0, classes = {} }
                e.n = e.n + n; e.classes[m.class or "?"] = true; e.last = run.dungeon
                TS.db.dispelUnknown[name] = e
            end
        end
    end
    local function listOf(by)
        local parts = {}
        for spell, n in pairs(by or {}) do parts[#parts + 1] = { spell, n } end
        table.sort(parts, function(a, b) if a[2] ~= b[2] then return a[2] > b[2] end return a[1] < b[1] end)
        for i, pr in ipairs(parts) do parts[i] = pr[1] .. " " .. pr[2] end
        return #parts > 0 and (": " .. table.concat(parts, ", ")) or ""
    end
    -- (0.41) the individual cards stand on their own; (0.44.8) but when Blessed Are the Clean is earned it takes their place (below)
    qualifiers("dispels", "cleansed", "dispels", 5, function(n, v) return v .. " cleanses" .. listOf(run.members[n].stats.cleanseBy) end)
    qualifiers("purge", "purged", "dispels", 5, function(n, v) return v .. " stripped" .. listOf(run.members[n].stats.purgeBy) end)
    -- Blessed Are the Clean (0.41: Bane of Enchantments): both kinds in earnest. With the tiered rule switched on (settings.baneTiers, awaiting
    -- approval) each side must reach a step and the weaker side sets the rarity; otherwise 5 of each, Rare.
    local combo
    if meter then
        for name, m in pairs(run.members) do
            local cl, pu = m.stats.cleansed or 0, m.stats.purged or 0
            local weaker = math.min(cl, pu)
            local ok = trust(run, name, "dispels")
            local q
            if self.db.settings.baneTiers then
                for i, step in ipairs(TS.BANE_STEPS) do if weaker >= step then q = i end end
            elseif cl >= 5 and pu >= 5 then q = TS.CARDS.dispelboth and TS.CARDS.dispelboth.quality or 3 end
            if ok and q then
                local c = add("dispelboth", name, pu .. " stripped · " .. cl .. " cleansed")
                if c then
                    -- (0.43) its number is the total removed, both kinds (the rule still goes by each side)
                    c.v = pu + cl; c.q = q; c.fixedQ = true
                    if self.db.settings.baneTiers then c.tv = table.concat(TS.BANE_STEPS, "/") .. " weaker side" end
                    if ok == "min" then c.lb = true end
                    combo = combo or {}; combo[name] = true
                end
            end
        end
    end
    -- (0.44.8) the combo supersedes its parts for that person: The Cure-All and Power Stripped Away aren't given beside it
    if combo then
        for i = #cand, 1, -1 do
            local c = cand[i]
            if TS.SUPERSEDED_BY[c.c] == "dispelboth" and combo[c.who] then table.remove(cand, i) end
        end
    end
    -- Windfury Totem's extra swings, and my own totems
    local wfTotal, wfParts = 0, {}
    for name, m in pairs(run.members) do
        local v = m.stats.wf or 0
        if v > 0 then wfTotal = wfTotal + v; wfParts[#wfParts + 1] = { name, v } end
    end
    -- Best: the Windfury buff on each fighter said which shaman's totem it was (Auras.lua)
    local byBuff = false
    -- (0.44.27) in a raid the game only shows whose buff is on your own group of five, so per-shaman credit
    -- drops most of it: one card for the whole raid's total, shared by the shamans
    local raidWF = meter and wfTotal >= 500 and TS.ClassRunIsRaid(run) and ((run.unnamedGiven and run.unnamedGiven.wf) or 0) > 0
    if raidWF then
        byBuff = true
        local c = add("windfury", "group", "")
        if c then TS.FillRaidWindfury(c, run); c.qt = TS.GroupQuote(c, run) end
    elseif meter then
        local names = {}
        for name in pairs(run.members) do names[#names + 1] = name end
        table.sort(names)
        for _, name in ipairs(names) do
            local m = run.members[name]
            local g = m.stats.given and m.stats.given.wf or 0
            if g > 0 then byBuff = true end
            if g >= 500 then
                local to = {}
                for w, n in pairs(m.stats.givenTo and m.stats.givenTo.wf or {}) do to[#to + 1] = { w, n } end
                table.sort(to, function(a, b) if a[2] ~= b[2] then return a[2] > b[2] end return a[1] < b[1] end)
                local parts = {}
                for i = 1, math.min(5, #to) do parts[i] = TS.first(to[i][1]) .. " " .. fmt(to[i][2]) end
                local c = add("windfury", name, fmt(g) .. " Windfury damage: " .. table.concat(parts, ", "))
                if c then c.v = g; c.how = m.stats.givenHow and m.stats.givenHow.wf end
            end
        end
        local ids = {}
        for id, sh in pairs(run.sharedGiven or {}) do if sh.key == "wf" then ids[#ids + 1] = id; byBuff = true end end
        table.sort(ids)
        for _, id in ipairs(ids) do
            local sh = run.sharedGiven[id]
            if sh.amount >= 500 then
                local cs = {}
                for i, c in ipairs(sh.casters) do cs[i] = TS.first(c) end
                local c = add("windfury", "group", fmt(sh.amount) .. " Windfury damage")
                if c then c.by = "The shamans: " .. table.concat(cs, " and "); c.with = sh.casters; c.v = sh.amount; c.qt = TS.GroupQuote(c, run) end
            end
        end
    end
    if meter and wfTotal >= 500 and not byBuff then
        -- who dropped it, only from what was seen: confirmed casts, or the only shaman in the party.
        -- Two shamans with Windfury: the game can't say whose totem gave which swing, so they share it.
        local providers, shamans = {}, {}
        for name, m in pairs(run.members) do
            if m.class == "SHAMAN" then shamans[#shamans + 1] = name end
            if m.stats.wfCast or (m.stats.totemBy and (m.stats.totemBy["Windfury Totem"] or 0) > 0) then providers[#providers + 1] = name end
        end
        table.sort(providers); table.sort(shamans)
        if #providers == 0 and #shamans == 1 then providers = shamans end
        table.sort(wfParts, function(a, b) if a[2] ~= b[2] then return a[2] > b[2] end return a[1] < b[1] end)
        local parts = {}
        for i = 1, math.min(5, #wfParts) do parts[i] = TS.first(wfParts[i][1]) .. " " .. fmt(wfParts[i][2]) end
        local st = fmt(wfTotal) .. " Windfury damage: " .. table.concat(parts, ", ")
        if #providers == 1 then
            local c1 = add("windfury", providers[1], st)
            if c1 then c1.v = wfTotal end
        else
            -- shared by the shamans, or nobody confirmed (no names given)
            local names = {}
            for _, n in ipairs(providers) do names[#names + 1] = TS.first(n) end
            local c = add("windfury", "group", st)
            if c then
                c.by = #names >= 2 and ("The shamans: " .. table.concat(names, " and ")) or "The party's Windfury"
                c.qt = TS.GroupQuote(c, run)
                if #providers >= 2 then c.with = providers end
            end
        end
    end
    for name, m in pairs(run.members) do
        if (m.stats.totems or 0) >= ((self.db.settings.testThresholds == false) and 30 or 1) then
            local parts = {}
            for t, n in pairs(m.stats.totemBy or {}) do parts[#parts + 1] = { t:gsub(" Totem$", ""), n } end
            table.sort(parts, function(a, b) if a[2] ~= b[2] then return a[2] > b[2] end return a[1] < b[1] end)
            local list = {}
            for i = 1, math.min(6, #parts) do list[i] = parts[i][1] .. " " .. parts[i][2] end
            local c = add("totems", name, m.stats.totems .. " totems: " .. table.concat(list, ", "))
            if c then c.v = m.stats.totems end
        end
    end

    local pharm, used = top(run, "consum")
    if pharm and used >= ((self.db.settings.testThresholds == false) and 3 or 1) then
        local c = add("pharmacy", pharm, used .. " potions and the like")
        if c then c.v = used end
    end

    -- luck
    local goblin, won = top(run, "won")
    if goblin and won >= 2 then add("lootgoblin", goblin, won .. " rolls won") end
    for name, m in pairs(run.members) do
        if (m.stats.best or 0) >= 100 then add("natural100", name, "won with 100")
        elseif (m.stats.best or 0) >= 98 then add("lucky", name, "won with " .. m.stats.best) end
    end
    local dresser, pieces = top(run, "newGear")
    if dresser then
        local c = add("newthreads", dresser, pieces .. (pieces == 1 and " new piece" or " new pieces"))
        if c then c.v = pieces end
    end
    -- (0.44.19) pugs (outside the run's guild) never get Fresh Meat. A pug who comes back earns Pull Up a Chair,
    -- its rarity by the runs they shared with us before this one: 1 Common, 2 Uncommon, 5 Rare, 10 Epic, 20 Legendary
    for name, m in pairs(run.members) do
        local pug = run.guildName and name ~= self.me and m.guild ~= run.guildName
        if pug then
            local before = 0
            for id, r in pairs(self.db.runs) do if id ~= run.id and r.members and r.members[name] then before = before + 1 end end
            local q = tier(TS.CHAIR_STEPS, before)
            if q then
                local c = add("pullchair", name, before .. (before == 1 and " earlier run with the company" or " earlier runs with the company"))
                if c then c.v, c.q, c.fixedQ = before, q, true end
            end
        elseif self:FirstTimeHere(run, name) then
            add("freshmeat", name, "first recorded visit")
        end
    end

    -- the whole company
    -- (0.41) company cards go to the members who were actually there for the deed (c.party), where it's known
    local lastKill
    for _, b in ipairs(run.bosses) do if b.killed and b.t and (not lastKill or b.t > lastKill) then lastKill = b.t end end
    local totalDeaths = 0
    for _, m in pairs(run.members) do totalDeaths = totalDeaths + (m.stats.deaths or 0) end
    if (run.kills or 0) >= 1 and totalDeaths == 0 then
        local c = add("deathless", "group", "0 deaths")
        if c then
            c.party = presentList(run, lastKill)
            -- (0.45.17) Rare on a run verified finished, Uncommon otherwise; Epic finished with every known level
            -- 40 or more; Legendary only for a verified level-60 raid (Hyjal, Barrow Deeps, Onyxia) finished with
            -- every member's level known to be 60. An unknown level never counts as 60.
            local finished = self:RunFinished(run) == true
            local low, known = 60, true
            for _, mm in pairs(run.members) do
                local l = tonumber(mm.level)
                if not l then known = false elseif l < low then low = l end
            end
            local q = finished and 3 or 2
            if finished and known and low >= 40 then q = 4 end
            if finished and known and low >= 60 and run.itype == "raid" and TS.RunRaidKey(run) then q = 5 end
            c.q, c.fixedQ = q, true
            if not finished then c.st = "0 deaths, unfinished" end
        end
    end
    -- (0.41) only for a run verified as finished: an unknown last boss is no longer taken as success
    if (run.kills or 0) >= 1 and (run.wipes or 0) >= 3 and self:RunFinished(run) == true then
        local c = add("barely", "group", run.wipes .. " wipes")
        if c then c.party = presentList(run, lastKill) end
    end
    local chainCard = tier(CHAIN, run.bestChain or 0)
    if meter and chainCard then
        local c = add(chainCard, "group", run.bestChain .. (run.meterOK and " foes without a rest" or " kills without a rest"))
        if c and type(run.bestChainWho) == "table" and #run.bestChainWho > 0 then c.party = run.bestChainWho end
    end
    if run.bestPull and run.bestPull.n then
        local pullCard = tier(PULL, run.bestPull.n)
        -- the size of the largest fight is the whole company's: nothing shows who gathered the foes
        if meter and pullCard then
            local c = add(pullCard, "group", run.bestPull.n .. (run.bestPull.meter and " foes in one fight" or " kills in one fight"))
            if c and type(run.bestPull.party) == "table" and #run.bestPull.party > 0 then c.party = run.bestPull.party end
        end
    end
    for name, m in pairs(run.members) do
        local s = tier(STREAK, m.stats.bestStreak or 0)
        if log and s then add(s, name, m.stats.bestStreak .. " killing blows in a row") end
    end
    if run.dungeon == "The Deadmines" then
        for _, b in ipairs(run.bosses) do
            if b.killed and b.name == "Edwin VanCleef" then
                local c = add("captain", "group", "VanCleef defeated")
                if c then c.party = presentList(run, b.t) end
                break
            end
        end
    end

    -- secret combinations
    if meter and dmgWho and dier and dmgWho == dier and deaths >= 2 then add("glasscannon", dier, "most damage, most deaths") end
    if meter and run.bestPull and run.bestPull.n >= 12 and (run.bestPull.deaths or 0) == 0 then
        add("controlledchaos", "group", run.bestPull.n .. (run.bestPull.meter and " foes, nobody fell" or " kills, nobody fell"))
    end
    local looter, loot = top(run, "loot")
    if dier and looter == dier and deaths >= 2 and loot >= 2 then add("luckyidiot", dier, "most deaths, most loot") end
    -- (0.41) every boss won back after 2+ wipes, each with who was there for its kill; one card holds them all, and
    -- each holder's copy lists only the comebacks they were there for (ApplyRun)
    local comebacks = {}
    for _, b in ipairs(run.bosses) do
        if b.killed and (b.wipes or 0) >= 2 then
            comebacks[#comebacks + 1] = { boss = b.name, wipes = b.wipes, t = b.t, party = presentList(run, b.t) }
        end
    end
    if #comebacks > 0 then
        local first = comebacks[1]
        local label = first.boss .. " after " .. first.wipes .. " wipes"
        if #comebacks > 1 then label = label .. " (and " .. (#comebacks - 1) .. " more)" end
        local c = add("comeback", "group", label)
        if c then
            c.boss, c.wipes, c.killT = first.boss, first.wipes, first.t
            c.events = comebacks
            local union, seen = {}, {}
            for _, e in ipairs(comebacks) do for _, n in ipairs(e.party) do if not seen[n] then seen[n] = true; union[#union + 1] = n end end end
            table.sort(union)
            c.party = union
        end
    end

    -- (0.44.12) class cards (ClassCards.lua): their own flat steps, rarity set there
    if self.ClassCardAwards then TS.Safe("classcards", self.ClassCardAwards, self, run, add, meter) end

    -- the test thresholds: a performance card's rarity is what its number reaches (and below the first step,
    -- no card at all); every result is kept for /ts calibrate either way
    local kept = {}
    for _, c in ipairs(cand) do
        c.mv = TS.MEASURE[c.c]
        local q
        if not c.wfRaid then q = self:TestQuality(c, run) end
        -- (0.45.17, 0.45.18) tanking and healing: the role tier alone (participation, share, completion, deaths,
        -- pressure). The total ladder no longer raises it. Judged once here and kept as given
        if (c.c == "tank" or c.c == "healing") and c.who ~= "group" and meter then
            local rq, info = self:RoleTier(run, c.who, c.c)
            c.pm = info
            if (rq or 0) > 0 then q = rq; c.rq = 1 else q = false end
        end
        if c.wfRaid then
            c.wfRaid = nil
            kept[#kept + 1] = c
        elseif q == false then
            -- below the bar: no card
        else
            if q then
                c.q = q; c.tq = true
                -- the steps it was judged by, kept with the award (later changes never alter it)
                local hm = c.who ~= "group" and run.members[c.who]
                local steps = c.stepsUsed or self:Thresholds(c.c, hm and hm.class) or {}
                c.tv = table.concat(steps, "/") .. "@L" .. tostring(c.lvl or "?") .. (c.stepsTag and (" " .. c.stepsTag) or "")
                c.stepsUsed, c.stepsTag = nil, nil
                -- (0.44.8) a length-scaled card also keeps the steps it was actually judged on, and the run's length
                if TS.LENGTH_SCALED[c.c] then
                    local mins = TS.RunMinutes(run)
                    local eff = TS.LengthSteps(c.c, steps, mins)
                    if eff ~= steps then c.tv = c.tv .. " len" .. math.floor(mins + 0.5) .. "m=" .. table.concat(eff, "/") end
                end
            end
            kept[#kept + 1] = c
        end
    end
    cand = kept
    -- (0.45.19) a class card's top number heads it, as the measured awards do: never left resting
    local classTop = {}
    for _, c in ipairs(cand) do
        if c.who ~= "group" and TS.ClassCardDef and TS.ClassCardDef(c.c) and tonumber(c.v) then
            classTop[c.c] = math.max(classTop[c.c] or 0, tonumber(c.v))
        end
    end
    for _, c in ipairs(cand) do
        if classTop[c.c] and c.who ~= "group" and tonumber(c.v) == classTop[c.c] then c.head = true end
    end
    -- what makes each one worth showing now: a first, a new tier, a personal best (see CardNovelty)
    for _, c in ipairs(cand) do self:CardNovelty(run, c) end
    -- pick: per person, the most noteworthy first (a first discovery, a new tier, a personal best, then quality),
    -- a card shown in their last few runs without anything new about it rests (it's recorded, not showcased)
    local rarity = {}
    for _, c in ipairs(cand) do rarity[c.c] = rarity[c.c] or timesEarned(c.c) end
    local function score(c)
        return (c.mark == "first" and 6 or c.mark == "tier" and 5 or c.mark == "best" and 4 or 0) + (c.q or 1) - (c.recent or 0) * 1.5
    end
    table.sort(cand, function(a, b)
        local sa, sb = score(a), score(b)
        if sa ~= sb then return sa > sb end
        if a.q ~= b.q then return a.q > b.q end
        if rarity[a.c] ~= rarity[b.c] then return rarity[a.c] < rarity[b.c] end
        return TS.hash(run.id .. a.c .. a.who) < TS.hash(run.id .. b.c .. b.who)
    end)
    -- Showcase, in passes (rarity, novelty and the story's need are three different things):
    --   1. guaranteed: a first discovery, a new rarity tier, a celebrated personal best, any Epic or Legendary
    --   2. everyone with a card of their own gets one, before anyone gets a second (no participation cards: only
    --      what they earned, and nothing resting)
    --   3. the company's own card
    --   4. the rest by worth, two each (a third if Rare or better); routine cards shown in recent runs rest
    -- No hard limit on how many: the tale's card strip pages.
    -- (0.45.13) one damage-rate card a person, except the role's leader: the top boss (or trash) DPS is always
    -- shown, even beside its holder's other damage card. Sparing it let a lower number pass as the best in the tale.
    local bestRate, leadsRate = {}, {}
    for _, c in ipairs(cand) do
        if (c.c == "bringdown" or c.c == "cleansweep") and c.head then leadsRate[c.who] = true end
    end
    for _, c in ipairs(cand) do
        if (c.c == "bringdown" or c.c == "cleansweep") and not c.head then
            local o = bestRate[c.who]
            if leadsRate[c.who] then c.spare = true
            elseif not o then bestRate[c.who] = c
            elseif (c.q or 1) > (o.q or 1) then o.spare = true; bestRate[c.who] = c
            else c.spare = true end
        end
    end
    local picked, count, seen, chosen = {}, {}, {}, {}
    run.recorded = {}
    local function bucketOf(c) return c.by and "shared" or c.who end
    local function take(c)
        chosen[c] = true
        picked[#picked + 1] = c
        local b = bucketOf(c)
        count[b] = (count[b] or 0) + 1
    end
    local unique = {}
    for _, c in ipairs(cand) do
        local key = c.c .. "|" .. c.who
        if not seen[key] then
            seen[key] = true
            -- (0.45.6) a Common role card says its holder was well below the others in the role: kept in the
            -- collection, not shown with the tale (a public grade). Alone in the role it can still show.
            local low = TS.CARDS[c.c] and TS.CARDS[c.c].rate and (c.q or 1) <= 1 and c.rk and (c.rk.n or 0) > 0
            if c.spare or low then c.spare = nil; c.rec = true; run.recorded[#run.recorded + 1] = c else unique[#unique + 1] = c end
        end
    end
    -- (0.45.19) at most three copies of one card in a tale (a raid gave thirty Clean Sweeps): the three strongest
    -- (rarity, then number) stay, the rest are recorded, so their holders get their next card instead
    local CAP = TS.TALE_COPY_CAP or 3
    do
        local by, keep = {}, {}
        for _, c in ipairs(unique) do
            if c.who ~= "group" then by[c.c] = by[c.c] or {}; table.insert(by[c.c], c) end
        end
        local over = {}
        for id, list in pairs(by) do
            if #list > CAP then
                table.sort(list, function(a, b)
                    if (a.q or 1) ~= (b.q or 1) then return (a.q or 1) > (b.q or 1) end
                    if (tonumber(a.v) or 0) ~= (tonumber(b.v) or 0) then return (tonumber(a.v) or 0) > (tonumber(b.v) or 0) end
                    return tostring(a.who) < tostring(b.who)
                end)
                for i = CAP + 1, #list do over[list[i]] = true end
            end
        end
        for _, c in ipairs(unique) do
            if over[c] then c.rec = true; run.recorded[#run.recorded + 1] = c else keep[#keep + 1] = c end
        end
        unique = keep
    end
    -- (0.42) and the run's leader on each measured award (most damage, healing, damage tanked; most interrupts,
    -- cleanses, purges): resting hid the real leader while a smaller number was shown in its place
    for _, c in ipairs(unique) do
        if c.mark == "tier" or c.mark == "best" or (c.q or 1) >= 4 or c.head then take(c) end
    end
    -- first discoveries are guaranteed too, up to three a person in one tale (in someone's first runs nearly
    -- everything is a first; the rest are recorded, and show as New in the collection)
    for _, c in ipairs(unique) do
        if not chosen[c] and c.mark == "first" and (count[bucketOf(c)] or 0) < (c.who == "group" and 2 or 3) then take(c) end
    end
    for _, c in ipairs(unique) do
        if not chosen[c] and c.who ~= "group" and not c.by and (count[c.who] or 0) == 0 and not c.rest then take(c) end
    end
    for _, c in ipairs(unique) do
        if not chosen[c] and c.who == "group" and (count.group or 0) == 0 and not c.rest then take(c) end
    end
    for _, c in ipairs(unique) do
        if not chosen[c] then
            local b = bucketOf(c)
            local n = count[b] or 0
            local limit = (c.who == "group") and 1 or 2
            if not c.rest and (n < limit or (n == limit and c.q >= (c.who == "group" and 4 or 3))) then take(c) end
        end
    end
    -- (0.44.19) Bear Necessities (Frenzied Regeneration) is shown beside its holder's damage-taken card, never
    -- crowded out by it: Bear Rug's back no longer carries the self-healing
    local tanked = {}
    for _, c in ipairs(picked) do if c.c == "tank" then tanked[c.who] = true end end
    for _, c in ipairs(unique) do
        if not chosen[c] and c.c == "k_bearneeds" and tanked[c.who] then take(c) end
    end
    -- (0.45.6) the company's deathless run is always shown, once, under the tale
    for _, c in ipairs(unique) do
        if not chosen[c] and c.c == "deathless" then take(c) end
    end
    for _, c in ipairs(unique) do
        if not chosen[c] then c.rec = true; run.recorded[#run.recorded + 1] = c end
    end
    -- people first (in the order they earned their best card), the whole company last
    local order = {}
    for i, c in ipairs(picked) do order[c] = i end
    table.sort(picked, function(a, b)
        if (a.who == "group") ~= (b.who == "group") then return b.who == "group" end
        return order[a] < order[b]
    end)
    -- (0.45.19) copies of one card in the same tale each get their own flavor line (TS.CARD_QUOTE_POOL)
    if TS.AssignCopyQuotes then TS.AssignCopyQuotes(run, picked) end
    -- (0.43.1) a sealed tale's Shiny uses the fixed default chance, never a personal setting
    local chance = self.sealingShiny or math.max(2, tonumber(self.db.settings.shinyChance) or 50)
    for _, c in ipairs(picked) do
        if TS.hash(run.id .. ":" .. c.c .. ":" .. c.who .. ":shiny") % chance == 0 then c.s = true end
    end
    return picked
end
