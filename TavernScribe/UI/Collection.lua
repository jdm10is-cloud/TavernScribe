-- TavernScribe: "Cards" tab - a collection of cards, for me or anyone remembered
local ADDON, TS = ...
local UI = TS.UI

-- the album: one card per family, larger, with filters (category, rarity, Shiny) and, beside it, the chosen
-- family's history: a large card, its rarities as five gems, and every award as a row you can open.
local state = { who = nil }
local PER_ROW, GAP, SCALE = 4, 12, 1.3

local TITLES = {
    { name = "The Accident Prone", test = function(c) return (c.byId.floor or 0) >= 25 end, prog = function(c) return math.min(c.byId.floor or 0, 25) .. " / 25 Floor Inspector cards" end },
    { name = "The Fortunate", test = function(c) return c.shiny >= 10 end, prog = function(c) return math.min(c.shiny, 10) .. " / 10 Shiny cards" end },
    { name = "The Collector", test = function(c) return c.unique >= 25 end, prog = function(c) return math.min(c.unique, 25) .. " / 25 different cards" end },
    { name = "The Myth", test = function(c) return c.legendary >= 5 end, prog = function(c) return math.min(c.legendary, 5) .. " / 5 different Legendary cards" end },
    { name = "The Historian", test = function(c) return c.places >= 10 end, prog = function(c) return math.min(c.places, 10) .. " / 10 places with cards" end },
}

