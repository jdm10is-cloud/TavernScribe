-- TavernScribe: /ts meters - what combat information does this game client give addons?
-- Everything here only READS. Nothing subscribes to the combat log, and nothing resets
-- or changes Blizzard's damage meter. Results are also saved to TavernScribeDB.metersReport.
local ADDON, TS = ...

local function issecret(v) return issecretvalue ~= nil and issecretvalue(v) == true end

------------------------------------------------------------------------
-- Passive recorders (run from login so a report covers your whole session)
------------------------------------------------------------------------
local P = {
    since = time(), fights = 0, encounters = 0,
    blocked = {},
    casts = 0, castsParty = 0, castSecret = 0, castNames = {}, castNameCount = 0,
    ucombat = 0, ucombatSecret = 0, ucombatActions = {},
    snapshot = nil,
}
TS.probe = P

local function addUnique(list, key, max)
    if not list[key] and (list.__n or 0) < (max or 12) then
        list[key] = true
        list.__n = (list.__n or 0) + 1
    end
end

-- Any action the game blocks for ANY addon (so we'd notice if TavernScribe ever does again)
local function onBlocked(event)
    return function(self, addon, func)
        local entry = date("%H:%M:%S") .. " " .. event .. " " .. tostring(addon) .. " -> " .. tostring(func)
        table.insert(P.blocked, entry)
        if addon == ADDON and self.db then
            self.db.blockedLog = self.db.blockedLog or {}
            table.insert(self.db.blockedLog, 1, date("%m-%d ") .. entry)
            while #self.db.blockedLog > 10 do table.remove(self.db.blockedLog) end
            TS.Print("|cffff6060The game blocked an action from TavernScribe:|r " .. tostring(func) .. ". Please tell the author.")
        end
    end
end
TS:RegisterEvent("ADDON_ACTION_BLOCKED", onBlocked("BLOCKED"))
TS:RegisterEvent("ADDON_ACTION_FORBIDDEN", onBlocked("FORBIDDEN"))

TS:RegisterEvent("ENCOUNTER_START", function() P.encounters = P.encounters + 1 end)

-- Spell casts by you and your party (potions, interrupts, heals would show up here)
local unitFrame = CreateFrame("Frame")
local units = { "player", "party1", "party2", "party3", "party4" }
local function spellName(id)
    if C_Spell and C_Spell.GetSpellName then return C_Spell.GetSpellName(id) end
    if GetSpellInfo then return (GetSpellInfo(id)) end
end
pcall(function()
    if unitFrame.RegisterUnitEvent then
        unitFrame:RegisterUnitEvent("UNIT_SPELLCAST_SUCCEEDED", unpack(units))
        unitFrame:RegisterUnitEvent("UNIT_COMBAT", unpack(units))
    end
end)
unitFrame:SetScript("OnEvent", function(_, event, unit, a, b, c)
    pcall(function()
        if event == "UNIT_SPELLCAST_SUCCEEDED" then
            P.casts = P.casts + 1
            if unit ~= "player" then P.castsParty = P.castsParty + 1 end
            local id = b
            if issecret(id) then P.castSecret = P.castSecret + 1; return end
            local name = spellName(id)
            if name and not issecret(name) then
                addUnique(P.castNames, (unit == "player" and "" or "[party] ") .. name, 14)
            end
        elseif event == "UNIT_COMBAT" then
            -- a = action (WOUND, HEAL, DODGE...), b = indicator, c = amount
            P.ucombat = P.ucombat + 1
            if issecret(a) or issecret(c) then P.ucombatSecret = P.ucombatSecret + 1; return end
            addUnique(P.ucombatActions, tostring(a), 10)
            local key = tostring(unit) .. " " .. tostring(a)
            P.swings = P.swings or {}
            P.swings[key] = (P.swings[key] or 0) + 1
        end
    end)
end)

------------------------------------------------------------------------
-- Reading Blizzard's damage meter (C_DamageMeter)
------------------------------------------------------------------------
local stats
local function resetStats() stats = { readable = 0, secret = 0, names = 0, amtOK = 0, amtHidden = 0 } end

-- Describe any value in a few lines without ever comparing or doing math on secrets.
local function describe(v, depth, out, indent, budget)
    indent = indent or ""
    if budget.n <= 0 then return end
    if issecret(v) then
        stats.secret = stats.secret + 1
        out[#out + 1] = indent .. "<hidden>"
        budget.n = budget.n - 1
        return
    end
    local t = type(v)
    if t ~= "table" then
        if t == "number" then stats.readable = stats.readable + 1 end
        if t == "string" then stats.names = stats.names + 1; v = v:sub(1, 40) end
        out[#out + 1] = indent .. t .. " " .. tostring(v)
        budget.n = budget.n - 1
        return
    end
    if depth <= 0 then out[#out + 1] = indent .. "{...}"; budget.n = budget.n - 1; return end
    local keys = {}
    local ok = pcall(function() for k in pairs(v) do keys[#keys + 1] = k end end)
    if not ok then out[#out + 1] = indent .. "<table can't be read>"; stats.secret = stats.secret + 1; return end
    table.sort(keys, function(x, y) return tostring(x) < tostring(y) end)
    local shown = 0
    for _, k in ipairs(keys) do
        if shown >= 8 or budget.n <= 0 then
            out[#out + 1] = indent .. "... (" .. #keys .. " entries)"
            break
        end
        shown = shown + 1
        local child = v[k]
        if type(child) == "table" and not issecret(child) then
            out[#out + 1] = indent .. tostring(k) .. ":"
            budget.n = budget.n - 1
            describe(child, depth - 1, out, indent .. "  ", budget)
        else
            local sub = {}
            local kn = tostring(k):lower()
            if kn:find("amount") or kn:find("total") or kn:find("persec") or kn:find("value") then
                if issecret(child) then stats.amtHidden = stats.amtHidden + 1
                elseif type(child) == "number" then stats.amtOK = stats.amtOK + 1 end
            end
            describe(child, 0, sub, "", { n = 1 })
            out[#out + 1] = indent .. tostring(k) .. " = " .. (sub[1] or "?")
            budget.n = budget.n - 1
        end
    end
end

local function enumValues(name, fallback)
    local e = Enum and Enum[name]
    local list = {}
    if type(e) == "table" then
        for k, v in pairs(e) do if type(v) == "number" then list[#list + 1] = { k, v } end end
        table.sort(list, function(a, b) return a[2] < b[2] end)
    end
    if #list == 0 then for _, v in ipairs(fallback) do list[#list + 1] = { "#" .. v, v } end end
    return list
end

local function call(out, label, fn, ...)
    local res = { pcall(fn, ...) }
    if not res[1] then
        out[#out + 1] = label .. " -> error: " .. tostring(res[2]):sub(1, 90)
        return nil
    end
    if res[2] == nil then out[#out + 1] = label .. " -> nothing"; return nil end
    out[#out + 1] = label .. " ->"
    describe(res[2], 3, out, "    ", { n = 30 })
    return res[2]
end

local function readDamageMeter(out)
    local dm = C_DamageMeter
    if not dm then out[#out + 1] = "C_DamageMeter: not present"; return end
    resetStats()
    local fns = {}
    for k, v in pairs(dm) do if type(v) == "function" then fns[#fns + 1] = k end end
    table.sort(fns)
    out[#out + 1] = "C_DamageMeter: " .. table.concat(fns, ", ")

    local names = {}
    if Enum then for k in pairs(Enum) do if tostring(k):find("DamageMeter") then names[#names + 1] = k end end end
    table.sort(names)
    for _, n in ipairs(names) do
        local vals = {}
        for _, kv in ipairs(enumValues(n, {})) do vals[#vals + 1] = kv[1] .. "=" .. kv[2] end
        out[#out + 1] = "Enum." .. n .. ": " .. table.concat(vals, ", ")
    end

    if dm.IsDamageMeterAvailable then call(out, "IsDamageMeterAvailable()", dm.IsDamageMeterAvailable) end
    local sessions
    if dm.GetAvailableCombatSessions then sessions = call(out, "GetAvailableCombatSessions()", dm.GetAvailableCombatSessions) end

    local sessionTypes = enumValues("DamageMeterSessionType", { 0, 1, 2 })
    local meterTypes = enumValues("DamageMeterType", { 0, 1, 2, 3, 4, 5 })
    local guid = UnitGUID("player")

    for _, st in ipairs(sessionTypes) do
        if dm.GetSessionDurationSeconds then
            call(out, "GetSessionDurationSeconds(" .. st[1] .. ")", dm.GetSessionDurationSeconds, st[2])
        end
        for _, mt in ipairs(meterTypes) do
            if dm.GetCombatSessionFromType then
                call(out, "GetCombatSessionFromType(" .. st[1] .. ", " .. mt[1] .. ")", dm.GetCombatSessionFromType, st[2], mt[2])
            end
        end
        if dm.GetCombatSessionSourceFromType and guid then
            call(out, "GetCombatSessionSourceFromType(" .. st[1] .. ", " .. meterTypes[1][1] .. ", me)",
                dm.GetCombatSessionSourceFromType, st[2], meterTypes[1][2], guid)
        end
    end

    -- First listed session by id, if the list gave us one
    if type(sessions) == "table" and not issecret(sessions) and dm.GetCombatSessionFromID then
        local first = sessions[1]
        local id = type(first) == "table" and (first.sessionID or first.id) or first
        if id ~= nil and not issecret(id) then
            call(out, "GetCombatSessionFromID(" .. tostring(id) .. ", " .. meterTypes[1][1] .. ")",
                dm.GetCombatSessionFromID, id, meterTypes[1][2])
            if dm.GetCombatSessionSourceFromID and guid then
                call(out, "GetCombatSessionSourceFromID(" .. tostring(id) .. ", " .. meterTypes[1][1] .. ", me)",
                    dm.GetCombatSessionSourceFromID, id, meterTypes[1][2], guid)
            end
        end
    end

    -- Everyone's lines by spell, for every kind of meter (damage, healing, absorbs...).
    -- This is how we learn which effects show up and under whom (Thorns under the warrior wearing it...).
    if dm.GetCombatSessionFromType and dm.GetCombatSessionSourceFromType then
        local overall = Enum and Enum.DamageMeterSessionType and Enum.DamageMeterSessionType.Overall or 0
        for _, mt in ipairs(meterTypes) do
            out[#out + 1] = ""
            out[#out + 1] = "== " .. mt[1] .. " by spell, each member (whole session) =="
            local ok, sess = pcall(dm.GetCombatSessionFromType, overall, mt[2])
            local srcs = ok and type(sess) == "table" and not issecret(sess) and sess.combatSources
            if type(srcs) ~= "table" or issecret(srcs) then
                out[#out + 1] = "(not readable)"
            elseif #srcs == 0 then
                out[#out + 1] = "(nothing yet)"
            else
                for _, src in ipairs(srcs) do
                    local nm = type(src) == "table" and src.name
                    local g = type(src) == "table" and src.sourceGUID
                    if type(nm) == "string" and not issecret(nm) then
                        if g == nil or issecret(g) then
                            out[#out + 1] = nm .. ": (no readable id, can't open the breakdown)"
                        else
                            local ok2, det = pcall(dm.GetCombatSessionSourceFromType, overall, mt[2], g)
                            local spells = ok2 and type(det) == "table" and not issecret(det) and det.combatSpells
                            local parts = {}
                            if type(spells) == "table" and not issecret(spells) then
                                for i, sp in ipairs(spells) do
                                    if i > 25 then parts[#parts + 1] = "... (" .. #spells .. " lines)"; break end
                                    local id, amt = sp.spellID, sp.totalAmount
                                    if issecret(id) or issecret(amt) then
                                        parts[#parts + 1] = "<hidden>"
                                    else
                                        local sn = spellName(id) or ("spell " .. tostring(id))
                                        if type(sp.creatureName) == "string" and not issecret(sp.creatureName) and sp.creatureName ~= "" then
                                            sn = sn .. " (" .. sp.creatureName .. ")"
                                        end
                                        parts[#parts + 1] = string.format("%s #%s = %s", sn, tostring(id), tostring(math.floor(tonumber(amt) or 0)))
                                    end
                                end
                            end
                            out[#out + 1] = nm .. ": " .. (#parts > 0 and table.concat(parts, "; ") or "(breakdown not readable)")
                        end
                    end
                end
            end
        end
    end
    return stats
end

-- Take a quiet snapshot a few seconds after each fight ends, so the report has
-- a real fight in it even if you check later.
TS:RegisterEvent("PLAYER_REGEN_DISABLED", function() P.fights = P.fights + 1 end)
TS:RegisterEvent("PLAYER_REGEN_ENABLED", function()
    C_Timer.After(3, function()
        if InCombatLockdown and InCombatLockdown() then return end
        local out = {}
        local ok, s = pcall(readDamageMeter, out)
        if ok then
            P.snapshot = { at = date("%H:%M:%S"), lines = out, stats = s }
        end
    end)
end)

------------------------------------------------------------------------
-- Report
------------------------------------------------------------------------
local function list(t)
    local r = {}
    for k in pairs(t) do if k ~= "__n" then r[#r + 1] = k end end
    table.sort(r)
    return #r > 0 and table.concat(r, ", ") or "none"
end

local function verdict(s)
    if not s then return "no data" end
    local tail = " (amounts: " .. s.amtOK .. " readable, " .. s.amtHidden .. " hidden; all values: "
        .. s.readable .. " readable, " .. s.secret .. " hidden)"
    if s.amtOK > 0 and s.amtHidden == 0 then return "YES" .. tail end
    if s.amtOK > 0 then return "PARTLY" .. tail end
    if s.amtHidden > 0 then return "NO, amounts are hidden" .. tail end
    return "no amounts came back yet, try after a fight" .. tail
end

function TS:RunMetersCheck() return self:ReportMeters() end

function TS:ReportMeters()
    local L = {}
    local function add(s) L[#L + 1] = s end
    local _, build, _, toc = GetBuildInfo()
    add("TavernScribe " .. self.version .. " meters check, " .. date("%Y-%m-%d %H:%M"))
    add("Client: " .. tostring(build) .. " / interface " .. tostring(toc))
    add("Combat log: not used (blocked for addons on this client). Damage meter used: " .. tostring(self:MeterAvailable()))
    add("issecretvalue exists: " .. tostring(issecretvalue ~= nil))
    add("GetTalentTabInfo: " .. tostring(GetTalentTabInfo ~= nil) .. ", my spec: " .. tostring(self:MySpec()))
    do
        local parts = {}
        for i = 1, 3 do
            local raw = {}
            if GetTalentTabInfo then
                local r = { pcall(GetTalentTabInfo, i) }
                for k = 2, math.min(#r, 7) do raw[#raw + 1] = tostring(r[k]):sub(1, 20) end
            end
            local _, a = pcall(TS.tabInfoPoints, i)
            local _, b = pcall(TS.rankPoints, i)
            parts[#parts + 1] = "tree " .. i .. ": tab info [" .. table.concat(raw, ", ") .. "] = " .. tostring(a)
                .. ", counted ranks = " .. tostring(b)
        end
        add("Talents: " .. table.concat(parts, " | "))
    end
    add("NotifyInspect: " .. tostring(NotifyInspect ~= nil) .. ", GetInspectSpecialization: " .. tostring(GetInspectSpecialization ~= nil))
    do
        local ok, cost = pcall(self.RepairCost, self)
        add("Repair cost of my gear right now: " .. ((ok and cost) and TS.Money(cost) or ("unknown" .. (ok and "" or (" (" .. tostring(cost) .. ")")))))
    end
    add("Fights since login: " .. P.fights .. ", boss encounters: " .. P.encounters)
    add("")
    add("== Blocked actions since login ==")
    if #P.blocked == 0 then add("none") else for _, b in ipairs(P.blocked) do add(b) end end
    add("")
    add("== Spell casts (you + party) ==")
    add("Seen: " .. P.casts .. " (party: " .. P.castsParty .. "), spell hidden: " .. P.castSecret)
    add("Spells seen: " .. list(P.castNames))
    add("")
    add("== Unit combat (hits and heals on you + party) ==")
    add("Seen: " .. P.ucombat .. ", hidden: " .. P.ucombatSecret .. ", kinds: " .. list(P.ucombatActions))
    add("")
    do   -- (0.45) can the tank cards be built? avoided swings per unit, and whether threat can be read
        local parts = {}
        for k, n in pairs(P.swings or {}) do parts[#parts + 1] = k .. " " .. n end
        table.sort(parts)
        add("Per unit: " .. (#parts > 0 and table.concat(parts, ", ") or "nothing yet"))
        if not UnitDetailedThreatSituation then add("Threat: no UnitDetailedThreatSituation on this client")
        else
            local ok, tanking, status, pct, raw, value = pcall(UnitDetailedThreatSituation, "player", "target")
            local function show(v) if issecret(v) then return "hidden" end return tostring(v) end
            add("Threat on my target (run this in a fight): " .. (ok and ("tanking " .. show(tanking) .. ", status " .. show(status) .. ", percent " .. show(pct) .. ", value " .. show(value)) or "blocked"))
        end
        local run = self.run
        if run then
            local n = 0
            for _ in pairs(run.bossFights or {}) do n = n + 1 end
            add("Boss fights marked this run: " .. n .. (run.splitUnsure and " (some could not be marked)" or ""))
        end
        add("")
    end
    add("== Damage meter, read now ==")
    local now = {}
    local ok, s = pcall(readDamageMeter, now)
    if not ok then add("error: " .. tostring(s)); s = nil end
    add("Readable: " .. verdict(s))
    for _, l in ipairs(now) do add(l) end
    add("")
    add("== Buffs: who cast them (for crediting Thorns, Retribution Aura, Windfury, Judgement of Light) ==")
    if self.AuraProbeReport then
        local ok2, lines = pcall(self.AuraProbeReport, self)
        if ok2 then for _, l in ipairs(lines) do add(l) end else add("error: " .. tostring(lines)) end
    end
    if self.Probe17Report then
        add("")
        add("== Probe 0.44.17: bosses, deaths/Feign Death, totems, cleanse credit, meter fields ==")
        local okP, lines = pcall(self.Probe17Report, self)
        if okP then for _, l in ipairs(lines) do add(l) end else add("error: " .. tostring(lines)) end
    end
    -- Windfury, fight by fight (this run, else the last one recorded)
    local wfRun = self.run
    if not wfRun then
        for _, r in pairs(self.db.runs or {}) do if r.meter and (not wfRun or (r.stop or 0) > (wfRun.stop or 0)) then wfRun = r end end
    end
    if wfRun and self.WindfuryDiagnostics then
        local ok3, lines = pcall(self.WindfuryDiagnostics, self, wfRun)
        if ok3 and #lines > 0 then
            add("")
            add("== Windfury, fight by fight (" .. tostring(wfRun.dungeon) .. (self.run and ", this run" or ", the last run") .. ") ==")
            for _, l in ipairs(lines) do add("  " .. l) end
        end
    end
    -- the run's fights added up vs the meter's whole session over the same time
    if wfRun and wfRun.reconcile then
        add("")
        add("== This run: fight by fight vs the meter's whole session ==" .. (wfRun.reconcileBroken and " (the meter was reset during the run: fight by fight only)" or ""))
        for name, r in pairs(wfRun.reconcile) do
            local parts = {}
            for _, stat in ipairs({ "dmg", "heal", "kicks", "dispels" }) do
                local e = r[stat]
                -- (0.42) a stat without a whole-session reading has no e.overall (or, from older saves, no e.fights)
                if type(e) == "table" and ((e.fights or 0) > 0 or (e.overall or 0) > 0) then
                    parts[#parts + 1] = stat .. " " .. TS.FormatNumber(e.fights or 0) .. " / " .. (e.overall and TS.FormatNumber(e.overall) or "no whole-session reading")
                end
            end
            if #parts > 0 then add("  " .. TS.short(name) .. ": " .. table.concat(parts, " · ")) end
        end
    end
    if self.run then
        add("")
        add("== Credited to the caster, this run ==")
        local lines = self.SourcedReport and self:SourcedReport(self.run) or {}
        if #lines == 0 then add("nothing yet") else for _, l in ipairs(lines) do add("  " .. l) end end
        add("")
        add("== Current run ==")
        add(tostring(self.run.dungeon) .. ", fights read from the meter: " .. tostring(self.run.meterFights or 0)
            .. ", best chain " .. tostring(math.max(self.run.bestChain or 0, self.run.chain or 0))
            .. ", biggest pull " .. tostring(self.run.bestPull and self.run.bestPull.n or 0))
        local names = {}
        for n in pairs(self.run.members) do names[#names + 1] = n end
        table.sort(names)
        for _, n in ipairs(names) do
            local st = self.run.members[n].stats
            add(string.format("  %s: dmg %d, heal %d, taken %d, kicks %d, dispels %d, avoidable %d, potions %d, deaths %d",
                n, st.dmg or 0, st.heal or 0, st.taken or 0, st.kicks or 0, st.dispels or 0, st.avoid or 0, st.consum or 0, st.deaths or 0))
        end
    end
    if P.snapshot then
        add("")
        add("== Damage meter, read 3 s after your last fight (" .. P.snapshot.at .. ") ==")
        add("Readable: " .. verdict(P.snapshot.stats))
        for _, l in ipairs(P.snapshot.lines) do add(l) end
    end

    local text = table.concat(L, "\n")
    if self.db then self.db.metersReport = text end
    TS.Print("Meters check done. Damage meter readable: " .. verdict(P.snapshot and P.snapshot.stats or s))
    TS.Print("Spell casts seen: " .. P.casts .. " (hidden " .. P.castSecret .. "). Blocked actions: " .. #P.blocked .. ".")
    TS.Print("Full report is in the window (Ctrl+A, Ctrl+C) and saved for the author.")
    if self.ShowCopyBox then self:ShowCopyBox("TavernScribe meters check", text) end
    return text
end
