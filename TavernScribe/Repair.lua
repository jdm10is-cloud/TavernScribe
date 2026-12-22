-- TavernScribe: (0.41) repairing awards from the 0.40 tracking fault. In 0.40, a meter read taken while the game was
-- hiding combat numbers looked like a meter reset, and each one counted the meter's whole session again: damage,
-- healing, interrupts and dispels came out several times too high, and those numbers earned cards.
--
-- /ts repair shows a dry run: every affected run, number and card, what it was and what is proposed, and why.
-- /ts repair apply makes exactly those changes (once: running it again changes nothing). /ts repair undo restores
-- the originals kept with each repaired run.
--
-- The evidence: each 0.40 run saved, per person, its own fight-by-fight count beside the inflated whole-session one.
--   * The fight count is a verified minimum (fights the game hid were missed, never invented).
--   * The inflated count is an upper bound (the fault only ever added).
-- A card is corrected only where that evidence decides it: its rarity is what the verified minimum reaches on the
-- steps it was originally judged by (never today's or tomorrow's steps), and a leadership card needs its holder's
-- minimum to be above everyone else's upper bound. Otherwise the card stays as it was, marked Unverified: still in
-- the collection, but no personal best, no calibration, no collection title. Shiny is never re-rolled. Tales are
-- never rewritten.
local ADDON, TS = ...

local REPAIR_ID = "0.41-r1"
local STAT_OF = { damage = "dmg", healing = "heal", kicks = "kicks", dispels = "dispels", purge = "dispels", dispelboth = "dispels" }
local LABEL = { dmg = "damage", heal = "healing", kicks = "interrupts", dispels = "dispels" }

local function fmt(n) return TS.FormatNumber and TS.FormatNumber(math.floor(n)) or tostring(math.floor(n)) end

-- a run the fault touched: it counted more whole-session "resets" than the meter's own session list confirmed
-- (every one beyond those was a hidden read mistaken for a reset)
local function touched(run)
    return (run.overallResets or 0) > (run.meterResets or 0)
end
-- a 0.40 reconcile entry inflated by the fault: in a touched run, the saved number is the whole-session count,
-- above the fights
local function inflated(m, stat, e)
    if type(e) ~= "table" or e.s or not e.overall or not e.fights then return false end
    local saved = math.floor(m.stats[stat] or 0)
    return e.overall > e.fights and saved >= math.floor(e.overall) - 1
end

