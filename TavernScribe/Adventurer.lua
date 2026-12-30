-- TavernScribe: Faces of the Company. What we know of an adventurer, put together for the Adventurers page
-- and for the notice when someone we remember joins the group:
--   their icon (class, spec, or both trees of a hybrid), the support behind a serious verdict, a reputation
--   score for sorting, The Company's Impression (a short description built only from what was recorded),
--   and which heading their history earns ("A Familiar Face", "A Word of Caution"...).
-- Everything here is read from runs, ballots and cards already kept. Nothing is sent anywhere.
local ADDON, TS = ...

------------------------------------------------------------------------
-- Icons: the game's own class icons, and a talent tree's icon for a known spec
------------------------------------------------------------------------
TS.CLASS_ICON_FILE = "Interface\\WorldStateFrame\\Icons-Classes"
TS.SPEC_ICONS = {
    WARRIOR = { Arms = "Ability_Rogue_Eviscerate", Fury = "Ability_Warrior_InnerRage", Protection = "INV_Shield_06" },
    PALADIN = { Holy = "Spell_Holy_HolyBolt", Protection = "Spell_Holy_DevotionAura", Retribution = "Spell_Holy_AuraOfLight" },
    HUNTER = { ["Beast Mastery"] = "Ability_Hunter_BeastTaming", Marksmanship = "Ability_Marksmanship", Survival = "Ability_Hunter_SwiftStrike" },
    ROGUE = { Assassination = "Ability_Rogue_Eviscerate", Combat = "Ability_BackStab", Subtlety = "Ability_Stealth" },
    PRIEST = { Discipline = "Spell_Holy_WordFortitude", Holy = "Spell_Holy_HolyBolt", Shadow = "Spell_Shadow_ShadowWordPain" },
    SHAMAN = { Elemental = "Spell_Nature_Lightning", Enhancement = "Spell_Nature_LightningShield", Restoration = "Spell_Nature_MagicImmunity" },
    MAGE = { Arcane = "Spell_Holy_MagicalSentry", Fire = "Spell_Fire_FireBolt02", Frost = "Spell_Frost_FrostBolt02" },
    WARLOCK = { Affliction = "Spell_Shadow_DeathCoil", Demonology = "Spell_Shadow_Metamorphosis", Destruction = "Spell_Shadow_RainOfFire" },
    DRUID = { Balance = "Spell_Nature_StarFall", Feral = "Ability_Racial_BearForm", Restoration = "Spell_Nature_HealingTouch" },
}
local GENERIC_ICON = "Interface\\Icons\\INV_Misc_GroupNeedMore"

-- the trees someone trained in: { "Enhancement", "Restoration" } for a hybrid, { "Arms" } otherwise, or nil
function TS.AdventurerTrees(p)
    if not p or not p.spec then return nil end
    if p.spec ~= "Hybrid" then return { p.spec } end
    return TS.SpecTrees(p)
end

-- Set a texture to someone's icon. Returns the trees of a hybrid (to show as two small icons beside it).
--   a known spec: that tree's icon     a hybrid: the class icon (and its two trees beside it)
--   the class only: the class icon     nothing known: the generic adventurer
function TS.SetAdventurerIcon(tex, p)
    tex:SetTexCoord(0, 1, 0, 1)
    local trees = TS.AdventurerTrees(p)
    local cls = p and p.class
    local specs = cls and TS.SPEC_ICONS[cls]
    if trees and #trees == 1 and specs and specs[trees[1]] then
        tex:SetTexture("Interface\\Icons\\" .. specs[trees[1]])
        return nil
    end
    local coords = cls and CLASS_ICON_TCOORDS and CLASS_ICON_TCOORDS[cls]
    if coords then
        tex:SetTexture(TS.CLASS_ICON_FILE)
        tex:SetTexCoord(coords[1], coords[2], coords[3], coords[4])
    else
        tex:SetTexture(GENERIC_ICON)
    end
    if trees and #trees == 2 and specs then
        return { specs[trees[1]] and ("Interface\\Icons\\" .. specs[trees[1]]) or nil, specs[trees[2]] and ("Interface\\Icons\\" .. specs[trees[2]]) or nil }
    end