-- (0.41) a card that can be earned on this client: those needing the closed combat log are dormant (their
-- definitions and any copies already earned are kept, but they don't count toward totals or titles)
function TS.CardObtainable(def)
    return def and not def.needsLog
end
function TS:CollectionStats(cards, holder)
    local s = { total = #cards, shiny = 0, unique = 0, legendary = 0, places = 0, byId = {}, secret = 0, dormant = 0 }
    local placeSeen, legSeen = {}, {}
    for _, c in ipairs(cards) do
        local def = TS.CARDS[c.c]
        -- unverified awards (numbers the tracking couldn't stand behind) stay in the collection but count for nothing
        if def and not TS.CardObtainable(def) then
            if not s.byId[c.c] then s.dormant = s.dormant + 1 end
            s.byId[c.c] = (s.byId[c.c] or 0) + 1
        elseif def and not c.uv then
            if not s.byId[c.c] then s.unique = s.unique + 1; if def.secret then s.secret = s.secret + 1 end end
            s.byId[c.c] = (s.byId[c.c] or 0) + 1
            if c.s then s.shiny = s.shiny + 1 end
            if TS:ShownQ(c, holder) >= 5 and not legSeen[c.c] then legSeen[c.c] = true; s.legendary = s.legendary + 1 end
            if c.dn and not placeSeen[c.dn] then placeSeen[c.dn] = true; s.places = s.places + 1 end
        end
    end
    return s
end

local function people()
    -- (0.44.3) your characters pinned on top: the one you're playing first, then your others A-Z
    local list, seen, mine = {}, {}, {}
    for name in pairs(TS.db.my) do if name ~= TS.me then mine[#mine + 1] = name end end
    table.sort(mine)
    if TS.me and TS.db.my[TS.me] then table.insert(mine, 1, TS.me) end
    for _, name in ipairs(mine) do
        if not seen[name] then seen[name] = true; list[#list + 1] = { text = TS.short(name) .. " (you)", value = name, pinned = true } end
    end
    local others = {}
    for name, p in pairs(TS.db.players) do
        if not seen[name] and p.cards and #p.cards > 0 then others[#others + 1] = name end
    end
    table.sort(others)
    for _, name in ipairs(others) do list[#list + 1] = { text = TS.short(name), value = name } end
    return list
end


local function prefs()
    TS.db.settings.collection = TS.db.settings.collection or { cat = "All", rarity = 0, shiny = false, sort = "date" }
    return TS.db.settings.collection
end

-- "New": families someone hasn't looked at yet (everything already collected counts as seen the first time)
local function seenSet(holder)
    TS.db.cardSeen = TS.db.cardSeen or {}
    if not TS.db.cardSeenInit then
        TS.db.cardSeenInit = true
        for name, p in pairs(TS.db.players or {}) do
            TS.db.cardSeen[name] = TS.db.cardSeen[name] or {}
            for _, c in ipairs(p.cards or {}) do
                local def = TS.CARDS[c.c]
                TS.db.cardSeen[name][def and def.ladder or c.c] = true
            end
        end
    end
    TS.db.cardSeen[holder] = TS.db.cardSeen[holder] or {}
    return TS.db.cardSeen[holder]
end

-- (0.44) open a player's card file (from the Company list in My Tales)
function TS:ShowCards(name)
    state.who = name; state.history = nil; prefs().sel = nil
    -- (0.44.7) opened for someone: clear the category, rarity and Shiny filters so their file never looks empty
    prefs().cat, prefs().rarity, prefs().shiny = "All", 0, false
    self:ShowUI("cards")
    self:RefreshUI()
end

local CATS = { "All", "Class", "Combat", "Company", "Curiosities" }
local RARITIES = { { text = "All rarities", value = 0 }, { text = "Common", value = 1 }, { text = "Uncommon", value = 2 },
    { text = "Rare", value = 3 }, { text = "Epic", value = 4 }, { text = "Legendary", value = 5 } }

local function build(p)
    state.who = state.who or TS.me
    p.who = UI.Dropdown(p, 200, people, function() return state.who end, function(v) state.who = v; state.history = nil; prefs().sel = nil; TS:RefreshUI() end, "Whose cards")
    p.who:SetPoint("TOPLEFT", 4, -2)
    p.header = UI.Font(p, "GameFontNormal", "", "LEFT")
    p.header:SetPoint("LEFT", p.who, "RIGHT", 16, 0)
    -- category tabs, rarity, Shiny
    p.catBtns = {}
    for i, cat in ipairs(CATS) do
        local b = UI.TabButton(p, cat, 92, 22, function() prefs().cat = cat; TS:RefreshUI() end)
        b:SetPoint("TOPLEFT", 4 + (i - 1) * 96, -32)
        -- the chosen one: a gold bar under it (not red, which reads as a warning)
        b.sel = b:CreateTexture(nil, "OVERLAY")
        b.sel:SetPoint("BOTTOMLEFT", 6, -3); b.sel:SetPoint("BOTTOMRIGHT", -6, -3); b.sel:SetHeight(3)
        b.sel:SetColorTexture(1, 0.78, 0.25, 1)
        b.sel:Hide()
        p.catBtns[i] = b
    end
    p.rarity = UI.Dropdown(p, 130, function() return RARITIES end, function() return prefs().rarity end, function(v) prefs().rarity = v; TS:RefreshUI() end, "All rarities")
    p.rarity:SetPoint("TOPLEFT", 4 + #CATS * 96 + 8, -30)
    p.shiny = UI.Check(p, "Shiny only", function() return prefs().shiny end, function(v) prefs().shiny = v; TS:RefreshUI() end)
    p.shiny:SetPoint("LEFT", p.rarity, "RIGHT", 10, 0)

    local side = UI.Panel(p)
    side:SetPoint("TOPRIGHT", 0, -60)
    side:SetPoint("BOTTOMRIGHT", 0, 0)
    side:SetWidth(330)
    p.side = side
    local area = UI.Panel(p)
    area:SetPoint("TOPLEFT", 0, -60)
    area:SetPoint("BOTTOMRIGHT", side, "BOTTOMLEFT", -8, 0)
    p.area = area
    local sf = CreateFrame("ScrollFrame", nil, area, "UIPanelScrollFrameTemplate")
    sf:SetPoint("TOPLEFT", 10, -10)
    sf:SetPoint("BOTTOMRIGHT", -28, 10)
    local grid = CreateFrame("Frame", nil, sf)
    grid:SetSize(PER_ROW * (UI.CARD_W + GAP), 10)
    grid:SetScale(SCALE)
    sf:SetScrollChild(grid)
    p.grid = grid
    p.cardFrames = {}
    p.empty = UI.Font(area, "GameFontDisable", "", "CENTER")
    p.empty:SetPoint("CENTER")
    p.empty:SetWidth(400)
    p.empty:SetWordWrap(true)

    -- the side: a summary, or the chosen family's history
    p.summary = UI.Font(side, "GameFontHighlight", "", "LEFT")
    p.summary:SetPoint("TOPLEFT", 14, -14)
    p.summary:SetPoint("RIGHT", -14, 0)
    p.summary:SetWordWrap(true)
    if p.summary.SetSpacing then p.summary:SetSpacing(3) end
    local hist = CreateFrame("Frame", nil, side)
    hist:SetAllPoints()
    p.hist = hist
    hist.title = UI.Font(hist, "GameFontNormalLarge", "", "CENTER")
    hist.title:SetPoint("TOP", 0, -10)
    hist.title:SetWidth(310)
    hist.sub = UI.Font(hist, "GameFontDisableSmall", "", "CENTER")
    hist.sub:SetPoint("TOP", hist.title, "BOTTOM", 0, -2)
    hist.preview = UI.CardFrame(hist)
    hist.preview:SetScale(1.15)
    hist.preview:SetPoint("TOP", hist, "TOP", 0, -40 / 1.15)
    -- the best collectible and the current personal best, when they're different awards
    hist.showBest = UI.Button(hist, "Best collectible", 120, 20, function() state.preview, state.award = "best", nil; TS:RefreshUI() end)
    hist.showPB = UI.Button(hist, "Personal best", 120, 20, function() state.preview, state.award = "pb", nil; TS:RefreshUI() end)
    hist.showBest:SetPoint("TOPRIGHT", hist, "TOP", -4, -40 - UI.CARD_H * 1.15 - 6)
    hist.showPB:SetPoint("TOPLEFT", hist, "TOP", 4, -40 - UI.CARD_H * 1.15 - 6)
    hist.bestVal = UI.Font(hist, "GameFontHighlight", "", "CENTER")
    hist.bestVal:SetPoint("TOP", hist.showBest, "BOTTOM", 0, -2)
    hist.pbVal = UI.Font(hist, "GameFontHighlight", "", "CENTER")
    hist.pbVal:SetPoint("TOP", hist.showPB, "BOTTOM", 0, -2)
    -- the five rarities: a gem each, and how many
    hist.gems, hist.gemText = {}, {}
    local gy = -40 - UI.CARD_H * 1.15 - 52
    for q = 1, 5 do
        local d = UI.Diamond(hist, 12)
        d:SetPoint("TOP", hist, "TOP", (q - 3) * 56, gy)
        hist.gems[q] = d
        -- hovering a gem: the rarity's name, and whether it's been earned (what it takes stays a surprise)
        local hot = CreateFrame("Frame", nil, hist)
        hot:SetSize(40, 34)
        hot:SetPoint("TOP", d, "TOP", 0, 6)
        hot:EnableMouse(true)
        hot:SetScript("OnEnter", function(self)
            local qq = TS.QUALITY[q]
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText(qq.name, qq.color[1], qq.color[2], qq.color[3])
            if self.n and self.n > 0 then GameTooltip:AddLine("Earned " .. self.n .. (self.n == 1 and " time" or " times"), 1, 1, 1)
            else GameTooltip:AddLine("Undiscovered", 0.6, 0.6, 0.6) end
            GameTooltip:Show()
        end)
        hot:SetScript("OnLeave", function() GameTooltip:Hide() end)
        hist.gemHot = hist.gemHot or {}
        hist.gemHot[q] = hot
        local t = UI.Font(hist, "GameFontHighlightSmall", "", "CENTER")
        t:SetPoint("TOP", d, "BOTTOM", 0, -4)
        hist.gemText[q] = t
    end
    hist.count = UI.Font(hist, "GameFontNormalSmall", "", "CENTER")
    hist.count:SetPoint("TOP", hist, "TOP", 0, gy - 34)
    hist.count:SetWidth(310)
    -- sort the awards
    hist.sorts = {}
    for i, k in ipairs({ { "date", "Date" }, { "rarity", "Rarity" }, { "result", "Result" } }) do
        local b = UI.Button(hist, k[2], 70, 18, function() prefs().sort = k[1]; TS:RefreshUI() end)
        b:SetPoint("TOP", hist, "TOP", (i - 2) * 74, gy - 54)
        hist.sorts[i] = b
        b.key = k[1]
    end
    local rsf = CreateFrame("ScrollFrame", nil, hist, "UIPanelScrollFrameTemplate")
    rsf:SetPoint("TOPLEFT", 10, gy - 78)
    rsf:SetPoint("BOTTOMRIGHT", -28, 30)
    local rows = CreateFrame("Frame", nil, rsf)
    rows:SetSize(290, 10)
    rsf:SetScrollChild(rows)
    hist.rowsFrame, hist.rows = rows, {}
    hist.back = UI.Button(hist, "Back to the collection", 160, 20, function() state.history = nil; prefs().sel = nil; TS:RefreshUI() end)
    hist.back:SetPoint("BOTTOM", 0, 6)
    hist:Hide()
end

-- the order of a family's awards in its history
local function sortCopies(copies, how, name)
    local list = {}
    for i, c in ipairs(copies) do list[i] = c end
    table.sort(list, function(a, b)
        if how == "rarity" and TS:ShownQ(a, name) ~= TS:ShownQ(b, name) then return TS:ShownQ(a, name) > TS:ShownQ(b, name) end
        if how == "result" then
            local va, vb = TS.StatNumber(a) or -1, TS.StatNumber(b) or -1
            if va ~= vb then return va > vb end
        end
        return (a.d or 0) > (b.d or 0)
    end)
    return list
end

local function showHistory(p, g, name, pl)
    local hist = p.hist
    local def = TS.CARDS[g.card.c]
    local info = { class = pl.class, race = pl.race, spec = pl.spec, hideOwner = true }
    hist.title:SetText(TS:CardTitle(def, pl.class))
    local cats = TS.CardCategories(g.card.c)
    hist.sub:SetText(table.concat(cats, " · "))
    -- the best collectible (highest rarity, then result) and the current comparable personal best
    local pbCard, pbV
    for _, c in ipairs(g.copies) do
        local v = TS.StatNumber(c)
        if v and not c.sh and not TS:IsLegacyCard(c, name) and (not pbV or v > pbV) then pbCard, pbV = c, v end
    end
    local differ = pbCard and pbCard ~= g.best
    hist.showBest:SetShown(differ); hist.showPB:SetShown(differ)
    local function val(c) local h = c and TS.StatParts(c); return h and (h:match("^([%d,]+)") or h) or "" end
    hist.bestVal:SetText(differ and (((TS.QUALITY[TS:ShownQ(g.best, name)] or {}).hex or "") .. val(g.best) .. "|r" .. (TS:IsLegacyCard(g.best, name) and "  |cffc8b48cLegacy|r" or "")) or "")
    hist.pbVal:SetText(differ and ("|cffffe680" .. val(pbCard) .. "|r") or "")
    local shown = state.award or ((state.preview == "pb" and differ) and pbCard) or g.card
    UI.SetCard(hist.preview, shown, name, info)
    UI.SetSelected(hist.preview, false)
    -- rarities
    local tiers, nt = {}, 0
    for _, c in ipairs(g.copies) do local sq = TS:ShownQ(c, name); tiers[sq] = (tiers[sq] or 0) + 1 end
    local steps = TS.Thresholds and TS:Thresholds(g.card.c)
    local level = pl.level or (name == TS.me and UnitLevel and UnitLevel("player")) or 60
    local f = (steps and (TS.TEST_THRESHOLDS[g.card.c] or {}).scale) and math.max(0.2, level / 60) or 1
    local ladder = def and def.ladder and TS.LADDERS[def.ladder]
    for q = 1, 5 do
        local qq = TS.QUALITY[q]
        hist.gems[q]:SetVertexColor(qq.color[1], qq.color[2], qq.color[3], tiers[q] and 1 or 0.25)
        local hot = hist.gemHot[q]
        hot.n = tiers[q] or 0
        hot.need = nil -- (rarity steps stay secret: a new level is discovered, not chased)
            or (ladder and #ladder.steps == 5 and ladder.steps[q] and ("Needs " .. ladder.steps[q] .. " " .. ladder.what .. "."))
            or nil
        hist.gemText[q]:SetText(tiers[q] and (qq.hex .. "×" .. tiers[q] .. "|r") or "|cff606060—|r")
        if tiers[q] then nt = nt + 1 end
    end
    hist.count:SetText(g.n .. (g.n == 1 and " award" or " awards") .. " · " .. nt .. " of 5 rarities discovered")
    local how = prefs().sort
    for _, b in ipairs(hist.sorts) do b:SetText((b.key == how and "> " or "") .. (b.key == "date" and "Date" or b.key == "rarity" and "Rarity" or "Result")) end
    -- every award, a row each: rarity, dungeon, date, result, and what made it notable; click one to see that card
    local list = sortCopies(g.copies, how, name)
    for i, c in ipairs(list) do
        local r = hist.rows[i]
        if not r then
            r = CreateFrame("Button", nil, hist.rowsFrame)
            r:SetSize(290, 36)
            r.bg = r:CreateTexture(nil, "BACKGROUND")
            r.bg:SetAllPoints()
            r.gem = UI.Diamond(r, 9)
            r.gem:SetPoint("LEFT", 8, 0)
            r.left = UI.Font(r, "GameFontHighlight", "", "LEFT")
            r.left:SetPoint("TOPLEFT", 22, -4)
            r.left:SetPoint("RIGHT", -100, 0)
            r.left:SetWordWrap(false)
            r.tags = UI.Font(r, "GameFontHighlightSmall", "", "LEFT")
            r.tags:SetPoint("TOPLEFT", r.left, "BOTTOMLEFT", 0, -2)
            r.tags:SetPoint("RIGHT", -100, 0)
            r.tags:SetWordWrap(false)
            -- the result in its own fixed column: labels never run under it
            r.right = UI.Font(r, "GameFontHighlightLarge", "", "RIGHT")
            r.right:SetPoint("RIGHT", -6, 0)
            r.right:SetWidth(90)
            r.right:SetWordWrap(false)
            r:SetScript("OnClick", function(self) state.award = self.card; TS:RefreshUI() end)
            hist.rows[i] = r
        end
        r.card = c
        r:ClearAllPoints()
        r:SetPoint("TOPLEFT", 0, -(i - 1) * 40)
        local qq = TS.QUALITY[TS:ShownQ(c, name)] or TS.QUALITY[1]
        r.gem:SetVertexColor(qq.color[1], qq.color[2], qq.color[3], 1)
        r.left:SetText(c.dn or "?")
        local tags = { "|cffaaaaaa" .. (c.d and date("%b %d", c.d) or "") .. "|r" }
        if c == pbCard then tags[#tags + 1] = "|cffffe680current personal best|r" end
        if TS:IsLegacyCard(c, name) then tags[#tags + 1] = "|cffc8b48cLegacy|r" end
        if c.s then tags[#tags + 1] = "|cffffe680Shiny|r" end
        if c.rec then tags[#tags + 1] = "recorded" end
        if c.mk == "first" then tags[#tags + 1] = "first" end
        r.tags:SetText(table.concat(tags, " · "))
        local h = TS.StatParts(c)
        r.right:SetText(qq.hex .. ((h and h:match("^([%d,]+)")) or h or "") .. "|r")
        if c == shown then r.bg:SetColorTexture(1, 0.82, 0, 0.16) else r.bg:SetColorTexture(1, 1, 1, (i % 2 == 0) and 0.03 or 0) end
        r:Show()
    end
    for i = #list + 1, #hist.rows do hist.rows[i]:Hide() end
    hist.rowsFrame:SetHeight(math.max(10, #list * 40))
end

local function refresh(p)
    p.who:Refresh()
    p.rarity:Refresh()
    p.shiny:Refresh()
    local pr = prefs()
    local name = state.who or TS.me
    local pl = TS:Player(name) or { cards = {} }
    local seen = seenSet(name)
    for i, cat in ipairs(CATS) do
        local b, on = p.catBtns[i], pr.cat == cat
        b:SetText(on and ("|cffffe9a0" .. cat .. "|r") or ("|cffc8c0b0" .. cat .. "|r"))
        b.sel:SetShown(on)
        b:SetSelected(on)
    end
    local cards = {}
    for _, c in ipairs(TS:VisibleCards(pl.cards, name)) do cards[#cards + 1] = c end   -- (0.44.8) a combo's parts hidden
    for _, f in ipairs(p.cardFrames) do f:Hide() end
    -- one card per family: the best one drawn (highest rarity, then the best result, a Shiny one if there is
    -- one with the same), with every award behind it
    local groups, order = {}, {}
    local function better(a, b)
        local qa, qb = TS:ShownQ(a, name), TS:ShownQ(b, name)
        if qa ~= qb then return qa > qb end
        local va, vb = TS.StatNumber(a), TS.StatNumber(b)
        if a.c == b.c and va and vb and va ~= vb then return va > vb end
        if (a.s and true or false) ~= (b.s and true or false) then return a.s and true or false end
        return (a.d or 0) > (b.d or 0)
    end
    for _, c in ipairs(cards) do
        local def = TS.CARDS[c.c]
        local fam = def and (def.ladder or c.c) or c.c
        local g = groups[fam]
        if not g then g = { card = c, n = 0, copies = {}, fam = fam, cats = {} }; groups[fam] = g; order[#order + 1] = g end
        g.n = g.n + 1
        g.copies[#g.copies + 1] = c
        if better(c, g.card) then g.card = c end
        for _, cat in ipairs(TS.CardCategories(c.c)) do g.cats[cat] = true end
    end
    -- (0.41) the card drawn is always one real award: a Shiny look only if that very copy is Shiny
    for _, g in ipairs(order) do
        g.best = g.card
        table.sort(g.copies, function(a, b) return (a.d or 0) > (b.d or 0) end)
    end
    table.sort(order, function(a, b)
        local qa, qb = TS:ShownQ(a.best, name), TS:ShownQ(b.best, name)
        if qa ~= qb then return qa > qb end
        return (a.copies[1].d or 0) > (b.copies[1].d or 0)
    end)
    -- the filters: a family shows when any of its awards fits (a Rare among Epics shows under Rare)
    local shownList = {}
    -- (0.41) the rarity and Shiny filters must both hold for the same award, and the card drawn is the best award
    -- that fits (a Rare among Epics shows under Rare, as that Rare)
    for _, g in ipairs(order) do
        local fits = pr.cat == "All" or g.cats[pr.cat]
        if fits and ((pr.rarity or 0) > 0 or pr.shiny) then
            local pick
            for _, c in ipairs(g.copies) do
                if ((pr.rarity or 0) == 0 or TS:ShownQ(c, name) == pr.rarity) and (not pr.shiny or c.s) then
                    if not pick or better(c, pick) then pick = c end
                end
            end
            fits = pick ~= nil
            g.card = pick or g.best
        else
            g.card = g.best
        end
        if fits then shownList[#shownList + 1] = g end
    end
    local total = 0
    for _, g in ipairs(order) do total = total + g.n end
    p.header:SetText("|cffffd200" .. TS.short(name) .. "'s Collection|r  ·  " .. #order .. (#order == 1 and " family" or " families") .. " · " .. total .. (total == 1 and " award" or " awards")
        .. ((#shownList ~= #order) and ("  ·  showing " .. #shownList) or ""))
    local w = (p.area:GetWidth() or 0) / SCALE
    local perRow = math.max(1, math.floor((w - 40 / SCALE + GAP) / (UI.CARD_W + GAP)))
    if w < 100 then perRow = PER_ROW end
    p.grid:SetWidth(perRow * (UI.CARD_W + GAP))
    -- the chosen family, remembered between visits
    if pr.sel and pr.sel.who == name and not state.history then
        for _, g in ipairs(order) do if g.fam == pr.sel.fam then state.history = g end end
    end
    if state.history then
        local keep
        for _, g in ipairs(order) do if g.fam == state.history.fam then keep = g end end
        state.history = keep
    end
    for i, g in ipairs(shownList) do
        local f = p.cardFrames[i]
        if not f then
            f = UI.CardFrame(p.grid)
            p.cardFrames[i] = f
        end
        local row, col = math.floor((i - 1) / perRow), (i - 1) % perRow
        f:ClearAllPoints()
        f:SetPoint("TOPLEFT", col * (UI.CARD_W + GAP) + 4, -row * (UI.CARD_H + GAP) - 4)
        UI.SetCard(f, g.card, name, { class = pl.class, race = pl.race, spec = pl.spec, hideOwner = true, new = not seen[g.fam] }, g.n, g.copies)
        UI.SetSelected(f, state.history and state.history.fam == g.fam)
        f.onClick = function()
            seen[g.fam] = true
            state.history, state.award, state.preview = g, nil, nil
            pr.sel = { who = name, fam = g.fam }
            TS:RefreshUI()
        end
        f.onEnter = function(self)
            if not seen[g.fam] then seen[g.fam] = true; if self.newTag then self.newTag:SetText("") end end
            UI.CardTooltip(self)
        end
    end
    p.grid:SetHeight(math.max(10, math.ceil(#shownList / perRow) * (UI.CARD_H + GAP) + 8))
    p.empty:SetText(#cards == 0 and "No cards yet. Earn them in dungeons: deaths, heals, lucky rolls, big pulls..." or (#shownList == 0 and "No cards fit these filters." or ""))

    if state.history then
        p.summary:Hide()
        p.hist:Show()
        showHistory(p, state.history, name, pl)
        return
    end
    p.hist:Hide()
    p.summary:Show()
    local s = TS:CollectionStats(cards, name)
    local secretTotal, totalDefs = 0, 0
    for _, def in pairs(TS.CARDS) do
        if TS.CardObtainable(def) then totalDefs = totalDefs + 1; if def.secret then secretTotal = secretTotal + 1 end end
    end
    local lines = {
        "|cffffd200" .. TS.short(name) .. "|r",
        "",
        "Card families: " .. #order .. "  ·  awards: " .. s.total,
        "Different cards: " .. s.unique .. " of " .. totalDefs,
        "Shiny: " .. s.shiny,
        "Secret cards found: " .. s.secret .. " of " .. secretTotal,
        "Places: " .. s.places,
        s.dormant > 0 and ("Older cards no longer earnable here: " .. s.dormant .. "\n") or "",
        "|cffffd200Titles to earn|r",
    }
    for _, t in ipairs(TITLES) do
        lines[#lines + 1] = (t.test(s) and ("|cff40ff40" .. t.name .. "|r") or ("|cff808080" .. t.name .. ": " .. t.prog(s) .. "|r"))
    end
    if name ~= TS.me and not TS.db.my[name] then
        lines[#lines + 1] = ""
        lines[#lines + 1] = TS:ReputationText(name)
    end
    lines[#lines + 1] = ""
    lines[#lines + 1] = "|cff808080Click a card for its history.|r"
    p.summary:SetText(table.concat(lines, "\n"))
end

TS:RegisterTab({ key = "cards", title = "Cards", order = 2, build = build, refresh = refresh })
