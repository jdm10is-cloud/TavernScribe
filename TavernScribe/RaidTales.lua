-- TavernScribe: the raid tellings (0.44.18). Barrow Deeps, Hyjal Summit and Onyxia's Lair each have four scenes from
-- the Tavern Works story bank, each with its own narrator. The scene is chosen by what the record shows (a clean
-- clear, a kill after wipes, a wipe, a raid that stopped short), by faction (the Stormwind clerk and the Hyjal scout
-- tell Alliance raids, the grunt and the old orc tell Horde raids, the rest tell either), and never the same scene
-- twice running for the same raid on this computer.
--
-- Every narrator, every line of dialogue and every in-world document here is invented for TavernScribe. History
-- (Prestor's court, the old war on Hyjal, the Watchers) is only ever a narrator's memory, never a claim about this
-- run. What the run itself supplies comes only from the record: the headcount, boss kills and wipes, deaths, who
-- took the most blows, who healed the most, who struck the hardest, who left early, the zone the raid came in from,
-- and the loot. Nothing else is said about a real player.
local ADDON, TS = ...
local Plan = TS.NarrativePlan
if not Plan then return end

local SMALL = { "one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten", "eleven", "twelve" }
local function num(n) n = tonumber(n) or 0; return SMALL[n] or tostring(n) end
local function cap(s) return (s:gsub("^%l", string.upper)) end
local function times(n) return n == 1 and "once" or n == 2 and "twice" or (num(n) .. " times") end
local function first(n) return n and TS.first(n) or nil end

------------------------------------------------------------------------
-- Which raid
------------------------------------------------------------------------
local RAIDS = {
    { key = "barrow", match = "barrow deeps", name = "Barrow Deeps", entrances = { "Mount Hyjal", "Winterspring", "Blackmaw Hold" } },
    { key = "hyjal", match = "hyjal", name = "Hyjal Summit" },
    { key = "onyxia", match = "onyxia", name = "Onyxia's Lair" },
}
function TS:RaidTaleRaid(name)
    if type(name) ~= "string" or TS.secret(name) then return nil end
    local n = name:lower()
    for _, r in ipairs(RAIDS) do if n:find(r.match, 1, true) then return r end end
end

------------------------------------------------------------------------
-- What the record shows
------------------------------------------------------------------------
local function stat(m, k)
    if k == "heal" and TS.HealForOthers then return TS.HealForOthers(m) or 0 end
    return (m and m.stats and tonumber(m.stats[k])) or 0
end

local function factionOf(plan)
    local lm = plan.members[plan.lead or ""] or {}
    local f = lm.faction
    if (not f or TS.secret(f)) and UnitFactionGroup then f = UnitFactionGroup("player") end
    if TS.secret(f) then f = nil end
    if f == "Alliance" or f == "Horde" then return f end
    return nil -- unknown: only the neutral narrators may tell it
end

function TS:RaidTaleFacts(plan, raid)
    local run = plan.run
    local f = { raid = raid, count = plan.count or #plan.names, kills = plan.kills or 0, wipes = plan.wipes or 0,
        deaths = plan.deaths or 0, killed = plan.killed or {}, faction = factionOf(plan), visits = plan.visits or 1,
        minutes = math.max(1, math.floor((plan.duration or 0) / 60 + 0.5)), left = #(plan.leftNames or {}), run = run }
    -- people, by what the meter recorded
    local function top(k, filter)
        local best, bv = nil, 0
        for _, n in ipairs(plan.names) do
            local m = plan.members[n]
            if not filter or filter(m) then
                local v = stat(m, k)
                if v > bv then best, bv = n, v end
            end
        end
        return best
    end
    f.tank = top("taken", function(m) return stat(m, "deaths") == 0 end)
    f.healer = top("heal")
    f.striker = top("dmg", function(m) return true end)
    if f.striker == f.tank or f.striker == f.healer then
        local s2 = top("dmg", function(m) return m ~= plan.members[f.tank or ""] and m ~= plan.members[f.healer or ""] end)
        f.striker = s2 or f.striker
    end
    f.tankM, f.healerM, f.strikerM = plan.members[f.tank or ""], plan.members[f.healer or ""], plan.members[f.striker or ""]
    -- bosses: the first encounter, the one that cost the most, the last one still standing
    local bosses = {}
    for _, b in ipairs(run.bosses or {}) do if b.name and not TS.secret(b.name) then bosses[#bosses + 1] = b end end
    f.firstBoss = bosses[1]
    local worst
    for _, b in ipairs(bosses) do if (b.wipes or 0) > 0 and (not worst or b.wipes > worst.wipes) then worst = b end end
    f.wipeBoss = worst
    f.lastKilled = f.killed[#f.killed]
    local last = bosses[#bosses]
    f.endedOnWipe = last and not last.killed and (last.wipes or 0) > 0 or false
    f.standing = f.endedOnWipe and last or nil
    -- the zone the raid came in from (a Barrow Deeps entrance, when it is one)
    if raid.entrances and run.zone and not TS.secret(run.zone) then
        for _, e in ipairs(raid.entrances) do if run.zone:find(e, 1, true) then f.entrance = e end end
        -- the last time: the newest earlier run of this raid with an entrance on record
        local prev
        for _, o in pairs(TS.db.runs or {}) do
            if o ~= run and TS:RaidTaleRaid(o.dungeon) == raid and o.zone and (o.stop or 0) < (run.start or 0)
                and (not prev or (o.stop or 0) > (prev.stop or 0)) then prev = o end
        end
        if prev then for _, e in ipairs(raid.entrances) do if prev.zone:find(e, 1, true) then f.lastEntrance = e end end end
    end
    -- loot: who carried Onyxia's head out
    for _, l in ipairs(run.loot or {}) do
        if type(l.link) == "string" and l.link:find("Head of Onyxia", 1, true) and plan.members[l.who or ""] then f.headBy = l.who end
    end
    -- outcome
    f.defeat = run.conclusion == "defeat"
    if f.defeat then f.outcome = (f.kills == 0) and "wipe" or "partial"
    elseif f.kills == 0 then f.outcome = (f.wipes > 0) and "wipe" or nil
    elseif plan.finished == false or f.endedOnWipe then f.outcome = "partial"
    elseif f.wipes > 0 then f.outcome = "recovered"
    else f.outcome = "clean" end
    return f
end

-- an observed thing someone did, said plainly
local function deed(f, who)
    if not who then return nil end
    if who == f.healer then return "kept the rest of us standing" end
    if who == f.tank then return "took more of the blows than anyone and never went down" end
    if who == f.striker then return "struck harder than anyone in there" end
end
local function hero(f) return f.healer or f.tank or f.striker end
local function className(m)
    local c = m and TS.PHRASES.classNames and TS.PHRASES.classNames[m.class or ""]
    return c and c:lower() or nil
end

------------------------------------------------------------------------
-- The twelve scenes
------------------------------------------------------------------------
local Q = function(s) return "\"" .. s .. "\"" end
local S = {}
TS.RAID_SCENES = S

-- B1 ------------------------------------------------------------------
S.B1 = { raid = "barrow", faction = nil, title = "The Duty Warden's Incident Report",
    narrator = "Ilyssa Nightvigil, the duty warden", voice = "historian" }
function S.B1.write(f, rn)
    local p = {}
    p[#p + 1] = Q("Entry logged." .. (f.entrance and (" " .. f.entrance .. ".") or "") .. " Party of " .. num(f.count)
        .. ". Lanterns: insufficient. They are always insufficient.")
    if f.wipeBoss then
        p[#p + 1] = Q("Incident at " .. f.wipeBoss.name .. ". The party was turned back " .. times(f.wipeBoss.wipes) .. ". "
            .. (f.wipeBoss.killed and "It returned. The incident is closed." or "It is not closed."))
    elseif f.deaths > 0 then
        p[#p + 1] = Q("Casualties on the descent: " .. num(f.deaths) .. ". All returned to the line. I have checked the figure twice.")
    else
        p[#p + 1] = Q("Casualties: none. I have checked the figure twice. I will check it again.")
    end
    if f.tank then p[#p + 1] = Q(first(f.tank) .. " stood at the front and took more of the deep's anger than anyone. " .. first(f.tank) .. " did not fall. Noted.") end
    if f.healer and f.healer ~= f.tank then p[#p + 1] = Q(first(f.healer) .. " kept the others standing. Also noted.") end
    local who = first(f.tank or f.healer)
    if f.outcome == "wipe" then
        p[#p + 1] = Q("Party withdrew" .. (f.wipeBoss and (" at " .. f.wipeBoss.name) or "") .. ". " .. cap(num(f.count))
            .. " accounted for. Status of the cell: unchanged. Incident ongoing. I will keep the lamp lit.")
    elseif f.outcome == "partial" then
        p[#p + 1] = Q("Depth reached: " .. (f.lastKilled or "the first gate") .. ". Below that line the page is blank. I have left it blank on purpose.")
    elseif who then
        p[#p + 1] = Q("Recommendation one: the Wardens should consider recruiting " .. who .. ". Recommendation two: no one is to show " .. who .. " recommendation one.")
    else
        p[#p + 1] = Q("Recommendations: none. I find I have nothing to correct. That has not happened before.")
    end
    return p
end

-- B2 ------------------------------------------------------------------
S.B2 = { raid = "barrow", faction = nil, title = "The Digger's Correction",
    narrator = "Brannoc Deepdelve, a hired digger", voice = "veteran" }
function S.B2.write(f, rn)
    local p = {}
    p[#p + 1] = "Official: " .. Q("Containment held. " .. cap(num(f.count)) .. " entered. No losses of note.")
    if f.deaths > 0 then
        p[#p + 1] = "Brannoc: " .. Q("'No losses of note.' We went down " .. times(f.deaths) .. " between us, lass"
            .. (f.wipeBoss and (", an' " .. f.wipeBoss.name .. " sent the lot of us back " .. times(f.wipeBoss.wipes)) or "") .. "."
            .. (f.healer and (" " .. first(f.healer) .. " was patchin' folk up faster than I could dig 'em out.") or ""))
    else
        p[#p + 1] = "Brannoc: " .. Q("Well. That one's true. Don't get used to it.")
    end
    p[#p + 1] = "Official: " .. Q("Party withdrew in good order.")
    p[#p + 1] = "Brannoc: " .. Q((f.tank and (first(f.tank) .. " withdrew in good order. ") or "")
        .. "The rest of us ran, an' I'll not be ashamed of it.")
    if f.outcome == "recovered" or (f.outcome == "partial" and f.wipeBoss and f.wipeBoss.killed) then
        local b = f.wipeBoss
        p[#p + 1] = "Official: " .. Q("Target neutralized on subsequent attempt.")
        p[#p + 1] = "Brannoc: " .. Q("'Subsequent attempt.' Aye." .. (b and (" Attempt number " .. num(b.wipes + 1) .. ", at " .. b.name .. ".") or "")
            .. " Write that down.")
        p[#p + 1] = "Brannoc: " .. Q("Give it here. I'll sign it meself.") .. " The signature is illegible."
    else
        p[#p + 1] = "Official: " .. Q("Operation concluded.")
        p[#p + 1] = "Brannoc: " .. Q("Concluded, my beard. Nothin's finished down there." .. (f.standing and (" " .. f.standing.name .. " is still standin'.") or ""))
            .. " He tears the page out. " .. Q("I'm keepin' this one for next time.")
    end
    return p
end

-- B3 ------------------------------------------------------------------
S.B3 = { raid = "barrow", faction = nil, title = "Roll Call at the Gate",
    narrator = "an old Warden at the gate", voice = "historian" }
function S.B3.write(f, rn, plan)
    local p = {}
    local lines, shown = {}, 0
    local gone = {}
    for _, n in ipairs(plan.leftNames or {}) do gone[n] = true end
    for _, n in ipairs(plan.names) do
        if shown >= 10 then break end
        local m = plan.members[n]
        local note
        if gone[n] then note = "Not present. Left before the end. Marked, not blamed."
        elseif n == f.tank then note = "Present. Took the most blows. Still standing."
        elseif n == f.healer then note = "Present. Kept the others standing."
        elseif n == f.striker then note = "Present. Struck the hardest."
        elseif stat(m, "deaths") > 0 then note = "Present. Fell " .. times(stat(m, "deaths")) .. ". Answered anyway."
        else note = "Present." end
        for _, l in ipairs(plan.run.loot or {}) do
            if l.who == n and type(l.link) == "string" and not gone[n] then note = note .. " Carried out " .. l.link .. "." break end
        end
        lines[#lines + 1] = first(n) .. ". " .. note
        shown = shown + 1
    end
    p[#p + 1] = Q(table.concat(lines, " "))
    local rest = #plan.names - shown
    if rest > 0 then p[#p + 1] = Q("And " .. num(rest) .. " more. I read every name. You need not hear them all.") end
    local answered = f.count - f.left
    if answered == f.count then
        p[#p + 1] = Q(cap(num(f.count)) .. " names. " .. cap(num(answered)) .. " answers.") .. " She closes the book, then opens it again. "
            .. Q("Then tell me whose footsteps followed you to the gate.")
    else
        p[#p + 1] = Q(cap(num(f.count)) .. " went in. " .. cap(num(answered)) .. " answered at the gate.") .. " She closes the book, then opens it again. "
            .. Q("And still I counted one set of footsteps more.")
    end
    return p, { footsteps = true }
end

-- B4 ------------------------------------------------------------------
S.B4 = { raid = "barrow", faction = nil, title = "A Letter from a Cell",
    narrator = "a prisoner who does not sign", voice = "mystic" }
function S.B4.write(f, rn)
    local p = {}
    if f.entrance and f.lastEntrance and f.entrance ~= f.lastEntrance then
        p[#p + 1] = Q("You came through " .. f.entrance .. " this time. Last time it was " .. f.lastEntrance .. ". I prefer this. The air you bring is different.")
    elseif f.entrance then
        p[#p + 1] = Q("You came through " .. f.entrance .. " again. I know the air from there by now.")
    else
        p[#p + 1] = Q("You came down again. I could tell by the air you brought.")
    end
    local who = f.striker or f.tank or f.healer
    if who then
        local m = (who == f.striker and f.strikerM) or (who == f.tank and f.tankM) or f.healerM
        local c = className(m)
        p[#p + 1] = Q("Your " .. (c and (c .. ", ") or "") .. first(who) .. ", the one who " .. deed(f, who)
            .. ". Please tell them I watched the whole thing. I have so little else to watch.")
    end
    if f.outcome == "wipe" then
        p[#p + 1] = Q("You left in a hurry. You left " .. times(math.max(1, f.wipes)) .. ", by my count. I count everything.")
    elseif f.outcome == "partial" then
        p[#p + 1] = Q("You stopped before the deepest door. Sensible. I would have.")
    elseif f.lastKilled then
        p[#p + 1] = Q("The corridor past " .. f.lastKilled .. " is so quiet now. Thank you for the quiet.")
    end
    if rn.footsteps then
        p[#p + 1] = Q("Someone walked behind you on the way out again. You were kind not to turn around. Twice now.")
        return p, { footsteps = false }
    end
    p[#p + 1] = Q("Someone walked behind you on the way out. You were kind not to turn around.")
    return p, { footsteps = true }
end

-- H1 ------------------------------------------------------------------
S.H1 = { raid = "hyjal", faction = "Alliance", title = "The Scout's Confession",
    narrator = "Tavi Ashbranch, a Sentinel scout", voice = "folklore" }
function S.H1.write(f, rn)
    local p = {}
    p[#p + 1] = Q("At the fork, I told the raid which way. I said it like I knew.")
    p[#p + 1] = Q("My mother held a line on this mountain when the sky burned. She told me that on Hyjal you always know the way. The tree tells you.")
    p[#p + 1] = Q("I looked at Nordrassil for a long time. It didn't tell me anything.")
    local good = (f.outcome == "clean")
    if good then
        p[#p + 1] = Q(cap(num(f.count)) .. " of us went my way. " .. cap(num(f.kills)) .. (f.kills == 1 and " fell" or " fell") .. " in front of us, and nobody turned back.")
        p[#p + 1] = Q((rn.taviPromise and "I said I'd go first. I did. " or "") .. "The mountain didn't tell me. The raid trusted me anyway. That's the part I can't stop thinking about.")
        return p, { taviPromise = false }
    end
    if f.outcome == "partial" and not f.defeat and f.kills > 0 then
        p[#p + 1] = Q(cap(num(f.kills)) .. " fell on the path I picked. We aren't at the top yet. Ask me how far we are and I can point to it now.")
        p[#p + 1] = Q("I'm going first next time. I've already asked.")
        return p, { taviPromise = true }
    end
    local b = f.wipeBoss or f.standing
    p[#p + 1] = Q((b and ("We hit " .. b.name .. ", and it turned us back " .. times(math.max(1, b.wipes or 1)) .. ". ") or "We didn't get as far as I promised. ")
        .. "Nobody blamed me, which was worse.")
    p[#p + 1] = Q("I'm going first next week. I've already asked.")
    return p, { taviPromise = true }
end

-- H2 ------------------------------------------------------------------
S.H2 = { raid = "hyjal", faction = "Horde", title = "The Old Soldier's Toast",
    narrator = "Garrek Stonefist, an old orc soldier", voice = "veteran" }
function S.H2.write(f, rn)
    local p = {}
    local saviour = f.healer or f.tank
    if f.outcome == "partial" and not f.defeat and f.kills > 0 then
        p[#p + 1] = Q("Sit. You've earned the good stool.")
        p[#p + 1] = Q("I've fought up this mountain before. Nobody takes it in one breath. " .. cap(num(f.kills)) .. " down is ground you hold.")
        p[#p + 1] = Q("To " .. (saviour and (first(saviour) .. ", who kept us on our feet") or "the ones who held") .. ". Higher next time. Lok'tar.")
    elseif f.outcome == "wipe" or f.outcome == "partial" then
        p[#p + 1] = Q("No trophy tonight. Sit down anyway.")
        local b = f.standing or f.wipeBoss
        p[#p + 1] = Q("I've lost on this mountain before. The ones who came back learned something."
            .. (b and (" Tonight we learned what " .. b.name .. " does to a raid that isn't ready, " .. times(math.max(1, b.wipes or 1)) .. " over.") or ""))
        p[#p + 1] = Q("To " .. (saviour and (first(saviour) .. ", who kept us getting up") or "everyone who got back up") .. ". Next week, we're ready sooner. Lok'tar.")
    elseif f.outcome == "recovered" then
        p[#p + 1] = Q("Last time I climbed this mountain, the sky was green and we were losing.")
        local b = f.wipeBoss
        p[#p + 1] = Q("Tonight the sky was fine, and we were still losing" .. (b and (", " .. times(b.wipes) .. " at " .. b.name) or "")
            .. (saviour and (", until " .. first(saviour) .. " " .. deed(f, saviour)) or ", until we weren't") .. ".")
        p[#p + 1] = Q("So drink. To " .. (saviour and first(saviour) or "the ones who held") .. ". Lok'tar. And don't ask me which battle I mean.")
    else
        p[#p + 1] = Q("Last time I climbed this mountain, the sky was green and we were losing.")
        p[#p + 1] = Q("Tonight, nobody lost. " .. cap(num(f.kills)) .. " down, not one of them twice. I don't trust it.")
        p[#p + 1] = Q("Drink anyway. " .. (saviour and ("To " .. first(saviour) .. ". ") or "") .. "Lok'tar. And don't ask me which battle I mean.")
    end
    return p
end

-- H3 ------------------------------------------------------------------
S.H3 = { raid = "hyjal", faction = nil, title = "Two Witnesses, One Map",
    narrator = "Fenwyn Mossmantle and Pibbles Cogsprocket", voice = "bard" }
function S.H3.write(f, rn)
    local p = {}
    p[#p + 1] = "Fenwyn: " .. Q("Beneath the ruins, the roots remember the fire.")
    p[#p + 1] = "Pibbles: " .. Q("Beneath the ruins it was " .. num(f.minutes) .. " minutes all told"
        .. (f.deaths > 0 and (", and " .. num(f.deaths) .. (f.deaths == 1 and " fall" or " falls")) or ", and not one fall") .. ". I counted.")
    p[#p + 1] = "Fenwyn: " .. Q("The path above was a pilgrim's path. Slow and sacred.")
    if f.wipeBoss then
        p[#p + 1] = "Pibbles: " .. Q("It was slow because " .. f.wipeBoss.name .. " sent us back " .. times(f.wipeBoss.wipes) .. ".")
    else
        p[#p + 1] = "Pibbles: " .. Q(cap(num(f.count)) .. " of us. " .. cap(num(f.kills)) .. (f.kills == 1 and " boss" or " bosses") .. ". That's not slow, that's arithmetic.")
    end
    p[#p + 1] = "Fenwyn: " .. Q("And at the end...")
    local h = hero(f)
    if f.outcome == "clean" or f.outcome == "recovered" then
        p[#p + 1] = "Pibbles: " .. Q("..." .. (h and (first(h) .. " " .. deed(f, h)) or ("we finished at " .. (f.lastKilled or "the top"))) .. ".")
            .. " A pause. " .. Q("Fine. Write it your way. That part was sacred.")
    else
        p[#p + 1] = "Pibbles: " .. Q("..." .. (f.lastKilled and ("we stopped after " .. f.lastKilled) or ("we never got past " .. ((f.standing or f.wipeBoss or {}).name or "the first gate"))) .. ".")
            .. " A pause. " .. Q("Fine. Write it your way. Write that we're coming back.")
    end
    return p
end

-- H4 ------------------------------------------------------------------
S.H4 = { raid = "hyjal", faction = nil, title = "What the Mountain Asks",
    narrator = "a storyteller from the lowlands", voice = "folklore" }
function S.H4.write(f, rn)
    local p = {}
    local fb = f.firstBoss or {}
    local w = fb.wipes or 0
    p[#p + 1] = Q("My grandfather used to say the mountain asks every visitor what they came to take.")
    if w > 0 then p[#p + 1] = Q(cap(times(w)) .. " we answered: glory. " .. cap(times(w)) .. " the gate said no.") end
    if fb.killed then
        local h = hero(f)
        if h then
            p[#p + 1] = Q("Then " .. first(h) .. " " .. deed(f, h) .. ", and gave no answer at all.")
            p[#p + 1] = Q("The gate opened. So now when I tell it, the mountain asks, and the answer is " .. first(h) .. ".")
        else
            p[#p + 1] = Q("Then we gave no answer at all, and the gate opened. My grandfather would have liked that.")
        end
    else
        p[#p + 1] = Q("We still haven't found the answer. My grandfather says that's how you know it's a good question.")
    end
    return p
end

-- O1 ------------------------------------------------------------------
S.O1 = { raid = "onyxia", faction = "Alliance", title = "A Letter to Stormwind",
    narrator = "Edmund Hollowell, a clerk of Stormwind Keep", voice = "gossip" }
function S.O1.write(f, rn)
    local p = {}
    local h = hero(f)
    p[#p + 1] = Q("Sir, I regret to report that the lady whose letters I sealed for some years has been... concluded. In Dustwallow. By "
        .. num(f.count) .. " adventurers" .. (h and (", one of whom, " .. first(h) .. ", " .. deed(f, h)) or "") .. ".")
    p[#p + 1] = Q("I have reviewed the ledgers. She approved her own guard rotations. She signed for the lamp oil in the very hall where I am writing this.")
    if f.outcome == "recovered" and f.wipeBoss then p[#p + 1] = Q("I am told it took " .. num(f.wipeBoss.wipes + 1) .. " attempts. I have filed each one separately.") end
    if rn.shield then
        p[#p + 1] = Q("The creature in the cells keeps asking about a shield. Please inform it: we found another shield."
            .. (rn.shield == f.tank and " It was the same one." or ""))
    end
    p[#p + 1] = Q("I remain your obedient servant. I am not sleeping well.")
    if f.headBy then p[#p + 1] = Q("P.S. I am told " .. first(f.headBy) .. " carried her head out of the lair. I expect it at the gate by morning. I have already planned the long way to work.") end
    return p, { shield = false }
end

-- O2 ------------------------------------------------------------------
S.O2 = { raid = "onyxia", faction = "Horde", title = "The Grunt's Boast",
    narrator = "Ruk'tha, a grunt of the Horde", voice = "tavern" }
function S.O2.write(f, rn)
    local p = {}
    -- (0.45.19) the deaths told are the ones in her opening seconds (TS.OpeningDeaths), never the whole night's count
    p[#p + 1] = Q("Drakkisath's blood was still in my pack." .. (f.visits > 1 and (" Trip number " .. num(f.visits) .. ".") or "")
        .. " Figured I'd have time to brag.")
    local n, secs = TS.OpeningDeaths(f.run, "Onyxia")
    local W = { "One", "Two", "Three", "Four", "Five", "Six", "Seven", "Eight", "Nine", "Ten", "Eleven", "Twelve", "Thirteen", "Fourteen", "Fifteen" }
    if f.wipes > 0 then
        p[#p + 1] = Q("Then she sent us back " .. times(f.wipes) .. ", an' I stopped braggin' for a while.")
    elseif n and n > 0 then
        local when = (secs and secs >= 1 and W[math.floor(secs)]) and (W[math.floor(secs)] .. " seconds in") or "A few seconds in"
        p[#p + 1] = Q(when .. ", " .. num(n) .. " of us " .. (n == 1 and "was" or "were") .. " down, an' the lair stank of singed leather.")
    elseif f.deaths > 0 and n == nil then
        p[#p + 1] = Q("We lost people in there, an' the lair stank of singed leather.")
    else
        p[#p + 1] = Q("Then she started breathin' fire, an' the lair stank of singed leather.")
    end
    if f.kills > 0 then
        p[#p + 1] = Q("We stayed long enough to see her hit the stone.")
        p[#p + 1] = Q("Now, where was I? Right. Who's buyin'?")
        if rn.shield then p[#p + 1] = Q("That spawn in the cage said find another shield. We found one." .. (rn.shield == f.tank and " Same one. Ha!" or "")) end
        return p, { shield = false }
    end
    p[#p + 1] = Q("She's still breathin'. So am I. That's one each.")
    return p
end

-- O3 ------------------------------------------------------------------
S.O3 = { raid = "onyxia", faction = nil, title = "The Fisherman's Tale",
    narrator = "Old Marn, a Theramore fisherman", voice = "bard" }
function S.O3.write(f, rn)
    local p = {}
    p[#p + 1] = Q("Heard her from the boat. Like a kettle the size of Theramore.")
    p[#p + 1] = Q("They say she breathed fire fit to boil the marsh, and every fool in there got real interested in standin' somewhere else.")
    local h = f.healer or f.tank
    if h then p[#p + 1] = Q("One of 'em, " .. first(h) .. ", " .. deed(f, h) .. ". That's either bravery or Theramore ale.") end
    p[#p + 1] = Q("And then, so they say, the whole ceilin' came down on 'em, and still they stood.")
    p[#p + 1] = "A listener: " .. Q("Marn, the ceiling did not come down.")
    if f.kills > 0 then
        local out = f.count - f.left
        p[#p + 1] = "Marn: " .. Q("Weren't there, were ya? " .. cap(num(f.count)) .. " went in. " .. cap(num(out)) .. " walked out with her done for. Ceilin' or no.")
        if rn.shield then p[#p + 1] = "Marn: " .. Q("And I heard they found another shield." .. (rn.shield == f.tank and " Same one as before, mind." or "")) end
        return p, { shield = false }
    end
    p[#p + 1] = "Marn: " .. Q("Weren't there, were ya? " .. cap(num(f.count)) .. " went in, an' she's still in there. Ceilin' or no.")
    return p
end

-- O4 ------------------------------------------------------------------
S.O4 = { raid = "onyxia", faction = nil, title = "The Brood's Witness",
    narrator = "a captured black dragonspawn", voice = "cynic" }
function S.O4.write(f, rn)
    local p = {}
    p[#p + 1] = Q("The Mother does not fear you. She counts you. " .. cap(num(f.count)) .. " came. "
        .. (f.kills == 0 and (cap(num(f.count)) .. " fled.") or ("And still you had to come back " .. times(math.max(1, f.wipes)) .. ".")))
    local c = className(f.tankM)
    if f.tank then
        p[#p + 1] = Q("Your " .. (c and (c .. ", ") or "") .. first(f.tank) .. ", the one at the front. She remembers that one. She remembers the smell of their fear.")
    else
        p[#p + 1] = Q("Your shield-bearer. She remembers that one. She remembers the smell of their fear.")
    end
    p[#p + 1] = Q("Come back when you've found another shield.")
    return p, { shield = f.tank or true }
end

------------------------------------------------------------------------
-- Choosing the scene
------------------------------------------------------------------------
-- best match first, by what the record shows; faction-bound narrators drop out for the other faction (and for an
-- unknown one); the scene told last time for this raid steps aside when another fits
local ORDER = {
    barrow = { clean = { "B3", "B1", "B4" }, recovered = { "B2", "B1", "B4" }, wipe = { "B2", "B1", "B4" }, partial = { "B1", "B2", "B4" } },
    hyjal = { clean = { "H3", "H1", "H2", "H4" }, recovered = { "H2", "H4", "H1", "H3" }, wipe = { "H2", "H4", "H1", "H3" }, partial = { "H1", "H2", "H3", "H4" } },
    onyxia = { clean = { "O1", "O2", "O3" }, recovered = { "O3", "O1", "O2" }, wipe = { "O4", "O2" }, partial = { "O4", "O3" } },
}
function TS:RaidTaleCandidates(f)
    local list = {}
    local base = ORDER[f.raid.key] and ORDER[f.raid.key][f.outcome] or {}
    local function eligible(k)
        local s = S[k]
        if not s then return false end
        if s.faction and s.faction ~= f.faction then return false end
        if k == "H4" and not (f.firstBoss and (f.firstBoss.wipes or 0) > 0) then return false end
        if k == "H1" and f.outcome == "recovered" and not f.wipeBoss then return false end
        if k == "O1" and f.kills == 0 then return false end
        return true
    end
    -- a new Barrow Deeps entrance is the prisoner's to remark on
    if f.raid.key == "barrow" and f.entrance and f.lastEntrance and f.entrance ~= f.lastEntrance then list[#list + 1] = "B4" end
    -- the Hyjal opener that turned the raid back is the storyteller's
    if f.raid.key == "hyjal" and f.firstBoss and (f.firstBoss.wipes or 0) >= 2 and f.wipeBoss == f.firstBoss then list[#list + 1] = "H4" end
    local seen = {}
    for _, k in ipairs(list) do seen[k] = true end
    for _, k in ipairs(base) do if not seen[k] then list[#list + 1] = k; seen[k] = true end end
    local out = {}
    for _, k in ipairs(list) do if eligible(k) then out[#out + 1] = k end end
    return out
end

local function raidState(key)
    TS.db.raidTales = TS.db.raidTales or {}
    local st = TS.db.raidTales[key]
    if type(st) ~= "table" then st = { runners = {} }; TS.db.raidTales[key] = st end
    st.runners = type(st.runners) == "table" and st.runners or {}
    return st
end

-- the whole telling, or nil (another place, a run with no fight in it, a telling asked for something else)
function TS:RaidTale(plan)
    local run, opts = plan.run, plan.opts or {}
    if opts.kind == "alt" and not (opts.narrator and S[opts.narrator]) then return nil end
    local raid = self:RaidTaleRaid(run.dungeon)
    if not raid then return nil end
    local f = self:RaidTaleFacts(plan, raid)
    if not f.outcome then return nil end
    local st = raidState(raid.key)
    local key = run.raidScene and S[run.raidScene] and S[run.raidScene].raid == raid.key and run.raidScene or nil
    if opts.kind == "alt" and opts.narrator and S[opts.narrator] and S[opts.narrator].raid == raid.key then key = opts.narrator end
    local cands = self:RaidTaleCandidates(f)
    local fresh = false
    if not key then
        if #cands == 0 then return nil end
        key = cands[1]
        -- never the same narrator twice running for this raid (a sealed tale shared with the company leaves this
        -- computer's rotation out of it, so every copy reads the same)
        if not opts.shared and st.last == key and st.lastRun ~= run.id and cands[2] then key = cands[2] end
        fresh = true
    end
    -- the open running jokes are read once, when the scene is chosen, and kept with the run
    if fresh or type(run.raidRunners) ~= "table" then
        local snap = {}
        for k, v in pairs(st.runners) do snap[k] = v end
        run.raidRunners = snap
    end
    local scene = S[key]
    local ok, paras, change = pcall(scene.write, f, run.raidRunners, plan)
    if not ok or type(paras) ~= "table" or #paras == 0 then
        if not ok and TS.CaptureError then TS.CaptureError("raidtale", paras) end
        return nil
    end
    if fresh and opts.kind ~= "alt" then
        run.raidScene = key
        st.last, st.lastRun, st.at = key, run.id, run.stop or TS.now()
        st.history = type(st.history) == "table" and st.history or {}
        table.insert(st.history, 1, { scene = key, run = run.id, at = st.at, outcome = f.outcome })
        while #st.history > 8 do table.remove(st.history) end
        for k, v in pairs(change or {}) do st.runners[k] = (v ~= false) and v or nil end
    end
    return { key = key, scene = scene, paras = paras, facts = f, candidates = cands }
end

------------------------------------------------------------------------
-- (0.44.25) what the company did, added after the scene: the bosses downed and the loot, from the record only
------------------------------------------------------------------------
local TALLY = {
    "By closing time the tavern slate had it in wet chalk, each name struck through: %s.",
    "Someone scratched the names into the table with a belt knife while the stew went cold: %s.",
    "The names went round the hearth with the second jug, in the order they fell: %s.",
    "Smoke hung low in the common room as the roll was called over the clatter of mugs: %s.",
}
local SPOILS = {
    "Out of the packs, still smelling of the fight, came %s.",
    "Leather straps creaked open on the tabletop, and there lay %s.",
    "The candle guttered while they passed round %s.",
}
local ONWARD = {
    "The rest of the mountain can wait. This much of it is won, and the company knows the way there.",
    "There is more road above. The next climb starts with these names already behind it.",
    "Boots dried by the fire, and the talk was all of how far they might get next time.",
}
local BEATEN = {
    "No toast was raised to the end of it. The company was beaten, and the fire had burned to red ash before anyone said so.",
    "This one belongs to the other side. They drank in silence, with grit still between their teeth.",
    "The tale ends in defeat. Wet cloaks steamed by the door, and nobody asked to hear it twice.",
}
local function short(t)
    local o = {}
    for i, n in ipairs(t) do o[i] = tostring(n):gsub(",.*$", "") end
    return o
end
local function listing(t)
    if #t <= 1 then return t[1] end
    return table.concat(t, ", ", 1, #t - 1) .. " and " .. t[#t]
end
-- the same pick on every computer: from the run id
local function pickFor(pool, run, salt)
    local h = salt
    for ch in tostring(run.id):gmatch(".") do h = (h * 31 + ch:byte()) % 100003 end
    return pool[h % #pool + 1]
end
local function epic(link) return link:find("a335ee", 1, true) or link:find("IQ4", 1, true) end
function TS:RaidTally(plan, f)
    local out = {}
    if f.kills == 0 or #f.killed == 0 then return out end
    out[#out + 1] = pickFor(TALLY, plan.run, 1):format(listing(short(f.killed)))
    local loot = {}
    for _, pass in ipairs({ true, false }) do
        for _, l in ipairs(plan.run.loot or {}) do
            if #loot < 3 and type(l.link) == "string" and plan.members[l.who or ""] and (not not epic(l.link)) == pass then
                loot[#loot + 1] = l.link .. " for " .. first(l.who)
            end
        end
    end
    if #loot > 0 then out[#out + 1] = pickFor(SPOILS, plan.run, 2):format(listing(loot)) end
    if f.outcome == "partial" and not f.defeat then out[#out + 1] = pickFor(ONWARD, plan.run, 3) end
    return out
end

------------------------------------------------------------------------
-- Into the normal telling: the composer writes a raid's tale from its scene
------------------------------------------------------------------------
local compose = Plan.Compose
function Plan:Compose()
    local ok, t = pcall(TS.RaidTale, TS, self)
    if ok and t then
        self.composedTitle = t.scene.title
        self.narrator = { name = t.scene.narrator, voice = t.scene.voice }
        self.narratorKey = t.key
        local f = t.facts
        self.composeDiag = { raidScene = t.key, raid = f.raid.name, outcome = f.outcome, faction = f.faction or "unknown (neutral narrators only)",
            candidates = table.concat(t.candidates, ","),
            observed = string.format("count %d, kills %d, wipes %d, deaths %d, left %d%s%s", f.count, f.kills, f.wipes, f.deaths, f.left,
                f.entrance and (", entrance " .. f.entrance) or "", f.headBy and ", head looted" or ""),
            lore = "narrator, dialogue and history are TavernScribe's own (invented); history is the narrator's memory only" }
        local paras = {}
        for _, x in ipairs(t.paras) do paras[#paras + 1] = x end
        local okT, more = pcall(TS.RaidTally, TS, self, f)
        if okT then for _, x in ipairs(more) do paras[#paras + 1] = x end end
        if f.defeat then paras[#paras + 1] = pickFor(BEATEN, self.run, 4) end
        return paras
    end
    if not ok and TS.CaptureError then TS.CaptureError("raidtale", t) end
    local paras = compose(self)
    if paras and self.run.conclusion == "defeat" then paras[#paras + 1] = pickFor(BEATEN, self.run, 4) end
    return paras
end
