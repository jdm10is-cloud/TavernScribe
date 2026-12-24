-- TavernScribe: following the company through a dungeon, raid or battleground
local ADDON, TS = ...

local INSTANCE_TYPES = { party = true, raid = true } -- battlegrounds are kept apart, in Roads.lua
local LULL_SECONDS = 15          -- out of combat this long ends a chain pull
local OUTSIDE_GRACE = 120        -- seconds outside, alive, before a run is considered over (corpse runs!)
local MIN_RUN_SECONDS = 180      -- shorter visits without a boss kill are not tales

------------------------------------------------------------------------
-- Starting and ending runs
------------------------------------------------------------------------
local function newStats()
    return { dmg = 0, heal = 0, taken = 0, deaths = 0, kicks = 0, kills = 0, consum = 0, cc = 0,
        fall = 0, lava = 0, rolls = 0, won = 0, best = 0, loot = 0, bestStreak = 0 }
end

function TS:AddMember(unit)
    local info = self:UnitInfo(unit)
    if not info then return nil end
    local run = self.run
    local m = run.members[info.name]
    if not m then
        m = info
        m.startLevel = info.level
        m.stats = newStats()
        m.joined = TS.now()
        local p = self:Player(info.name)
        if info.name == self.me then m.spec = self:MySpec(); m.specTrees = self.MySpecTrees and self:MySpecTrees() or nil; m.addon = self.version
        elseif p and p.spec then m.spec = p.spec; m.specTrees = p.specTrees end
        run.members[info.name] = m
    end
    -- (0.41) back after being away: the absence is kept, so nothing done while away is credited to them
    if m.left then
        m.away = m.away or {}
        m.away[#m.away + 1] = { m.left, TS.now() }
    end
    m.left = nil
    m.level = info.level
    m.guild = info.guild or m.guild           -- never forget a guild we already saw
    m.faction = info.faction or m.faction
    if UnitGUID then
        local g = UnitGUID(unit)
        if g and not TS.secret(g) then run.guids[g] = info.name; if g:find("^Player") then m.guid = g end end -- (0.44.6) kept: who took part
        local pet = unit == "player" and "pet" or unit:gsub("^(%a+)(%d+)$", "%1pet%2")
        local pg = UnitGUID(pet)
        if pg and not TS.secret(pg) then run.guids[pg] = info.name end
    end
    return m
end

function TS:StartRun()
    local name, itype, difficulty, _, _, _, _, mapId = GetInstanceInfo()
    if TS.secret(name) then return end
    local hour, minute = 12, 0
    if GetGameTime then hour, minute = GetGameTime() end
    self.run = {
        dungeon = name, itype = itype, difficulty = difficulty, mapId = mapId,
        zone = self.lastZone, start = TS.now(), hour = hour, minute = minute,
        members = {}, guids = {}, bosses = {}, wipes = 0, loot = {}, dings = {},
        chain = 0, bestChain = 0, bestPull = nil, streakWho = nil, streakN = 0,
        ids = { [self.me .. ":" .. TS.now()] = true }, addonUsers = { [self.me] = self.version },
        logOK = false,
    }
    self.run.id = next(self.run.ids)
    -- (0.45.8) the recording player's faction, for retells told by a rival voice
    local fac = UnitFactionGroup and UnitFactionGroup("player")
    if (fac == "Horde" or fac == "Alliance") and not TS.secret(fac) then self.run.faction = fac end
    for _, unit in ipairs(self:GroupUnits()) do self:AddMember(unit) end
    self:StartGear()
    self:Fire("RUN_STARTED", self.run)
    self:SendRunHello()
    TS.Debug("run started:", name)
end

function TS:CheckInstance()
    local inInstance, itype = IsInInstance()
    if inInstance and INSTANCE_TYPES[itype] then
        local name = GetInstanceInfo()
        if self.run and self.run.dungeon ~= name then self:EndRun("new instance") end
        self.outsideSince = nil
        -- (0.41) a paused expedition: resume it, ask, or let it finish (see Continuity)
        if not self.run and self.paused then
            if self.paused.dungeon == name then
                if self:ConsiderResume() then return end
            else
                self:FinishPaused("a different dungeon")
            end
        end
        if not self.run and not self.resumeAsking then self:StartRun() end
    else
        local z = GetRealZoneText and GetRealZoneText()
        if z and z ~= "" and not TS.secret(z) then self.lastZone = z end
        if self.run and not self.outsideSince then self.outsideSince = TS.now() end
    end
end
TS:RegisterEvent("PLAYER_ENTERING_WORLD", function(self) C_Timer.After(1, function() TS:CheckInstance() end) end)
TS:RegisterEvent("ZONE_CHANGED_NEW_AREA", function(self) C_Timer.After(1, function() TS:CheckInstance() end) end)

TS:RegisterEvent("GROUP_ROSTER_UPDATE", function(self)
    local run = self.run
    if not run then return end
    local present = {}
    for _, unit in ipairs(self:GroupUnits()) do
        local m = self:AddMember(unit)
        if m then present[m.name] = true end
    end
    for name, m in pairs(run.members) do
        if not present[name] and not m.left then m.left = TS.now() end
    end
    -- left the group entirely while inside: the tale pauses (0.41; ends at once if the dungeon was finished)
    if not IsInGroup() and run.members[self.me] then
        local others = 0
        for n, m in pairs(run.members) do if n ~= self.me and not m.left then others = others + 1 end end
        if others == 0 and self:RunMemberCount() > 1 then TS.Debounce("groupEnd", 3, function() TS:PauseRun("group ended") end) end
    end
end)
-- a paused expedition waiting for its company to gather: look again as people join
TS:RegisterEvent("GROUP_ROSTER_UPDATE", function(self)
    if not self.run and self.paused and self.resumeWaitSince then self:ConsiderResume() end
end)

function TS:RunMemberCount()
    local n = 0
    for _ in pairs(self.run and self.run.members or {}) do n = n + 1 end
    return n
end

-- Keep the run across a /reload or a disconnect
TS:RegisterEvent("PLAYER_LOGOUT", function(self)
    if self.run then
        self.run.guids = {}
        self.db.current = self.run
    else
        self.db.current = nil
    end
    self.db.paused = self.paused
end)
TS:On("READY", function(self)
    local cur = self.db.current
    self.db.current = nil
    self.paused = self.db.paused
    self.db.paused = nil
    if self.paused then self:WatchPaused() end
    if cur and TS.now() - (cur.lastActive or cur.start) < 1800 then
        self.run = cur
        self.run.guids = {}
        TS.Debug("resumed run:", cur.dungeon)
    elseif cur then
        -- (0.41) a run left open longer than that is no longer thrown away: it pauses (or finishes, if done)
        self.run = cur
        self.run.guids = {}
        self:PauseRun("away", cur.lastActive or cur.stop or cur.start)
    end
end)

------------------------------------------------------------------------
-- Ticker: fights, lulls, corpse runs, deaths without a combat log
------------------------------------------------------------------------
local function groupInCombat()
    for _, unit in ipairs(TS:GroupUnits()) do
        if UnitAffectingCombat(unit) then return true end
    end
    return false
end

local function someoneDrinking()
    if not (AuraUtil and AuraUtil.FindAuraByName) then return false end
    for _, unit in ipairs(TS:GroupUnits()) do
        if AuraUtil.FindAuraByName("Drink", unit, "HELPFUL") or AuraUtil.FindAuraByName("Food", unit, "HELPFUL") then return true end
    end
    return false
end

function TS:EndFight()
    local run = self.run
    local f = run.fight
    run.fight = nil
    if not f or f.total == 0 then return end
    local who, best = nil, 0
    for name, n in pairs(f.kills) do if n > best then who, best = name, n end end
    if not run.bestPull or f.total > run.bestPull.n then
        run.bestPull = { n = f.total, who = who, deaths = f.deaths }
    end
end

function TS:EndChain()
    local run = self.run
    if run.chain > run.bestChain then
        run.bestChain = run.chain
        -- (0.39) how the longest push went: its fights, and how long it lasted
        run.bestChainFights = run.chainFights
        if run.chainStart and GetTime then run.bestChainSecs = math.floor(GetTime() - run.chainStart) end
        -- (0.40) who fought through it, and the bosses that fell inside it
        local who = {}
        for name in pairs(run.chainWho or {}) do who[#who + 1] = name end
        table.sort(who)
        run.bestChainWho = #who > 0 and who or nil
        local bosses = {}
        local t0 = run.chainStartWall
        for _, b in ipairs(run.bosses or {}) do if t0 and b.killed and b.t and b.t >= t0 then bosses[#bosses + 1] = b.name end end
        run.bestChainBosses = #bosses > 0 and bosses or nil
    end
    run.chainWho, run.chainStartWall = nil, nil
    run.chainFights, run.chainStart = 0, nil
    run.chain = 0
end

function TS:Tick()
    local run = self.run
    if not run then return end
    run.lastActive = TS.now()
    if self.outsideSince then
        if UnitIsDeadOrGhost("player") then self.outsideSince = TS.now(); return end -- running back as a ghost
        if TS.now() - self.outsideSince > OUTSIDE_GRACE then
            self.outsideSince = nil
            return self:PauseRun("left")
        end
        return
    end
    local fighting = groupInCombat()
    if fighting then
        if not run.fight then run.fight = { kills = {}, total = 0, deaths = 0 } end
        run.calmSince = nil
        -- (0.40) the chain's company: whoever was fighting while it lasted
        run.chainStartWall = run.chainStartWall or TS.now()
        run.chainWho = run.chainWho or {}
        for _, unit in ipairs(self:GroupUnits()) do
            local name = TS.UnitFull(unit)
            if name and run.members[name] and UnitAffectingCombat and UnitAffectingCombat(unit) then run.chainWho[name] = true end
        end
    else
        if run.fight then self:EndFight() end
        run.calmSince = run.calmSince or GetTime()
        if run.chain == 0 then run.chainWho, run.chainStartWall = nil, nil end
        if run.chain > 0 and (GetTime() - run.calmSince >= LULL_SECONDS or someoneDrinking()) then self:EndChain() end
    end
    -- deaths, when there's no combat log to tell us
    if not run.logOK then
        run.deadNow = run.deadNow or {}
        for _, unit in ipairs(self:GroupUnits()) do
            local name = TS.UnitFull(unit)
            local m = name and run.members[name]
            if m then
                local dead = TS.ReallyDead(unit)
                if dead and not run.deadNow[name] then m.stats.deaths = m.stats.deaths + 1; if run.fight then run.fight.deaths = run.fight.deaths + 1 end; self:NoteDeath(run, name) end
                run.deadNow[name] = dead or nil
            end
        end
    end
end
C_Timer.After(5, function()
    if C_Timer.NewTicker then C_Timer.NewTicker(1, function() TS.Safe("tick", TS.Tick, TS) end) end
end)

------------------------------------------------------------------------
-- Bosses and wipes
------------------------------------------------------------------------
-- (0.44.16) dead or a ghost, and not a hunter's Feign Death (which reads as dead to UnitIsDeadOrGhost on party members)
function TS.ReallyDead(unit)
    if not (UnitIsDeadOrGhost and UnitIsDeadOrGhost(unit)) then return false end
    if UnitIsFeignDeath then
        local ok, fd = pcall(UnitIsFeignDeath, unit)
        if ok and fd and not TS.secret(fd) then return false end
    end
    return true
end
-- (0.44.16) a failed boss encounter is a wipe only when the company really fell: at least half of it dead (Feign
-- Death not counted) when it ended, or killed during it. Anything else (a pull and reset, Feign Death, Vanish,
-- running out) is an attempt: b.resets, never b.wipes or run.wipes.
function TS:EncounterWiped(run, name)
    local units = self:GroupUnits() or {}
    local size, dead, seen = 0, 0, {}
    for _, unit in ipairs(units) do
        local who = TS.UnitFull(unit)
        if who and run.members[who] then
            size = size + 1
            if TS.ReallyDead(unit) then dead = dead + 1; seen[who] = true end
        end
    end
    for _, d in ipairs(run.deathLog or {}) do
        if d.enc == name and (d.t or 0) >= (run.encStartT or 0) and not seen[d.who] and run.members[d.who] then
            seen[d.who] = true
            dead = dead + 1
        end
    end
    if size == 0 then size = 1 end
    return dead > 0 and dead * 2 >= size
end
local function bossEntry(run, name)
    for _, b in ipairs(run.bosses) do if b.name == name then return b end end
    local b = { name = name, wipes = 0 }
    table.insert(run.bosses, b)
    return b
end
-- (0.40) where each death happened: during a boss encounter (named), in other fighting, or unknown (out of
-- combat, or a dungeon whose bosses never announce their encounters, where boss and trash can't be told apart)
TS:RegisterEvent("ENCOUNTER_START", function(self, id, name)
    local run = self.run
    if not run or TS.secret(name) then return end
    run.encNow, run.encSeen, run.encStartT = name, true, TS.now()
    -- (0.45.19) every start of each encounter (a few per boss), so a tale can tell what happened in its opening seconds
    run.encStarts = run.encStarts or {}
    local list = run.encStarts[name] or {}
    run.encStarts[name] = list
    if #list < 10 then list[#list + 1] = run.encStartT end
end)
-- (0.45.19) the different people who died in the first secs (default 15) of an encounter, and the latest second one
-- of them fell. nil: it can't be told (no start time on record, or no deaths logged for it)
function TS.OpeningDeaths(run, enc, secs)
    if not run or not enc then return nil end
    secs = secs or 15
    local starts = run.encStarts and run.encStarts[enc]
    if not starts or #starts == 0 then
        -- a run saved before 0.45.19: its last encounter start, when that raid has only this one encounter
        local only = run.bosses and #run.bosses == 1 and run.bosses[1].name == enc
        starts = (only and run.encStartT) and { run.encStartT } or nil
    end
    local any = false
    for _, d in ipairs(run.deathLog or {}) do if d.enc == enc then any = true end end
    if not starts or not any then return nil end
    local seen, n, last = {}, 0, 0
    for _, d in ipairs(run.deathLog or {}) do
        if d.enc == enc and d.who and d.t and not seen[d.who] then
            for _, s in ipairs(starts) do
                local dt = d.t - s
                if dt >= 0 and dt <= secs then
                    seen[d.who] = true; n = n + 1; if dt > last then last = dt end
                    break
                end
            end
        end
    end
    return n, last
end
function TS:NoteDeath(run, who)
    if not who then return end
    run.deathLog = run.deathLog or {}
    if #run.deathLog >= 60 then return end
    local kind, enc = "unknown", nil
    if run.encNow then kind, enc = "boss", run.encNow
    elseif run.fight and run.encSeen then kind = "trash" end
    table.insert(run.deathLog, { who = who, t = TS.now(), kind = kind, enc = enc })
end
TS:RegisterEvent("ENCOUNTER_END", function(self, id, name, difficulty, size, success)
    local run = self.run
    if run then run.encNow = nil end
    if not run or TS.secret(name) then return end
    local b = bossEntry(run, name)
    -- (0.45.19) every encounter end, in order, for the fight export (at most 40 a run)
    run.encLog = run.encLog or {}
    if #run.encLog < 40 then
        run.encLog[#run.encLog + 1] = { name = name, outcome = (success == 1 or success == true) and "kill" or "wipe", t = TS.now() }
    end
    if success == 1 or success == true then
        b.killed, b.t = true, TS.now()
    elseif self:EncounterWiped(run, name) then
        b.wipes = b.wipes + 1
        run.wipes = run.wipes + 1
    else
        b.resets = (b.resets or 0) + 1
    end
end)
TS:RegisterEvent("BOSS_KILL", function(self, id, name)
    local run = self.run
    if not run or TS.secret(name) then return end
    local b = bossEntry(run, name)
    if not b.killed then b.killed, b.t = true, TS.now() end
end)

------------------------------------------------------------------------
-- The combat log (only when the game shares it with addons)
------------------------------------------------------------------------
local CONSUMABLE = { "Potion", "Restore Mana", "First Aid", "Healthstone", "Elixir", "Flask", "Mana Gem", "Food", "Drink" }
local function isConsumable(spell)
    if not spell then return false end
    for _, w in ipairs(CONSUMABLE) do if spell:find(w, 1, true) then return true end end
    return false
end

local function memberByGUID(run, guid) return guid and run.guids[guid] end

function TS:OnCombatLog(...)
    local run = self.run
    if not run then return end
    local _, sub, _, srcGUID, srcName, srcFlags, _, dstGUID, dstName, dstFlags = ...
    if TS.secret(sub) or TS.secret(srcGUID) then return end
    run.logOK = true
    local src = memberByGUID(run, srcGUID)
    local dst = memberByGUID(run, dstGUID)
    local sm = src and run.members[src]
    local dm = dst and run.members[dst]

    if sub == "SWING_DAMAGE" then
        local amount = select(12, ...)
        if sm and amount then sm.stats.dmg = sm.stats.dmg + amount; run.hit = run.hit or {}; run.hit[dstGUID] = true end
        if dm and amount then dm.stats.taken = dm.stats.taken + amount end
    elseif sub == "SPELL_DAMAGE" or sub == "RANGE_DAMAGE" or sub == "SPELL_PERIODIC_DAMAGE" or sub == "DAMAGE_SHIELD" then
        local amount = select(15, ...)
        if sm and amount then sm.stats.dmg = sm.stats.dmg + amount; run.hit = run.hit or {}; run.hit[dstGUID] = true end
        if dm and amount then dm.stats.taken = dm.stats.taken + amount end
    elseif sub == "SPELL_HEAL" or sub == "SPELL_PERIODIC_HEAL" then
        local amount, over = select(15, ...)
        if sm and amount then sm.stats.heal = sm.stats.heal + math.max(0, amount - (over or 0)) end
    elseif sub == "SPELL_INTERRUPT" then
        if sm then sm.stats.kicks = sm.stats.kicks + 1 end
    elseif sub == "ENVIRONMENTAL_DAMAGE" then
        local env = select(12, ...)
        if dm then dm.lastEnv, dm.lastEnvAt = env, GetTime() end
    elseif sub == "SPELL_AURA_BROKEN_SPELL" or sub == "SPELL_AURA_BROKEN" then
        if sm then sm.stats.cc = sm.stats.cc + 1 end
    elseif sub == "SPELL_CAST_SUCCESS" or sub == "SPELL_AURA_APPLIED" then
        local spell = select(13, ...)
        if sm and src == dst and isConsumable(spell) then
            if sub == "SPELL_CAST_SUCCESS" or spell == "Food" or spell == "Drink" then sm.stats.consum = sm.stats.consum + 1 end
        end
    elseif sub == "SPELL_SUMMON" then
        -- (0.44.8) a member's totem: remember whose it is, so what it removes can be credited to its shaman
        local spell = select(13, ...)
        if sm and dstGUID and not TS.secret(dstGUID) and type(spell) == "string" and spell:find("Totem", 1, true) then
            run.totemOwner = run.totemOwner or {}
            run.totemOwner[dstGUID] = src
        end
    elseif sub == "SPELL_DISPEL" then
        -- (0.44.8) a cleansing totem's removal (Poison/Disease Cleansing Totem): the source is the totem, not the shaman,
        -- so Blizzard's meter leaves it out. Only a totem whose summoning we saw is credited; nothing is guessed.
        local owner = not sm and run.totemOwner and run.totemOwner[srcGUID]
        local om = owner and run.members[owner]
        local removed = select(16, ...)
        if om and dm and not TS.secret(removed) then
            local key = type(removed) == "string" and removed or "?"
            om.stats.totemCleanseBy = om.stats.totemCleanseBy or {}
            om.stats.totemCleanseBy[key] = (om.stats.totemCleanseBy[key] or 0) + 1
        end
    elseif sub == "PARTY_KILL" then
        if sm and not dm then
            sm.stats.kills = sm.stats.kills + 1
            if run.streakWho == src then run.streakN = run.streakN + 1 else run.streakWho, run.streakN = src, 1 end
            if run.streakN > sm.stats.bestStreak then sm.stats.bestStreak = run.streakN end
            if run.fight then run.fight.kills[src] = (run.fight.kills[src] or 0) + 1 end
        end
    elseif sub == "UNIT_DIED" then
        if dm then
            dm.stats.deaths = dm.stats.deaths + 1
            if run.fight then run.fight.deaths = run.fight.deaths + 1 end
            self:NoteDeath(run, dm.name or dstName and TS.full(dstName))
            if dm.lastEnvAt and GetTime() - dm.lastEnvAt < 3 then
                if dm.lastEnv == "FALLING" or dm.lastEnv == "Falling" then dm.stats.fall = dm.stats.fall + 1
                elseif dm.lastEnv == "LAVA" or dm.lastEnv == "Lava" then dm.stats.lava = dm.stats.lava + 1 end
            end
        elseif run.hit and run.hit[dstGUID] then
            run.hit[dstGUID] = nil
            run.chain = run.chain + 1
            if run.fight then run.fight.total = run.fight.total + 1 end
        end
    end
end

-- The combat log is NOT registered: on this client (Midnight-era) registering
-- COMBAT_LOG_EVENT_UNFILTERED is reserved for Blizzard's own UI and makes the game
-- block the addon. OnCombatLog stays for a future client that allows it.
TS.logRegistered = false

------------------------------------------------------------------------
-- Loot and rolls, from the loot chat
------------------------------------------------------------------------
local function pattern(fmt)
    if not fmt then return nil end
    fmt = fmt:gsub("%%%d%$", "%%")                       -- "%1$s" -> "%s"
    fmt = fmt:gsub("%%s", "\1"):gsub("%%d", "\2")      -- placeholders out of the way
    fmt = fmt:gsub("([%(%)%.%+%-%*%?%[%]%^%$%%])", "%%%1") -- escape everything else
    fmt = fmt:gsub("\1", "(.+)"):gsub("\2", "(%%d+)")
    return "^" .. fmt .. "$"
end
local PAT = {}
local function pats()
    if PAT.ready then return PAT end
    PAT.self = pattern(LOOT_ITEM_SELF or "You receive loot: %s.")
    PAT.selfMulti = pattern(LOOT_ITEM_SELF_MULTIPLE or "You receive loot: %sx%d.")
    PAT.other = pattern(LOOT_ITEM or "%s receives loot: %s.")
    PAT.otherMulti = pattern(LOOT_ITEM_MULTIPLE or "%s receives loot: %sx%d.")
    PAT.need = pattern(LOOT_ROLL_ROLLED_NEED or "Need Roll - %d for %s by %s")
    PAT.greed = pattern(LOOT_ROLL_ROLLED_GREED or "Greed Roll - %d for %s by %s")
    PAT.won = pattern(LOOT_ROLL_WON or "%s won: %s")
    PAT.youWon = pattern(LOOT_ROLL_YOU_WON or "You won: %s")
    PAT.pushed = pattern(LOOT_ITEM_PUSHED_SELF or "You receive item: %s.")
    PAT.ready = true
    return PAT
end

local function quality(link)
    local hex = link and link:match("|c(%x%x%x%x%x%x%x%x)")
    if not hex then return 1 end
    hex = hex:lower()
    if hex == "ffff8000" then return 5 elseif hex == "ffa335ee" then return 4 elseif hex == "ff0070dd" then return 3
    elseif hex == "ff1eff00" then return 2 end
    return 1
end

function TS:OnLootText(text)
    local run = self.run
    if not run or type(text) ~= "string" or TS.secret(text) then return end
    local p = pats()
    local who, link
    link = text:match(p.selfMulti) or text:match(p.self) or text:match(p.pushed)
    if link then who = self.me else who, link = text:match(p.otherMulti) ; if not who then who, link = text:match(p.other) end end
    if who and link then
        who = TS.full(who)
        local m = run.members[who]
        if m then self:NoteGearGot(run, m, link) end
        if m and quality(link) >= 2 then
            m.stats.loot = m.stats.loot + 1
            if quality(link) >= 3 and #run.loot < 12 then table.insert(run.loot, { who = who, link = link, roll = run.rolls and run.rolls[link] and run.rolls[link][who] }) end
        end
        return
    end
    local roll, item, roller = text:match(p.need)
    if not roll then roll, item, roller = text:match(p.greed) end
    if roll then
        roller = TS.full(roller)
        local m = run.members[roller]
        if m then
            m.stats.rolls = m.stats.rolls + 1
            run.rolls = run.rolls or {}
            run.rolls[item] = run.rolls[item] or {}
            run.rolls[item][roller] = tonumber(roll)
        end
        return
    end
    local winner, witem = text:match(p.won)
    if not winner then witem = text:match(p.youWon); if witem then winner = self.me end end
    if winner and witem then
        winner = TS.full(winner)
        local m = run.members[winner]
        if m then
            m.stats.won = m.stats.won + 1
            local r = run.rolls and run.rolls[witem] and run.rolls[witem][winner]
            if r and r > m.stats.best then m.stats.best = r end
        end
    end
end
TS:RegisterEvent("CHAT_MSG_LOOT", function(self, text) self:OnLootText(text) end)

------------------------------------------------------------------------
-- Dings, new gear, durability (my own; guildmates' come over the addon channel)
------------------------------------------------------------------------
TS:RegisterEvent("PLAYER_LEVEL_UP", function(self, level)
    local run = self.run
    if not run then return end
    table.insert(run.dings, { who = self.me, level = level })
    local m = run.members[self.me]
    if m then m.level = level end
end)
TS:RegisterEvent("UNIT_LEVEL", function(self, unit)
    local run = self.run
    if not run or not unit or unit == "player" then return end
    local name = TS.UnitFull(unit)
    local m = name and run.members[name]
    local lvl = UnitLevel(unit)
    if m and lvl and m.level and lvl > m.level then
        table.insert(run.dings, { who = name, level = lvl })
        m.level = lvl
    end
end)

local function durability()
    if not GetInventoryItemDurability then return 0, 0 end
    local cur, max = 0, 0
    for slot = 1, 19 do
        local c, m = GetInventoryItemDurability(slot)
        if c and m then cur, max = cur + c, max + m end
    end
    return cur, max
end
------------------------------------------------------------------------
-- Repair costs: what your gear would cost to repair right now, in copper.
-- The game answers this anywhere (it's what the character sheet shows), not just at a vendor.
------------------------------------------------------------------------
local scanTip
function TS:RepairCost()
    local total, known = 0, false
    for slot = 1, 19 do
        local cost
        if C_TooltipInfo and C_TooltipInfo.GetInventoryItem then
            local ok, data = pcall(C_TooltipInfo.GetInventoryItem, "player", slot)
            if ok and type(data) == "table" and not TS.secret(data) and type(data.repairCost) == "number" then cost = data.repairCost end
        end
        if cost == nil and CreateFrame then
            if not scanTip then
                local ok, tip = pcall(CreateFrame, "GameTooltip", "TavernScribeScanTip", nil, "GameTooltipTemplate")
                scanTip = ok and tip or false
            end
            if scanTip then
                scanTip:SetOwner(WorldFrame or UIParent, "ANCHOR_NONE")
                local ok, hasItem, _, c = pcall(scanTip.SetInventoryItem, scanTip, "player", slot)
                if ok and hasItem and type(c) == "number" and not TS.secret(c) then cost = c end
                scanTip:Hide()
            end
        end
        if cost then total = total + cost; known = true end
    end
    return known and total or nil
end

-- Repairing mid-run (a repair bot, a vendor in the dungeon) shouldn't erase the bill
TS:RegisterEvent("UPDATE_INVENTORY_DURABILITY", function(self)
    local run = self.run
    if not run or run.cost0 == nil then return end
    local now = self:RepairCost()
    if not now then return end
    if run.costLast and now < run.costLast then run.costRepaired = (run.costRepaired or 0) + (run.costLast - now) end
    run.costLast = now
end)

-- Copper as "4g 12s 50c"
function TS.Money(copper)
    copper = math.floor(copper or 0)
    local g, s, c = math.floor(copper / 10000), math.floor(copper / 100) % 100, copper % 100
    local parts = {}
    if g > 0 then parts[#parts + 1] = g .. "g" end
    if s > 0 then parts[#parts + 1] = s .. "s" end
    if c > 0 or #parts == 0 then parts[#parts + 1] = c .. "c" end
    return table.concat(parts, " ")
end
-- ...and in words, for the tales ("4 gold, 18 silver and 17 copper")
function TS.MoneyWords(copper)
    copper = math.floor(copper or 0)
    local g, s, c = math.floor(copper / 10000), math.floor(copper / 100) % 100, copper % 100
    local parts = {}
    if g > 0 then parts[#parts + 1] = g .. " gold" end
    if s > 0 then parts[#parts + 1] = s .. " silver" end
    if c > 0 or #parts == 0 then parts[#parts + 1] = c .. " copper" end
    if #parts == 1 then return parts[1] end
    return table.concat(parts, ", ", 1, #parts - 1) .. " and " .. parts[#parts]
end
-- "Repair bill: 4g 18s 17c" -> "4 gold, 18 silver and 17 copper"
function TS.MoneyTextWords(text)
    local g = tonumber(text:match("(%d+)g")) or 0
    local s = tonumber(text:match("(%d+)s%f[%A]")) or 0
    local c = tonumber(text:match("(%d+)c%f[%A]")) or 0
    if g + s + c == 0 then return text end
    return TS.MoneyWords(g * 10000 + s * 100 + c)
end
-- ...and in coin colors, for the cards
local COIN = { g = "|cffffd700", s = "|cffc7c7cf", c = "|cffeda55f" }
function TS.ColorMoney(text)
    return (text:gsub("(%d+)([gsc])%f[%A]", function(n, u) return COIN[u] .. n .. u .. "|r" end))
end

-- Set the repair line on a run's repair card, everywhere that card is kept
function TS:SetRepairStat(run, text)
    for _, c in ipairs(run.cards or {}) do if c.c == "repair" then c.st = text end end
    for _, p in pairs(self.db.players) do
        for _, c in ipairs(p.cards or {}) do if c.c == "repair" and c.r == run.id then c.st = text end end
    end
end

-- No repair cost from the gear itself? Then the next repair vendor tells us (if nothing else happened since)
TS:RegisterEvent("MERCHANT_SHOW", function(self)
    if not CanMerchantRepair or not CanMerchantRepair() or not GetRepairAllCost then return end
    -- (0.41) a paused tale's bill: readable here only if the gear hasn't worn since it left the dungeon
    local p = self.paused
    if p and not p.pauseVendorCost and p.pauseDur and durability() == p.pauseDur then
        local cost = GetRepairAllCost()
        if not TS.secret(cost) and type(cost) == "number" and cost > 0 then p.pauseVendorCost = cost end
        return
    end
    -- my most recent tale; only if it's the one still waiting for its bill, and not too long ago
    local latest
    for _, r in pairs(self.db.runs) do
        if r.members and r.members[self.me] and (not latest or (r.stop or 0) > (latest.stop or 0)) then latest = r end
    end
    local m = latest and latest.members[self.me]
    if not m or not m.stats.repairPending then return end
    m.stats.repairPending = nil
    if TS.now() - (latest.stop or 0) > 6 * 3600 then m.stats.repairUnisolated = true return end
    local cost = GetRepairAllCost()
    if TS.secret(cost) or type(cost) ~= "number" or cost <= 0 then return end
    -- (0.40) the vendor's bill is this run's only if the gear went in unworn and hasn't worn since it came out;
    -- otherwise it would carry damage from before or after the expedition, so it isn't credited to it
    local cur = durability()
    if not (m.stats.durStartFull and m.stats.durEnd and cur == m.stats.durEnd) then m.stats.repairUnisolated = true return end
    m.stats.repairCopper = cost
    self:SetRepairStat(latest, "Repair bill: " .. TS.Money(cost))
    TS:Fire("TALES_CHANGED")
end)

-- Older versions wrote "100 durability lost" (raw durability points, meaningless to a player)
TS:On("READY", function(self)
    local fixed = "Armor held together with hope"
    local function fix(c) if c.c == "repair" and type(c.st) == "string" and c.st:find("durability lost") then c.st = fixed end end
    for _, run in pairs(self.db.runs) do for _, c in ipairs(run.cards or {}) do fix(c) end end
    for _, p in pairs(self.db.players) do for _, c in ipairs(p.cards or {}) do fix(c) end end
end)

function TS:StartGear()
    local run = self.run
    run.gear = {}
    for slot = 1, 19 do
        local id = GetInventoryItemID and GetInventoryItemID("player", slot)
        if id then run.gear[id] = true end
    end
    run.dur0, run.durMax = durability()
    run.cost0 = self:RepairCost()
    run.costLast, run.costRepaired = run.cost0, 0
end
-- (0.40) New Threads counts equipment obtained during the run (looted, won, or handed over), never gear swapped
-- in from the bags. Putting a new piece on is noted separately: obtained is not the same as worn.
local GEAR_SLOT = { INVTYPE_HEAD = "Head", INVTYPE_NECK = "Neck", INVTYPE_SHOULDER = "Shoulder", INVTYPE_BODY = "Shirt",
    INVTYPE_CHEST = "Chest", INVTYPE_ROBE = "Chest", INVTYPE_WAIST = "Waist", INVTYPE_LEGS = "Legs", INVTYPE_FEET = "Feet",
    INVTYPE_WRIST = "Wrist", INVTYPE_HAND = "Hands", INVTYPE_FINGER = "Finger", INVTYPE_TRINKET = "Trinket",
    INVTYPE_CLOAK = "Back", INVTYPE_WEAPON = "One-hand", INVTYPE_SHIELD = "Off hand", INVTYPE_2HWEAPON = "Two-hand",
    INVTYPE_WEAPONMAINHAND = "Main hand", INVTYPE_WEAPONOFFHAND = "Off hand", INVTYPE_HOLDABLE = "Off hand",
    INVTYPE_RANGED = "Ranged", INVTYPE_RANGEDRIGHT = "Ranged", INVTYPE_THROWN = "Thrown", INVTYPE_RELIC = "Relic",
    INVTYPE_TABARD = "Tabard" }
TS.GEAR_SLOT = GEAR_SLOT
function TS:NoteGearGot(run, m, link)
    if type(link) ~= "string" then return end
    local q = quality(link)
    if q < 2 then return end
    local id, equipLoc
    if C_Item and C_Item.GetItemInfoInstant then
        local ok, a, _, _, d = pcall(C_Item.GetItemInfoInstant, link)
        if ok then id, equipLoc = a, d end
    elseif GetItemInfoInstant then
        local ok, a, _, _, d = pcall(GetItemInfoInstant, link)
        if ok then id, equipLoc = a, d end
    end
    local slot = equipLoc and GEAR_SLOT[equipLoc]
    if not slot then return end
    m.stats.gearGot = m.stats.gearGot or {}
    -- (0.41) one acquisition, one count: the same item reported twice within a few seconds (a roll win and the loot
    -- message that follows it) is the same event. Every piece counts, even past the 24 the back can list.
    local now = GetTime and GetTime() or 0
    m.gearSeenAt = m.gearSeenAt or {}
    local k = tostring(id or link)
    if m.gearSeenAt[k] and now - m.gearSeenAt[k] < 5 then return end
    m.gearSeenAt[k] = now
    m.stats.newGear = (m.stats.newGear or #m.stats.gearGot) + 1
    if #m.stats.gearGot >= 24 then m.stats.gearMore = (m.stats.gearMore or 0) + 1; return end
    table.insert(m.stats.gearGot, { id = id, name = link:match("%[(.-)%]") or "?", q = q, slot = slot })
end
TS:RegisterEvent("PLAYER_EQUIPMENT_CHANGED", function(self, slot)
    local run = self.run
    if not run then return end
    local id = GetInventoryItemID and GetInventoryItemID("player", slot)
    local m = run.members[self.me]
    if not (id and m and m.stats.gearGot) then return end
    for _, g in ipairs(m.stats.gearGot) do
        if g.id == id and not g.worn then
            g.worn = true
            m.stats.gearWorn = (m.stats.gearWorn or 0) + 1
            return
        end
    end
end)
function TS:MyEndStats()
    local run = self.run
    local m = run.members[self.me]
    if not m then return end
    local cur, max = durability()
    -- (0.41) a paused tale ends as the gear was when it left the dungeon, not as it is now
    if run.pauseDur then cur = run.pauseDur end
    max = run.durMax or max
    if not max or max <= 0 then return end
    -- percent of all your gear's durability that was lost (one death costs about 10%)
    m.stats.durLoss = math.floor(math.max(0, ((run.dur0 or cur) - cur) / max * 100) + 0.5)
    -- (0.40) for a bill settled later: the gear as it left the dungeon, and whether it went in unworn
    m.stats.durEnd = cur
    m.stats.durStartFull = (run.dur0 and run.durMax and run.dur0 >= run.durMax) or nil
    -- the repair bill for this run: what it costs now, minus what it cost going in, plus anything repaired on the way
    local costNow = self:RepairCost()
    if run.pauseDur then costNow = run.pauseCost end
    if costNow and run.cost0 then
        local bill = costNow - run.cost0 + (run.costRepaired or 0)
        if bill > 0 then m.stats.repairCopper = bill end
    elseif m.stats.durLoss > 0 and run.pauseVendorCost and m.stats.durStartFull and not run.durMixed then
        m.stats.repairCopper = run.pauseVendorCost  -- paid at a vendor while the tale was paused, nothing worn since
    elseif m.stats.durLoss > 0 and run.durMixed then
        m.stats.repairUnisolated = true -- repairs while away mixed other wear into any later bill
    elseif m.stats.durLoss > 0 then
        m.stats.repairPending = true -- fill it in at the next repair vendor
    end
end

------------------------------------------------------------------------
-- Ending a run: tidy up, decide what kind of tale it is, hand it on
------------------------------------------------------------------------
function TS:IsGuildRun(run)
    local myGuild = self:MyGuild()
    if not myGuild then return false end
    self:RefreshGuildRoster()
    local total, guild = 0, 0
    for name, m in pairs(run.members) do
        if not m.guild and self:IsGuildmate(name) then m.guild = myGuild end
        total = total + 1
        if m.guild == myGuild then guild = guild + 1 end
    end
    if total < 3 then return false end
    if run.itype == "raid" then return guild * 2 >= total end
    return guild >= 3
end

function TS:EndRun(reason)
    local run = self.run
    if not run then
        if reason == "manual" then TS.Print("No adventure in progress.") end
        return
    end
    self.run = nil
    self.outsideSince = nil
    if run.fight then
        self.run = run; self:EndFight(); self.run = nil
    end
    if run.chain > run.bestChain then run.bestChain = run.chain end
    run.chain = 0
    run.stop = TS.now()
    self.run = run; self:MyEndStats(); self.run = nil
    local kills = 0
    for _, b in ipairs(run.bosses) do if b.killed then kills = kills + 1 end end
    run.kills = kills
    if kills == 0 and (run.stop - run.start) < MIN_RUN_SECONDS and reason ~= "manual" then
        TS.Debug("too short for a tale:", run.dungeon)
        return
    end
    run.guildName = self:MyGuild()
    run.kind = self:IsGuildRun(run) and "guild" or "personal"
    run.author = self.me
    run.guids, run.hit, run.fight, run.deadNow, run.gear, run.rolls = nil, nil, nil, nil, nil, nil
    run.calmSince, run.lastActive, run.dur0, run.durMax = nil, nil, nil, nil
    run.cost0, run.costLast, run.costRepaired = nil, nil, nil
    for _, m in pairs(run.members) do m.lastEnv, m.lastEnvAt, m.gearSeenAt = nil, nil, nil end
    -- one id for everyone in the group: the smallest one proposed
    local best
    for id in pairs(run.ids or {}) do if not best or id < best then best = id end end
    run.id = best or run.id
    run.ids = nil
    self:FinishRun(run)
end

------------------------------------------------------------------------
-- (0.41) Expedition continuity. Leaving an unfinished dungeon (the group ending, or stepping outside for more than
-- two minutes) pauses its tale instead of ending it. Coming back resumes it automatically within 30 minutes when the
-- evidence agrees: the same dungeon, and companions from before (two of them, or one with the damage meter still
-- counting from where it left off). Mixed evidence, or a return after 30 minutes, asks: Resume Expedition, or Begin
-- Another Tale. (0.43.1) From 30 minutes to two hours it always asks; a pause finishes after two hours, when another
-- dungeon begins, from the "A Tale Yet Untold" popup, or with /ts end. Companions leaving never finishes it.
-- Nothing is merged after the fact: existing saved tales are never joined together.
------------------------------------------------------------------------
local PAUSE_AUTO, PAUSE_MAX, ALONE_WAIT = 1800, 7200, 90
TS.PAUSE_AUTO, TS.PAUSE_MAX = PAUSE_AUTO, PAUSE_MAX

function TS:PauseRun(reason, at)
    local run = self.run
    if not run then return end
    -- nothing left to come back to: the dungeon was finished
    if self:RunFinished(run) == true then return self:EndRun(reason) end
    if self.paused and self.paused ~= run then self:FinishPaused("another pause") end
    if run.fight then self:EndFight() end
    if run.chain > run.bestChain then run.bestChain = run.chain end
    run.chain = 0
    if self.MeterPause then self:MeterPause(run) end
    run.pauseDur = durability()
    run.pauseCost = self:RepairCost()
    local now = at or TS.now()
    for _, m in pairs(run.members) do if not m.left then m.left = now end end
    run.pausedAt, run.pauseReason = now, reason
    self.paused = run
    self.run = nil
    self.outsideSince = nil
    TS.Print("The tale of " .. tostring(run.dungeon) .. " is paused; come back within 30 minutes to carry it on, or within two hours and you'll be asked (/ts end tells it now).")
    self:WatchPaused()
    -- (0.43.1) A Tale Yet Untold: how does it end? (asked, never in combat; /ts pause pauses without asking)
    -- (0.43.6) not while the grace window is open: the company may be walking back in
    -- (0.44.25) right away: leaving the group pauses at once, staying in it pauses after two minutes outside
    if reason ~= "manual" and self.AskTaleUntold then
        C_Timer.After(2, function() if TS.paused == run and not TS.run and not TS.resumeAsking then TS:AskTaleUntold() end end)
    end
end

function TS:WatchPaused()
    if self.pauseTicker or not C_Timer or not C_Timer.NewTicker then return end
    self.pauseTicker = C_Timer.NewTicker(30, function()
        local p = self.paused
        if not p then if self.pauseTicker then self.pauseTicker:Cancel() end; self.pauseTicker = nil; return end
        if self.resumeAsking or self.run then return end
        local elapsed = TS.now() - (p.pausedAt or 0)
        -- (0.43.1) only time ends a pause: two hours. Companions leaving never ends it (the 0.41 "the company has
        -- gone" finish after 30 minutes is gone)
        if elapsed > PAUSE_MAX then return self:FinishPaused("paused too long") end
    end)
end

function TS:FinishPaused(reason)
    local run = self.paused
    if not run then return end
    self.paused, self.resumeWaitSince, self.resumeAsking = nil, nil, nil
    run.pausedAt, run.pauseReason = nil, nil
    local cur, outside = self.run, self.outsideSince
    self.run = run
    self:EndRun(reason)
    self.run, self.outsideSince = cur, outside
    run.pauseDur, run.pauseCost, run.pauseVendorCost = nil, nil, nil
end

function TS:ResumeRun()
    local run = self.paused
    if not run then return end
    self.paused, self.resumeWaitSince, self.resumeAsking = nil, nil, nil
    run.pauses = run.pauses or {}
    run.pauses[#run.pauses + 1] = { run.pausedAt, TS.now() }
    run.pausedAt, run.pauseReason = nil, nil
    self.untoldPending = nil
    if StaticPopup_Hide then StaticPopup_Hide("TAVERNSCRIBE_UNTOLD") end
    if self.MeterResume then self:MeterResume(run) end
    -- wear or repairs while away aren't this tale's: carry on counting from the gear as it is now
    local cur = durability()
    if run.pauseDur and cur and cur ~= run.pauseDur then
        run.dur0 = (run.dur0 or run.pauseDur) - run.pauseDur + cur
        local c = self:RepairCost()
        if c and run.pauseCost then run.costRepaired = (run.costRepaired or 0) + (run.pauseCost - c)
        else run.durMixed = true end
    end
    run.pauseDur, run.pauseCost, run.pauseVendorCost = nil, nil, nil
    run.guids = {}
    self.run = run
    for _, unit in ipairs(self:GroupUnits()) do self:AddMember(unit) end
    self:Fire("RUN_RESUMED", run)
    TS.Print("The tale of " .. tostring(run.dungeon) .. " continues.")
end

-- who from before is here now, and how many others are with me
function TS:ResumeEvidence(p)
    local now = TS.now()
    local present, overlap = 0, 0
    for _, unit in ipairs(self:GroupUnits()) do
        local info = self:UnitInfo(unit)
        if info and info.name ~= self.me then
            present = present + 1
            if p.members[info.name] then overlap = overlap + 1 end
        end
    end
    return {
        elapsed = now - (p.pausedAt or now),
        present = present, overlap = overlap,
        meter = self.MeterContinuous and self:MeterContinuous(p) or false,
    }
end

-- Decide what to do with the paused expedition now that I'm back in its dungeon. Returns true while it's being
-- resumed, asked about or waited for (no new tale starts meanwhile).
function TS:ConsiderResume()
    local p = self.paused
    if not p or self.run or self.resumeAsking then return self.resumeAsking or false end
    local e = self:ResumeEvidence(p)
    if e.elapsed > PAUSE_MAX then self:FinishPaused("paused too long"); return false end
    if e.elapsed <= PAUSE_AUTO then
        -- (0.43.6) same dungeon, back within the grace, and at least one companion from before (or nobody
        -- here yet): carry on without asking. Only a wholly different company asks.
        if e.overlap >= 1 or e.meter then self:ResumeRun(); return true end
        if e.present == 0 then
            -- alone so far: give the company a moment to gather
            self.resumeWaitSince = self.resumeWaitSince or TS.now()
            if TS.now() - self.resumeWaitSince < ALONE_WAIT then
                C_Timer.After(ALONE_WAIT, function() if self.paused == p and not self.run then self:ConsiderResume() end end)
                return true
            end
            -- (0.43.6) still alone after the wait: the company is slow to load, not gone. Carry on.
            self:ResumeRun(); return true
        end
        self:AskResume(p, e); return true
    end
    -- (0.43.1) from 30 minutes to two hours: always ask first (a different company is not a reason to end it)
    self:AskResume(p, e)
    return true
end

function TS:AskResume(p, e)
    self.resumeAsking = true
    self.resumeWaitSince = nil
    local minutes = math.max(1, math.floor((e.elapsed or 0) / 60 + 0.5))
    local default = (e.elapsed or 0) <= PAUSE_AUTO
    local function answer(resume)
        if not self.resumeAsking or self.paused ~= p then return end
        self.resumeAsking = nil
        if resume then self:ResumeRun() else self:FinishPaused("another tale begun"); self:CheckInstance() end
    end
    self.resumeAnswer = answer
    if StaticPopupDialogs then
        StaticPopupDialogs.TAVERNSCRIBE_RESUME = {
            text = "Is this the same expedition through %s? You left %d minutes ago.",
            button1 = "Resume Expedition", button2 = "Begin Another Tale",
            OnAccept = function() answer(true) end, -- (0.43.6) a timed-out or displaced popup is not a "no": WoW calls OnCancel for those too, which used to seal the tale
            OnCancel = function(_, reason) if reason == "timeout" or reason == "override" then answer(default) else answer(false) end end,
            timeout = 60, whileDead = true, hideOnEscape = true, preferredIndex = 3,
        }
        if StaticPopup_Show then StaticPopup_Show("TAVERNSCRIBE_RESUME", tostring(p.dungeon), minutes) end
    end
    -- no answer within a minute (or a fight starts): the likelier choice
    C_Timer.After(61, function() answer(default) end)
end
TS:RegisterEvent("PLAYER_REGEN_DISABLED", function(self)
    if self.resumeAsking and self.resumeAnswer and self.paused then
        self.resumeAnswer((TS.now() - (self.paused.pausedAt or 0)) <= PAUSE_AUTO)
        if StaticPopup_Hide then StaticPopup_Hide("TAVERNSCRIBE_RESUME") end
    end
end)

function TS:PrintStatus()
    local run = self.run
    if self.RoadStatus then TS.Print(self:RoadStatus()) end
    if not run and self.paused then
        return TS.Print(string.format("Paused: %s, left %d minutes ago (/ts resume to carry on, /ts end to finish it).",
            tostring(self.paused.dungeon), math.floor((TS.now() - (self.paused.pausedAt or TS.now())) / 60)))
    end
    if not run then return TS.Print("Not in an adventure right now.") end
    local n = self:RunMemberCount()
    TS.Print(string.format("%s, %d in the company, %d bosses, %d wipes, combat log %s, best chain %d.",
        run.dungeon, n, #run.bosses, run.wipes, run.logOK and "on" or (run.meterOK and ("off, damage meter " .. (run.meterFights or 0) .. " fights") or "not seen"), math.max(run.bestChain, run.chain)))
end