-- the steps a card was judged by: "a/b/c/d/e@L56" -> steps, level
local function judgedBy(c)
    if type(c.tv) ~= "string" then return nil end
    local list, lvl = c.tv:match("^([%d/%.]+)@L(%d+)")
    if not list then return nil end
    local steps = {}
    for n in list:gmatch("[%d%.]+") do steps[#steps + 1] = tonumber(n) end
    return steps, tonumber(lvl)
end
local function tierOn(card, v, steps, level)
    local f = (TS.TEST_THRESHOLDS[card] or {}).scale and math.max(0.2, (level or 60) / 60) or 1
    local q = 0
    for i = 1, 5 do if steps[i] and v >= steps[i] * f then q = i end end
    return q
end

-- the verified minimum and the upper bound for one person's number
local function bounds(m, stat, e)
    local lo = math.floor(e.fights or 0)
    local hi = math.max(lo, math.floor(e.overall or 0), math.floor(m.stats[stat] or 0))
    return lo, hi
end

-- cleanses and purges, from a dispel minimum: whatever the whole session shows of the other kinds (or unknown
-- names) may have been among the fights, so only what's left is certain
local function dispelBounds(m, lo)
    local purged, cleansed = TS.DispelSplit(m.stats.dispelBy)
    local total = 0
    for _, n in pairs(m.stats.dispelBy or {}) do total = total + n end
    local unknown = math.max(0, total - (purged or 0) - (cleansed or 0))
    local purgeMin = math.max(0, lo - (cleansed or 0) - unknown)
    local cleanseMin = math.max(0, lo - (purged or 0) - unknown)
    return purgeMin, cleanseMin
end

-- Every proposal, from the saved runs as they are now (repaired runs are skipped: idempotent)
function TS:RepairScan()
    local out = {}
    for id, run in pairs(self.db.runs or {}) do
        if not run.repaired and run.reconcile and touched(run) then
            local affected = {}
            for name, r in pairs(run.reconcile) do
                local m = run.members and run.members[name]
                if m and m.stats then
                    for stat, e in pairs(r) do
                        if inflated(m, stat, e) then
                            affected[name] = affected[name] or {}
                            local lo, hi = bounds(m, stat, e)
                            affected[name][stat] = { saved = math.floor(m.stats[stat] or 0), min = lo, max = hi }
                        end
                    end
                end
            end
            if next(affected) then
                local entry = { run = run, id = id, affected = affected, cards = {} }
                -- other people's upper bounds, for leadership
                local function othersMax(holder, stat)
                    local best = 0
                    for name, m in pairs(run.members) do
                        if name ~= holder then
                            local a = affected[name] and affected[name][stat]
                            local v = a and a.max or math.floor(m.stats[stat] or 0)
                            if stat == "heal" and TS.HealForOthers then
                                v = a and math.max(0, a.max - (m.stats.selfHeal or 0) - (m.stats.selfWard or 0) - (m.stats.unsureWard or 0)) or TS.HealForOthers(m)
                            end
                            if v > best then best = v end
                        end
                    end
                    return best
                end
                for _, list in ipairs({ run.cards or {}, run.recorded or {} }) do
                    for _, c in ipairs(list) do
                        local stat = STAT_OF[c.c]
                        local a = stat and affected[c.who] and affected[c.who][stat]
                        if a then
                            local m = run.members[c.who]
                            local p = { card = c, holder = c.who, stat = stat, was = { q = c.q, st = c.st, v = c.v } }
                            local steps, level = judgedBy(c)
                            local lo = a.min
                            local unit
                            if c.c == "healing" then
                                lo = math.max(0, a.min - (m.stats.selfHeal or 0) - (m.stats.selfWard or 0) - (m.stats.unsureWard or 0)); unit = "healing"
                            elseif c.c == "damage" then unit = "damage"
                            elseif c.c == "kicks" then unit = "interrupts"
                            elseif c.c == "dispels" then lo = select(2, dispelBounds(m, a.min)); unit = "cleanses"
                            elseif c.c == "purge" then lo = dispelBounds(m, a.min); unit = "stripped"
                            elseif c.c == "dispelboth" then lo = math.min(dispelBounds(m, a.min)); unit = nil end
                            local leader = (c.c == "damage" or c.c == "healing")
                            if leader and lo <= othersMax(c.who, stat == "heal" and "heal" or stat) then
                                p.verdict = "unverified"
                                p.why = "leading can't be shown: another adventurer's possible total is higher than this minimum"
                            elseif not unit then
                                p.verdict = "unverified"
                                p.why = "the fights don't show how many of each kind"
                            elseif not steps then
                                p.verdict = "unverified"
                                p.why = "the steps it was judged by weren't kept"
                            else
                                local q = tierOn(c.c, lo, steps, level)
                                if q < 1 then
                                    p.verdict = "unverified"
                                    p.why = "the verified minimum (" .. fmt(lo) .. ") is below the first step it was judged by"
                                else
                                    p.verdict = "corrected"
                                    p.now = { q = q, v = lo, st = fmt(lo) .. " " .. unit .. " (at least)" }
                                    p.why = "the fights alone show at least " .. fmt(lo) .. ", which reaches " .. ((TS.QUALITY[q] or {}).name or q)
                                        .. " on the steps it was judged by (" .. c.tv .. ")"
                                        .. (leader and "; and no one else could have had more" or "")
                                end
                            end
                            entry.cards[#entry.cards + 1] = p
                        end
                    end
                end
                out[#out + 1] = entry
            end
        end
    end
    table.sort(out, function(a, b) return (a.run.stop or 0) < (b.run.stop or 0) end)
    return out
end

-- personal bests rebuilt from trustworthy history: each copy's best flag decided in date order, unverified and
-- shared copies never counting as a record. Returns how many flags would change.
local function rebuildBests(p, dry, fams, since, holder)
    local byFam, changes = {}, {}
    local list = {}
    for _, c in ipairs(p.cards or {}) do list[#list + 1] = c end
    table.sort(list, function(a, b) return (a.d or 0) < (b.d or 0) end)
    for _, c in ipairs(list) do
        local def = TS.CARDS[c.c]
        if def and not def.ladder and not c.sh and not c.bond and (not fams or fams[c.c]) then
            local v = TS.StatNumber(c)
            local best = byFam[c.c]
            local legacy = TS.IsLegacyCard and TS:IsLegacyCard(c, holder)
            local pb = (v and best and v > best and not c.uv and not c.lb and not legacy) and true or nil
            if (c.d or 0) >= (since or 0) and (c.pb or nil) ~= pb then changes[#changes + 1] = { c = c, to = pb } end
            if v and not c.uv and not legacy and (not best or v > best) then byFam[c.c] = v end
        end
    end
    if not dry then for _, ch in ipairs(changes) do ch.c.pb = ch.to end end
    return changes
end

function TS:RepairReport()
    local scan = self:RepairScan()
    local L = {}
    local function add(x) L[#L + 1] = x end
    add("TavernScribe repair (dry run): awards from the 0.40 tracking fault. Nothing has been changed.")
    if #scan == 0 then
        local done = 0
        for _, r in pairs(self.db.runs or {}) do if r.repaired then done = done + 1 end end
        add(done > 0 and ("Every affected run is already repaired (" .. done .. ").") or "No affected runs found.")
        return table.concat(L, "\n")
    end
    add("Evidence: each run's own fight-by-fight count (a verified minimum) beside the inflated whole-session count (an upper bound).")
    add("")
    local nCorr, nUnv = 0, 0
    for _, e in ipairs(scan) do
        local r = e.run
        add(string.format("== %s, %s (%d min)", r.dungeon or "?", r.stop and date("%m-%d %H:%M", r.stop) or "?", math.floor(((r.stop or 0) - (r.start or 0)) / 60)))
        local names = {}
        for n in pairs(e.affected) do names[#names + 1] = n end
        table.sort(names)
        for _, n in ipairs(names) do
            local parts = {}
            for _, stat in ipairs({ "dmg", "heal", "kicks", "dispels" }) do
                local a = e.affected[n][stat]
                if a then parts[#parts + 1] = string.format("%s saved %s, at least %s", LABEL[stat], fmt(a.saved), fmt(a.min)) end
            end
            add("   " .. TS.short(n) .. ": " .. table.concat(parts, " · "))
        end
        for _, p in ipairs(e.cards) do
            local def = TS.CARDS[p.card.c]
            local title = def and (TS.CardTitle and TS:CardTitle(def, r.members[p.holder] and r.members[p.holder].class) or def.title) or p.card.c
            local was = ((TS.QUALITY[p.was.q or 1] or {}).name or "?") .. " \"" .. tostring(p.was.st) .. "\""
            if p.verdict == "corrected" then
                nCorr = nCorr + 1
                add(string.format("   CORRECT  %s, %s: %s -> %s \"%s\"%s", title, TS.short(p.holder), was, (TS.QUALITY[p.now.q] or {}).name or "?", p.now.st,
                    p.card.s and " (stays Shiny)" or ""))
            else
                nUnv = nUnv + 1
                add(string.format("   KEEP AS UNVERIFIED  %s, %s: %s%s", title, TS.short(p.holder), was, p.card.s and " (stays Shiny)" or ""))
            end
            add("      why: " .. p.why)
        end
        add("")
    end
    -- personal bests that would change
    local pbLines = {}
    local players = {}
    for _, e in ipairs(scan) do for _, p in ipairs(e.cards) do players[p.holder] = true end end
    for name in pairs(players) do
        local pl = self.db.players[name]
        if pl then
            -- what the bests would be after the changes (simulated on a copy of the flags)
            local saved = {}
            for _, e in ipairs(scan) do
                for _, p in ipairs(e.cards) do
                    for _, c in ipairs(pl.cards or {}) do
                        if c.r == e.id and c.c == p.card.c and p.holder == name then
                            saved[c] = { uv = c.uv, st = c.st, lb = c.lb }
                            if p.verdict == "corrected" then c.st = p.now.st; c.lb = true else c.uv = REPAIR_ID end
                        end
                    end
                end
            end
            local fams, since = {}, nil
            for _, e in ipairs(scan) do for _, p in ipairs(e.cards) do if p.holder == name then fams[p.card.c] = true; since = math.min(since or math.huge, e.run.stop or 0) end end end
            for _, ch in ipairs(rebuildBests(pl, true, fams, since, name)) do
                pbLines[#pbLines + 1] = string.format("   %s, %s (%s): personal best %s", TS.short(name), ch.c.c, ch.c.d and date("%m-%d", ch.c.d) or "?", ch.to and "restored" or "removed")
            end
            for c, v in pairs(saved) do c.uv, c.st, c.lb = v.uv, v.st, v.lb end
        end
    end
    add("Personal bests rebuilt from trustworthy history:" .. (#pbLines == 0 and " no change" or ""))
    for _, l in ipairs(pbLines) do add(l) end
    add("")
    add(string.format("Summary: %d card(s) corrected, %d kept as Unverified. No Shiny is added or taken away; no tale is rewritten.", nCorr, nUnv))
    add("Unverified cards stay in the collection but count for no personal best, calibration or collection title.")
    add("The original values are kept with each run (/ts repair undo restores them).")
    add("To make these changes: /ts repair apply")
    return table.concat(L, "\n")
end

-- the same changes as the dry run, once
function TS:RepairApply()
    local scan = self:RepairScan()
    if #scan == 0 then return 0 end
    local changed = 0
    for _, e in ipairs(scan) do
        local run = e.run
        run.repairBackup = { cards = {}, stats = {} }
        run.unverified = run.unverified or {}
        -- the numbers: the verified minimum replaces the inflated count; both kept
        for name, stats in pairs(e.affected) do
            local m = run.members[name]
            run.repairBackup.stats[name] = {}
            for stat, a in pairs(stats) do
                run.repairBackup.stats[name][stat] = m.stats[stat]
                m.stats[stat] = a.min
                run.unverified[name] = run.unverified[name] or {}
                run.unverified[name][stat] = { was = a.saved, min = a.min, max = a.max }
            end
        end
        for _, p in ipairs(e.cards) do
            local c = p.card
            run.repairBackup.cards[#run.repairBackup.cards + 1] = { c = c.c, who = c.who, q = c.q, st = c.st, v = c.v, uv = c.uv, lb = c.lb, fixed = c.fixed }
            if p.verdict == "corrected" then
                c.q, c.st, c.v, c.lb, c.fixed = p.now.q, p.now.st, p.now.v, true, REPAIR_ID
            else
                c.uv = REPAIR_ID
            end
            changed = changed + 1
            -- the holder's copy in their collection
            local pl = self.db.players[p.holder]
            for _, pc in ipairs(pl and pl.cards or {}) do
                if pc.r == e.id and pc.c == c.c then
                    if p.verdict == "corrected" then pc.q, pc.st, pc.lb, pc.fixed = c.q, c.st, true, REPAIR_ID
                    else pc.uv = REPAIR_ID end
                end
            end
        end
        run.repaired = REPAIR_ID
    end
    local scope = {}
    for _, e in ipairs(scan) do
        for _, p in ipairs(e.cards) do
            local s = scope[p.holder] or { fams = {}, since = math.huge }
            s.fams[p.card.c] = true; s.since = math.min(s.since, e.run.stop or 0)
            scope[p.holder] = s
        end
    end
    for name, sc in pairs(scope) do
        local pl = self.db.players[name]
        if pl then rebuildBests(pl, false, sc.fams, sc.since, name) end
    end
    self.db.repairLog = self.db.repairLog or {}
    self.db.repairLog[#self.db.repairLog + 1] = { id = REPAIR_ID, at = TS.now(), runs = #scan, cards = changed }
    self:Fire("TALES_CHANGED")
    return changed
end

function TS:RepairUndo()
    local n = 0
    for id, run in pairs(self.db.runs or {}) do
        local b = run.repaired and run.repairBackup
        if b then
            for name, stats in pairs(b.stats or {}) do
                local m = run.members[name]
                for stat, v in pairs(stats) do if m then m.stats[stat] = v end end
            end
            for _, o in ipairs(b.cards or {}) do
                for _, list in ipairs({ run.cards or {}, run.recorded or {} }) do
                    for _, c in ipairs(list) do
                        if c.c == o.c and c.who == o.who then c.q, c.st, c.v, c.uv, c.lb, c.fixed = o.q, o.st, o.v, o.uv, o.lb, o.fixed end
                    end
                end
                local pl = self.db.players[o.who]
                for _, pc in ipairs(pl and pl.cards or {}) do
                    if pc.r == id and pc.c == o.c then pc.q, pc.st, pc.uv, pc.lb, pc.fixed = o.q, o.st, o.uv, o.lb, o.fixed end
                end
            end
            for _, o in ipairs(b.cards or {}) do
                local pl = self.db.players[o.who]
                if pl then rebuildBests(pl, false, { [o.c] = true }, run.stop, o.who) end
            end
            run.repaired, run.repairBackup, run.unverified = nil, nil, nil
            n = n + 1
        end
    end
    if n > 0 then self:Fire("TALES_CHANGED") end
    return n
end

------------------------------------------------------------------------
-- (0.42) Repair 0.42-r2, decided by the guild after 0.41-r1:
--   1. The awards 0.41-r1 could not verify (marked Unverified) are removed outright, from the tale's card lists
--      and from the holder's collection. They are not handed to anyone else.
--   2. The inflated whole-session numbers r1 kept beside the corrected ones (run.unverified "was"/upper bound,
--      the reconcile's meter reading) are cleared in the runs r1 repaired, so /ts recon no longer shows them.
--   3. Stale flags: a corrected (minimum) card is no personal best and no new tier; a "previous best" that was an
--      inflated number is cleared. Personal bests are rebuilt from trustworthy history.
--   4. Every measured card is re-rated on the 0.42 steps (the level it was earned at; Legendary only at 60). A card
--      under the new first step stays Common: an earned card is never taken away. Not Legacy: a fresh start.
-- Tales are never rewritten. /ts repair = dry run; apply; undo; /ts repair confirm makes it permanent (drops the
-- backups of r1 and r2; nothing can be undone afterwards).
------------------------------------------------------------------------
local REPAIR2_ID = "0.42-r2"
local NIL = false   -- a field that was empty, in a backup (SavedVariables keep no nils)
local FAMILY_OF_STAT = { dmg = { "damage" }, heal = { "healing" }, kicks = { "kicks" }, dispels = { "dispels", "purge", "dispelboth" } }

local function qname(q) return (TS.QUALITY[q or 1] or {}).name or tostring(q) end
-- (0.43) the 0.42 steps and rule, kept here so r2 does exactly what it did in 0.42
local STEPS_042 = {
    damage   = { 150000, 450000, 850000, 1500000, 2400000 },
    healing  = { 80000, 280000, 550000, 1000000, 1600000 },
    tank     = { 100000, 350000, 650000, 1200000, 1900000 },
    windfury = { 5000, 40000, 90000, 180000, 300000 },
    kicks    = { 5, 18, 35, 60, 100 },
    dispels  = { 8, 25, 50, 85, 130 },
    purge    = { 8, 25, 50, 85, 130 },
    totems   = { 100, 200, 300, 425, 600 },
    pharmacy = { 3, 8, 15, 25, 40 },
}
local SCALED_042 = { damage = true, healing = true, tank = true, windfury = true }
local function rarity042(card, v, steps, level)
    local f = SCALED_042[card] and math.max(0.2, (level or 60) / 60) or 1
    local q = 0
    for i = 1, 5 do if steps[i] and v >= steps[i] * f then q = i end end
    if q >= 5 and (level or 60) < 60 then q = 4 end
    return q
end
local function stepsText(steps)
    local t = {}
    for i = 1, 5 do t[i] = tostring(steps[i]) end
    return table.concat(t, "/")
end
-- where a card lives, findable again after a reload (backups hold no references)
local function runLoc(id, list, c) return { k = "run", run = id, list = list, c = c.c, who = c.who, st = c.st } end
local function copyLoc(pn, pc) return { k = "copy", p = pn, r = pc.r, c = pc.c, st = pc.st } end
function TS:RepairFind(loc)
    if loc.k == "run" then
        local run = self.db.runs[loc.run]
        for i, c in ipairs(run and run[loc.list] or {}) do
            if c.c == loc.c and c.who == loc.who and c.st == loc.st then return c, i end
        end
    else
        local p = self.db.players[loc.p]
        for i, c in ipairs(p and p.cards or {}) do
            if c.r == loc.r and c.c == loc.c and c.st == loc.st then return c, i end
        end
    end
end
local function shallow(t) local o = {} for k, v in pairs(t) do o[k] = v end return o end
local function keepNil(v) if v == nil then return NIL end return v end   -- (not "v == nil and NIL or v": NIL is false)

-- Everything r2 would do, from the saves as they are now (nothing is changed)
function TS:Repair2Scan()
    local db = self.db
    local plan = { deletions = {}, copyDeletions = {}, unverified = {}, recon = {}, unclear = {}, patches = {}, rerate = {}, pbs = {}, runs = {} }
    if db.repair2 then plan.done = db.repair2; return plan end
    local doomed = {}   -- card objects to remove
    -- the runs r1 repaired, and the earliest of them
    local repaired, since = {}, nil
    for id, run in pairs(db.runs or {}) do
        if run.repaired then repaired[id] = run; since = math.min(since or math.huge, run.stop or 0) end
    end
    -- inflated values per holder and card: what r1's cards showed before correction, and the whole-session counts
    local inflated = {}
    local function addInfl(who, card, v)
        if not (who and card and v) then return end
        inflated[who] = inflated[who] or {}
        inflated[who][card] = inflated[who][card] or {}
        inflated[who][card][math.floor(v)] = true
    end
    for _, run in pairs(repaired) do
        for _, o in ipairs(run.repairBackup and run.repairBackup.cards or {}) do
            if (o.v or 0) > 0 and not o.fixed then addInfl(o.who, o.c, o.v) end
        end
        for name, stats in pairs(run.unverified or {}) do
            for stat, e in pairs(stats) do
                for _, card in ipairs(FAMILY_OF_STAT[stat] or {}) do
                    if e.was and e.min and e.was > e.min then addInfl(name, card, e.was) end
                    if e.max and e.min and e.max > e.min then addInfl(name, card, e.max) end
                end
            end
        end
    end
    local function isInflated(who, card, v) return v and inflated[who] and inflated[who][card] and inflated[who][card][math.floor(v)] end

    -- 1. the Unverified awards
    for id, run in pairs(db.runs or {}) do
        for _, list in ipairs({ "cards", "recorded" }) do
            for i, c in ipairs(run[list] or {}) do
                if c.uv == REPAIR_ID then
                    doomed[c] = true
                    plan.deletions[#plan.deletions + 1] = { run = id, list = list, idx = i, card = c, holder = c.who, dungeon = run.dungeon, stop = run.stop }
                    plan.runs[id] = true
                end
            end
        end
    end
    for pn, p in pairs(db.players or {}) do
        for i, pc in ipairs(p.cards or {}) do
            if pc.uv == REPAIR_ID then
                doomed[pc] = true
                plan.copyDeletions[#plan.copyDeletions + 1] = { p = pn, idx = i, card = pc }
            end
        end
    end

    -- 2. the inflated numbers kept with r1's runs
    for id, run in pairs(repaired) do
        for name, stats in pairs(run.unverified or {}) do
            for stat, e in pairs(stats) do
                if e.was or e.max then plan.unverified[#plan.unverified + 1] = { run = id, name = name, stat = stat, was = e.was, max = e.max, min = e.min } end
            end
        end
        for name, r in pairs(run.reconcile or {}) do
            for stat, e in pairs(r) do
                if type(e) == "table" and e.overall and e.overall > (e.fights or 0) then
                    plan.recon[#plan.recon + 1] = { run = id, name = name, stat = stat, overall = e.overall, fights = e.fights, s = e.s, why = e.why }
                end
            end
        end
        plan.unclear[#plan.unclear + 1] = { run = id, old = run.overallUnclear }
        plan.runs[id] = true
    end

    -- 3. stale flags on cards earned since the first repaired run
    local function patch(loc, obj, fields, label)
        local old = {}
        for k in pairs(fields) do if obj[k] == nil then old[k] = NIL else old[k] = obj[k] end end
        plan.patches[#plan.patches + 1] = { loc = loc, obj = obj, old = old, new = fields, label = label }
    end
    if since then
        for id, run in pairs(db.runs or {}) do
            if (run.stop or 0) >= since then
                for _, list in ipairs({ "cards", "recorded" }) do
                    for _, c in ipairs(run[list] or {}) do
                        if not doomed[c] and STAT_OF[c.c] then
                            local f = {}
                            if c.fixed == REPAIR_ID then
                                if c.pb then f.pb = NIL end
                                if c.mark == "tier" or c.mark == "best" then f.mark = NIL end
                            end
                            if isInflated(c.who, c.c, c.prev) then f.prev = NIL end
                            if isInflated(c.who, c.c, c.actualPrev) then f.actualPrev = NIL end
                            if next(f) then patch(runLoc(id, list, c), c, f, { id = id, run = run, card = c, holder = c.who }); plan.runs[id] = true end
                        end
                    end
                end
            end
        end
        for pn, p in pairs(db.players or {}) do
            for _, pc in ipairs(p.cards or {}) do
                if not doomed[pc] and STAT_OF[pc.c] and (pc.d or 0) >= since then
                    local f = {}
                    if pc.fixed == REPAIR_ID then
                        if pc.pb then f.pb = NIL end
                        if pc.mk == "tier" or pc.mk == "best" then f.mk = NIL end
                    end
                    if isInflated(pn, pc.c, pc.pv) then f.pv = NIL end
                    if next(f) then patch(copyLoc(pn, pc), pc, f, nil) end
                end
            end
        end
    end

    -- 4. re-rating on the 0.42 steps
    local function rerate(loc, obj, holder, label)
        if doomed[obj] or type(obj.tv) ~= "string" then return end
        -- (0.43) r2 stays what it was: the 0.42 steps and the 0.42 rule, whatever this version's steps are
        -- (0.43-r3 then moves every card onto the 0.43 steps)
        local steps = (self.db.thresholds and self.db.thresholds[obj.c]) or STEPS_042[obj.c]
        if not steps then return end
        local level = tonumber(obj.tv:match("@L(%d+)")) or tonumber(obj.lvl)
        local v = obj.v or TS.StatNumber(obj)
        if not v then return end
        local q = math.max(1, rarity042(obj.c, v, steps, level or 60))
        local tv = stepsText(steps) .. "@L" .. tostring(level or "?")
        if q ~= obj.q or tv ~= obj.tv then
            plan.rerate[#plan.rerate + 1] = { loc = loc, obj = obj, old = { q = obj.q, tv = obj.tv, rr = keepNil(obj.rr) },
                new = { q = q, tv = tv, rr = REPAIR2_ID }, label = label, v = v, level = level, below = rarity042(obj.c, v, steps, level or 60) == 0 }
        end
    end
    for id, run in pairs(db.runs or {}) do
        for _, list in ipairs({ "cards", "recorded" }) do
            for _, c in ipairs(run[list] or {}) do
                local before = #plan.rerate
                rerate(runLoc(id, list, c), c, c.who, { id = id, run = run, card = c, holder = c.who })
                if #plan.rerate > before then plan.runs[id] = true end
            end
        end
    end
    for pn, p in pairs(db.players or {}) do
        for _, pc in ipairs(p.cards or {}) do rerate(copyLoc(pn, pc), pc, pn, nil) end
    end

    -- personal bests, rebuilt once the removed cards are gone
    if since then
        local holders = {}
        for _, d in ipairs(plan.deletions) do holders[d.holder] = true end
        for _, d in ipairs(plan.copyDeletions) do holders[d.p] = true end
        for _, pt in ipairs(plan.patches) do holders[pt.loc.k == "copy" and pt.loc.p or pt.loc.who] = true end
        local fams = {}
        for card in pairs(STAT_OF) do fams[card] = true end
        for name in pairs(holders) do
            local pl = db.players[name]
            if pl then
                local left = {}
                for _, pc in ipairs(pl.cards or {}) do if not doomed[pc] then left[#left + 1] = pc end end
                for _, ch in ipairs(rebuildBests({ cards = left }, true, fams, since, name)) do
                    plan.pbs[#plan.pbs + 1] = { loc = copyLoc(name, ch.c), obj = ch.c, old = keepNil(ch.c.pb), new = keepNil(ch.to), holder = name }
                end
            end
        end
    end
    return plan
end

local function cardTitle(card, run, holder)
    local def = TS.CARDS[card.c]
    local m = run and run.members and run.members[holder]
    return def and (TS.CardTitle and TS:CardTitle(def, m and m.class) or def.title) or card.c
end
local function when(run) return run and run.stop and date("%m-%d", run.stop) or "?" end

function TS:Repair2Report()
    local L = {}
    local function add(x) L[#L + 1] = x end
    local pending1 = #self:RepairScan()
    if pending1 > 0 then
        add(self:RepairReport())
        add("")
        add("Repair 0.42-r2 follows once these are applied (/ts repair apply does both, in order).")
        return table.concat(L, "\n")
    end
    local plan = self:Repair2Scan()
    if plan.done then
        add("Repair " .. REPAIR2_ID .. " is already applied" .. (self.db.repair2Final and " and confirmed (permanent)." or ". /ts repair undo restores; /ts repair confirm makes it permanent."))
        return table.concat(L, "\n")
    end
    add("TavernScribe repair " .. REPAIR2_ID .. " (dry run). Nothing has been changed.")
    add("")
    add("1. Awards 0.41-r1 could not verify, removed (not given to anyone else):")
    if #plan.deletions == 0 then add("   none") end
    for _, d in ipairs(plan.deletions) do
        local run = self.db.runs[d.run]
        add(string.format("   REMOVE  %s, %s: %s \"%s\" (%s, %s)", cardTitle(d.card, run, d.holder), TS.short(d.holder), qname(d.card.q), tostring(d.card.st), run.dungeon or "?", when(run)))
    end
    add(string.format("   from collections: %d cop%s", #plan.copyDeletions, #plan.copyDeletions == 1 and "y" or "ies"))
    add("")
    add("2. Inflated numbers cleared from the runs 0.41-r1 repaired:")
    local per = {}
    for _, u in ipairs(plan.unverified) do per[u.run] = per[u.run] or { u = 0, r = 0, big = 0 }; per[u.run].u = per[u.run].u + 1; per[u.run].big = math.max(per[u.run].big, u.was or 0, u.max or 0) end
    for _, r in ipairs(plan.recon) do per[r.run] = per[r.run] or { u = 0, r = 0, big = 0 }; per[r.run].r = per[r.run].r + 1; per[r.run].big = math.max(per[r.run].big, r.overall or 0) end
    local ids = {}
    for id in pairs(per) do ids[#ids + 1] = id end
    table.sort(ids, function(a, b) return (self.db.runs[a].stop or 0) < (self.db.runs[b].stop or 0) end)
    for _, id in ipairs(ids) do
        local run = self.db.runs[id]
        add(string.format("   %s, %s: %d saved \"was\" figure(s) and %d meter reading(s) (largest %s) cleared; the verified minimums stay",
            run.dungeon or "?", when(run), per[id].u, per[id].r, fmt(per[id].big)))
    end
    if #ids == 0 then add("   none") end
    add("")
    add("3. Stale flags cleared:")
    local nCopy = 0
    for _, pt in ipairs(plan.patches) do
        if pt.label then
            local parts = {}
            for k in pairs(pt.new) do
                local o = pt.old[k]
                parts[#parts + 1] = (k == "actualPrev" and "previous best" or k == "prev" and "previous" or k == "pb" and "personal best" or k) .. (o ~= NIL and o ~= true and (" " .. (type(o) == "number" and fmt(o) or tostring(o))) or "")
            end
            table.sort(parts)
            add(string.format("   %s, %s \"%s\" (%s): %s", cardTitle(pt.label.card, pt.label.run, pt.label.holder), TS.short(pt.label.holder), tostring(pt.label.card.st), when(pt.label.run), table.concat(parts, ", ")))
        else nCopy = nCopy + 1 end
    end
    if #plan.patches == 0 then add("   none") end
    add(string.format("   and the same on %d collection cop%s", nCopy, nCopy == 1 and "y" or "ies"))
    add("")
    add("4. Re-rated on the 0.42 steps (the level each was earned at; Legendary only at 60):")
    local nCopyR, changedQ = 0, 0
    local lines = {}
    for _, rr in ipairs(plan.rerate) do
        if rr.label then
            if rr.old.q ~= rr.new.q then
                changedQ = changedQ + 1
                lines[#lines + 1] = { t = rr.label.run.stop or 0, s = string.format("   %s, %s \"%s\" (%s, L%s): %s -> %s%s", cardTitle(rr.label.card, rr.label.run, rr.label.holder),
                    TS.short(rr.label.holder), tostring(rr.label.card.st), when(rr.label.run), tostring(rr.level or "?"), qname(rr.old.q), qname(rr.new.q),
                    rr.below and " (under the new first step: kept, as Common)" or "") }
            end
        else nCopyR = nCopyR + 1 end
    end
    table.sort(lines, function(a, b) if a.t ~= b.t then return a.t < b.t end return a.s < b.s end)
    for _, l in ipairs(lines) do add(l.s) end
    if changedQ == 0 then add("   no rarity changes") end
    add(string.format("   (%d award(s) change rarity; %d collection cop%s follow; the rest keep their rarity and note the new steps)", changedQ, nCopyR, nCopyR == 1 and "y" or "ies"))
    add("")
    add("Personal bests rebuilt from trustworthy history:" .. (#plan.pbs == 0 and " no change" or ""))
    for _, b in ipairs(plan.pbs) do
        add(string.format("   %s, %s \"%s\" (%s): personal best %s", TS.short(b.holder), b.obj.c, tostring(b.obj.st), b.obj.d and date("%m-%d", b.obj.d) or "?", b.new and "restored" or "removed"))
    end
    add("")
    add("No tale is rewritten; no Shiny is added or taken away; no award goes to anyone else.")
    add("To make these changes: /ts repair apply   (then /ts repair undo restores, or /ts repair confirm makes it permanent)")
    return table.concat(L, "\n")
end

function TS:Repair2Apply()
    local plan = self:Repair2Scan()
    if plan.done then return nil end
    local db = self.db
    local bk = { id = REPAIR2_ID, at = TS.now(), deletions = {}, copyDeletions = {}, unverified = {}, recon = {}, unclear = {}, patches = {}, removed = {} }
    -- flags, rarities and bests first (found by reference, still in place)
    local function setFields(obj, fields)
        for k, v in pairs(fields) do if v == NIL then obj[k] = nil else obj[k] = v end end
    end
    for _, pt in ipairs(plan.patches) do
        bk.patches[#bk.patches + 1] = { loc = pt.loc, old = pt.old }
        setFields(pt.obj, pt.new)
    end
    for _, rr in ipairs(plan.rerate) do
        -- (the locator holds the stat text, which re-rating leaves alone)
        bk.patches[#bk.patches + 1] = { loc = rr.loc, old = rr.old }
        setFields(rr.obj, rr.new)
    end
    for _, b in ipairs(plan.pbs) do
        bk.patches[#bk.patches + 1] = { loc = b.loc, old = { pb = b.old } }
        setFields(b.obj, { pb = b.new })
    end
    -- the removals (highest index first, so the others stay where they are)
    table.sort(plan.deletions, function(a, b) if a.run ~= b.run then return a.run < b.run end if a.list ~= b.list then return a.list < b.list end return a.idx > b.idx end)
    for _, d in ipairs(plan.deletions) do
        local run = db.runs[d.run]
        bk.deletions[#bk.deletions + 1] = { run = d.run, list = d.list, idx = d.idx, card = shallow(d.card) }
        table.remove(run[d.list], d.idx)
        run.removed = run.removed or {}
        run.removed[tostring(d.card.c) .. "|" .. tostring(d.card.who)] = REPAIR2_ID
        bk.removed[#bk.removed + 1] = { run = d.run, key = tostring(d.card.c) .. "|" .. tostring(d.card.who) }
    end
    table.sort(plan.copyDeletions, function(a, b) if a.p ~= b.p then return a.p < b.p end return a.idx > b.idx end)
    for _, d in ipairs(plan.copyDeletions) do
        bk.copyDeletions[#bk.copyDeletions + 1] = { p = d.p, idx = d.idx, card = shallow(d.card) }
        table.remove(db.players[d.p].cards, d.idx)
    end
    -- the inflated numbers
    for _, u in ipairs(plan.unverified) do
        local e = db.runs[u.run].unverified[u.name][u.stat]
        bk.unverified[#bk.unverified + 1] = { run = u.run, name = u.name, stat = u.stat, was = u.was or NIL, max = u.max or NIL }
        e.was, e.max = nil, nil
    end
    for _, r in ipairs(plan.recon) do
        local e = db.runs[r.run].reconcile[r.name][r.stat]
        bk.recon[#bk.recon + 1] = { run = r.run, name = r.name, stat = r.stat, overall = r.overall, s = r.s or NIL, why = r.why or NIL }
        e.overall = nil
        e.s = "min"
        e.why = "the whole-session count was inflated by the 0.40 tracking fault (cleared by repair " .. REPAIR2_ID .. ")"
    end
    for _, u in ipairs(plan.unclear) do
        bk.unclear[#bk.unclear + 1] = { run = u.run, old = u.old or NIL }
        db.runs[u.run].overallUnclear = "the 0.40 tracking fault inflated it; cleared by repair " .. REPAIR2_ID
    end
    for id in pairs(plan.runs) do if db.runs[id] then db.runs[id].r2 = REPAIR2_ID end end
    bk.runs = {}
    for id in pairs(plan.runs) do bk.runs[#bk.runs + 1] = id end
    db.repair2 = REPAIR2_ID
    db.repair2Backup = bk
    db.repairLog = db.repairLog or {}
    db.repairLog[#db.repairLog + 1] = { id = REPAIR2_ID, at = TS.now(), removed = #plan.deletions, rerated = #plan.rerate, flags = #plan.patches }
    self:Fire("TALES_CHANGED")
    return #plan.deletions, #plan.rerate, #plan.patches + #plan.pbs
end

function TS:Repair2Undo()
    local db = self.db
    local bk = db.repair2Backup
    if not bk then return nil end
    -- the removed cards back where they were (lowest index first)
    table.sort(bk.deletions, function(a, b) if a.run ~= b.run then return a.run < b.run end if a.list ~= b.list then return a.list < b.list end return a.idx < b.idx end)
    for _, d in ipairs(bk.deletions) do
        local run = db.runs[d.run]
        if run then
            run[d.list] = run[d.list] or {}
            table.insert(run[d.list], math.min(d.idx, #run[d.list] + 1), shallow(d.card))
        end
    end
    table.sort(bk.copyDeletions, function(a, b) if a.p ~= b.p then return a.p < b.p end return a.idx < b.idx end)
    for _, d in ipairs(bk.copyDeletions) do
        local p = db.players[d.p]
        if p then p.cards = p.cards or {}; table.insert(p.cards, math.min(d.idx, #p.cards + 1), shallow(d.card)) end
    end
    for _, r in ipairs(bk.removed or {}) do
        local run = db.runs[r.run]
        if run and run.removed then run.removed[r.key] = nil; if not next(run.removed) then run.removed = nil end end
    end
    -- the numbers
    for _, u in ipairs(bk.unverified) do
        local e = db.runs[u.run] and db.runs[u.run].unverified and db.runs[u.run].unverified[u.name] and db.runs[u.run].unverified[u.name][u.stat]
        if e then e.was = u.was ~= NIL and u.was or nil; e.max = u.max ~= NIL and u.max or nil end
    end
    for _, r in ipairs(bk.recon) do
        local e = db.runs[r.run] and db.runs[r.run].reconcile and db.runs[r.run].reconcile[r.name] and db.runs[r.run].reconcile[r.name][r.stat]
        if e then e.overall = r.overall; e.s = r.s ~= NIL and r.s or nil; e.why = r.why ~= NIL and r.why or nil end
    end
    for _, u in ipairs(bk.unclear) do
        if db.runs[u.run] then db.runs[u.run].overallUnclear = u.old ~= NIL and u.old or nil end
    end
    -- flags, rarities, bests (in reverse, so a field patched twice ends at its first value)
    for i = #bk.patches, 1, -1 do
        local pt = bk.patches[i]
        local obj = pt.loc and self:RepairFind(pt.loc)
        if obj then for k, v in pairs(pt.old) do if v == NIL then obj[k] = nil else obj[k] = v end end end
    end
    for _, id in ipairs(bk.runs or {}) do if db.runs[id] then db.runs[id].r2 = nil end end
    db.repair2, db.repair2Backup = nil, nil
    self:Fire("TALES_CHANGED")
    return true
end

-- make the repairs permanent: the originals kept for undo (r1's and r2's) are dropped
function TS:RepairConfirm()
    local db = self.db
    if not db.repair2 then return nil end
    local n = 0
    for _, run in pairs(db.runs or {}) do
        if run.repairBackup then run.repairBackup = nil; n = n + 1 end
    end
    db.repair2Backup = nil
    db.repair2Final = TS.now()
    return n
end

------------------------------------------------------------------------
-- (0.43) Repair 0.43-r3, decided by the user: every measured card is re-rated once on the 0.43 steps.
--   * The level it was earned at (saved with the card); a card that saved no level is left as it is (never guessed).
--   * Level-scaled cards (damage, healing, damage taken, Windfury): the level-60 steps, scaled down below 60 and
--     rounded; Epic the cap below 60; at 60 any earned card is at least Uncommon and Legendary is reachable.
--   * Count cards (interrupts, cleanses, purges, totems, pharmacy): one flat table, Legendary at any level.
--   * An earned card is never taken away: under the new first step it stays, as Common (Uncommon at 60 for a
--     level-scaled card). No card is made; no Shiny is touched; the number on the card is never changed.
-- Tales are never rewritten. /ts repair = dry run; apply; undo; /ts repair confirm makes it permanent.
------------------------------------------------------------------------
local REPAIR3_ID = "0.43-r3"
TS.REPAIR3_ID = REPAIR3_ID

function TS:Repair3Scan()
    local db = self.db
    local plan = { rerate = {}, skipped = 0, runs = {} }
    if db.repair3 then plan.done = db.repair3; return plan end
    local function rerate(loc, obj, label)
        if type(obj.tv) ~= "string" or obj.uv then return end
        local steps = self:Thresholds(obj.c)
        if not steps then return end
        local level = tonumber(obj.tv:match("@L(%d+)")) or tonumber(obj.lvl)
        if not level then plan.skipped = plan.skipped + 1; return end
        local v = obj.v or TS.StatNumber(obj)
        if not v then return end
        local reached = TS.RarityOn(obj.c, v, steps, level)
        local floor = ((TS.TEST_THRESHOLDS[obj.c] or {}).scale and level >= TS.LEGENDARY_LEVEL) and 2 or 1
        local q = math.max(floor, reached)
        local tv = stepsText(steps) .. "@L" .. level   -- (as a new card saves it: the level-60 steps and the level)
        if q ~= obj.q or tv ~= obj.tv then
            plan.rerate[#plan.rerate + 1] = { loc = loc, obj = obj, old = { q = obj.q, tv = obj.tv, rr = keepNil(obj.rr) },
                new = { q = q, tv = tv, rr = REPAIR3_ID }, label = label, v = v, level = level, below = reached == 0 }
        end
    end
    for id, run in pairs(db.runs or {}) do
        for _, list in ipairs({ "cards", "recorded" }) do
            for _, c in ipairs(run[list] or {}) do
                local before = #plan.rerate
                rerate(runLoc(id, list, c), c, { id = id, run = run, card = c, holder = c.who })
                if #plan.rerate > before then plan.runs[id] = true end
            end
        end
    end
    for pn, p in pairs(db.players or {}) do
        for _, pc in ipairs(p.cards or {}) do rerate(copyLoc(pn, pc), pc, nil) end
    end
    return plan
end

function TS:Repair3Report()
    local L = {}
    local function add(x) L[#L + 1] = x end
    local plan = self:Repair3Scan()
    if plan.done then
        add("Repair " .. REPAIR3_ID .. " is already applied" .. (self.db.repair3Final and " and confirmed (permanent)." or ". /ts repair undo restores; /ts repair confirm makes it permanent."))
        return table.concat(L, "\n")
    end
    add("TavernScribe repair " .. REPAIR3_ID .. " (dry run). Nothing has been changed.")
    add("")
    add("Re-rated on the 0.43 steps, at the level each card was earned (an earned card is never taken away):")
    local lines, changedQ, nCopy = {}, 0, 0
    for _, rr in ipairs(plan.rerate) do
        if rr.label then
            if rr.old.q ~= rr.new.q then
                changedQ = changedQ + 1
                lines[#lines + 1] = { t = rr.label.run.stop or 0, s = string.format("   %s, %s \"%s\" (%s, L%s): %s -> %s%s", cardTitle(rr.label.card, rr.label.run, rr.label.holder),
                    TS.short(rr.label.holder), tostring(rr.label.card.st), when(rr.label.run), tostring(rr.level), qname(rr.old.q), qname(rr.new.q),
                    rr.below and " (under the new first step: kept)" or "") }
            end
        else nCopy = nCopy + 1 end
    end
    table.sort(lines, function(a, b) if a.t ~= b.t then return a.t < b.t end return a.s < b.s end)
    for _, l in ipairs(lines) do add(l.s) end
    if changedQ == 0 then add("   no rarity changes") end
    add(string.format("   (%d award(s) change rarity; %d collection cop%s follow; the rest keep their rarity and note the new steps)", changedQ, nCopy, nCopy == 1 and "y" or "ies"))
    if plan.skipped > 0 then add(string.format("   %d card(s) saved no level and are left as they are.", plan.skipped)) end
    add("")
    add("No tale is rewritten; no number changes; no Shiny is added or taken away; no award goes to anyone else.")
    add("To make these changes: /ts repair apply   (then /ts repair undo restores, or /ts repair confirm makes it permanent)")
    return table.concat(L, "\n")
end

function TS:Repair3Apply()
    local plan = self:Repair3Scan()
    if plan.done then return nil end
    local db = self.db
    local bk = { id = REPAIR3_ID, at = TS.now(), patches = {} }
    for _, rr in ipairs(plan.rerate) do
        bk.patches[#bk.patches + 1] = { loc = rr.loc, old = rr.old }
        for k, v in pairs(rr.new) do if v == NIL then rr.obj[k] = nil else rr.obj[k] = v end end
    end
    for id in pairs(plan.runs) do if db.runs[id] then db.runs[id].r3 = REPAIR3_ID end end
    bk.runs = {}
    for id in pairs(plan.runs) do bk.runs[#bk.runs + 1] = id end
    db.repair3 = REPAIR3_ID
    db.repair3Backup = bk
    db.repairLog = db.repairLog or {}
    db.repairLog[#db.repairLog + 1] = { id = REPAIR3_ID, at = TS.now(), rerated = #plan.rerate }
    self:Fire("TALES_CHANGED")
    return #plan.rerate
end

function TS:Repair3Undo()
    local db = self.db
    local bk = db.repair3Backup
    if not bk then return nil end
    for i = #bk.patches, 1, -1 do
        local pt = bk.patches[i]
        local obj = pt.loc and self:RepairFind(pt.loc)
        if obj then for k, v in pairs(pt.old) do if v == NIL then obj[k] = nil else obj[k] = v end end end
    end
    for _, id in ipairs(bk.runs or {}) do if db.runs[id] then db.runs[id].r3 = nil end end
    db.repair3, db.repair3Backup = nil, nil
    self:Fire("TALES_CHANGED")
    return true
end

function TS:Repair3Confirm()
    local db = self.db
    if not db.repair3 then return nil end
    db.repair3Backup = nil
    db.repair3Final = TS.now()
    return true
end

------------------------------------------------------------------------
-- (0.43.4) Repair 0.43-r4: Counterspeller cards (Mage interrupts) re-rated on the Counterspell steps. RAISE ONLY:
-- a card is never lowered, no card is made, no number, Shiny or tale changes. Apply, undo, confirm like the others.
------------------------------------------------------------------------
local REPAIR4_ID = "0.43-r4"
TS.REPAIR4_ID = REPAIR4_ID

function TS:Repair4Scan()
    local db = self.db
    local plan = { rerate = {} }
    if db.repair4 then plan.done = db.repair4; return plan end
    local function rerate(loc, obj, class, label)
        if obj.c ~= "kicks" or class ~= "MAGE" or obj.uv or type(obj.tv) ~= "string" then return end
        local steps = self:Thresholds("kicks", "MAGE")
        local level = tonumber(obj.tv:match("@L(%d+)")) or tonumber(obj.lvl)
        local v = obj.v or TS.StatNumber(obj)
        if not level or not v then return end
        local q = TS.RarityOn("kicks", v, steps, level)
        if q > (obj.q or 0) then
            plan.rerate[#plan.rerate + 1] = { loc = loc, obj = obj, label = label, v = v,
                old = { q = obj.q, tv = obj.tv, rr = keepNil(obj.rr) },
                new = { q = q, tv = stepsText(steps) .. "@L" .. level, rr = REPAIR4_ID } }
        end
    end
    for id, run in pairs(db.runs or {}) do
        for _, list in ipairs({ "cards", "recorded" }) do
            for _, c in ipairs(run[list] or {}) do
                local m = c.who and run.members and run.members[c.who]
                rerate(runLoc(id, list, c), c, m and m.class, { run = run, card = c })
            end
        end
    end
    for pn, p in pairs(db.players or {}) do
        for _, pc in ipairs(p.cards or {}) do
            local run = pc.r and db.runs and db.runs[pc.r]
            local m = run and run.members and run.members[pn]
            rerate(copyLoc(pn, pc), pc, m and m.class, nil)
        end
    end
    return plan
end

function TS:Repair4Report()
    local plan = self:Repair4Scan()
    if plan.done then
        return "Repair " .. REPAIR4_ID .. " is already applied" .. (self.db.repair4Final and " and confirmed (permanent)." or ". /ts repair undo restores; /ts repair confirm makes it permanent.")
    end
    local L = { "TavernScribe repair " .. REPAIR4_ID .. " (dry run). Nothing has been changed.", "",
        "Counterspeller cards re-rated on the Counterspell steps (raise only; no card is ever lowered):" }
    local n = 0
    for _, rr in ipairs(plan.rerate) do
        if rr.label then
            n = n + 1
            L[#L + 1] = string.format("   %s \"%s\" (%s): %s -> %s", TS.short(rr.label.card.who), tostring(rr.label.card.st), when(rr.label.run), qname(rr.old.q), qname(rr.new.q))
        end
    end
    if n == 0 then L[#L + 1] = "   no rarity changes" end
    L[#L + 1] = ""
    L[#L + 1] = "No tale is rewritten; no number changes; no Shiny is added or taken away."
    L[#L + 1] = "To make these changes: /ts repair apply"
    return table.concat(L, "\n")
end

function TS:Repair4Apply()
    local plan = self:Repair4Scan()
    if plan.done then return nil end
    local db = self.db
    local bk = { id = REPAIR4_ID, at = TS.now(), patches = {} }
    for _, rr in ipairs(plan.rerate) do
        bk.patches[#bk.patches + 1] = { loc = rr.loc, old = rr.old }
        for k, v in pairs(rr.new) do rr.obj[k] = v end
    end
    db.repair4, db.repair4Backup = REPAIR4_ID, bk
    db.repairLog = db.repairLog or {}
    db.repairLog[#db.repairLog + 1] = { id = REPAIR4_ID, at = TS.now(), rerated = #plan.rerate }
    self:Fire("TALES_CHANGED")
    return #plan.rerate
end

function TS:Repair4Undo()
    local db = self.db
    local bk = db.repair4Backup
    if not bk then return nil end
    for i = #bk.patches, 1, -1 do
        local pt = bk.patches[i]
        local obj = pt.loc and self:RepairFind(pt.loc)
        if obj then for k, v in pairs(pt.old) do if v == NIL then obj[k] = nil else obj[k] = v end end end
    end
    db.repair4, db.repair4Backup = nil, nil
    self:Fire("TALES_CHANGED")
    return true
end

function TS:Repair4Confirm()
    local db = self.db
    if not db.repair4 then return nil end
    db.repair4Backup = nil
    db.repair4Final = TS.now()
    return true
end
