-- TavernScribe: fight numbers from Blizzard's built-in damage meter (C_DamageMeter).
-- The combat log is closed to addons on this client, but the damage meter's totals are
-- readable. After every fight we read the newest meter session and keep that fight's
-- numbers in the run, so resetting your meter mid-dungeon doesn't erase anything.
-- Read-only: nothing here resets or changes the meter.
local ADDON, TS = ...

local function issecret(v) return issecretvalue ~= nil and issecretvalue(v) == true end

local function enum(name, key, fallback)
    local e = Enum and Enum[name]
    local v = type(e) == "table" and e[key]
    return type(v) == "number" and v or fallback
end
local CURRENT = function() return enum("DamageMeterSessionType", "Current", 1) end
local TYPES = function()
    return {
        dmg     = enum("DamageMeterType", "DamageDone", 0),
        heal    = enum("DamageMeterType", "HealingDone", 2),
        kicks   = enum("DamageMeterType", "Interrupts", 5),
        dispels = enum("DamageMeterType", "Dispels", 6),
        taken   = enum("DamageMeterType", "DamageTaken", 7),
        avoid   = enum("DamageMeterType", "AvoidableDamageTaken", 8),
        deaths  = enum("DamageMeterType", "Deaths", 9),
        enemies = enum("DamageMeterType", "EnemyDamageTaken", 10),
        -- (0.41) absorbs, only where the game names the type: kept apart, never added to healing (Healing Done
        -- already includes at least some absorbs, e.g. Ice Barrier and Power Word: Shield)
        absorb  = enum("DamageMeterType", "Absorbs", nil),
    }
end

-- Spells whose healing or absorb only ever lands on the caster: not healing for the company
local SELF_ABSORB = { "Ice Barrier", "Mana Shield", "Fire Ward", "Frost Ward", "Shadow Ward", "Sacrifice" }
local UNSURE_ABSORB = { "Light's Fury" }
local SELF_HEAL = { "Victory Rush", "Frenzied Regeneration", "Second Wind", "Bloodthirst", "Cannibalize", "Drain Life",
    "Death Coil", "Siphon Life", "Touch of the Grave" }
function TS.SelfOnlyKind(name)
    if type(name) ~= "string" then return nil end
    for _, w in ipairs(SELF_ABSORB) do if name == w then return "absorb" end end
    for _, w in ipairs(SELF_HEAL) do if name == w then return "heal" end end
    return nil
end
-- (0.45.18) Forever's Light's Fury: the meter lists the same amount under healing and under absorbs (Absorbs is kept
-- apart and never added, so it counts once), and whom it shields isn't known (unverified in game). Not called
-- self-only: it's held out of healing for others until a read shows its targets. No such read exists yet.
function TS.UncreditedKind(name)
    if type(name) ~= "string" then return nil end
    for _, w in ipairs(UNSURE_ABSORB) do if name == w then return "absorb" end end
    return nil
end
-- healing a breakdown of healing for others leaves out: self-only, or with no known target
function TS.NotForOthers(name)
    return TS.SelfOnlyKind(name) or TS.UncreditedKind(name)
end
-- healing someone did for others (what healer cards and roles go by)
function TS.HealForOthers(m)
    local st = m and m.stats or {}
    return math.max(0, (st.heal or 0) - (st.selfHeal or 0) - (st.selfWard or 0) - (st.unsureWard or 0))
end

-- consumables that show up as healing: potions, healthstones, bandages
-- (not "Rejuvenation": that is a druid spell, not only a potion)
local CONSUMABLE = { "Potion", "Healthstone", "Bandage", "First Aid", "Draught" }
local function isConsumable(name)
    if type(name) ~= "string" then return false end
    for _, w in ipairs(CONSUMABLE) do if name:find(w, 1, true) then return true end end
    return false
end
local function spellName(id)
    if issecret(id) then return nil end
    if C_Spell and C_Spell.GetSpellName then return C_Spell.GetSpellName(id) end
    if GetSpellInfo then return (GetSpellInfo(id)) end
end

function TS:MeterAvailable()
    local dm = C_DamageMeter
    if not dm or not dm.GetCombatSessionFromType then return false end
    if dm.IsDamageMeterAvailable then
        local ok, yes = pcall(dm.IsDamageMeterAvailable)
        if ok and yes == false then return false end
    end
    return true
end

