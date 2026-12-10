-- TavernScribe (0.44.17): a passive, silent probe. It only READS and records what this client lets an addon see,
-- so later cards are built on what is proven, never guessed. Nothing here changes a card, a stat or a tale.
-- Saved to TavernScribeDB.probe17 and shown at the end of /ts meters.
-- Every conclusion is recorded with how it was read and whether the value was readable:
--   confirmed  = read directly, value readable
--   inferred   = pieced together (e.g. alive again 4 s after "dying")
--   unavailable= the value was hidden (secret), missing, or the function doesn't exist
local ADDON, TS = ...

local function issecret(v) return issecretvalue ~= nil and issecretvalue(v) == true end
local function rd(v) if v == nil then return "nil" elseif issecret(v) then return "<hidden>" else return tostring(v):sub(1, 40) end end
local function inCombat() return InCombatLockdown and InCombatLockdown() and true or false end
local function stamp() return date("%H:%M:%S") end
local function spellName(id)
    if id == nil or issecret(id) then return nil end
    local ok, n
    if C_Spell and C_Spell.GetSpellName then ok, n = pcall(C_Spell.GetSpellName, id)
    elseif GetSpellInfo then ok, n = pcall(GetSpellInfo, id) end
    if ok and type(n) == "string" and not issecret(n) then return n end
end

