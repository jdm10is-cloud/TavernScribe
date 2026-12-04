-- TavernScribe: turning a run into a tale
local ADDON, TS = ...
local P = TS.PHRASES

------------------------------------------------------------------------
-- A small seeded random generator, so a tale reads the same every time it's opened
------------------------------------------------------------------------
local function rng(seed)
    local s = seed % 2147483647
    if s <= 0 then s = s + 2147483646 end
    return function(n)
        s = (s * 16807) % 2147483647
        if not n then return s / 2147483647 end
        return (s % n) + 1
    end
end

-- Pick a line, avoiding ones used recently in other tales
local function pick(r, list, used)
    if not list or #list == 0 then return nil end
    local recent = TS.db.recent
    local start = r(#list)
    for i = 0, #list - 1 do
        local line = list[(start + i - 1) % #list + 1]
        if not recent[line] and not (used and used[line]) then
            if used then used[line] = true end
            return line
        end
    end
    return list[start]
end

local function remember(line)
    if not line then return end
    local db = TS.db
    db.recent[line] = TS.now()
    db.recentList = db.recentList or {}
    table.insert(db.recentList, line)
    while #db.recentList > 80 do
        local old = table.remove(db.recentList, 1)
        db.recent[old] = nil
    end
end

local ORD = { "first", "second", "third", "fourth", "fifth", "sixth", "seventh", "eighth", "ninth", "tenth" }
local function ordinal(n) return ORD[n] or (n .. "th") end

------------------------------------------------------------------------
-- Filling in a line
------------------------------------------------------------------------
local function fill(line, run, m, extra)
    if not line then return "" end
    extra = extra or {}
    local female = m and m.sex == 3
    line = line:gsub("%[P%]", m and TS.first(m.name) or "")
        :gsub("%[D%]", run.dungeon or "the dungeon")
        :gsub("%[Z%]", (run.zone and run.zone ~= run.dungeon) and run.zone or "the wilds")
        :gsub("%[B%]", extra.B or "the enemy")
        :gsub("%[I%]", extra.I or "a prize")
        :gsub("%[N%]", tostring(extra.N or ""))
        :gsub("%[HE%]", female and "she" or "he")
        :gsub("%[HIS%]", female and "her" or "his")
        :gsub("%[HIM%]", female and "her" or "him")
        :gsub("%[CLASS%]", m and P.classNames[m.class] or "adventurer")
        :gsub("%[WEAPON%]", m and P.weapon[m.class] or "blade")
    return line
end

------------------------------------------------------------------------
-- Describing someone: "Ashby, a stout dwarven warrior, master of the blade"
------------------------------------------------------------------------
function TS:Describe(run, m, r, used, maxLevel)
    local race = P.races[m.race or ""]
    local className = P.classNames[m.class or ""] or "adventurer"
    local parts = { TS.first(m.name) }
    local who = (race and race.adj and (race.adj .. " ") or "") .. className
    local article = who:match("^[aeiouAEIOU]") and "an " or "a "
    local d = article .. who
    -- spec or hybrid
    local spec = m.spec
    if spec == "Hybrid" then
        local h = pick(r, P.hybrid[m.class or ""], used)
        if h then d = d .. ", " .. fill(h, run, m) end
    elseif spec and P.specs[m.class or ""] and P.specs[m.class][spec] then
        d = d .. ", " .. fill(P.specs[m.class][spec].desc, run, m)
    elseif race and r() < 0.5 then
        local rd = (m.sex == 3 and P.daughter[m.race]) or pick(r, race.desc, used)
        if rd and race.adj and rd:lower():find(race.adj:lower(), 1, true) then rd = nil end -- "a Forsaken mage, a Forsaken soul"
        if rd then d = d .. ", " .. fill(rd, run, m) end
    end
    -- level against the rest of the company
    if maxLevel and m.level and maxLevel - m.level >= 10 then
        d = d .. ", " .. fill(pick(r, P.young, used), run, m)
    end
    parts[#parts + 1] = d
    return table.concat(parts, ", ")
end

-- "The company made short work..." -> "the company made short work..." (boss names keep their capitals)
local function lcfirst(line)
    if line:find("^The ") or line:find("^It ") or line:find("^After ") or line:find("^In ") or line:find("^Then ") then
        return line:sub(1, 1):lower() .. line:sub(2)
    end
    return line
end

-- Say the dungeon's name once per paragraph; after that it's "the dungeon"
-- "The company ... The company ..." -> the second one becomes "They"
local function oneCompany(text)
    local first = text:find("[Tt]he company")
    if not first then return text end
    local head, tail = text:sub(1, first + 10), text:sub(first + 11)
    tail = tail:gsub("([%.!?] )The company ", "%1They ")
    return head .. tail
end

local function oneName(text, run)
    local name = run.dungeon
    if not name or name == "" then return text end
    local plain = name:gsub("(%W)", "%%%1")
    local short = (run.itype == "raid" and "the raid") or (run.itype == "pvp" and "the battlefield") or "the dungeon"
    local seen = false
    return (text:gsub(plain, function()
        if seen then return short end
        seen = true
        return name
    end))
end

-- Did the company reach the end? true / false, or nil when we don't know this place's last boss
function TS:RunFinished(run)
    local finals = P.finalBoss[run.dungeon or ""]
    if not finals then return nil end
    for _, b in ipairs(run.bosses or {}) do
        if b.killed and b.name then
            for _, f in ipairs(finals) do if b.name:find(f, 1, true) then return true end end
        end
    end
    return false
end

local function lead(word, line)
    if word:find("[,:]$") then return word .. " " .. lcfirst(line) end
    return word .. " " .. line
end

local function joinList(items)
    if #items == 0 then return "" end
    if #items == 1 then return items[1] end
    return table.concat(items, "; ", 1, #items - 1) .. "; and " .. items[#items]
end

------------------------------------------------------------------------
-- How many times today we've been to this place (for farming lines)
------------------------------------------------------------------------
function TS:FarmCount(run)
    local n = 0
    for _, r in pairs(self.db.runs) do
        if r.dungeon == run.dungeon and math.abs((r.start or 0) - (run.start or 0)) < 86400 and (r.start or 0) <= (run.start or 0) then
            n = n + 1
        end
    end
    return n
end

------------------------------------------------------------------------
-- The tale
------------------------------------------------------------------------
function TS:VoteSignature(run)
    local t = {}
    for pug, votes in pairs(run.votes or {}) do
        local res = self:VoteSummary(run, pug)
        if res then t[#t + 1] = pug .. "=" .. res end
    end
    table.sort(t)
    return table.concat(t, ",")
end

function TS:Story(run)
    local sig = "v2|" .. self:VoteSignature(run) .. "|" .. (self.db.settings.tone or "wink")
    if run.story and run.story.sig == sig then return run.story end
    local r = rng(TS.hash((run.id or "") .. sig))
    local used = {}
    local tone = self.db.settings.tone or "wink"
    local myGuild = run.guildName
    local farm = self:FarmCount(run)

    -- the company
    local names = {}
    for name in pairs(run.members) do
        local sh = TS.short(name)
        if sh ~= "Unknown" and sh ~= (UNKNOWNOBJECT or "Unknown") then names[#names + 1] = name end
    end
    table.sort(names)
    local finished = self:RunFinished(run)
    local partial = (run.kills or 0) > 0 and finished == false
    local guildies, pugs, maxLevel = {}, {}, 0
    for _, name in ipairs(names) do
        local m = run.members[name]
        if (m.level or 0) > maxLevel then maxLevel = m.level end
        if run.kind == "guild" and myGuild and m.guild == myGuild then guildies[#guildies + 1] = m else pugs[#pugs + 1] = m end
    end

    -- bosses
    local lastKilled
    for _, b in ipairs(run.bosses or {}) do if b.killed then lastKilled = b.name end end

    -- title
    local title
    if (run.kills or 0) == 0 then title = pick(r, P.titles.unfinished, used)
    elseif partial then title = pick(r, P.partialTitles, used)
    elseif farm >= 3 and r() < 0.5 then title = pick(r, P.titles.farm, used)
    elseif (run.wipes or 0) >= 3 then title = pick(r, P.titles.wipes, used)
    elseif run.kind ~= "guild" and #pugs <= 1 then title = pick(r, P.titles.solo, used)
    else title = pick(r, P.titles.win, used) end
    title = fill(title, run, run.members[self.me] or guildies[1] or pugs[1], { B = lastKilled or run.dungeon })

    local paras = {}
    local dun = P.dungeons[run.dungeon or ""] or {}

    -- 1. opening
    local open = {}
    local hour = run.hour or 12
    local timeList = (hour < 6 and P.night) or (hour < 8 and P.dawn) or (hour < 11 and P.morning) or (hour < 14 and P.midday)
        or (hour < 17 and P.afternoon) or (hour < 19 and P.dusk) or (hour < 22 and P.evening) or P.night
    if r() < 0.5 then open[#open + 1] = fill(pick(r, timeList, used), run) end
    if run.zone and run.zone ~= run.dungeon and P.zones[run.zone] and r() < 0.35 then open[#open + 1] = P.zones[run.zone] end
    open[#open + 1] = fill(pick(r, dun.open or P.genericOpen, used), run)

    -- who was there
    if run.kind == "guild" then
        local intro = {}
        for _, m in ipairs(guildies) do intro[#intro + 1] = self:Describe(run, m, r, used, maxLevel) end
        local s = "The company: " .. joinList(intro) .. "."
        if #pugs > 0 then
            local pp = {}
            for _, m in ipairs(pugs) do
                local res = self:VoteResult(run, m.name) or "Stalwart"
                if not P.votes[res] then res = "Stalwart" end
                local line = pick(r, P.votes[res] or P.votes.Stalwart, used)
                pp[#pp + 1] = fill(line, run, m)
            end
            s = s .. " Joining them: " .. joinList(pp) .. "."
        end
        open[#open + 1] = s
    else
        local me = run.members[self.me]
        if me then
            local others = #names - 1
            local guildmates = 0
            for _, m in ipairs(pugs) do if m.name ~= self.me and myGuild and m.guild == myGuild then guildmates = guildmates + 1 end end
            local list = (others == 0 and P.soloOpen) or (guildmates > 0 and P.smallOpen) or P.pugOpen
            open[#open + 1] = fill(pick(r, list, used), run, me)
            if others > 0 then
                local intro = {}
                for _, m in ipairs(pugs) do if m.name ~= self.me then intro[#intro + 1] = self:Describe(run, m, r, used, maxLevel) end end
                if #intro > 0 then open[#open + 1] = "Along for the ride: " .. joinList(intro) .. "." end
            end
        end
    end
    paras[#paras + 1] = oneName(oneCompany(table.concat(open, " ")), run)

    -- 2. the fighting, in order: the journey (flavor), big moments, the bosses, the fallen
    local mid = {}
    local bossLines = {}
    for _, b in ipairs(run.bosses or {}) do
        if b.killed and b.wipes > 0 then bossLines[#bossLines + 1] = fill(pick(r, P.bossAfterWipes, used), run, nil, { B = b.name, N = b.wipes })
        elseif b.killed then bossLines[#bossLines + 1] = fill(pick(r, P.bossKill, used), run, nil, { B = b.name })
        else bossLines[#bossLines + 1] = fill(pick(r, P.wipeOnly, used), run, nil, { B = b.name }) end
    end
    if run.bestPull and run.bestPull.n >= 8 and run.members[run.bestPull.who or ""] then
        mid[#mid + 1] = fill(pick(r, P.bigPull, used), run, run.members[run.bestPull.who], { N = run.bestPull.n })
    end
    if (run.bestChain or 0) >= 20 then mid[#mid + 1] = fill(pick(r, P.chain, used), run, nil, { N = run.bestChain }) end
    -- a flavor line or two for members, by spec when we know it, else by class
    local flavor = {}
    for _, name in ipairs(names) do
        local m = run.members[name]
        local res = m.guild ~= myGuild and name ~= self.me and self:VoteResult(run, name)
        if not (res and (TS.SEVERE[res] or res == "Venomous")) then flavor[#flavor + 1] = m end
    end
    for i = 1, math.min(2, #flavor) do
        local m = table.remove(flavor, r(#flavor))
        local combo = P.combos[(m.race or "") .. " " .. (m.class or "")]
        local specT = m.spec and P.specs[m.class or ""] and P.specs[m.class][m.spec]
        local line
        if combo and r() < 0.3 and not used[combo] then line = combo; used[combo] = true
        elseif specT and r() < 0.7 then line = pick(r, specT.lines, used)
        else line = pick(r, P.classLines[m.class or ""], used) end
        if line then mid[#mid + 1] = fill(line, run, m) end
    end
    -- deaths
    local dier, deaths
    for _, name in ipairs(names) do
        local n = run.members[name].stats.deaths or 0
        if n > (deaths or 0) then dier, deaths = name, n end
    end
    -- bosses come after the journey, with a word to join them
    for i, line in ipairs(bossLines) do
        if i == 1 and #mid > 0 then
            line = lead(pick(r, P.bossLead, used), line)
        elseif i > 1 then
            line = lead(pick(r, P.bossNext, used), line)
        end
        mid[#mid + 1] = line
    end
    if dier and deaths >= 3 then
        local line = fill(pick(r, P.deathsMany, used), run, run.members[dier], { N = deaths })
        if #mid > 0 then line = lead(pick(r, P.deathLead, used), line) end
        mid[#mid + 1] = line
    elseif not dier and (run.kills or 0) > 0 then mid[#mid + 1] = pick(r, P.deathless, used) end
    if #mid > 0 then paras[#paras + 1] = oneName(table.concat(mid, " "), run) end

    -- 3. spoils and growth
    local spoils = {}
    for i, l in ipairs(run.loot or {}) do
        if i > 2 then break end
        local m = run.members[l.who]
        if m then
            local list = (l.roll == 100) and P.lootRoll100 or P.loot
            spoils[#spoils + 1] = fill(pick(r, list, used), run, m, { I = l.link })
        end
    end
    for _, dg in ipairs(run.dings or {}) do
        local m = run.members[dg.who]
        if m then spoils[#spoils + 1] = fill(pick(r, P.ding, used), run, m, { N = dg.level }) end
    end
    if #spoils > 0 then paras[#paras + 1] = table.concat(spoils, " ") end

    -- 4. the end
    local close = {}
    if (run.kills or 0) == 0 then close[#close + 1] = fill(pick(r, P.unfinished, used), run)
    elseif partial then close[#close + 1] = fill(pick(r, P.partial, used), run)
    else close[#close + 1] = fill(pick(r, dun.win or P.genericWin, used), run) end
    if farm >= 3 then
        local farmLine = pick(r, dun.farm or P.genericFarm, used)
        if farmLine then close[#close + 1] = fill(farmLine, run, nil, { N = ordinal(farm) }) end
        if dun.farm and r() < 0.5 then close[#close + 1] = fill(pick(r, P.genericFarm, used), run, nil, { N = ordinal(farm) }) end
    end
    local endHour = (hour + math.floor(((run.stop or run.start) - run.start) / 3600)) % 24
    if r() < 0.4 then close[#close + 1] = pick(r, (endHour >= 20 or endHour < 6) and P.endNight or P.endDay, used) end
    if tone ~= "epic" or r() < 0.5 then close[#close + 1] = pick(r, P.close[tone] or P.close.wink, used) end
    paras[#paras + 1] = oneName(table.concat(close, " "), run)

    local mins = math.max(1, math.floor(((run.stop or run.start) - run.start) / 60))
    local subtitle = string.format("%s · %d in the company · %d minutes · %s", run.dungeon or "?", #names, mins,
        (run.kills or 0) > 0 and ((run.kills) .. (run.kills == 1 and " boss" or " bosses") .. (partial and ", left early" or "")) or "unfinished")

    -- remember the lines so the next tale reaches for different ones
    for line in pairs(used) do remember(line) end
    run.story = { sig = sig, title = title, subtitle = subtitle, paras = paras }
    return run.story
end

-- One line for the chat notice
function TS:StoryHeadline(run)
    local s = self:Story(run)
    return s.title
end
