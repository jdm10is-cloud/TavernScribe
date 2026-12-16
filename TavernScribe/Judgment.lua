-- TavernScribe 0.43.1: the Company's Judgment. One tale for everyone in a guild run.
--
-- No tale is written for a guild run with other TavernScribe users until the company's votes are in. One elected
-- author (the alphabetically first guild member in the run whose TavernScribe can author, 0.43.1 or later) merges
-- the votes, works out the verdicts and the awards and writes the tale, then seals it and sends the sealed record to
-- the guild. Every client keeps that record exactly as it arrived and never writes a first version of its own.
--
--   The seal: 15 minutes after the run ends, or sooner once every TavernScribe user in the company has voted or
--   skipped. If the author never seals, the next in order takes over a minute later (and so on).
--   Two seals for one run: the higher term wins (the term is the author's place in the order); the losing tale
--   stays with the one who wrote it as their own telling.
--   After the seal nothing changes reputation: a vote cast or changed later stays on this computer, counts for
--   nothing, and colours only that player's own retellings.
--   Shared choices are never personal settings: the narrator is picked from the run id, Shiny at a fixed 1 in 50.
--   Awards use the author's numbers, with gaps filled from the other users' verified readings.
--   A solo player (no other TavernScribe user in the guild run) writes the tale alone, as before. Pugs outside the
--   guild get nothing new. Tales from earlier versions are never rewritten.
local ADDON, TS = ...

local SEAL_AFTER = 900      -- seconds after the run ends
local FAILOVER = 60         -- how long each next author waits for the one before
local SHINY_SEALED = 50     -- the default chance, fixed for sealed tales
local LEFT_EARLY = 120      -- a reading from someone who stayed this much longer than the author
TS.SEAL_AFTER, TS.JUDGE_FAILOVER, TS.SHINY_SEALED = SEAL_AFTER, FAILOVER, SHINY_SEALED

local function copy(t)
    if type(t) ~= "table" then return t end
    local c = {}
    for k, v in pairs(t) do c[k] = copy(v) end
    return c
end

------------------------------------------------------------------------
-- Who takes part
------------------------------------------------------------------------
local function inGuild(run, name)
    local m = run.members and run.members[name]
    return m and run.guildName and m.guild == run.guildName
end

-- the company's judgment applies: a guild run, shared with the guild, with another TavernScribe user from the guild
function TS:JudgmentApplies(run)
    if run.kind ~= "guild" or not self.db.settings.shareGuild or not run.guildName then return false end
    if not inGuild(run, self.me) then return false end
    for name in pairs(run.addonUsers or {}) do
        if name ~= self.me and inGuild(run, name) then return true end
    end
    return false
end

-- those who could author, in order: me (this version can) and guild members whose TavernScribe said it can
function TS:JudgmentCandidates(run)
    local list, seen = {}, {}
    local function add(n) if not seen[n] then seen[n] = true; list[#list + 1] = n end end
    if inGuild(run, self.me) then add(self.me) end
    for name in pairs(run.judges or {}) do if inGuild(run, name) then add(name) end end
    table.sort(list)
    return list
end

-- every TavernScribe user from the guild in the company (any version)
function TS:JudgmentVoters(run)
    local list = {}
    if inGuild(run, self.me) then list[#list + 1] = self.me end
    for name in pairs(run.addonUsers or {}) do
        if name ~= self.me and inGuild(run, name) then list[#list + 1] = name end
    end
    table.sort(list)
    return list
end

-- someone has voted or skipped: they said so, or (an older TavernScribe, which never says) voted on every pug
function TS:HasJudged(run, name)
    if run.ballots and run.ballots[name] then return true end
    if (run.judges or {})[name] or name == self.me then return false end
    local pugs = self:Pugs(run)
    if #pugs == 0 then return false end
    for _, pug in ipairs(pugs) do
        if not (run.votes and run.votes[pug] and run.votes[pug][name]) then return false end
    end
    return true
end

function TS:AllJudged(run)
    for _, name in ipairs(self:JudgmentVoters(run)) do
        if not self:HasJudged(run, name) then return false end
    end
    return true
end

------------------------------------------------------------------------
-- Waiting for the judgment
------------------------------------------------------------------------
TS.pendingJudgments = TS.pendingJudgments or {}

-- called when my own record of a guild run is finished
function TS:BeginJudgment(run)
    run.canon = true
    run.judging = run.judging or { since = TS.now() }
    run.cards, run.recorded = {}, nil  -- the awards arrive with the sealed tale
    self:StoreRun(run)
    -- what arrived before the run was stored here
    for sender, t in pairs(self.pendingJudgments[run.id] or {}) do self:TakeBallot(run, sender, t) end
    self.pendingJudgments[run.id] = nil
    self:WatchJudgments()
    if self:NeedsMyVote(run) then
        if self.db.settings.votePopup then self:ShowRunSummary(run) end
    else
        self:JudgmentDone(run)
    end
    TS.Print("The company's judgment of " .. tostring(run.dungeon) .. " is coming in; the tale is written when it is sealed.")
end

-- my verified numbers for everyone, for the author to fill gaps with
local function readings(run)
    if not (run.meterOK or run.logOK) then return nil end
    local out = {}
    for name, m in pairs(run.members or {}) do
        local bad = run.unverified and run.unverified[name] or {}
        local s
        for k, v in pairs(m.stats or {}) do
            if type(v) == "number" and not bad[k] then s = s or {}; s[k] = v end
        end
        if s then out[name] = s end
    end
    return out
end

-- I've voted or skipped: tell the guild, with my ballots and my readings
function TS:JudgmentDone(run)
    if not run or not run.judging or run.sealed or run.judging.sent then return end
    run.judging.sent = true
    run.ballots = run.ballots or {}
    run.ballots[self.me] = true
    local mine = {}
    for pug, votes in pairs(run.votes or {}) do if votes[self.me] then mine[pug] = votes[self.me] end end
    self:Send("JD", TS.Serialize({ r = run.id, v = mine, m = readings(run), s = run.stop }), "GUILD")
    self:CheckJudgment(run)
end

function TS:TakeBallot(run, sender, t)
    if run.sealed or not inGuild(run, sender) then return end
    run.ballots = run.ballots or {}
    run.ballots[sender] = true
    for pug, v in pairs(type(t.v) == "table" and t.v or {}) do
        if type(v) == "string" and run.members[pug] and pug ~= sender then
            run.votes = run.votes or {}
            run.votes[pug] = run.votes[pug] or {}
            run.votes[pug][sender] = v ~= "" and v or nil
        end
    end
    if type(t.m) == "table" then
        run.readings = run.readings or {}
        run.readings[sender] = { s = tonumber(t.s), m = t.m }
    end
end

TS.handlers.JD = function(self, data, sender)
    if not self.db.settings.shareGuild then return end
    local t = TS.Deserialize(data)
    if type(t) ~= "table" or not t.r then return end
    local run = self.db.runs[t.r]
    if not run then
        self.pendingJudgments[t.r] = self.pendingJudgments[t.r] or {}
        self.pendingJudgments[t.r][sender] = t
        return
    end
    if run.sealed then return end
    self:TakeBallot(run, sender, t)
    for pug in pairs(type(t.v) == "table" and t.v or {}) do if run.members[pug] then self:RecountReputation(pug) end end
    self:CheckJudgment(run)
    self:Fire("TALES_CHANGED")
end

-- when this client should seal (nil if it never should)
function TS:MySealTime(run)
    local rank
    for i, n in ipairs(self:JudgmentCandidates(run)) do if n == self.me then rank = i end end
    if not rank then return nil end
    local base = (run.stop or TS.now()) + SEAL_AFTER
    if run.judging and run.judging.doneAt then base = math.min(base, run.judging.doneAt) end
    return base + (rank - 1) * FAILOVER, rank
end

function TS:CheckJudgment(run)
    if not run.judging or run.sealed then return end
    if not run.judging.doneAt and self:AllJudged(run) then run.judging.doneAt = TS.now() end
    local at, rank = self:MySealTime(run)
    if not at or TS.now() < at then return end
    -- never in the middle of a fight: the tale is written after it
    if InCombatLockdown and InCombatLockdown() then return end
    TS.Safe("seal", self.SealRun, self, run, rank)
end

function TS:WatchJudgments()
    if self.judgeTicker or not C_Timer or not C_Timer.NewTicker then return end
    self.judgeTicker = C_Timer.NewTicker(5, function()
        local any = false
        for _, run in pairs(self.db.runs or {}) do
            if run.judging and not run.sealed then any = true; self:CheckJudgment(run) end
        end
        if not any and self.judgeTicker then self.judgeTicker:Cancel(); self.judgeTicker = nil end
    end)
end
TS:On("READY", function(self)
    for _, run in pairs(self.db.runs or {}) do
        if run.judging and not run.sealed then return self:WatchJudgments() end
    end
end)

------------------------------------------------------------------------
-- Sealing
------------------------------------------------------------------------
-- (answer 4) the author's numbers where verified; gaps filled from the others' verified readings. When a reader
-- stayed on well after the author left, the larger of the two counts (the author leaving early costs no one a card).
local function fillGaps(run)
    local names = {}
    for name in pairs(run.readings or {}) do names[#names + 1] = name end
    table.sort(names)
    for _, from in ipairs(names) do
        local r = run.readings[from]
        local later = r.s and run.stop and r.s > run.stop + LEFT_EARLY
        for name, stats in pairs(type(r.m) == "table" and r.m or {}) do
            local m = run.members[name]
            if m and type(stats) == "table" then
                m.stats = m.stats or {}
                local bad = run.unverified and run.unverified[name] or {}
                for k, v in pairs(stats) do
                    if type(v) == "number" then
                        local mine = m.stats[k]
                        if mine == nil or bad[k] or (later and type(mine) == "number" and v > mine) then
                            m.stats[k] = v
                            if bad[k] then bad[k] = nil end
                        end
                    end
                end
            end
        end
    end
end

function TS:SealRun(run, term)
    if run.sealed or not run.judging then return end
    self:ApplyPendingVotes(run)
    fillGaps(run)
    -- the votes used, exactly, and what they decided
    local votes = copy(run.votes or {})
    local verdicts = {}
    for _, pug in ipairs(self:PugsAll(run)) do verdicts[pug] = self:VoteVerdict(run, pug) end
    -- (answer 3) Shiny decided once, here, at the fixed default chance
    self.sealingShiny = SHINY_SEALED
    local ok, cards = pcall(self.ComputeAwards, self, run)
    self.sealingShiny = nil
    if not ok then TS.CaptureError("seal awards", cards); cards = {} end
    run.cards = cards
    run.canon = true
    -- (answer 2) one tale, its narrator from the run id
    local T = run.tellings or {}
    local tale = self:NarrativeStory(run, { kind = "company", shared = true })
    if type(tale) ~= "table" then TS.CaptureError("seal tale", tale); return end
    tale.kept, tale.sealed = true, true
    run.tellings = { first = tale, alt = T.alt, show = nil, made = T.made }
    run.sealed = { term = term or 1, author = self.me, at = TS.now(), votes = votes, verdicts = verdicts,
        narrator = tale.narratorKey, title = tale.title, v = TS.version }
    run.author = self.me
    run.judging, run.readings = nil, nil
    self:RemoveRunCards(run.id)
    self.db.runs[run.id] = run
    self:ApplyRun(run)
    self:Send("JS", TS.WireRun(run), "GUILD")
    self:SealNotice(run)
    self:Fire("TALES_CHANGED")
    if self.SealedCardsArrived then self:SealedCardsArrived(run) end -- (0.44.2) my sealed cards, in the after-run popup
    return true
end

function TS:SealNotice(run)
    if not self.db.settings.storyNotice or not run.members[self.me] then return end
    if TS.now() - (run.stop or 0) > 86400 then return end
    TS.Print("The tale of " .. (run.dungeon or "the run") .. " is written and sealed: " .. self:TaleLink(run.tellings and run.tellings.first) .. ". Click it to read, or type /ts.")
end

-- a sealed record from the guild: kept exactly as it arrived (my own tellings and private votes stay with it)
function TS:AcceptSeal(run)
    local old = self.db.runs[run.id]
    local s = run.sealed
    if old and old.sealed then
        local o = old.sealed
        -- (answer 1) the higher term wins; the same seal again changes nothing
        if (s.term or 0) < (o.term or 0) then return false, "outranked" end
        if s.term == o.term and tostring(s.author) == tostring(o.author) then return false end
        if s.term == o.term and tostring(s.author) > tostring(o.author) then return false, "outranked" end
    end
    run.tellings = run.tellings or {}
    local first = run.tellings.first
    if type(first) ~= "table" then return false end
    first.kept, first.sealed = true, true
    run.tellings = { first = first }
    if old then
        local T = old.tellings or {}
        run.tellings.alt, run.tellings.made, run.tellings.fav = T.alt, T.made, T.fav
        -- the tale I sealed, outdone by a higher term: it stays mine, as my own telling
        if old.sealed and old.sealed.author == self.me and T.first then
            local mine = T.first
            mine.sealed, mine.mine, mine.kept = nil, true, true
            run.tellings.alt = run.tellings.alt or {}
            table.insert(run.tellings.alt, mine)
        end
        run.lateVotes = old.lateVotes
        for pug, per in pairs(old.testimony or {}) do
            for author, e in pairs(per) do
                local mine = run.testimony and run.testimony[pug] and run.testimony[pug][author]
                if not mine or (mine.at or 0) < (e.at or 0) then
                    run.testimony = run.testimony or {}
                    run.testimony[pug] = run.testimony[pug] or {}
                    run.testimony[pug][author] = e
                end
            end
        end
        self:RemoveRunCards(run.id)
    end
    -- the votes are the sealed ones, exactly
    run.votes = copy(s.votes or {})
    run.judging, run.readings, run.story, run.canon = nil, nil, nil, true
    self.db.runs[run.id] = run
    -- votes about this run still in flight count for nothing now
    if self.db.pendingVotes then
        local keep = {}
        for _, v in ipairs(self.db.pendingVotes) do if v.r ~= run.id then keep[#keep + 1] = v end end
        self.db.pendingVotes = keep
    end
    self.pendingJudgments[run.id] = nil
    self:ApplyRun(run)
    if not (old and old.sealed) then self:SealNotice(run) end
    self:Fire("TALES_CHANGED")
    if self.SealedCardsArrived then self:SealedCardsArrived(run) end -- (0.44.2) once per run, guarded inside
    return true
end

TS.handlers.JS = function(self, data, sender)
    if not self.db.settings.shareGuild then return end
    local run = TS.Deserialize(data)
    if type(run) ~= "table" or not run.id or type(run.members) ~= "table" or run.kind ~= "guild" then return end
    if run.guildName ~= self:MyGuild() or type(run.sealed) ~= "table" then return end
    -- the author sends their own seal (a catch-up copy comes from the author too)
    if run.sealed.author ~= sender or not run.members[sender] then return end
    run.sealed.term = tonumber(run.sealed.term) or 1
    local ok, why = self:AcceptSeal(run)
    -- a lower seal than the one I wrote (an author back after the next one took over): answer with mine, once a
    -- minute at most, so every copy ends up the same
    local mine = self.db.runs[run.id]
    if not ok and why == "outranked" and mine and mine.sealed and mine.sealed.author == self.me then
        self.sealAnswered = self.sealAnswered or {}
        if TS.now() - (self.sealAnswered[run.id] or 0) >= 60 then
            self.sealAnswered[run.id] = TS.now()
            self:Send("JS", TS.WireRun(mine), "GUILD")
        end
    end
end

------------------------------------------------------------------------
-- After the seal: my votes are mine alone
------------------------------------------------------------------------
function TS:CastLateVote(run, pug, vote)
    run.lateVotes = run.lateVotes or {}
    run.lateVotes[pug] = vote
    self:Fire("TALES_CHANGED")
end

-- my picks as I see them: after the seal, my private late vote where I cast one
function TS:LateOrSealedVote(run, pug)
    if run.sealed and run.lateVotes and run.lateVotes[pug] ~= nil then return run.lateVotes[pug] end
    return run.votes and run.votes[pug] and run.votes[pug][self.me]
end

-- run fn with my late votes standing in for my sealed ones (for my own retelling only), then put them back
function TS:WithMyLateVotes(run, fn, ...)
    if not (run.sealed and run.lateVotes and next(run.lateVotes)) then return fn(...) end
    run.votes = run.votes or {}
    local saved = {}
    for pug, v in pairs(run.lateVotes) do
        local had = run.votes[pug] ~= nil
        run.votes[pug] = run.votes[pug] or {}
        saved[pug] = { had = had, v = run.votes[pug][self.me] }
        run.votes[pug][self.me] = v ~= "" and v or nil
    end
    local res = { pcall(fn, ...) }
    for pug, s in pairs(saved) do
        if s.had then run.votes[pug][self.me] = s.v else run.votes[pug] = nil end
    end
    if not res[1] then error(res[2], 0) end
    return unpack(res, 2)
end

------------------------------------------------------------------------
-- A Tale Yet Untold: when a run is left unfinished, how does it end?
------------------------------------------------------------------------
function TS:AskTaleUntold()
    local p = self.paused
    if not p then return end
    if InCombatLockdown and InCombatLockdown() then self.untoldPending = true; return end
    self.untoldPending = nil
    if not StaticPopupDialogs then return end
    StaticPopupDialogs.TAVERNSCRIBE_UNTOLD = {
        text = "A Tale Yet Untold\n\nThe company has left %s unfinished. How does this tale end?\n\n"
            .. "|cffffd100Our Work Here Is Done|r\nThe run is over. Write the tale.\n\n"
            .. "|cffffd100The Road Awaits|r\nWe're going back. Hold the tale for now.\n\n"
            .. "|cffffd100Not Every Tale Ends in Victory|r\nWe're beaten. Write it as a lost battle.",
        button1 = "Our Work Here Is Done", button2 = "The Road Awaits", button3 = "Not Every Tale Ends in Victory",
        OnAccept = function() TS:ConcludeTale("done") end,
        OnCancel = function() end, -- the road awaits: the tale stays paused
        OnAlt = function() TS:ConcludeTale("defeat") end,
        timeout = 0, whileDead = true, hideOnEscape = true, preferredIndex = 3,
    }
    if StaticPopup_Show then StaticPopup_Show("TAVERNSCRIBE_UNTOLD", tostring(p.dungeon)) end
end

function TS:ConcludeTale(how)
    local p = self.paused
    if not p then return end
    p.conclusion = how
    self:FinishPaused(how == "defeat" and "not every tale ends in victory" or "our work here is done")
end

TS:RegisterEvent("PLAYER_REGEN_ENABLED", function(self)
    if self.untoldPending and self.paused then C_Timer.After(2, function() TS:AskTaleUntold() end) end
end)
TS:RegisterEvent("PLAYER_REGEN_DISABLED", function(self)
    if StaticPopup_Hide and StaticPopupDialogs and StaticPopupDialogs.TAVERNSCRIBE_UNTOLD then
        -- never in combat: put it away and ask again after the fight
        local shown = StaticPopup_Visible and StaticPopup_Visible("TAVERNSCRIBE_UNTOLD")
        if shown then StaticPopup_Hide("TAVERNSCRIBE_UNTOLD"); self.untoldPending = true end
    end
end)
