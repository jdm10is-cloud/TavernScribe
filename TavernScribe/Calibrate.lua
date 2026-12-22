-- TavernScribe: calibrating the performance cards. Every result in the saved runs, including those that earned
-- no card or weren't showcased, laid out per card: how many, the range, the middle, and where each result falls
-- on the running test thresholds. Read from the runs themselves, so nothing extra is stored.
local ADDON, TS = ...

-- each measured card: what number it goes by, for one member of one run
local METRICS = {
    { card = "damage",   what = "damage",            get = function(m) return m.stats.dmg end },
    { card = "healing",  what = "healing for others", get = function(m) return TS.HealForOthers and TS.HealForOthers(m) or m.stats.heal end },
    { card = "tank",     what = "damage taken",      get = function(m) return m.stats.taken end },
    { card = "windfury", what = "credited Windfury", get = function(m) return m.stats.given and m.stats.given.wf end },
    { card = "kicks",    what = "interrupts",        get = function(m) return m.stats.kicks end },
    { card = "dispels",  what = "afflictions cleansed from the company", get = function(m) return m.stats.cleansed or (not m.stats.purged and m.stats.dispels) or nil end },
    { card = "purge",    what = "enchantments stripped from the enemy", get = function(m) return m.stats.purged end },
    { card = "totems",   what = "totems",            get = function(m) return m.stats.totems end },
    -- (0.39) only results counted the current way, by kind; early runs (0.10's count of 76, for one) counted differently
    { card = "pharmacy", what = "combat consumables (each kind counted once a fight; older counts left out)", get = function(m) return m.stats.consumBy and m.stats.consum or nil end },
}
TS.CALIBRATION_METRICS = METRICS

local function median(t)
    if #t == 0 then return 0 end
    local m = math.floor((#t + 1) / 2)
    if #t % 2 == 1 then return t[m] end
    return (t[m] + t[m + 1]) / 2
end

-- (0.41) comparison profiles: shown in /ts calibrate only, never used for awards until approved
TS.THRESHOLD_PROFILES = {
    harder = { damage = { 250000, 500000, 850000, 1250000, 1800000 }, healing = { 150000, 300000, 550000, 850000, 1300000 },
        tank = { 150000, 300000, 500000, 800000, 1200000 }, windfury = { 10000, 25000, 60000, 120000, 200000 },
        kicks = { 8, 16, 30, 50, 80 }, dispels = { 10, 22, 40, 70, 110 }, purge = { 10, 22, 40, 70, 110 },
        totems = { 125, 200, 300, 425, 600 }, pharmacy = { 4, 8, 15, 25, 40 } },
    prestige = { damage = { 250000, 500000, 1000000, 1750000, 3000000 }, healing = { 150000, 300000, 600000, 1100000, 1800000 },
        tank = { 150000, 350000, 650000, 1000000, 1600000 }, windfury = { 10000, 30000, 75000, 160000, 300000 },
        kicks = { 8, 18, 35, 60, 100 }, dispels = { 10, 25, 50, 85, 140 }, purge = { 10, 25, 50, 85, 140 },
        totems = { 125, 200, 300, 450, 600 }, pharmacy = { 4, 8, 15, 25, 40 } },
}
-- which run number each measured card goes by (for its reliability)
local REL_STAT = { damage = "dmg", healing = "heal", tank = "taken", kicks = "kicks", dispels = "dispels", purge = "dispels" }

-- the step a value reaches on the current thresholds (0: below the first), or on a comparison profile
local function step(card, v, level, profile)
    local steps = profile and TS.THRESHOLD_PROFILES[profile] and TS.THRESHOLD_PROFILES[profile][card] or TS:Thresholds(card)
    if not steps then return nil end
    return TS.RarityOn(card, v, steps, level)   -- (0.43) the same rule the awards use
end
TS.CalibrationStep = step

-- every result: { v, level, dungeon, minutes, who, shown (card in the tale), recorded (kept, not shown), date }
function TS:CalibrationResults(card)
    local get
    for _, mt in ipairs(METRICS) do if mt.card == card then get = mt.get end end
    local out = {}
    if not get then return out end
    for _, run in pairs(self.db.runs or {}) do
        local minutes = math.floor(((run.stop or 0) - (run.start or 0)) / 60 + 0.5)
        for name, m in pairs(run.members or {}) do
            local v = m.stats and tonumber(get(m))
            if v and v > 0 then
                local shown, recorded = false, false
                for _, c in ipairs(run.cards or {}) do if c.c == card and (c.who == name or (type(c.with) == "table" and c.with[1] and table.concat(c.with, ","):find(name, 1, true))) then shown = true end end
                for _, c in ipairs(run.recorded or {}) do if c.c == card and c.who == name then recorded = true end end
                -- context: active combat (the meter's fight lengths), full or partial part, finished or not, and for
                -- Windfury how sure the credit is and how many shamans were giving it
                local combat = 0
                for _, f in pairs(run.meter or {}) do if type(f) == "table" and f.dur then combat = combat + f.dur end end
                local part = TS.Participation and TS:Participation(run, name) or "?"
                local finished = TS.RunFinished and TS:RunFinished(run)
                local providers, confidence
                if card == "windfury" then
                    providers = 0
                    local given, shared, unnamed = 0, 0, 0
                    for _, o in pairs(run.members) do
                        local g = o.stats and o.stats.given and o.stats.given.wf or 0
                        if g > 0 then providers = providers + 1; given = given + g end
                    end
                    for _, sh in pairs(run.sharedGiven or {}) do if sh.key == "wf" then shared = shared + sh.amount end end
                    unnamed = (run.unnamedGiven and run.unnamedGiven.wf) or 0
                    local total = given + shared + unnamed
                    confidence = total > 0 and math.floor(given / total * 100 + 0.5) or nil
                    if shared > 0 then providers = math.max(providers, 2) end
                end
                local tv, awardedQ
                for _, c in ipairs(run.cards or {}) do if c.c == card and c.who == name then tv = c.tv; awardedQ = c.q end end
                for _, c in ipairs(run.recorded or {}) do if c.c == card and c.who == name then tv = tv or c.tv; awardedQ = awardedQ or c.q end end
                local role = TS.VoteRole and TS:VoteRole(run, name)
                -- (0.41) how far the number can be trusted. A 0.40 run whose saved number is the whole-session count
                -- well above its own fight count was inflated by the hidden-read bug: never calibration evidence
                local rel
                local rs = REL_STAT[card]
                local re = rs and run.reconcile and run.reconcile[name] and run.reconcile[name][rs]
                if type(re) == "table" then
                    if re.s then rel = re.s
                    elseif re.overall and re.fights and re.overall > re.fights and (run.overallResets or 0) > (run.meterResets or 0)
                        and math.floor(v) >= math.floor(re.overall) - 1 then rel = "unverified" end
                end
                if rs and run.unverified and run.unverified[name] and run.unverified[name][rs] then rel = "unverified" end
                local active = run.ledger and run.ledger.active
                if (not active or active == 0) and combat > 0 then active = combat end
                out[#out + 1] = { v = v, level = m.level, dungeon = run.dungeon, minutes = minutes, who = name, shown = shown, recorded = recorded, d = run.stop,
                    combat = combat > 0 and math.floor(combat / 60 + 0.5) or nil, part = part, finished = finished, providers = providers, confidence = confidence, tv = tv, awardedQ = awardedQ, role = role,
                    rel = rel, perMin = (active and active > 60) and (v / (active / 60)) or nil }
            end
        end
    end
    table.sort(out, function(a, b) return a.v < b.v end)
    return out
end

function TS:CalibrationReport()
    local lines = { "TavernScribe calibration (" .. (self.version or "?") .. "), " .. date("%Y-%m-%d %H:%M"),
        "Every result in the saved runs, including those with no card. Steps = the running test thresholds (level 60; amounts scale with level).",
        "Harder and prestige are comparison profiles only; awards still use the current steps. Unverified results are never used.",
        "Test thresholds are " .. ((self.db.settings.testThresholds == false) and "OFF" or "on") .. ". Level scaling is linear for now, an experiment;"
            .. " some measures may need a different scaling later.", "" }
    for _, mt in ipairs(METRICS) do
        local res = self:CalibrationResults(mt.card)
        local steps = self:Thresholds(mt.card) or {}
        local own = self.db.thresholds and self.db.thresholds[mt.card]
        lines[#lines + 1] = string.format("== %s (%s): %d results. Steps: %s%s", mt.card, mt.what, #res,
            table.concat(steps, " / "), own and " (your own)" or "")
        -- (0.41) only trustworthy results are evidence for balancing; the rest are counted, not used
        local all = res
        local bad, low = 0, 0
        res = {}
        for _, r in ipairs(all) do
            if r.rel == "unverified" then bad = bad + 1
            else res[#res + 1] = r; if r.rel == "min" then low = low + 1 end end
        end
        if bad > 0 or low > 0 then
            lines[#lines + 1] = string.format("   %d reliable result(s) used%s%s.", #res,
                bad > 0 and (" · " .. bad .. " unverified left out") or "", low > 0 and (" · " .. low .. " of those are verified minimums") or "")
        end
        if #res > 0 and #res < 30 then lines[#lines + 1] = "   (a small sample: " .. #res .. " results; at least 30 are wanted before trusting these splits)" end
        if #res > 0 then
            local vals, sum = {}, 0
            for i, r in ipairs(res) do vals[i] = r.v; sum = sum + r.v end
            local function pct(p) return vals[math.max(1, math.min(#vals, math.floor(#vals * p + 0.5)))] end
            lines[#lines + 1] = string.format("   lowest %s · median %s · average %s · highest %s%s",
                TS.FormatNumber(vals[1]), TS.FormatNumber(median(vals)), TS.FormatNumber(sum / #vals), TS.FormatNumber(vals[#vals]),
                #vals >= 10 and string.format(" · top 25%% from %s · top 10%% from %s", TS.FormatNumber(pct(0.75)), TS.FormatNumber(pct(0.9))) or "")
            local rates = {}
            for _, r in ipairs(res) do if r.perMin then rates[#rates + 1] = r.perMin end end
            table.sort(rates)
            if #rates > 0 then
                lines[#lines + 1] = string.format("   per minute in combat (research only): median %s, highest %s, from %d results",
                    TS.FormatNumber(math.floor(median(rates))), TS.FormatNumber(math.floor(rates[#rates])), #rates)
            end
            local function pc(n) return n .. " (" .. math.floor(n / #res * 100 + 0.5) .. "%)" end
            for _, prof in ipairs({ { nil, "current" }, { "harder", "harder (comparison)" }, { "prestige", "prestige (comparison)" } }) do
                if not prof[1] or TS.THRESHOLD_PROFILES[prof[1]][mt.card] then
                    local dist = { [0] = 0, 0, 0, 0, 0, 0 }
                    for _, r in ipairs(res) do local q = step(mt.card, r.v, r.level, prof[1]) or 0; dist[q] = dist[q] + 1 end
                    lines[#lines + 1] = "   " .. prof[2] .. ": no card " .. pc(dist[0]) .. " · Common " .. pc(dist[1]) .. " · Uncommon " .. pc(dist[2])
                        .. " · Rare " .. pc(dist[3]) .. " · Epic " .. pc(dist[4]) .. " · Legendary " .. pc(dist[5])
                end
            end
            -- by dungeon, by level band, by how much of the run, finished or not
            local function group(keyOf, label)
                local g, order = {}, {}
                for _, r in ipairs(res) do
                    local k = keyOf(r)
                    if k then
                        if not g[k] then g[k] = {}; order[#order + 1] = k end
                        table.insert(g[k], r.v)
                    end
                end
                table.sort(order, function(a, b) return tostring(a) < tostring(b) end)
                local parts = {}
                for _, k in ipairs(order) do
                    local vals = g[k]
                    table.sort(vals)
                    parts[#parts + 1] = string.format("%s: %d, median %s", tostring(k), #vals, TS.FormatNumber(median(vals)))
                end
                if #parts > 0 then lines[#lines + 1] = "   " .. label .. ": " .. table.concat(parts, " · ") end
            end
            group(function(r) return r.dungeon end, "by dungeon")
            group(function(r) return r.role end, "by role (" .. ((mt.card == "healing") and "only the healers count for healing" or "the part they played") .. ")")
            group(function(r) return r.level and (math.floor(r.level / 10) * 10 .. "s") or nil end, "by level")
            group(function(r) return (r.part == "full" and "whole run") or (r.part and r.part ~= "?" and "part of it") or nil end, "by participation")
            group(function(r) return (r.finished == true and "finished") or (r.finished == false and "unfinished") or nil end, "by outcome")
            if mt.card == "windfury" then
                group(function(r) return r.providers and ((r.providers >= 2) and "two or more shamans" or "one shaman") or nil end, "by providers")
            end
            -- the most recent dozen, with their context
            local recent = {}
            for _, r in ipairs(res) do recent[#recent + 1] = r end
            table.sort(recent, function(a, b) return (a.d or 0) > (b.d or 0) end)
            for i = 1, math.min(12, #recent) do
                local r = recent[i]
                local q = step(mt.card, r.v, r.level) or 0
                -- today's steps and the award actually given are two different things: both shown
                local awarded = r.awardedQ and ((TS.QUALITY[r.awardedQ] or {}).name or tostring(r.awardedQ)) or nil
                lines[#lines + 1] = string.format("   %s  %-14s L%s  %-22s %3d min%s  -> on today's steps: %s%s",
                    r.d and date("%m-%d", r.d) or "?", TS.short(r.who), tostring(r.level or "?"), (r.dungeon or "?"):sub(1, 22), r.minutes or 0,
                    r.combat and (" (" .. r.combat .. " in combat)") or "",
                    q == 0 and "no card" or ((TS.QUALITY[q] or {}).name or tostring(q)),
                    awarded and ("  · awarded: " .. awarded .. (r.shown and " (shown)" or " (recorded)")) or "")
                lines[#lines + 1] = "      " .. TS.FormatNumber(r.v) .. (r.part and r.part ~= "full" and r.part ~= "?" and ("  · " .. r.part) or "")
                    .. (r.finished == false and "  · unfinished" or "")
                    .. (r.confidence and ("  · " .. r.confidence .. "% of the run's Windfury credited to one shaman") or "")
                    .. (r.tv and ("  · judged on " .. r.tv) or "")
            end
        end
        lines[#lines + 1] = ""
    end
    -- (0.45.17) role pressure, for the Epic tanking and healing steps (not given until these have evidence)
    for _, card in ipairs({ "tank", "healing" }) do
        local g, order = {}, {}
        for _, run in pairs(self.db.runs or {}) do
            for _, c in ipairs(run.cards or {}) do
                local m = c.c == card and type(c.pm) == "table" and run.members and run.members[c.who]
                local l = m and tonumber(m.level)
                if l and c.pm.rate then
                    local b = math.min(60, math.floor(l / 10) * 10)
                    if not g[b] then g[b] = { rate = {}, party = {}, share = {}, cover = {} }; order[#order + 1] = b end
                    table.insert(g[b].rate, c.pm.rate)
                    if c.pm.pr then table.insert(g[b].party, c.pm.pr) end
                    table.insert(g[b].share, c.pm.sh or 0)
                    if (c.pm.n or 0) > 0 then table.insert(g[b].cover, math.floor((c.pm.f or 0) / c.pm.n * 100 + 0.5)) end
                end
            end
        end
        table.sort(order)
        lines[#lines + 1] = "== role pressure, " .. card .. " (per second in combat; Epic waits for 40+ evidence)"
        if #order == 0 then lines[#lines + 1] = "   no role-tiered " .. card .. " cards yet" end
        for _, b in ipairs(order) do
            local t = g[b]
            for _, v in pairs(t) do table.sort(v) end
            lines[#lines + 1] = string.format("   %d%s: %d runs · rate median %s · party taken median %s · share median %s%% · fights covered median %s%%",
                b, b < 60 and ("-" .. (b + 9)) or "", #t.rate, tostring(median(t.rate)), tostring(#t.party > 0 and median(t.party) or "-"),
                tostring(median(t.share)), tostring(#t.cover > 0 and median(t.cover) or "-"))
        end
        lines[#lines + 1] = ""
    end
    lines[#lines + 1] = "Change a card's steps: /ts threshold <card> <1>,<2>,<3>,<4>,<5>   (back to the defaults: /ts threshold <card> reset)"
    return table.concat(lines, "\n")
end

function TS:ThresholdsText()
    local out = { "Test thresholds (level 60 amounts; scaled by level where marked):" }
    for _, mt in ipairs(METRICS) do
        local s = self:Thresholds(mt.card) or {}
        local own = self.db.thresholds and self.db.thresholds[mt.card]
        out[#out + 1] = "  " .. mt.card .. ": " .. table.concat(s, " / ") .. ((TS.TEST_THRESHOLDS[mt.card] or {}).scale and "  (scaled)" or "")
            .. (own and "  [yours]" or "")
    end
    return table.concat(out, "\n")
end

-- /ts threshold windfury 5000,15000,35000,70000,125000   or   /ts threshold windfury reset
function TS:SetThreshold(card, spec)
    if not TS.TEST_THRESHOLDS[card] then return TS.Print("No test thresholds for '" .. tostring(card) .. "'. Cards: damage, healing, tank, windfury, kicks, dispels, totems.") end
    self.db.thresholds = self.db.thresholds or {}
    if spec == "reset" then
        self.db.thresholds[card] = nil
        return TS.Print(card .. ": back to the default steps.")
    end
    local t = {}
    for n in tostring(spec or ""):gmatch("[%d%.]+") do t[#t + 1] = tonumber(n) end
    if #t ~= 5 then return TS.Print("Give five steps, lowest first: /ts threshold " .. card .. " 1,2,3,4,5") end
    for i = 2, 5 do if t[i] < t[i - 1] then return TS.Print("Each step must be at least the one before it.") end end
    t.scale = TS.TEST_THRESHOLDS[card].scale
    self.db.thresholds[card] = t
    TS.Print(card .. " steps: " .. table.concat(t, " / ") .. ". New runs use them; earlier cards keep the rarity they were given.")
end
