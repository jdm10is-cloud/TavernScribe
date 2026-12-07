-- TavernScribe: "Adventurers" tab - Faces of the Company.
-- Everyone we remember: the roster on the left (icon, three lines each), and on the right their profile:
-- who they are, how often we've been together (and what that makes them: Met Once ... Legend of the Company),
-- The Company's Impression, the figures behind it (Recorded Contributions), the guild's reputation for them
-- (with what supports a serious verdict), dungeon runs together, the roads shared outside dungeons (outings,
-- quests, battlegrounds), their cards and your private note.
local ADDON, TS = ...
local UI = TS.UI

local state = { search = "", show = "pugs", selected = nil, sort = "seen", class = "all", seen = "all" }
-- (0.44) "Seen by": a person I met myself (in a run I was in, on the road, in a battleground), or one I only know
-- through a guildmate's shared tale. Worked out from what is stored, so it covers people met before 0.44 too.
local SEEN = {
    { text = "Everyone", value = "all" },
    { text = "Me", value = "me" },
    { text = "Guildmates", value = "guildmates" },
}
function TS:SeenByMe(name)
    for _, run in pairs(self.db.runs or {}) do
        if run.members and run.members[name] and run.members[self.me] then return true end
    end
    local r = self.db.roads and self.db.roads[name]
    if r and (r.met or r.outings or r.bg) then return true end
    return false
