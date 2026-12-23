-- TavernScribe: finishing tales, sharing them with the guild, and handing pugs their cards
local ADDON, TS = ...

local STATS_WAIT = 6       -- seconds to collect other TavernScribe users' own numbers before awarding cards
local RELATIONSHIPS = { { 50, "rideordie" }, { 25, "partners" }, { 5, "familiar" } }

------------------------------------------------------------------------
-- Cards and reputations from a stored tale
------------------------------------------------------------------------
local function addCard(p, card)
    for _, c in ipairs(p.cards) do
        if c.r == card.r and c.c == card.c and (c.w or "") == (card.w or "") then return false end
    end
    table.insert(p.cards, card)
    return true
end

function TS:RemoveRunCards(runId)
    for _, p in pairs(self.db.players) do
        for i = #(p.cards or {}), 1, -1 do
            if p.cards[i].r == runId and not p.cards[i].bond then table.remove(p.cards, i) end
        end
    end
end

------------------------------------------------------------------------
-- (0.43.3) Group bonds: the same three, four or five (me among them) across many runs. A group's count is the
-- number of my stored runs where every one of them was there (a bigger company still counts for each smaller
-- group in it), so runs before 0.43.3 count too. A group already past a tier gets its highest card once, at the
-- next run where all of them are together; after that, one at each new tier. Old runs never get one.
-- In one run the biggest group wins: a smaller group (or a pair) whose members are all in a card awarded in that
-- run gets nothing then; a smaller group's own card comes at a later run where nothing bigger covers it.
------------------------------------------------------------------------
local GROUPS = { [3] = "trio", [4] = "quartet", [5] = "fivesome" }
local GROUP_TIERS = { 50, 25, 5 }
TS.GROUP_SIZES, TS.GROUP_TIERS = GROUPS, GROUP_TIERS
function TS.IsGroupBond(id)
    local fam = type(id) == "string" and id:match("^(%a+)%d+$")
    return fam == "trio" or fam == "quartet" or fam == "fivesome"
end

function TS:GroupRunCount(names)
    local n = 0
    for _, r in pairs(self.db.runs or {}) do
        local all = type(r.members) == "table"
        if all then for _, nm in ipairs(names) do if not r.members[nm] then all = false break end end end
        if all then n = n + 1 end
    end
    return n
end