local D -- TavernScribeDB.probe17, set at login
local MAX = 40
local function push(list, entry)
    if not D then return end
    local t = D[list]
    if #t >= MAX then D.dropped = (D.dropped or 0) + 1; return end
    t[#t + 1] = entry
end
local function count(key) if D then D.counts[key] = (D.counts[key] or 0) + 1 end end

TS:RegisterEvent("PLAYER_LOGIN", function(self)
    self.db.probe17 = { since = date("%Y-%m-%d %H:%M"), version = self.version, counts = {},
        events = {}, deaths = {}, fields = {}, totemHeals = {}, dispels = {}, totems = {}, sources = {} }
    D = self.db.probe17
end)

------------------------------------------------------------------------
-- 1. Boss events: do dungeon bosses announce themselves on this client?
------------------------------------------------------------------------
local function logEvent(ev)
    return function(_, ...)
        count(ev)
        local a = { ... }
        local parts = {}
        for i = 1, math.min(select("#", ...), 5) do parts[#parts + 1] = rd(a[i]) end
        push("events", stamp() .. " " .. ev .. " (" .. table.concat(parts, ", ") .. ")" .. (inCombat() and " in combat" or ""))
    end
end
for _, ev in ipairs({ "ENCOUNTER_START", "ENCOUNTER_END", "BOSS_KILL", "UNIT_DIED", "UNIT_DEATH", "PARTY_KILL" }) do
    TS:RegisterEvent(ev, logEvent(ev))
end

------------------------------------------------------------------------
-- 2. Deaths and Feign Death, with the 4-second recheck
------------------------------------------------------------------------
-- A member that turns dead is checked again 4 s later:
--   still dead                               -> death (confirmed)
--   alive again, UnitIsFeignDeath said true  -> feign (confirmed)
--   alive again, Feign Death not readable    -> ambiguous (inferred: feign, or a fast self-res)
--   alive again, UnitIsFeignDeath said false -> fast res (inferred)
local wasDead = {}
local function fdRead(unit)
    if not UnitIsFeignDeath then return "unavailable", nil end
    local ok, fd = pcall(UnitIsFeignDeath, unit)
    if not ok or fd == nil or issecret(fd) then return "unavailable", nil end
    return "readable", fd and true or false
end
local function deadRead(unit)
    if not UnitIsDeadOrGhost then return nil end
    local ok, d = pcall(UnitIsDeadOrGhost, unit)
    if not ok or issecret(d) then return nil end
    return d and true or false
end
local function scanDeaths()
    if not D or not TS.GroupUnits then return end
    for _, unit in ipairs(TS:GroupUnits() or {}) do
        local who = TS.UnitFull and TS.UnitFull(unit) or unit
        if who and not issecret(who) then
            local dead = deadRead(unit)
            if dead == nil then count("deadUnreadable") end
            local fdState, fd = fdRead(unit)
            if dead and not wasDead[who] then
                local t0, combat0 = stamp(), inCombat()
                count("deathTransitions")
                C_Timer.After(4, function()
                    local still = deadRead(unit)
                    local fdState2, fd2 = fdRead(unit)
                    local fdKnown = (fd == true or fd2 == true) and true or ((fdState == "readable" or fdState2 == "readable") and false or nil)
                    local verdict, conf
                    if still == nil then verdict, conf = "unknown", "unavailable"
                    elseif still then verdict, conf = (fd == true and "feign, still down" or "death"), (fd == true and "confirmed" or "confirmed")
                    elseif fdKnown == true then verdict, conf = "feign", "confirmed"
                    elseif fdKnown == nil then verdict, conf = "ambiguous", "inferred"
                    else verdict, conf = "fast res", "inferred" end
                    count("death:" .. verdict)
                    push("deaths", string.format("%s %s (%s): %s [%s] method=dead-then-recheck-4s, FeignDeath at death=%s (%s), at 4s=%s (%s)",
                        t0, TS.short and TS.short(who) or who, combat0 and "in combat" or "out of combat", verdict, conf,
                        tostring(fd), fdState, tostring(fd2), fdState2))
                end)
            elseif not dead and wasDead[who] then
                count("aliveAgain")
            end
            -- seen as "not dead" but feigning: party Feign Death that UnitIsDeadOrGhost doesn't report
            if not dead and fd == true then count("feignWhileNotDead") end
            wasDead[who] = dead or nil
        end
    end
end

------------------------------------------------------------------------
-- 3. Totem slots: readable or secret, in and out of combat (no durations)
------------------------------------------------------------------------
local function scanTotems(why)
    if not D then return end
    local parts = {}
    for slot = 1, 4 do
        local secretFlag = "n/a"
        if ShouldTotemSlotBeSecret then
            local ok, s = pcall(ShouldTotemSlotBeSecret, slot)
            secretFlag = ok and rd(s) or "error"
        end
        local have, name = "n/a", "n/a"
        if GetTotemInfo then
            local ok, h, n = pcall(GetTotemInfo, slot)
            if ok then have, name = rd(h), rd(n) else have = "error" end
        end
        if have ~= "false" then parts[#parts + 1] = slot .. ": have=" .. have .. " name=" .. name .. " secret=" .. secretFlag end
        count("totemSlot:" .. (have == "<hidden>" and "hidden" or "readable"))
    end
    if #parts > 0 then
        push("totems", stamp() .. " " .. why .. (inCombat() and " in combat" or " out of combat") .. ": " .. table.concat(parts, " | "))
    end
end

-- party shamans: no game function gives another player's totem slots; record that once
local function partyShamans()
    local list = {}
    for _, unit in ipairs(TS.GroupUnits and TS:GroupUnits() or {}) do
        if unit ~= "player" then
            local ok, _, cls = pcall(UnitClass, unit)
            if ok and cls == "SHAMAN" then list[#list + 1] = unit end
        end
    end
    return list
end

TS:RegisterEvent("PLAYER_TOTEM_UPDATE", function() count("PLAYER_TOTEM_UPDATE"); scanTotems("totem update") end)

------------------------------------------------------------------------
-- 4. After each fight: meter fields, totem healing, who cleanses are credited to
------------------------------------------------------------------------
local function fieldList(t)
    local keys = {}
    if type(t) ~= "table" or issecret(t) then return "<not readable>" end
    pcall(function() for k, v in pairs(t) do keys[#keys + 1] = tostring(k) .. "=" .. (issecret(v) and "hidden" or type(v)) end end)
    table.sort(keys)
    return table.concat(keys, ", ")
end
local function isTotemish(s) return type(s) == "string" and not issecret(s) and (s:find("Totem") or s:find("Healing Stream") or s:find("Cleansing")) end

local function shamanByName()
    local map = {}
    for _, unit in ipairs(TS.GroupUnits and TS:GroupUnits() or {}) do
        local ok, n = pcall(UnitName, unit)
        local ok2, _, cls = pcall(UnitClass, unit)
        if ok and ok2 and type(n) == "string" and not issecret(n) then map[n] = cls end
    end
    return map
end

local function readAfterFight()
    local dm = C_DamageMeter
    if not D or not dm or not dm.GetCombatSessionFromType or not dm.GetCombatSessionSourceFromType then return end
    local ST = Enum and Enum.DamageMeterSessionType
    local current = ST and (ST.Current or ST.LastCombat or ST.Overall) or 1
    local types = {}
    if Enum and type(Enum.DamageMeterType) == "table" then
        for k, v in pairs(Enum.DamageMeterType) do if type(v) == "number" then types[#types + 1] = { k, v } end end
    end
    local classes = shamanByName()
    for _, mt in ipairs(types) do
        local label, kind = mt[1], mt[2]
        local isHeal = label:find("Heal") ~= nil
        local isDispel = label:find("Dispel") ~= nil
        local ok, sess = pcall(dm.GetCombatSessionFromType, current, kind)
        local srcs = ok and type(sess) == "table" and not issecret(sess) and sess.combatSources
        if type(srcs) == "table" and not issecret(srcs) then
            for _, src in ipairs(srcs) do
                if not D.sources[label] then D.sources[label] = fieldList(src) end -- every field a source entry has
                local nm, g = src.name, src.sourceGUID
                if g ~= nil and not issecret(g) then
                    local ok2, det = pcall(dm.GetCombatSessionSourceFromType, current, kind, g)
                    local spells = ok2 and type(det) == "table" and not issecret(det) and det.combatSpells
                    if type(spells) == "table" and not issecret(spells) then
                        for _, sp in ipairs(spells) do
                            -- every field a per-spell entry has (looking for max hit / crit)
                            if not D.fields[label] then D.fields[label] = fieldList(sp) end
                            local id, amt, cr = sp.spellID, sp.totalAmount, sp.creatureName
                            local sn = spellName(id)
                            local who = rd(nm)
                            local cls = type(nm) == "string" and not issecret(nm) and classes[(nm:match("^[^-]+"))] or nil
                            if isHeal and (isTotemish(sn) or isTotemish(cr)) then
                                count("totemHeal:" .. (issecret(amt) and "amountHidden" or "amountReadable"))
                                push("totemHeals", string.format("%s %s (%s): %s #%s creature=%s amount=%s",
                                    stamp(), who, tostring(cls), tostring(sn), rd(id), rd(cr), issecret(amt) and "hidden" or "readable"))
                            end
                            if isDispel then
                                local credit
                                if nm == nil or issecret(nm) then credit = "secret/nil"
                                elseif isTotemish(nm) then credit = "totem"
                                elseif cls == "SHAMAN" then credit = (isTotemish(sn) or isTotemish(cr)) and "shaman (totem spell)" or "shaman"
                                else credit = "other" end
                                count("dispelCredit:" .. credit)
                                push("dispels", string.format("%s credited to %s [%s]: %s #%s creature=%s amount=%s",
                                    stamp(), who, credit, tostring(sn), rd(id), rd(cr), rd(amt)))
                            end
                        end
                    end
                elseif isDispel then
                    count("dispelCredit:secret/nil")
                end
            end
        end
    end
end

TS:RegisterEvent("PLAYER_REGEN_DISABLED", function() if D then C_Timer.After(1, function() scanTotems("fight start") end) end end)
TS:RegisterEvent("PLAYER_REGEN_ENABLED", function()
    if not D then return end
    scanTotems("fight end")
    if #partyShamans() > 0 then count("partyShamanFights") end
    C_Timer.After(3, function()
        if inCombat() then return end
        local ok, err = pcall(readAfterFight)
        if not ok then push("events", stamp() .. " probe error: " .. tostring(err):sub(1, 90)) end
    end)
end)

C_Timer.After(6, function()
    if C_Timer.NewTicker then C_Timer.NewTicker(0.5, function() pcall(scanDeaths) end) end
end)

------------------------------------------------------------------------
-- Report (added to /ts meters)
------------------------------------------------------------------------
function TS:Probe17Report()
    local L = {}
    if not D then return { "probe not started" } end
    local function add(s) L[#L + 1] = s end
    add("Probe since " .. D.since .. (D.dropped and (" (" .. D.dropped .. " entries over the cap, not kept)") or ""))
    add("Party totem slots: no game function reads another player's totems (unavailable)."
        .. " ShouldTotemSlotBeSecret exists: " .. tostring(ShouldTotemSlotBeSecret ~= nil)
        .. ", UnitIsFeignDeath exists: " .. tostring(UnitIsFeignDeath ~= nil))
    local keys = {}
    for k in pairs(D.counts) do keys[#keys + 1] = k end
    table.sort(keys)
    local parts = {}
    for _, k in ipairs(keys) do parts[#parts + 1] = k .. "=" .. D.counts[k] end
    add("Counts: " .. (#parts > 0 and table.concat(parts, ", ") or "none yet"))
    local function section(title, list)
        add(title)
        if #list == 0 then add("  none") else for _, l in ipairs(list) do add("  " .. l) end end
    end
    section("Boss/death events:", D.events)
    section("Deaths (4 s recheck):", D.deaths)
    section("My totem slots:", D.totems)
    section("Totem healing lines:", D.totemHeals)
    section("Dispels and who they're credited to:", D.dispels)
    add("Fields in each meter's per-spell entry:")
    for k, v in pairs(D.fields) do add("  " .. k .. ": " .. v) end
    add("Fields in each meter's source entry:")
    for k, v in pairs(D.sources) do add("  " .. k .. ": " .. v) end
    return L
end
