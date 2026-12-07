-- TavernScribe: "Tales" tab - every recorded adventure, and the story of each
local ADDON, TS = ...
local UI = TS.UI

local state = { filter = "all", selected = nil }
local FILTERS = {
    { text = "All tales", value = "all" },
    { text = "Guild tales", value = "guild" },
    { text = "My own tales", value = "personal" },
}

local function sortedRuns()
    local list = {}
    for id, run in pairs(TS.db.runs) do
        if state.filter == "all" or run.kind == state.filter then list[#list + 1] = run end
    end
    table.sort(list, function(a, b) return (a.stop or 0) > (b.stop or 0) end)
    return list
end

function TS:TaleText(run)
    local s = self:Story(run)
    local out = { s.title, s.subtitle, "" }
    for _, p in ipairs(s.paras) do
        -- a stage direction, set apart from the telling
        if p:find("^~ ") then p = "*" .. p:sub(3) .. "*" end
        out[#out + 1] = p; out[#out + 1] = ""
    end
    for _, c in ipairs(run.cards or {}) do
        local def = TS.CARDS[c.c]
        local m = run.members[c.who]
        if def then
            out[#out + 1] = string.format("[%s%s] %s: %s (%s)", TS.QUALITY[c.q].name, c.s and ", Shiny" or "",
                TS:CardTitle(def, m and m.class), c.who == "group" and "the whole company" or TS.short(c.who), c.st or def.label)
        end
    end
    return TS.Unmark((table.concat(out, "\n"):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("|H.-|h(.-)|h", "%1")))
end

------------------------------------------------------------------------
-- Writing the tale on the page
------------------------------------------------------------------------
local function hex(c, dim)
    dim = dim or 1
    return string.format("|cff%02x%02x%02x", math.floor(math.min(1, c[1] * dim) * 255), math.floor(math.min(1, c[2] * dim) * 255),
        math.floor(math.min(1, c[3] * dim) * 255))
end
local function esc(s) return (s:gsub("(%W)", "%%%1")) end
local function swapWord(text, word, colored)
    local e = esc(word)
    if word:find("^%a") and word:find("%a$") then
        return (text:gsub("%f[%w]" .. e .. "%f[%W]", colored))
    end
    return (text:gsub(e, colored))
end

-- An older tale (no marked names): a name is colored where it stands alone, not where it is part of a longer
-- proper name ("Iron" in "Dark Iron" or "Iron Gate"): the word right before or after it is capitalized and isn't
-- itself someone in the company.
-- (a capitalized word that only starts a sentence doesn't count: "Then Iron struck")
local COMMON = {}
for w in ("The Then And But When As So Yet With Only Even Still Once Here There It Of In On At To For From By Now " ..
    "After Before While Where Every Each No Not One Two Three Four Five A An His Her Their Its Our Your I We They He She"):gmatch("%a+") do COMMON[w] = true end
local function proper(w, members)
    return w ~= nil and w:find("^%u") ~= nil and not COMMON[w] and not members[w]
end
local function swapLoose(text, word, colored, members)
    local e = esc(word)
    local out, pos = {}, 1
    while true do
        local a, b = text:find("%f[%w]" .. e .. "%f[%W]", pos)
        if not a then break end
        local prev = text:sub(1, a - 1):match("(%a+)%s+$")
        local nextw = text:sub(b + 1):match("^%s+(%a+)")
        out[#out + 1] = text:sub(pos, a - 1)
        if proper(prev, members) or proper(nextw, members) then
            out[#out + 1] = text:sub(a, b)
        else
            out[#out + 1] = colored
        end
        pos = b + 1
    end
    out[#out + 1] = text:sub(pos)
    return table.concat(out)
end
TS.SwapLooseName = swapLoose

-- names in (deepened) class colors, bosses in red ink
function TS:ColorTale(text, run, pc)
    local marked = text:find("\1", 1, true) ~= nil
    if not TS.db.settings.colorNames then return TS.Unmark(text) end
    for _, b in ipairs(run.bosses or {}) do
        if b.name and b.name ~= "" then text = swapWord(text, b.name, hex(pc.boss) .. b.name .. "|r") end
    end
    local names = TS.StoryNames(run.members)
    local classOf, list, shownSet = {}, {}, {}
    for name, m in pairs(run.members or {}) do
        local shown = names[name] or TS.first(name)
        if shown and shown ~= "" and m.class then
            classOf[shown] = m.class
            list[#list + 1] = { shown, m.class }
            for w in shown:gmatch("%a+") do shownSet[w] = true end
        end
    end
    if marked then
        -- the narrator marked each name as it wrote it: color exactly those
        return (text:gsub("\1(.-)\2", function(n)
            local c = classOf[n]
            return c and (hex(UI.NameColor(c, pc)) .. n .. "|r") or n
        end))
    end
    -- longer names first, so "Ana Stone" is coloured whole before any shorter name could touch it
    table.sort(list, function(a, b) return #a[1] > #b[1] end)
    local done = {}
    for _, e in ipairs(list) do
        if not done[e[1]] then
            done[e[1]] = true
            local colored = hex(UI.NameColor(e[2], pc)) .. e[1] .. "|r"
            if e[1]:find(" ") then text = swapWord(text, e[1], colored)
            else text = swapLoose(text, e[1], colored, shownSet) end
        end
    end
    return text
end

local function paperTexture(tex)
    if C_Texture and C_Texture.GetAtlasInfo and tex.SetAtlas then
        for _, atlas in ipairs({ "QuestBG-Parchment", "Quest-Parchment" }) do
            local ok, info = pcall(C_Texture.GetAtlasInfo, atlas)
            if ok and info then tex:SetAtlas(atlas); tex:SetVertexColor(1, 1, 1); return true end
        end
    end
    for _, path in ipairs({ "Interface\\QuestFrame\\QuestBG", "Interface\\Stationery\\StationeryTest1" }) do
        local ok, res = pcall(tex.SetTexture, tex, path)
        if ok and res ~= false and res ~= nil then tex:SetVertexColor(1, 0.97, 0.9); return true end
    end
    tex:SetColorTexture(0.86, 0.78, 0.60, 1) -- plain parchment color if the art isn't there
    return false
end

local function styleShade(t, pc)
    if not pc.book then t:Hide(); return end
    t:SetColorTexture(0.25, 0.15, 0.05, 1)
    local a1, a2 = 0.35, 0
    if t.SetGradient and CreateColor then
        local from, to = CreateColor(0.25, 0.15, 0.05, a1), CreateColor(0.25, 0.15, 0.05, a2)
        local s = t.side
        local ok = pcall(function()
            if s == "TOP" then t:SetGradient("VERTICAL", to, from)
            elseif s == "BOTTOM" then t:SetGradient("VERTICAL", from, to)
            elseif s == "LEFT" then t:SetGradient("HORIZONTAL", from, to)
            else t:SetGradient("HORIZONTAL", to, from) end
        end)
        if not ok then t:SetAlpha(0.15) end
    else
        t:SetAlpha(0.15)
    end
    t:Show()
end

function TS:DrawTale(p, run, s)
    local pc = UI.PageColors()
    local th = UI.Theme()
    -- the page itself
    if pc.book then
        paperTexture(p.page.paper)
        if p.page.SetBackdropBorderColor then p.page:SetBackdropBorderColor(0.45, 0.32, 0.16, 1) end
    else
        local c = th.insetBg or th.bg or { 0.05, 0.04, 0.03, 0.9 }
        p.page.paper:SetColorTexture(c[1], c[2], c[3], 0.6)
        local b = th.border or { 0.55, 0.42, 0.22 }
        if p.page.SetBackdropBorderColor then p.page:SetBackdropBorderColor(b[1], b[2], b[3], 1) end
    end
    for _, t in ipairs(p.page.shade) do styleShade(t, pc) end
    p.page.wash:SetShown(pc.book)
    -- ink on paper has no drop shadow (it blurs the letters); window text keeps its shadow
    local function ink(fs)
        if fs.SetShadowOffset then
            if pc.book then fs:SetShadowOffset(0, 0) else fs:SetShadowOffset(1, -1); fs:SetShadowColor(0, 0, 0, 1) end
        end
    end
    ink(p.title); ink(p.subtitle); ink(p.cap)
    p.title:SetTextColor(pc.title[1], pc.title[2], pc.title[3])
    p.subtitle:SetTextColor(pc.sub[1], pc.sub[2], pc.sub[3])
    p.title:SetText(s.title)
    p.subtitle:SetText(s.subtitle .. (run.kind == "guild" and " · guild tale" or " · your tale"))
    p.headRule:SetColor(pc.rule)

    local width = (p.sf.GetWidth and p.sf:GetWidth() or 0)
    if not width or width < 100 then width = 500 end
    p.bodyFrame:SetWidth(width)
    for _, fs in ipairs(p.paraFS) do fs:Hide() end
    for _, r in ipairs(p.rules) do r:Hide() end

    -- the big first letter (only when the tale starts with a plain letter)
    local paras = {}
    for i, para in ipairs(s.paras) do paras[i] = para end
    local capLetter = paras[1] and paras[1]:match("^(%a)") -- (not when it opens with a name: that keeps its color)
    local capW, capRise = 0, 0
    if capLetter then
        p.cap:SetText(capLetter)
        p.cap:SetTextColor(pc.cap[1], pc.cap[2], pc.cap[3])
        p.cap:Show()
        capW = (p.cap:GetStringWidth() or 0) + 1
        local capH = p.cap:GetStringHeight() or 0
        p.measure:SetText("Ay")
        local lineH = p.measure:GetStringHeight() or 0
        capRise = math.max(0, capH - lineH - 2)
        p.measure:SetText("          ")
        local spaceW = (p.measure:GetStringWidth() or 0) / 10
        if spaceW > 0 and capW > 0 then
            paras[1] = string.rep(" ", math.max(1, math.floor(capW / spaceW + 0.5))) .. paras[1]:sub(2)
        else
            capLetter = nil
        end
    end
    if not capLetter then p.cap:SetText(""); p.cap:Hide(); capRise = 0 end

    local y = capRise
    for i, para in ipairs(paras) do
        local fs = p.paraFS[i]
        if not fs then
            fs = p.bodyFrame:CreateFontString(nil, "OVERLAY", UI.STORY_FONT.body)
            fs:SetJustifyH("LEFT")
            fs:SetWordWrap(true)
            if fs.SetSpacing then fs:SetSpacing(3) end
            p.paraFS[i] = fs
        end
        -- a narrator's stage direction ("~ Gryshka wiped down the bar..."): italic, centered, set apart
        local stage = para:find("^~ ") ~= nil
        fs:SetFontObject(stage and UI.STORY_FONT.italic or UI.STORY_FONT.body)
        fs:SetTextColor(pc.ink[1], pc.ink[2], pc.ink[3])
        ink(fs)
        if stage then fs:SetTextColor(pc.sub[1], pc.sub[2], pc.sub[3]) end
        fs:SetJustifyH(stage and "CENTER" or "LEFT")
        fs:ClearAllPoints()
        fs:SetPoint("TOPLEFT", 0, -y)
        fs:SetWidth(width)
        fs:SetText(self:ColorTale(stage and para:sub(3) or para, run, pc))
        fs:Show()
        y = y + (fs:GetStringHeight() or 40)
        if i < #paras then
            local r = p.rules[i]
            if not r then r = UI.Ornament(p.bodyFrame); p.rules[i] = r end
            r:ClearAllPoints()
            r:SetPoint("TOP", p.bodyFrame, "TOPLEFT", width / 2, -(y + 9))
            r:SetColor(pc.rule)
            r:Show()
            y = y + 20
        end
    end
    p.bodyFrame:SetHeight(math.max(10, y + 10))
end

local function build(p)
    p.filter = UI.Dropdown(p, 160, function() return FILTERS end, function() return state.filter end, function(v)
        state.filter = v; TS:RefreshUI()
    end, "All tales")
    p.filter:SetPoint("TOPLEFT", 4, -2)
    p.listBtn = UI.Button(p, "Hide list", 90, 22, function()
        TS.db.settings.talesListHidden = not TS.db.settings.talesListHidden
        TS:RefreshUI()
    end)
    p.listBtn:SetPoint("LEFT", p.filter, "RIGHT", 8, 0)

    local left = UI.Panel(p)
    left:SetPoint("TOPLEFT", 0, -30)
    left:SetPoint("BOTTOMLEFT", 0, 0)
    left:SetWidth(290)
    -- (0.44.5) the list is an accordion: clicking a tale opens it and drops its company down under the row (each
    -- with "Cards"); clicking the open tale again folds the company away. Member lines are rows of their own
    -- (22 high), so the tale rows, the highlight and the scrolling stay as they were.
    p.list = UI.List(left, 40, function(row, d)
        if not row.tsMember then
            row.tsMember = UI.Font(row, "GameFontHighlightSmall", "", "LEFT")
            row.tsMember:SetPoint("LEFT", 40, 0); row.tsMember:SetPoint("RIGHT", -58, 0); row.tsMember:SetWordWrap(false)
            row.tsCards = UI.Button(row, "Cards", 46, 18, function(self) if self.who then TS:ShowCards(self.who) end end)
            row.tsCards:SetPoint("RIGHT", -6, 0)
            row.tsArrow = row:CreateTexture(nil, "OVERLAY")
            row.tsArrow:SetSize(12, 12); row.tsArrow:SetPoint("BOTTOMRIGHT", -6, 5)
        end
        local member = d.member ~= nil
        row.tsMember:SetShown(member); row.tsCards:SetShown(member); row.tsArrow:SetShown(not member)
        row.icon:SetShown(not member); row.text:SetShown(not member); row.sub:SetShown(not member)
        if member then
            local info = d.run.members and d.run.members[d.member]
            local cls = type(info) == "table" and info.class or nil
            row.tsMember:SetText((cls and TS.ClassColor(cls) or "|cffe6dcc8") .. TS.short(d.member) .. "|r"
                .. (d.member == TS.me and "  |cff808080(you)|r" or ""))
            row.tsCards.who = d.member
            row.onEnter = function(self)
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT"); GameTooltip:SetText(TS.short(d.member))
                GameTooltip:AddLine("Click for their adventure profile. Cards shows their card file.", 1, 1, 1, true); GameTooltip:Show()
            end
            return
        end
        local run = d
        local s = TS:Story(run)
        row.icon:SetTexture(run.kind == "guild" and "Interface\\Icons\\INV_Misc_Book_09" or "Interface\\Icons\\INV_Misc_Book_07")
        row.text:SetText("|cffffd200" .. s.title .. "|r")
        row.sub:SetText(string.format("%s · %s", run.dungeon or "?", date("%b %d", run.stop or run.start or 0)))
        if TS:NeedsMyVote(run) then row.right:SetText(TS:IsVotePending(run) and "|cffff9933Vote pending|r" or "|cffff9933vote|r") end
        row.tsArrow:SetTexture(state.expanded == run.id and "Interface\\Buttons\\UI-MinusButton-Up" or "Interface\\Buttons\\UI-PlusButton-Up")
    end, function(d)
        if d.member then TS:ShowAdventurer(d.member); return end
        TS:TaleRowClicked(d.id)
    end, function(d) return d.member and 22 or 40 end)
    p.list:SetPoint("TOPLEFT", 4, -4)
    p.list:SetPoint("BOTTOMRIGHT", -4, 4)

    local right = UI.Panel(p)
    right:SetPoint("TOPLEFT", left, "TOPRIGHT", 8, 0)
    right:SetPoint("BOTTOMRIGHT", 0, 0)
    p.left = left
    p.right = right

    -- the page: parchment (or the window's colors), with the tale written on it
    local page = CreateFrame("Frame", nil, right, BackdropTemplateMixin and "BackdropTemplate" or nil)
    page:SetPoint("TOPLEFT", 8, -8)
    page:SetPoint("BOTTOMRIGHT", -8, 40 + math.floor(UI.CARD_H * 0.85) + 8)
    if page.SetBackdrop then
        page:SetBackdrop({ edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 12,
            insets = { left = 3, right = 3, top = 3, bottom = 3 } })
    end
    page.paper = page:CreateTexture(nil, "BACKGROUND", nil, 1)
    page.paper:SetPoint("TOPLEFT", 3, -3)
    page.paper:SetPoint("BOTTOMRIGHT", -3, 3)
    page.wash = page:CreateTexture(nil, "BACKGROUND", nil, 3)
    page.wash:SetPoint("TOPLEFT", 3, -3)
    page.wash:SetPoint("BOTTOMRIGHT", -3, 3)
    page.wash:SetColorTexture(1, 0.96, 0.86, 0.38)
    page.shade = {}
    for i, side in ipairs({ "TOP", "BOTTOM", "LEFT", "RIGHT" }) do
        local t = page:CreateTexture(nil, "BACKGROUND", nil, 2)
        if side == "TOP" or side == "BOTTOM" then
            t:SetPoint(side .. "LEFT", 3, side == "TOP" and -3 or 3); t:SetPoint(side .. "RIGHT", -3, side == "TOP" and -3 or 3); t:SetHeight(18)
        else
            t:SetPoint("TOP" .. side, side == "LEFT" and 3 or -3, -3); t:SetPoint("BOTTOM" .. side, side == "LEFT" and 3 or -3, 3); t:SetWidth(18)
        end
        t.side = side
        page.shade[i] = t
    end
    p.page = page

    p.title = page:CreateFontString(nil, "OVERLAY", UI.STORY_FONT.title)
    p.title:SetPoint("TOPLEFT", 22, -16)
    p.title:SetPoint("RIGHT", -22, 0)
    p.title:SetJustifyH("CENTER")
    p.subtitle = page:CreateFontString(nil, "OVERLAY", UI.STORY_FONT.sub)
    p.subtitle:SetPoint("TOPLEFT", p.title, "BOTTOMLEFT", 0, -4)
    p.subtitle:SetPoint("RIGHT", p.title, "RIGHT", 0, 0)
    p.subtitle:SetJustifyH("CENTER")
    p.headRule = UI.Ornament(page)
    p.headRule:SetPoint("TOP", p.subtitle, "BOTTOM", 0, -8)

    local sf = CreateFrame("ScrollFrame", nil, page, "UIPanelScrollFrameTemplate")
    sf:SetPoint("TOP", p.headRule, "BOTTOM", 0, -8)
    sf:SetPoint("LEFT", page, "LEFT", 22, 0)
    sf:SetPoint("BOTTOMRIGHT", -30, 12)
    p.sf = sf
    local body = CreateFrame("Frame", nil, sf)
    body:SetSize(500, 10)
    sf:SetScrollChild(body)
    p.bodyFrame = body
    p.paraFS, p.rules = {}, {}
    p.cap = body:CreateFontString(nil, "OVERLAY", UI.STORY_FONT.cap)
    p.cap:SetPoint("TOPLEFT", 0, 0)
    p.measure = body:CreateFontString(nil, "OVERLAY", UI.STORY_FONT.body)
    p.measure:Hide()
    p.body = p.measure -- (kept for older code paths)

    -- the tale's cards: a compact strip (click one to see it full size)
    -- (every member can earn cards now, so the strip pages with arrows when they don't all fit)
    p.cards = {}
    for i = 1, 20 do
        local c = UI.CardFrame(right)
        c.onClick = function(self) UI.ShowBigCard(self.cardData, self.holderName, self.holderInfo) end
        c:Hide()
        p.cards[i] = c
    end
    p.cardPage = 1
    p.cardPrev = UI.Button(right, "<", 22, 40, function() p.cardPage = math.max(1, p.cardPage - 1); TS:RefreshUI() end)
    p.cardNext = UI.Button(right, ">", 22, 40, function() p.cardPage = p.cardPage + 1; TS:RefreshUI() end)
    p.cardPrev:Hide(); p.cardNext:Hide()
    p.cardCount = UI.Font(right, "GameFontDisableSmall", "", "RIGHT")
    p.votes = UI.Font(right, "GameFontDisableSmall", "", "LEFT")
    p.votes:SetPoint("BOTTOMLEFT", 16, 14)
    p.votes:SetPoint("RIGHT", -240, 0)
    p.votes:SetWordWrap(false)
    -- The Company's Judgment: how many I've reviewed, and the way in (Cast Your Votes, Continue Voting, Review Votes)
    p.voteBtn = UI.Button(right, "Cast Your Votes", 130, 22, function()
        local run = state.selected and TS.db.runs[state.selected]
        if run then TS:ShowVotePopup(run) end
    end)
    p.voteBtn:SetPoint("TOPLEFT", 12, -8)
    p.voteBar = UI.Font(right, "GameFontNormalSmall", "", "LEFT")
    p.voteBar:SetPoint("TOPLEFT", p.voteBtn, "BOTTOMLEFT", 2, -4)
    p.copyBtn = UI.Button(right, "Copy tale", 100, 22, function()
        local run = state.selected and TS.db.runs[state.selected]
        if run then TS:ShowCopyBox("A tale from " .. (run.dungeon or "?"), TS:TaleText(run)) end
    end)
    p.copyBtn:SetPoint("BOTTOMRIGHT", -14, 10)
    -- the tellings of the run: the First Telling (kept forever), the Company's Account (with the guild's votes),
    -- and any others asked for with Another Telling. Flip between them; the one shown is the one the run opens to.
    local function cur() return state.selected and TS.db.runs[state.selected] end
    p.retell = UI.Button(right, "Another Telling", 120, 22, function() local run = cur(); if run then TS:ShowAnotherTelling(run) end end)
    p.retell:SetPoint("TOPRIGHT", -12, -8)
    -- (0.44.5) the Company moved into the list on the left (click a tale to see who was in it); the floating
    -- Company panel that covered the tale's text is gone.
    -- Top right is two rows: [tabs] [Another Telling], and under them the line saying what is being read,
    -- then [Discard] [Favorite] at the right end. Nothing shares a spot.
    -- (0.39) the tellings as tabs, the one being read marked, with a line saying what it is
    p.tabOther = UI.TabButton(right, "Other Tellings", 128, 22, function()
        local run = cur(); if not run then return end
        local key, list = TS:ShownTellingKey(run), TS:TellingList(run)
        local alts = {}
        for _, e in ipairs(list) do if type(e.key) == "number" then alts[#alts + 1] = e.key end end
        if #alts == 0 then return end
        local nxt = alts[1]
        if type(key) == "number" then for i, k in ipairs(alts) do if k == key then nxt = alts[i % #alts + 1] end end end
        TS:ShowTelling(run, nxt, true)
    end)
    p.tabOther:SetPoint("RIGHT", p.retell, "LEFT", -10, 0)
    p.tabCompany = UI.TabButton(right, "Company's Account", 140, 22, function() local run = cur(); if run then TS:ShowTelling(run, "company", true) end end)
    p.tabCompany:SetPoint("RIGHT", p.tabOther, "LEFT", -4, 0)
    p.tabFirst = UI.TabButton(right, "First Telling", 110, 22, function() local run = cur(); if run then TS:ShowTelling(run, "first", true) end end)
    p.tabFirst:SetPoint("RIGHT", p.tabCompany, "LEFT", -4, 0)
    p.tellText = UI.Font(right, "GameFontNormalSmall", "", "RIGHT")
    p.tellText:SetWordWrap(false)
    -- (kept for keyboard-free stepping between other tellings)
    p.tellNext = UI.Button(right, ">", 22, 22, function() local run = cur(); if run then TS:StepTelling(run, 1) end end)
    p.tellNext:SetPoint("RIGHT", p.tabFirst, "LEFT", -8, 0)
    p.tellPrev = UI.Button(right, "<", 22, 22, function() local run = cur(); if run then TS:StepTelling(run, -1) end end)
    p.tellPrev:SetPoint("RIGHT", p.tellNext, "LEFT", -2, 0)
    -- Worth Remembering (a favorite), and Discard the Parchment (other tellings only)
    p.fav = UI.Button(right, "Favorite", 84, 20, function()
        local run = cur(); if not run then return end
        local key = TS:ShownTellingKey(run)
        if key ~= "preview" then TS:ToggleFavoriteTelling(run, key) end
    end)
    p.fav:SetPoint("TOPRIGHT", p.retell, "BOTTOMRIGHT", 0, -6)
    p.fav:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_BOTTOMLEFT"); GameTooltip:SetText("Worth Remembering")
        GameTooltip:AddLine("Mark this telling as a favorite.", 1, 1, 1, true); GameTooltip:Show()
    end)
    p.fav:SetScript("OnLeave", function() GameTooltip:Hide() end)
    p.discard = UI.Button(right, "Discard", 70, 20, function(self)
        local run = cur(); if not run then return end
        local key = TS:ShownTellingKey(run)
        if type(key) ~= "number" then return end
        -- two clicks, so a parchment isn't lost by accident
        if not self.armed then self.armed = true; self:SetText("Sure?"); C_Timer.After(3, function() self.armed = nil; self:SetText("Discard") end); return end
        self.armed = nil; self:SetText("Discard")
        TS:DiscardTelling(run, key)
    end)
    p.discard:SetPoint("RIGHT", p.fav, "LEFT", -4, 0)
    p.discard:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_BOTTOMLEFT"); GameTooltip:SetText("Discard the Parchment")
        GameTooltip:AddLine("Throw away this telling. The First Telling and the Company's Account can't be discarded.", 1, 1, 1, true); GameTooltip:Show()
    end)
    p.discard:SetScript("OnLeave", function() GameTooltip:Hide() end)
    p.retell:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_BOTTOMLEFT")
        GameTooltip:SetText("Another Telling")
        GameTooltip:AddLine("Tell this run again: another narrator, about someone else, through a card or a vote, in another form. The First Telling is kept; flip between tellings with the arrows.", 1, 1, 1, true)
        GameTooltip:Show()
    end)
    p.retell:SetScript("OnLeave", function() GameTooltip:Hide() end)
end

-- the Company of a tale: names sorted, me first
function TS:CompanyNames(run)
    local names = {}
    for n in pairs(run and run.members or {}) do names[#names + 1] = n end
    table.sort(names, function(a, b)
        if (a == TS.me) ~= (b == TS.me) then return a == TS.me end
        return a < b
    end)
    return names
end

-- (0.44.5) a click on a tale in the list: another tale opens with its company shown; the open tale folds or
-- unfolds its company
function TS:TaleRowClicked(id)
    if state.selected == id then
        state.expanded = (state.expanded ~= id) and id or nil
    else
        state.selected, state.expanded = id, id
    end
    TS:RefreshUI()
end

-- the list's rows: the tales, and under the open one a row for each of its company
function TS:TaleListRows(runs)
    local out = {}
    for _, r in ipairs(runs) do
        r.key = r.id
        out[#out + 1] = r
        if state.expanded == r.id then
            for _, n in ipairs(self:CompanyNames(r)) do
                out[#out + 1] = { member = n, run = r, key = r.id .. "#" .. n }
            end
        end
    end
    return out
end
function TS:TaleListState() return state end

local function refresh(p)
    p.filter:Refresh()
    local hidden = TS.db.settings.talesListHidden
    p.left:SetShown(not hidden)
    p.right:ClearAllPoints()
    if hidden then p.right:SetPoint("TOPLEFT", p, "TOPLEFT", 0, -30) else p.right:SetPoint("TOPLEFT", p.left, "TOPRIGHT", 8, 0) end
    p.right:SetPoint("BOTTOMRIGHT", 0, 0)
    p.listBtn:SetText(hidden and "Show list" or "Hide list")
    -- the card strip grows with the window: 85% in a small window, up to 115% in a tall one
    local hgt = p:GetHeight() or 0
    local scale = 0.85
    if hgt > 0 then scale = math.max(0.85, math.min(1.15, 0.85 + (hgt - 478) / (760 - 478) * 0.30)) end
    if p.cardScale ~= scale then
        p.cardScale = scale
        for _, c in ipairs(p.cards) do c:SetScale(scale) end
        p.page:SetPoint("BOTTOMRIGHT", -8, 40 + math.floor(UI.CARD_H * scale) + 8)
    end
    local runs = sortedRuns()
    if not state.selected or not TS.db.runs[state.selected] then state.selected = runs[1] and runs[1].id end
    if state.expanded and not TS.db.runs[state.expanded] then state.expanded = nil end
    p.list:SetData(TS:TaleListRows(runs), "No tales yet. Run a dungeon, and the scribe will write it down.")
    p.list:Select(state.selected)
    local run = state.selected and TS.db.runs[state.selected]
    for _, c in ipairs(p.cards) do c:Hide() end
    p.voteBtn:Hide()
    p.copyBtn:SetShown(run ~= nil)
    p.retell:SetShown(run ~= nil)
    p.fav:Hide(); p.discard:Hide(); p.tellPrev:Hide(); p.tellNext:Hide(); p.tellText:SetText("")
    p.tabFirst:Hide(); p.tabCompany:Hide(); p.tabOther:Hide()
    if run then
        TS:Story(run) -- makes sure the First Telling and the Company's Account exist
        local list = TS:TellingList(run)
        local key = TS:ShownTellingKey(run)
        local label, idx, nAlt = nil, 1, 0
        for i, e in ipairs(list) do
            if type(e.key) == "number" then nAlt = nAlt + 1 end
            if e.key == key then label, idx = e.label, i end
        end
        local hasCompany = false
        for _, e in ipairs(list) do if e.key == "company" then hasCompany = true end end
        -- what the tale being read is, in a line under the tabs
        local DESC = { first = "The First Telling: the original account, preserved as first written.",
            company = "The Company's Account: told again with the guild's votes" }
        if run.canon then
            -- (0.41) one tale; the version before the company's judgment is kept in its history
            DESC.first = hasCompany and "Before the company's judgment: the tale as first written, kept in its history." or "The tale of this expedition."
            DESC.company = "The tale, with the company's judgment woven in"
        end
        if key == "first" then label = DESC.first
        elseif key == "company" then
            local T = run.tellings
            label = DESC.company .. ((T and T.company and not T.company.kept) and " (votes still coming in)." or ".")
        end
        if key == "preview" then label = "|cffffd200A new telling (not kept yet): Commit to Parchment keeps it.|r" end
        if type(key) == "number" then label = "Another Telling, " .. key .. " of " .. nAlt .. "." end
        local shown = key ~= "preview" and list[idx] and list[idx].tale
        if shown and shown.fav then label = label .. " |cffffd200*|r" end
        p.tellText:SetText(label or "")
        p.tabFirst:Show(); p.tabCompany:Show(); p.tabOther:Show()
        if run.canon then
            p.tabFirst:SetText(hasCompany and "Before Judgment" or "The Tale")
            p.tabCompany:SetText("The Tale")
            p.tabCompany:SetShown(hasCompany)
        else
            p.tabFirst:SetText("First Telling"); p.tabCompany:SetText("Company's Account")
        end
        -- (0.44.5) a hidden tab leaves no gap: the first tab sits next to whichever tab is shown
        p.tabFirst:ClearAllPoints()
        p.tabFirst:SetPoint("RIGHT", p.tabCompany:IsShown() and p.tabCompany or p.tabOther, "LEFT", -4, 0)
        p.tabFirst:SetSelected(key == "first")
        p.tabCompany:SetSelected(key == "company")
        p.tabOther:SetSelected(type(key) == "number")
        p.tabCompany:SetAlpha(hasCompany and 1 or 0.35); p.tabCompany:SetEnabled(hasCompany)
        p.tabOther:SetText(nAlt > 0 and ("Other Tellings (" .. nAlt .. ")") or "Other Tellings")
        p.tabOther:SetAlpha(nAlt > 0 and 1 or 0.35); p.tabOther:SetEnabled(nAlt > 0)
        local many = type(key) == "number" and nAlt > 1
        p.tellPrev:SetShown(many); p.tellNext:SetShown(many)
        p.fav:SetShown(key ~= "preview")
        p.fav:SetText((shown and shown.fav) and "Favorited" or "Favorite")
        p.discard:SetShown(type(key) == "number")
        -- (0.44.5) the line saying what is being read sits on the second row, left of Discard / Favorite
        p.tellText:ClearAllPoints()
        local anchor = p.discard:IsShown() and p.discard or (p.fav:IsShown() and p.fav or p.retell)
        if anchor == p.retell then p.tellText:SetPoint("TOPRIGHT", p.retell, "BOTTOMRIGHT", 0, -10)
        else p.tellText:SetPoint("RIGHT", anchor, "LEFT", -8, 0) end
        p.tellText:SetPoint("LEFT", p.tabFirst, "LEFT", 0, 0)
    end
    if not run then
        p.title:SetText(""); p.subtitle:SetText(""); p.votes:SetText(""); p.cap:SetText("")
        for _, fs in ipairs(p.paraFS) do fs:Hide() end
        for _, r in ipairs(p.rules) do r:Hide() end
        return
    end
    local s = TS:Story(run)
    TS:DrawTale(p, run, s)
    if p.cardRun ~= run.id then p.cardRun, p.cardPage = run.id, 1 end
    local list = run.cards or {}
    local step = UI.CARD_W * scale + 8
    local width = (p.right:GetWidth() or 600) - 28
    local perPage = math.max(1, math.floor(width / step))
    local paged = #list > perPage
    if paged then perPage = math.max(1, math.floor((width - 56) / step)) end
    local pages = math.max(1, math.ceil(#list / perPage))
    p.cardPage = math.min(p.cardPage, pages)
    local first = (p.cardPage - 1) * perPage
    local x0 = paged and 40 or 14
    for slot = 1, perPage do
        local c, frame = list[first + slot], p.cards[slot]
        if c and frame then
            local info = run.members[c.who] or {}
            if c.who ~= "group" then
                local pl = TS:Player(c.who)
                info = { class = info.class or (pl and pl.class), race = info.race or (pl and pl.race), spec = info.spec }
            end
            frame:ClearAllPoints()
            frame:SetPoint("BOTTOMLEFT", p.right, "BOTTOMLEFT", (x0 + (slot - 1) * step) / scale, 40 / scale)
            -- (0.39) the card knows its run, so its back can show the run's own evidence
            c.r = c.r or run.id
            UI.SetCard(frame, c, c.who, info)
            frame.holderName, frame.holderInfo = c.who, info
        end
    end
    p.cardPrev:SetShown(paged); p.cardNext:SetShown(paged)
    if paged then
        local midY = 40 + UI.CARD_H * scale / 2 - 20
        p.cardPrev:ClearAllPoints(); p.cardPrev:SetPoint("BOTTOMLEFT", p.right, "BOTTOMLEFT", 12, midY)
        p.cardNext:ClearAllPoints(); p.cardNext:SetPoint("BOTTOMLEFT", p.right, "BOTTOMLEFT", x0 + perPage * step - 2, midY)
        p.cardPrev:SetEnabled(p.cardPage > 1); p.cardNext:SetEnabled(p.cardPage < pages)
        p.cardCount:ClearAllPoints(); p.cardCount:SetPoint("BOTTOMRIGHT", p.right, "BOTTOMRIGHT", -16, 40 + UI.CARD_H * scale + 2)
        p.cardCount:SetText(string.format("%d cards  ·  page %d of %d", #list, p.cardPage, pages))
    else
        p.cardCount:SetText("")
    end
    local pugs = TS:Pugs(run)
    local parts = {}
    for _, pug in ipairs(TS:PugsAll(run)) do
        local res, n = TS:VoteSummary(run, pug)
        if (n or 0) > 0 then parts[#parts + 1] = TS.short(pug) .. ": " .. res .. " (" .. n .. (n == 1 and " voter)" or " voters)") end
    end
    p.votes:SetText(#parts > 0 and ("Votes: " .. table.concat(parts, ", ")) or "")
    local status, label, reviewed = TS:VoteStatus(run)
    if status then
        p.voteBtn:SetText(label)
        p.voteBtn:SetShown(status ~= "closed")
        p.voteBar:SetText("|cffffd200The Company's Judgment|r  ·  " .. reviewed .. " of " .. #pugs .. " reviewed" .. (status == "closed" and "  ·  voting closed" or (status == "sealed" and "  ·  sealed (votes now are yours alone)" or "")))
        p.voteBar:ClearAllPoints()
        if status == "closed" then p.voteBar:SetPoint("TOPLEFT", p.right, "TOPLEFT", 16, -14) else p.voteBar:SetPoint("TOPLEFT", p.voteBtn, "BOTTOMLEFT", 2, -4) end
        p.voteBar:Show()
    else
        p.voteBtn:Hide(); p.voteBar:Hide()
    end
end

-- open the chronicle at a run (from a tale link in chat)
function TS:SelectTale(runId)
    state.filter = "all"
    state.selected = runId
end

TS:RegisterTab({ key = "tales", title = "Tales", order = 1, build = build, refresh = refresh })