end

-- "Discipline Priest", "Spiritfang (Enhancement / Restoration Shaman)", "Hybrid Shaman", "Priest"
function TS.AdventurerSpecText(p)
    if not p then return "" end
    local cls = p.class and TS.PHRASES.classNames[p.class]
    cls = cls and (cls:gsub("^%l", string.upper)) or nil
    local name, trees = TS.SpecIdentity(p)
    if name and trees then return name .. " (" .. trees .. (cls and (" " .. cls) or "") .. ")" end
    if name and cls then return name .. " " .. cls end
    return cls or name or ""
end

------------------------------------------------------------------------
-- The runs someone was on (that this computer knows), newest first
------------------------------------------------------------------------
function TS:AdventurerRuns(name)
    local out = {}
    for _, run in pairs(self.db.runs or {}) do
        if run.members and run.members[name] then out[#out + 1] = run end
    end
    table.sort(out, function(a, b) return (a.stop or a.start or 0) > (b.stop or b.start or 0) end)
    return out
end

------------------------------------------------------------------------
-- The support behind someone's serious verdicts, for transparency:
--   overall: in how many runs the guild agreed they deserved a serious verdict, and on how many ballots
--   each:    how many votes each accusation had (three voters, three different accusations = one each)
------------------------------------------------------------------------
function TS:SeriousSupport(name)
    local res = { runs = 0, ballots = 0, each = {} }
    for _, run in ipairs(self:AdventurerRuns(name)) do
        local v = self:VoteVerdict(run, name)
        if v and v.serious and #v.serious > 0 then
            res.runs = res.runs + 1
            res.ballots = res.ballots + v.voters
            for _, s in ipairs(v.serious) do res.each[s.v] = (res.each[s.v] or 0) + s.n end
        end
    end
    if res.runs == 0 then return nil end
    return res
end
-- (0.44.5) "Ninja in 1 run, Faithmender in 2 runs": the profile's verdict list (TS.player.votes counts each verdict
-- once per run it stood in; the ballots behind it are in SeriousSupportText). list: { { v = , n = }, ... } sorted.
function TS.VerdictRunsText(list, p)
    local parts = {}
    for _, e in ipairs(list) do
        parts[#parts + 1] = TS.VoteColor(e.v) .. TS:VoteName(e.v, p) .. "|r in " .. e.n .. (e.n == 1 and " run" or " runs")
    end
    return table.concat(parts, ", ")
end
-- "unanimous among 2 ballots over 1 run · Ninja 2 votes, Troll 1 vote" (votes = ballots naming it)
function TS:SeriousSupportText(name, p)
    local s = self:SeriousSupport(name)
    if not s then return nil end
    local parts = {}
    local list = {}
    for v, n in pairs(s.each) do list[#list + 1] = { v = v, n = n } end
    table.sort(list, function(a, b) if a.n ~= b.n then return a.n > b.n end return a.v < b.v end)
    for _, e in ipairs(list) do parts[#parts + 1] = "|cffff4040" .. self:VoteName(e.v, p) .. "|r " .. e.n .. (e.n == 1 and " vote" or " votes") end
    return "unanimous among " .. s.ballots .. (s.ballots == 1 and " ballot" or " ballots") .. " over " .. s.runs .. (s.runs == 1 and " run" or " runs")
        .. " · " .. table.concat(parts, ", ")
end

------------------------------------------------------------------------
-- A reputation score for sorting: praise up, warnings down, a serious verdict far down
------------------------------------------------------------------------
function TS:ReputationScore(p)
    local score = 0
    for v, n in pairs(p and p.votes or {}) do
        local t = TS.VOTE_INFO[v] and TS.VOTE_INFO[v].tier
        score = score + n * ((t == "praise" and 2) or (t == "neutral" and 0.5) or (t == "warning" and -2) or (t == "serious" and -10) or 0)
    end
    return score
end

-- the strongest thing the guild says about someone: a serious verdict, else the most chosen vote
function TS:TopVerdict(p)
    local best, bestN, bestS
    for v, n in pairs(p and p.votes or {}) do
        local s = TS.VOTE_INFO[v] and TS.VOTE_INFO[v].tier == "serious"
        if not best or (s and not bestS) or (s == bestS and (n > bestN or (n == bestN and v < best))) then best, bestN, bestS = v, n, s end
    end
    return best, bestN
end

------------------------------------------------------------------------
-- Familiarity: how often we've been together (dungeon runs, outings on the road, battlegrounds), in tiers
------------------------------------------------------------------------
TS.FAMILIARITY = {
    { n = 1, name = "Met Once" },
    { n = 2, name = "Acquaintance" },
    { n = 5, name = "Familiar Face" },
    { n = 10, name = "Regular Companion" },
    { n = 25, name = "Seasoned Companion" },
    { n = 50, name = "Long-Road Companion" },
    { n = 100, name = "Fixture of the Record" },
}
-- times together, the tier's name, and its place (1 to 7); nil when we've never been together
function TS:Familiarity(name)
    local n = self.TimesTogether and self:TimesTogether(name) or #self:AdventurerRuns(name)
    if n < 1 then return n, nil, 0 end
    local tier, idx = TS.FAMILIARITY[1], 1
    for i, t in ipairs(TS.FAMILIARITY) do if n >= t.n then tier, idx = t, i end end
    return n, tier.name, idx
end

-- where we last were together, of every kind: a dungeon, a zone on the road, a battleground
local function lastPlace(self, name, runs)
    local best, bestT, how = nil, -1, nil
    local run = runs[1]
    if run then best, bestT, how = run.dungeon, run.stop or run.start or 0, "run" end
    local r = self.Road and self:Road(name)
    if r then
        local o = r.recentOutings and r.recentOutings[1]
        if o and o.zone and (o.stop or o.t or 0) > bestT then best, bestT, how = o.zone, o.stop or o.t, "road" end
        local b = r.bg and r.bg.last[1]
        if b and (b.t or 0) > bestT then best, bestT, how = b.map, b.t, "bg" end
    end
    return best, how
end

------------------------------------------------------------------------
-- The Company's Impression: a few sentences in the scribe's voice, from what was recorded and nothing else.
-- The figures behind it are in Recorded Contributions.
------------------------------------------------------------------------
local function plural(n, one, many) return n .. " " .. (n == 1 and one or many) end
local function roleOf(self, name, runs)
    local role = {}
    for _, run in ipairs(runs) do
        local r = self:VoteRole(run, name)
        if r then role[r] = (role[r] or 0) + 1 end
    end
    local main, mainN = nil, 0
    for r, n in pairs(role) do if n > mainN or (n == mainN and main and r < main) then main, mainN = r, n end end
    return main, mainN, role
end

local function totals(runs, name)
    local tot = { dmg = 0, heal = 0, taken = 0 }
    for _, run in ipairs(runs) do
        local st = run.members[name].stats or {}
        tot.dmg = tot.dmg + (st.dmg or 0); tot.heal = tot.heal + (st.heal or 0); tot.taken = tot.taken + (st.taken or 0)
    end
    return tot
end

local ROLE_LINE = {
    healer = "kept the company standing with their healing",
    tank = "took the blows meant for the rest of the company",
    support = "lifted the company with what they brought to it",
    damage = "carried the fight to the enemy",
}

function TS:Impression(name)
    local p = self:Player(name)
    if not p then return "" end
    local runs = self:AdventurerRuns(name)
    local r = self.Road and self:Road(name)
    local outings = r and r.outings or 0
    local quests = r and r.questN or 0
    local battles = r and r.bg and r.bg.n or 0
    local n, tier, idx = self:Familiarity(name)
    local place, how = lastPlace(self, name, runs)
    local out = {}
    -- how well we know them, and from where
    local at = place and ((how == "run" and ("in " .. place)) or (how == "road" and ("on the road through " .. place)) or ("beneath the banner in " .. place))
    if n < 1 then
        out[#out + 1] = "Seen in a group, but never long enough to leave a mark on the record."
    elseif idx == 1 then
        out[#out + 1] = "Met only once, " .. (at or "somewhere along the way") .. "; a first impression, not yet a history."
    elseif idx == 2 then
        out[#out + 1] = "An acquaintance of a few roads, last met " .. (at or "along the way") .. "."
    elseif idx == 3 then
        out[#out + 1] = "A familiar face by now, last met " .. (at or "along the way") .. "."
    elseif idx == 4 then
        out[#out + 1] = "A regular companion; the record holds many roads together, the latest " .. (at or "along the way") .. "."
    elseif idx == 5 then
        out[#out + 1] = "A seasoned companion, whose name runs all through the record, most recently " .. (at or "along the way") .. "."
    elseif idx == 6 then
        out[#out + 1] = "A companion of the long road; their name turns up on page after page of the record, most recently " .. (at or "along the way") .. "."
    else
        out[#out + 1] = "A fixture of the record; their name appears on page after page of it, most recently " .. (at or "along the way") .. "."
    end
    -- known only from outside dungeons
    if #runs == 0 and n >= 1 then
        local zone = r and TS.RoadTop and TS.RoadTop(r.zones, 1)[1]
        local lastBattle = r and r.bg and r.bg.last[1]
        local map = lastBattle and { k = lastBattle.map }
        if battles > outings and map then
            out[#out + 1] = "Known from the battlefield, in " .. map.k .. ", rather than from any dungeon."
        elseif quests > 0 and zone then
            out[#out + 1] = "Known from questing in " .. zone.k .. " rather than from any dungeon."
        elseif zone then
            out[#out + 1] = "Known from the road through " .. zone.k .. " rather than from any dungeon."
        end
    end
    -- the part they played, in words
    if #runs > 0 then
        local main, mainN = roleOf(self, name, runs)
        local tot = totals(runs, name)
        local key = main == "healer" and tot.heal > 0 and "healer" or main == "tank" and tot.taken > 0 and "tank"
            or main == "support" and "support" or (tot.dmg > 0 and "damage") or nil
        if key then
            local when = (#runs == 1) and "In that run they " or (mainN == #runs and "Every time they ran with us, they ")
                or (mainN * 2 > #runs and "On most of their runs with us, they ") or "On some of their runs with us, they "
            out[#out + 1] = when .. ROLE_LINE[key] .. "."
        end
    end
    -- the guild's word: a serious verdict as a caution, then praise, then anything less kind
    local praise, warn, serious = {}, {}, {}
    for v, cnt in pairs(p.votes or {}) do
        local t = TS.VOTE_INFO[v] and TS.VOTE_INFO[v].tier
        local e = { v = v, n = cnt, shown = self:VoteName(v, p) }
        if t == "serious" then serious[#serious + 1] = e elseif t == "warning" then warn[#warn + 1] = e elseif t then praise[#praise + 1] = e end
    end
    local function names(list, k)
        table.sort(list, function(a, b) if a.n ~= b.n then return a.n > b.n end return a.v < b.v end)
        local t = {}
        for i = 1, math.min(k, #list) do t[i] = list[i].shown end
        if #t <= 1 then return t[1] end
        return table.concat(t, ", ", 1, #t - 1) .. " and " .. t[#t]
    end
    if #serious > 0 then
        out[#out + 1] = "The guild's verdict, " .. names(serious, 3) .. ", counsels caution before another invitation."
        if #praise > 0 then out[#out + 1] = "The guild also remembers them as " .. names(praise, 2) .. "." end
    elseif #praise > 0 and #warn > 0 then
        out[#out + 1] = "The guild remembers them as " .. names(praise, 2) .. ", though also as " .. names(warn, 2) .. "."
    elseif #praise > 0 then
        out[#out + 1] = "The guild remembers them as " .. names(praise, 3) .. "."
    elseif #warn > 0 then
        out[#out + 1] = "The guild's word for them was " .. names(warn, 2) .. ", and not as praise."
    end
    -- their finest deed
    local best
    for _, c in ipairs(TS:VisibleCards(p.cards, name)) do
        local def = TS.CARDS[c.c]
        if def and not c.sh and (not best or TS:ShownQ(c, name) > TS:ShownQ(best, name)) then best = c end
    end
    if best and TS:ShownQ(best, name) >= 2 and #out < 5 then
        local def = TS.CARDS[best.c]
        out[#out + 1] = "Their finest recorded deed: " .. TS:CardTitle(def, p.class) .. "."
    end
    return table.concat(out, " ")
end

-- The figures behind the impression, for the profile's Recorded Contributions
function TS:RecordedContributions(name)
    local p = self:Player(name)
    local out = {}
    if not p then return out end
    local runs = self:AdventurerRuns(name)
    local n, tier = self:Familiarity(name)
    if n >= 1 then out[#out + 1] = "Times together: " .. n .. " (" .. tier .. ")" end
    if #runs > 0 then
        local _, _, role = roleOf(self, name, runs)
        local ROLE = { healer = "healing", tank = "tanking", support = "support", damage = "damage" }
        local parts = {}
        for _, k in ipairs({ "tank", "healer", "support", "damage" }) do
            if role[k] then parts[#parts + 1] = ROLE[k] .. " in " .. role[k] end
        end
        out[#out + 1] = "Dungeon runs: " .. #runs .. (#parts > 0 and (" (" .. table.concat(parts, ", ") .. ")") or "")
        local tot = totals(runs, name)
        local fmt = TS.FormatNumber or tostring
        local t = {}
        if tot.dmg > 0 then t[#t + 1] = fmt(tot.dmg) .. " damage" end
        if tot.heal > 0 then t[#t + 1] = fmt(tot.heal) .. " healing" end
        if tot.taken > 0 then t[#t + 1] = fmt(tot.taken) .. " damage taken" end
        if #t > 0 then out[#out + 1] = "In all: " .. table.concat(t, " · ") end
    end
    -- (0.44.7) the same count as the Cards tile: every card award, with the shared ones named
    local c = self:AdventurerCounts(name)
    if c.cards > 0 then out[#out + 1] = "Card awards: " .. c.cards .. (c.shared > 0 and (" (" .. c.shared .. " shared with others in the run)") or "") end
    return out
end

------------------------------------------------------------------------
-- (0.44.7) The profile's counters, all from the runs this computer holds (the same list as Dungeons Delved Together):
--   total  runs recorded with them in it            withMe  of those, the ones you were in yourself
--   guild  of those, the ones recorded as a guild run of your guild (3+ guild members in a dungeon; in a raid
--          3+ members and at least half of them from the guild), decided when the run ended
--   cards  every card award they hold (shared awards included; shared = how many of those were shared)
-- Read-time only: nothing is written back, so old saved data stays as it is.
------------------------------------------------------------------------
-- (0.44.8) the cards shown for someone (a combo's parts left out), the one count every view uses
function TS:AdventurerCardCount(name)
    local p = self:Player(name)
    return #self:VisibleCards(p and p.cards, name)
end
function TS:AdventurerCounts(name)
    local runs = self:AdventurerRuns(name)
    local out = { total = #runs, withMe = 0, guild = 0, cards = 0, shared = 0 }
    local myGuild = self.MyGuild and self:MyGuild()
    for _, run in ipairs(runs) do
        local mine
        if self.TookPart then mine = self:TookPart(run) == true else mine = run.members[self.me] ~= nil end
        if mine then out.withMe = out.withMe + 1 end
        if run.kind == "guild" and (not myGuild or not run.guildName or run.guildName == myGuild) then out.guild = out.guild + 1 end
    end
    local p = self:Player(name)
    for _, c in ipairs(self:VisibleCards(p and p.cards, name)) do   -- (0.44.8) a combo's parts aren't counted twice
        out.cards = out.cards + 1
        if c.sh then out.shared = out.shared + 1 end
    end
    return out
end

-- (0.44.7) Which specs someone has played in the runs we hold, most played first (ties: most recent, then name).
-- Each run counts once per spec. Dual spec means one label can't describe everyone, so the header shows the top two.
function TS:SpecHistory(name)
    local by, list = {}, {}
    for _, run in ipairs(self:AdventurerRuns(name)) do
        local m = run.members[name]
        local s = m and m.spec
        if s == "Hybrid" then
            local id = m.class and TS.SpecIdentity(m)
            s = (id and id ~= "Hybrid") and id or nil
        end
        if type(s) == "string" and s ~= "" then
            local e = by[s]
            if not e then e = { spec = s, n = 0, last = 0 }; by[s] = e; list[#list + 1] = e end
            e.n = e.n + 1
            e.last = math.max(e.last, run.stop or run.start or 0)
        end
    end
    table.sort(list, function(a, b)
        if a.n ~= b.n then return a.n > b.n end
        if a.last ~= b.last then return a.last > b.last end
        return a.spec < b.spec
    end)
    return list
end

-- "Shadow / Holy Priest" when two or more specs were seen (most played first), else the one-spec text as before
function TS:AdventurerSpecLine(name, p)
    p = p or self:Player(name)
    local h = self:SpecHistory(name)
    if #h >= 2 and p and p.class then
        local cls = TS.PHRASES.classNames[p.class]
        cls = cls and (cls:gsub("^%l", string.upper)) or nil
        return h[1].spec .. " / " .. h[2].spec .. (cls and (" " .. cls) or ""), h
    end
    return TS.AdventurerSpecText(p), h
end

-- (0.44.7) A guildmate's Background, in place of The Company's Impression (kept for pugs): two or three short
-- sentences from the record only (where we first met, runs shared, the part they played, the specs seen, a
-- standout deed). A fact that isn't recorded is left out, never guessed.
local ROLE_BG = { healer = "kept the company standing as its healer", tank = "held the front as its tank",
    support = "lent the company their support", damage = "carried the fight to the enemy" }
function TS:Background(name)
    local p = self:Player(name)
    if not p then return "" end
    local runs = self:AdventurerRuns(name)
    local c = self:AdventurerCounts(name)
    local out = {}
    -- where we first crossed paths
    local where, when, how
    local oldest = runs[#runs]
    if oldest then where, when = oldest.dungeon, oldest.start or oldest.stop end
    local r = self.Road and self:Road(name)
    if r and r.met and r.met.t and (not when or r.met.t < when) then where, when, how = r.met.where, r.met.t, r.met.how end
    local first
    if where and when then
        first = "First crossed paths " .. ((how == "road" and "on the road in ") or (how == "quest" and "over a quest in ") or (how == "bg" and "in battle at ") or "in ")
            .. where .. " on " .. date("%B %d", when)
    end
    if c.total > 0 then
        local shared = c.total .. (c.total == 1 and " run" or " runs") .. " in the record"
            .. ((c.withMe > 0 and c.withMe < c.total) and (", " .. c.withMe .. " of them with you") or (c.withMe == c.total and c.total > 1 and ", every one with you" or ""))
        out[#out + 1] = (first and (first .. "; ") or "") .. shared .. "."
    elseif first then
        out[#out + 1] = first .. "."
    end
    -- the part they played, and the specs they brought
    if #runs > 0 then
        local main, mainN = roleOf(self, name, runs)
        local tot = totals(runs, name)
        local key = main == "healer" and tot.heal > 0 and "healer" or main == "tank" and tot.taken > 0 and "tank"
            or main == "support" and "support" or (main and tot.dmg > 0 and "damage") or nil
        local h = self:SpecHistory(name)
        local specs = (#h >= 2) and (" as " .. h[1].spec .. " and as " .. h[2].spec) or nil
        if key then
            local often = (mainN == #runs and #runs > 1) and "Every time out they " or (#runs == 1 and "In that run they " or "Most often they ")
            out[#out + 1] = often .. ROLE_BG[key] .. (specs and (", seen" .. specs) or "") .. "."
        elseif specs then
            out[#out + 1] = "Seen" .. specs .. "."
        end
    end
    -- a standout deed (their own, not a shared award)
    local best
    for _, cd in ipairs(TS:VisibleCards(p.cards, name)) do
        local def = TS.CARDS[cd.c]
        if def and not cd.sh and (not best or TS:ShownQ(cd, name) > TS:ShownQ(best, name)) then best = cd end
    end
    if best and TS:ShownQ(best, name) >= 2 then out[#out + 1] = "Best remembered for " .. TS:CardTitle(TS.CARDS[best.c], p.class) .. "." end
    if #out == 0 then return "A guildmate the record knows little about yet." end
    return table.concat(out, " ")
end

-- (0.44.7) Their cards for Deeds on Record: one per card family, rarest first. For several copies, the highest
-- rarity, then the newest, then the first stored (stable). Returns the actual stored awards.
function TS:DeedCards(name, max)
    local p = self:Player(name)
    local best, order = {}, {}
    for i, cd in ipairs(self:VisibleCards(p and p.cards, name)) do
        local def = TS.CARDS[cd.c]
        if def then
            local q = self:ShownQ(cd, name)
            local cur = best[cd.c]
            if not cur then
                best[cd.c] = { card = cd, q = q, i = i }; order[#order + 1] = cd.c
            elseif q > cur.q or (q == cur.q and (cd.d or 0) > (cur.card.d or 0)) then
                best[cd.c] = { card = cd, q = q, i = i }
            end
        end
    end
    local list = {}
    for _, k in ipairs(order) do list[#list + 1] = best[k] end
    table.sort(list, function(a, b)
        if a.q ~= b.q then return a.q > b.q end
        if (a.card.d or 0) ~= (b.card.d or 0) then return (a.card.d or 0) > (b.card.d or 0) end
        return a.i < b.i
    end)
    local out = {}
    for i = 1, math.min(max or #list, #list) do out[i] = list[i].card end
    return out
end

-- Did at least two of these people run with me together before? (The Fellowship Reunites)
function TS:FellowshipReunites(names)
    if #names < 2 then return false end
    for _, run in pairs(self.db.runs or {}) do
        local n = 0
        for _, who in ipairs(names) do if run.members and run.members[who] then n = n + 1 end end
        if n >= 2 then return true end
    end
    return false
end

------------------------------------------------------------------------
-- What their history with us earns them, as a heading for the notice when they join
------------------------------------------------------------------------
local DAY = 86400
function TS:RecognitionKind(name, p, prevSeen)
    p = p or self:Player(name)
    if not p then return nil end
    local runs = self:AdventurerRuns(name)
    local r = self.Road and self:Road(name)
    local outings = r and r.outings or 0
    local battles = r and r.bg and r.bg.n or 0
    local myGuild = self:MyGuild()
    -- (0.45.20) the roster too: in raids the game often sends no guild for a member
    local guildmate = (myGuild and p.guild == myGuild) or self:IsGuildmate(name)
    local praise, warn, serious = 0, 0, 0
    for v, n in pairs(p.votes or {}) do
        local t = TS.VOTE_INFO[v] and TS.VOTE_INFO[v].tier
        if t == "praise" then praise = praise + n elseif t == "warning" then warn = warn + n elseif t == "serious" then serious = serious + n end
    end
    local rare = false
    for _, c in ipairs(self:VisibleCards(p.cards, name)) do if self:ShownQ(c, name) >= 3 and not c.sh then rare = true end end
    local together = self:Familiarity(name)
    if together < 1 and praise + warn + serious == 0 and #self:VisibleCards(p.cards, name) == 0 then return nil end
    if serious > 0 then return "caution", "A Word of Caution" end
    if praise > 0 and warn > 0 then return "mixed", "A Complicated History" end
    -- (familiar is not the same as well thought of: only someone with no warning against them)
    if together >= 50 and warn == 0 then return "legend", "A Legend Returns" end
    if guildmate then
        if #runs >= 10 then return "companion", "An Old Companion Returns" end
        return "guild", "A Familiar Face"
    end
    if prevSeen and prevSeen > 0 then
        local away = TS.now() - prevSeen
        if away > 180 * DAY then return "past", "A Name from the Past" end
        if away > 60 * DAY then return "longago", "It Has Been Some Time" end
    end
    if rare then return "deed", "A Deed Remembered" end
    if praise >= 2 and together >= 3 then return "strength", "Familiar Strength" end
    if praise > 0 then return "welcome", "A Welcome Return" end
    if battles > 0 and battles >= #runs and battles >= outings then return "banner", "Bound by the Banner" end
    if outings > 0 and #runs == 0 then return "road", "The Road Continues" end
    if #runs >= 3 then return "paths", "Paths Cross Again" end
    if together == 1 then return "chapter", "Another Chapter Begins" end
    return "familiar", "A Familiar Face"
end
