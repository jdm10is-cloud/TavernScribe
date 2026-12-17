-- TavernScribe: the storyteller duos (0.44.20). Durgan and Bolli tell Alliance dungeon runs, Odile and Harlan tell
-- Horde ones. One of the pair tells the tale (Durgan or Odile by default, the other about one tale in four); the
-- partner only cuts in: two replies a tale, three at most, each answering a run fact or the ending.
--
-- The lines are in Data/DuoLines.lua, word for word from the approved line sets. Every gate here reads only the
-- record: names, numbers, wipes, kills and deeds are never invented. The tellers, the tavern and their pasts are.
local ADDON, TS = ...
local Plan = TS.NarrativePlan
if not Plan then return end

local SMALL = { "one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten", "eleven", "twelve" }
local function num(n) n = tonumber(n) or 0; return SMALL[n] or tostring(n) end
local function times(n) return n == 1 and "once" or n == 2 and "twice" or (num(n) .. " times") end
-- 380412 -> "380 thousand", 1240000 -> "1.2 million", 8421 -> "8,421": how a teller would say it
local function big(n)
    n = math.floor(tonumber(n) or 0)
    if n >= 1000000 then return (string.format("%.1f", n / 1000000):gsub("%.0$", "")) .. " million" end
    if n >= 10000 then return math.floor(n / 1000 + 0.5) .. " thousand" end
    local s = tostring(n)
    return (s:reverse():gsub("(%d%d%d)(%d)", "%1,%2"):reverse())
end
local function okName(s) return type(s) == "string" and s ~= "" and not TS.secret(s) end

local function rng(seed)
    local s = seed % 2147483647
    if s <= 0 then s = s + 2147483646 end
    return function(n)
        s = (s * 16807) % 2147483647
        local f = (s - 1) / 2147483646
        if n then return math.floor(f * n) + 1 end
        return f
    end
end

local PARTNER = { Alliance = { Durgan = "Bolli", Bolli = "Durgan" }, Horde = { Odile = "Harlan", Harlan = "Odile" } }
local DEFAULT_LEAD = { Alliance = "Durgan", Horde = "Odile" }
local RACE = { Dwarf = "Dwarf", Gnome = "Gnome", ["Night elf"] = "NightElf", Human = "Human", Skyborne = "Skyborne",
    Forsaken = "Scourge", Tauren = "Tauren", Troll = "Troll", Orc = "Orc" }
-- the opening's world: a middle line from the same world is preferred (the pass for Durgan, the ferry for Odile)
local WORLD = { snow = "pass", rope = "pass", ferry = "ferry", lamp = "ferry", ledger = "ferry" }
local MIDDLE = { "setback", "damage", "heal", "taken", "kicks", "cleanse", "kill" }
local WIPE_GATES = { wipes2 = true, wipes1 = true, bossWipe = true, wipeThenKill = true, bossReset = true }
local KILL_GATES = { kill = true, firstPull = true, attempts = true, oneWipeKill = true, twoKills = true, lastKill = true }

------------------------------------------------------------------------
-- What the record shows
------------------------------------------------------------------------
local function stat(m, k)
    if k == "heal" and TS.HealForOthers then return TS.HealForOthers(m) or 0 end
    return (m and m.stats and tonumber(m.stats[k])) or 0
end