-- newest session id the meter knows about (nil if it can't tell us)
local function newestSession()
    local dm = C_DamageMeter
    if not dm.GetAvailableCombatSessions then return nil end
    local ok, list = pcall(dm.GetAvailableCombatSessions)
    if not ok or type(list) ~= "table" or issecret(list) then return nil end
    local best
    for _, s in ipairs(list) do
        local id = type(s) == "table" and s.sessionID or s
        if type(id) == "number" and not issecret(id) and (not best or id > best) then best = id end
    end
    return best
end

-- match a meter name ("Mira Stonebrook") to a run member ("Mira Stonebrook" or "Name-Realm")
local function memberFor(run, src)
    if type(src) ~= "table" then return nil end
    local g = src.sourceGUID
    local guids = run.guids or run.meterGuids
    if g and not issecret(g) and guids and guids[g] then return guids[g] end
    local n = src.name
    if type(n) ~= "string" or issecret(n) or n == "" then return nil end
    if run.members[n] then return n end
    for name in pairs(run.members) do
        if TS.short(name) == n or name:match("^(.-)%-") == n then return name end
    end
end

-- (0.41) a hidden value is unknown, never zero: nil means "can't be read yet"
local function amountOf(src, duration)
    local a = src.totalAmount
    if issecret(a) then return nil end
    if type(a) == "number" then return a end
    local ps = src.amountPerSecond
    if issecret(ps) or issecret(duration) then return nil end
    if type(ps) == "number" and type(duration) == "number" then return ps * duration end
    return 0
end
TS.MeterAmountOf = amountOf

-- one fight's numbers: by session id when the meter lets us, else the "current" fight.
-- Returns sources, duration; or nil and why: "hidden" (the game is hiding it right now) or "gone" (no such fight)
local function readType(mtype, sid)
    local dm = C_DamageMeter
    local ok, sess
    if sid and dm.GetCombatSessionFromID then ok, sess = pcall(dm.GetCombatSessionFromID, sid, mtype)
    else ok, sess = pcall(dm.GetCombatSessionFromType, CURRENT(), mtype) end
    if issecret(sess) then return nil, "hidden" end
    if not ok or type(sess) ~= "table" then return nil, "gone" end
    local srcs = sess.combatSources
    if issecret(srcs) then return nil, "hidden" end
    if type(srcs) ~= "table" then return nil, "gone" end
    return srcs, sess.durationSeconds
end
local function sourceDetail(mtype, guid, sid)
    local dm = C_DamageMeter
    if sid and dm.GetCombatSessionSourceFromID then return pcall(dm.GetCombatSessionSourceFromID, sid, mtype, guid) end
    if dm.GetCombatSessionSourceFromType then return pcall(dm.GetCombatSessionSourceFromType, CURRENT(), mtype, guid) end
    return false
end

-- every session id the meter still has, oldest first. A list with any hidden entry is not used at all
-- (returns nil, true): a partly hidden list could look like a meter reset.
local function allSessions()
    local dm = C_DamageMeter
    if not dm or not dm.GetAvailableCombatSessions then return nil end
    local ok, list = pcall(dm.GetAvailableCombatSessions)
    if issecret(list) then return nil, true end
    if not ok or type(list) ~= "table" then return nil end
    local ids = {}
    for _, s in ipairs(list) do
        if issecret(s) then return nil, true end
        local id = type(s) == "table" and s.sessionID or s
        if issecret(id) then return nil, true end
        if type(id) == "number" then ids[#ids + 1] = id end
    end
    table.sort(ids)
    return ids
end

-- (0.41) Is the meter safe to read? Only when the game isn't hiding combat numbers from addons: out of combat
-- lockdown, no addon combat restriction, and not in combat ourselves. (Each read also checks every value it uses.)
function TS:MeterSafe()
    if InCombatLockdown and InCombatLockdown() then return false end
    if UnitAffectingCombat and UnitAffectingCombat("player") then return false end
    local ra = C_RestrictedActions
    local rt = Enum and Enum.AddOnRestrictionType
    if ra and ra.GetAddOnRestrictionState and rt and rt.Combat then
        local ok, st = pcall(ra.GetAddOnRestrictionState, rt.Combat)
        if ok and (issecret(st) or (type(st) == "number" and st > 0)) then return false end
    end
    return true
end

-- try again a little later while anything is waiting to be read (one timer at a time; stops when nothing waits)
local RETRY_SECONDS = 2
local RETRY_LIMIT = 90    -- seconds a run's final read may wait for hidden numbers before it goes ahead without them
function TS:RetryMeter(run, final)
    run.meterRetry = true
    if run.meterTimer then return end
    run.meterTimer = true
    C_Timer.After(RETRY_SECONDS, function()
        run.meterTimer = nil
        if not run.meterRetry then return end
        if run ~= self.run and not run.meterFinal then return end
        run.meterRetry = nil
        TS.Safe("meter", TS.ReadFight, TS, run.meterFinal or final, run)
    end)
end

-- Read every fight of this run we haven't finished reading, into the run's ledger (run.meter), one record per
-- fight kept by "generation:session id". Re-reading a fight replaces its record; nothing is ever counted twice.
-- (0.41) A fight is only finished (captured) after a read in which every number was visible, and once a newer
-- fight exists (or the run is ending). A fight the game is still hiding stays pending and is read again shortly;
-- one that leaves the meter before it could be read is counted as missing, never as zero.
-- A meter reset (the session numbers starting over) is only believed from a fully visible list; it begins a new
-- generation, so a re-used number can't overwrite an earlier fight, and fights already captured stay in the ledger.
function TS:MeterResetCheck(run, ids)
    local newest = ids[#ids]
    local ref = math.max(run.meterMaxSeen or 0, run.meterBase or 0)
    if newest and newest < ref then
        run.meterEpoch = (run.meterEpoch or 1) + 1
        run.meterBase, run.meterMaxSeen = 0, 0
        run.meterResets = (run.meterResets or 0) + 1
        run.meterResetPending = true   -- the whole-session check banks only if its totals agree (TrackOverall)
    end
    if newest and newest > (run.meterMaxSeen or 0) then run.meterMaxSeen = newest end
    -- the highest fight number of each generation, for counting fights that were never read at all
    run.meterMaxBy = run.meterMaxBy or {}
    local g = run.meterEpoch or 1
    local top = run.meterCap and g == run.meterCapEpoch and math.min(newest or 0, run.meterCap) or newest
    if top and top > (run.meterMaxBy[g] or 0) then run.meterMaxBy[g] = top end
end
function TS:ReadFight(final, run)
    run = run or self.run
    if not run or not self:MeterAvailable() then return end
    if final then run.meterFinal = true end
    if not self:MeterSafe() then return self:RetryMeter(run, final) end
    local ids, hidden = allSessions()
    if hidden then
        run.meterHiddenReads = (run.meterHiddenReads or 0) + 1
        return self:RetryMeter(run, final)
    end
    if not ids or not C_DamageMeter.GetCombatSessionFromID then
        local got = self:ReadSession(nil, run)
        if got ~= "hidden" and got ~= "gone" then run.meterReads = (run.meterReads or 0) + 1 end
        self:TrackOverall(run)
        return got
    end
    if #ids == 0 then self:TrackOverall(run) return end
    self:MeterResetCheck(run, ids)
    run.meterDone = run.meterDone or {}
    run.meterPending = run.meterPending or {}
    run.meterMissing = run.meterMissing or {}
    local epoch = run.meterEpoch or 1
    local newest = ids[#ids]
    local present, waiting = {}, false
    for _, id in ipairs(ids) do
        local key = epoch .. ":" .. id
        present[key] = true
        local after = run.meterCap and epoch == run.meterCapEpoch and id > run.meterCap
        if (not run.meterBase or id > run.meterBase) and not run.meterDone[key] and not after then
            local got = self:ReadSession(id, run)
            if got == "hidden" then
                run.meterPending[key] = true
                run.meterHiddenReads = (run.meterHiddenReads or 0) + 1
                waiting = true
            elseif got == "gone" then
                run.meterPending[key] = nil
                run.meterMissing[key] = true
            else -- "ok" or "empty": a legitimate reading (an empty fight is a real zero)
                run.meterReads = (run.meterReads or 0) + 1   -- (0.45.5) the whole session must be read after this
                if id < newest or final or run.meterFinal then
                    run.meterDone[key] = true
                    run.meterPending[key] = nil
                    run.meterMissing[key] = nil
                else
                    run.meterPending[key] = true  -- the newest fight may still be going on
                end
            end
        end
    end
    -- a fight still waiting that has dropped out of the meter's history can no longer be read
    for key in pairs(run.meterPending) do
        if not present[key] then run.meterPending[key] = nil; if not run.meterDone[key] then run.meterMissing[key] = true end end
    end
    self:TrackOverall(run)
    if waiting then
        self:RetryMeter(run, final)
    elseif run.meterFinal then
        run.meterFinalDone = true
    end
    self:ApplyMeter(run)
end

-- Read one fight (by session id; nil = the meter's current fight) into the run.
-- Returns how it went: "ok", "empty" (a real, empty fight), "hidden" (try again later; nothing was kept) or "gone".
function TS:ReadSession(sid, run)
    run = run or self.run
    if not run then return end
    if not sid then
        sid = newestSession()
        if sid and run.meterBase and sid <= run.meterBase then return "gone" end -- a fight from before this run
        sid = nil -- read "current", but keep the id as the key below
    end
    local key = (run.meterEpoch or 1) .. ":" .. tostring(sid or newestSession() or ("f" .. (run.meterFights or 0)))
    local T = TYPES()
    local fight = { members = {}, enemies = 0, deaths = 0, lines = {} }
    local any, hid = false, false

    for stat, mtype in pairs(T) do
        local srcs, dur = readType(mtype, sid)
        if dur == "hidden" then hid = true end
        if srcs then
            any = true
            -- the fight's length (active combat), from the meter, for calibration
            if stat == "dmg" and type(dur) == "number" and not issecret(dur) and dur > 0 then fight.dur = dur end
            if stat == "enemies" then
                fight.enemies = #srcs
            elseif stat == "deaths" then
                fight.deaths = #srcs
            else
                for _, src in ipairs(srcs) do
                    if issecret(src) or (type(src) == "table" and issecret(src.sourceGUID) and issecret(src.name)) then
                        hid = true
                    else
                        local name = memberFor(run, src)
                        if name then
                            local a = amountOf(src, dur)
                            if a == nil then hid = true
                            else
                                local f = fight.members[name] or {}
                                f[stat] = (f[stat] or 0) + a
                                fight.members[name] = f
                            end
                        end
                    end
                end
            end
        end
    end
    if hid then return "hidden" end   -- (0.41) nothing from a partly hidden read is kept
    if not any then return "gone" end

    -- potions and healthstones: look inside each healer's spell list for this fight
    local dm = C_DamageMeter
    if dm.GetCombatSessionSourceFromType then
        local srcs = readType(T.heal, sid)
        for _, src in ipairs(srcs or {}) do
            local name = memberFor(run, src)
            local guid = src.sourceGUID
            if (not guid or issecret(guid)) and name then
                for g, n in pairs(run.guids or run.meterGuids or {}) do if n == name and g:find("^Player") then guid = g end end
            end
            if name and guid and not issecret(guid) then
                local ok, detail = sourceDetail(T.heal, guid, sid)
                local spells = ok and type(detail) == "table" and not issecret(detail) and detail.combatSpells
                if issecret(detail) or issecret(spells) then hid = true end
                if type(spells) == "table" and not issecret(spells) then
                    local used, own, ward, usedBy, unsure = 0, 0, 0, nil, 0
                    local healBy = {}
                    for _, sp in ipairs(spells) do
                        if issecret(sp) or (type(sp) == "table" and (issecret(sp.totalAmount) or issecret(sp.spellID))) then hid = true end
                        local sn = type(sp) == "table" and spellName(sp.spellID)
                        do
                            local amt = type(sp) == "table" and sp.totalAmount
                            if type(sn) == "string" and not issecret(sn) and type(amt) == "number" and not issecret(amt) and amt > 0 then healBy[sn] = (healBy[sn] or 0) + amt end
                        end
                        if type(sp) == "table" and isConsumable(sn) then
                            used = used + 1
                            usedBy = usedBy or {}
                            usedBy[sn] = (usedBy[sn] or 0) + 1
                        end
                        -- healing and absorbs that can only ever be one's own (Ice Barrier, Victory Rush...): kept
                        -- apart, so they never make someone a healer
                        local amt = type(sp) == "table" and sp.totalAmount
                        if type(sn) == "string" and not issecret(sn) and type(amt) == "number" and not issecret(amt) then
                            local kind = TS.SelfOnlyKind(sn)
                            if kind == "absorb" then ward = ward + amt elseif kind == "heal" then own = own + amt
                            elseif TS.UncreditedKind(sn) then unsure = unsure + amt end
                        end
                        -- healing that belongs to someone else's buff or debuff (Judgement of Light...)
                        local key = type(sn) == "string" and not issecret(sn) and TS.SourcedLine(sn, "heal")
                        local n = type(sp) == "table" and sp.totalAmount
                        if key and type(n) == "number" and not issecret(n) and n > 0 then
                            fight.lines[name] = fight.lines[name] or {}
                            fight.lines[name][key] = (fight.lines[name][key] or 0) + n
                        end
                    end
                    if next(healBy) then
                        fight.members[name] = fight.members[name] or {}
                        fight.members[name].healBy = healBy
                    end
                    if used > 0 then
                        fight.members[name] = fight.members[name] or {}
                        fight.members[name].consum = used
                        fight.members[name].consumBy = usedBy
                    end
                    if own > 0 or ward > 0 then
                        fight.members[name] = fight.members[name] or {}
                        fight.members[name].selfHeal = own
                        fight.members[name].selfWard = ward
                    end
                    if unsure > 0 then
                        fight.members[name] = fight.members[name] or {}
                        fight.members[name].unsureWard = unsure
                    end
                end
            end
        end
    end

    -- dispels and interrupts: what was removed (Power Word: Fortitude 22, Poison 11...) and which spells were cut
    -- off (Fireball 13, Heal 3...)
    if dm.GetCombatSessionSourceFromType then
        for _, kind in ipairs({ { T.dispels, "dispelBy" }, { T.kicks, "kickBy" } }) do
            local srcs = readType(kind[1], sid)
            for _, src in ipairs(srcs or {}) do
                local name = memberFor(run, src)
                local guid = src.sourceGUID
                if (not guid or issecret(guid)) and name then
                    for g, n in pairs(run.guids or run.meterGuids or {}) do if n == name and g:find("^Player") then guid = g end end
                end
                if name and guid and not issecret(guid) then
                    local ok, detail = sourceDetail(kind[1], guid, sid)
                    local spells = ok and type(detail) == "table" and not issecret(detail) and detail.combatSpells
                if issecret(detail) or issecret(spells) then hid = true end
                    if type(spells) == "table" and not issecret(spells) then
                        local by = {}
                        for _, sp in ipairs(spells) do
                        if issecret(sp) or (type(sp) == "table" and (issecret(sp.totalAmount) or issecret(sp.spellID))) then hid = true end
                            local sn = type(sp) == "table" and spellName(sp.spellID)
                            local n = type(sp) == "table" and sp.totalAmount
                            if sn and type(n) == "number" and not issecret(n) and n > 0 then by[sn] = (by[sn] or 0) + n end
                        end
                        if next(by) then
                            fight.members[name] = fight.members[name] or {}
                            fight.members[name][kind[2]] = by
                        end
                    end
                end
            end
        end
    end

    -- Windfury Totem's extra swings, Thorns, Retribution Aura...: their own lines in each fighter's damage
    if dm.GetCombatSessionSourceFromType then
        local srcs = readType(T.dmg, sid)
        for _, src in ipairs(srcs or {}) do
            local name = memberFor(run, src)
            local guid = src.sourceGUID
            if (not guid or issecret(guid)) and name then
                for g, n in pairs(run.guids or run.meterGuids or {}) do if n == name and g:find("^Player") then guid = g end end
            end
            if name and guid and not issecret(guid) then
                local ok, detail = sourceDetail(T.dmg, guid, sid)
                local spells = ok and type(detail) == "table" and not issecret(detail) and detail.combatSpells
                if issecret(detail) or issecret(spells) then hid = true end
                if type(spells) == "table" and not issecret(spells) then
                    local wf = 0
                    local isShaman = run.members[name] and run.members[name].class == "SHAMAN"
                    local dmgBy = {}
                    for _, sp in ipairs(spells) do
                        if issecret(sp) or (type(sp) == "table" and (issecret(sp.totalAmount) or issecret(sp.spellID))) then hid = true end
                        local sn = type(sp) == "table" and spellName(sp.spellID)
                        local n = type(sp) == "table" and sp.totalAmount
                        if type(sn) == "string" and not issecret(sn) and type(n) == "number" and not issecret(n)
                            and n > 0 then
                            dmgBy[sn] = (dmgBy[sn] or 0) + n
                            local key = TS.IsWindfuryTotem(sn, isShaman) and "wf" or TS.SourcedLine(sn, "dmg")
                            if key == "wf" then
                                wf = wf + n
                                -- the meter line's spell ID (which totem rank), kept to compare with the buff's
                                if sp.spellID and not issecret(sp.spellID) then
                                    fight.wfSpell = fight.wfSpell or {}
                                    fight.wfSpell[name] = fight.wfSpell[name] or {}
                                    fight.wfSpell[name][sp.spellID] = (fight.wfSpell[name][sp.spellID] or 0) + n
                                end
                            end
                            if key then
                                fight.lines[name] = fight.lines[name] or {}
                                fight.lines[name][key] = (fight.lines[name][key] or 0) + n
                            end
                        end
                    end
                    if wf > 0 then
                        fight.members[name] = fight.members[name] or {}
                        fight.members[name].wf = wf
                    end
                    if next(dmgBy) then
                        fight.members[name] = fight.members[name] or {}
                        fight.members[name].dmgBy = dmgBy
                    end
                end
            end
        end
    end

    if hid then return "hidden" end
    -- (0.41) what hit each person, by ability (for the tanking card's back)
    if dm.GetCombatSessionSourceFromType then
        local srcs = readType(T.taken, sid)
        for _, src in ipairs(srcs or {}) do
            local name = memberFor(run, src)
            local guid = src.sourceGUID
            if (not guid or issecret(guid)) and name then
                for g, n in pairs(run.guids or run.meterGuids or {}) do if n == name and g:find("^Player") then guid = g end end
            end
            if name and guid and not issecret(guid) then
                local ok, detail = sourceDetail(T.taken, guid, sid)
                local spells = ok and type(detail) == "table" and not issecret(detail) and detail.combatSpells
                if issecret(detail) or issecret(spells) then hid = true end
                if type(spells) == "table" and not issecret(spells) then
                    local by = {}
                    for _, sp in ipairs(spells) do
                        if issecret(sp) or (type(sp) == "table" and (issecret(sp.totalAmount) or issecret(sp.spellID))) then hid = true end
                        local sn = type(sp) == "table" and spellName(sp.spellID)
                        local n = type(sp) == "table" and sp.totalAmount
                        if type(sn) == "string" and not issecret(sn) and type(n) == "number" and not issecret(n) and n > 0 then by[sn] = (by[sn] or 0) + n end
                    end
                    if next(by) then
                        fight.members[name] = fight.members[name] or {}
                        fight.members[name].takenBy = by
                    end
                end
            end
        end
    end

    if hid then return "hidden" end
    run.meter = run.meter or {}
    local isNew = run.meter[key] == nil
    if not isNew then run.meterReplaced = (run.meterReplaced or 0) + 1 end
    -- who cast the buffs worn in this fight (kept with the fight, so a re-read uses the same record)
    fight.auras = (not isNew and run.meter[key].auras) or self:TakeAuraRecord(fight.dur)
    fight.t = (not isNew and run.meter[key].t) or TS.now()   -- (0.45.19) when the fight was first read
    self:CreditFight(run, fight)
    run.meter[key] = fight
    run.meterOK = true
    if isNew then run.meterFights = (run.meterFights or 0) + 1 end
    self:ApplyMeter(run)
    self:ApplySourced(run)

    -- chains and big pulls: count the foes in this fight
    run.meterChain = run.meterChain or {}
    local before = run.meterChain[key] or 0
    if fight.enemies > before then
        if before == 0 then
            if run.chain == 0 then run.chainStart = GetTime and GetTime() or 0; run.chainFights = 0 end
            run.chainFights = (run.chainFights or 0) + 1
        end
        run.chain = run.chain + (fight.enemies - before)
        run.meterChain[key] = fight.enemies
    end
    if fight.enemies > 0 and (not run.bestPull or fight.enemies > run.bestPull.n) then
        local who, best = nil, 0
        local names = {}
        for name in pairs(fight.members) do names[#names + 1] = name end
        table.sort(names)
        for _, name in ipairs(names) do
            local d = fight.members[name].dmg or 0
            if d > best then who, best = name, d end
        end
        run.bestPull = { n = fight.enemies, who = who, deaths = fight.deaths, meter = true, party = names }
    end
    return next(fight.members) and "ok" or "empty"
end

-- totals for the run = the sum of every fight we read
function TS:ApplyMeter(run)
    local totals, sp, fcount, nf = {}, {}, {}, 0
    for _, fight in pairs(run.meter or {}) do
        nf = nf + 1
        for name, f in pairs(fight.members) do
            local c = fcount[name] or { all = 0, taken = 0, heal = 0 }
            c.all = c.all + 1
            if (tonumber(f.taken) or 0) > 0 then c.taken = c.taken + 1 end
            if (tonumber(f.heal) or 0) - (tonumber(f.selfHeal) or 0) - (tonumber(f.selfWard) or 0) - (tonumber(f.unsureWard) or 0) > 0 then c.heal = c.heal + 1 end
            fcount[name] = c
            local s = sp[name] or { d = {}, h = {}, dp = {}, hp = {}, du = {}, hu = {} }
            for _, kind in ipairs({ { "dmgBy", "d", "dp", "du" }, { "healBy", "h", "hp", "hu" } }) do
                for sn, v in pairs(f[kind[1]] or {}) do
                    if type(v) == "number" and v > 0 then
                        s[kind[2]][sn] = (s[kind[2]][sn] or 0) + v
                        if v > (s[kind[3]][sn] or 0) then s[kind[3]][sn] = v end
                        s[kind[4]][sn] = (s[kind[4]][sn] or 0) + 1
                    end
                end
            end
            sp[name] = s
            local t = totals[name] or {}
            for stat, v in pairs(f) do
                if type(v) == "table" then
                    t[stat] = t[stat] or {}
                    for k, n in pairs(v) do t[stat][k] = (t[stat][k] or 0) + n end
                else
                    t[stat] = (t[stat] or 0) + v
                end
            end
            totals[name] = t
        end
    end
    run.fightsRead = nf
    for _, s in pairs(sp) do for _, k in ipairs({ "d", "h", "dp", "hp" }) do for sn, v in pairs(s[k]) do s[k][sn] = math.floor(v + 0.5) end end end
    for name, m in pairs(run.members) do
        local t = totals[name] or {}
        m.stats.dmg = math.floor(t.dmg or 0)
        m.stats.heal = math.floor(t.heal or 0)
        m.stats.taken = math.floor(t.taken or 0)
        m.stats.absorb = t.absorb and math.floor(t.absorb) or nil
        m.stats.kicks = math.floor(t.kicks or 0)
        m.stats.dispels = math.floor(t.dispels or 0)
        m.stats.avoid = math.floor(t.avoid or 0)
        m.stats.consum = math.floor(t.consum or 0)
        m.stats.consumBy = t.consumBy
        m.stats.dispelBy = t.dispelBy
        m.stats.kickBy = t.kickBy
        m.stats.selfHeal = math.floor(t.selfHeal or 0)
        m.stats.selfWard = math.floor(t.selfWard or 0)
        if (t.unsureWard or 0) > 0 then m.stats.unsureWard = math.floor(t.unsureWard) end
        m.stats.wf = math.floor(t.wf or 0)
        -- (0.45.17) kept for the cards after the fights are let go (MeterFinish): every spell's damage and healing,
        -- its best single fight and how many fights it was used in, and how many fights this member was read in
        m.stats.sp = sp[name]
        local fc = fcount[name]
        m.stats.fights = fc and fc.all or 0
        m.stats.takenFights = fc and fc.taken or 0
        m.stats.healFights = fc and fc.heal or 0
        -- (0.39) this run's damage and healing by spell, from the fights read (top eight kept)
        for _, k in ipairs({ "dmgBy", "healBy", "takenBy" }) do
            local by = t[k]
            if by then
                local list = {}
                for sn, v in pairs(by) do list[#list + 1] = { sn, math.floor(v) } end
                table.sort(list, function(a, b) return a[2] > b[2] end)
                local keep = {}
                for i = 1, math.min(8, #list) do keep[list[i][1]] = list[i][2] end
                m.stats[k] = keep
            else m.stats[k] = nil end
        end
    end
    self:Reconcile(run)
end

------------------------------------------------------------------------
-- Reconciling with the meter's whole session: its totals when the run began, and now. The difference is what
-- each person did during the run even in a fight that was never read on its own (the meter only keeps so many,
-- and a fight ending in a wipe or a departure can slip by). Totals take the larger of the two; the fight-by-fight
-- reading still decides attribution. A meter reset mid-run (a total going down) means the difference is unusable,
-- and the fight-by-fight sums stand. It also keeps each person's damage and healing by spell for the run.
------------------------------------------------------------------------
local OVERALL = function() return enum("DamageMeterSessionType", "Overall", 0) end
local RECONCILE = { "dmg", "heal", "taken", "kicks", "dispels" }
TS.RECONCILE = RECONCILE
-- (0.41) The meter's whole session, read only when every value in it is visible. Returns nil if anything at all is
-- hidden: a partial read is never compared, banked or mistaken for a reset.
function TS:ReadOverall()
    local dm = C_DamageMeter
    if not dm or not dm.GetCombatSessionFromType then return nil end
    local T = TYPES()
    local out = {}
    for _, stat in ipairs(RECONCILE) do
        local ok, sess = pcall(dm.GetCombatSessionFromType, OVERALL(), T[stat])
        if issecret(sess) then return nil end
        local srcs = ok and type(sess) == "table" and sess.combatSources
        if issecret(srcs) then return nil end
        if type(srcs) == "table" then
            for _, src in ipairs(srcs) do
                if issecret(src) or type(src) ~= "table" then return nil end
                local g, n = src.sourceGUID, src.name
                local k
                if g and not issecret(g) then k = "g:" .. g
                elseif type(n) == "string" and not issecret(n) then k = "n:" .. n
                else return nil end
                local a = amountOf(src, sess.durationSeconds)
                -- (0.45.5) a hidden amount on a source that is plainly not a player (a pet, a guardian, an NPC
                -- helper) is skipped, as the fight-by-fight read does; a player's hidden amount still hides it all
                local notPlayer = g and not issecret(g) and type(g) == "string" and not g:find("^Player")
                if a == nil and not notPlayer then return nil end
                if a ~= nil then
                    out[k] = out[k] or { name = (not issecret(n)) and n or nil, guid = (not issecret(g)) and g or nil }
                    out[k][stat] = a
                end
            end
        end
    end
    return out
end

local function addInto(dst, src0, src1)
    for k, e in pairs(src1 or {}) do
        local s0 = (src0 or {})[k] or {}
        local d = dst[k] or { name = e.name, guid = e.guid }
        for stat, v in pairs(e) do
            if type(v) == "number" then d[stat] = (d[stat] or 0) + (v - (type(s0[stat]) == "number" and s0[stat] or 0)) end
        end
        dst[k] = d
    end
end
local function wentDown(before, now)
    for k, e in pairs(before or {}) do
        local n = now[k]
        -- (0.45.5) a non-player source can now drop out of a read (hidden amount); that is not a fall
        if type(e.guid) == "string" and not e.guid:find("^Player") then n = n or e end
        for _, stat in ipairs(RECONCILE) do
            if (e[stat] or 0) > 0 and (not n or (n[stat] or 0) < e[stat]) then return true end
        end
    end
    return false
end
TS.MeterWentDown = wentDown

-- Followed through the run, from fully visible reads only. Banking happens only for a genuine reset: the session
-- list started over (MeterResetCheck) AND the totals fell. Totals falling without the session list starting over
-- (or the reverse) is left as uncertainty: the check is switched off for the run instead of inventing a reset.
function TS:TrackOverall(run)
    if not run.overallStart or not self:MeterAvailable() or not self:MeterSafe() then return end
    local now = self:ReadOverall()
    if not now then
        run.overallHiddenReads = (run.overallHiddenReads or 0) + 1
        return
    end
    local fell = wentDown(run.overallLast or run.overallStart, now)
    if run.meterResetPending then
        run.meterResetPending = nil
        if fell then
            run.overallBank = run.overallBank or {}
            addInto(run.overallBank, run.overallStart, run.overallLast or run.overallStart)
            run.overallStart = {}
            run.overallResets = (run.overallResets or 0) + 1
        else
            run.overallUnclear = "the session list started over but the totals didn't fall"
        end
    elseif fell then
        run.overallUnclear = "the totals fell without the session list starting over"
    end
    run.overallLast = now
    -- (0.45.5) a visible read, and which fight reads it covers
    run.overallReads = (run.overallReads or 0) + 1
    run.overallAtRead = run.meterReads or 0
end

-- How close counts as agreeing, by kind of number
-- (0.45.5) The 500 floor no longer swallows a small number outright: it is capped at a tenth of the larger
-- side, so 329 against a meter 0 is a disagreement, not "exact". From about 5,000 up nothing changes.
local function tolerance(stat, overall, fights)
    if stat == "kicks" or stat == "dispels" then return 0 end
    local big = math.max(math.abs(overall), math.abs(fights or 0))
    return math.max(math.min(500, big * 0.1), math.abs(overall) * 0.02)
end
TS.ReconcileTolerance = tolerance

-- (0.41) The fight-by-fight ledger is the run's number. The whole session is only a check on it: where they agree
-- the number is exact; where the whole session shows more and fights are known to be missing, the ledger is a
-- verified minimum; any other disagreement leaves the number unverified (it earns no card). Never the larger one.
function TS:Reconcile(run)
    local led = { captured = 0, pending = 0, missing = 0 }
    for _ in pairs(run.meterDone or {}) do led.captured = led.captured + 1 end
    for _ in pairs(run.meterPending or {}) do led.pending = led.pending + 1 end
    for _ in pairs(run.meterMissing or {}) do led.missing = led.missing + 1 end
    -- fights the meter numbered during the run but that never made it into the ledger (hidden until they left the
    -- meter's history, or never seen at all): counted as missing, never as zero
    if run.meter then
        local missing = 0
        for g, mx in pairs(run.meterMaxBy or {}) do
            local lo = (g == 1 and (run.meterBaseStart or 0) or 0) + 1
            for id = lo, mx do
                local key = g .. ":" .. id
                if not run.meter[key] and not (run.meterPending and run.meterPending[key]) and not (run.meterAwayKeys and run.meterAwayKeys[key]) then missing = missing + 1 end
            end
        end
        led.missing = missing
        run.meterMissingN = missing
    else
        led.missing = run.meterMissingN or led.missing
    end
    led.hidden = run.meterHiddenReads or 0
    led.replaced = run.meterReplaced or 0
    led.resets = run.meterResets or 0
    led.overallReads, led.overallHidden = run.overallReads or 0, run.overallHiddenReads or 0   -- (0.45.5)
    local active = 0
    for _, f in pairs(run.meter or {}) do if type(f) == "table" and type(f.dur) == "number" then active = active + f.dur end end
    led.active = math.floor(active)
    run.ledger = led
    local incomplete = led.pending > 0 or led.missing > 0

    -- the whole session's difference, when it can be trusted
    local total, why
    if not run.overallStart or not run.overallLast then why = "no fully visible reading of the whole session"
    elseif run.overallUnclear then why = run.overallUnclear
    -- (0.45.5) RFC, 2026-12-17: the check compared the starting reading with itself (every later read of the
    -- whole session was hidden), so every difference was 0 and every number looked "more than the whole session".
    -- Only a visible reading taken after the last fight read counts; otherwise there is nothing to compare.
    elseif (run.overallReads or 0) == 0 and (run.meterReads or 0) > 0 then why = "the meter's whole session stayed hidden all run"
    elseif (run.overallAtRead or 0) < (run.meterReads or 0) then why = "the meter's whole session stayed hidden after the last fights were read"
    else
        total = {}
        addInto(total, nil, run.overallBank or {})
        addInto(total, run.overallStart, run.overallLast)
    end
    run.overallWhy = (not total) and why or nil
    local byName = {}
    for _, e in pairs(total or {}) do
        local name = memberFor(run, { sourceGUID = e.guid, name = e.name })
        if name then byName[name] = e end
    end

    run.reconcileBroken = nil
    run.reconcile = {}
    for name, m in pairs(run.members) do
        local r = {}
        local e = byName[name]
        for _, stat in ipairs(RECONCILE) do
            local l = math.floor(m.stats[stat] or 0)
            local entry = { fights = l }
            if total then
                local o = math.floor(e and e[stat] or 0)
                entry.overall = o
                local d = o - l
                if math.abs(d) <= tolerance(stat, o, l) then entry.s = "exact"
                elseif d > 0 and incomplete then entry.s = "min"; entry.why = "fights missing from the meter"
                elseif d > 0 then entry.s = "unverified"; entry.why = "the whole session shows more, with no fight missing"
                else entry.s = "unverified"; entry.why = "the fights add up to more than the whole session" end
            else
                entry.s = incomplete and "min" or "ledger"
                entry.why = why
            end
            r[stat] = entry
        end
        run.reconcile[name] = r
        -- damage and healing by spell for the run, from the same fights (top ones kept)
        for _, stat in ipairs({ "dmg", "heal" }) do
            local by = m.stats[stat .. "By"]
            if by then
                local list = {}
                for sn, d in pairs(by) do if d > 0 then list[#list + 1] = { sn, math.floor(d) } end end
                table.sort(list, function(a, b) return a[2] > b[2] end)
                local keep = {}
                for i = 1, math.min(6, #list) do keep[list[i][1]] = list[i][2] end
                m.stats[stat .. "Spells"] = next(keep) and keep or nil
            end
        end
        m.stats.wfUnattributed = nil
    end
end
-- (0.41) /ts recon: why each number is what it is. The current run, or the last one saved.
local STAT_LABEL = { dmg = "damage", heal = "healing", taken = "damage taken", kicks = "interrupts", dispels = "dispels" }
local STATUS_LABEL = { exact = "exact", ledger = "fights only", min = "at least", unverified = "UNVERIFIED" }
function TS:ReconReport(run, detail)
    if not run then
        local last
        for _, r in pairs(self.db.runs or {}) do if not last or (r.stop or 0) > (last.stop or 0) then last = r end end
        run = last
    end
    if not run then return "No adventure to report on." end
    if run == self.run then self:Reconcile(run) end
    local L = {}
    local function add(x) L[#L + 1] = x end
    local function n(v) return v and TS.FormatNumber and TS.FormatNumber(v) or tostring(v or 0) end
    local led = run.ledger or {}
    add(string.format("%s%s", run.dungeon or "?", run == self.run and " (in progress)" or ""))
    add(string.format("Fights: %d captured, %d waiting, %d missing; %d hidden reads waited out, %d re-read; %d genuine meter reset%s; %s s in combat.",
        led.captured or 0, led.pending or 0, led.missing or 0, led.hidden or 0, led.replaced or 0, led.resets or 0,
        (led.resets or 0) == 1 and "" or "s", n(led.active or 0)))
    if run.overallUnclear then add("Whole-session check: off for this run (" .. run.overallUnclear .. ").")
    elseif run.reconcile and next(run.reconcile) then
        local any
        for _, r in pairs(run.reconcile) do for _, e in pairs(r) do if type(e) == "table" and e.overall then any = true end end end
        add(any and ("Whole-session check: on" .. ((run.overallResets or 0) > 0 and (", banked across " .. run.overallResets .. " reset(s)") or "") .. ".")
            or ("Whole-session check: not available (" .. (run.overallWhy or "no fully visible starting reading") .. ")."))
    end
    if led.overallReads or led.overallHidden then
        add(string.format("Whole-session reads: %d visible, %d hidden.", led.overallReads or 0, led.overallHidden or 0))
    end
    add("Numbers from other players' addons: durability, gear and totems only; none of these meter numbers.")
    local names = {}
    for name in pairs(run.reconcile or {}) do names[#names + 1] = name end
    table.sort(names)
    for _, name in ipairs(names) do
        local r = run.reconcile[name]
        local parts = {}
        for _, stat in ipairs(RECONCILE) do
            local e = r[stat]
            if e and ((e.fights or 0) > 0 or (e.overall or 0) > 0) then
                local txt = string.format("%s %s %s", STAT_LABEL[stat], STATUS_LABEL[e.s] or e.s or "?", n(e.fights))
                if e.overall and e.overall ~= e.fights then txt = txt .. " (meter " .. n(e.overall) .. ")" end
                parts[#parts + 1] = txt
                if detail and e.why then parts[#parts] = parts[#parts] .. " [" .. e.why .. "]" end
            end
        end
        add(TS.short(name) .. ": " .. (#parts > 0 and table.concat(parts, " · ") or "nothing recorded"))
    end
    if detail then
        add("")
        add("exact: the fights and the meter's whole session agree. fights only: every fight was captured; nothing to compare with.")
        add("at least: some fights couldn't be read, so this is a verified minimum. UNVERIFIED: the two disagree with no known cause; earns no card.")
        add("A hidden value is never counted as zero; the run's number is never the larger of the two.")
    end
    return table.concat(L, "\n")
end

-- how sure a person's number is: "exact", "ledger" (complete fights, nothing to compare), "min" or "unverified"
function TS:Reliability(run, name, stat)
    local r = run and run.reconcile and run.reconcile[name]
    local e = r and r[stat]
    return e and e.s or nil, e
end
TS:On("RUN_STARTED", function(self, run)
    if self:MeterAvailable() then
        -- the starting point must be a fully visible reading, or the check is off for this run
        run.overallStart = self:MeterSafe() and self:ReadOverall() or nil
        run.overallLast = run.overallStart
    end
end)

-- "Windfury Totem" is the totem's own swing. A shaman's own "Windfury Attack" comes from their weapon
-- (Windfury Weapon), so it only counts for the others.
function TS.IsWindfuryTotem(name, isShaman)
    if name:find("Windfury Totem", 1, true) then return true end
    return not isShaman and name:find("Windfury Attack", 1, true) ~= nil
end

------------------------------------------------------------------------
-- My own totems (my casts are visible to me; other players' are not)
------------------------------------------------------------------------
local function isTotem(name)
    return type(name) == "string" and name:find("Totem", 1, true) and not name:find("Totemic", 1, true)
end
local castFrame = CreateFrame("Frame")
pcall(function() castFrame:RegisterUnitEvent("UNIT_SPELLCAST_SUCCEEDED", "player", "party1", "party2", "party3", "party4") end)
castFrame:SetScript("OnEvent", function(_, _, unit, castGUID, spellID) TS.Safe("totems", TS.OnMyCast, TS, unit, castGUID, spellID) end)

-- Who put down Windfury: my own casts; a party member's, when the game shows which spell it was;
-- and shamans running TavernScribe say so themselves. Never a guess.
function TS:MarkWindfury(name)
    local m = self.run and self.run.members[name]
    if m and not m.stats.wfCast then m.stats.wfCast = true end
end
TS.handlers = TS.handlers or {}
TS.handlers.WF = function(self, data, sender) self:MarkWindfury(sender) end

function TS:OnMyCast(unit, _, spellID)
    if not self.run then return end
    if issecret(spellID) then return end
    local name = spellName(spellID)
    if issecret(name) or not isTotem(name) then return end
    if unit ~= "player" then
        if name:find("Windfury", 1, true) and UnitName then
            local n, realm = UnitName(unit)
            if n and not issecret(n) then self:MarkWindfury(TS.UnitFull and TS.UnitFull(unit) or n) end
        end
        return
    end
    local m = self.run.members[self.me]
    if not m then return end
    if name:find("Windfury", 1, true) and not m.stats.wfCast then
        m.stats.wfCast = true
        self:Send("WF", "1", "GROUP")
    end
    name = name:gsub("%s+[IVX]+$", "") -- "Searing Totem IV" -> "Searing Totem"
    m.stats.totems = (m.stats.totems or 0) + 1
    m.stats.totemBy = m.stats.totemBy or {}
    m.stats.totemBy[name] = (m.stats.totemBy[name] or 0) + 1
end

-- when to read: a moment after each fight, after boss fights, and as the run ends
local pending = false
local function readSoon()
    if pending then return end
    pending = true
    C_Timer.After(2, function()
        pending = false
        TS.Safe("meter", TS.ReadFight, TS)
    end)
end
TS:RegisterEvent("PLAYER_REGEN_ENABLED", function(self) if self.run then readSoon() end end)
TS:RegisterEvent("ENCOUNTER_END", function(self) if self.run then readSoon() end end)

TS:On("RUN_STARTED", function(self, run)
    if self:MeterAvailable() then run.meterBase = newestSession(); run.meterBaseStart = run.meterBase end
end)

-- (0.41) The run's last read follows the same rules: if the game is still hiding the last fights, the run waits
-- (FinishRun holds its cards) and keeps trying, for up to METER_FINAL_WAIT seconds. Fights that started after the
-- run ended are not its own.
TS.METER_FINAL_WAIT = RETRY_LIMIT
local endRun = TS.EndRun
function TS:EndRun(...)
    local run = self.run
    if run and self:MeterAvailable() then
        -- the run's own fights end with the newest the meter has now (if the list is hidden, one past the last seen);
        -- a paused run keeps the mark from when it was paused
        if not run.meterCap then
            local ids, hiddenList = allSessions()
            run.meterCap = (ids and ids[#ids]) or ((run.meterMaxSeen or run.meterBase or 0) + (hiddenList and 1 or 0))
            run.meterCapEpoch = run.meterEpoch or 1
        end
        run.meterGuids = run.guids
        TS.Safe("meter", TS.ReadFight, self, true, run)
    end
    return endRun(self, ...)
end
-- (0.41) expedition continuity: the newest fight number now; marking the fights fought while away as not this run's
function TS:MeterNewest()
    if not self:MeterAvailable() then return nil end
    local ids = allSessions()
    return ids and ids[#ids] or nil
end
function TS:MeterPause(run)
    if not self:MeterAvailable() then return end
    TS.Safe("meter", TS.ReadFight, self, false, run)
    local ids, hiddenList = allSessions()
    run.meterCap = (ids and ids[#ids]) or ((run.meterMaxSeen or run.meterBase or 0) + (hiddenList and 1 or 0))
    run.meterCapEpoch = run.meterEpoch or 1
end
function TS:MeterResume(run)
    local cap, capEpoch = run.meterCap, run.meterCapEpoch
    run.meterCap, run.meterCapEpoch = nil, nil
    if not self:MeterAvailable() or not cap then return end
    local ids = allSessions()
    if not ids then return end
    self:MeterResetCheck(run, ids)
    local epoch = run.meterEpoch or 1
    run.meterDone = run.meterDone or {}
    run.meterAwayKeys = run.meterAwayKeys or {}
    for _, id in ipairs(ids) do
        if epoch ~= capEpoch or id > cap then
            local key = epoch .. ":" .. id
            if not run.meterDone[key] then run.meterDone[key] = true; run.meterAwayKeys[key] = true end
        end
    end
end
-- is the meter still counting from where the paused run left it (no reset since)?
function TS:MeterContinuous(run)
    local n = self:MeterNewest()
    return n ~= nil and run.meterCap ~= nil and n >= run.meterCap
end

-- the run is finished with the meter: whatever is still waiting is missing; the working ledger is let go
-- (0.45.19) Fight export: one copy of the run's fights, taken once as the meter is let go, for calibrating the
-- raid DPS / HPS steps against public logs. Kept in TavernScribeDB.fightExport (newest TS.FIGHT_EXPORT_MAX runs).
-- Per fight: key, seconds, boss or not, when it was read; per member: damage, healing for others, Arcane Explosion.
-- Per member over the run: boss / trash damage with the exact seconds Bring It Down and Clean Sweep divide by.
-- A number the meter didn't give is left out (nil, shown "unavailable"), never written as 0.
TS.FIGHT_EXPORT_MAX = 10
function TS:FightExport(run)
    if not run or not run.meter or run.fightExported then return nil end
    local db = self.db
    if not db then return nil end
    local secs = run.roleSecs or {}
    local out = { run = run.id, dungeon = run.dungeon, start = run.start, v = 1, split = not run.splitUnsure,
        secs = { all = secs.all, boss = secs.boss, trash = secs.trash }, enc = {}, fights = {}, members = {} }
    for i, e in ipairs(run.encLog or {}) do out.enc[i] = { name = e.name, outcome = e.outcome, t = e.t } end
    local keys = {}
    for key in pairs(run.meter) do keys[#keys + 1] = key end
    table.sort(keys)
    for _, key in ipairs(keys) do
        local fight = run.meter[key]
        local f = { key = key, dur = type(fight.dur) == "number" and fight.dur or nil, t = fight.t,
            boss = run.bossFights and run.bossFights[key] and true or false, m = {} }
        for name, a in pairs(fight.members or {}) do
            local heal = tonumber(a.heal)
            f.m[name] = { dmg = tonumber(a.dmg), ae = a.dmgBy and tonumber(a.dmgBy["Arcane Explosion"]) or nil,
                heal = heal and math.max(0, heal - (tonumber(a.selfHeal) or 0) - (tonumber(a.selfWard) or 0) - (tonumber(a.unsureWard) or 0)) or nil }
        end
        out.fights[#out.fights + 1] = f
    end
    for name, m in pairs(run.members or {}) do
        local st = m.stats or {}
        local timed, boss = tonumber(st.dmgTimed), tonumber(st.dmgBoss)
        out.members[name] = { class = m.class, level = m.level, dmgAll = timed, dmgBoss = boss,
            dmgTrash = timed and boss and (timed - boss) or nil, healOthers = st.heal ~= nil and self.HealForOthers and self.HealForOthers(m) or nil }
    end
    db.fightExport = db.fightExport or {}
    table.insert(db.fightExport, out)
    while #db.fightExport > TS.FIGHT_EXPORT_MAX do table.remove(db.fightExport, 1) end
    run.fightExported = true
    return out
end
-- the export as text lines (/ts export): what's missing reads "unavailable"
function TS.FightExportLines(e)
    local function n(v) return v == nil and "unavailable" or tostring(math.floor(v + 0.5)) end
    local lines = { ("%s %s  fights %d  seconds all %s boss %s trash %s%s"):format(tostring(e.dungeon), tostring(e.run),
        #e.fights, n(e.secs.all), n(e.secs.boss), n(e.secs.trash), e.split and "" or "  (boss/trash split unsure)") }
    for _, x in ipairs(e.enc) do lines[#lines + 1] = ("  encounter %s %s at %s"):format(tostring(x.name), tostring(x.outcome), n(x.t)) end
    local names = {}
    for name in pairs(e.members) do names[#names + 1] = name end
    table.sort(names)
    for _, name in ipairs(names) do
        local m = e.members[name]
        local tr = e.secs.trash and e.secs.trash > 0 and m.dmgTrash and (m.dmgTrash / e.secs.trash) or nil
        lines[#lines + 1] = ("  %s  boss dmg %s  trash dmg %s over %s s (%s DPS)  heal for others %s  totems unavailable")
            :format(name, n(m.dmgBoss), n(m.dmgTrash), n(e.secs.trash), n(tr), n(m.healOthers))
    end
    return lines
end
function TS:MeterFinish(run)
    if run.meterPending then
        run.meterMissing = run.meterMissing or {}
        for key in pairs(run.meterPending) do if not (run.meterDone and run.meterDone[key]) then run.meterMissing[key] = true end end
        run.meterPending = nil
    end
    if run.meter then self:ApplyMeter(run) end
    if run.meter then TS.Safe("fightexport", self.FightExport, self, run) end
    run.meterRetry, run.meterTimer, run.meterFinal, run.meterFinalDone = nil, nil, nil, nil
    run.meter, run.meterChain, run.meterDone, run.meterMissing, run.meterMaxBy, run.meterGuids = nil, nil, nil, nil, nil, nil
    run.meterCap, run.meterCapEpoch, run.meterResetPending, run.meterAwayKeys = nil, nil, nil, nil
    run.overallStart, run.overallLast, run.overallBank = nil, nil, nil
end
function TS:MeterSettled(run)
    return not run.meterFinal or run.meterFinalDone or not (run.meterPending and next(run.meterPending))
end
