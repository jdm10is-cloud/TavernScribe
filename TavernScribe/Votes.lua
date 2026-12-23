-- TavernScribe: guildmates vote on the pugs they ran with
local ADDON, TS = ...

-- The vote grid: ten kinds of remark, each with praise, neutral and a warning, and four serious ones.
-- Each guildmate may give up to three, at most one from a row. Votes stay inside the guild: they are the
-- guild's memory of a stranger (would we have them back?), never sent to the pug.
TS.VOTE_ROWS = {
    { key = "tank",    label = "Tank",          role = "tank",
      { "Bulwark", "Exceptional protector" }, { "Guardian", "Reliable defense" }, { "Paper Shield", "Struggled to protect the group" } },
    { key = "healer",  label = "Healer",        role = "healer",
      { "Saint", "A lifesaver" }, { "Mender", "Dependable healing" }, { "Bandager", "Healing fell short" } },
    { key = "damage",  label = "Damage",        role = "damage",
      { "Champion", "Exceptional damage" }, { "Striker", "Reliable damage" }, { "Dull Blade", "Underwhelming damage" } },
    { key = "support", label = "Support",       role = "support",
      { "Pillar", "Made everyone stronger" }, { "Helping Hand", "Offered useful help" }, { "Loose Thread", "Added little to the company" } },
    { key = "perf",    label = "Performance",
      { "Paragon", "An example to the rest" }, { "Stalwart", "Solid, dependable" }, { "Burden", "Needed carrying" } },
    { key = "company", label = "Companionship",
      { "Kindred", "We'd gladly adventure with them again" }, { "Hearthmate", "Warm company at the fire" }, { "Grumbler", "Complained a lot" } },
    { key = "exp",     label = "Experience",
      { "Delvemaster", "Knew the dungeon inside out" }, { "Promising", "Shows real potential" }, { "Fledgling", "Still learning" } },
    { key = "style",   label = "Playstyle",
      { "Tactician", "Smart decisions" }, { "Maverick", "Unconventional, but it worked" }, { "Reckless", "Took needless risks, pulled extra" } },
    { key = "pace",    label = "Pace",
      { "Trailblazer", "Kept the company moving" }, { "Steady", "Kept a fair pace" }, { "Slowfoot", "Often left us waiting" } },
    { key = "rely",    label = "Reliability",
      { "Oathkeeper", "Their word held" }, { "Called Away", "Had to leave, and that's fine", leftOnly = true }, { "Oathbreaker", "Broke a commitment to the company" } },
}
-- needs every voter to have picked at least one of these (and two voters at least)
TS.VOTE_SERIOUS = {
    { "Ninja", "Took loot that wasn't theirs" }, { "Troll", "Ruined the run on purpose" },
    { "Deserter", "Abandoned the company mid-run", leftOnly = true }, { "Venomous", "Abusive or hateful" },
}
-- without that agreement, a serious pick counts as this warning instead
TS.SERIOUS_FALLBACK = { Ninja = "Oathbreaker", Deserter = "Oathbreaker", Troll = "Reckless", Venomous = "Grumbler" }
-- votes from before 0.20; (0.44.16) and the old Companionship middle word, now Hearthmate
TS.VOTE_ALIAS = { Hero = "Paragon", Laggard = "Slowfoot", Wanderer = "Burden", ["Called away"] = "Called Away", Jester = "Hearthmate" }
-- ...and the other way, for guildmates still on an older TavernScribe
local LEGACY = { Paragon = "Hero", Stalwart = "Stalwart", Fledgling = "Fledgling", ["Called Away"] = "Called away", Slowfoot = "Laggard",
    Burden = "Wanderer", Grumbler = "Grumbler", Reckless = "Reckless", Ninja = "Ninja", Troll = "Troll", Deserter = "Deserter", Venomous = "Venomous",
    Champion = "Hero", Saint = "Hero", Bulwark = "Hero", Pillar = "Hero", Kindred = "Stalwart", Delvemaster = "Hero" }