function TS:DuoFacts(plan)
    local run = plan.run
    local F = { run = run, names = plan.names, members = plan.members, total = #plan.names }
    local function guild(n) return plan.guildName and plan.members[n] and plan.members[n].guild == plan.guildName or false end
    F.guild = guild
    local g = 0
    for _, n in ipairs(plan.names) do if guild(n) then g = g + 1 end end
    F.majority = okName(plan.guildName) and g * 2 > F.total and plan.guildName or nil
    local d = plan.canon or run.dungeon
    F.dungeon = okName(d) and d or nil
    F.place = F.dungeon
    -- bosses: a complete record means the encounters announced themselves (start and end)
    F.complete = run.encSeen and true or false
    F.wipes = plan.wipes or 0
    F.kills = {}
    for _, b in ipairs(run.bosses or {}) do if okName(b.name) and b.killed then F.kills[#F.kills + 1] = b end end
    table.sort(F.kills, function(a, b) return (a.t or 0) < (b.t or 0) end)
    F.last = F.kills[#F.kills]
    for _, b in ipairs(run.bosses or {}) do
        if okName(b.name) then
            if (b.wipes or 0) > 0 and (not F.wipeBoss or b.wipes > F.wipeBoss.wipes) then F.wipeBoss = b end
            if (b.resets or 0) > 0 and not F.resetBoss then F.resetBoss = b end
        end
    end
    F.deathsKnown = run.logOK ~= false
    -- leaders: first without a tie, at least 1.25x the next
    local function board(k)
        local list = {}
        for _, n in ipairs(plan.names) do local v = stat(plan.members[n], k); if v > 0 then list[#list + 1] = { n = n, v = v } end end
        table.sort(list, function(a, b) if a.v ~= b.v then return a.v > b.v end return a.n < b.n end)
        local top, second = list[1], list[2]
        list.clear = top and (not second or (top.v > second.v and top.v >= second.v * 1.25)) and top.n or nil
        return list
    end
    F.dmg, F.heal, F.taken, F.kicks, F.dispels = board("dmg"), board("heal"), board("taken"), board("kicks"), board("dispels")
    -- the person a deed line can be about: the clear leader, else the guildmate who did the most of it
    function F.feature(list)
        if list.clear then return list.clear, true end
        for _, e in ipairs(list) do if guild(e.n) then return e.n, false end end
    end
    -- a named player for a count: 3 or more, and a pug only as the clear leader
    function F.counted(list, n) return n and stat(plan.members[n], list.key) >= 3 and (guild(n) or list.clear == n) end
    F.kicks.key, F.dispels.key = "kicks", "dispels"
    return F
end

local function topSpell(m, key)
    local by = m and m.stats and m.stats[key]
    if type(by) ~= "table" then return nil end
    local best, bv, second = nil, 0, 0
    for sn, v in pairs(by) do
        if type(sn) == "string" and not TS.secret(sn) and type(v) == "number" then
            if v > bv then best, second, bv = sn, bv, v elseif v > second then second = v end
        end
    end
    if best and bv > second then return best end
end

-- every gate: nil when the record doesn't support the row, else the fill-ins (and who it names)
local G = {}
G.open = function() return {} end
G.dungeon = function(F) return F.dungeon and {} end
G.place = function(F, gp) return F.place and F.place:find(gp, 1, true) and {} end
G.wipes2 = function(F) return F.complete and F.wipes == 2 and {} end
G.wipes1 = function(F) return F.complete and F.wipes >= 1 and { wipes_text = times(F.wipes) } end
G.bossWipe = function(F) return F.wipeBoss and { boss = F.wipeBoss.name } end
G.bossReset = function(F) return F.resetBoss and { boss = F.resetBoss.name } end
G.noWipes = function(F) return F.complete and F.wipes == 0 and #F.kills > 0 and {} end
-- (0.45.6) no wipe and nobody dead, so nobody had to run back: "Four bosses, and nobody had to run back."
-- Deaths are trusted as the company card trusts them (Nobody Called the Spirit Healer earned), or from the log.
G.noRunBack = function(F)
    if not (F.complete and F.wipes == 0 and #F.kills > 0) then return nil end
    local sure = false
    for _, list in ipairs({ F.run.cards or {}, F.run.recorded or {} }) do
        for _, c in ipairs(list) do if c.c == "deathless" then sure = true end end
    end
    if not sure and F.deathsKnown then
        sure = true
        for _, n in ipairs(F.names) do if stat(F.members[n], "deaths") > 0 then sure = false end end
    end
    return sure and { bosses_word = num(#F.kills) .. (#F.kills == 1 and " boss" or " bosses") } or nil
end
G.wipeThenKill = function(F)
    for _, b in ipairs(F.kills) do if (b.wipes or 0) > 0 then return { boss = b.name } end end
end
G.kill = function(F) return F.last and { boss = F.last.name, killBoss = F.last.name } end
G.lastKill = G.kill
G.firstPull = function(F)
    local b = F.last
    return F.complete and b and (b.wipes or 0) == 0 and (b.resets or 0) == 0 and { boss = b.name, killBoss = b.name }
end
G.attempts = function(F)
    for i = #F.kills, 1, -1 do
        local b = F.kills[i]
        local a = 1 + (b.wipes or 0) + (b.resets or 0)
        if F.complete and a >= 2 then return { boss = b.name, attempt = num(a), killBoss = b.name } end
    end
end
G.oneWipeKill = function(F)
    for i = #F.kills, 1, -1 do
        local b = F.kills[i]
        if F.complete and (b.wipes or 0) == 1 and (b.resets or 0) == 0 then return { boss = b.name, killBoss = b.name } end
    end
end
G.twoKills = function(F)
    local a, b = F.kills[#F.kills - 1], F.kills[#F.kills]
    return a and b and a.t and b.t and a.t < b.t and { boss_a = a.name, boss_b = b.name, killBoss = b.name }
end
G.twoWipesKill = function(F) return F.complete and F.wipes == 2 and F.last and {} end
G.guild = function(F) return F.majority and { guild = F.majority } end
G.guildDungeon = function(F) return F.majority and F.dungeon and { guild = F.majority } end
G.guildKill = function(F) return F.majority and F.last and { guild = F.majority, boss = F.last.name, killBoss = F.last.name } end
G.guildTwoWipesKill = function(F) return F.majority and F.complete and F.wipes == 2 and F.last and { guild = F.majority } end
G.guildBRS = function(F) return F.majority and F.place and F.place:find("Blackrock Spire", 1, true) and { guild = F.majority } end
G.dmgLead = function(F) local n = F.dmg.clear; return n and { player = n, damage = big(stat(F.members[n], "dmg")), who = n } end
G.dmgExceptional = function(F)
    local list = F.dmg
    if #list < 3 then return nil end
    local med = list[math.floor(#list / 2) + 1].v
    local top = list[1]
    if top.v < med * 1.5 or not (F.guild(top.n) or list.clear == top.n) then return nil end
    return { player = top.n, damage = big(top.v), who = top.n }
end
G.dmgSpell = function(F, gp)
    local n, clear = F.feature(F.dmg)
    if n and (F.guild(n) or clear) and topSpell(F.members[n], "dmgBy") == gp then return { player = n, who = n } end
end
G.healLead = function(F) local n = F.heal.clear; return n and { player = n, healing = big(stat(F.members[n], "heal")), who = n } end
G.healSpell = function(F, gp)
    local n, clear = F.feature(F.heal)
    if n and (F.guild(n) or clear) and topSpell(F.members[n], "healBy") == gp then return { player = n, who = n } end
end
G.takenLead = function(F) local n = F.taken.clear; return n and { player = n, damage_taken = big(stat(F.members[n], "taken")), who = n } end
G.takenNoDeath = function(F)
    local t = G.takenLead(F)
    return t and F.deathsKnown and stat(F.members[t.player], "deaths") == 0 and t
end
G.takenDied = function(F)
    local t = G.takenLead(F)
    local d = t and stat(F.members[t.player], "deaths") or 0
    if t and F.deathsKnown and d >= 1 then t.death_count_text = times(d); return t end
end
G.takenPair = function(F)
    local a, b = F.taken[1], F.taken[2]
    if a and b and F.guild(a.n) and F.guild(b.n) and b.v >= a.v * 0.85 then
        return { player_a = a.n, player_b = b.n, taken_a = big(a.v), taken_b = big(b.v), who = a.n }
    end
end
local function spellKicks(F, pattern, exact)
    local best
    for _, n in ipairs(F.names) do
        local by = F.members[n].stats and F.members[n].stats.kickBy
        if type(by) == "table" and F.counted(F.kicks, n) then
            for sn, c in pairs(by) do
                if type(sn) == "string" and not TS.secret(sn) and type(c) == "number" and sn:find(pattern)
                    and (exact and c == exact or not exact and c >= 3) and (not best or c > best.c) then best = { n = n, sn = sn, c = c } end
            end
        end
    end
    return best
end
G.summon = function(F)
    local b = spellKicks(F, "^Summon ")
    return b and { player = b.n, spell = b.sn, count = num(b.c), who = b.n }
end
G.summonBRS = function(F) return F.place and F.place:find("Blackrock Spire", 1, true) and G.summon(F) end
G.kickTwice = function(F)
    local b = spellKicks(F, ".", 2)
    return b and { player = b.n, spell = b.sn, who = b.n }
end
G.kickLead = function(F)
    local n = F.kicks.clear
    return n and stat(F.members[n], "kicks") >= 3 and { player = n, interrupts = num(stat(F.members[n], "kicks")), who = n }
end
local function pair(F, list, key, combined)
    local found = {}
    for _, e in ipairs(list) do if F.guild(e.n) and e.v >= 3 then found[#found + 1] = e end end
    if #found >= 2 then
        return { player_a = found[1].n, player_b = found[2].n, [combined] = num(found[1].v + found[2].v), who = found[1].n }
    end
end
G.kickPair = function(F) return pair(F, F.kicks, "kicks", "combined_interrupts") end
G.cleanseLead = function(F)
    local n = F.dispels.clear
    return n and stat(F.members[n], "dispels") >= 3 and { player = n, dispels = num(stat(F.members[n], "dispels")), who = n }
end
G.cleansePair = function(F) return pair(F, F.dispels, "dispels", "combined_dispels") end
G.cleanse3 = function(F)
    local n = F.feature(F.dispels)
    return n and F.counted(F.dispels, n) and { player = n, dispels = num(stat(F.members[n], "dispels")), who = n }
end
G.race = function(F, gp, who)
    local m = who and F.members[who]
    return m and F.guild(who) and m.race == RACE[gp] and { player = who }
end

------------------------------------------------------------------------
-- Putting a tale together
------------------------------------------------------------------------
local function fill(text, v)
    local out = text:gsub("{([%a_]+)}", function(k)
        local x = v[k]
        if x == nil then return nil end
        if k == "player" or k == "player_a" or k == "player_b" then return TS.first(x) end
        return tostring(x)
    end)
    -- a filled count at the start of a sentence: "Four times..."
    out = out:gsub("^(%l)", string.upper):gsub("([%.!%?] )(%l)", function(a, b) return a .. b:upper() end)
    return out
end
local function words(s)
    local n = 0
    for _ in s:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gmatch("%S+") do n = n + 1 end
    return n
end

-- one tale for this lead: { beats = { { row, v, kind } ... }, ending } or nil when the lead can't tell it
local function build(F, lines, lead, r)
    local used = {}
    local function tagsFree(row, allow)
        for _, t in ipairs(row.tags or {}) do if used[t] and not (allow and allow[t] and t ~= "telling") then return false end end
        return true
    end
    local function take(row) for _, t in ipairs(row.tags or {}) do used[t] = true end end
    local function eligible(slot)
        local out = {}
        for _, row in ipairs(lines.rows) do
            if row.slot == slot and row.sp == lead then
                local fn = G[row.gate]
                local v = fn and fn(F, row.gp)
                if v then v.dungeon = v.dungeon or F.dungeon; out[#out + 1] = { row = row, v = v } end
            end
        end
        return out
    end
    local function choose(list, weight, allow)
        local total, ok = 0, {}
        for _, c in ipairs(list) do
            if tagsFree(c.row, allow) then local w = weight and weight(c) or 1; if w > 0 then ok[#ok + 1] = { c = c, w = w }; total = total + w end end
        end
        if total == 0 then return nil end
        local x = r() * total
        for _, e in ipairs(ok) do x = x - e.w; if x <= 0 then return e.c end end
        return ok[#ok].c
    end
    local specific = function(c) return (c.row.gate == "place" and 3) or (c.row.gate ~= "open" and 2) or 1 end

    -- the opening (a guild majority may open with the guild's own lines) and its thread
    local opens = eligible("open")
    if F.majority and r() < 0.5 then for _, c in ipairs(eligible("gopen")) do opens[#opens + 1] = c end end
    local open = choose(opens, specific)
    if not open then return nil end
    take(open.row)
    local arc, world = open.row.arc, nil
    for _, t in ipairs(open.row.tags or {}) do world = world or WORLD[t] end
    local openTags = {}
    for _, t in ipairs(open.row.tags or {}) do openTags[t] = true end
    local inWorld = function(c, base)
        for _, t in ipairs(c.row.tags or {}) do if world and WORLD[t] == world then return base * 3 end end
        return base
    end

    -- at most one bridge: always when there is one for this place, else half the time
    local beats = { { c = open, kind = "open" } }
    local bridges = eligible("bridge")
    local placeBridge = false
    for _, c in ipairs(bridges) do if c.row.gate == "place" then placeBridge = true end end
    if placeBridge or r() < 0.5 then
        -- (0.45.6) a bridge can rule out an opening it would jar after (B9's roof after the vows opening)
        local b = choose(bridges, function(c)
            if c.row.notAfter and c.row.notAfter[open.row.id] then return 0 end
            return inWorld(c, placeBridge and (c.row.gate == "place" and 1 or 0) or 1)
        end)
        if b then take(b.row); beats[#beats + 1] = { c = b, kind = "bridge" } end
    end

    -- the middle: a setback first, then deeds, the kill last; two to four beats, run facts before atmosphere
    local pools = {}
    for _, slot in ipairs(MIDDLE) do
        local data, open = {}, {}
        for _, c in ipairs(eligible(slot)) do if c.row.gate == "open" then open[#open + 1] = c else data[#data + 1] = c end end
        pools[slot] = { data = data, open = open }
    end
    local picked = {}
    local function pickFrom(slot, which)
        local c = choose(pools[slot][which], function(c) return inWorld(c, 1) end)
        if c then take(c.row); picked[slot] = c end
        return c
    end
    local room = 4
    if #pools.setback.data > 0 and pickFrom("setback", "data") then room = room - 1 end
    local killC = #pools.kill.data > 0 and pickFrom("kill", "data")
    if killC then room = room - 1 end
    local deeds = {}
    for _, slot in ipairs({ "damage", "heal", "taken", "kicks", "cleanse" }) do if #pools[slot].data > 0 then deeds[#deeds + 1] = slot end end
    while room > 0 and #deeds > 0 do
        local slot = table.remove(deeds, r(#deeds))
        if pickFrom(slot, "data") then room = room - 1 end
    end
    local count = 0
    for _ in pairs(picked) do count = count + 1 end
    local spare = {}
    for _, slot in ipairs(MIDDLE) do if not picked[slot] and #pools[slot].open > 0 then spare[#spare + 1] = slot end end
    while count < 2 and #spare > 0 do
        local slot = table.remove(spare, r(#spare))
        if pickFrom(slot, "open") then count = count + 1 end
    end
    if count < 2 then return nil end
    local raceDone = false
    for _, slot in ipairs(MIDDLE) do
        local c = picked[slot]
        if c then
            beats[#beats + 1] = { c = c, kind = "middle", slot = slot }
            -- a race aside after the named guildmate's first factual beat (one a tale, half the time)
            if not raceDone and c.v.who and F.guild(c.v.who) and r() < 0.5 then
                for _, row in ipairs(lines.rows) do
                    if row.slot == "race" and row.sp == lead and not raceDone then
                        local v = G.race(F, row.gp, c.v.who)
                        if v and tagsFree(row) then take(row); raceDone = true; beats[#beats + 1] = { c = { row = row, v = v }, kind = "race" } end
                    end
                end
            end
        end
    end

    -- the ending answers the opening's thread (a shared tag may close what the opening set up); never the same
    -- boss named twice running at the close
    local ends = eligible("close")
    if F.majority and open.row.slot == "gopen" or (F.majority and r() < 0.5) then
        for _, c in ipairs(eligible("gclose")) do ends[#ends + 1] = c end
    end
    local killed = killC and killC.v.killBoss
    local function endWeight(c)
        if killed and c.v.killBoss == killed then return 0 end
        local w = (c.row.arc == arc) and 6 or 1
        for _, t in ipairs(c.row.tags or {}) do if openTags[t] then w = w * 2 end end
        return w
    end
    local ending = choose(ends, endWeight, openTags)
    if not ending then return nil end
    take(ending.row)
    beats[#beats + 1] = { c = ending, kind = "ending" }
    return { beats = beats, used = used, lead = lead, middles = count }
end

-- the partner's replies, by the nine steps of the approved rules
local function reply(F, lines, tale, faction, r)
    local lead = tale.lead
    local partner = PARTNER[faction][lead]
    local bankSide = (lead == DEFAULT_LEAD[faction]) and "a" or "b"
    local used = tale.used
    local function bank(tag)
        if used[tag] then return nil end
        for _, b in ipairs(lines.bank) do if b.tag == tag then return { b[bankSide][2], tag = tag } end end
    end
    local function own(beat)
        local o = beat.c.row.opt
        if o and o[1] == partner then return { o[2], comeback = o[4], tag = nil } end
    end
    local ending = tale.beats[#tale.beats]
    local cues = {}
    for i, b in ipairs(tale.beats) do if b.kind == "middle" and b.c.row.gate ~= "open" then cues[#cues + 1] = i end end
    local replies = {}
    -- 3. the ending's reply, always
    local er = own(ending)
    if not er then
        local text = ending.c.row.text
        local toast = text:find("mug") or text:find("cup") or text:find("[Tt]o ") == 1 or ending.c.row.arc == "Hands"
        er = toast and (bank("cup") or bank("seat")) or (bank("seat") or bank("cup"))
    end
    if er then replies[#tale.beats] = er; if er.tag then used[er.tag] = true end end
    -- 4. one more: a setback or a kill, else any run-data beat with its own reply
    local function middleReply(i)
        local b = tale.beats[i]
        local x = own(b)
        if x then return x end
        if WIPE_GATES[b.c.row.gate] and b.c.row.gate ~= "bossReset" then return bank(faction == "Horde" and "grave" or "floor") end
        if KILL_GATES[b.c.row.gate] then return bank("toast") end
    end
    local second
    for _, pass in ipairs({ "setback", "kill" }) do
        for _, i in ipairs(cues) do
            if not second and tale.beats[i].slot == pass then
                local x = middleReply(i)
                if x then second = i; replies[i] = x; if x.tag then used[x.tag] = true end end
            end
        end
    end
    if not second then
        for _, i in ipairs(cues) do
            local x = not second and own(tale.beats[i])
            if x then second = i; replies[i] = x end
        end
    end
    -- 5. a third only from another beat's own reply
    local third
    for _, i in ipairs(cues) do
        if not third and not replies[i] then
            local x = own(tale.beats[i])
            if x then third = i; replies[i] = x end
        end
    end
    -- 9. the lead keeps at least 75% of the words: drop the third, then the middle one, never the ending's
    local function share()
        local l, p = 0, 0
        for i, b in ipairs(tale.beats) do
            l = l + words(b.c.row.text)
            local x = replies[i]
            if x then p = p + words(x[1]); if x.comeback then l = l + words(x.comeback) end end
        end
        return l / math.max(1, l + p)
    end
    if third and share() < 0.75 then replies[third] = nil; third = nil end
    if second and share() < 0.75 then replies[second] = nil; second = nil end
    return replies, partner, share()
end

local GOLD, GREY = "|cffffd100", "|cffa8a8a8"
local function render(tale, replies, partner, F)
    local paras, cur, curSp = {}, {}, nil
    local function flush() if #cur > 0 then paras[#paras + 1] = GOLD .. curSp .. ":|r " .. table.concat(cur, " "); cur = {} end end
    local function say(sp, text)
        text = text:gsub("(%*[^%*]+%*)", GREY .. "%1|r")
        if sp ~= curSp then flush(); curSp = sp end
        cur[#cur + 1] = text
    end
    for i, b in ipairs(tale.beats) do
        -- (0.45.6) the opening (and its bridge) is a paragraph of its own; the run itself starts a new one
        local prev = tale.beats[i - 1]
        if prev and (prev.kind == "open" or prev.kind == "bridge") and b.kind ~= "bridge" then flush() end
        say(tale.lead, fill(b.c.row.text, b.c.v))
        local x = replies[i]
        if x then
            say(partner, x[1])
            if x.comeback then say(tale.lead, x.comeback) end
        end
    end
    flush()
    return paras
end

-- the whole telling, or nil (a raid, an unknown faction, a run that gives the lead too little to say)
function TS:DuoTale(plan)
    local run, opts = plan.run, plan.opts or {}
    local mode = TS.db.settings.duos or "some"
    if mode == "off" or plan.isRaid or (TS.RaidTaleRaid and TS:RaidTaleRaid(run.dungeon)) then return nil end
    if opts.kind == "alt" and opts.narrator ~= "duo" then return nil end
    -- a tale shared with the company reads the same on every computer: the run alone decides (only someone who
    -- turned the duos off never hears them)
    if opts.shared then mode = "some" end
    if opts.kind ~= "alt" and mode ~= "always" then
        if not opts.shared and (TS.db.settings.narrator or "auto") ~= "auto" then return nil end
        if TS.hash((run.id or "") .. "|duo") % 3 ~= 0 then return nil end
    end
    local faction = plan.faction
    local lines = TS.DUO_LINES and TS.DUO_LINES[faction or ""]
    if not lines then return nil end
    local F = TS:DuoFacts(plan)
    local r = rng(TS.hash((run.id or "") .. "|duo|" .. tostring(opts.salt or "")))
    local lead, other = DEFAULT_LEAD[faction], PARTNER[faction][DEFAULT_LEAD[faction]]
    local tale
    -- the partner leads about one tale in four, when their own lines can carry it
    if r() < 0.25 then tale = build(F, lines, other, r) end
    tale = tale or build(F, lines, lead, r)
    if not tale then return nil end
    local replies, partner, share = reply(F, lines, tale, faction, r)
    local n = 0
    for _ in pairs(replies) do n = n + 1 end
    local ids = {}
    for i, b in ipairs(tale.beats) do ids[#ids + 1] = b.c.row.id .. (replies[i] and "+" or "") end
    return { paras = render(tale, replies, partner, F), lead = tale.lead, partner = partner, faction = faction,
        rows = table.concat(ids, ","), replies = n, share = share }
end

------------------------------------------------------------------------
-- Into the normal telling
------------------------------------------------------------------------
local compose = Plan.Compose
function Plan:Compose()
    local ok, t = pcall(TS.DuoTale, TS, self)
    if ok and t then
        self.composedTitle = "As " .. t.lead .. " Tells It"
        self.narrator = { name = t.lead .. ", with " .. t.partner, voice = "tavern" }
        self.narratorKey = "duo"
        self.composeDiag = { duo = t.faction, lead = t.lead, rows = t.rows, replies = t.replies,
            leadShare = string.format("%d%%", math.floor(t.share * 100 + 0.5)),
            lore = "the tellers, the tavern and their pasts are TavernScribe's own (invented); run facts come from the record" }
        return t.paras
    end
    if not ok and TS.CaptureError then TS.CaptureError("duotale", t) end
    return compose(self)
end

-- /ts duos [always|some|off]: how often the duos tell a dungeon tale (some: about one in three)
local slash = SlashCmdList and SlashCmdList.TAVERNSCRIBE
if slash then
    SlashCmdList.TAVERNSCRIBE = function(msg)
        local m = (msg or ""):lower():gsub("^%s+", ""):gsub("%s+$", "")
        local arg = m:match("^duos?%s*(.*)$")
        if not arg then return slash(msg) end
        if arg == "always" or arg == "some" or arg == "off" then TS.db.settings.duos = arg end
        TS.Print("Storyteller duos: " .. (TS.db.settings.duos or "some") .. ". (/ts duos always, some or off; new tellings only)")
    end
end
