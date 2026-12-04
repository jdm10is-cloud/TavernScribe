-- TavernScribe: who cast the buff that did the work.
-- Some effects show up in the damage meter under the person WEARING them, not the one who cast them:
-- Thorns damage is listed under the warrior it was on, Retribution Aura under whoever stood in it,
-- Judgement of Light healing under the attacker it healed, Windfury Totem's swings under the fighter.
-- The meter says how much; the buff itself says who cast it. So we watch the party's buffs (and the
-- Judgements on enemies) during each fight, and credit each wearer's amount to that buff's caster.
--   one caster seen on that wearer in that fight -> theirs
--   two casters (recast mid-fight by another)    -> shared by them, never split by guess
--   no caster seen (hidden, or not watched)      -> kept as a party total, no name
-- Read-only: nothing here changes any buff.
local ADDON, TS = ...

local function issecret(v) return issecretvalue ~= nil and issecretvalue(v) == true end

-- The effects. line = how the meter names the spell; buff = the aura that says who cast it.
-- self = the line is already under its caster (their own shield, their own spell).
TS.SOURCED = {
    { key = "thorns",   line = { "Thorns" },                                buff = { "Thorns" },            class = "DRUID",   kind = "dmg",  label = "Thorns" },
    { key = "retAura",  line = { "Retribution Aura" },                      buff = { "Retribution Aura" },  class = "PALADIN", kind = "dmg",  label = "Retribution Aura" },
    { key = "jol",      line = { "Judgement of Light", "Judgment of Light" }, buff = { "Judgement of Light", "Judgment of Light" }, enemy = true, class = "PALADIN", kind = "heal", label = "Judgement of Light" },
    { key = "wf",       line = { "Windfury Totem" },                        buff = { "Windfury Totem" },    class = "SHAMAN",  kind = "dmg",  label = "Windfury Totem" },
    { key = "lshield",  line = { "Lightning Shield" },                      self = true, class = "SHAMAN",  kind = "dmg",  label = "Lightning Shield" },
    { key = "hshield",  line = { "Holy Shield" },                           self = true, class = "PALADIN", kind = "dmg",  label = "Holy Shield" },
    { key = "retal",    line = { "Retaliation" },                           self = true, class = "WARRIOR", kind = "dmg",  label = "Retaliation" },
    { key = "vamp",     line = { "Vampiric Embrace" },                      self = true, class = "PRIEST",  kind = "heal", label = "Vampiric Embrace" },
    -- a Healthstone doesn't say who made it, and it may have been made before the run: a party total, no name
    { key = "hstone",   line = { "Healthstone" },                           unnamed = true, class = "WARLOCK", kind = "heal", label = "Healthstones" },
}
local BY_KEY = {}
for _, s in ipairs(TS.SOURCED) do BY_KEY[s.key] = s end
TS.SOURCED_BY_KEY = BY_KEY

local function matches(name, list)
    if type(name) ~= "string" or issecret(name) or not list then return false end
    for _, w in ipairs(list) do if name:find(w, 1, true) then return true end end
    return false
end

