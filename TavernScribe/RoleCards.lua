-- TavernScribe: role cards (0.45.0). Damage and healing per second, compared with the others in the same role.
--   Bring It Down  damage per second on bosses
--   Clean Sweep    damage per second between bosses (every fight, when bosses can't be told apart)
--   Everyone's Upright  healing done to others per second
-- Green, Blue and Purple compare you with the others in your role (you are left out of their average).
-- Orange: a fixed raid number, or standing far above the rest and close to that number.
local ADDON, TS = ...

local I = "Interface\\Icons\\"
TS.CARDS.bringdown = { title = "Bring It Down", label = "Damage per second on bosses", quality = 2, rate = true, kind = "glory",
    icon = I .. "Ability_Warrior_Savageblow", quote = "The floor shook when it fell. So did the mugs upstairs." }
TS.CARDS.cleansweep = { title = "Clean Sweep", label = "Damage per second", quality = 2, rate = true, kind = "glory",
    icon = I .. "Ability_Warrior_Cleave", quote = "Somebody had to tidy up." }
TS.CARDS.upright = { title = "Everyone's Upright", label = "Healing per second on others", quality = 2, rate = true, kind = "support",
    icon = I .. "Spell_Holy_PrayerOfHealing02", quote = "They're upright. You're welcome." }

-- Legendary per second at level 60, from public Barrow Deeps, Hyjal and Onyxia logs (about the top 3% of players)
TS.ROLE_MARKS = {
    hyjal  = { bringdown = 680, cleansweep = 650, upright = 500 },
    barrow = { bringdown = 750, cleansweep = 600, upright = 530 },
    onyxia = { bringdown = 660, cleansweep = 600, upright = 310 },
}
-- (0.45.19) flat steps for a level-60 raid, where the raid's own spread can't tell a good night from a great one:
-- { Rare, Epic, Legendary } per second (nil: no Legendary). Below Rare, the spread rule decides, up to Uncommon.
-- Trial values from the Onyxia run of 2026-12-22 (Inferred, to calibrate).
TS.ROLE_TIERS = {
    onyxia = { bringdown = { 400, 650, 750 }, cleansweep = { 90, 140 } },
    -- (0.45.19) Hyjal, from 15 public Hyjal logs with boss and trash time apart (wcl/rich.json, Dec 16 pull;
    -- 192 damage dealers, 71 healers): Rare p75, Epic p90, Legendary p97 of all players, each on the card's own
    -- number (boss damage / boss seconds, trash damage / trash seconds, healing for others / all seconds).
    -- Provisional until the add-on's own fight records (TS.FightExport) are matched against them.
    hyjal = { bringdown = { 580, 630, 680 }, cleansweep = { 530, 590, 650 }, upright = { 390, 470, 500 } },
}
-- (0.45.19) Legendary only on a finished run (a completed level-60 raid); unfinished, a Legendary number shows Epic
function TS.RoleTierQ(v, tiers, others, unfinished)
    if v >= (tiers[3] or math.huge) then return unfinished and 4 or 5 end
    if v >= tiers[2] then return 4 end
    if v >= tiers[1] then return 3 end
    return math.min(2, TS.RoleRarity(v, others))
end
local MIN_SECS = { all = 60, boss = 20, trash = 60 }

------------------------------------------------------------------------
-- Which fights were bosses: the meter's newest fight when a boss encounter ends
------------------------------------------------------------------------
function TS:MarkBossFight(run)
    local id = self.MeterNewest and self:MeterNewest()
    if id then
        run.bossFights = run.bossFights or {}
        run.bossFights[(run.meterEpoch or 1) .. ":" .. id] = true
    else
        run.splitUnsure = true   -- the game hid the list: no boss/between split for this run
    end
end
TS:RegisterEvent("ENCOUNTER_END", function(self)
    if self.run and self:MeterAvailable() then self:MarkBossFight(self.run) end
end)

-- after each meter total: the seconds fought and the damage done on bosses
local applyMeter = TS.ApplyMeter
function TS:ApplyMeter(run)
    applyMeter(self, run)
    if not run.meter then return end
    local secs, boss, dmg, dmgBoss = 0, 0, {}, {}
    for key, fight in pairs(run.meter) do
        local dur = type(fight.dur) == "number" and fight.dur or 0
        local isBoss = run.bossFights and run.bossFights[key]
        secs = secs + dur
        if isBoss then boss = boss + dur end
        if dur > 0 then
            for name, f in pairs(fight.members) do
                dmg[name] = (dmg[name] or 0) + (f.dmg or 0)
                if isBoss then dmgBoss[name] = (dmgBoss[name] or 0) + (f.dmg or 0) end
            end
        end
    end
    run.roleSecs = { all = secs, boss = boss, trash = secs - boss }
    for name, m in pairs(run.members) do
        m.stats.dmgTimed = math.floor(dmg[name] or 0)
        m.stats.dmgBoss = math.floor(dmgBoss[name] or 0)
    end
end

------------------------------------------------------------------------
-- The rarity of a rate against the others in the role
------------------------------------------------------------------------
function TS.RoleRarity(v, others, mark)
    if mark and v >= mark then return 5 end
    local n = #others
    if n == 0 then return 1 end
    local sum = 0
    for _, x in ipairs(others) do sum = sum + x end
    local mean = sum / n
    if mean <= 0 then return 1 end
    local lead = v / mean - 1
    local close = mark and v >= 0.9 * mark
    if n >= 4 then
        local var = 0
        for _, x in ipairs(others) do var = var + (x - mean) ^ 2 end
        local sd = math.sqrt(var / n)
        local z = sd > 0 and (v - mean) / sd or (lead > 0 and 9 or (lead < 0 and -9 or 0))
        if close and z >= 2.5 and lead >= 0.6 then return 5 end
        if z >= 1 and lead >= 0.15 then return 4 end
        if lead >= 0 then return 3 end
        if z >= -0.75 and lead >= -0.30 then return 2 end
        return 1
    end
    if close and n >= 2 and lead >= 1 then return 5 end
    if n >= 2 and lead >= 0.25 then return 4 end
    if lead >= 0 then return 3 end
    if lead >= -0.25 then return 2 end
    return 1
end

-- the smallest number that would have earned the next color (nil: none within reach of the rule)
local function nextAt(v, q, others, mark)
    if q >= 5 then return nil end
    local hi = math.max(mark or 0, v)
    for _, x in ipairs(others) do hi = math.max(hi, x * 4) end
    if TS.RoleRarity(hi, others, mark) <= q then return nil end
    local lo = v
    while hi - lo > 1 do
        local mid = math.floor((lo + hi) / 2)
        if TS.RoleRarity(mid, others, mark) > q then hi = mid else lo = mid end
    end
    return math.ceil(hi), TS.RoleRarity(math.ceil(hi), others, mark)
end

------------------------------------------------------------------------
-- Giving the cards. add(cardId, who, stat) and trust(run, name, stat) are the awards' own.
-- Returns whether damage and healing were judged here (false: the older total cards apply instead).
------------------------------------------------------------------------
function TS:AwardRoleCards(run, add, trust, fmt)
    local secs = run.roleSecs
    if not secs or (secs.all or 0) < MIN_SECS.all then return false, false end
    -- (0.45.20) boss and between-boss time are judged apart: a short stretch of trash no longer hides an
    -- otherwise good Bring It Down (43 of 55 audited Onyxia runs fell below the old joint split), and a run
    -- with no boss time can still earn a between-boss Clean Sweep. "split" stays the both-ways case.
    -- (boss time is counted only from fights marked on ENCOUNTER_END, above, so no marks means no boss time)
    local bossOk = not run.splitUnsure and (secs.boss or 0) >= MIN_SECS.boss
    local trashOk = not run.splitUnsure and (secs.trash or 0) >= MIN_SECS.trash
    local split = bossOk and trashOk
    local raid = self.RunRaidKey and self.RunRaidKey(run)
    local marks = raid and self.ROLE_MARKS[raid]
    local tiers = raid and self.ROLE_TIERS[raid]

    local dealers, healers = {}, {}
    local names = {}
    for name in pairs(run.members) do names[#names + 1] = name end
    table.sort(names)
    for _, name in ipairs(names) do
        local role = self:VoteRole(run, name)
        if role == "healer" then healers[#healers + 1] = name
        elseif role ~= "tank" then dealers[#dealers + 1] = name end
    end

    -- one card for everyone in the role with a number
    local function give(cardId, group, rateOf, unit, stat, noTiers)
        local rates, list = {}, {}
        for _, name in ipairs(group) do
            local r = rateOf(run.members[name])
            if r and r >= 1 then rates[name] = math.floor(r + 0.5); list[#list + 1] = name end
        end
        local mark = marks and marks[cardId]
        if #list == 0 or (not mark and #list < 2) then return false end
        local best = 0
        for _, name in ipairs(list) do best = math.max(best, rates[name]) end
        for _, name in ipairs(list) do
            local m, v = run.members[name], rates[name]
            local sure = trust(run, name, stat)
            if sure and sure ~= "unverified" then
                local others, sum = {}, 0
                for _, o in ipairs(list) do if o ~= name then others[#others + 1] = rates[o]; sum = sum + rates[o] end end
                local own = mark and math.floor(mark * math.max(0.2, math.min(60, tonumber(m.level) or 60) / 60) + 0.5)
                local c = add(cardId, name, fmt(v) .. " " .. unit)
                if c then
                    -- (0.45.20) the raid's steps are set on its own scope: an all-fight DPS never meets trash steps
                    local tier = not noTiers and tiers and tiers[cardId]
                    if tier and tonumber(m.level) ~= 60 then tier = nil end
                    c.v, c.q, c.fixedQ = v, tier and TS.RoleTierQ(v, tier, others, self.RunFinished and self:RunFinished(run) ~= true) or TS.RoleRarity(v, others, own), true
                    c.head = v == best or nil
                    if sure == "min" then c.lb = true end
                    local at, col
                    if tier then
                        local nxt = c.q < 3 and tier[1] or tier[c.q - 1]
                        if nxt and c.q < 5 then at, col = nxt, c.q < 3 and 3 or c.q + 1 end
                    else
                        at, col = nextAt(v, c.q, others, own)
                    end
                    c.rk = { v = v, n = #others, avg = #others > 0 and math.floor(sum / #others + 0.5) or nil, at = at, col = col }
                    local all = secs.all
                    if stat == "heal" then
                        c.rk.all = v
                    else
                        c.rk.all = math.floor((m.stats.dmgTimed or 0) / all + 0.5)
                        if bossOk then c.rk.boss = math.floor((m.stats.dmgBoss or 0) / secs.boss + 0.5) end
                        if trashOk then c.rk.trash = math.floor(((m.stats.dmgTimed or 0) - (m.stats.dmgBoss or 0)) / secs.trash + 0.5) end
                    end
                end
            end
        end
        return true
    end

    local dmgDone
    if bossOk or trashOk then
        local a = bossOk and give("bringdown", dealers, function(m) return (m.stats.dmgBoss or 0) / secs.boss end, "boss DPS", "dmg")
        local b = trashOk and give("cleansweep", dealers, function(m) return ((m.stats.dmgTimed or 0) - (m.stats.dmgBoss or 0)) / secs.trash end, "trash DPS", "dmg")
        dmgDone = a or b
    else
        dmgDone = give("cleansweep", dealers, function(m) return (m.stats.dmgTimed or 0) / secs.all end, "DPS", "dmg", true)
    end
    local healDone = give("upright", healers, function(m)
        return (self.HealForOthers and self.HealForOthers(m) or m.stats.heal or 0) / secs.all
    end, "HPS", "heal")
    return dmgDone, healDone
end

-- the back of a role card
function TS.RoleBack(card, out, run, holder)
    local k, q = card.rk, tonumber(card.q)
    -- (0.45.6) a collection copy saved before 0.45.6 has no comparison: read it from the run's own card
    if not k and run then
        for _, list in ipairs({ run.cards or {}, run.recorded or {} }) do
            for _, c in ipairs(list) do
                if not k and c.c == card.c and c.who == holder and c.rk then k = c.rk; k.v = k.v or c.v; q = q or tonumber(c.q) end
            end
        end
    end
    if not k then return out end
    local v = tonumber(card.v) or tonumber(k.v) or 0
    local who = card.c == "upright" and "healer" or "damage dealer"
    -- (0.45.14) Common and Uncommon cards don't compare their holder with the others in the role ("22% below
    -- ... (average 284)" read as a public grade). Rare and up keep it; the next-rarity line stays on every card.
    if k.avg and k.avg > 0 and (q or 1) >= 3 then
        local pct = math.floor((v / k.avg - 1) * 100 + 0.5)
        local others = k.n == 1 and ("the other " .. who) or ("the other " .. k.n .. " " .. who .. "s")
        out.facts[#out.facts + 1] = (pct == 0 and "Level with " or (math.abs(pct) .. "% " .. (pct > 0 and "above " or "below "))) .. others
            .. " (average " .. TS.FormatNumber(k.avg) .. ")"
    end
    if k.at and TS.QUALITY[k.col] then
        out.facts[#out.facts + 1] = TS.QUALITY[k.col].name .. " from " .. TS.FormatNumber(k.at)
    end
    -- (0.45.7) each damage card shows only its own number: Bring It Down the boss DPS, Clean Sweep the
    -- between-boss DPS (or every fight, when bosses couldn't be told apart). The other rows repeated the
    -- sister card. rk keeps all three (the run's breakdown); only the back stops listing them.
    if card.c ~= "upright" then
        local row
        if card.c == "bringdown" then
            row = { "On bosses", k.boss or v }
        elseif k.trash or k.boss or tostring(card.st or ""):find("trash", 1, true) then
            row = { "Between bosses", k.trash or v }
        else
            row = { "All fights", k.all or v }
        end
        if row[2] and row[2] > 0 then
            out.rowsTitle = "Damage per second"
            out.rows[#out.rows + 1] = { row[1], row[2], nil, TS.FormatNumber(row[2]), "" }
        end
    end
    return out
end

-- (0.45.10) The one copy of each role card a tale may tell: highest rarity, then the higher number, then the name.
function TS.TopRoleCopies(cards)
    local top = {}
    for _, c in ipairs(cards or {}) do
        local def = TS.CARDS[c.c]
        if def and def.rate and c.who and c.who ~= "group" then
            local b = top[c.c]
            local q, v = tonumber(c.q) or 1, tonumber(c.v) or 0
            local bq, bv = b and (tonumber(b.q) or 1), b and (tonumber(b.v) or 0)
            if not b or q > bq or (q == bq and (v > bv or (v == bv and tostring(c.who) < tostring(b.who)))) then top[c.c] = c end
        end
    end
    return top
end

-- (0.45.13) The cards a tale shows: the run's own, plus (runs saved before 0.45.13) a role leader's copy that was
-- set aside because its holder already had another damage card. Display only: saved awards are untouched.
function TS.TaleCards(run)
    local list = run and run.cards or {}
    if not run or not run.recorded or #run.recorded == 0 then return list end
    local have, extra = {}, nil
    for _, c in ipairs(list) do have[(c.c or "") .. "|" .. tostring(c.who)] = true end
    for _, c in ipairs(run.recorded) do
        local def = TS.CARDS[c.c]
        local key = tostring(c.c) .. "|" .. tostring(c.who)
        if def and def.rate and c.head and c.who ~= "group" and run.members and run.members[c.who]
            and (c.q or 1) > 1 and not have[key] then
            extra = extra or {}
            extra[#extra + 1] = c
            have[key] = true
        end
    end
    if not extra then return list end
    local out = {}
    for _, c in ipairs(list) do out[#out + 1] = c end
    for _, c in ipairs(extra) do out[#out + 1] = c end
    return out
end

-- (0.45.15) The tale's card strip, rarest first by the rarity each card shows (TS:ShownQ), so a Common bond card
-- (Familiar Face) sits behind Epics and Rares. Stable: equal rarity keeps the order it came in. Returns a new list.
function TS.SortStripByRarity(list)
    local out, pos, q = {}, {}, {}
    for i, c in ipairs(list or {}) do
        out[i] = c
        pos[c] = i
        q[c] = (TS.ShownQ and TS:ShownQ(c, c.who)) or c.q or 1
    end
    table.sort(out, function(a, b)
        if q[a] ~= q[b] then return q[a] > q[b] end
        return pos[a] < pos[b]
    end)
    return out
end

-- their lines in a tale (no "the most": several people can hold one)
if TS.CARD_LINES then
    TS.CARD_LINES.bringdown = { "[P] hit the big ones hard: [ST].", "When a boss stood in the way, [P] answered with [ST]." }
    TS.CARD_LINES.cleansweep = { "[P] kept the path clear: [ST].", "Between the great fights, [P] put up [ST]." }
    TS.CARD_LINES.upright = { "[P] kept the company on its feet: [ST].", "[ST] from [P], and people stayed standing because of it." }
end

-- (0.45.19) Flavor lines for cards one tale can hold several of (a raid gives many Clean Sweeps). The card's own
-- quote counts as the first line; copies in the same tale each get a different one, and the starting line turns
-- with the run, so the same words don't come back every night. Saved on the card (c.qt) when it's given.
TS.CARD_QUOTE_POOL = {
    bringdown = { "Big ones fall the same as small ones. Louder.", "Point them at the next one and stand back.",
        "Somebody count the teeth. There were a lot of teeth." },
    cleansweep = { "That's the last of them. Leave the broom.", "We can hear our boots again.",
        "The quartermaster can have the hinges.", "If it twitches, it's yours.", "Mind the step. It's still sticky.",
        "The mop's in the corner if anyone wants a turn.", "By the time the boss looked up, the room was empty.",
        "Swept the hall like ash from a cold hearth." },
    upright = { "The spirit healer had a quiet night.", "Stand there. Breathe. Keep swinging.",
        "Nobody noticed the bandages. That was the idea." },
    tank = { "Hit me, not them.", "The dents are part of the armor now.",
        "Somebody had to stand in front. They walked in first and stayed there." },
    healing = { "Another bandage, another day.", "The wounded kept coming. So did the mending.", "Sit still. This'll sting." },
    k_clearfloor = { "Spin once. Count what's still standing.", "Nobody stood within an axe's length for long.",
        "The barkeep moved the good glasses to the back." },
    -- class cards a raid often gives two or three of
    k_roughedges = { "Left a few splinters in there.", "It'll scar. They usually do." },
    k_ovenruns = { "Mind the tray, it's hot.", "Something's burning. Good." },
    k_bearneeds = { "Growled, licked a paw, back to work.", "A little rage goes a long way back to full." },
    k_secondhelp = { "Seconds for the front row.", "The pot never ran dry." },
    k_bearclaws = { "Claw marks on everything, the furniture too.", "Nobody pets this one." },
    k_stillcooking = { "Low heat, long wait. Worth it.", "The coals were still glowing when we left." },
    k_arcane = { "Late fees apply.", "The ledger glowed for an hour after." },
}
function TS.AssignCopyQuotes(run, cards)
    local by = {}
    for _, c in ipairs(cards or {}) do
        if c.who and c.who ~= "group" and TS.CARD_QUOTE_POOL[c.c] and not c.qt then
            by[c.c] = by[c.c] or {}
            table.insert(by[c.c], c)
        end
    end
    for id, list in pairs(by) do
        local extra = TS.CARD_QUOTE_POOL[id]
        local n = #extra + 1   -- slot 1: the card's own quote (its class line, when it has one)
        table.sort(list, function(a, b)
            if (a.q or 1) ~= (b.q or 1) then return (a.q or 1) > (b.q or 1) end
            if (tonumber(a.v) or 0) ~= (tonumber(b.v) or 0) then return (tonumber(a.v) or 0) > (tonumber(b.v) or 0) end
            return tostring(a.who) < tostring(b.who)
        end)
        local start = TS.hash(tostring(run and run.id) .. ":" .. id .. ":quote") % n
        for k, c in ipairs(list) do
            local slot = (start + k - 1) % n
            if slot > 0 and k <= n then c.qt = extra[slot] end
        end
    end
end

-- (0.45.19) The first page of a tale's strip makes room for the strongest tanking card and the strongest healing
-- card (Everyone's Upright, else the healing card): after sorting by rarity, each is moved up to the end of the
-- first page when it would have fallen past it. Display only; nothing saved changes.
function TS.FirstPageRoles(list, perPage)
    if not list or not perPage or perPage < 3 or #list <= perPage then return list end
    local function strongest(match)
        local best, bi
        for i, c in ipairs(list) do
            if match(c) then
                local q, v = (TS.ShownQ and TS:ShownQ(c, c.who)) or c.q or 1, tonumber(c.v) or 0
                local bq, bv = best and ((TS.ShownQ and TS:ShownQ(best, best.who)) or best.q or 1), best and (tonumber(best.v) or 0)
                if not best or q > bq or (q == bq and v > bv) then best, bi = c, i end
            end
        end
        return best, bi
    end
    local tank = strongest(function(c) return c.c == "tank" and c.who ~= "group" end)
    local heal = strongest(function(c) return c.c == "upright" and c.who ~= "group" end)
    if not heal then heal = strongest(function(c) return c.c == "healing" and c.who ~= "group" end) end
    local want, extra = {}, {}
    for _, c in ipairs({ tank, heal }) do if c then want[c] = true end end
    for i = perPage + 1, #list do if want[list[i]] then extra[#extra + 1] = list[i] end end
    if #extra == 0 then return list end
    -- the page loses its last cards that aren't one of these two; they lead the next page
    local drop, d = {}, #extra
    for i = perPage, 1, -1 do
        if d > 0 and not want[list[i]] then drop[list[i]] = true; d = d - 1 end
    end
    local out, moved = {}, {}
    for i = 1, perPage do if not drop[list[i]] then out[#out + 1] = list[i] end end
    table.sort(extra, function(a, b) return a.c == "tank" and b.c ~= "tank" end)
    for _, c in ipairs(extra) do out[#out + 1] = c end
    for i = 1, perPage do if drop[list[i]] then out[#out + 1] = list[i] end end
    for i = perPage + 1, #list do if not want[list[i]] then out[#out + 1] = list[i] end end
    return out
end
