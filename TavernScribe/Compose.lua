-- TavernScribe: the composer.
-- The planner (Narrative.lua) knows who was there and what the record says. The composer decides what the tale is
-- ABOUT before it writes a word: a theme with an idea at its heart, an approach to opening it, a literary form, the
-- relationships between deeds that the passages will draw (complement, contrast, reversal, parallel, irony,
-- history, consequence, reflection, escalation), and whether there is a turning point at all. It writes passages
-- whose sentences lean on what came before, remembers what it set up so the ending can return to it, and reads its
-- own draft once before handing it over.
-- Nothing is invented: every claim comes from the record, the company's votes, or the player's own word.
local ADDON, TS = ...
local Plan = TS.NarrativePlan
local H = TS.NarrativeHelpers
local number, cap, words, times, ordinal, stat = H.number, H.cap, H.words, H.times, H.ordinal, H.stat

local function lib(plan) return plan.clib end

-- ideas said once a tale, however worded (added to the planner's list)
TS.CONCEPTS = TS.CONCEPTS or {}
TS.CONCEPTS.noneFell = { "Nobody fell", "No losses", "came out again", "Not one of them fell", "Every one of them came back", "nobody dead",
    "no one had to be carried out", "took no one", "carried to a grave", "roll of the dead", "lost no one", "without a fall", "No one fell",
    "none of the company fell", "No death appears", "returned without a death",
    -- (0.45.10) the other shipped ways of saying it
    "no death", "nobody died", "no one died", "casualties", "left its body", "met the Spirit Healer", "none had to be carried",
    "None of the Horde fell", "None of the Alliance fell", "every companion through", "Not one of them died" }
TS.CONCEPTS.strangersBecame = { "as strangers", "barely knowing", "didn't know each other", "strangers into", "Strangers became",
    "had not fought together", "never fought beside", "Strangers make a company", "strangers at the gate" }
TS.CONCEPTS.stayedBehind = { "who stayed", "who remained", "those who stayed", "ones who stayed" }
-- a hybrid's two halves are explained once a tale, however worded
TS.CONCEPTS.twoHalves = { "two traditions", "one pair of hands", "both halves", "both sides of", "two answers", "two callings",
    "divided calling", "neither calling", "two gifts", "which half of", "both duties", "two different gifts", "one side of",
    "choose one", "choose what", "both things", "not divided", "same spirit", "both kinds", "two kinds of" }

------------------------------------------------------------------------
-- When the composer writes
------------------------------------------------------------------------
function Plan:wantsComposer()
    local o = self.opts or {}
    if TS.db.settings.storyEngine == "classic" then return false end
    -- (0.37: a telling asked to follow a person, a pair, a card or a vote is composed too; only the old named
    -- themes still go to the sentence writer)
    if o.theme and o.theme ~= "auto" then return false end
    if not TS.COMPOSE then return false end
    return true
end

-- (0.45.1) A short form (anecdote, satire) is kept only when it tells one incident from its hook to its ending, at
-- its minimum size. Otherwise the same run, narrator and focus are told once more as a standard tale, from fresh
-- attempt state (nothing the rejected draft picked, remembered or rested is kept), with any brief request cleared.
local SHORT_FLOOR = { anecdote = { paras = 3, words = 70 }, satire = { paras = 4, words = 70 } }
TS.SHORT_FLOOR = SHORT_FLOOR
local function proseCount(paras)
    local n, w = 0, 0
    for _, p in ipairs(paras or {}) do
        local _, c = tostring(p):gsub("[\1\2]", ""):gsub("%S+", "")
        if c > 0 then n = n + 1; w = w + c end
    end
    return n, w
end
TS.ComposeProseCount = proseCount
local function shallow(t)
    if type(t) ~= "table" then return t end
    local c = {}
    for k, v in pairs(t) do c[k] = v end
    return c
end
-- the tables a draft adds to in place: lines used, ideas said, memorable lines, theme data
local ATTEMPT_TABLES = { "used", "concepts", "memorableUsed", "themeData" }
function Plan:attemptSnapshot()
    local s = {}
    for k, v in pairs(self) do s[k] = v end
    for _, k in ipairs(ATTEMPT_TABLES) do s[k] = shallow(self[k]) end
    local la = TS.db and TS.db.lastApproach
    return { fields = s, hadLA = la ~= nil, la = la and la[self.canon or "?"] }
end
function Plan:attemptRestore(snap)
    local drop = {}
    for k in pairs(self) do if snap.fields[k] == nil then drop[#drop + 1] = k end end
    for _, k in ipairs(drop) do self[k] = nil end
    for k, v in pairs(snap.fields) do self[k] = v end
    for _, k in ipairs(ATTEMPT_TABLES) do self[k] = shallow(snap.fields[k]) end
    if TS.db then
        if not snap.hadLA then TS.db.lastApproach = nil
        elseif TS.db.lastApproach then TS.db.lastApproach[self.canon or "?"] = snap.la end
    end
end
-- why a short draft can't stand (nil when it can), with its passage and word counts
function Plan:shortFault(paras)
    local floor = SHORT_FLOOR[self.cform]
    local n, w = proseCount(paras)
    if not floor then return nil, n, w end
    if not self.cincident then return "no incident", n, w end
    if self.csfMissing and #self.csfMissing > 0 then return "beat missing: " .. table.concat(self.csfMissing, ","), n, w end
    for _, p in ipairs(paras) do if tostring(p):find("%[%u+%]") then return "unfilled token", n, w end end
    if n < floor.paras then return "too few passages", n, w end
    if w < floor.words then return "too few words", n, w end
    return nil, n, w
end

function Plan:Compose()
    local snap = self:attemptSnapshot()
    local ok, paras = pcall(self.ComposeRaw, self)
    -- a short draft that can't stand, or one that errored, gets one standard telling
    local shortTry = SHORT_FLOOR[self.cform] and self.cform
    if shortTry then
        local incident = self.cincident and self.cincident.key
        local source = self.cincident and self.cincident.src
        local why, n, w
        if not self.cincident then why, n, w = "no incident", 0, 0
        elseif ok then why, n, w = self:shortFault(paras) else why, n, w = "error: " .. tostring(paras), 0, 0 end
        if not why then
            self.composeDiag.short = { attempted = shortTry, final = shortTry, incident = incident, variant = self.cincident.vi, source = self.cincident.src, paras = n, words = w }
            return paras
        end
        self:attemptRestore(snap)
        local opts, o2 = self.opts, {}
        for k, v in pairs(opts or {}) do o2[k] = v end
        o2.length, o2.form = nil, "tale"
        self.opts, self.shortRetry = o2, true
        local ok2, paras2 = pcall(self.ComposeRaw, self)
        self.opts, self.shortRetry = opts, nil
        local fn, fw = proseCount(ok2 and paras2 or {})
        local rec = { attempted = shortTry, final = ok2 and self.cform or "error", incident = incident, source = source, reason = why, paras = n, words = w,
            finalParas = fn, finalWords = fw }
        if ok2 then
            self.composeDiag.short = rec
            return paras2
        end
        self:attemptRestore(snap)
        self.composeDiag = { error = tostring(paras2), short = rec }
        TS.Safe("compose", function() error(paras2, 0) end)
        return nil
    end
    if ok then return paras end
    -- (0.45.1) the sentence writer takes over from the state before the failed draft
    self:attemptRestore(snap)
    self.composeDiag = { error = tostring(paras) }
    TS.Safe("compose", function() error(paras, 0) end)
    return nil
end

------------------------------------------------------------------------
-- The facts the composer may use (all from the record)
------------------------------------------------------------------------
local function maxBy(list, f)
    local best, bv
    for _, x in ipairs(list) do
        local v = f(x)
        if v and v > 0 and (not bv or v > bv) then best, bv = x, v end
    end
    return best, bv
end

function Plan:hybridBoth(n)
    local m = self.members[n]
    if not m or m.spec ~= "Hybrid" then return false end
    local heal, party, topDmg, taken = stat(m, "heal"), 0, 0, 0
    for _, o in ipairs(self.names) do
        party = party + stat(self.members[o], "heal"); topDmg = math.max(topDmg, stat(self.members[o], "dmg")); taken = taken + stat(self.members[o], "taken")
    end
    local healSide = party > 0 and heal >= party * 0.25 and (taken == 0 and heal >= 20000 or heal >= taken * 0.1)
    local wf = m.stats and m.stats.given and (m.stats.given.wf or 0) or 0
    local otherSide = wf > 0 or (topDmg > 0 and stat(m, "dmg") >= topDmg * 0.4)
    return healSide and otherSide
end

-- what the guild's votes say of someone: praise, warnings, the serious verdict (none on the First Telling)
function Plan:votesOf(n)
    if self.noVotes then return { praise = {}, warn = {} } end
    local v = TS:VoteVerdict(self.run, n)
    local out = { praise = {}, warn = {} }
    for _, pk in ipairs(v and v.picks or {}) do
        local info = TS.VOTE_INFO[pk.v]
        if info and info.tier == "praise" then out.praise[#out.praise + 1] = pk.v end
        -- (0.39) the middle column (Guardian, Mender, Steady, Hearthmate...) is a favorable word too; before, the
        -- composer never saw it, and most of the guild's votes went untold
        if info and info.tier == "neutral" then out.neutral = out.neutral or {}; table.insert(out.neutral, pk.v) end
        if info and info.tier == "warning" then out.warn[#out.warn + 1] = pk.v; out.warned = out.warned or {}; out.warned[pk.v] = true end
    end
    for _, v2 in ipairs(out.neutral or {}) do out.praise[#out.praise + 1] = v2 end
    out.serious = v and v.serious and v.serious[1] and v.serious[1].v or nil
    return out
end

-- the words the guild chose, as they read for this person's class or spec (a warlock's Dull Blade is a Waning Curse)
function Plan:voteWords(p, list)
    local out = {}
    for _, v in ipairs(list or {}) do out[#out + 1] = TS:VoteName(v, p.m) end
    return H.joinList(out)
end

-- the guild's history with someone, across earlier runs: serious verdicts, and favorable runs since the last one
function Plan:voteHistory(n)
    local runs = {}
    for _, other in pairs(TS.db.runs or {}) do
        if other ~= self.run and other.votes and other.votes[n] and (other.stop or 0) < (self.run.start or TS.now()) then runs[#runs + 1] = other end
    end
    table.sort(runs, function(a, b) return (a.stop or 0) < (b.stop or 0) end)
    local h = { serious = 0, favorable = 0, since = 0 }
    for _, r in ipairs(runs) do
        local v = TS:VoteVerdict(r, n)
        if v and v.serious then h.serious = h.serious + 1; h.since = 0; h.lastSerious = v.serious[1].v
        elseif v then
            local praise, warn = 0, 0
            for _, pk in ipairs(v.picks or {}) do
                local info = TS.VOTE_INFO[pk.v]
                if info and info.tier == "praise" then praise = praise + 1 elseif info and info.tier == "warning" then warn = warn + 1 end
            end
            if praise > 0 and warn == 0 then h.favorable = h.favorable + 1; h.since = h.since + 1 end
        end
    end
    return h
end

local DIG = { [0] = "no", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten", "eleven", "twelve", "thirteen",
    "fourteen", "fifteen", "sixteen", "seventeen", "eighteen", "nineteen", "twenty" }
local function numWord(n) return DIG[n] or TS.FormatNumber(n) end

function Plan:composeFacts()
    local run, F = self.run, { people = {} }
    local list = {}
    for _, n in ipairs(self.names) do
        local m = self.members[n]
        local st = m.stats or {}
        local p = { n = n, m = m, first = TS.first(n), class = m.class, role = TS:VoteRole(run, n),
            dmg = stat(m, "dmg"), heal = stat(m, "heal"), taken = stat(m, "taken"), kicks = st.kicks or 0, dispels = st.dispels or 0,
            deaths = st.deaths or 0, consum = st.consum or 0, consumKnown = st.consum ~= nil, wf = st.given and st.given.wf or 0, pug = self:isPug(n),
            shared = self.shared and self.shared[n] or 0, votes = self:votesOf(n) }
        p.spec = TS.SpecIdentity and TS.SpecIdentity(m)
        p.hybrid = m.spec == "Hybrid" and p.spec ~= "Hybrid" and p.spec ~= "Three-tree hybrid" and p.spec or nil
        p.left = false
        for _, l in ipairs(self.leftNames) do if l == n then p.left = true end end
        F.people[n] = p
        list[#list + 1] = p
    end
    F.list = list
    F.tank = maxBy(list, function(p) return p.role == "tank" and p.taken or nil end)
    local partyHeal = 0
    for _, p in ipairs(list) do partyHeal = partyHeal + p.heal end
    F.healer = maxBy(list, function(p) return (p.role == "healer" or p.heal >= partyHeal * 0.4) and p.heal or nil end)
    F.topDmg = maxBy(list, function(p) return p.dmg end)
    F.wf = maxBy(list, function(p) return p.wf end)
    if F.wf then
        local to = F.wf.m.stats and F.wf.m.stats.givenTo and F.wf.m.stats.givenTo.wf or {}
        local best, bv
        for name, amt in pairs(to) do if F.people[name] and name ~= F.wf.n and (not bv or amt > bv) then best, bv = name, amt end end
        F.wfTop = best and F.people[best]
    end
    F.prepared = maxBy(list, function(p) return p.consum >= 3 and p.consum or nil end)
    F.kicker = maxBy(list, function(p) return p.kicks >= 5 and p.kicks or nil end)
    F.dispeller = maxBy(list, function(p) return p.dispels >= 5 and p.dispels or nil end)
    F.faller = maxBy(list, function(p) return p.deaths >= 3 and p.deaths or nil end)
    for _, p in ipairs(list) do if self:hybridBoth(p.n) and p.hybrid then F.hybridBoth = p end end
    -- the bosses, in the order they fell (when the record has the times)
    local bosses = {}
    for _, b in ipairs(run.bosses or {}) do if b.name then bosses[#bosses + 1] = b end end
    local timed = true
    for _, b in ipairs(bosses) do if not b.t then timed = false end end
    if timed then table.sort(bosses, function(a, b) return a.t < b.t end) end
    F.bosses, F.timed = bosses, timed
    for _, b in ipairs(bosses) do
        if b.killed and (b.wipes or 0) >= 2 and (not F.comeback or b.wipes > F.comeback.wipes) then F.comeback = b end
        if b.killed and (b.wipes or 0) == 1 and not F.reversal then F.reversal = b end
    end
    -- escalation: the early bosses fell cleanly and the later ones pushed back (only with real times)
    if timed and #bosses >= 4 then
        local firstHard
        for i, b in ipairs(bosses) do if (b.wipes or 0) > 0 then firstHard = i break end end
        if firstHard and firstHard >= 3 then F.escalation = { easy = firstHard - 1, at = bosses[firstHard] } end
    end
    F.kills, F.finished, F.deaths, F.wipes = self.kills, self.finished ~= false, self.deaths, self.wipes
    -- with nothing recorded for anyone (no meter, no stats), the composer claims nothing about deaths or deeds
    F.recorded = false
    for _, p in ipairs(list) do if next(p.m.stats or {}) then F.recorded = true end end
    F.deathless = F.recorded and self.deaths == 0 and self.kills > 0
    F.unfinished = self.finished == false or self.kills == 0
    -- the guild's serious verdicts and ordinary warnings that the record supports
    for _, p in ipairs(list) do
        local v = p.votes
        if v.serious then
            p.serious = v.serious
            p.top = (F.topDmg == p) or (F.healer == p) or (F.kicker == p) or (F.tank == p)
            p.history = self:voteHistory(p.n)
            F.serious = F.serious or {}
            F.serious[#F.serious + 1] = p
            if v.serious == "Deserter" and p.left then F.deserter = p; p.confirmed = TS:DepartureEnded(run, p.n) end
        else
            if v.warned and v.warned.Reckless and p.deaths >= 3 then F.reckless = p end
            if v.warned and v.warned.Oathbreaker and p.left then F.unkept = p end
            local h = (#v.praise > 0 and #v.warn == 0) and self:voteHistory(p.n)
            if h and h.serious > 0 then F.redeemed = p; p.history = h end
        end
    end
    -- leaving that the guild didn't judge (Called Away, or no vote)
    for _, p in ipairs(list) do if p.left and not p.serious then F.leftQuietly = F.leftQuietly or p end end
    -- the company and its history
    -- (0.41) a stranger only where the record supports it: no run with me, no run with anyone else in this company
    -- among the saved tales, and no guild shared with another of them. Unknown history is never a first meeting.
    local known = {}
    for id, r in pairs(TS.db and TS.db.runs or {}) do
        if id ~= self.run.id and r.members then
            for _, p in ipairs(list) do
                if r.members[p.n] then
                    for _, o in ipairs(list) do if o ~= p and r.members[o.n] then known[p.n] = true end end
                end
            end
        end
    end
    local guildCount = {}
    for _, p in ipairs(list) do if p.m.guild then guildCount[p.m.guild] = (guildCount[p.m.guild] or 0) + 1 end end
    local guild, strangers, old = 0, 0, {}
    for _, p in ipairs(list) do
        if p.m.guild and p.m.guild == self.guildName then guild = guild + 1 end
        if p.pug and p.shared == 0 and not known[p.n] and not (p.m.guild and guildCount[p.m.guild] > 1) then strangers = strangers + 1 end
        if p.n ~= self.lead and p.shared >= 3 then old[#old + 1] = p end
    end
    F.guild, F.strangers, F.old = guild, strangers, old
    F.visits, F.prevUnfinished = self.visits or 1, self.prevUnfinished
    -- (0.39) the first time the lead saw the end of a place after earlier visits that didn't
    F.unfinishedBefore = self.prevUnfinishedN or 0
    F.firstFinish = F.visits >= 2 and (self.prevFinished or 0) == 0 and F.unfinishedBefore >= 1 and self.finished ~= false and (self.kills or 0) > 0
    F.record, F.duration = self.record, self.duration
    -- growth since a comparable earlier run: the same person in the same role, in the same place or at a level
    -- within five of this one (taking more punishment isn't growth: only healing given and damage done count)
    for _, p in ipairs(list) do
        local key = (p == F.healer and "heal") or "dmg"
        local prev
        for _, other in pairs(TS.db.runs or {}) do
            local om = other ~= run and other.members and other.members[p.n]
            local comparable = om and (other.dungeon == run.dungeon or math.abs((om.level or 0) - (p.m.level or 0)) <= 5)
                and TS:VoteRole(other, p.n) == p.role
            if comparable and (other.stop or 0) < (run.start or TS.now()) and (not prev or other.stop > prev.stop) then prev = other end
        end
        local was = prev and stat(prev.members[p.n], key) or 0
        local now = (key == "heal" and p.heal) or p.dmg
        if was > 0 and now >= was * 1.3 and (not F.growth or now / was > F.growth.ratio) then F.growth = { p = p, key = key, ratio = now / was } end
    end
    -- Windfury shared between shamans, or whose totem it was nobody could say: told exactly so
    for _, c in ipairs(run.cards or {}) do
        if c.c == "windfury" and c.who == "group" then
            F.windShared = { names = c.by and c.by:match("^The shamans: (.+)$") }
        end
    end
    -- the run's standout cards (Epic and up)
    for _, c in ipairs(run.cards or {}) do
        if F.people[c.who] and (c.q or 1) >= 4 and not F.people[c.who].serious then
            if not F.deed or (c.q or 1) > (F.deed.q or 1) then F.deed = c end
        end
    end
    return F
end

------------------------------------------------------------------------
-- Choosing the theme: what the tale is about
------------------------------------------------------------------------
-- Serious verdicts can make someone the centre of a cautionary tale, weighted by how much their conduct mattered;
-- most tellings still belong to someone else. Ordinary warnings only with the record behind them, and rarely.
function Plan:negativeTheme(F)
    if self.noVotes then return nil end
    local o, forced = self.opts or {}, false
    if o.form == "cautionary" or o.form == "tragedy" then forced = true end
    local cands = {}
    local function add(key, idea, p, chance) cands[#cands + 1] = { key = key, idea = idea, central = p, chance = chance, negative = true } end
    if self.forceNegative then forced = true end
    for _, p in ipairs(F.serious or {}) do
      if not (self.forceNegative and p ~= self.forceNegative) then
        local fallen = p.history and p.history.favorable > 0 and p.history.serious == 0
        if p == F.deserter then
            local chance = (F.unfinished and p.confirmed and 0.5) or (F.unfinished and 0.35) or 0.25
            add(fallen and "fallen" or "abandonment", fallen and "trustLost" or "loyalty", p, chance)
        else
            add(fallen and "fallen" or (p.top and "flawedChampion" or "villain"), fallen and "trustLost" or "conduct", p, 0.25)
        end
      end
    end
    if F.reckless and not self.forceNegative then add("reckless", "folly", F.reckless, 0.10) end
    if F.unkept and not self.forceNegative then add("unkept", "word", F.unkept, 0.10) end
    table.sort(cands, function(a, b) return a.chance > b.chance end)
    local c = cands[1]
    if not c then return nil end
    if forced or self.r() < c.chance then return c end
    return nil
end

local CARD_THEME = { pharmacy = { "preparation", "preparation" }, windfury = { "lending", "lending" } }
function Plan:focusedTheme(F)
    local o = self.opts or {}
    local function forcedNegative(p)
        self.forceNegative = p
        local t = self:negativeTheme(F)
        self.forceNegative = nil
        return t
    end
    local function personTheme(p)
        if p.serious and not self.noVotes then return forcedNegative(p) end
        if F.redeemed == p then return { key = p.history.since >= 2 and "redeemed" or "firstStep", idea = p.history.since >= 2 and "trustRenewed" or "firstStep", central = p, turn = "redeem" } end
        if F.hybridBoth == p then return { key = "hybrid", idea = "balance", central = p } end
        -- (0.38: a player's telling is about who they were to the company; their Windfury or their remedies belong
        -- to the card's telling, so the two don't tell the same story)
        local best
        local OWN_TELLING = { pharmacy = true, windfury = true }
        for _, c in ipairs(self.run.cards or {}) do
            if c.who == p.n and not OWN_TELLING[c.c] and (not best or (c.q or 1) > (best.q or 1)) then best = c end
        end
        return { key = "portraitOf", idea = "character", central = p, turn = best and "deed" or nil, deedCard = best }
    end
    if o.card and o.card.c then
        local c = o.card
        local holder = c.who ~= "group" and F.people[c.who] or nil
        if c.c == "comeback" or c.c == "barely" then
            if F.comeback then return { key = "thirdAttempt", idea = "resolve", turn = "comeback" } end
            if F.reversal then return { key = "reversal", idea = "resolve", turn = "reversal" } end
        end
        local ct = CARD_THEME[c.c]
        if ct and holder then return { key = ct[1], idea = ct[2], central = holder, deedCard = c } end
        return { key = holder and "portraitOf" or "deed", idea = holder and "character" or "deed", central = holder, turn = "deed", deedCard = c }
    end
    if o.vote and o.vote.pug and F.people[o.vote.pug] then
        local p = F.people[o.vote.pug]
        local info = TS.VOTE_INFO[o.vote.v or ""] or {}
        if info.tier == "serious" or p.serious then return forcedNegative(p) or personTheme(p) end
        if info.tier == "warning" then
            if o.vote.v == "Reckless" and p.deaths >= 3 then return { key = "reckless", idea = "folly", central = p, negative = true } end
            if o.vote.v == "Oathbreaker" and p.left then return { key = "unkept", idea = "word", central = p, negative = true } end
            return { key = "reputationWarn", idea = "reputationWarn", central = p, turn = "reputation", vote = o.vote.v }
        end
        return { key = "reputation", idea = "reputation", central = p, turn = "reputation", vote = o.vote.v }
    end
    local subj = o.subject
    if not subj then return nil end
    if subj == "dungeon" then return { key = "place", idea = "place" } end
    if subj == "ensemble" then self.noCentral = true return nil end
    local one = subj:match("^individual:(.+)$")
    if one and F.people[one] then return personTheme(F.people[one]) end
    local a, b = subj:match("^pair:(.+)%+(.+)$")
    if a and F.people[a] and F.people[b] then return { key = "partnership", idea = "partnership", central = F.people[a], partner = F.people[b] } end
    return nil
end

function Plan:positiveTheme(F)
    local cands, total = {}, 0
    local function add(key, idea, w, extra)
        if w <= 0 then return end
        local t = extra or {}
        t.key, t.idea, t.w = key, idea, w
        cands[#cands + 1] = t
        total = total + w
    end
    local L = self.clib.themes or {}
    local function w(key, base) return base * (L[key] or 1) end
    if F.comeback then add("thirdAttempt", "resolve", w("thirdAttempt", 3), { turn = "comeback" }) end
    if F.reversal and not F.comeback then add("reversal", "resolve", w("reversal", 1.5), { turn = "reversal" }) end
    if F.deserter or F.leftQuietly then add("strength", "remaining", w("strength", 2), { turn = F.deserter and "departure" or "leaving" }) end
    if F.deaths >= 3 and F.kills > 0 then add("endurance", "endurance", w("endurance", 1.5), { turn = F.faller and "falls" or nil }) end
    if F.hybridBoth then add("hybrid", "balance", w("hybrid", 2.5), { central = F.hybridBoth }) end
    if F.prepared then add("preparation", "preparation", w("preparation", F.prepared.consum >= 6 and 2 or 1), { central = F.prepared }) end
    if F.wf and F.wfTop then add("lending", "lending", w("lending", 2), { central = F.wf }) end
    if F.unfinished and F.kills > 0 then add("unfinished", "unfinished", w("unfinished", 2.5), {}) end
    if F.redeemed then
        local firm = F.redeemed.history.since >= 2
        add(firm and "redeemed" or "firstStep", firm and "trustRenewed" or "firstStep", w("redeemed", 3), { central = F.redeemed, turn = "redeem" })
    end
    -- quiet stories: no drama needed, none manufactured
    local calm = F.deaths <= 1 and F.wipes == 0 and not F.unfinished
    if not F.recorded then calm = F.wipes == 0 and not F.unfinished end
    if F.visits >= 3 and calm and not F.firstFinish then add("familiarity", "familiarity", w("familiarity", 3), { quiet = true }) end
    if F.firstFinish then add("closure", "closure", w("closure", 4), { quiet = calm }) end
    if F.guild >= 3 and calm then add("companionship", "companionship", w("companionship", 2), { quiet = true }) end
    if F.deathless and (F.record or (F.duration > 0 and F.duration < 3600)) then add("efficiency", "efficiency", w("efficiency", 2), { quiet = true }) end
    if (F.visits == 1 or F.strangers >= 2) and not F.unfinished then add("discovery", "discovery", w("discovery", F.visits == 1 and 1.4 or 0.9), { quiet = calm }) end
    if F.deed then add("deed", "deed", w("deed", 2), { central = F.people[F.deed.who], turn = "deed" }) end
    if F.kills > 0 then add("work", calm and "work" or "workHard", w("work", calm and 1 or 0.6), { quiet = calm }) end
    if #cands == 0 then add("work", "work", 1, { quiet = true }) end
    local roll = self.r() * total
    for _, c in ipairs(cands) do
        roll = roll - c.w
        if roll <= 0 then return c end
    end
    return cands[#cands]
end

------------------------------------------------------------------------
-- Form and approach
------------------------------------------------------------------------
local FORMS = {
    -- (0.39) the adventure: setting and company, the way through the dungeon, who did what, the end. A run needs no
    -- conflict for this one; a comeback or a departure, when there is one, finds its place in the fourth passage
    adventure  = { { "open", "setting", "company" }, { "adventure" }, { "develop", "deeds" }, { "turn", "consequence" }, { "close" } },
    tale       = { { "open", "setting" }, { "company", "develop" }, { "adventure" }, { "turn", "consequence", "deeds" }, { "close" } },
    -- (0.45.1) the short forms tell one incident, chosen first and carried from the hook to the ending
    anecdote   = { { "sfHook", "sfPlace" }, { "sfAct", "sfChange" }, { "sfClose" } },
    -- (0.40) a standard-length military account also walks the ground and reports the deeds
    military   = { { "open", "setting" }, { "forces" }, { "engagements", "turn" }, { "deeds" }, { "assessment", "close" } },
    portrait   = { { "open" }, { "portrait" }, { "company", "turn" }, { "adventure" }, { "close" } },
    fellowship = { { "open", "setting" }, { "bonds" }, { "adventure" }, { "develop", "turn", "deeds" }, { "close" } },
    chronicle  = { { "open", "setting" }, { "company" }, { "adventure" }, { "develop", "deeds" }, { "turn", "consequence" }, { "close" } },
    lament     = { { "open", "setting" }, { "whatWas" }, { "adventure" }, { "loss", "consequence", "deeds" }, { "close" } },
    tragedy    = { { "open", "setting" }, { "whatWas" }, { "adventure" }, { "loss", "consequence" }, { "close" } },
    cautionary = { { "open" }, { "gift", "failing" }, { "adventure" }, { "remained", "consequence" }, { "close" } },
    satire     = { { "sfHook" }, { "sfSetup" }, { "sfContra", "sfOutcome" }, { "sfReverse" } },
}
TS.COMPOSE_FORMS = FORMS

function Plan:chooseForm(T, F)
    local want = self.opts and self.opts.form
    -- a telling about one person is most often their portrait
    if not want and T.central and (T.key == "portraitOf" or T.key == "reputation" or T.key == "reputationWarn") and self.r() < 0.6 then return "portrait" end
    if not want and T.key == "partnership" then return "fellowship" end
    if want and FORMS[want] then
        if want == "cautionary" and not T.negative then want = nil end
        if want == "tragedy" and not (T.negative or F.unfinished or F.deaths >= 3) then want = nil end
        if want == "lament" and F.deaths == 0 and F.wipes == 0 and not F.unfinished then want = nil end
        if want == "fellowship" and F.guild < 2 and T.key ~= "partnership" then want = nil end
        if want then return want end
    end
    local weights = {}
    for k, v in pairs(self.clib.forms or { tale = 1 }) do weights[k] = v end
    if T.negative then
        weights.cautionary = 4
        if T.key == "fallen" or F.unfinished then weights.tragedy = 1.5 end
        weights.fellowship, weights.portrait = nil, nil
    else
        weights.cautionary, weights.tragedy = nil, nil
        if T.central then weights.portrait = (weights.portrait or 0.5) + 0.5 else weights.portrait = nil end
        if F.guild < 2 then weights.fellowship = nil end
        if T.quiet then weights.lament = nil end
        if not (F.deaths >= 3 or F.unfinished) then weights.lament = nil end
    end
    if F.kills == 0 then weights.military, weights.chronicle = nil, nil end
    -- (0.39) the adventure is the foundation of a standard tale: about as likely as all the other forms together
    if F.kills >= 2 and not T.negative then
        local others = 0
        for k, v in pairs(weights) do if FORMS[k] then others = others + v end end
        weights.adventure = math.max(1.5, others * 1.2)
    end
    -- a telling the player asked to follow someone stays with them: no muster roll or list of engagements
    if self.opts.subject or self.opts.card or self.opts.vote then
        weights.military, weights.chronicle, weights.adventure = nil, nil, nil
        -- (0.38) and no lament or tragedy: those are built around the run's losses, not around the subject
        if not T.negative then weights.lament, weights.tragedy = nil, nil end
    end
    -- (0.45.1) the short forms only for a narrator who tells them, about a run with an incident to carry one:
    -- anecdote 1, satire 0.5, otherwise never (a satire never picks or rides on a negative theme: its incidents
-- don't joke about a verdict, and a verdict shouldn't go untold under a joke); a telling that follows
    -- someone stays a full telling
    local own = self.clib.forms or {}
    local followed = self.opts.subject or self.opts.card or self.opts.vote
    weights.anecdote = ((own.anecdote or 0) > 0 and not followed and #self:shortIncidents("anecdote", F) > 0) and 1 or nil
    weights.satire = ((own.satire or 0) > 0 and not followed and not T.negative and #self:shortIncidents("satire", F) > 0) and 0.5 or nil
    local len = self.opts and self.opts.length
    -- (a brief telling asks for an anecdote; Compose checks it and tells a standard tale when it can't stand)
    if len == "short" or len == "brief" then return "anecdote" end
    if len == "chronicle" then weights.anecdote, weights.satire = nil, nil end
    -- (0.40) a standard tale of a run with a record to tell isn't cut to an anecdote
    if (not len or len == "standard") and F.kills >= 2 and F.recorded then weights.anecdote = nil end
    local total, keys = 0, {}
    for k, v in pairs(weights) do if FORMS[k] and v > 0 then keys[#keys + 1] = k; total = total + v end end
    table.sort(keys)
    if total == 0 then return "tale" end
    local roll = self.r() * total
    for _, k in ipairs(keys) do roll = roll - weights[k]; if roll <= 0 then return k end end
    return keys[#keys]
end

-- how the tale opens: through a person, through the outcome, through the narrator's idea, through history,
-- through a contrast the record holds, or the way a story is told across a table
function Plan:chooseApproach(T, F)
    local ok = { outcome = true, reflective = true }
    -- a tale about the company can still open through one of its people
    if not T.central and not T.quiet and not self.noCentral then
        local feat = {}
        for _, p in pairs({ F.healer, F.tank, F.topDmg }) do if p and not p.serious then feat[#feat + 1] = p end end
        if #feat > 0 then self.featured = feat[self.r(#feat)] end
    end
    if T.central or self.featured then ok.character = true end
    -- a telling the player asked to follow someone opens through them, most of the time
    if T.central and (self.opts.subject or self.opts.card or self.opts.vote) and self.r() < 0.6 then return "character" end
    if F.visits >= 2 or F.growth or #F.old > 0 or (T.central and T.central.history) then ok.historical = true end
    if F.firstFinish then ok.historical = (ok.historical and 3) or 3 end
    if self:contrastPair(T, F) then ok.contrast = true end
    local focusAsked = self.opts.subject or self.opts.card or self.opts.vote
    if focusAsked and T.central then
        if not (T.central.history or (F.growth and F.growth.p == T.central)) then ok.historical = nil end
        if T.key ~= "hybrid" then ok.contrast = nil end
    end
    local voice = self.narrator and self.narrator.voice or ""
    if voice == "tavern" or voice == "gossip" or voice == "cynic" or voice == "bard" or self.cform == "anecdote" or self.cform == "satire" then ok.anecdotal = true end
    local weights = self.clib.approach or {}
    local total, keys = 0, {}
    local function boost(k) return type(ok[k]) == "number" and ok[k] or 1 end
    for k in pairs(ok) do
        local wt = (weights[k] or 1) * boost(k)
        if self.lastApproach and self.lastApproach == k then wt = wt * 0.3 end
        keys[#keys + 1] = k; total = total + wt
    end
    table.sort(keys)
    local roll = self.r() * total
    for _, k in ipairs(keys) do
        roll = roll - ((weights[k] or 1) * boost(k) * ((self.lastApproach == k) and 0.3 or 1))
        if roll <= 0 then return k end
    end
    return keys[#keys]
end

-- the contrast the record can actually support for this theme
function Plan:contrastPair(T, F)
    if T.negative and T.central and (F.comeback or F.reversal) then return "perseveranceConduct" end
    if T.negative and T.central and T.central.top then return "giftConduct" end
    if T.key == "hybrid" then return "twoSides" end
    if self:preparedContrast(F) then return "preparedFaller" end
    if F.comeback and F.unfinished then return "victoryUnfinished" end
    if F.deserter and (F.comeback or F.reversal) then return "perseveranceConduct" end
    return nil
end

-- the prepared and the fallen as a contrast: only when the record shows the prepared one fell far less
function Plan:preparedContrast(F)
    return F.prepared and F.faller and F.prepared ~= F.faller and F.faller.consumKnown and F.prepared.deaths * 2 <= F.faller.deaths
end

------------------------------------------------------------------------
-- The tale's center (0.38): what makes this telling worth hearing, and what the big shared events
-- (a departure, a comeback) are allowed to do in it
------------------------------------------------------------------------
-- events a theme owns: told in full. Anything else the run holds is context, said once or not at all
local OWNS = {
    thirdAttempt = { comeback = true }, reversal = { comeback = true }, endurance = { comeback = true, falls = true },
    strength = { departure = true, comeback = true }, unfinished = { comeback = true, departure = true },
    abandonment = { departure = true }, fallen = { departure = true },
}
-- the relationship each theme is about (its interpretation is the one the narrator gives)
local THEME_REL = { preparation = "preparation", lending = "lending", hybrid = "balance", companionship = "companions",
    discovery = "strangers", familiarity = "familiar", efficiency = "clean", work = "clean", thirdAttempt = "escalation",
    unfinished = "escalation", endurance = "ironyHealer" }

function Plan:chooseCenter(T, F)
    local o = self.opts or {}
    self.focusMode = (o.card and o.card.c and "card") or (o.vote and o.vote.pug and "vote") or (o.subject and o.subject:find("^individual:") and "subject")
        or (o.subject and o.subject:find("^pair:") and "pair") or nil
    if not T.central then self.focusMode = nil end
    local own = {}
    for k in pairs(OWNS[T.key] or {}) do own[k] = true end
    if T.negative and T.central and T.central == F.deserter then own.departure = true end
    if T.turn == "departure" then own.departure = true end
    self.owned = own
    -- what a shared event means in this telling: survival for a healer's, endurance for a tank's, strength for the wind's
    local c, fn = T.central, nil
    if c and not T.negative then
        if T.key == "preparation" then fn = "supply"
        elseif T.key == "lending" then fn = "strength"
        elseif T.key == "reputation" or T.key == "reputationWarn" then fn = "word"
        elseif T.key == "partnership" then fn = "pair"
        elseif c == F.healer or (T.key == "hybrid" and self:hybridLean(c) == "heal") then fn = "survival"
        elseif T.key == "hybrid" then fn = "strength"
        elseif c == F.tank then fn = "endurance"
        else fn = "fight" end
    end
    self.cfn = fn
end
function Plan:owns(ev) return self.owned and self.owned[ev] end

-- which side of a hybrid this run actually leaned on: "heal", "fight", or "both" when neither dominated
function Plan:hybridLean(p)
    local F = self.cfacts
    local party, top = 0, 0
    for _, o in ipairs(F.list) do party = party + o.heal; top = math.max(top, o.dmg) end
    local healShare = party > 0 and p.heal / party or 0
    local fightShare = top > 0 and math.max(p.dmg / top, (p.wf or 0) / top) or 0
    if healShare >= 0.4 and fightShare >= 0.6 then return "both" end
    if healShare >= 0.4 then return "heal" end
    return "fight"
end

------------------------------------------------------------------------
-- Writing: lines from the narrator's library, filled from the record
------------------------------------------------------------------------
local function poolOf(L, path)
    local node = L
    for part in path:gmatch("[^%.]+") do
        if type(node) ~= "table" then return nil end
        node = node[part]
    end
    if type(node) == "table" and node[1] then return node end
    return nil
end

-- a line for a slot: the narrator's own, else the common library's; nil if neither has one
function Plan:linesFor(path)
    local own, common = poolOf(self.clib, path), poolOf(TS.COMPOSE.common, path)
    if self.retellGuard and common then common = self:retellPool(common); if #common == 0 then common = nil end end
    -- the narrator's own lines most of the time; the common ones now and then, so a narrator with one or two lines
    -- for a slot doesn't say the same thing in every tale (ideas and payoffs stay the narrator's own)
    if own and common and not path:find("^idea%.") and not path:find("^payoff%.") and self.r() < 0.3 then self.cfromCommon = true return common end
    self.cfromCommon = (own == nil and common ~= nil)
    -- an idea or payoff the narrator has said in every recent tale gives way to the common ones now and then,
    -- so one line doesn't end every telling
    if own and common and (path:find("^idea%.") or path:find("^payoff%.")) then
        local recent, stale = TS.db.recent or {}, true
        for _, l in ipairs(own) do if not recent[(l:gsub("^!req:%S+%s+", ""))] then stale = false end end
        if stale then
            local both = {}
            for _, l in ipairs(own) do both[#both + 1] = l end
            for _, l in ipairs(common) do both[#both + 1] = l end
            return both
        end
    end
    return own or common
end

-- the person tokens: [T] tank, [H] healer, [W] Windfury giver, [B] who it helped most, [X] the prepared,
-- [F] the most fallen, [K] the kicker, [C] the tale's central character, [A] [Y] a parallel pair; each with
-- pronouns ([THE] [THIS] [THIM]...). ([U] is who the wind helped most: [B] is the planner's final boss.)
function Plan:personTokens(F, extra)
    local t = extra or {}
    local function put(letter, p)
        if not p then return end
        local he, his, him = TS.Pronouns(p.m)
        t[letter] = p.first
        t[letter .. "HE"], t[letter .. "HIS"], t[letter .. "HIM"] = he, his, him
        t[letter .. "ID"] = self:ident(p.m)
        t[letter .. "CLASS"] = TS.PHRASES.classNames[p.class or ""] or "adventurer"
    end
    put("T", F.tank); put("H", F.healer); put("W", F.wf); put("U", F.wfTop); put("X", F.prepared)
    put("F", F.faller); put("K", F.kicker); put("C", self.ctheme and self.ctheme.central); put("G", F.topDmg)
    put("A", self.pairA); put("Y", self.pairB); put("Q", self.ctheme and self.ctheme.partner)
    t.KILLS = numWord(F.kills)
    t.VICTORIES = numWord(F.kills) .. (F.kills == 1 and " victory" or " victories")
    t.VICTORIESCAP = cap(t.VICTORIES)
    t.KILLSCAP = cap(numWord(F.kills))
    t.DEATHS = numWord(F.deaths)
    t.WIPES = numWord(F.wipes)
    t.VISIT = ordinal and ordinal(F.visits) or tostring(F.visits)
    t.VISITCAP = cap(t.VISIT)
    local adv = { "Once", "Twice", "Three times", "Four times", "Five times" }
    t.PREVTIMES = adv[F.unfinishedBefore or 0] or ((F.unfinishedBefore or 0) .. " times")
    t.PREVN = numWord(F.unfinishedBefore or 0)
    t.LEAD = self.lead and TS.first(self.lead) or nil
    if F.comeback or F.reversal then
        local b = F.comeback or F.reversal
        t.BOSS = b.name
        t.BWIPES = numWord(b.wipes)
        t.BWIPESCAP = cap(numWord(b.wipes))
        t.BTIMES = times(b.wipes)
        t.BTIMESCAP = cap(times(b.wipes))
        t.NTH = ordinal(b.wipes + 1)
    end
    if F.prepared then
        t.XN = numWord(F.prepared.consum)
        local by = F.prepared.m.stats and F.prepared.m.stats.consumBy
        if by then
            local kinds = {}
            for name, n in pairs(by) do kinds[#kinds + 1] = { name = name, n = n } end
            table.sort(kinds, function(a, b) return a.n > b.n or (a.n == b.n and a.name < b.name) end)
            local parts = {}
            for _, k in ipairs(kinds) do parts[#parts + 1] = numWord(k.n) .. " " .. k.name .. ((k.n > 1 and not k.name:find("s$")) and "s" or "") end
            t.XKINDS = H.joinList(parts)
        end
    end
    if F.deserter then t.DP = F.deserter.first end
    if self.ctheme and self.ctheme.vote then t.VOTE = self.ctheme.vote end
    if F.faller then t.FN = times(F.faller.deaths) end
    if F.kicker then t.KN = TS.FormatNumber(F.kicker.kicks) end
    return t
end

-- emit one sentence into the current paragraph, after the editor's checks (a repeat, the same opening word as
-- the sentence before, too many numbers in one paragraph); a slot with several lines gets another try
function Plan:emit(path, m, extra, given)
    self.allowConcept = path:find("^payoff") ~= nil
    self.cpath = path
    -- (0.45.1: given, the lines of a short form's chosen telling)
    local pool = given or self:linesFor(path)
    if not pool then self.cpath = nil return false end
    local fromCommon = (not given) and self.cfromCommon
    local tokens = self:personTokens(self.cfacts, extra and (function() local c = {} for k, v in pairs(extra) do c[k] = v end return c end)() or nil)
    local tries = math.min(4, #pool)
    self.gateSubject = m
    for attempt = 1, tries do
        local raw = self:pick(pool)
        if not raw then return false end
        local line = self:fill(raw, m or (self.ctheme.central and self.ctheme.central.m), tokens)
        if not line:find("%[%u+%]") then
            local ok, why = self:editorOK(line)
            -- the last try is kept for a weaker fault (the same opening word, one number too many), never for a
            -- repeated sentence or a repeated idea
            if ok or (attempt == tries and why ~= "repeat" and why ~= "concept" and why ~= "fragment" and why ~= "event" and why ~= "echo") then
                -- (a last try is kept for a weaker fault: the same opening word, a number too many, the rhythm)
                if not ok then self.editor.kept = self.editor.kept + 1 end
                self:append(line, path)
                if fromCommon and self.clibKey ~= "chronicler" then self.editor.common = self.editor.common or {}; table.insert(self.editor.common, path) end
                self.cpath = nil
                return true
            end
            self.editor[why] = (self.editor[why] or 0) + 1
        else
            self.editor.unfilled = (self.editor.unfilled or 0) + 1
        end
    end
    self.cpath = nil
    return false
end

-- a sentence written directly (from the record), through the same editor
function Plan:emitText(line, tag)
    if not line or line == "" then return false end
    self:append(line, tag or "text")
    return true
end

local function firstWord(s) return (s:gsub("[\1\2]", ""):match("^%W*(%w+)") or ""):lower() end
local function numbersIn(s) local n = 0 for _ in s:gsub("[\1\2]", ""):gmatch("%d[%d,]*") do n = n + 1 end return n end

-- One fact, one telling (0.38): the comeback boss and a departure are each told once. Later lines may only draw a
-- consequence from them (a consequence, the payoff, those who remained, the narrator's verdict)
local ATTEMPT_WORDS = { "attempt", "twice", "times", "defeat", "beat them", "beaten", "driven back", "drove them", "repelled",
    "turned them back", "threw them back", "thrown back", "failed", "try", "tries", "went in again", "back in" }
local LEAVE_WORDS = { "left", "leav", "desert", "abandon", "depart", "walked out", "gone", "empty place", "empty chair" }
local function eventsIn(self, plain)
    local F, ev = self.cfacts, {}
    if not F then return ev end
    local b = F.comeback or F.reversal
    -- (the comeback is told by a line that names the boss and the failed attempts; naming the boss alone, "the
    -- rhythm broke at...", only sets the scene for it)
    if b and plain:find(b.name, 1, true) then
        local low = plain:lower()
        for _, w in ipairs(ATTEMPT_WORDS) do if low:find(w, 1, true) then ev.comeback = true break end end
    end
    -- (0.39) the one who fell most: their falls are told once
    if F.faller and plain:find(F.faller.first, 1, true) then
        local low = plain:lower()
        for _, w in ipairs({ "fell", "falling", "falls", "died", "death" }) do if low:find(w, 1, true) then ev.falls = true break end end
    end
    if F.deserter and plain:find(F.deserter.first, 1, true) then
        local low = plain:lower()
        for _, w in ipairs(LEAVE_WORDS) do if low:find(w, 1, true) then ev.departure = true break end end
    end
    return ev
end
local function consequencePath(path)
    if not path then return false end
    return (path:find("^cons%.") or path:find("^payoff") or path:find("^remained") or path:find("^rem%.") or path == "verdict") and true or false
end

-- four words in a row already in the tale ("on their own feet") are an echo, whatever the idea is called
local function shingles(text)
    local w, set = {}, {}
    for word in text:lower():gsub("[\1\2]", ""):gmatch("[%a']+") do w[#w + 1] = word end
    for i = 1, #w - 3 do set[w[i] .. " " .. w[i + 1] .. " " .. w[i + 2] .. " " .. w[i + 3]] = true end
    return set
end
local ECHO_OK = { ["the company's work was"] = true }
function Plan:echoes(line)
    local told = self.cshingles or {}
    for sh in pairs(shingles(line)) do if told[sh] and not ECHO_OK[sh] then return true end end
    return false
end
function Plan:editorOK(line)
    local para = self.cpara
    local all = table.concat(para, " ")
    -- (0.45.1) a short form's linked beats call back to their own hook on purpose: no echo or event check for them
    local linked = self.cpath and self.cpath:find("^sf%.") ~= nil
    if not linked and self:echoes(line) then return false, "echo" end
    -- (0.39) one person, many lines: past three sentences about the same person alone, the old writer's material
    -- gives way to someone else
    if self.cpath == "adventure" or self.cpath == "deeds" then
        local who, n = nil, 0
        for _, p in ipairs(self.cfacts and self.cfacts.list or {}) do
            if line:find(p.first, 1, true) then who = p.first; n = n + 1 end
        end
        if n == 1 and (self.cperson or {})[who] and self.cperson[who] >= 3 then return false, "crowded" end
    end
    if not linked then
        local ev = eventsIn(self, line:gsub("[\1\2]", ""))
        self.ceventsTold = self.ceventsTold or {}
        for k in pairs(ev) do
            if self.ceventsTold[k] and not consequencePath(self.cpath) then return false, "event" end
        end
    end
    for _, p in ipairs(self.cparas) do if p:find(line, 1, true) then return false, "repeat" end end
    if all:find(line, 1, true) then return false, "repeat" end
    local plain = line:gsub("[\1\2]", "")
    local c = H.conceptOf(plain)
    if c and self.cconcepts[c] and not self.allowConcept then return false, "concept" end
    local _, wordsN = plain:gsub("%S+", "")
    if wordsN < 3 then return false, "fragment" end
    local prev = para[#para]
    if prev and firstWord(prev) == firstWord(line) and firstWord(line) ~= "" then return false, "sameStart" end
    if numbersIn(all) + numbersIn(line) > 2 and numbersIn(line) > 0 then return false, "numbers" end
    -- rhythm: no more than two very short sentences in a row, unless short sentences are the narrator's voice
    if not (self.clib and self.clib.clipped) then
        local function shortRun(text, fromEnd)
            local sents = {}
            for sentence in (text .. " "):gmatch("(.-[%.!%?][\"']?)%s+") do sents[#sents + 1] = sentence end
            local n = 0
            local a, b, step = 1, #sents, 1
            if fromEnd then a, b, step = #sents, 1, -1 end
            for i = a, b, step do
                local _, w = sents[i]:gsub("%S+", "")
                if w < 6 then n = n + 1 else break end
            end
            return n, #sents
        end
        local tail = shortRun(all, true)
        local head, count = shortRun(plain, false)
        if head > 0 and tail + head > 2 then return false, "rhythm" end
    end
    return true
end

function Plan:append(line, tag)
    line = line:gsub("%s+", " "):gsub("^%s+", ""):gsub("%s+$", "")
    if not line:find("[%.!%?\"']$") then line = line .. "." end
    line = line:gsub("^(%l)", string.upper)
    line = TS.TheyAgree(line)
    self.cpara[#self.cpara + 1] = line
    self.cshingles = self.cshingles or {}
    for sh in pairs(shingles(line)) do self.cshingles[sh] = true end
    self.cperson = self.cperson or {}
    for _, p in ipairs(self.cfacts and self.cfacts.list or {}) do
        if line:find(p.first, 1, true) then self.cperson[p.first] = (self.cperson[p.first] or 0) + 1 end
    end
    if self.inClose and (tag == "verdict" or tag:find("^payoff") or tag == "remained") then self.editor.endings = (self.editor.endings or 0) + 1 end
    self.ceventsTold = self.ceventsTold or {}
    for k in pairs(eventsIn(self, line:gsub("[\1\2]", ""))) do self.ceventsTold[k] = true end
    self.cset[tag] = true
    local c = H.conceptOf(line:gsub("[\1\2]", ""))
    if c then self.cconcepts[c] = true end
end
function Plan:paragraphBreak()
    if #self.cpara > 0 then
        self.cparas[#self.cparas + 1] = table.concat(self.cpara, " ")
        self.cpara = {}
    end
end
-- something set up earlier that a later passage may pay off ("loyalty raised", "Stinky introduced through his potions")
function Plan:setup(key) self.csetups[key] = true end
function Plan:mentioned(text)
    local all = table.concat(self.cparas, " ") .. " " .. table.concat(self.cpara, " ")
    return all:gsub("[\1\2]", ""):find(text, 1, true) ~= nil
end
function Plan:wasSetUp(key) return self.csetups[key] end

------------------------------------------------------------------------
-- The beats
------------------------------------------------------------------------
local Beat = {}
TS.COMPOSE_BEATS = Beat

function Beat.open(self, T, F)
    local a, idea = self.capproach, T.idea
    -- (0.45.8) a visiting or rival voice begins with how the news reached them
    if self.retellOver and self.np and type(self.np.open) == "table" and self.np.open[1] then
        local pool, told = self.np.open, false
        for _ = 1, math.min(3, #pool) do
            local line = self:fill(self:pick(pool))
            if line ~= "" and not line:find("%[%u+%]") and self:appendForeign({ whole = line }, "open.retell") > 0 then told = true break end
        end
        self.retellOpenTold = told
    end
    -- now and then the place first, then what the narrator makes of it (scene before moral)
    if (a == "reflective" or T.key == "place") and self:sceneLine("open") then self:setup("scene") end
    if a == "reflective" then
        self:emit("idea." .. idea)
        self:setup("idea")
        self:emit("enter." .. ((T.quiet and F.recorded) and "quiet" or "plain"))
    elseif a == "character" then
        local kind = (T.negative and "negative") or (T.key == "hybrid" and "hybrid") or (T.key == "preparation" and "prepared")
            or (T.key == "lending" and "lending") or (T.key == "redeemed" or T.key == "firstStep") and "returning"
            or ((T.key == "reputation" or T.key == "reputationWarn") and "reputation") or (T.central == F.tank and "tank")
            or (T.central == F.healer and "healer") or ((T.deedCard or (F.deed and F.deed.who == T.central.n)) and "deed") or "plain"
        self:emit("open.character." .. kind)
        if T.negative then self:negativeColour(T.central) end
        self:setup("central")
        self:emit("enter.plain")
    elseif a == "outcome" then
        local shape = (F.unfinished and F.kills > 0 and "unfinished") or (F.kills == 0 and "nothing") or (F.comeback and "comeback")
            or (F.deathless and "clean") or (F.recorded and (F.deaths >= 3 or F.wipes >= 1) and "costly") or "plain"
        if T.negative and F.unfinished then shape = "unfinishedNegative" end
        self:emit("open.outcome." .. shape)
        self:setup("outcomeFirst")
    elseif a == "historical" then
        local shape = (F.firstFinish and "firstFinish") or (T.central and T.central.history and (T.negative and "fallen" or "returning")) or ((T.key == "familiarity" or T.key == "companionship") and F.visits >= 2 and "again")
            or (F.growth and "growth") or (#F.old > 0 and "oldFriends") or "again"
        self:emit("open.historical." .. shape, F.growth and F.growth.p.m or nil, { GROWN = F.growth and F.growth.p.first or "", OLD = F.old[1] and F.old[1].first or "" })
        self:setup("history")
    elseif a == "contrast" then
        local pair = self:contrastPair(T, F)
        self:emit("open.contrast." .. pair)
        self:setup("contrast")
    elseif a == "anecdotal" then
        local shape = (T.negative and "negative") or (T.quiet and "quiet") or (F.comeback and "comeback") or (F.prepared and "prepared") or "plain"
        self:emit("open.anecdotal." .. shape)
    end
end

-- the dungeon's own atmosphere (TS.MOTIFS: open / middle / any), at most once per kind; for "place" tellings, always
function Plan:sceneLine(kind)
    local mo = TS.MOTIFS and TS.MOTIFS[self.canon or ""] or (TS.MOTIFS and TS.MOTIFS[self.run.dungeon or ""])
    if not mo or not mo[kind] or self.cset["motif." .. kind] then return false end
    if self.ctheme.key ~= "place" and self.r() > 0.45 then return false end
    local pool = mo[kind]
    if type(pool) == "string" then pool = { pool } end
    local line = self:fill(self:pick(pool))
    if line:find("%[%u+%]") or not self:editorOK(line) then return false end
    self:append(line, "motif." .. kind)
    return true
end

-- who someone is, told through what this run asked of them: a hybrid's chapter (mostly healing, mostly fighting,
-- or both), a spec's or class's own imagery, or their people's tie to this place
function Plan:identityLine(p, why)
    if not p or self.cset["identity:" .. p.n] then return false end
    local I = TS.IDENTITY
    local pool
    local named = false
    if p.hybrid and not self:mentioned(p.hybrid) and self.cfacts.recorded then
        -- the hybrid's name first, so the reader knows what the two halves are
        named = self:emit("identity.hybridName", p.m)
    end
    -- (a card's telling names who they are and moves on to the deed)
    if why == "brief" and named then self.cset["identity:" .. p.n] = true return true end
    if p.hybrid then
        local key = (p.class or "") .. ":" .. p.hybrid
        local modes = I.HYBRID_MODE and I.HYBRID_MODE[key]
        local F = self.cfacts
        -- (0.38: by what the run actually leaned on; both sides together only when neither dominated)
        local lean = self:hybridLean(p)
        if lean == "both" and self:hybridBoth(p.n) then pool = I.HYBRID[key] end
        if not pool and modes then pool = (lean ~= "fight" and modes.heal) or modes.fight or modes.heal end
        if not pool and self:hybridBoth(p.n) then pool = I.HYBRID[key] end
    end
    -- (with nothing recorded, no line about how someone fought: only who they are, through their people's tie to the place)
    if not self.cfacts.recorded then
        local race = p.m.race and TS.RACE_PLACES[p.m.race] and TS.RACE_PLACES[p.m.race][self.canon or ""]
        if not race then return false end
        pool = type(race) == "string" and { race } or race
    end
    if not pool and why ~= "role" then
        local race = p.m.race and TS.RACE_PLACES[p.m.race] and TS.RACE_PLACES[p.m.race][self.canon or ""]
        if race and self.r() < 0.5 then pool = type(race) == "string" and { race } or race end
    end
    if not pool then
        local spec = I.SPEC[(p.class or "") .. ":" .. tostring(p.hybrid or p.spec or "")]
        local cl = I.CLASS[p.class or ""]
        pool = (spec and spec.damage) or (cl and cl.damage)
    end
    if not pool then if named then self.cset["identity:" .. p.n] = true end return named end
    local line = self:fill(self:pick(pool), p.m, self:personTokens(self.cfacts))
    if line:find("%[%u+%]") or not self:editorOK(line) then if named then self.cset["identity:" .. p.n] = true end return named end
    self:append(line, "identity")
    self.cset["identity:" .. p.n] = true
    return true
end

-- a deed, told as what happened (the card is the keepsake; the tale tells the deed)
function Plan:deedLine(c)
    if not c then return false end
    local family = c.c:match("^(%a+)%d$") or c.c
    local pool = self:linesFor("deed." .. c.c) or self:linesFor("deed." .. family)
    if not pool then
        -- an older card line, if it doesn't lean on the stat string
        pool = {}
        for _, x in ipairs(TS.CARD_LINES[c.c] or {}) do if not x:find("[ST]", 1, true) then pool[#pool + 1] = x end end
        if #pool == 0 then return false end
    end
    local who = c.who ~= "group" and self.members[c.who] or nil
    local ST = (c.st or ""):gsub("^%d[%d,]*%s", function(n) return n end)
    for _ = 1, math.min(3, #pool) do
        local raw = self:pick(pool)
        local comic = raw:find("^!c ")
        raw = raw:gsub("^!c ", "")
        if comic and (self.opts.tone == "solemn" or (self.np and self.np.serious)) then raw = nil end
        if not raw then break end
        local line = self:fill(raw, who, self:personTokens(self.cfacts, { ST = c.st and c.st:lower() or "" }))
        if not line:find("%[%u+%]") and line ~= "" and self:editorOK(line) then
            self:append(line, "deed")
            return true
        end
    end
    return false
end

-- the colour a spec or hybrid gives to a negative portrait, and the narrator's own judgment of it
function Plan:negativeColour(p)
    if not p or self.cset.negColour then return end
    local key = (p.class or "") .. ":" .. tostring(p.hybrid or p.spec or "")
    local pool = TS.COMPOSE.neg.spec[key] or TS.COMPOSE.neg.class[p.class or ""]
    if pool then
        local line = self:fill(self:pick(pool), p.m, self:personTokens(self.cfacts))
        if self:editorOK(line) then self:append(line, "negColour") end
    end
end

function Beat.company(self, T, F)
    if self.companyDone then return end
    self.companyDone = true
    -- a place they keep coming back to is part of the story
    if F.firstFinish and not self:wasSetUp("history") then
        if self:emit("open.historical.firstFinish") then self:setup("history") end
    elseif F.visits >= 3 and not self:wasSetUp("history") then self:emit("open.historical.again"); self:setup("history") end
    -- introduce people through what they did, linked to each other; not a roster
    local told = {}
    local function mark(p) if p then told[p.n] = true end end
    -- the central character, shown through who they are and what this run asked of them (never announced)
    if T.central and not T.negative and T.key == "hybrid" and self.r() < 0.6 then
        -- a hybrid's two halves are named before they are shown
        self:emit("intro.hybrid")
        self:identityLine(T.central)
    elseif T.central and not T.negative and T.key ~= "preparation" then
        self:identityLine(T.central, self.focusMode == "card" and "brief" or nil)
    elseif T.central and T.key == "preparation" and not self:wasSetUp("central") and not self.cset["rel.preparation"] then
        self:emit("intro.prepared", T.central.m); self:setup("prepared")
    end
    if T.central then mark(T.central) end
    self:windSharedLine()
    local focused = self.focusMode ~= nil
    local c = T.central
    local inPair = c and (c == F.tank or c == F.healer or c == F.wf or c == F.wfTop)
    -- (a telling that follows one person names the company's arrangement only when that person is part of it)
    if focused and not inPair then
        -- nothing: the company is context here
    elseif F.tank and F.healer and F.tank ~= F.healer then
        if F.wf and F.wfTop and F.wf == F.healer and F.wfTop ~= F.tank then self:emit("rel.complement.tankHealerWind")
        elseif F.wf and F.wfTop and F.wf ~= F.healer and F.wfTop ~= F.tank and F.wfTop ~= F.healer then self:emit("rel.complement.tankHealerLend")
        elseif F.wf and F.wfTop and F.wf ~= F.healer and F.wfTop == F.tank then self:emit("rel.complement.tankHealerLendTank")
        else self:emit("rel.complement.tankHealer") end
        mark(F.tank); mark(F.healer); if F.wf then mark(F.wf) end; if F.wfTop then mark(F.wfTop) end
        self:setup("complement")
        -- (0.40) one of them, if the run asked them for something other than their training
        if not focused and not self:contrastLine(F.healer, "heal") then self:contrastLine(F.tank, "tank") end
    elseif F.wf and F.wfTop then
        self:emit("rel.complement.lend"); mark(F.wf); mark(F.wfTop)
    elseif F.tank then
        self:emit("rel.single.tank"); mark(F.tank)
    elseif F.healer then
        self:emit("rel.single.healer"); mark(F.healer)
    end
    -- the leading damage, in its own class or spec voice, if not already told
    if F.topDmg and not told[F.topDmg.n] and not F.topDmg.serious and not focused then
        if not self:identityLine(F.topDmg, "role") then self:emit("rel.single.damage", F.topDmg.m) end
        mark(F.topDmg)
    end
    -- strangers the guild voted on are painted by the vote (two at most, the rest stay plain)
    local painted = 0
    for _, p in ipairs(F.list) do
        if not focused and painted < 2 and p.pug and not p.serious and #p.votes.praise > 0 and #p.votes.warn > 0 and T.central ~= p
            and self:emit("rep.mixed", p.m, { PRAISE = self:voteWords(p, p.votes.praise), WARN = self:voteWords(p, p.votes.warn) }) then
            painted = painted + 1
            told[p.n] = true
        elseif not focused and painted < 2 and p.pug and not p.serious and (#p.votes.praise > 0 or #p.votes.warn > 0) and T.central ~= p then
            if self:reputationLine(p) then painted = painted + 1; mark(p) end
        end
    end
    -- someone the guild judged seriously, in a tale that isn't about them: the skill acknowledged once, against the conduct
    -- (0.38) when the tale owns the departure, the turn tells it, with the company's judgment; otherwise it is
    -- context: the guild's verdict, once. A telling that follows someone else leaves it to its own function line
    if not T.negative and not focused then
        for _, p in ipairs(F.serious or {}) do
            if not (p == F.deserter and self:owns("departure")) then
                if self:reputationLine(p, "rep.judged") then mark(p) end
            else
                local pool = TS.IDENTITY.CONDUCT[self.narratorKey or ""] or TS.IDENTITY.CONDUCT[self.clibKey or ""] or TS.IDENTITY.CONDUCT.default
                if self.retellPool then pool = self:retellPool(pool); if #pool == 0 then pool = TS.IDENTITY.CONDUCT.default end end
                local line = self:fill(self:pick(pool), p.m, { SKILL = self:skillWord(p) })
                if self:editorOK(line) then self:append(line, "conduct"); mark(p) end
            end
        end
    end
    -- remedies are introduced here only in a tale about them (elsewhere, one line in the passages that follow)
    if F.prepared and T.key == "preparation" and not told[F.prepared.n] and not F.prepared.serious then
        self:emit("intro.prepared", F.prepared.m); mark(F.prepared); self:setup("prepared")
    end
    self.ctold = told
    -- the rest, in one breath, after whatever passage follows has had its chance to name them
    local laterInGroup = false
    for _, b in ipairs(self.cgroup or {}) do if b == "develop" then laterInGroup = true end end
    if laterInGroup then self.restPending = true else self:restLine(T, F) end
end

-- Windfury shared between shamans (or nobody seen calling it): said exactly so, once, wherever the company is told
function Plan:windSharedLine()
    local F = self.cfacts
    if not F.windShared or self.cset.windShared then return end
    self.cset.windShared = true
    self:emit(F.windShared.names and "rel.windShared" or "rel.windUnknown", nil, { SHAMANS = F.windShared.names or "" })
end

-- (0.40) A sentence that opens with the name the last sentence opened or ended with ("...threw it at Brenna. Brenna
-- endured") takes the pronoun instead, when no one else of that pronoun was named in the sentence before.
-- Unknown sex keeps the name (no "they" guessed onto someone)
function Plan:easeNames(text)
    local byFirst = {}
    for n, m in pairs(self.members or {}) do byFirst[(TS.first(n):gsub("[\1\2]", ""))] = m end
    local sents, consumed = {}, 0
    for sent, gap in text:gmatch("([^%.!?]+[%.!?]+[\"']?)(%s*)") do sents[#sents + 1] = { sent, gap }; consumed = consumed + #sent + #gap end
    if #sents < 2 then return text end
    local function namesIn(t)
        local out = {}
        for w in t:gmatch("%f[%w][%u][%w']*") do local b = w:gsub("'s$", "") if byFirst[b] then out[#out + 1] = b end end
        return out
    end
    for i = 2, #sents do
        local prev, cur = sents[i - 1][1], sents[i][1]
        local lead = cur:match("^%s*\1?([%u][%w]*)")
        local m = lead and byFirst[lead]
        if m and (m.sex == 2 or m.sex == 3) then
            local pn = namesIn(prev)
            local opensOrEnds = prev:match("^%s*\1?([%u][%w]*)") == lead or pn[#pn] == lead
            local rival = false
            for _, other in ipairs(pn) do if other ~= lead and byFirst[other] and byFirst[other].sex == m.sex then rival = true end end
            if opensOrEnds and not rival then
                local he, his = (m.sex == 3) and "She" or "He", (m.sex == 3) and "Her" or "His"
                if cur:match("^%s*\1?" .. lead .. "\2?'s ") then cur = cur:gsub("^(%s*)\1?" .. lead .. "\2?'s ", "%1" .. his .. " ", 1)
                else cur = cur:gsub("^(%s*)\1?" .. lead .. "\2?", "%1" .. he, 1) end
                sents[i][1] = cur
            end
        end
    end
    local out = {}
    for _, p in ipairs(sents) do out[#out + 1] = p[1] .. p[2] end
    -- anything after the last sentence mark stays as it was
    return table.concat(out) .. text:sub(consumed + 1)
end

-- (0.40) Who someone is, set against what they actually did: a spec trained for one thing, a run that asked for
-- another. Woven into their contribution in one sentence (race, class, spec, the role, the deed), never a
-- separate roll call; once per tale. Only from the recorded spec and the role the record shows them in
local SPEC_ROLE = { Balance = "damage", Feral = "damage", Restoration = "heal", Holy = "heal", Discipline = "heal",
    Protection = "tank", Shadow = "damage", Elemental = "damage", Enhancement = "damage", Arms = "damage", Fury = "damage",
    Retribution = "damage" }
function Plan:contrastLine(p, role)
    if not p or not p.m or self.cset.contrast or p.hybrid or p.serious then return false end
    local spec = p.m.spec
    local natural = spec and SPEC_ROLE[spec]
    if not natural or natural == role then return false end
    -- (0.42) Feral is the bear's tree as much as the cat's: a Feral druid at the front is doing what the tree is for
    if spec == "Feral" and role == "tank" then return false end
    if self.cset["identity:" .. p.n] then return false end
    local race = p.m.race and (({ Scourge = "Forsaken", NightElf = "night elf" })[p.m.race] or p.m.race)
    local curses = (p.dispels or 0) >= 3 and " and lifting afflictions" or ""
    local key = "identity.contrast." .. role .. "_" .. (p.class or "") .. "_" .. spec
    if not self:linesFor(key) then key = "identity.contrast." .. role end
    local ok = self:emit(key, p.m, { SPEC = spec, RACE = race or "", CURSES = curses })
    if ok then self.cset.contrast = true; self.cset["identity:" .. p.n] = true end
    return ok
end

-- (0.40) Has the reader already met this companion? Named in a line the composer kept, or anywhere in the tale
-- so far (the boss walk and the deeds name people too). Someone already met is developed, never introduced again
function Plan:met(p)
    if not p then return false end
    if self.ctold and self.ctold[p.n] then return true end
    local said = table.concat(self.cparas or {}, " ") .. " " .. table.concat(self.cpara or {}, " ")
    -- (a first name carries the tale's name markers, \1Name\2: compared without them)
    local name = p.first and p.first:gsub("[\1\2]", "")
    return name ~= nil and name ~= "" and said:find("%f[%w]" .. name:gsub("%p", "%%%0") .. "%f[%W]") ~= nil
end

-- the guild's word for someone, as a whole sentence ("Then there was Velloran, whom the guild named the Grasping...")
function Plan:reputationLine(p, slot)
    if self.noVotes or not p then return false end
    -- (0.40) an introduction only for someone the reader hasn't met; otherwise the guild's words develop them
    if (slot == nil or slot == "rep.intro") and self:met(p) then
        local praise = p.votes and p.votes.praise or {}
        if #praise > 0 then
            return self:emit("rep.develop", p.m, { WORDS = self:voteWords(p, praise) })
        end
        slot = "rep.judged"
    end
    local vp = self:voteLineRaw(p.n)
    if not vp or vp == "" then return false end
    vp = self:attributeOnce(vp)
    return self:emit(slot or "rep.intro", p.m, { VP = vp })
end

-- those not yet named. The player is always in their own tale (through their class or spec, not a roll call);
-- others are named only when the record gives a reason (a vote, a card, a top place in something); a company
-- member with nothing recorded may go unnamed rather than be listed for completeness
function Plan:restLine(T, F)
    self.restPending = nil
    local told, rest = self.ctold or {}, {}
    local lead = F.people[self.lead or ""]
    if lead and not told[lead.n] and T.central ~= lead and not lead.serious then
        if self.focusMode then
            if self:emit(F.recorded and "lead.plain" or "lead.thin", lead.m) then told[lead.n] = true end
        elseif self:identityLine(lead) or self:emit(F.recorded and "lead.plain" or "lead.thin", lead.m) then told[lead.n] = true end
    end
    if self.focusMode then
        for _, p in ipairs(F.list) do told[p.n] = true end
        return
    end
    -- (0.39) nobody is invisible: someone the record gives no reason to name still gets who they are, in a line of
    -- their own (their race, their calling), never a list of names
    self.cflavor = 0
    local noted = {}
    for _, c in ipairs(self.run.cards or {}) do if c.who then noted[c.who] = true end end
    -- (0.41) a real share of the company's damage or healing is reason enough to be someone in the tale
    local dmgAll, healAll = 0, 0
    for _, p in ipairs(F.list) do
        dmgAll = dmgAll + (p.m.stats and p.m.stats.dmg or 0)
        healAll = healAll + (p.m.stats and p.m.stats.heal or 0)
    end
    for _, p in ipairs(F.list) do
        local st = p.m.stats or {}
        local share = (dmgAll > 0 and (st.dmg or 0) / dmgAll >= 0.2) or (healAll > 0 and (st.heal or 0) / healAll >= 0.4)
        local reason = noted[p.n] or #p.votes.praise > 0 or #p.votes.warn > 0 or p.consum >= 3 or p.kicks >= 5 or p.dispels >= 5 or share
        if not told[p.n] and not p.serious and T.central ~= p and reason then
            -- (0.38) named for the reason itself where there's a line for it, not as a name in a list
            local said = false
            if p == F.prepared and not self.cset["rel.preparation"] then said = self:emit("rel.preparation") end
            if not said and p.pug and (#p.votes.praise > 0 or #p.votes.warn > 0) then said = self:reputationLine(p) end
            -- (0.41) before a name in a list: who they are, through their calling or the ability they fought with
            if not said and (self.cflavor or 0) < 3 and self:identityLine(p, "role") then said = true; self.cflavor = (self.cflavor or 0) + 1 end
            if not said then
                local ability = TS.SignatureAbility(p.m) or (p.m.stats and (p.m.stats.heal or 0) > (p.m.stats.dmg or 0) and TS.SignatureAbility(p.m, "heal"))
                if ability then said = self:emit("rest.signature", p.m, { ABILITY = ability }) end
            end
            if said then told[p.n] = true else rest[#rest + 1] = p.first end
        elseif not told[p.n] and not p.serious and T.central ~= p and (self.cflavor or 0) < 3 and self:identityLine(p, "flavor") then
            told[p.n] = true
            self.cflavor = (self.cflavor or 0) + 1
        end
    end
    if #rest > 0 and #rest <= 3 then
        self:emit("others." .. (#rest == 1 and "one" or "many"), nil, { LIST = H.joinList(rest) })
    end
    for _, p in ipairs(F.list) do told[p.n] = true end
end

function Beat.develop(self, T, F)
    -- one or two relationships the record supports, chosen for this theme (not a fixed order)
    local rels = {}
    local function add(k, w) rels[#rels + 1] = { k = k, w = w } end
    if F.escalation then add("escalation", 2) end
    if self:preparedContrast(F) then add("contrastPrepared", 1.5) end
    -- remedies set up in the company's introduction are paid off here
    if F.prepared and not self.cset["rel.preparation"] and (T.key == "preparation" or self:wasSetUp("prepared")) then add("preparation", self:wasSetUp("prepared") and 8 or 2.5) end
    if F.kicker and F.dispeller and F.kicker ~= F.dispeller then add("parallelControl", 1.5) end
    if F.kicker and F.topDmg and F.kicker ~= F.topDmg and not F.kicker.serious and not (self.ctold or {})[F.topDmg.n] then add("parallelKickDamage", 1) end
    if F.growth and not self:wasSetUp("history") then add("growth", 0.7) end
    if F.visits >= 3 and not self:wasSetUp("history") then add("familiar", T.key == "familiarity" and 3 or 0.8) end
    if F.healer and F.healer.deaths >= 2 then add("ironyHealer", 1.2) end
    if F.hybridBoth and T.key == "hybrid" then add("balance", 4) end
    if F.wf and F.wfTop and T.key == "lending" and not self:wasSetUp("complement") then add("lending", 4) end
    if F.deathless and not T.negative then add("clean", T.quiet and 2 or 0.7) end
    if not F.recorded then add("unrecorded", 1.5) end
    if F.guild >= 3 and T.key == "companionship" then add("companions", 3) end
    if F.strangers >= 2 and T.key == "discovery" and F.recorded then add("strangers", 3) end
    if F.deed and T.key ~= "deed" then add("deed", 0.8) end
    local who0 = { preparation = { F.prepared }, contrastPrepared = { F.prepared, F.faller }, parallelControl = { F.kicker, F.dispeller },
        parallelKickDamage = { F.kicker, F.topDmg }, growth = { F.growth and F.growth.p }, ironyHealer = { F.healer }, balance = { T.central },
        lending = { F.wf, F.wfTop }, deed = { F.deed and F.people[F.deed.who] } }
    if self.focusMode then
        local keep = {}
        for _, r in ipairs(rels) do
            local involves = r.k == THEME_REL[T.key] or r.k == "unrecorded"
            for _, p in pairs(who0[r.k] or {}) do if p == T.central then involves = true end end
            if r.k == "preparation" and T.key ~= "preparation" then involves = false end
            if r.k == "contrastPrepared" then involves = false end
            if (self.focusMode == "card" or self.focusMode == "vote") and r.k ~= THEME_REL[T.key] and r.k ~= "unrecorded" then involves = false end
            if involves then keep[#keep + 1] = r end
        end
        rels = keep
    elseif T.key ~= "preparation" then
        -- remedies in a tale about something else: one line at most, and only now and then
        for _, r in ipairs(rels) do if r.k == "preparation" then r.w = 2 end end
    end
    local len = self.opts.length
    local n = ((self.cform == "anecdote" or self.cform == "satire" or len == "brief" or len == "short") and 1) or (len == "chronicle" and 3) or 2
    for _ = 1, n do
        local total = 0
        for _, r in ipairs(rels) do total = total + r.w end
        if total == 0 then break end
        local roll, pickd = self.r() * total, nil
        for i, r in ipairs(rels) do roll = roll - r.w; if roll <= 0 then pickd = i break end end
        local r = table.remove(rels, pickd or #rels)
        local extra = {}
        if r.k == "escalation" then extra.EASY = numWord(F.escalation.easy); extra.AT = F.escalation.at.name end
        if r.k == "parallelControl" then self.pairA, self.pairB = F.kicker, F.dispeller end
        if r.k == "parallelKickDamage" then self.pairA, self.pairB = F.kicker, F.topDmg end
        if r.k == "deed" then self:deedLine(F.deed); self.ctold = self.ctold or {}; self.ctold[F.deed.who] = true; r.done = true end
        if r.k == "growth" then extra.GROWN = F.growth.p.first end
        local who = { preparation = { F.prepared }, contrastPrepared = { F.prepared, F.faller }, parallelControl = { F.kicker, F.dispeller },
            parallelKickDamage = { F.kicker, F.topDmg }, growth = { F.growth and F.growth.p }, ironyHealer = { F.healer }, balance = { T.central },
            lending = { F.wf, F.wfTop }, deed = { F.deed and F.people[F.deed.who] } }
        if r.done then
            -- (told as a deed)
        elseif self:emit("rel." .. r.k, (r.k == "growth" and F.growth.p.m) or nil, extra) then
            self.ctold = self.ctold or {}
            for _, p in pairs(who[r.k] or {}) do if p then self.ctold[p.n] = true end end
        end
        -- the narrator's reading of it: often when it's in their own voice, seldom in the common one
        local own = poolOf(self.clib, "interp." .. r.k)
        local centerRel = r.k == THEME_REL[T.key] or (r.k == "growth" and T.central and F.growth and F.growth.p == T.central)
            or (T.quiet and r.k == "clean")
        if not r.done and r.k ~= "parallelControl" and centerRel and self.r() < (own and 0.75 or 0.4) then self:emit("interp." .. r.k) end
    end
    if #self.cpara > 0 and self.opts.length ~= "brief" then self:sceneLine("middle") end
    if self.opts.length == "chronicle" then self:sceneLine("any") end
    if self.restPending then self:restLine(T, F) end
end

-- a desertion, told as recorded; what it caused only with the player's word. In a form with no consequence
-- passage of its own, the consequence follows straight away
function Plan:tellDeparture(p, kind)
    if self.ctheme.departureTold then return end
    self.ctheme.departureTold = true
    self:emit(kind or "turn.departure", p.m, { P = p.first })
    self:setup("departure")
    local hasCons = false
    for _, group in ipairs(FORMS[self.cform] or {}) do for _, b in ipairs(group) do if b == "consequence" then hasCons = true end end end
    if not hasCons then
        self:emit(p.confirmed and "cons.departureCause" or "cons.departure", p.m)
        self:setup("remained")
        self.cset.consTold = true
    end
end

-- a sentence that carries what the company set up into the turning point
function Plan:bridge(kind)
    if self.cset.bridge then return end
    if self:wasSetUp("complement") or self:wasSetUp("prepared") or self:wasSetUp("central") then
        if self:emit("bridge." .. kind) then self.cset.bridge = true end
    end
end

function Beat.turn(self, T, F)
    if T.quiet and not T.turn then
        -- no turning point: a quiet tale says what kind of day it was, without inventing a crisis (and with
        -- nothing recorded, it says that instead of claiming a calm it can't know)
        if not F.recorded then
            if not self.cset["rel.unrecorded"] then self:emit("rel.unrecorded") end
            return
        end
        if not (F.deathless and self:emit("quiet." .. T.key .. "Clean")) then self:emit("quiet." .. T.key) end
        return
    end
    local turn = T.turn or (F.comeback and "comeback") or (F.deserter and self:owns("departure") and "departure") or nil
    if T.negative then turn = (T.central == F.deserter and "departure") or "verdict" end
    -- a telling that follows someone: the run's big moment is told through what it meant for them
    if self.focusMode and not T.negative then
        if T.turn == "deed" or T.turn == "reputation" or T.turn == "redeem" then Beat.turnOwn(self, T, F, T.turn) end
        self:functionLine(T, F)
        return
    end
    if (turn == "comeback" or turn == "reversal") and self:wasSetUp("comeback") then
        -- already told in its place among the fights
    elseif turn == "comeback" or turn == "reversal" then
        -- (no bridge: the comeback line introduces its own boss)
        self:emit("turn." .. turn)
        self:setup("comeback")
    elseif turn == "departure" then
        self:bridge("departure")
        self:tellDeparture(F.deserter)
    elseif turn == "leaving" then
        self:emit("turn.leaving", F.leftQuietly.m)
    elseif turn == "falls" and F.faller then
        self:bridge("falls")
        self:emit("turn.falls", F.faller.m)
    elseif turn == "deed" and (T.deedCard or F.deed) then
        self:bridge("deed")
        self:deedLine(T.deedCard or F.deed)
    elseif turn == "reputation" and T.central then
        self:reputationLine(T.central, "rep.judged")
        local best
        for _, c in ipairs(self.run.cards or {}) do if c.who == T.central.n and (not best or (c.q or 1) > (best.q or 1)) then best = c end end
        if best then self:deedLine(best) end
    elseif turn == "redeem" and T.central then
        local p = T.central
        self:emit("turn.redeem", p.m, { VOTE = p.votes.praise[1] or "well", SKILL = self:skillWord(p) })
        self.cset.praiseTold = true
    elseif turn == "verdict" and T.central then
        self:emit("failing." .. (T.central.serious or "Reckless"), T.central.m)
    end
end

-- the central character's own turn (a deed, the guild's word, a changed verdict)
function Beat.turnOwn(self, T, F, turn)
    if turn == "deed" and (T.deedCard or F.deed) then
        self:deedLine(T.deedCard or F.deed)
    elseif turn == "reputation" and T.central then
        -- the word the player chose, alone: a second praise would compete with it
        local p = T.central
        if not (self.ctheme.vote and self:emit("rep.vote", p.m)) then self:reputationLine(p, "rep.judged") end
    elseif turn == "redeem" and T.central then
        self:emit("turn.redeem", T.central.m, { VOTE = T.central.votes.praise[1] or "well", SKILL = self:skillWord(T.central) })
        self.cset.praiseTold = true
    end
end

-- a shared event, told for what it meant to the telling's subject: a departure for the guild's word, the comeback
-- for the healer's survival, the tank's endurance, the wind's strength, the supplies that lasted
function Plan:functionLine(T, F)
    local fn = self.cfn
    if not fn then return false end
    if F.deserter and F.deserter ~= T.central and self:emit("turnfn.departure." .. fn, F.deserter.m, { P = F.deserter.first }) then return true end
    if (F.comeback or F.reversal) and self:emit("turnfn.comeback." .. fn) then return true end
    return false
end

function Beat.consequence(self, T, F)
    if T.quiet then return end
    if self.focusMode and not T.negative then return end
    if F.deserter and not self:owns("departure") then F = setmetatable({ deserter = false }, { __index = F }) end
    if F.deserter and not self.ctheme.departureTold then
        self.ctheme.departureTold = true
        self:emit("turn.departure", F.deserter.m, { P = F.deserter.first })
    end
    if self.ctheme.departureTold and F.deserter and not self.cset.consTold then
        self:emit(F.deserter.confirmed and "cons.departureCause" or "cons.departure", F.deserter.m)
        self:setup("remained")
    elseif self:wasSetUp("comeback") then
        if (self.ceventsTold or {}).comeback then self:emit(F.unfinished and "cons.comebackUnfinished" or "cons.comeback") end
    elseif F.unfinished then
        -- the narrator's own verdict on what they cared about, where they have one, else the plain account
        if not self:verdictLine() then self:emit("cons.unfinished") end
    end
end

-- the narrator's judgment of their own objective (Thaurissan, Rend, Taragaman...), from their profile
function Plan:verdictLine()
    if self.cset.verdict then return true end
    -- (ground won but not what they cared about: their own "progress" line, else their "none" line)
    local pool = self:say("verdict", self.verdict, nil) or (self.verdict == "progress" and self:say("verdict", "none", nil))
    if not pool then return false end
    local line = self:fill(self:pick(pool))
    -- (0.40) the final encounter's sentence already told the death: a verdict that opens by telling it again
    -- ("The emperor is dead.") keeps only what it adds
    if line and self.finished ~= false and self.finalName then
        local said = table.concat(self.cparas or {}, " ") .. " " .. table.concat(self.cpara or {}, " ")
        local surname = self.finalName:match("(%S+)$") or self.finalName
        local first, rest = line:match("^([^%.!?]*[%.!?])%s+(.+)$")
        if first and said:find(surname, 1, true) and (first:find(" is dead") or first:find(" is done for") or first:find(" is no more") or first:find(" lies dead")) then
            line = rest
        end
    end
    -- (a verdict written to follow the old telling's acts, "They reached him.", needs that context: too short to stand alone)
    local _, n = (line or ""):gsub("%S+", "")
    if not line or line == "" or n < 4 or not self:editorOK(line) then return false end
    self:append(line, "verdict")
    return true
end

-- One ending, one concluding idea (0.38). The ending is either the narrator's verdict on what they cared about, or
-- the payoff that returns to the tale's idea; never both. A plain line of fact may come first (the last boss
-- fell, when the tale hasn't said so), never a second moral after. A tavern narrator's stage direction may follow
-- as its own short paragraph, unless the ending already poured the drinks.
-- (0.39) The old writer's material, through the composer's editor: the way through the dungeon (acts, boss lines,
-- the dungeon's motifs, the passage lines of the company's threads) and the deeds (the toll, cards told as what was
-- done, levels, repairs, new gear). The editor keeps out exact repeats, an idea already said, an event already told
-- and a paragraph crowded with numbers; a narrator's short line or a run of lines starting alike is kept, as written.
function Plan:appendForeign(text, tag)
    if type(text) == "table" and not text.whole then
        -- the old writer's own lines, each whole (a line of two sentences stays together, or goes together)
        local n = 0
        for _, l in ipairs(text) do if type(l) == "string" and l ~= "" then n = n + self:appendForeign({ whole = l }, tag) end end
        return n
    end
    if type(text) ~= "string" and not (type(text) == "table" and text.whole) then return 0 end
    local units = {}
    if type(text) == "table" then units[1] = text.whole else
        for sentence in text:gsub("%s+", " "):gmatch("[^%.!?]+[%.!?]+[\"']?") do units[#units + 1] = sentence end
    end
    local n = 0
    for _, sentence in ipairs(units) do
        sentence = sentence:gsub("%s+", " "):gsub("^%s+", ""):gsub("%s+$", "")
        if sentence ~= "" and not sentence:find("%[%u+%]") then
            self.cpath = tag
            local ok, why = self:editorOK(sentence)
            self.cpath = nil
            -- (the deeds are where the record's numbers live: up to four in that paragraph)
            local nums = 0
            for _ in (table.concat(self.cpara, " ") .. " " .. sentence):gmatch("%d[%d,]*") do nums = nums + 1 end
            if ok or why == "sameStart" or why == "fragment" or why == "short" or (why == "numbers" and tag == "deeds" and nums <= 4) then
                self:append(sentence, tag)
                n = n + 1
            else
                self.editor[why or "?"] = (self.editor[why or "?"] or 0) + 1
            end
        end
    end
    return n
end
local function sentenceCount(text)
    local n = 0
    for _ in (text or ""):gmatch("[%.!?]") do n = n + 1 end
    return n
end
function Beat.adventure(self, T, F)
    if self.focusMode or F.kills == 0 or not self.writeActs then return end
    local saved, savedBrief = self.form, self.brief
    -- the whole way down for a standard or a chronicle; the bosses in one breath for anything shorter
    -- (0.39) a lament for a finished run still walks the whole road: its losses are told against what was won
    local briefly = { portrait = true, lament = not self.finished, tragedy = true, cautionary = true }
    self.form = (self.opts.length == "brief" or self.opts.length == "short" or briefly[self.cform]) and "portrait" or "tale"
    -- with nothing recorded, the way through the dungeon is told without anyone's part in it
    local threads, wipes = self.threads, self.wipes
    if not F.recorded then self.threads = {} end
    -- the composer tells a comeback itself, once: the old walk's line about the defeats stays out
    if F.comeback or F.reversal then self.wipes = 0 end
    self.wantParts = true
    local ok, text = pcall(self.writeActs, self)
    self.wantParts = nil
    self.threads, self.wipes = threads, wipes
    self.form, self.brief = saved, savedBrief
    if ok and text then
        self:appendForeign(text, "adventure")
        self.cset.adventureTold = true
    end
end
-- the place itself, in the dungeon's own words (its history, its master, what it was before), once
function Beat.setting(self, T, F)
    if self.focusMode or self.opts.length == "brief" or self.opts.length == "short" then return end
    local prof = self.profile
    if not prof or not self.withFaction then return end
    local pool = self:withFaction(prof, "setting")
    if not pool or #pool == 0 then return end
    for _ = 1, 3 do
        local line = self:fill(self:pick(pool))
        if line and line ~= "" and self:appendForeign({ whole = line }, "setting") > 0 then return end
    end
end

function Beat.deeds(self, T, F)
    if self.focusMode or not self.writeDeeds or not F.recorded then return end
    local saved = self.form
    self.form = self.opts.length == "chronicle" and "chronicle" or "tale"
    self.wantParts = true
    local ok, text = pcall(self.writeDeeds, self)
    self.wantParts = nil
    self.form = saved
    if ok and text then self:appendForeign(text, "deeds") end
    -- a level gained along the way: small, and theirs
    local n = 0
    for _, dg in ipairs(self.run.dings or {}) do
        local m = self.members[dg.who]
        local said = table.concat(self.cparas or {}, " ") .. " " .. table.concat(self.cpara or {}, " ")
        local first = m and TS.first(dg.who)
        if first and said:find(first, 1, true) and said:find("level " .. tostring(dg.level), 1, true) then m = nil end
        if m and n < 2 and dg.level then
            n = n + 1
            local line = self:fill(self:pick(self:linesFor("deeds.ding") or {}), m, { N = tostring(dg.level) })
            if line and line ~= "" then self:appendForeign(line, "deeds") end
        end
    end
end

function Beat.close(self, T, F)
    self.inClose = true
    -- (0.45.12) a picker voice's own confirmed line, before the ending
    if self.retellPickerBeat then self:retellPickerBeat() end
    local idea = T.idea
    local stake = self.np and self.np.focus and self.np.focus.bosses and #self.np.focus.bosses > 0
    -- the verdict ends the tale when the tale is about the run itself and the narrator has a stake in it (or the
    -- run was left unfinished); a tale about a person, a card, a vote or a quarrel ends on its own idea
    local PERSON = { portraitOf = true, hybrid = true, lending = true, preparation = true, deed = true, redeemed = true, firstStep = true,
        reputation = true, reputationWarn = true, partnership = true }
    local runTale = not self.focusMode and not T.negative and not PERSON[T.key]
    -- (a narrator with a stake in this place judges it: that is their reason to be the one telling it)
    -- (and a narrator who borrows another's library ends in their own words, which are their profile's verdicts)
    local borrowed = self.clibKey ~= self.narratorKey
    local chance = (borrowed and not self.focusMode and not T.negative and 1) or (stake and not self.focusMode and not T.negative and 0.75)
        or (runTale and F.unfinished and 0.8) or 0
    -- (0.45.8) a visiting or rival voice judges the run itself, in its own words
    if self.retellOver and not self.focusMode and not T.negative then chance = 0.85 end
    -- (0.39) a run that took its objective doesn't end on the narrator's "some of them fell; enough to matter?"
    if not F.unfinished and self.verdict == "some" then chance = 0 end
    local useVerdict = self.cset.verdict == nil and self.r() < chance
    if useVerdict and self:verdictLine() then
        -- the verdict is the ending
    else
        if not F.unfinished and self.finalName and not self:mentioned(self.finalName) and not self.focusMode then
            self:emit("final.fell")
        end
        local cls = T.central and T.central.class
        local done = false
        if (idea == "character" or idea == "balance") and cls and poolOf(TS.COMPOSE.common, "payoff.byClass." .. cls) and self.r() < 0.5 then
            done = self:emit("payoff.byClass." .. cls)
        end
        if not done and self:wasSetUp("history") then done = self:emit("payoff.history." .. idea) end
        if not done then done = self:emit("payoff." .. idea) end
        -- a tale about leaving with no payoff of its own ends on those who stayed
        if not done and (T.negative or idea == "loyalty" or idea == "remaining") then done = self:emit("remained") end
        if not done and not self.cset.verdict then self:verdictLine() end
    end
    local sign = self.np and self.np.sign
    local last = (self.cpara[#self.cpara] or ""):lower()
    local poured = false
    for _, w in ipairs({ "drink", "drinks", "pour", "round", "supper", "eat", "table", "cup", "ale" }) do
        if last:find("%f[%a]" .. w .. "%f[%A]") then poured = true end
    end
    if sign and not T.negative and not poured and self.r() < (self.retellOver and 0.6 or 0.35) then
        local stage = {}
        for _, l in ipairs(sign) do if l:find("^~") or l:find('," said ') then stage[#stage + 1] = l end end
        local line = #stage > 0 and self:pick(stage)
        if line then self.stage = line
        elseif self.retellOver then
            -- (0.45.8) a retell voice's plain last words close the final passage
            local plain = self:fill(self:pick(sign))
            if plain ~= "" and not plain:find("%[%u+%]") and self:appendForeign({ whole = plain }, "sign") > 0 then self.retellSignTold = true end
        end
    end
end

-- military: the forces, the engagements in order, the assessment
function Beat.forces(self, T, F)
    self:windSharedLine()
    self.ctold = self.ctold or {}
    for _, p in pairs({ F.tank, F.healer, F.wf, F.wfTop, F.topDmg, F.prepared }) do if p then self.ctold[p.n] = true end end
    self.restAfterForces = true
    if F.tank then self:emit("mil.front", F.tank.m) end
    if F.healer then self:emit("mil.sustain", F.healer.m) end
    if F.wf and F.wfTop then self:emit("mil.lend") end
    if F.topDmg and not F.topDmg.serious then self:emit("mil.strike", F.topDmg.m) end
    if F.prepared then self:emit("mil.supply", F.prepared.m) end
    self:restLine(T, F)
end
function Beat.engagements(self, T, F)
    local clean, hard = {}, {}
    for _, b in ipairs(F.bosses) do
        if b.killed and (b.wipes or 0) == 0 then clean[#clean + 1] = b.name elseif b.killed then hard[#hard + 1] = b end
    end
    if F.escalation and not self.cset["rel.escalation"] then
        self:emit("rel.escalation", nil, { EASY = numWord(F.escalation.easy), AT = F.escalation.at.name })
    elseif #clean > 0 then
        local shown = {}
        for i = 1, math.min(3, #clean) do shown[i] = clean[i] end
        local more = #clean - #shown
        self:emit("eng.clean", nil, { LIST = H.joinList(shown) .. (more > 0 and (", and " .. numWord(more) .. " more") or "") })
    end
    if F.comeback or F.reversal then self:emit("eng.comeback"); self:setup("comeback") end
    for i, b in ipairs(hard) do
        if i > 2 then break end
        if b ~= F.comeback and b ~= F.reversal then self:emit("eng.hard", nil, { HB = b.name, HW = times(b.wipes) }) end
    end
end
function Beat.assessment(self, T, F)
    if T.turn == "redeem" and T.central and not self.cset["turn.redeem"] then
        self:emit("turn.redeem", T.central.m, { VOTE = T.central.votes.praise[1] or "well", SKILL = self:skillWord(T.central) })
        self.cset.praiseTold = true
    end
    local praised
    for _, p in ipairs(F.list) do if #p.votes.praise > 0 and not p.serious then praised = praised or p end end
    if praised and not (self.cset.praiseTold and praised == T.central) then self:emit("mil.praise", praised.m, { VOTE = praised.votes.praise[1] }) end
    if T.negative and T.central and not self.ctheme.departureTold then self:emit("failing." .. (T.central.serious or "Reckless"), T.central.m) end
    if F.deathless then self:emit("mil.noLoss") elseif F.deaths > 0 then self:emit("mil.losses") end
end

-- portrait: one character, at length
function Beat.portrait(self, T, F)
    local p = T.central
    if not p then return Beat.company(self, T, F) end
    if not self:identityLine(p) then self:emit("portrait.who", p.m) end
    if p == F.healer then self:emit("portrait.heal", p.m) elseif p == F.tank then self:emit("portrait.tank", p.m)
    elseif p == F.wf and T.key == "lending" then self:emit("rel.lending", p.m)
    elseif p == F.prepared and T.key == "preparation" then self:emit("rel.preparation", p.m)
    else self:emit("portrait.damage", p.m) end
    if #p.votes.praise > 0 and T.turn ~= "reputation" and self.focusMode ~= "card" then
        -- a stranger the guild took in: that is who they were to the company
        local kin = false
        for _, v in ipairs(p.votes.praise) do if v == "Kindred" then kin = true end end
        local said = p.pug and p.shared == 0 and (kin and self:emit("portrait.kindred", p.m) or (not kin and self:emit("portrait.stranger", p.m, { VOTE = TS:VoteName(p.votes.praise[1], p.m) })))
        if not said then self:emit("portrait.praise", p.m, { VOTE = TS:VoteName(p.votes.praise[1], p.m) }) end
    end
    if p.history or (p.shared >= 3 and p.n ~= self.lead) then self:emit("portrait.history", p.m) end
    if T.partner then self:emit("rel.partnership") end
end

-- fellowship: the bonds between them
function Beat.bonds(self, T, F)
    if T.partner then
        self:identityLine(T.central); self:identityLine(T.partner)
        self:emit("rel.partnership")
        self.ctold = self.ctold or {}
        self.ctold[T.central.n] = true; self.ctold[T.partner.n] = true
    end
    Beat.company(self, T, F)
    if #F.old > 0 then self:emit("bond.old", F.old[1].m) end
    self:emit("bond.company")
end

-- lament / tragedy
function Beat.whatWas(self, T, F)
    if T.negative and T.central then self:emit("gift", T.central.m, { SKILL = self:skillWord(T.central) }); self:negativeColour(T.central)
    else Beat.company(self, T, F) end
end
function Beat.loss(self, T, F)
    if self.focusMode and not T.negative then self:functionLine(T, F) return end
    if F.deserter then
        self:tellDeparture(F.deserter)
    elseif F.faller then self:emit("turn.falls", F.faller.m)
    elseif F.unfinished then self:emit("cons.unfinished") end
end

-- cautionary: the gift, the failing, those who held, what it cost, the lesson
function Plan:skillWord(p)
    local S = TS.IDENTITY.SKILL
    if p == self.cfacts.healer then return S.heal end
    if p == self.cfacts.tank then return S.tank end
    if p == self.cfacts.kicker or (p.kicks or 0) >= 5 then return S.kicks end
    if (p.dispels or 0) >= 5 then return S.dispels end
    return S.dmg
end
function Beat.gift(self, T, F)
    local p = T.central
    self:emit("gift", p.m, { SKILL = self:skillWord(p) })
    self:negativeColour(p)
    self:reputationLine(p, "rep.judged")
end
function Beat.failing(self, T, F)
    local p = T.central
    local key = p.serious or (T.key == "reckless" and "Reckless") or (T.key == "unkept" and "Oathbreaker") or "Reckless"
    if p == F.deserter then
        self:tellDeparture(p)
    else
        self:emit("failing." .. key, p.m)
    end
    if T.key == "fallen" then self:emit("failing.fallen", p.m) end
end
function Beat.remained(self, T, F)
    if F.comeback or F.reversal then self:emit("rem.comeback")
    elseif F.tank and F.healer and F.tank ~= F.healer and F.tank ~= T.central and F.healer ~= T.central and not F.tank.left and not F.healer.left then self:emit("rem.held")
    else self:emit("rem.plain") end
    self:setup("remained")
end

-- satire: the record's own contradictions
function Beat.ironies(self, T, F)
    local n = 0
    self.ctold = self.ctold or {}
    if T.negative and T.central then self:emit("sat.gift", T.central.m, { SKILL = self:skillWord(T.central) }); n = n + 1 end
    if F.prepared then self:emit("sat.prepared", F.prepared.m); n = n + 1 end
    if F.healer and F.healer.deaths >= 2 then self:emit("rel.ironyHealer"); n = n + 1 end
    if F.tank and n < 3 then self:emit("sat.tank", F.tank.m); n = n + 1 end
    if F.comeback and n < 3 then self:emit("sat.comeback") end
    for _, p in pairs({ T.central, F.prepared, F.healer, F.tank }) do if p then self.ctold[p.n] = true end end
    self:restLine(T, F)
end

------------------------------------------------------------------------
-- (0.45.1) The short forms: one incident, told from its hook to its ending
------------------------------------------------------------------------
-- An anecdote needs a documented incident and a turn; a satire needs an expectation the record contradicts. A
-- negative vote, a tank's bruises, a single boss or a missing log is not an incident on its own, and nothing here
-- makes a joke of a loss or of the guild's verdict on someone.
function Plan:shortIncidents(form, F)
    local out = {}
    if F.comeback then out[#out + 1] = "comeback"
    elseif F.reversal and form == "anecdote" then out[#out + 1] = "reversal" end
    if F.recorded and F.prepared and F.kills > 0 and (form == "anecdote" or F.deathless) then out[#out + 1] = "prepared" end
    if F.recorded and F.kicker and F.kills > 0 then out[#out + 1] = "kicker" end
    if form == "anecdote" and F.recorded and F.wf and (F.wf.wf or 0) > 0 and F.wfTop and F.kills > 0 then out[#out + 1] = "wind" end
    if F.firstFinish then out[#out + 1] = "firstFinish" end
    -- only incidents someone has written a telling for
    local keep = {}
    for _, k in ipairs(out) do if #self:shortVariants(form, k) > 0 then keep[#keep + 1] = k end end
    return keep
end
-- the tellings of one incident: the narrator's own when they have some, else the common ones.
-- (0.45.2) Looked up by narrator identity first (Data/ComposeShortVoices.lua), so a narrator who borrows another's
-- long-form library never borrows their short tellings too; a library's own .short only serves its owner.
-- Second result: where the tellings came from ("voice", "lib" or "common").
function Plan:shortVariants(form, key)
    local SV = TS.COMPOSE.shortVoices
    local mine = SV and self.narratorKey and SV[self.narratorKey]
    mine = mine and mine[form] and mine[form][key]
    if mine and self.retellPool then mine = self:retellPool(mine) end
    if mine and #mine > 0 then return mine, "voice" end
    local own = self.clibKey == self.narratorKey and self.clib and self.clib.short and self.clib.short[form] and self.clib.short[form][key]
    if own and #own > 0 then return own, "lib" end
    local common = TS.COMPOSE.short and TS.COMPOSE.short[form] and TS.COMPOSE.short[form][key]
    if common and self.retellPool then common = self:retellPool(common) end
    return common or {}, "common"
end
local INCIDENT_PERSON = { prepared = "prepared", kicker = "kicker", wind = "wf" }
function Plan:chooseIncident(form, F)
    local keys = self:shortIncidents(form, F)
    if #keys == 0 then return nil end
    local key = keys[math.floor(self.r() * #keys) + 1]
    local vs, src = self:shortVariants(form, key)
    -- a telling whose hook was heard recently waits its turn when another is fresh
    local recent, fresh = TS.db.recent or {}, {}
    for i, v in ipairs(vs) do
        local hooks = type(v.hook) == "table" and v.hook or { v.hook }
        local stale = false
        for _, h in ipairs(hooks) do if recent[h] then stale = true end end
        if not stale then fresh[#fresh + 1] = i end
    end
    local vi = (#fresh > 0) and fresh[math.floor(self.r() * #fresh) + 1] or (math.floor(self.r() * #vs) + 1)
    local who = INCIDENT_PERSON[key] and F[INCIDENT_PERSON[key]]
    return { key = key, v = vs[vi], vi = vi, m = who and who.m, src = src }
end
local function sfBeat(self, slot)
    local inc = self.cincident
    if not inc then return end
    local lines = inc.v[slot]
    if type(lines) == "string" then lines = { lines } end
    local done = lines and #lines > 0 and self:emit("sf." .. self.cform .. "." .. inc.key .. "." .. slot, inc.m, nil, lines)
    if not done then
        self.csfMissing = self.csfMissing or {}
        table.insert(self.csfMissing, slot)
    end
end
function Beat.sfHook(self) sfBeat(self, "hook") end
function Beat.sfPlace(self) sfBeat(self, "place") end
function Beat.sfAct(self) sfBeat(self, "act") end
function Beat.sfChange(self) sfBeat(self, "change") end
-- (0.45.8) a short telling by a rival voice still sounds like one: one of the rival's own lines on how it ended
-- (the verdict that fits the run, else the sign-off), after the incident's ending; the incident itself is unchanged
function Plan:retellRivalMark()
    if self.retellMarkTold or self.retellAttitude ~= "rival" or not self.retellOver or self.focusMode then return end
    local F = self.cfacts or {}
    local told = false
    if not (not F.unfinished and self.verdict == "some") and not self.cset.verdict then told = self:verdictLine() end
    if not told and self.np and type(self.np.sign) == "table" and self.np.sign[1] then
        for _ = 1, math.min(3, #self.np.sign) do
            local line = self:fill(self:pick(self.np.sign))
            if line ~= "" and not line:find("^~") and not line:find("%[%u+%]") and self:appendForeign({ whole = line }, "sign") > 0 then told = true break end
        end
    end
    self.retellMarkTold = told
end
function Beat.sfClose(self) self.inClose = true; sfBeat(self, "close"); if self.retellPickerBeat then self:retellPickerBeat() end; self:retellRivalMark() end
function Beat.sfSetup(self) sfBeat(self, "setup") end
function Beat.sfContra(self) sfBeat(self, "contra") end
function Beat.sfReverse(self) self.inClose = true; sfBeat(self, "reverse"); if self.retellPickerBeat then self:retellPickerBeat() end; self:retellRivalMark() end
-- the run's outcome, when the contradiction hasn't already named the last boss
function Beat.sfOutcome(self, T, F)
    if F.unfinished or not self.finalName or self:mentioned(self.finalName) then return end
    self:emit("final.fell")
end

------------------------------------------------------------------------
-- Titles
------------------------------------------------------------------------
local TRIUMPH = { "Rose Again", "Triumph", "Victor", "Glory", "Won ", "Conquer", "Clean Sweep", "Undefeated" }
local function triumphant(t) for _, w in ipairs(TRIUMPH) do if t:find(w, 1, true) then return true end end return false end
function Plan:composeTitle(T, F)
    for _ = 1, 6 do
        local t = self:composeTitle0(T, F)
        if not ((F.unfinished or F.deserter) and t and triumphant(t)) then return t end
    end
    return (F.unfinished and "The Road Not Finished") or "The Empty Place"
end
function Plan:composeTitle0(T, F)
    local C = TS.COMPOSE.titles
    if T.negative and T.central then
        local p = T.central
        local spec = C.spec[(p.class or "") .. ":" .. tostring(p.hybrid or p.spec or "")] or C.class[p.class or ""]
        local byVerdict = C.verdict[p.serious or T.key] or C.verdict[T.key]
        local pool = {}
        for _, t in ipairs(byVerdict or {}) do pool[#pool + 1] = t end
        if p.top then for _, t in ipairs(C.verdict.skill) do pool[#pool + 1] = t end end
        if spec and self.r() < 0.4 then pool = spec end
        if #pool > 0 then return self:pick(pool) end
    end
    local focused = self.opts.subject or self.opts.card or self.opts.vote
    if T.turn == "comeback" and F.comeback and self.r() < 0.7 then
        local t = self:pick(TS.IDENTITY.COMEBACK_TITLES)
        t = t:gsub("%[WIPES%]", cap(numWord(F.comeback.wipes))):gsub("%[NTH%]", cap(H.ordinal(F.comeback.wipes + 1)))
        return t
    end
    -- now and then the narrator's own title, or one the guild's votes and cards give (the planner's titles)
    -- (0.39: only the place's or the narrator's own titles; the old writer's titles for two people or a card named
    -- a tale about something else, as "The Wind Behind the Blade" did for a tale about the company's work)
    if not T.negative and not focused and self.r() < 0.35 then
        local old = self:placeTitle()
        if old and old ~= "" then return old end
    end
    -- a title the guild's vote and a card give together ("Where the Shield Held"), when the tale tells that person
    if not T.negative and not focused then
        self.titleWhy = nil
        local old = self:writeTitle()
        local why = self.titleWhy or ""
        local hero = self.hero and TS.first(self.hero)
        local told = table.concat(self.cparas or {}, " ")
        if old and old ~= "" and (why:find("^vote") or why:find("^contrast")) and hero and told:find(hero, 1, true) then return old end
    end
    local pool = C.theme[T.key] or C.theme.work
    local t = self:pick(pool)
    return self:fill(t, T.central and T.central.m, self:personTokens(F))
end

------------------------------------------------------------------------
-- The whole tale
------------------------------------------------------------------------
function Plan:ComposeRaw()
    local C = TS.COMPOSE
    local libKey = C.lib[self.narratorKey] and self.narratorKey or C.voiceLib[self.narrator.voice or ""] or "gryshka"
    self.clib = C.lib[libKey]
    -- (0.45.8) a rival, unknown-faction or visiting retell reads a copy without the lines that contradict it
    if self.retellLib then self.clib = self:retellLib(self.clib) end
    self.clibKey = libKey
    self.editor = { kept = 0 }
    self.cparas, self.cpara, self.cset, self.csetups, self.cconcepts = {}, {}, {}, {}, {}
    local F = self:composeFacts()
    self.cfacts = F
    local T = self:focusedTheme(F)
    if not T and (self.opts.subject or self.opts.card or self.opts.vote) then T = self:positiveTheme(F) end
    T = T or self:negativeTheme(F) or self:positiveTheme(F)
    self.ctheme = T
    self.cform = self:chooseForm(T, F)
    -- (0.45.1) a short form picks its incident before it writes a word
    self.cincident, self.csfMissing = nil, nil
    if SHORT_FLOOR[self.cform] then self.cincident = self:chooseIncident(self.cform, F) end
    -- the last approach used for this dungeon, so two tellings in a row don't open the same way
    TS.db.lastApproach = TS.db.lastApproach or {}
    self.lastApproach = TS.db.lastApproach[self.canon or "?"]
    self.capproach = self:chooseApproach(T, F)
    if self.capproach == "character" and not T.central then T.central = self.featured end
    self:chooseCenter(T, F)
    -- (0.45.20) a focused Wailing Caverns retell for four picked voices (RetellFocus.lua)
    if self.retellFocusSetup then self:retellFocusSetup(T, F) end
    TS.db.lastApproach[self.canon or "?"] = self.capproach
    for _, group in ipairs(FORMS[self.cform]) do
        self.cgroup = group
        for _, beat in ipairs(group) do
            local fn = Beat[beat]
            if fn then fn(self, T, F) end
        end
        self:paragraphBreak()
    end
    self:paragraphBreak()
    -- the editor's last read: a tale needs a beginning and an end
    if #self.cparas < 2 then error("composer: too little to tell (" .. #self.cparas .. " paragraphs)") end
    local paras = {}
    for i, p in ipairs(self.cparas) do paras[i] = self:easeNames(H.sentenceCase(self:oneName(p))) end
    self.composedTitle = self:composeTitle(T, F)
    self.form = self.cform
    self.theme = "composed:" .. T.key
    self.themeData = self.themeData or {}
    self.composeDiag = { lib = libKey, theme = T.key, idea = T.idea, negative = T.negative or false, central = T.central and T.central.first or "the company",
        form = self.cform, approach = self.capproach, quiet = T.quiet or false, editor = self.editor,
        center = self.focusMode or "run", fn = self.cfn, owns = self.owned, incident = self.cincident and self.cincident.key,
        retried = self.shortRetry or nil }
    return paras
end