end
local SORTS = {
    { text = "Last seen", value = "seen" },
    { text = "First met", value = "met" },
    { text = "Name", value = "name" },
    { text = "Class", value = "class" },
    { text = "Where we met", value = "where" },
    { text = "Reputation", value = "rep" },
    { text = "Most runs together", value = "runs" },
    { text = "Most time together", value = "together" },
}
local SHOW = {
    { text = "Pugs", value = "pugs" },
    { text = "Guildmates", value = "guild" },
    { text = "Everyone", value = "all" },
}
local CLASSES = { "WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", "SHAMAN", "MAGE", "WARLOCK", "DRUID" }
local function classOptions()
    local out = { { text = "All classes", value = "all" } }
    for _, c in ipairs(CLASSES) do
        local n = TS.PHRASES.classNames[c] or c
        out[#out + 1] = { text = (n:gsub("^%l", string.upper)), value = c }
    end
    return out
end

-- where and when we first met everyone, and how many runs together, from the runs themselves
local function meetings()
    local met = {}
    for _, run in pairs(TS.db.runs or {}) do
        local t = run.start or run.stop or 0
        for name in pairs(run.members or {}) do
            local m = met[name]
            if not m then m = { t = t, where = run.dungeon or "?", n = 0, last = 0 }; met[name] = m end
            if t < m.t then m.t, m.where = t, run.dungeon or "?" end
            m.n = m.n + 1
            m.last = math.max(m.last, run.stop or t)
        end
    end
    -- met outside a dungeon first: on the road, over a quest, or in a battleground
    for name, r in pairs(TS.db.roads or {}) do
        local rm = r.met
        if rm and rm.t then
            local m = met[name]
            if not m then m = { t = rm.t, where = rm.where or "?", n = 0, last = r.lastAt or rm.t, how = rm.how }; met[name] = m
            elseif rm.t < m.t then m.t, m.where, m.how = rm.t, rm.where or "?", rm.how end
            m.last = math.max(m.last or 0, r.lastAt or 0)
        end
    end
    return met
end

-- sort the roster ("seen", "met", "name", "class", "where", "rep", "runs"), as the Sort by menu does
function TS:SetAdventurerSort(v) state.sort = v; self:RefreshUI() end
function TS:SetAdventurerClass(v) state.class = v; self:RefreshUI() end
-- open someone's profile (from the notice when they join)
function TS:ShowAdventurer(name)
    state.selected = name
    local p = self:Player(name)
    local myGuild = self:MyGuild()
    if p then state.show = (myGuild and p.guild == myGuild) and "guild" or "pugs" end
    state.search, state.class, state.seen = "", "all", "all"
    self:ShowUI("adventurers")
    self:RefreshUI()
end

local function list()
    local myGuild = TS:MyGuild()
    local q = state.search:lower()
    local out = {}
    local met = meetings()
    for name, p in pairs(TS.db.players) do
        if name ~= TS.me and not TS.db.my[name] then
            local isGuild = myGuild and p.guild == myGuild
            if (state.show == "all" or (state.show == "guild") == (isGuild and true or false))
                and (q == "" or name:lower():find(q, 1, true))
                and (state.class == "all" or p.class == state.class)
                and (state.seen == "all" or (TS:SeenByMe(name) == (state.seen == "me"))) then
                local mt = met[name] or {}
                out[#out + 1] = { key = name, name = name, p = p, metAt = mt.t, metWhere = mt.where, runs = mt.n or 0,
                    seen = p.lastSeen or mt.last or 0, rep = TS:ReputationScore(p), together = (mt.n or 0) + ((TS.db.roads or {})[name] and ((TS.db.roads[name].outings or 0) + (TS.db.roads[name].bg and TS.db.roads[name].bg.n or 0)) or 0) }
            end
        end
    end
    local P = TS.PHRASES
    local function className(d) return (d.p.class and P.classNames[d.p.class]) or "~" end
    local sorters = {
        seen = function(a, b) return a.seen > b.seen end,
        met = function(a, b) return (a.metAt or math.huge) < (b.metAt or math.huge) end,
        name = function(a, b) return TS.short(a.name):lower() < TS.short(b.name):lower() end,
        class = function(a, b) return className(a) < className(b) end,
        where = function(a, b) return (a.metWhere or "~") < (b.metWhere or "~") end,
        rep = function(a, b) return a.rep > b.rep end,
        runs = function(a, b) return a.runs > b.runs end,
        together = function(a, b) return a.together > b.together end,
    }
    local by = sorters[state.sort] or sorters.seen
    table.sort(out, function(a, b)
        if by(a, b) then return true end
        if by(b, a) then return false end
        -- ties: most recently seen first, then by name
        if a.seen ~= b.seen then return a.seen > b.seen end
        return a.name < b.name
    end)
    return out
end

-- the third roster line: the strongest verdict (a serious one is always shown), and how many more
local TIER_ORDER = { serious = 1, praise = 2, neutral = 3, warning = 4 }
local function verdictLine(name, p)
    local list = {}
    for v, n in pairs(p.votes or {}) do
        local t = TS.VOTE_INFO[v] and TS.VOTE_INFO[v].tier
        list[#list + 1] = { v = v, n = n, s = t == "serious", o = TIER_ORDER[t] or 5 }
    end
    if #list == 0 then return "|cff808080no guild votes yet|r" end
    table.sort(list, function(a, b)
        if a.s ~= b.s then return a.s end
        if a.n ~= b.n then return a.n > b.n end
        if a.o ~= b.o then return a.o < b.o end
        return a.v < b.v
    end)
    -- three fit on the line; every serious verdict is always shown
    local parts = {}
    for _, e in ipairs(list) do
        -- (0.44.5) xN = in N runs (not N ballots), as the profile now says in words; kept short for the row
        if e.s or #parts < 3 then parts[#parts + 1] = TS.VoteColor(e.v) .. TS:VoteName(e.v, p) .. (e.n > 1 and (" x" .. e.n) or "") .. "|r" end
    end
    local rest = #list - #parts
    return table.concat(parts, " · ") .. (rest > 0 and ("  |cffaaaaaa+" .. rest .. (rest == 1 and " verdict" or " verdicts") .. "|r") or "")
end

local ROW_H = 50
local function setupRow(row, d)
    local pl = d.p
    -- three lines: name and level; class/spec and runs together; the strongest verdict
    if not row.line3 then
        row.line3 = UI.Font(row, "GameFontDisableSmall", "", "LEFT")
        row.line3:SetPoint("BOTTOMLEFT", 44, 5)
        row.line3:SetPoint("RIGHT", -6, 0)
        row.line3:SetWordWrap(false)
        row.sub:ClearAllPoints()
        row.sub:SetPoint("TOPLEFT", 44, -20)
        row.sub:SetPoint("RIGHT", -6, 0)
        row.text:ClearAllPoints()
        row.text:SetPoint("TOPLEFT", 44, -5)
        row.text:SetPoint("RIGHT", -110, 0)
        row.icon:SetSize(34, 34)
        row.tree1 = row:CreateTexture(nil, "OVERLAY"); row.tree1:SetSize(14, 14); row.tree1:SetPoint("BOTTOMRIGHT", row.icon, "BOTTOMRIGHT", 3, -3)
        row.tree2 = row:CreateTexture(nil, "OVERLAY"); row.tree2:SetSize(14, 14); row.tree2:SetPoint("RIGHT", row.tree1, "LEFT", -1, 0)
        row.right:ClearAllPoints()
        row.right:SetPoint("TOPRIGHT", -6, -6)
    end
    local trees = TS.SetAdventurerIcon(row.icon, pl)
    row.tree1:SetShown(trees ~= nil and trees[2] ~= nil); row.tree2:SetShown(trees ~= nil and trees[1] ~= nil)
    if trees then
        if trees[2] then row.tree1:SetTexture(trees[2]) end
        if trees[1] then row.tree2:SetTexture(trees[1]) end
    end
    row.text:SetText(TS.ClassColor(pl.class) .. TS.short(d.name) .. "|r" .. (pl.level and ("  |cff9d9d9d" .. pl.level .. "|r") or ""))
    local spec = TS:AdventurerSpecLine(d.name, pl)
    -- runs together, else what we shared outside dungeons, else only seen
    local road = TS:RoadShort(d.name, d.runs > 0 and 1 or 2)
    local shared = (d.runs > 0 and (d.runs .. (d.runs == 1 and " run" or " runs") .. " together" .. (road and (" · " .. road) or "")))
        or road or "seen in a group, nothing shared yet"
    row.sub:SetText((spec ~= "" and (spec .. " · ") or "") .. shared
        .. (TS:AdventurerCardCount(d.name) > 0 and d.runs > 0 and not road and (" · " .. TS:AdventurerCardCount(d.name) .. (TS:AdventurerCardCount(d.name) == 1 and " card" or " cards")) or ""))
    row.line3:SetText(verdictLine(d.name, pl))
    -- the right side shows what the list is sorted by
    local right = ""
    if state.sort == "where" or state.sort == "met" then
        right = "|cffaaaaaa" .. (d.metWhere or "") .. (d.metAt and d.metAt > 0 and (", " .. date("%b %d", d.metAt)) or "") .. "|r"
    elseif state.sort == "class" then
        right = pl.class and (TS.ClassColor(pl.class) .. ((TS.PHRASES.classNames[pl.class] or ""):gsub("^%l", string.upper)) .. "|r") or ""
    elseif state.sort == "rep" then
        right = "|cffaaaaaa" .. string.format("%+d", d.rep) .. "|r"
    elseif state.sort == "together" then
        local tier
        for _, t in ipairs(TS.FAMILIARITY) do if d.together >= t.n then tier = t.name end end
        right = "|cffaaaaaa" .. (tier or "") .. "|r"
    elseif d.seen and d.seen > 0 then
        right = "|cffaaaaaa" .. date("%b %d", d.seen) .. "|r"
    end
    row.right:SetText(right)
    -- every vote, in full, on hover
    row.onEnter = function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(TS.ClassColor(pl.class) .. TS.short(d.name) .. "|r")
        local rep = TS:ReputationText(d.name)
        if rep ~= "" then GameTooltip:AddLine(rep, 1, 1, 1, true) end
        local sup = TS:SeriousSupportText(d.name, pl)
        if sup then GameTooltip:AddLine("Serious verdict: " .. sup, 1, 0.5, 0.5, true) end
        GameTooltip:Show()
    end
end

local function build(p)
    p.search = UI.Search(p, 150, function(t) state.search = t; TS:RefreshUI() end)
    p.search:SetPoint("TOPLEFT", 8, -2)
    p.show = UI.Dropdown(p, 110, function() return SHOW end, function() return state.show end, function(v) state.show = v; TS:RefreshUI() end, "Pugs")
    p.show:SetPoint("LEFT", p.search, "RIGHT", 8, 0)
    p.classDD = UI.Dropdown(p, 110, classOptions, function() return state.class end, function(v) state.class = v; TS:RefreshUI() end, "All classes")
    p.classDD:SetPoint("LEFT", p.show, "RIGHT", 8, 0)
    p.sortLabel = UI.Font(p, "GameFontNormalSmall", "Sort by", "LEFT")
    p.sortLabel:SetPoint("LEFT", p.classDD, "RIGHT", 10, 0)
    p.sort = UI.Dropdown(p, 150, function() return SORTS end, function() return state.sort end, function(v) state.sort = v; TS:RefreshUI() end, "Last seen")
    p.sort:SetPoint("LEFT", p.sortLabel, "RIGHT", 6, 0)
    -- (0.44) who saw them: me, a guildmate (heard of through one), or everyone
    p.seenLabel = UI.Font(p, "GameFontNormalSmall", "Seen by", "LEFT")
    p.seenLabel:SetPoint("LEFT", p.sort, "RIGHT", 10, 0)
    p.seenBy = UI.Dropdown(p, 110, function() return SEEN end, function() return state.seen end, function(v) state.seen = v; TS:RefreshUI() end, "Everyone")
    p.seenBy:SetPoint("LEFT", p.seenLabel, "RIGHT", 6, 0)

    local left = UI.Panel(p)
    left:SetPoint("TOPLEFT", 0, -30)
    left:SetPoint("BOTTOMLEFT", 0, 0)
    left:SetWidth(400)
    p.list = UI.List(left, ROW_H, setupRow, function(d)
        state.selected = d.name
        TS:RefreshUI()
    end)
    p.list:SetPoint("TOPLEFT", 4, -4)
    p.list:SetPoint("BOTTOMRIGHT", -4, 4)

    local right = UI.Panel(p)
    right:SetPoint("TOPLEFT", left, "TOPRIGHT", 8, 0)
    right:SetPoint("BOTTOMRIGHT", 0, 0)
    -- the header: icon (with a hybrid's two trees), name, who they are, their guild
    p.icon = right:CreateTexture(nil, "ARTWORK")
    p.icon:SetSize(52, 52)
    p.icon:SetPoint("TOPLEFT", 16, -14)
    p.tree1 = right:CreateTexture(nil, "OVERLAY"); p.tree1:SetSize(20, 20); p.tree1:SetPoint("BOTTOMRIGHT", p.icon, "BOTTOMRIGHT", 4, -4)
    p.tree2 = right:CreateTexture(nil, "OVERLAY"); p.tree2:SetSize(20, 20); p.tree2:SetPoint("RIGHT", p.tree1, "LEFT", -1, 0)
    p.name = UI.Font(right, "GameFontNormalLarge", "", "LEFT")
    p.name:SetPoint("TOPLEFT", p.icon, "TOPRIGHT", 12, -2)
    p.ident = UI.Font(right, "GameFontHighlight", "", "LEFT")
    p.ident:SetPoint("TOPLEFT", p.name, "BOTTOMLEFT", 0, -4)
    p.ident:SetPoint("RIGHT", -16, 0)
    p.guild = UI.Font(right, "GameFontDisableSmall", "", "LEFT")
    p.guild:SetPoint("TOPLEFT", p.ident, "BOTTOMLEFT", 0, -3)
    -- (0.44.7) four numbers, each explained on hover; Cards opens their card file
    p.stats, p.statBtns = {}, {}
    for i, t in ipairs(TS.ADVENTURER_TILES) do
        local b = CreateFrame("Button", nil, right)
        b:SetSize(110, 36)
        b:SetPoint("TOPLEFT", 16 + (i - 1) * 120, -78)
        local n = UI.Font(b, "GameFontNormalLarge", "", "CENTER")
        n:SetWidth(110)
        n:SetPoint("TOP", 0, -2)
        local l = UI.Font(b, "GameFontDisableSmall", t.label, "CENTER")
        l:SetWidth(110)
        l:SetPoint("TOP", n, "BOTTOM", 0, -2)
        b.label = l
        if t.key == "cards" then
            b.hl = b:CreateTexture(nil, "HIGHLIGHT"); b.hl:SetAllPoints(); b.hl:SetColorTexture(1, 0.85, 0.4, 0.10)
            b:SetScript("OnClick", function() if state.selected then TS:ShowCards(state.selected) end end)
        end
        b:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
            GameTooltip:SetText(t.label)
            GameTooltip:AddLine(t.tip, 1, 1, 1, true)
            if self.extra then GameTooltip:AddLine(self.extra, 0.8, 0.8, 0.8, true) end
            if t.key == "cards" then GameTooltip:AddLine("Click to open their cards.", 0.5, 1, 0.5) end
            GameTooltip:Show()
        end)
        b:SetScript("OnLeave", function() GameTooltip:Hide() end)
        p.stats[i], p.statBtns[i] = n, b
    end
    -- the rest: impression, reputation, runs, cards (one block, sections in gold)
    -- (scrolls, since a long history runs past the panel)
    local sf = CreateFrame("ScrollFrame", nil, right, "UIPanelScrollFrameTemplate")
    sf:SetPoint("TOPLEFT", 16, -124)
    sf:SetPoint("RIGHT", -30, 0)
    p.sf = sf
    local body = CreateFrame("Frame", nil, sf)
    body:SetSize(440, 10)
    sf:SetScrollChild(body)
    p.body = body
    -- (0.44.7) the profile is laid out from blocks of text and real buttons (dungeon rows, cards), pooled;
    -- p.info still answers GetText() with the whole profile as one text, as before
    p.texts, p.links, p.used = {}, {}, { text = 0, link = 0 }
    p.info = { GetText = function() return p.profileText end, SetText = function(_, t) p.profileText = t end }
    -- (0.40) Your Private Journal: dated entries shown as prose, each with Edit and Delete; Add journal entry
    p.jHead = UI.Font(body, "GameFontNormal", "|cffffd200Your Private Journal|r", "LEFT")
    p.jSub = UI.Font(body, "GameFontDisableSmall", "Visible only to you. Kept on this computer; never shared or told in tales.", "LEFT")
    p.jAdd = UI.Button(body, "Add journal entry", 140, 20, function()
        local name = state.selected
        if not name then return end
        UI.WriteDialog("Journal: " .. TS.short(name), "Visible only to you. Kept on this computer; never sent to anyone, never shared with the guild, never told in tales.",
            "", TS.JOURNAL_MAX, function(text) TS:SaveJournal(name, nil, text); TS:RefreshUI() end)
    end)
    p.jEntries = {}
    sf:SetPoint("BOTTOM", 0, 44)
    p.clear = UI.Button(right, "Clear votes (officers)", 170, 22, function()
        local name = state.selected
        if not name then return end
        local _, _, rank = GetGuildInfo("player")
        if not rank or rank > 1 then TS.Print("Only guild officers can clear someone's votes.") return end
        for _, run in pairs(TS.db.runs) do if run.votes then run.votes[name] = nil; run.story = nil end end
        TS:RecountReputation(name)
        TS:RefreshUI()
    end)
    p.clear:SetPoint("BOTTOMLEFT", 16, 12)
end

local GOLD = "|cffffd200"
-- is this person in my guild (the same test as the Guildmates list)
local function isGuildmate(pl)
    local myGuild = TS:MyGuild()
    return (myGuild and pl and pl.guild == myGuild) and true or false
end
TS.AdventurerIsGuildmate = isGuildmate

-- the first part of the profile, as text: Background (guildmates) or Impression (pugs), figures, reputation,
-- testimony, votes heard
local function profileTop(name, pl)
    local lines = {}
    local guildmate = isGuildmate(pl)
    -- (0.44.7) a guildmate gets a Background; The Company's Impression is for pugs
    if guildmate then
        lines[#lines + 1] = GOLD .. "Background|r"
        lines[#lines + 1] = TS:Background(name)
    else
        lines[#lines + 1] = GOLD .. "The Company's Impression|r"
        lines[#lines + 1] = TS:Impression(name)
    end
    lines[#lines + 1] = ""
    -- the figures behind it
    local rc = TS:RecordedContributions(name)
    if #rc > 0 then
        lines[#lines + 1] = GOLD .. "Recorded Contributions|r"
        for _, l in ipairs(rc) do lines[#lines + 1] = "|cffcccccc" .. l .. "|r" end
        lines[#lines + 1] = ""
    end
    -- the guild's reputation for them, with what supports a serious verdict
    local list = {}
    for i, v in ipairs(TS.VOTE_ORDER) do
        local n = pl.votes and pl.votes[v]
        if n then list[#list + 1] = { v = v, n = n, s = TS.VOTE_INFO[v] and TS.VOTE_INFO[v].tier == "serious", i = i } end
    end
    table.sort(list, function(a, b) if a.s ~= b.s then return a.s end if a.n ~= b.n then return a.n > b.n end return a.i < b.i end)
    -- (0.44.7) guildmates aren't voted on: the empty section is left out for them (stored votes still show)
    if not (guildmate and #list == 0) then lines[#lines + 1] = GOLD .. "Guild Reputation|r" end
    if #list == 0 then
        if not guildmate then lines[#lines + 1] = "|cff808080No guild votes yet.|r" end
    else
        -- (0.44.5) these count runs (a verdict the guild reached in a run counts once for that run), not ballots:
        -- the serious-verdict line below counts ballots, so each says which it is
        lines[#lines + 1] = "|cffaaaaaaThe guild's verdicts, by run:|r " .. TS.VerdictRunsText(list, pl)
        local sup = TS:SeriousSupportText(name, pl)
        if sup then lines[#lines + 1] = "|cffff8080Serious verdict: " .. sup .. "|r" end
    end
    if not (guildmate and #list == 0) then lines[#lines + 1] = "" end
    -- (0.40) The Company's Testimony: what guild members wrote with their ballots, by expedition, newest first.
    -- Each author's account as they wrote it; ballots without testimony are simply ballots
    local testimony = TS:TestimonyFor(name)
    if #testimony > 0 then
        lines[#lines + 1] = GOLD .. "The Company's Testimony|r  |cffaaaaaaAccounts recorded by members of the guild|r"
        for _, g in ipairs(testimony) do
            local run = g.run
            local fin = TS.RunFinished and TS:RunFinished(run)
            lines[#lines + 1] = "|cffe6dcc8" .. (run.dungeon or "?") .. "|r  |cffaaaaaa" .. date("%B %d, %Y", run.stop or run.start or 0)
                .. (fin == true and " · Completed expedition" or (fin == false and " · Left unfinished" or "")) .. "|r"
            for _, e in ipairs(g.entries) do
                local words = {}
                for _, v in ipairs(e.picks or {}) do words[#words + 1] = TS.VoteColor(v) .. TS:VoteName(v, pl) .. "|r" end
                lines[#lines + 1] = "   " .. TS.short(e.author) .. (#words > 0 and ("  " .. table.concat(words, " · ")) or "")
                lines[#lines + 1] = "   |cffdddddd" .. e.text .. "|r"
            end
            lines[#lines + 1] = "   |cff808080" .. #g.entries .. (#g.entries == 1 and " testimony" or " testimonies") .. " · " .. g.ballots .. (g.ballots == 1 and " submitted ballot" or " submitted ballots") .. "|r"
        end
        lines[#lines + 1] = ""
    end
    -- (0.44) votes heard from guildmates for runs this computer doesn't hold: display only, never counted
    local heard = TS:HeardVotesFor(name)
    if #heard > 0 then
        lines[#lines + 1] = GOLD .. "Heard from the Guild|r  |cffaaaaaaVotes on expeditions not in this chronicle (not counted)|r"
        for i = 1, math.min(8, #heard) do
            local e = heard[i]
            local words = {}
            for _, v in ipairs(TS.ParsePicks(e.v)) do words[#words + 1] = TS.VoteColor(v) .. TS:VoteName(v, pl) .. "|r" end
            lines[#lines + 1] = "   " .. TS.short(e.by) .. " voted: " .. table.concat(words, " · ") .. "  |cffaaaaaa" .. date("%B %d, %Y", e.at or 0) .. "|r"
        end
        lines[#lines + 1] = ""
    end
    return table.concat(lines, "\n")
end

-- (0.44.7) the header tiles: label, and what the number means (on hover)
TS.ADVENTURER_TILES = {
    { key = "total", label = "Runs recorded", tip = "Dungeon runs this chronicle holds with them in the company: yours, and guild tales shared with you. The same runs as Dungeons Delved Together below." },
    { key = "withMe", label = "With you", tip = "Of those runs, the ones you were in yourself (on this character)." },
    { key = "guild", label = "Guild runs", tip = "Of those runs, the ones recorded as a guild run of your guild: a dungeon with 3 or more guild members in the company (a raid: 3 or more, and at least half the raid), decided when the run ended. Nobody else needs TavernScribe for it to count." },
    { key = "cards", label = "Cards", tip = "Every card award they hold, shared awards included (a card a few people earned together counts for each of them)." },
}
TS.ADVENTURER_RUNS_SHOWN = 6

-- pooled blocks inside the scrolling body
local function resetBlocks(p)
    p.used.text, p.used.link = 0, 0
    p.plain = {}
end
local function hideUnused(p)
    for i = p.used.text + 1, #p.texts do p.texts[i]:Hide() end
    for i = p.used.link + 1, #p.links do p.links[i]:Hide() end
end
local function addText(p, str, y, w)
    if str == "" then return y end
    p.used.text = p.used.text + 1
    local fs = p.texts[p.used.text]
    if not fs then
        fs = UI.Font(p.body, "GameFontHighlight", "", "LEFT")
        fs:SetJustifyV("TOP")
        fs:SetWordWrap(true)
        if fs.SetSpacing then fs:SetSpacing(2) end
        p.texts[p.used.text] = fs
    end
    fs:ClearAllPoints(); fs:SetPoint("TOPLEFT", 0, -y); fs:SetWidth(w)
    fs:SetText(str); fs:Show()
    p.plain[#p.plain + 1] = str
    return y + (fs:GetStringHeight() or 12) + 2
end
-- a clickable line or word: highlight on hover, a tooltip, a click
local function addLink(p, str, x, y, w, onClick, onEnter)
    p.used.link = p.used.link + 1
    local b = p.links[p.used.link]
    if not b then
        b = CreateFrame("Button", nil, p.body)
        b.text = UI.Font(b, "GameFontHighlight", "", "LEFT")
        b.text:SetPoint("LEFT", 2, 0)
        b.text:SetWordWrap(false)
        b.hl = b:CreateTexture(nil, "HIGHLIGHT"); b.hl:SetAllPoints(); b.hl:SetColorTexture(1, 0.85, 0.4, 0.12)
        b:SetScript("OnClick", function(self) if self.click then self.click(self) end end)
        b:SetScript("OnEnter", function(self)
            if not self.enter then return end
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            self.enter(self)
            GameTooltip:Show()
        end)
        b:SetScript("OnLeave", function() GameTooltip:Hide() end)
        p.links[p.used.link] = b
    end
    b.text:SetText(str)
    local tw = w or ((b.text:GetStringWidth() or 60) + 6)
    b.text:SetWidth(tw - 4)
    b:SetSize(tw, 16)
    b:ClearAllPoints(); b:SetPoint("TOPLEFT", x, -y)
    b.click, b.enter = onClick, onEnter
    b:Show()
    p.plain[#p.plain + 1] = str
    return b, tw
end

-- open a run's tale from the profile
function TS:OpenTaleFromProfile(runId)
    if not (runId and self.db.runs[runId]) then return false end
    self:SelectTale(runId)
    self:ShowUI("tales")
    self:RefreshUI()
    return true
end
-- pop one of their cards up, large, with its back a click away
function TS:ShowAdventurerCard(name, card)
    local pl = self:Player(name)
    if not (pl and card) then return end
    UI.ShowBigCard(card, name, { class = pl.class, race = pl.race, spec = pl.spec })
end

-- the rows of Dungeons Delved Together: every run, newest first (a long list shows the first few and a toggle)
local function runLine(run, name, pl, repeated)
    local fin = TS.RunFinished and TS:RunFinished(run)
    local kills = run.kills or 0
    local done = (fin == false) and ("left unfinished, " .. kills .. (kills == 1 and " boss" or " bosses"))
        or ((fin and "completed, " or "") .. kills .. (kills == 1 and " boss" or " bosses"))
    local v = TS:VoteVerdict(run, name)
    local words = {}
    for _, s in ipairs(v and v.serious or {}) do words[#words + 1] = TS.VoteColor(s.v) .. TS:VoteName(s.v, pl) .. "|r" end
    for j, pk in ipairs(v and v.picks or {}) do if j <= 2 then words[#words + 1] = TS.VoteColor(pk.v) .. TS:VoteName(pk.v, pl) .. "|r" end end
    local t = run.stop or run.start or 0
    local m = run.members and run.members[name]
    local spec = m and m.spec and m.spec ~= "Hybrid" and m.spec or nil
    -- the same dungeon on the same day: the time tells them apart
    return (run.dungeon or "?") .. "  |cffaaaaaa" .. date("%b %d, %Y", t) .. (repeated and date(" %H:%M", t) or "") .. " · " .. done
        .. (spec and (" · as " .. spec) or "") .. "|r" .. (#words > 0 and ("  " .. table.concat(words, ", ")) or "")
end

local function renderProfile(p, name, pl, w)
    resetBlocks(p)
    local y = addText(p, profileTop(name, pl), 0, w)
    -- Dungeons Delved Together: each row opens its tale
    local runs = TS:AdventurerRuns(name)
    y = y + 4
    y = addText(p, GOLD .. "Dungeons Delved Together|r" .. (#runs > 0 and ("  |cffaaaaaa(" .. #runs .. " in all · click one to read its tale)|r") or ""), y, w)
    if #runs == 0 then y = addText(p, "|cff808080No recorded runs together yet.|r", y, w) end
    local seenDay = {}
    for _, run in ipairs(runs) do
        local k = (run.dungeon or "?") .. date("%Y%m%d", run.stop or run.start or 0)
        seenDay[k] = (seenDay[k] or 0) + 1
    end
    local shown = state.allRuns == name and #runs or math.min(#runs, TS.ADVENTURER_RUNS_SHOWN)
    for i = 1, shown do
        local run = runs[i]
        local k = (run.dungeon or "?") .. date("%Y%m%d", run.stop or run.start or 0)
        local id = run.id
        local has = id and TS.db.runs[id] ~= nil
        local str = runLine(run, name, pl, seenDay[k] > 1) .. (has and "" or "  |cff808080No tale recorded|r")
        addLink(p, str, 0, y, w, has and function() TS:OpenTaleFromProfile(id) end or nil, function()
            GameTooltip:SetText(run.dungeon or "?")
            GameTooltip:AddLine(has and "Click to read this run's tale." or "No tale recorded for this run.", 1, 1, 1, true)
        end)
        y = y + 17
    end
    if #runs > TS.ADVENTURER_RUNS_SHOWN then
        local all = state.allRuns == name
        addLink(p, "|cff66bbff" .. (all and "Show fewer" or ("Show all " .. #runs)) .. "|r", 0, y, nil, function()
            state.allRuns = (state.allRuns ~= name) and name or nil
            TS:RefreshUI()
        end)
        y = y + 18
    end
    -- outside dungeons: the road, quests, battlegrounds
    local road = TS:RoadLines(name)
    if #road > 0 then
        y = y + 10
        y = addText(p, GOLD .. "Roads Shared Outside Dungeons|r\n" .. table.concat(road, "\n"), y, w)
    end
    -- Deeds on Record: their cards, rarest first; click one to see it
    local deeds = TS:DeedCards(name, 8)
    if #deeds > 0 then
        y = y + 10
        y = addText(p, GOLD .. "Deeds on Record|r  |cffaaaaaa(their cards · click one to see it, click it again to turn it over)|r", y, w)
        local x = 0
        for i, cd in ipairs(deeds) do
            local def = TS.CARDS[cd.c]
            local q = TS.QUALITY[cd.q or def.quality] or TS.QUALITY[1]
            local label = q.hex .. TS:CardTitle(def, pl.class) .. "|r" .. (i < #deeds and "," or "")
            local b, tw = addLink(p, label, x, y, nil, function() TS:ShowAdventurerCard(name, cd) end, function()
                GameTooltip:SetText(q.hex .. TS:CardTitle(def, pl.class) .. "|r")
                if cd.dn then GameTooltip:AddLine(cd.dn .. (cd.d and (", " .. date("%b %d, %Y", cd.d)) or ""), 0.8, 0.8, 0.8) end
                if cd.sh then GameTooltip:AddLine("Shared with others in the run.", 0.8, 0.8, 0.8) end
                GameTooltip:AddLine("Click to see the card.", 0.5, 1, 0.5)
            end)
            if x > 0 and x + tw > w then
                x = 0; y = y + 17
                b:ClearAllPoints(); b:SetPoint("TOPLEFT", 0, -y)
            end
            b.card = cd
            x = x + tw + 4
        end
        y = y + 17
        local nAll = TS:AdventurerCardCount(name)   -- (0.44.8) the same count as the Cards tile
        local more = nAll - #deeds
        addLink(p, "|cff66bbff" .. (more > 0 and ("All their cards (" .. nAll .. ")") or "Open their cards") .. "|r", 0, y, nil,
            function() TS:ShowCards(name) end)
        y = y + 18
    end
    hideUnused(p)
    p.profileText = table.concat(p.plain, "\n")
    return y
end

local function refresh(p)
    p.show:Refresh(); p.sort:Refresh(); p.classDD:Refresh()
    local rows = list()
    p.list:SetData(rows, "Nobody here yet. Group up, and TavernScribe will remember who you meet.")
    if not state.selected and rows[1] then state.selected = rows[1].name end
    p.list:Select(state.selected)
    local pl = state.selected and TS:Player(state.selected)
    if not pl then
        p.name:SetText(""); p.ident:SetText(""); p.guild:SetText(""); p.info:SetText(""); p.clear:Hide()
        resetBlocks(p); hideUnused(p)
        for _, b in ipairs(p.statBtns) do b:Hide() end
        p.jHead:Hide(); p.jSub:Hide(); p.jAdd:Hide()
        for _, e in ipairs(p.jEntries) do e.head:Hide(); e.text:Hide(); e.edit:Hide(); e.del:Hide() end
        p.icon:SetTexture(nil); p.tree1:Hide(); p.tree2:Hide()
        for _, s in ipairs(p.stats) do s:SetText("") end
        return
    end
    local name = state.selected
    -- (0.44.7) officers' Clear votes only where there are votes to clear, or for a pug
    local hasVotes = next(pl.votes or {}) ~= nil
    p.clear:SetShown(hasVotes or not isGuildmate(pl))
    for _, b in ipairs(p.statBtns) do b:Show() end
    local trees = TS.SetAdventurerIcon(p.icon, pl)
    p.tree1:SetShown(trees ~= nil and trees[2] ~= nil); p.tree2:SetShown(trees ~= nil and trees[1] ~= nil)
    if trees then
        if trees[2] then p.tree1:SetTexture(trees[2]) end
        if trees[1] then p.tree2:SetTexture(trees[1]) end
    end
    p.name:SetText(TS.ClassColor(pl.class) .. TS.short(name) .. "|r")
    local P = TS.PHRASES
    local race = pl.race and P.races[pl.race]
    local who = {}
    if pl.level then who[#who + 1] = "Level " .. pl.level end
    if race then who[#who + 1] = (race.adj:gsub("^%l", string.upper)) end
    -- (0.44.7) with dual spec, the specs seen in our runs, most played first ("Shadow / Holy Priest")
    local spec, hist = TS:AdventurerSpecLine(name, pl)
    if spec ~= "" then who[#who + 1] = spec end
    p.ident:SetText(table.concat(who, " · "))
    p.specHist = hist
    local mt = meetings()[name]
    local HOW = { road = " on the road", quest = " on a quest", bg = ", in battle" }
    local _, tier = TS:Familiarity(name)
    p.guild:SetText((tier and ("|cffffd200" .. tier .. "|r  ·  ") or "") .. (pl.guild and ("<" .. pl.guild .. ">  ") or "")
        .. (mt and ("First met" .. (HOW[mt.how] or "") .. " in " .. (mt.where or "?") .. ", " .. date("%b %d, %Y", mt.t)) or "")
        .. (pl.tsVersion and ("  ·  uses TavernScribe " .. tostring(pl.tsVersion)) or ""))
    -- (0.44.7) the tiles, worked out from the same stored runs as the dungeon list
    local counts = TS:AdventurerCounts(name)
    for i, t in ipairs(TS.ADVENTURER_TILES) do
        p.stats[i]:SetText(tostring(counts[t.key] or 0))
        p.statBtns[i].extra = nil
    end
    p.statBtns[4].extra = counts.shared > 0 and (counts.cards - counts.shared .. " their own, " .. counts.shared .. " shared") or nil
    if hist and #hist > 1 then
        local parts = {}
        for _, e in ipairs(hist) do parts[#parts + 1] = e.spec .. " in " .. e.n .. (e.n == 1 and " run" or " runs") end
        p.statBtns[1].extra = "Specs seen: " .. table.concat(parts, ", ")
    end
    local w = (p.sf.GetWidth and p.sf:GetWidth()) or 0
    if not w or w < 100 then w = 440 end
    p.body:SetWidth(w)
    -- the journal under the profile: newest first, an earlier (undated) note last
    local y = renderProfile(p, name, pl, w) + 16
    p.jHead:Show(); p.jSub:Show(); p.jAdd:Show()
    p.jHead:ClearAllPoints(); p.jHead:SetPoint("TOPLEFT", 0, -y)
    p.jAdd:ClearAllPoints(); p.jAdd:SetPoint("TOPRIGHT", p.body, "TOPRIGHT", 0, -y + 2)
    y = y + 16
    p.jSub:ClearAllPoints(); p.jSub:SetPoint("TOPLEFT", 0, -y)
    y = y + 18
    local entries = {}
    for _, e in ipairs(TS:Journal(name)) do entries[#entries + 1] = e end
    table.sort(entries, function(a, b) if (a.t or 0) ~= (b.t or 0) then return (a.t or 0) > (b.t or 0) end return (a.id or 0) > (b.id or 0) end)
    if #entries == 0 then
        p.jSub:SetText("Visible only to you. No entries yet.")
    else
        p.jSub:SetText("Visible only to you. Kept on this computer; never shared or told in tales.")
    end
    for i, e in ipairs(entries) do
        local row = p.jEntries[i]
        if not row then
            row = {}
            row.head = UI.Font(p.body, "GameFontNormalSmall", "", "LEFT")
            row.text = UI.Font(p.body, "GameFontHighlight", "", "LEFT")
            row.text:SetWordWrap(true)
            row.text:SetJustifyV("TOP")
            row.edit = UI.Button(p.body, "Edit", 50, 18, function(b)
                local en = b.entry
                if not en then return end
                UI.WriteDialog("Journal: " .. TS.short(state.selected or ""), "Visible only to you. Kept on this computer; never shared or told in tales.",
                    en.text or "", TS.JOURNAL_MAX, function(text)
                        if (text or ""):match("%S") then TS:SaveJournal(state.selected, en.id, text) end
                        TS:RefreshUI()
                    end)
            end)
            -- delete asks once more on the button itself (no dialog to dismiss by accident)
            row.del = UI.Button(p.body, "Delete", 56, 18, function(b)
                if b.confirm and b.entry then
                    TS:DeleteJournal(state.selected, b.entry.id)
                    b.confirm = nil
                    TS:RefreshUI()
                else
                    b.confirm = true
                    b:SetText("Confirm?")
                    if C_Timer then C_Timer.After(4, function() if b.confirm then b.confirm = nil; b:SetText("Delete") end end) end
                end
            end)
            p.jEntries[i] = row
        end
        row.edit.entry, row.del.entry = e, e
        row.del.confirm = nil
        row.del:SetText("Delete")
        local when = e.earlier and "An earlier note (date not recorded)" or date("%B %d, %Y", e.t or 0)
        row.head:SetText("|cffd8c8a0" .. when .. (e.dungeon and (" · " .. e.dungeon) or "") .. "|r")
        row.head:ClearAllPoints(); row.head:SetPoint("TOPLEFT", 8, -y)
        row.del:ClearAllPoints(); row.del:SetPoint("TOPRIGHT", p.body, "TOPRIGHT", 0, -y + 2)
        row.edit:ClearAllPoints(); row.edit:SetPoint("RIGHT", row.del, "LEFT", -4, 0)
        y = y + 16
        row.text:SetWidth(w - 16)
        row.text:SetText(e.text or "")
        row.text:ClearAllPoints(); row.text:SetPoint("TOPLEFT", 8, -y)
        y = y + (row.text:GetStringHeight() or 12) + 12
        row.head:Show(); row.text:Show(); row.edit:Show(); row.del:Show()
    end
    for i = #entries + 1, #p.jEntries do
        local row = p.jEntries[i]
        row.head:Hide(); row.text:Hide(); row.edit:Hide(); row.del:Hide()
    end
    p.body:SetHeight(math.max(10, y + 8))
end

TS:RegisterTab({ key = "adventurers", title = "Adventurers", order = 3, build = build, refresh = refresh })