TS.VOTES, TS.VOTE_INFO = {}, {}
local TIER_RANK = { praise = 0, neutral = 100, warning = 200, serious = 300 }
for r, row in ipairs(TS.VOTE_ROWS) do
    for col, tier in ipairs({ "praise", "neutral", "warning" }) do
        local v = row[col]
        local info = { v = v[1], tip = v[2], tier = tier, row = row.key, leftOnly = v.leftOnly, rank = TIER_RANK[tier] + r }
        TS.VOTES[#TS.VOTES + 1] = info
        TS.VOTE_INFO[v[1]] = info
    end
end
for i, v in ipairs(TS.VOTE_SERIOUS) do
    local info = { v = v[1], tip = v[2], tier = "serious", row = "serious", leftOnly = v.leftOnly, rank = TIER_RANK.serious + i }
    TS.VOTES[#TS.VOTES + 1] = info
    TS.VOTE_INFO[v[1]] = info
end
local VALID = TS.VOTE_INFO
-- votes in the grid's order (praise, neutral, warning, serious), and which are warnings or serious
local VOTE_ORDER = {}
TS.SEVERE, TS.MILD = {}, {}
for _, tier in ipairs({ "praise", "neutral", "warning", "serious" }) do
    for _, v in ipairs(TS.VOTES) do
        if v.tier == tier then
            VOTE_ORDER[#VOTE_ORDER + 1] = v.v
            if tier == "serious" then TS.SEVERE[v.v] = TS.SERIOUS_FALLBACK[v.v] end
            if tier == "warning" then TS.MILD[v.v] = true end
        end
    end
end
TS.VOTE_ORDER = VOTE_ORDER

-- One voter's picks, from what was saved or sent ("Saint+Kindred+Slowfoot", or an old single vote)
function TS.ParsePicks(str)
    local out, rows = {}, {}
    if type(str) ~= "string" then return out end
    for part in str:gmatch("[^+]+") do
        local v = TS.VOTE_ALIAS[part] or part
        local info = VALID[v]
        if info and (info.row == "serious" or not rows[info.row]) then
            local dup = false
            for _, o in ipairs(out) do if o == v then dup = true end end
            if not dup then
                out[#out + 1] = v
                if info.row ~= "serious" then rows[info.row] = true end
            end
        end
    end
    return out
end
function TS.JoinPicks(list) return table.concat(list, "+") end

-- The pugs in a run: everyone not in my guild, in any run (a guild group with a few strangers, or a whole
-- group of strangers with me alone from the guild, or no guild at all)
-- everyone from outside the guild who was ever in the group during the run
function TS:PugsAll(run)
    local out = {}
    -- (0.45.11) a guildmate the run didn't recognize (the game hadn't sent their guild, and the roster never
    -- matched): fill it in from today's roster, only for my own guild's runs still open for voting
    if run.guildName and run.guildName == self:MyGuild() and TS.now() - (run.stop or TS.now()) <= 86400 then
        for name, m in pairs(run.members or {}) do
            if not m.guild and name ~= self.me and self:IsGuildmate(name) then m.guild = run.guildName end
        end
    end
    for name, m in pairs(run.members or {}) do
        local stranger
        if run.guildName then stranger = m.guild ~= run.guildName else stranger = name ~= self.me end
        if stranger and name ~= self.me then out[#out + 1] = name end
    end
    table.sort(out)
    return out
end

-- How much of the run someone took part in: "full", "replacement" (joined along the way), "partial" (left
-- before the end), or "roster" (in the group, but no recorded part: no damage, healing, damage taken, deaths,
-- kicks or dispels, and in no fight). Leaving early never takes away a vote.
function TS:Participation(run, name)
    local m = run.members and run.members[name]
    if not m then return nil end
    local st = m.stats or {}
    local any = false
    for _, k in ipairs({ "dmg", "heal", "taken", "deaths", "kicks", "dispels", "kills", "consum" }) do
        if (tonumber(st[k]) or 0) > 0 then any = true; break end
    end
    if not any and st.given then for _, v in pairs(st.given) do if (v or 0) > 0 then any = true end end end
    if not any then
        for _, f in pairs(run.meter or {}) do
            local fm = type(f) == "table" and f.members and f.members[name]
            if fm then any = true; break end
        end
    end
    if not any then
        -- only when the run has combat records at all: without the meter, nobody's part can be told apart
        local recorded = false
        for n, o in pairs(run.members) do
            local os = o.stats or {}
            if n ~= name and ((os.dmg or 0) + (os.heal or 0) + (os.taken or 0)) > 0 then recorded = true; break end
        end
        if recorded then return "roster", "in the group, no recorded part" end
    end
    local start, stop = run.start or 0, run.stop or TS.now()
    local late = m.joined and (m.joined - start) > 120
    local early = TS:LeftEarly(run, m)
    if late and early then return "partial", "joined along the way, left early" end
    if late then return "replacement", "joined along the way" end
    if early then return "partial", "left before the end" end
    return "full", "the whole run"
end

-- My own choices about who I judge (kept on this computer, never sent, never a ballot):
-- excluded (Exclude from Voting) and included (someone with no recorded part I chose to judge anyway)
local function choice(self, kind, run)
    self.db[kind] = self.db[kind] or {}
    return self.db[kind][run.id]
end
function TS:IsVoteExcluded(run, name) local t = choice(self, "voteExcluded", run); return t and t[name] or false end
function TS:IsVoteIncluded(run, name) local t = choice(self, "voteIncluded", run); return t and t[name] or false end
function TS:SetVoteExcluded(run, name, on)
    self.db.voteExcluded = self.db.voteExcluded or {}
    self.db.voteExcluded[run.id] = self.db.voteExcluded[run.id] or {}
    self.db.voteExcluded[run.id][name] = on or nil
end
function TS:SetVoteIncluded(run, name, on)
    self.db.voteIncluded = self.db.voteIncluded or {}
    self.db.voteIncluded[run.id] = self.db.voteIncluded[run.id] or {}
    self.db.voteIncluded[run.id][name] = on or nil
end

-- The state of my voting on a run, for the tale's bar: status ("none", "some", "all", "closed"), the button's
-- label, and how many I've reviewed. Nil when there's nobody to judge or it isn't a run I can vote on.
function TS:VoteStatus(run)
    if not run.members or not run.members[self.me] then return nil end
    if run.guildName and run.members[self.me].guild ~= run.guildName then return nil end
    local list = self:Pugs(run)
    if #list == 0 then return nil end
    local reviewed = 0
    for _, name in ipairs(list) do if #self:MyPicks(run, name) > 0 then reviewed = reviewed + 1 end end
    if TS.now() - (run.stop or 0) > 86400 then return "closed", "Voting Closed", reviewed end
    -- (0.43.1) sealed: votes now are mine alone (for my own retelling), never the guild's
    if run.sealed then return "sealed", "My Own Votes", reviewed end
    if reviewed == 0 then return "none", "Cast Your Votes", reviewed end
    if reviewed < #list then return "some", "Continue Voting", reviewed end
    return "all", "Review Votes", reviewed
end

-- Someone who left before the end, on a run left unfinished: whether their leaving is what ended it. Only the
-- player can say (the record shows a departure and an unfinished run, never the cause). Kept on this computer.
function TS:DepartureEnded(run, name)
    local t = self.db.voteConsequence and self.db.voteConsequence[run.id]
    return t and t[name] or false
end
function TS:SetDepartureEnded(run, name, on)
    self.db.voteConsequence = self.db.voteConsequence or {}
    self.db.voteConsequence[run.id] = self.db.voteConsequence[run.id] or {}
    self.db.voteConsequence[run.id][name] = on or nil
end

-- the pugs I'm asked to judge: those who took part (or I chose to include), less those I excused
function TS:Pugs(run)
    local out = {}
    for _, name in ipairs(self:PugsAll(run)) do
        local state = self:Participation(run, name)
        if (state ~= "roster" or self:IsVoteIncluded(run, name)) and not self:IsVoteExcluded(run, name) then out[#out + 1] = name end
    end
    return out
end

-- (0.45.19) raid role helpers
function TS.VoteRunIsRaid(run)
    if not run then return false end
    if TS.ClassRunIsRaid then return TS.ClassRunIsRaid(run) end
    return run.itype == "raid"
end
-- the median damage taken of everyone in the run who took any
function TS.RaidMedianTaken(run)
    local t = {}
    for _, o in pairs(run.members or {}) do
        local v = tonumber((o.stats or {}).taken) or 0
        if v > 0 then t[#t + 1] = v end
    end
    if #t == 0 then return 0 end
    table.sort(t)
    local h = math.floor(#t / 2)
    if #t % 2 == 1 then return t[h + 1] end
    return (t[h] + t[h + 1]) / 2
end
-- a raid tank candidate: took at least 1.5 times the raid's median, and a quarter or more of it was melee ("Attack":
-- enemies hitting them in front, not breath or fire on the floor). With no per-spell record (older runs), 3 times
-- the median instead.
TS.RAID_TANK = { median = 1.5, melee = 0.25, noSpells = 3, carry = 3 }
function TS.RaidTankCandidate(run, name)
    local m = run and run.members and run.members[name]
    local st = m and m.stats
    local taken = st and tonumber(st.taken) or 0
    if taken <= 0 then return false end
    local med = TS.RaidMedianTaken(run)
    if med <= 0 then return false end
    local by = st.takenBy
    if type(by) == "table" and next(by) then
        local melee = tonumber(by.Attack) or 0
        return taken >= med * TS.RAID_TANK.median and melee >= taken * TS.RAID_TANK.melee, med
    end
    return taken >= med * TS.RAID_TANK.noSpells, med
end
-- the least healing for others that makes a raid healer: a tenth of the raid's top healer, never under 1,000
function TS.RaidHealFloor(run)
    local top = 0
    for _, o in pairs(run.members or {}) do
        local h = (TS.HealForOthers and TS.HealForOthers(o)) or (o.stats or {}).heal or 0
        if h > top then top = h end
    end
    return math.max(1000, top * 0.10)
end

-- What a pug did in the run, for putting their row first in the vote grid
function TS:VoteRole(run, name)
    local m = run.members[name]
    if not m then return nil end
    local st = m.stats or {}
    local dmg, heal, taken = st.dmg or 0, (TS.HealForOthers and TS.HealForOthers(m)) or st.heal or 0, st.taken or 0
    local topTaken, most = true, taken
    for n, o in pairs(run.members) do
        local t = (o.stats or {}).taken or 0
        if n ~= name and t > taken then topTaken = false end
        if t > most then most = t end
    end
    local tankClass = m.class == "WARRIOR" or m.class == "DRUID" or m.class == "PALADIN" or m.class == "SHAMAN"
    -- (0.44.20) a known Protection spec who really stood in front (at least 40% of what the main tank took) is a
    -- tank, second tank of a two-tank run included; checked before healing, since a prot paladin's own heals
    -- shouldn't make them the healer
    if m.spec == "Protection" and taken > 0 and taken >= most * 0.4 then return "tank" end
    -- healing counts only for a class that can heal others (a warlock's drains and a hunter's pet heals are
    -- their own business), and only as a real share of the company's healing
    local canHeal = m.class == "PRIEST" or m.class == "PALADIN" or m.class == "SHAMAN" or m.class == "DRUID"
    -- (0.45.19) a raid: many healers and several tanks share the work, so a share of the whole raid can't name
    -- them. A healer heals others more than they deal damage and clears a floor (a tenth of the raid's top
    -- healer, never under 1,000); a tank is a raid tank candidate (TS.RaidTankCandidate)
    if TS.VoteRunIsRaid(run) then
        if canHeal and heal > dmg and heal >= TS.RaidHealFloor(run) then return "healer" end
        if (tankClass or m.spec == "Protection") and TS.RaidTankCandidate(run, name) then return "tank" end
        -- no per-spell record (older runs): the older rules still name the main tank and an off-tank
        local by = st.takenBy
        if tankClass and taken > 0 and not (type(by) == "table" and next(by)) then
            if topTaken or (taken >= most * 0.5 and taken >= dmg * 0.75) then return "tank" end
        end
        if m.class == "SHAMAN" and ((st.totems or 0) > 0 or (st.wf or 0) > 0) and heal > dmg * 0.2 then return "support" end
        return "damage"
    end
    local partyHeal = 0
    for _, o in pairs(run.members) do partyHeal = partyHeal + ((TS.HealForOthers and TS.HealForOthers(o)) or (o.stats or {}).heal or 0) end
    if canHeal and heal > 0 and heal > dmg * 0.8 and heal >= partyHeal * 0.25 then return "healer" end
    -- tanking: took the most of anyone, as a class that can tank (shamans too); a hunter's or warlock's pet
    -- taking hits doesn't make its owner the tank
    if topTaken and taken > 0 and tankClass then return "tank" end
    -- (0.44.20) an off-tank with no spec known: took at least half of what the main tank took, and more than three
    -- quarters of their own damage dealt (a fury warrior or a rogue who ate a cleave deals far more than they take)
    if tankClass and taken > 0 and taken >= most * 0.5 and taken >= dmg * 0.75 then return "tank" end
    if m.class == "SHAMAN" and ((st.totems or 0) > 0 or (st.wf or 0) > 0) and heal > dmg * 0.2 then return "support" end
    return "damage"
end

-- The guild's verdict on a pug, from every voter's picks:
--   picks   = { { v = "Saint", n = 2 }, ... } most chosen first (ties to the kinder one)
--   serious = { { v = "Venomous", n = 2, all = true }, ... } only when every voter picked something serious
--   voters  = how many guildmates voted
function TS:VoteVerdict(run, pug)
    local votes = run.votes and run.votes[pug]
    if not votes then return nil end
    local voters, everySerious = 0, true
    local each = {}
    for voter, str in pairs(votes) do
        local picks = TS.ParsePicks(str)
        if #picks > 0 then
            voters = voters + 1
            local any = false
            for _, v in ipairs(picks) do if VALID[v].tier == "serious" then any = true end end
            if not any then everySerious = false end
            each[#each + 1] = picks
        end
    end
    if voters == 0 then return nil end
    -- every ballot cast has a serious vote (one voter alone is unanimous; anyone who didn't vote doesn't count)
    local serious = everySerious
    local count, sCount = {}, {}
    for _, picks in ipairs(each) do
        local seen = {}
        for _, v in ipairs(picks) do
            if VALID[v].tier == "serious" then
                if serious then sCount[v] = (sCount[v] or 0) + 1
                else
                    local w = TS.SERIOUS_FALLBACK[v]
                    if w and not seen[w] then seen[w] = true; count[w] = (count[w] or 0) + 1 end
                end
            elseif not seen[v] then
                seen[v] = true
                count[v] = (count[v] or 0) + 1
            end
        end
    end
    local function sorted(t)
        local list = {}
        for v, n in pairs(t) do list[#list + 1] = { v = v, n = n, all = n == voters } end
        table.sort(list, function(a, b)
            if a.n ~= b.n then return a.n > b.n end
            return VALID[a.v].rank < VALID[b.v].rank
        end)
        return list
    end
    return { picks = sorted(count), serious = serious and sorted(sCount) or nil, voters = voters }
end

-- The one word the guild would use (the top serious verdict when there is one)
function TS:VoteResult(run, pug)
    local v = self:VoteVerdict(run, pug)
    if not v then return nil end
    if v.serious and v.serious[1] then return v.serious[1].v end
    return v.picks[1] and v.picks[1].v or nil
end

-- "Saint, Kindred" for the tale page
function TS:VoteSummary(run, pug)
    local v = self:VoteVerdict(run, pug)
    if not v then return nil end
    local parts = {}
    for _, s in ipairs(v.serious or {}) do parts[#parts + 1] = "|cffff4040" .. s.v .. (s.n > 1 and (" x" .. s.n) or "") .. "|r" end
    for i, p in ipairs(v.picks) do
        if i > 6 then parts[#parts + 1] = "|cffaaaaaa+" .. (#v.picks - 6) .. " more|r"; break end
        parts[#parts + 1] = TS.VoteColor(p.v) .. self:VoteName(p.v, run.members and run.members[pug]) .. (p.n > 1 and (" x" .. p.n) or "") .. "|r"
    end
    return table.concat(parts, ", "), v.voters
end

-- Recount a pug's reputation from every run we know
function TS:RecountReputation(pug)
    local p = self:Player(pug, true)
    p.votes = {}
    for _, run in pairs(self.db.runs) do
        if run.members and run.members[pug] then
            local v = self:VoteVerdict(run, pug)
            if v then
                for _, s in ipairs(v.serious or {}) do p.votes[s.v] = (p.votes[s.v] or 0) + 1 end
                for _, pk in ipairs(v.picks) do p.votes[pk.v] = (p.votes[pk.v] or 0) + 1 end
            end
        end
    end
end

-- Every reputation rebuilt from the ballots themselves, with the current rules (so a verdict counted under an
-- older rule, like a lone Ninja once turned into Oathbreaker, is corrected everywhere it shows)
function TS:RecountAllReputations()
    local pugs = {}
    for _, run in pairs(self.db.runs or {}) do
        for pug in pairs(run.votes or {}) do pugs[pug] = true end
    end
    for pug in pairs(pugs) do self:RecountReputation(pug) end
    -- anyone holding votes with no ballots left behind them (cleared, or runs forgotten)
    for name, p in pairs(self.db.players or {}) do
        if p.votes and next(p.votes) and not pugs[name] then self:RecountReputation(name) end
    end
end
TS:On("READY", function(self) TS.Safe("recount", self.RecountAllReputations, self) end)

-- the colour of a vote by its kind: praise green, neutral silver, warning amber, serious red
function TS.VoteColor(v)
    local info = TS.VOTE_INFO[v]
    local tier = info and info.tier
    return (tier == "praise" and "|cff40ff40") or (tier == "neutral" and "|cffd8d8d8") or (tier == "warning" and "|cffffb040")
        or (tier == "serious" and "|cffff4040") or "|cffffffff"
end

-- My picks for a pug (a list, or "" to take my vote back)
function TS:MyPicks(run, pug)
    -- (0.43.1) after the seal, my private vote where I cast one
    if run.sealed and self.LateOrSealedVote then return TS.ParsePicks(self:LateOrSealedVote(run, pug)) end
    return TS.ParsePicks(run.votes and run.votes[pug] and run.votes[pug][self.me])
end

-- Turn one vote on or off in my picks: one per row (picking another in the row swaps it), as many rows as they like
function TS:TogglePick(runId, pug, vote)
    local run = self.db.runs[runId]
    local info = VALID[vote]
    if not run or not info then return false end
    local picks = self:MyPicks(run, pug)
    for i, v in ipairs(picks) do
        if v == vote then table.remove(picks, i); self:CastVote(runId, pug, TS.JoinPicks(picks)); return true end
    end
    if info.row ~= "serious" then
        for i, v in ipairs(picks) do
            if VALID[v].row == info.row then picks[i] = vote; self:CastVote(runId, pug, TS.JoinPicks(picks)); return true end
        end
    end
    picks[#picks + 1] = vote
    self:CastVote(runId, pug, TS.JoinPicks(picks))
    return true
end

function TS:CastVote(runId, pug, vote)
    local run = self.db.runs[runId]
    if not run then return end
    local picks = TS.ParsePicks(vote)
    vote = TS.JoinPicks(picks)
    -- (0.43.1) after the seal a vote stays on this computer: never sent, never counted
    if run.sealed then return self:CastLateVote(run, pug, vote) end
    run.votes = run.votes or {}
    run.votes[pug] = run.votes[pug] or {}
    run.votes[pug][self.me] = vote ~= "" and vote or nil
    -- (0.40) a ballot withdrawn takes its testimony with it
    if vote == "" and self:MyTestimony(run, pug) then self:SetTestimony(runId, pug, "", true) end
    run.story = nil
    self:RecountReputation(pug)
    -- v: one vote an older TavernScribe understands; m: all my picks, for 0.20 and later
    local legacy = picks[1] and (LEGACY[picks[1]] or "Stalwart") or nil
    local msg = TS.Serialize({ r = runId, p = pug, v = legacy, m = vote })
    -- votes stay in the guild: never sent to the group, where a pug running TavernScribe would see them.
    -- To the guild channel, or (with guild sharing off) a whisper to each guildmate who was on the run.
    if self:MyGuild() then
        if self.db.settings.shareGuild then
            self:Send("VO", msg, "GUILD")
        else
            for name, m in pairs(run.members) do
                if name ~= self.me and run.guildName and m.guild == run.guildName then self:Send("VO", msg, "WHISPER", name) end
            end
        end
    end
    -- (0.43.1) every pug judged: my part in the company's judgment is done
    if run.judging and not self:NeedsMyVote(run) then self:JudgmentDone(run) end
    self:Fire("TALES_CHANGED")
end

------------------------------------------------------------------------
-- (0.40) The Company's Testimony: a few written words that explain a ballot. Positive, neutral, negative or
-- mixed. It travels with the ballot, the same way and to the same people (guild members who run TavernScribe;
-- never the group, never the adventurer). It is not a vote and changes no count. It can be
-- written, edited or retracted while the ballot can (until voting closes, a day after the run). Each author's
-- account is kept as their own; the newest version of it wins, and a retraction is remembered so an older copy
-- arriving later can't bring it back.
------------------------------------------------------------------------
TS.TESTIMONY_MAX = 500
function TS:MyTestimony(run, pug)
    local e = run and run.testimony and run.testimony[pug] and run.testimony[pug][self.me]
    return e and e.x and e.x ~= "" and e.x or nil
end
function TS:CanTestify(run, pug)
    if not run or TS.now() - (run.stop or 0) > 86400 then return false, "Voting has closed for this expedition." end
    if #self:MyPicks(run, pug) == 0 then return false, "Cast a ballot first: testimony explains a ballot." end
    return true
end
local function keepTestimony(run, pug, author, e)
    if type(e) ~= "table" or type(e.at) ~= "number" then return false end
    run.testimony = run.testimony or {}
    run.testimony[pug] = run.testimony[pug] or {}
    local old = run.testimony[pug][author]
    if old and (old.at or 0) >= e.at then return false end
    local x = type(e.x) == "string" and e.x:sub(1, TS.TESTIMONY_MAX) or ""
    run.testimony[pug][author] = { x = x ~= "" and x or nil, at = e.at }
    return true
end
TS.KeepTestimony = keepTestimony
function TS:SetTestimony(runId, pug, text, force)
    local run = self.db.runs[runId]
    if not run then return false end
    if not force then
        local ok, why = self:CanTestify(run, pug)
        if not ok then return false, why end
    end
    text = (text or ""):gsub("^%s+", ""):gsub("%s+$", ""):gsub("[\1\2]", "")
    text = text:sub(1, TS.TESTIMONY_MAX)
    local at = math.max(TS.now(), ((run.testimony and run.testimony[pug] and run.testimony[pug][self.me] or {}).at or 0) + 1)
    keepTestimony(run, pug, self.me, { x = text, at = at })
    local msg = TS.Serialize({ r = runId, p = pug, x = text, at = at })
    if self:MyGuild() then
        if self.db.settings.shareGuild then
            self:Send("TE", msg, "GUILD")
        else
            for name, m in pairs(run.members) do
                if name ~= self.me and run.guildName and m.guild == run.guildName then self:Send("TE", msg, "WHISPER", name) end
            end
        end
    end
    self:Fire("TALES_CHANGED")
    return true
end
TS.handlers.TE = function(self, data, sender)
    local t = TS.Deserialize(data)
    if type(t) ~= "table" or not t.r or not t.p or type(t.at) ~= "number" then return end
    if t.p == self.me or t.p == sender then return end
    local run = self.db.runs[t.r]
    if not run then
        self.db.pendingTestimony = self.db.pendingTestimony or {}
        table.insert(self.db.pendingTestimony, { r = t.r, p = t.p, x = t.x, at = t.at, from = sender })
        return
    end
    if not run.members[t.p] or not run.members[sender] then return end
    -- written while the ballot could still change: a day after the run (a few minutes' grace for clocks)
    if run.stop and t.at > run.stop + 86400 + 600 then return end
    if keepTestimony(run, t.p, sender, { x = t.x, at = t.at }) then self:Fire("TALES_CHANGED") end
end
-- Everything written about someone, by expedition, newest first: { run, entries = { { author, text, at, picks } }, ballots }
function TS:TestimonyFor(name)
    local out = {}
    for _, run in pairs(self.db.runs or {}) do
        local per = run.testimony and run.testimony[name]
        local entries = {}
        for author, e in pairs(per or {}) do
            if e.x and e.x ~= "" then
                entries[#entries + 1] = { author = author, text = e.x, at = e.at, picks = TS.ParsePicks(run.votes and run.votes[name] and run.votes[name][author]) }
            end
        end
        if #entries > 0 then
            table.sort(entries, function(a, b) return (a.at or 0) > (b.at or 0) end)
            local ballots = 0
            for _ in pairs(run.votes and run.votes[name] or {}) do ballots = ballots + 1 end
            out[#out + 1] = { run = run, entries = entries, ballots = ballots }
        end
    end
    table.sort(out, function(a, b) return (a.run.stop or 0) > (b.run.stop or 0) end)
    return out
end

TS.handlers.VO = function(self, data, sender)
    local t = TS.Deserialize(data)
    if type(t) ~= "table" or not t.r or not t.p then return end
    t.v = t.m or t.v -- all their picks when they sent them (0.20+), else their one vote
    if type(t.v) ~= "string" then return end
    if t.p == self.me or t.p == sender then return end -- a vote is never about the one reading it, or by its subject
    local run = self.db.runs[t.r]
    if not run then
        -- (0.44) display-only record from a verified guildmate (a retraction, an empty vote, removes it)
        self:HearVote(t.r, t.p, sender, t.v, TS.now())
        -- the tale hasn't reached us yet; keep the vote for when it does
        self.db.pendingVotes = self.db.pendingVotes or {}
        table.insert(self.db.pendingVotes, { r = t.r, p = t.p, v = t.v, from = sender, at = TS.now() })
        return
    end
    if not run.members[t.p] or not run.members[sender] then return end -- only people who were there
    if run.sealed then return end -- (0.43.1) after the seal nobody's vote counts
    run.votes = run.votes or {}
    run.votes[t.p] = run.votes[t.p] or {}
    if run.votes[t.p][sender] == t.v then return end
    run.votes[t.p][sender] = t.v
    run.story = nil
    self:RecountReputation(t.p)
    self:Fire("TALES_CHANGED")
end

------------------------------------------------------------------------
-- (0.44) Votes heard for runs we don't hold. A small per-person record for the profile only: guild-only
-- (the voter must be a verified guildmate, I must be in a guild), never counted in reputation, never sent on.
-- Votes cast after a seal never leave their caster's computer, so none can arrive here. A run that reaches
-- us later is judged by its own ballots and its heard votes are dropped.
------------------------------------------------------------------------
function TS:HearVote(runId, pug, voter, vote, at)
    if type(runId) ~= "string" and type(runId) ~= "number" then return false end
    if type(pug) ~= "string" or type(voter) ~= "string" or type(vote) ~= "string" then return false end
    if pug == self.me or pug == voter or not self:MyGuild() or not self:IsGuildmate(voter) then return false end
    local H = self.db.heardVotes
    if vote == "" then
        local per = H and H[pug]
        if per then
            per[runId .. "|" .. voter] = nil
            if not next(per) then H[pug] = nil end
        end
        return true
    end
    if #TS.ParsePicks(vote) == 0 then return false end
    self.db.heardVotes = H or {}
    H = self.db.heardVotes
    H[pug] = H[pug] or {}
    H[pug][runId .. "|" .. voter] = { r = runId, by = voter, v = vote, at = at }
    return true
end

-- heard votes about one person, newest first, skipping runs we now hold
function TS:HeardVotesFor(name)
    local out = {}
    for key, e in pairs(self.db.heardVotes and self.db.heardVotes[name] or {}) do
        if self.db.runs[e.r] then self.db.heardVotes[name][key] = nil
        else out[#out + 1] = e end
    end
    table.sort(out, function(a, b) return (a.at or 0) > (b.at or 0) end)
    return out
end

-- ask the guild for the votes its members cast on runs I don't hold (like the tale catch-up)
function TS:SendVoteCatchUp()
    if not self.db.settings.shareGuild or not IsInGuild() or not self:MyGuild() then return end
    local ids = {}
    for id, run in pairs(self.db.runs) do if run.kind == "guild" then ids[#ids + 1] = id end end
    table.sort(ids)
    local list = {}
    for i = 1, math.min(60, #ids) do list[i] = ids[i] end
    self:Send("VQ", TS.Serialize(list), "GUILD")
end
TS:On("READY", function(self) C_Timer.After(35, function() TS:SendVoteCatchUp() end) end)

TS.handlers.VQ = function(self, data, sender)
    if not self.db.settings.shareGuild or not self:IsGuildmate(sender) then return end
    local have = {}
    for _, id in ipairs(TS.Deserialize(data) or {}) do have[id] = true end
    local cutoff = TS.now() - 30 * 86400
    local out = {}
    for id, run in pairs(self.db.runs) do
        -- only my own ballots, and only those cast before any seal (run.votes never holds a later one)
        if run.kind == "guild" and not have[id] and (run.stop or 0) > cutoff and run.guildName == self:MyGuild() then
            for pug, per in pairs(run.votes or {}) do
                if per[self.me] and per[self.me] ~= "" then out[#out + 1] = { r = id, p = pug, m = per[self.me], at = run.stop } end
            end
        end
    end
    table.sort(out, function(a, b) return (a.at or 0) > (b.at or 0) end)
    local part = {}
    for i = 1, math.min(40, #out) do part[i] = out[i] end
    if #part > 0 then self:Send("VR", TS.Serialize(part), "WHISPER", sender) end
end

TS.handlers.VR = function(self, data, sender)
    local list = TS.Deserialize(data)
    if type(list) ~= "table" or not self.db.settings.shareGuild then return end
    local n = 0
    for i, e in ipairs(list) do
        if i > 40 then break end
        if type(e) == "table" and e.r and not self.db.runs[e.r] and type(e.at) == "number"
            and self:HearVote(e.r, e.p, sender, e.m, e.at) then n = n + 1 end
    end
    if n > 0 then self:Fire("TALES_CHANGED") end
end

function TS:ApplyPendingVotes(run)
    local list = self.db.pendingVotes
    if not list then return end
    local keep = {}
    for _, v in ipairs(list) do
        if v.r == run.id then
            if run.members[v.p] and run.members[v.from] and not run.sealed then
                run.votes = run.votes or {}
                run.votes[v.p] = run.votes[v.p] or {}
                run.votes[v.p][v.from] = v.v
            end
        elseif TS.now() - (v.at or 0) < 86400 then
            keep[#keep + 1] = v
        end
    end
    self.db.pendingVotes = keep
    -- (0.40) testimony that arrived before its tale
    local tkeep = {}
    for _, e in ipairs(self.db.pendingTestimony or {}) do
        if e.r == run.id then
            if run.members[e.p] and run.members[e.from] then keepTestimony(run, e.p, e.from, { x = e.x, at = e.at }) end
        elseif TS.now() - (e.at or 0) < 86400 * 2 then
            tkeep[#tkeep + 1] = e
        end
    end
    self.db.pendingTestimony = tkeep
end

-- Should I be asked to vote on this run?
function TS:NeedsMyVote(run)
    -- any run I was on, whether I went with my guild, alone among strangers, or without a guild
    if not run.members[self.me] then return false end
    if run.sealed then return false end -- (0.43.1) the judgment is sealed
    if run.guildName and run.members[self.me].guild ~= run.guildName then return false end
    if TS.now() - (run.stop or 0) > 86400 then return false end
    for _, pug in ipairs(self:Pugs(run)) do
        if not (run.votes and run.votes[pug] and run.votes[pug][self.me]) then return true end
    end
    return false
end

------------------------------------------------------------------------
-- Names that fit the adventurer. The vote underneath never changes (a Dreadweaver counts exactly as a
-- Champion, for consensus, the tale and reputation, and a change of spec loses nothing); only the word shown
-- and told changes. Spec first when it's reliably known (not a hybrid), the class otherwise.
------------------------------------------------------------------------
local DMG = function(a, b, c) return { Champion = a, Striker = b, ["Dull Blade"] = c } end
TS.VOTE_CLASS_NAMES = {
    WARRIOR = DMG("Champion", "Striker", "Dull Blade"),
    ROGUE   = DMG("Deathdealer", "Cutthroat", "Blunt Dagger"),
    HUNTER  = DMG("Deadeye", "Huntsman", "Stray Arrow"),
    MAGE    = DMG("Archmage", "Spellweaver", "Fading Spark"),
    WARLOCK = DMG("Dreadweaver", "Hexweaver", "Waning Curse"),
    PRIEST  = DMG("Harbinger", "Mindweaver", "Faint Whisper"),
    SHAMAN  = DMG("Elementbringer", "Elementweaver", "Fading Elements"),
    DRUID   = DMG("Wildbringer", "Wildcaller", "Withered Thorn"),
    PALADIN = DMG("Justicar", "Crusader", "Dimmed Light"),
}
-- tanks and healers who don't fit "shield" or "saint"
local TANK = function(a, b, c) return { Bulwark = a, Guardian = b, ["Paper Shield"] = c } end
local HEAL = function(a, b, c) return { Saint = a, Mender = b, Bandager = c } end
for k, v in pairs(TANK("Ironhide", "Protector", "Softclaw")) do TS.VOTE_CLASS_NAMES.DRUID[k] = v end
for k, v in pairs(HEAL("Lifebringer", "Lifekeeper", "Withered Bloom")) do TS.VOTE_CLASS_NAMES.DRUID[k] = v end
for k, v in pairs(TANK("Earthwarden", "Guardian", "Crumbling Stone")) do TS.VOTE_CLASS_NAMES.SHAMAN[k] = v end
for k, v in pairs(HEAL("Spiritwarden", "Mender", "Waning Spirit")) do TS.VOTE_CLASS_NAMES.SHAMAN[k] = v end
-- by spec and by hybrid: the catalogue in Data/SpecNames.lua
TS.VOTE_SPEC_NAMES = TS.SPEC_VOTE_NAMES

-- the word shown for vote id v, for this adventurer (a member record or a player record)
-- Known hybrid first (its name from both trees: Spiritfang), then the known spec (for a hybrid, its main tree),
-- then the class, then the vote's own name. Nothing is guessed: no spec, no spec name. A run's member record keeps
-- the spec they had in that run, so a vote from back then keeps its name after a respec.
function TS:VoteName(v, who)
    if not who then return v end
    local class = who.class or "?"
    local spec = who.spec
    if spec == "Hybrid" then
        local trees = TS.SpecTrees and TS.SpecTrees(who)
        local hy = trees and #trees == 2 and TS.HybridName(class, trees[1], trees[2])
        local t = hy and TS.VOTE_SPEC_NAMES[class .. ":" .. hy]
        if t and t[v] then return t[v] end
        t = trees and TS.VOTE_SPEC_NAMES[class .. ":" .. trees[1]]
        if t and t[v] then return t[v] end
    elseif spec then
        local t = TS.VOTE_SPEC_NAMES[class .. ":" .. spec]
        if t and t[v] then return t[v] end
    end
    local t = TS.VOTE_CLASS_NAMES[class]
    return t and t[v] or v
end

------------------------------------------------------------------------
-- Which combat rows a class can be voted on. Class decides what's possible; spec and what they actually did
-- in the run decide which rows are highlighted. Support and the universal rows are for everyone.
------------------------------------------------------------------------
TS.VOTE_CLASS_ROLES = {
    WARRIOR = { damage = true, tank = true, support = true },
    PALADIN = { damage = true, tank = true, healer = true, support = true },
    HUNTER  = { damage = true, support = true },
    ROGUE   = { damage = true, support = true },
    PRIEST  = { damage = true, healer = true, support = true },
    SHAMAN  = { damage = true, tank = true, healer = true, support = true },
    MAGE    = { damage = true, support = true },
    WARLOCK = { damage = true, support = true },
    DRUID   = { damage = true, tank = true, healer = true, support = true },
}
-- what a spec usually brings (highlighted, never the only rows shown)
TS.VOTE_SPEC_ROLES = {
    ["WARRIOR:Protection"] = { tank = true, support = true }, ["WARRIOR:Fury"] = { damage = true }, ["WARRIOR:Arms"] = { damage = true, support = true },
    ["PALADIN:Holy"] = { healer = true, support = true }, ["PALADIN:Protection"] = { tank = true, support = true }, ["PALADIN:Retribution"] = { damage = true, support = true },
    ["PRIEST:Holy"] = { healer = true }, ["PRIEST:Discipline"] = { healer = true, support = true }, ["PRIEST:Shadow"] = { damage = true, support = true },
    ["SHAMAN:Elemental"] = { damage = true, support = true }, ["SHAMAN:Enhancement"] = { damage = true, tank = true, support = true },
    ["SHAMAN:Restoration"] = { healer = true, support = true },
    ["DRUID:Feral"] = { damage = true, tank = true }, ["DRUID:Balance"] = { damage = true, support = true }, ["DRUID:Restoration"] = { healer = true, support = true },
}
local HEAL_TREES = { Restoration = "healer", Holy = "healer", Discipline = "healer", Protection = "tank" }
-- rows for this adventurer: shown (class can do it, or the run shows they did), and highlighted (spec or the run)
-- (0.44.1) which remark rows show at once, and which wait behind "More remarks": the player's own role row (tank,
-- healer or damage; damage when unknown), Performance, Companionship and Reliability first. Support applies to
-- any class, so it sits in More remarks for everyone, with Experience, Playstyle, Pace and the other two role rows.
-- Returns { main = { row indexes }, more = { row indexes }, roleIndex }.
function TS:VoteLayout(run, name)
    local idx = {}
    for i, row in ipairs(TS.VOTE_ROWS) do idx[row.key] = i end
    local role
    for _, r in ipairs(self:VoteRows(run, name)) do
        local k = r.def.role
        if (r.did or r.hi) and (k == "tank" or k == "healer" or k == "damage") then role = k; break end
    end
    role = role or "damage"
    local main, more = { idx[role], idx.perf, idx.company, idx.rely }, { idx.support }
    for _, k in ipairs({ "exp", "style", "pace" }) do more[#more + 1] = idx[k] end
    for _, k in ipairs({ "tank", "healer", "damage" }) do if k ~= role then more[#more + 1] = idx[k] end end
    return { main = main, more = more, roleIndex = idx[role] }
end

function TS:VoteRows(run, name)
    local m = run.members[name] or {}
    local roles = TS.VOTE_CLASS_ROLES[m.class or ""] or { damage = true, tank = true, healer = true, support = true }
    local did = self:VoteRole(run, name)
    local hi = {}
    if did then hi[did] = true end
    local spec = m.spec
    local sr = spec and spec ~= "Hybrid" and TS.VOTE_SPEC_ROLES[(m.class or "?") .. ":" .. spec]
    for k in pairs(sr or {}) do hi[k] = true end
    -- a hybrid: both trees' roles (an Enhancement/Restoration shaman: damage, tank, healer, support)
    if spec == "Hybrid" and type(m.specTrees) == "string" then
        for tree in m.specTrees:gmatch("[^/]+") do
            local r = TS.VOTE_SPEC_ROLES[(m.class or "?") .. ":" .. tree]
            for k in pairs(r or {}) do hi[k] = true end
        end
    end
    local out = {}
    for r, row in ipairs(TS.VOTE_ROWS) do
        local show = not row.role or roles[row.role] or row.role == did
        if show then out[#out + 1] = { index = r, def = row, did = row.role ~= nil and row.role == did, hi = row.role ~= nil and hi[row.role] == true } end
    end
    -- what they did first, then what their spec brings, then the rest in the usual order
    table.sort(out, function(a, b)
        local ka = (a.did and 0) or (a.hi and 1) or 2
        local kb = (b.did and 0) or (b.hi and 1) or 2
        if ka ~= kb then return ka < kb end
        return a.index < b.index
    end)
    return out
end