-- Which effect a meter line belongs to ("Thorns" in the damage list -> thorns)
function TS.SourcedLine(name, kind)
    for _, s in ipairs(TS.SOURCED) do
        -- Windfury lines are picked out by TS.IsWindfuryTotem (a shaman's own swing is their weapon)
        if s.kind == kind and s.key ~= "wf" and matches(name, s.line) then
            return s.key
        end
    end
end
local function buffKey(name, enemy)
    for _, s in ipairs(TS.SOURCED) do
        if s.buff and (s.enemy or false) == (enemy or false) and matches(name, s.buff) then return s.key end
    end
end

------------------------------------------------------------------------
-- Reading auras (newer API first, the old one as a fallback)
------------------------------------------------------------------------
local function auraAt(unit, i, filter)
    if C_UnitAuras and C_UnitAuras.GetAuraDataByIndex then
        local ok, a = pcall(C_UnitAuras.GetAuraDataByIndex, unit, i, filter)
        if ok then return a end
        return nil
    end
    if UnitAura then
        local ok, name, _, _, _, _, _, source = pcall(UnitAura, unit, i, filter)
        if ok and name then return { name = name, sourceUnit = source } end
    end
end

-- What the probe learns: can we read who cast a buff, in and out of combat?
local probe = { read = 0, hidden = 0, nonplayer = 0, combatRead = 0, combatHidden = 0, seen = {}, seenN = 0 }
TS.auraProbe = probe
local function note(text)
    if not probe.seen[text] and probe.seenN < 30 then probe.seen[text] = true; probe.seenN = probe.seenN + 1 end
end

local function inCombat() return InCombatLockdown and InCombatLockdown() or false end

-- "party2" -> "Name"; a pet's owner; nil for totems, enemies and anything hidden
local function casterOf(su)
    if su == nil then return nil, "none" end
    if issecret(su) then return nil, "hidden" end
    if type(su) ~= "string" then return nil, "none" end
    local owner = su:match("^(%a-)pet(%d*)$")
    if owner then su = (owner == "" and "player") or (owner .. su:match("(%d*)$")) end
    if UnitIsPlayer and not UnitIsPlayer(su) then return nil, "nonplayer" end
    local name = TS.UnitFull(su)
    if not name then return nil, "hidden" end
    return name
end

-- one aura: is it one we watch, and who cast it?
local function look(a, enemy, wearer, rec)
    if a == nil then return end
    if issecret(a) or issecret(a.name) then
        probe.hidden = probe.hidden + 1
        if inCombat() then probe.combatHidden = probe.combatHidden + 1 end
        return
    end
    local key = buffKey(a.name, enemy)
    if not key then return end
    local caster, why = casterOf(a.sourceUnit)
    if not caster then
        if why == "hidden" then
            probe.hidden = probe.hidden + 1
            if inCombat() then probe.combatHidden = probe.combatHidden + 1 end
        elseif why == "nonplayer" then probe.nonplayer = probe.nonplayer + 1 end
        note(a.name .. (enemy and " on an enemy" or (" on " .. TS.first(wearer))) .. ": caster " .. (why or "unknown") .. (inCombat() and " (in combat)" or ""))
        return
    end
    probe.read = probe.read + 1
    if inCombat() then probe.combatRead = probe.combatRead + 1 end
    -- which Windfury Totem rank each shaman's buff is (its spell ID), to compare with the meter's lines later
    if key == "wf" and a.spellId and not issecret(a.spellId) then
        rec.wfIds = rec.wfIds or {}
        rec.wfIds[caster] = rec.wfIds[caster] or {}
        rec.wfIds[caster][a.spellId] = true
    end
    note(a.name .. (enemy and " on an enemy" or (" on " .. TS.first(wearer))) .. " from " .. TS.first(caster) .. (inCombat() and " (in combat)" or ""))
    if enemy then
        rec.enemy[key] = rec.enemy[key] or {}
        rec.enemy[key][caster] = true
    else
        rec.wear[wearer] = rec.wear[wearer] or {}
        rec.wear[wearer][key] = rec.wear[wearer][key] or {}
        rec.wear[wearer][key][caster] = true
    end
end

local PARTY = { "player", "party1", "party2", "party3", "party4" }
local function newRecord() return { wear = {}, enemy = {} } end

-- out of combat: what everyone is wearing right now (replaced per person on each change)
local standing = newRecord()
-- in combat: everything seen during this fight (only added to, so a recast by someone else shows up)
local live
local finished = {} -- fights that ended, waiting for the meter to be read

local function scanUnit(unit, rec, replace)
    local wearer = UnitExists and UnitExists(unit) and TS.UnitFull(unit)
    if not wearer then return end
    if replace then rec.wear[wearer] = nil end
    for i = 1, 40 do
        local a = auraAt(unit, i, "HELPFUL")
        if not a then break end
        look(a, false, wearer, rec)
    end
end
local function scanEnemy(unit, rec)
    if not (UnitExists and UnitExists(unit)) then return end
    if UnitCanAttack and not UnitCanAttack("player", unit) then return end
    for i = 1, 40 do
        local a = auraAt(unit, i, "HARMFUL")
        if not a then break end
        look(a, true, nil, rec)
    end
end

local function copy(rec)
    local out = newRecord()
    for w, keys in pairs(rec.wear) do
        out.wear[w] = {}
        for k, set in pairs(keys) do out.wear[w][k] = {}; for c in pairs(set) do out.wear[w][k][c] = true end end
    end
    for k, set in pairs(rec.enemy) do out.enemy[k] = {}; for c in pairs(set) do out.enemy[k][c] = true end end
    return out
end

function TS:ScanPartyAuras()
    standing = newRecord()
    for _, u in ipairs(PARTY) do scanUnit(u, standing, true) end
    return standing
end

-- Only during a run. A changed aura on a party member or an enemy we can see.
local dirty = {}
local function onAura(self, unit, info)
    if not self.run or type(unit) ~= "string" then return end
    local party = unit == "player" or unit:find("^party%d$")
    if live then
        -- in a fight: look only at the auras that were just added (cheap, and enough)
        -- (any part of the update can be hidden in combat: a hidden value is never tested, just skipped)
        local full = type(info) == "table" and not issecret(info) and info.isFullUpdate
        local added = type(info) == "table" and not issecret(info) and info.addedAuras
        if full ~= nil and issecret(full) then full = true end
        if added ~= nil and issecret(added) then added = nil end
        if type(info) == "table" and not issecret(info) and full ~= true and type(added) == "table" then
            local wearer = party and TS.UnitFull(unit)
            local enemy = not party and UnitCanAttack and UnitCanAttack("player", unit)
            if not wearer and not enemy then return end
            for _, a in ipairs(added) do if type(a) == "table" and not issecret(a) then look(a, not party, wearer, live) end end
        elseif party then scanUnit(unit, live, false)
        elseif unit == "target" or unit == "focus" or unit:find("^nameplate") then scanEnemy(unit, live) end
        return
    end
    if party and not dirty[unit] then
        dirty[unit] = true
        C_Timer.After(0.5, function()
            dirty[unit] = nil
            if not live then TS.Safe("auras", scanUnit, unit, standing, true) end
        end)
    end
end
TS:RegisterEvent("UNIT_AURA", onAura)
TS:RegisterEvent("GROUP_ROSTER_UPDATE", function(self) if self.run and not live then self:ScanPartyAuras() end end)
TS:On("RUN_STARTED", function(self) self:ResetAuraRecords(); TS.Safe("auras", self.ScanPartyAuras, self) end)

TS:RegisterEvent("PLAYER_REGEN_DISABLED", function(self)
    if not self.run then return end
    live = copy(standing) -- what everyone wore as the pull began
    live.t0 = GetTime and GetTime() or 0
    for _, u in ipairs(PARTY) do scanUnit(u, live, false) end
    scanEnemy("target", live)
end)
TS:RegisterEvent("PLAYER_REGEN_ENABLED", function(self)
    if not live then return end
    local rec = live
    rec.dur = (GetTime and GetTime() or 0) - (rec.t0 or 0)
    finished[#finished + 1] = rec
    while #finished > 10 do table.remove(finished, 1) end
    live = nil
    -- Right after the fight: the buffs are still on (Windfury lingers a few seconds), and out of combat the game
    -- names their casters again. Added to this fight's record as evidence of who supplied them; two different
    -- shamans seen means shared, never a guess.
    local function after()
        for _, u in ipairs(PARTY) do scanUnit(u, rec, false) end
        rec.after = true
    end
    TS.Safe("auras", after)
    if C_Timer and C_Timer.After then C_Timer.After(0.6, function() TS.Safe("auras", after) end) end
end)

-- The aura record for a fight being read from the meter for the first time:
-- the oldest finished fight, else the one still going, else what everyone wears right now.
-- Matched by length when the meter gives the fight's: the first finished record within a few seconds of it
-- (so a combat that made no meter fight, or the reverse, doesn't shift every fight after it).
function TS:TakeAuraRecord(dur)
    if #finished > 0 and type(dur) == "number" and dur > 0 then
        for i, rec in ipairs(finished) do
            if rec.dur and math.abs(rec.dur - dur) <= math.max(3, dur * 0.15) then
                -- records older than the match had no fight of their own on the meter
                for _ = 1, i - 1 do table.remove(finished, 1) end
                return table.remove(finished, 1)
            end
        end
    end
    if #finished > 0 then return table.remove(finished, 1) end
    if live then return copy(live) end
    return copy(standing)
end
function TS:ResetAuraRecords() finished = {}; live = nil end

------------------------------------------------------------------------
-- Crediting: one fight's sourced lines -> who gets them
------------------------------------------------------------------------
-- fight.lines[wearer][key] = amount (filled by Combat.lua from the meter's spell lists)
-- fight.sourced = { { key, wearer, amount, casters = { names } } }
function TS:CreditFight(run, fight)
    fight.sourced = {}
    local rec = fight.auras or newRecord()
    for wearer, keys in pairs(fight.lines or {}) do
        for key, amount in pairs(keys) do
            local s = BY_KEY[key]
            local set
            if s.self then
                set = { [wearer] = true }
            elseif s.unnamed then
                set = {}
            elseif s.enemy then
                set = rec.enemy[key]
            else
                set = rec.wear[wearer] and rec.wear[wearer][key]
            end
            local casters = {}
            for c in pairs(set or {}) do if run.members[c] then casters[#casters + 1] = c end end
            table.sort(casters)
            local how = (#casters == 1 and "confirmed") or (#casters >= 2 and "shared") or "unknown"
            -- nobody seen supplying it: if exactly one shaman was in this fight, it can only have been theirs
            if #casters == 0 and key == "wf" then
                local only = TS.OnlyShaman(run, fight)
                if only then casters = { only }; how = "inferred" end
            end
            fight.sourced[#fight.sourced + 1] = { key = key, wearer = wearer, amount = amount, casters = casters, how = how }
        end
    end
end

-- The one shaman in a fight, when there was exactly one: someone in it (on the meter for this fight), or in the
-- group throughout the run. Two or more, or none: nil.
function TS.OnlyShaman(run, fight)
    local found
    for name, m in pairs(run.members or {}) do
        if m.class == "SHAMAN" then
            local inFight = fight.members and fight.members[name] ~= nil
            local always = not m.left and (not m.joined or not run.start or m.joined - run.start <= 120)
            if inFight or always then
                if found and found ~= name then return nil end
                found = name
            end
        end
    end
    return found
end

-- Run totals. For each member: stats.given[key] = what they're credited with, and
-- stats.givenTo[key][wearer] = whose hits or heals it came through.
-- run.sharedGiven[key] = { amount, casters = { names } } and run.unnamedGiven[key] = amount.
function TS:ApplySourced(run)
    for _, m in pairs(run.members) do m.stats.given, m.stats.givenTo, m.stats.givenHow = nil, nil, nil end
    run.sharedGiven, run.unnamedGiven = nil, nil
    for _, fight in pairs(run.meter or {}) do
        for _, s in ipairs(fight.sourced or {}) do
            if #s.casters == 1 then
                local m = run.members[s.casters[1]]
                m.stats.given = m.stats.given or {}
                m.stats.givenTo = m.stats.givenTo or {}
                m.stats.given[s.key] = (m.stats.given[s.key] or 0) + s.amount
                m.stats.givenTo[s.key] = m.stats.givenTo[s.key] or {}
                m.stats.givenTo[s.key][s.wearer] = (m.stats.givenTo[s.key][s.wearer] or 0) + s.amount
                -- how sure: seen (confirmed) or the only one who could have (inferred), kept apart
                m.stats.givenHow = m.stats.givenHow or {}
                m.stats.givenHow[s.key] = m.stats.givenHow[s.key] or { confirmed = 0, inferred = 0 }
                local k2 = s.how == "inferred" and "inferred" or "confirmed"
                m.stats.givenHow[s.key][k2] = m.stats.givenHow[s.key][k2] + s.amount
            elseif #s.casters >= 2 then
                run.sharedGiven = run.sharedGiven or {}
                local id = s.key .. "|" .. table.concat(s.casters, "+")
                local sh = run.sharedGiven[id] or { key = s.key, amount = 0, casters = s.casters }
                sh.amount = sh.amount + s.amount
                run.sharedGiven[id] = sh
            else
                run.unnamedGiven = run.unnamedGiven or {}
                run.unnamedGiven[s.key] = (run.unnamedGiven[s.key] or 0) + s.amount
            end
        end
    end
    for _, m in pairs(run.members) do
        for k, v in pairs(m.stats.given or {}) do m.stats.given[k] = math.floor(v) end
    end
end

-- Windfury, fight by fight: how much went through whom, and why it was credited the way it was
-- (who was seen supplying each person's Windfury just before the pull). With the totem spell IDs both sides
-- report, so we can see whether a rank tells the shamans apart.
function TS:WindfuryDiagnostics(run)
    local out = {}
    if not run then return out end
    local keys = {}
    for k, f in pairs(run.meter or {}) do if type(f) == "table" then keys[#keys + 1] = k end end
    table.sort(keys, function(a, b) return tostring(a) < tostring(b) end)
    local named, shared, nobody = 0, 0, 0
    for i, k in ipairs(keys) do
        local f = run.meter[k]
        for _, s in ipairs(f.sourced or {}) do
            if s.key == "wf" then
                local why
                if #s.casters == 1 and s.how == "inferred" then why = "-> " .. TS.first(s.casters[1]) .. " (inferred: the only shaman in the fight)"; named = named + s.amount
                elseif #s.casters == 1 then why = "-> " .. TS.first(s.casters[1]) .. " (confirmed: only their Windfury was seen on " .. TS.first(s.wearer) .. ", before or right after the fight)"; named = named + s.amount
                elseif #s.casters >= 2 then
                    local cs = {}
                    for j, c in ipairs(s.casters) do cs[j] = TS.first(c) end
                    why = "-> shared " .. table.concat(cs, "+") .. " (both seen on " .. TS.first(s.wearer) .. ")"; shared = shared + s.amount
                else why = "-> unknown (no caster seen on " .. TS.first(s.wearer) .. ", and more than one shaman could have)"; nobody = nobody + s.amount end
                local meterIds = {}
                for id, n in pairs((f.wfSpell or {})[s.wearer] or {}) do meterIds[#meterIds + 1] = id .. ":" .. math.floor(n) end
                table.sort(meterIds)
                out[#out + 1] = string.format("fight %d: %s %s %s%s", i, TS.first(s.wearer), TS.FormatNumber(s.amount), why,
                    #meterIds > 0 and ("  [meter spell IDs " .. table.concat(meterIds, ", ") .. "]") or "")
            end
        end
        for caster, ids in pairs((f.auras or {}).wfIds or {}) do
            local list = {}
            for id in pairs(ids) do list[#list + 1] = tostring(id) end
            table.sort(list)
            out[#out + 1] = string.format("   fight %d: %s's Windfury buff spell ID %s", i, TS.first(caster), table.concat(list, ", "))
        end
    end
    if #out > 0 then
        table.insert(out, 1, string.format("Windfury in this run: credited to one shaman %s (confirmed or inferred), shared %s, unknown %s",
            TS.FormatNumber(named), TS.FormatNumber(shared), TS.FormatNumber(nobody)))
    end
    return out
end

-- "Thorns: Elowen 4,210 (on Garrick 3,900, Mira 310)" lines for /ts meters
function TS:SourcedReport(run)
    local out = {}
    local names = {}
    for n in pairs(run.members) do names[#names + 1] = n end
    table.sort(names)
    for _, s in ipairs(TS.SOURCED) do
        for _, n in ipairs(names) do
            local m = run.members[n]
            local v = m.stats.given and m.stats.given[s.key]
            if v and v > 0 then
                local to = {}
                for w, a in pairs(m.stats.givenTo[s.key] or {}) do to[#to + 1] = TS.first(w) .. " " .. math.floor(a) end
                table.sort(to)
                out[#out + 1] = s.label .. ": " .. TS.first(n) .. " " .. v .. (s.self and "" or (" (through " .. table.concat(to, ", ") .. ")"))
            end
        end
        for _, sh in pairs(run.sharedGiven or {}) do
            if sh.key == s.key then
                local cs = {}
                for i, c in ipairs(sh.casters) do cs[i] = TS.first(c) end
                out[#out + 1] = s.label .. ": shared by " .. table.concat(cs, " and ") .. " " .. math.floor(sh.amount)
            end
        end
        local un = run.unnamedGiven and run.unnamedGiven[s.key]
        if un and un > 0 then out[#out + 1] = s.label .. ": " .. math.floor(un) .. " with no caster seen (party total, no name)" end
    end
    return out
end

function TS:AuraProbeReport()
    local out = {}
    out[#out + 1] = "Buff casters read: " .. probe.read .. " (in combat " .. probe.combatRead .. "), hidden: " .. probe.hidden
        .. " (in combat " .. probe.combatHidden .. "), cast by a non-player (totem etc.): " .. probe.nonplayer
    out[#out + 1] = "API: " .. ((C_UnitAuras and C_UnitAuras.GetAuraDataByIndex) and "C_UnitAuras" or (UnitAura and "UnitAura" or "none"))
    local seen = {}
    for t in pairs(probe.seen) do seen[#seen + 1] = t end
    table.sort(seen)
    if #seen == 0 then out[#out + 1] = "Watched buffs seen: none yet (Thorns, Retribution Aura, Windfury Totem, Judgement of Light)"
    else for _, t in ipairs(seen) do out[#out + 1] = "  " .. t end end
    -- right now, everything on the party with its caster (not just the watched ones), out of combat only
    if not inCombat() then
        out[#out + 1] = "Every buff on the party right now, with its caster:"
        for _, u in ipairs(PARTY) do
            local wearer = UnitExists and UnitExists(u) and TS.UnitFull(u)
            if wearer then
                local parts = {}
                for i = 1, 40 do
                    local a = auraAt(u, i, "HELPFUL")
                    if not a then break end
                    if issecret(a) or issecret(a.name) then parts[#parts + 1] = "<hidden>"
                    else
                        local c, why = casterOf(a.sourceUnit)
                        parts[#parts + 1] = tostring(a.name) .. " (" .. (c and TS.first(c) or why or "?") .. ")"
                    end
                end
                out[#out + 1] = "  " .. TS.first(wearer) .. ": " .. (#parts > 0 and table.concat(parts, ", ") or "none")
            end
        end
    end
    return out
end