-- returns the set of names covered by a group card awarded in this run
function TS:AwardGroupBonds(run)
    local covered = {}
    local db = self.db
    db.groupBonds = db.groupBonds or {}
    -- runs that ended before group bonds existed here never get one (six hours' grace for the run being sealed now)
    db.groupSince = db.groupSince or (time() - 6 * 3600)
    if (run.stop or run.start or 0) < db.groupSince then return covered end
    local others = {}
    for name in pairs(run.members or {}) do if name ~= self.me then others[#others + 1] = name end end
    table.sort(others)
    local k = #others
    if k < 2 or k > 4 then return covered end
    local cands = {}
    for mask = 1, 2 ^ k - 1 do
        local set = { self.me }
        for i = 1, k do if math.floor(mask / 2 ^ (i - 1)) % 2 == 1 then set[#set + 1] = others[i] end end
        if GROUPS[#set] then
            table.sort(set)
            local key = table.concat(set, ",")
            local got = db.groupBonds[key] or 0
            local n = self:GroupRunCount(set)
            for _, t in ipairs(GROUP_TIERS) do
                if n >= t then
                    if t > got then cands[#cands + 1] = { set = set, key = key, tier = t, n = n } end
                    break
                end
            end
        end
    end
    table.sort(cands, function(a, b)
        if #a.set ~= #b.set then return #a.set > #b.set end
        if a.tier ~= b.tier then return a.tier > b.tier end
        if a.n ~= b.n then return a.n > b.n end
        return a.key < b.key
    end)
    local awarded = {}
    for _, c in ipairs(cands) do
        local inside = false
        for _, a in ipairs(awarded) do
            local all = true
            for _, nm in ipairs(c.set) do if not a.has[nm] then all = false break end end
            if all then inside = true break end
        end
        if not inside then
            c.has = {}
            for _, nm in ipairs(c.set) do c.has[nm] = true; covered[nm] = true end
            awarded[#awarded + 1] = c
            db.groupBonds[c.key] = c.tier
            local id = GROUPS[#c.set] .. c.tier
            for _, holder in ipairs(c.set) do
                local with = {}
                for _, nm in ipairs(c.set) do if nm ~= holder then with[#with + 1] = TS.short(nm) end end
                addCard(self:Player(holder, true), { c = id, q = TS.CARDS[id].quality, r = run.id, d = run.stop, dn = run.dungeon,
                    bond = true, w = c.key, n = c.n, st = "with " .. table.concat(with, ", ") })
            end
        end
    end
    return covered
end

function TS:ApplyRun(run)
    local myRun = run.members[self.me] ~= nil
    for name, m in pairs(run.members) do
        local p = self:Player(name, true)
        p.class = p.class or m.class
        p.race = p.race or m.race
        p.sex = p.sex or m.sex
        if m.spec then p.spec = m.spec end
        if (m.level or 0) > (p.level or 0) then p.level = m.level end
        p.runIds = p.runIds or {}
        if name ~= self.me and m.guild ~= run.guildName and not p.runIds[run.id] then
            p.runIds[run.id] = true
            p.runs = (p.runs or 0) + 1
        end
    end
    -- the cards shown with the tale, and those recorded but not showcased (rested): both are history
    local all = {}
    for _, c in ipairs(run.cards or {}) do all[#all + 1] = c end
    for _, c in ipairs(run.recorded or {}) do all[#all + 1] = c end
    for _, c in ipairs(all) do
        local def = TS.CARDS[c.c]
        if def then
            local holders = {}
            -- a card the shamans shared goes to those shamans only (not the whole company), marked shared:
            -- its amount is theirs together, so it is never counted into either one's personal best or lifetime
            -- a card nobody could be named for (the party's Windfury) goes to no one's collection
            if type(c.with) == "table" then for _, n in ipairs(c.with) do if run.members[n] then holders[#holders + 1] = n end end
            elseif c.who == "group" and c.by then -- shared, but nobody confirmed
            elseif c.who == "group" and type(c.party) == "table" then -- (0.41) only those who were there for it
                for _, n in ipairs(c.party) do if run.members[n] then holders[#holders + 1] = n end end
            elseif c.who == "group" then for name in pairs(run.members) do holders[#holders + 1] = name end
            else holders[1] = c.who end
            for _, h in ipairs(holders) do
                local p = self:Player(h, true)
                -- (0.41) a comeback copy lists only the bosses this holder was there for
                local events
                if type(c.events) == "table" then
                    events = {}
                    for _, e in ipairs(c.events) do
                        local there = not e.party
                        for _, n in ipairs(e.party or {}) do if n == h then there = true end end
                        if there then events[#events + 1] = { boss = e.boss, wipes = e.wipes, t = e.t } end
                    end
                end
                addCard(p, { c = c.c, q = c.q, s = c.s, r = run.id, d = run.stop, dn = run.dungeon, st = c.st,
                    sh = c.with and true or nil, by = c.with and c.by or nil,
                    rec = c.rec or nil, mk = c.mark, pv = c.prev, tq = c.tq, tv = c.tv, pb = c.pb, mv = c.mv, how = c.how, boss = c.boss, wipes = c.wipes, killT = c.killT,
                    lb = c.lb, uv = c.uv, ev = events, lvl = c.lvl, rk = c.rk, rq = c.rq, qc = c.qc, pm = c.pm, ex = c.ex, qt = c.qt })
            end
        end
    end
    -- relationship cards: runs I've shared with each person. (0.43.3) A group card awarded in this run (trio,
    -- quartet, fivesome) covers its members: their pair card waits for a run where no bigger card covers them.
    if myRun then
        local me = self:Player(self.me, true)
        local covered = self:AwardGroupBonds(run)
        local function givePair(p, name, id)
            local card = { c = id, q = TS.CARDS[id].quality, r = run.id, d = run.stop, dn = run.dungeon, bond = true }
            local mine = {}
            for k, v in pairs(card) do mine[k] = v end
            mine.w, mine.st = name, "with " .. TS.short(name)
            card.w, card.st = self.me, "with " .. TS.short(self.me)
            addCard(me, mine)
            addCard(p, card)
        end
        for name in pairs(run.members) do
            if name ~= self.me then
                local p = self:Player(name, true)
                p.withIds = p.withIds or {}
                if not p.withIds[run.id] then
                    p.withIds[run.id] = true
                    p.withMe = (p.withMe or 0) + 1
                    for _, t in ipairs(RELATIONSHIPS) do
                        if p.withMe == t[1] then
                            if covered[name] then
                                -- the highest one waiting is kept
                                if not p.pairWait or TS.CARDS[t[2]].quality > TS.CARDS[p.pairWait].quality then p.pairWait = t[2] end
                            else
                                givePair(p, name, t[2])
                                if p.pairWait and TS.CARDS[p.pairWait].quality <= TS.CARDS[t[2]].quality then p.pairWait = nil end
                            end
                        end
                    end
                    if p.pairWait and not covered[name] then
                        givePair(p, name, p.pairWait)
                        p.pairWait = nil
                    end
                end
            end
        end
    end
    for _, pug in ipairs(self:PugsAll(run)) do self:RecountReputation(pug) end
end

function TS:StoreRun(run, fromNet)
    local old = self.db.runs[run.id]
    if old then
        -- keep every vote either copy has
        for pug, votes in pairs(old.votes or {}) do
            run.votes = run.votes or {}
            run.votes[pug] = run.votes[pug] or {}
            for voter, v in pairs(votes) do if run.votes[pug][voter] == nil then run.votes[pug][voter] = v end end
        end
        -- (0.40) and every account of testimony, each author's newest version (a retraction included)
        for pug, per in pairs(old.testimony or {}) do
            for author, e in pairs(per) do
                if TS.KeepTestimony then
                    local mine = run.testimony and run.testimony[pug] and run.testimony[pug][author]
                    if not mine or (mine.at or 0) < (e.at or 0) then
                        run.testimony = run.testimony or {}
                        run.testimony[pug] = run.testimony[pug] or {}
                        run.testimony[pug][author] = e
                    end
                end
            end
        end
        -- (0.41) a legitimate award this copy knew of and the incoming one doesn't (from numbers only this client had)
        -- is kept, never dropped; an award both have keeps the Shiny it already showed (never re-rolled by a copy);
        -- a repaired (unverified) mark survives a copy from a client that hasn't been repaired
        local function key(c) return tostring(c.c) .. "|" .. tostring(c.who) .. "|" .. tostring(c.w or "") end
        local have = {}
        for _, list in ipairs({ run.cards or {}, run.recorded or {} }) do for _, c in ipairs(list) do have[key(c)] = c end end
        for _, list in ipairs({ old.cards or {}, old.recorded or {} }) do
            for _, c in ipairs(list) do
                local k = key(c)
                local n = have[k]
                if not n then
                    run.recorded = run.recorded or {}
                    local copy = {}
                    for a, b in pairs(c) do copy[a] = b end
                    copy.rec = true
                    run.recorded[#run.recorded + 1] = copy
                    have[k] = copy
                else
                    if c.s ~= nil then n.s = c.s end
                    if c.uv then n.uv = c.uv end
                    if c.fixed then n.fixed, n.q, n.st, n.v = c.fixed, c.q, c.st, c.v end
                    -- (0.42) a run repaired here (0.42-r2) keeps its own rarities and cleared flags
                    if old.r2 then n.q, n.tv, n.rr, n.pb, n.mark, n.prev, n.actualPrev = c.q, c.tv, c.rr, c.pb, c.mark, c.prev, c.actualPrev end
                    -- (0.43) and a run re-rated here (0.43-r3) keeps its new rarities
                    if old.r3 then n.q, n.tv, n.rr = c.q, c.tv, c.rr end
                end
            end
        end
        -- (0.42) an award removed by a repair stays removed: an unrepaired copy can't bring it back
        if old.removed then
            run.removed = old.removed
            for _, ln in ipairs({ "cards", "recorded" }) do
                local list = run[ln]
                for i = #(list or {}), 1, -1 do
                    if old.removed[key(list[i])] or old.removed[tostring(list[i].c) .. "|" .. tostring(list[i].who)] then table.remove(list, i) end
                end
            end
        end
        if old.unverified then
            run.unverified = old.unverified
            -- the verified minimums, never an unrepaired copy's inflated numbers
            for name, stats in pairs(old.unverified) do
                local m = run.members and run.members[name]
                for stat, e in pairs(stats) do if m and m.stats and e.min then m.stats[stat] = e.min end end
            end
        end
        if old.r3 then run.r3 = old.r3 end
        if old.r2 then
            run.r2 = old.r2
            if old.reconcile then run.reconcile = old.reconcile end
            run.overallUnclear = old.overallUnclear
        end
        if old.repaired then run.repaired = old.repaired end
        self:RemoveRunCards(run.id)
        -- tellings already here are kept: a First Telling is never replaced, and other tellings stay
        local mine = old.tellings or (old.tale and TS.MigrateTellings and TS.MigrateTellings(old))
        if mine then
            run.tellings = run.tellings or {}
            if mine.first then run.tellings.first = mine.first end
            if mine.company and (mine.company.kept or not run.tellings.company) then run.tellings.company = mine.company end
            run.tellings.alt, run.tellings.show, run.tellings.made = mine.alt, mine.show, mine.made
        end
    end
    run.story = nil
    self.db.runs[run.id] = run
    self:ApplyPendingVotes(run)
    self:ApplyRun(run)
    self:Fire("TALES_CHANGED")
    return old == nil
end

------------------------------------------------------------------------
-- Finishing a run
------------------------------------------------------------------------
function TS:GuildAuthor(run)
    local best
    for name in pairs(run.addonUsers or {}) do
        local m = run.members[name]
        if m and m.guild == run.guildName and (not best or name < best) then best = name end
    end
    return best
end

function TS:FinishRun(run)
    -- share my own numbers (durability, new gear) with the others who use TavernScribe
    local me = run.members[self.me]
    if me then
        local st = TS.Serialize({ r = run.id, d = me.stats.durLoss or 0, g = me.stats.newGear or 0, gv = 2, gw = me.stats.gearWorn or 0, s = me.spec, h = me.specTrees })
        self:Send("ST", st, "GROUP")
        if run.kind == "guild" and self.db.settings.shareGuild then self:Send("ST", st, "GUILD") end
    end
    self.finishing = self.finishing or {}
    self.finishing[run.id] = run
    -- (0.41) cards wait until the meter's last fights could be read (or the wait runs out: those fights count as missing)
    local waited = 0
    local function finish()
        if self.MeterSettled and not self:MeterSettled(run) and waited < (TS.METER_FINAL_WAIT or 90) then
            waited = waited + 2
            C_Timer.After(2, finish)
            return
        end
        if self.MeterFinish then self:MeterFinish(run) end
        run.canon = true   -- (0.41) one living tale: votes enrich it (existing runs keep their two tellings)
        self.finishing[run.id] = nil
        -- (0.43.1) the guild's sealed tale got here first: it is the record, and mine is never written
        local had = self.db.runs[run.id]
        if had and had.sealed then return end
        -- (0.43.1) a guild run with other TavernScribe users: one tale for everyone, written at the seal
        if self.JudgmentApplies and self:JudgmentApplies(run) then return self:BeginJudgment(run) end
        run.cards = self:ComputeAwards(run)
        local isNew = self:StoreRun(run)
        self.quietTellings = true
        self:Story(run)
        self.quietTellings = nil
        -- (0.39) the notice names the telling that was written and links to it; if the guild's votes had already
        -- produced the Company's Account, that one is announced as well
        if self.db.settings.storyNotice and isNew then
            self:TaleNotice(run, "first")
            if run.tellings and run.tellings.company then self:TaleNotice(run, "company") end
        end
        if run.kind == "guild" and self.db.settings.shareGuild and self:GuildAuthor(run) == self.me then
            self:ShareRun(run, "GUILD")
        end
        if self:NeedsMyVote(run) and self.db.settings.votePopup then self:ShowRunSummary(run) end
    end
    C_Timer.After(STATS_WAIT, finish)
end

TS.handlers.ST = function(self, data, sender)
    local t = TS.Deserialize(data)
    if type(t) ~= "table" or not t.r then return end
    local run = (self.finishing and self.finishing[t.r]) or self.db.runs[t.r] or (self.run and self.run.id == t.r and self.run)
    if not run or not run.members[sender] then return end
    local s = run.members[sender].stats
    s.durLoss = tonumber(t.d) or s.durLoss
    -- (0.40) a guildmate's own count of new gear is used only when it's measured the new way (obtained in the
    -- run); an older version counted swaps, and the loot messages already tell us what they obtained
    if tonumber(t.gv) == 2 then
        if not s.gearGot then s.newGear = tonumber(t.g) or s.newGear end
        s.gearWorn = tonumber(t.gw) or s.gearWorn
    end
    if t.s and t.s ~= "" then run.members[sender].spec = t.s end
    if type(t.h) == "string" and (t.h:match("^[%a ]+/[%a ]+$") or t.h:match("^[%a ]+/[%a ]+/[%a ]+$")) then run.members[sender].specTrees = t.h end
end

------------------------------------------------------------------------
-- Hello: who in the group has TavernScribe, which run id we share, our specs
------------------------------------------------------------------------
function TS:SendRunHello()
    if not IsInGroup() then return end
    -- j: (0.43.1) this TavernScribe can author the company's sealed tale
    local t = { v = self.version, j = 1, s = self:MySpec(), h = self.MySpecTrees and self:MySpecTrees() or nil }
    if self.run then t.r = self.run.id; t.dn = self.run.dungeon end
    self:Send("HI", TS.Serialize(t), "GROUP")
end
TS:On("GROUP_CHANGED", function(self) TS.Debounce("hello", 3, function() TS:SendRunHello() end) end)

local greeted = {}
TS.handlers.HI = function(self, data, sender)
    local t = TS.Deserialize(data)
    if type(t) ~= "table" then return end
    local p = self:Player(sender, true)
    p.tsVersion = t.v
    if t.s and t.s ~= "" then p.spec, p.specAt = t.s, TS.now() end
    if type(t.h) == "string" and (t.h:match("^[%a ]+/[%a ]+$") or t.h:match("^[%a ]+/[%a ]+/[%a ]+$")) then p.specTrees = t.h end
    local run = self.run
    if run and run.members[sender] then
        run.addonUsers = run.addonUsers or {}
        run.addonUsers[sender] = t.v or true
        if t.j then run.judges = run.judges or {}; run.judges[sender] = true end
        if t.s and t.s ~= "" then run.members[sender].spec = t.s end
        if type(p.specTrees) == "string" then run.members[sender].specTrees = p.specTrees end
        if t.r and t.dn == run.dungeon then
            run.ids = run.ids or {}
            if not run.ids[t.r] then
                run.ids[t.r] = true
                local best
                for id in pairs(run.ids) do if not best or id < best then best = id end end
                run.id = best
            end
        end
    end
    -- someone new: say hello back once, and hand them any cards we hold for them
    if not greeted[sender] then
        greeted[sender] = true
        self:SendRunHello()
    end
    self:DeliverCards(sender)
end

------------------------------------------------------------------------
-- Pugs who install TavernScribe later get the cards we've been keeping for them
------------------------------------------------------------------------
function TS:DeliverCards(name)
    local p = self:Player(name)
    if not p or not p.cards or #p.cards == 0 then return end
    if (p.delivered or 0) >= #p.cards then return end
    local list = {}
    for i = math.max(1, #p.cards - 39), #p.cards do
        local c = p.cards[i]
        list[#list + 1] = { c = c.c, q = c.q, s = c.s, r = c.r, d = c.d, dn = c.dn, st = c.st, w = c.w, b = c.bond, sh = c.sh, by = c.by, n = c.n }
    end
    self:Send("CD", TS.Serialize(list), "WHISPER", name)
    p.delivered = #p.cards
end

TS.handlers.CD = function(self, data, sender)
    local list = TS.Deserialize(data)
    if type(list) ~= "table" then return end
    local me = self:Player(self.me, true)
    local added = 0
    for _, c in ipairs(list) do
        if type(c) == "table" and TS.CARDS[c.c] then
            if addCard(me, { c = c.c, q = c.q, s = c.s, r = c.r, d = c.d, dn = c.dn, st = c.st, w = c.w, bond = c.b,
                sh = c.sh and true or nil, by = type(c.by) == "string" and c.by or nil, n = tonumber(c.n) }) then added = added + 1 end
        end
    end
    if added > 0 then
        TS.Print(TS.short(sender) .. " remembered you: " .. added .. (added == 1 and " card was" or " cards were") .. " added to your collection.")
        self:Fire("TALES_CHANGED")
    end
end

------------------------------------------------------------------------
-- Sharing tales with the guild, and catching up after being away
------------------------------------------------------------------------
local function wire(run)
    local copy = {}
    -- (0.43.1) votes cast after the seal, readings and the wait for the seal never leave this computer
    for k, v in pairs(run) do if k ~= "story" and k ~= "tellings" and k ~= "tales" and k ~= "storyDiag" and k ~= "lateVotes"
        and k ~= "readings" and k ~= "judging" then copy[k] = v end end
    -- the First Telling and the Company's Account travel with the run; other tellings stay on this computer
    local T = run.tellings
    if T and (T.first or T.company) then
        -- names go unmarked (a guildmate on an older TavernScribe would see the marks)
        local function plain(t)
            if type(t) ~= "table" or not t.paras then return t end
            local c = {}
            for k, v in pairs(t) do c[k] = v end
            c.paras = {}
            for i, para in ipairs(t.paras) do c.paras[i] = TS.Unmark(para) end
            return c
        end
        copy.tellings = { first = plain(T.first), company = plain(T.company) }
    end
    return TS.Serialize(copy)
end
TS.WireRun = wire
function TS:ShareRun(run, channel, target)
    self:Send("RN", wire(run), channel, target)
end

TS.handlers.RN = function(self, data, sender)
    if not self.db.settings.shareGuild then return end
    local run = TS.Deserialize(data)
    if type(run) ~= "table" or not run.id or type(run.members) ~= "table" or run.kind ~= "guild" then return end
    if run.guildName ~= self:MyGuild() then return end
    local old = self.db.runs[run.id]
    -- (0.43.1) a sealed tale, or one waiting for its seal, takes no unsealed copy (an older TavernScribe's)
    if old and (old.sealed or old.judging) then return end
    if run.sealed then return end
    -- the elected author's copy wins over ours
    if old and self:GuildAuthor(run) ~= run.author then return end
    self:StoreRun(run, true)
end

function TS:SendCatchUp()
    if not self.db.settings.shareGuild or not IsInGuild() then return end
    local ids = {}
    local cutoff = TS.now() - 30 * 86400
    for id, run in pairs(self.db.runs) do
        -- (0.43.1) a run still waiting for its seal is asked for again, so a seal sent while I was away reaches me
        if run.kind == "guild" and (run.stop or 0) > cutoff and not (run.judging and not run.sealed) then ids[#ids + 1] = { id, run.stop } end
    end
    table.sort(ids, function(a, b) return a[2] > b[2] end)
    local list = {}
    for i = 1, math.min(40, #ids) do list[i] = ids[i][1] end
    self:Send("HQ", TS.Serialize(list), "GUILD")
end
TS:On("READY", function(self) C_Timer.After(20, function() TS:SendCatchUp() end) end)

TS.handlers.HQ = function(self, data, sender)
    if not self.db.settings.shareGuild then return end
    local list = TS.Deserialize(data)
    if type(list) ~= "table" then return end
    local have = {}
    for _, id in ipairs(list) do have[id] = true end
    local cutoff = TS.now() - 30 * 86400
    local missing = {}
    for id, run in pairs(self.db.runs) do
        -- (0.43.1) a sealed tale is re-sent by the one who sealed it; a run still waiting for its seal by no one
        local mineToSend
        if run.sealed then mineToSend = run.sealed.author == self.me
        else mineToSend = not run.judging and self:GuildAuthor(run) == self.me end
        if run.kind == "guild" and not have[id] and (run.stop or 0) > cutoff and run.guildName == self:MyGuild() and mineToSend then
            missing[#missing + 1] = run
        end
    end
    table.sort(missing, function(a, b) return (a.stop or 0) > (b.stop or 0) end)
    for i = 1, math.min(8, #missing) do
        local run = missing[i]
        C_Timer.After(i * 2, function()
            if run.sealed then TS:Send("JS", wire(run), "WHISPER", sender) else TS:ShareRun(run, "WHISPER", sender) end
        end)
    end
end
