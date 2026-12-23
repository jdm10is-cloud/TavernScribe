-- TavernScribe: drawing a card. An ornate frame in the card's quality color, a background for its kind,
-- the icon in a round medallion, the holder's name on a ribbon, rarity gems, Shiny sparkle,
-- and a back side (click to flip) with where and when it was earned.
local ADDON, TS = ...
local UI = TS.UI

-- (0.45.19) a name wider than the ribbon: the longest start of it that fits with "...", by the width measure given
-- (never cut inside a UTF-8 letter)
TS.RIBBON_W = 132
function TS.FitName(name, width)
    if width(name) <= TS.RIBBON_W then return name end
    for n = #name - 1, 1, -1 do
        local nb = name:byte(n + 1)
        if not (nb >= 0x80 and nb < 0xC0) then
            local cut = name:sub(1, n):gsub("[%s%-]+$", "") .. "..."
            if width(cut) <= TS.RIBBON_W then return cut end
        end
    end
    return name:sub(1, 1) .. "..."
end

UI.CARD_W, UI.CARD_H = 150, 200

local function q(n) return TS.QUALITY[n] or TS.QUALITY[1] end
-- a lighter tint of a rarity color for titles (blue a little lighter still, so it reads on dark backgrounds)
function UI.LightTint(c)
    local k = (c[3] > 0.8 and c[1] < 0.1) and 0.42 or 0.55
    return { c[1] * k + (1 - k), c[2] * k + (1 - k), c[3] * k + (1 - k) }
end
-- the frame's color: the rarity's, with Uncommon's green toned down from neon to a richer green
function UI.BorderColor(c)
    if c[2] > 0.9 and c[1] < 0.2 and c[3] < 0.1 then return { 0.24, 0.70, 0.18 } end
    return c
end

-- background color by kind of card
local KIND = {
    glory   = { 0.22, 0.15, 0.04 },  -- gold and glory
    comedy  = { 0.17, 0.12, 0.09 },  -- old wood and dust
    support = { 0.05, 0.15, 0.08 },  -- leaves and light
    luck    = { 0.04, 0.12, 0.15 },  -- deep water, fortune's color
    bond    = { 0.13, 0.07, 0.18 },  -- twilight, friendship
}
local STONE = { 0.10, 0.10, 0.11 }

local MASK = "Interface\\CharacterFrame\\TempPortraitAlphaMask"

local function gradient(tex, top, bottom)
    -- a gradient needs a solid texture under it, or the card turns see-through
    tex:SetColorTexture(1, 1, 1, 1)
    if tex.SetGradient and CreateColor then
        local ok = pcall(tex.SetGradient, tex, "VERTICAL", CreateColor(bottom[1], bottom[2], bottom[3], bottom[4] or 1),
            CreateColor(top[1], top[2], top[3], top[4] or 1))
        if ok then return end
    end
    tex:SetColorTexture(top[1], top[2], top[3], top[4] or 1)
end

local function diamond(parent, size, layer)
    local t = parent:CreateTexture(nil, layer or "OVERLAY")
    t:SetSize(size, size)
    t:SetColorTexture(1, 1, 1, 1)
    if t.SetRotation then pcall(t.SetRotation, t, math.pi / 4) end
    return t
end

UI.Diamond = diamond

local function round(parent, tex, size)
    -- a circular crop for icons; square (with a ring behind) if masks aren't available
    if parent.CreateMaskTexture and tex.AddMaskTexture then
        local ok = pcall(function()
            local m = parent:CreateMaskTexture()
            m:SetTexture(MASK, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
            m:SetAllPoints(tex)
            tex:AddMaskTexture(m)
        end)
        return ok
    end
    return false
end

local function front(f)
    -- background, kind gradient and a faded watermark of the icon
    f.bg = f:CreateTexture(nil, "BACKGROUND", nil, 0)
    f.bg:SetPoint("TOPLEFT", 2, -2); f.bg:SetPoint("BOTTOMRIGHT", -2, 2)
    f.art = f:CreateTexture(nil, "BACKGROUND", nil, 2)
    f.art:SetSize(120, 120)
    f.art:SetPoint("CENTER", 0, -6)
    f.art:SetAlpha(0.09)
    if f.art.SetDesaturated then f.art:SetDesaturated(true) end
    -- inner gilded line
    f.inner = {}
    for i = 1, 4 do f.inner[i] = f:CreateTexture(nil, "BORDER") end
    f.inner[1]:SetPoint("TOPLEFT", 5, -5); f.inner[1]:SetPoint("TOPRIGHT", -5, -5); f.inner[1]:SetHeight(1)
    f.inner[2]:SetPoint("BOTTOMLEFT", 5, 5); f.inner[2]:SetPoint("BOTTOMRIGHT", -5, 5); f.inner[2]:SetHeight(1)
    f.inner[3]:SetPoint("TOPLEFT", 5, -5); f.inner[3]:SetPoint("BOTTOMLEFT", 5, 5); f.inner[3]:SetWidth(1)
    f.inner[4]:SetPoint("TOPRIGHT", -5, -5); f.inner[4]:SetPoint("BOTTOMRIGHT", -5, 5); f.inner[4]:SetWidth(1)
    -- corner gems
    f.corners = {}
    for i, pt in ipairs({ "TOPLEFT", "TOPRIGHT", "BOTTOMLEFT", "BOTTOMRIGHT" }) do
        local d = diamond(f, 8)
        d:SetPoint("CENTER", f, pt, (pt:find("LEFT") and 5 or -5), (pt:find("TOP") and -5 or 5))
        f.corners[i] = d
    end
    -- class stripe (for class-specific titles)
    f.stripe = f:CreateTexture(nil, "BORDER", nil, 1)
    f.stripe:SetPoint("TOPLEFT", 7, -7); f.stripe:SetPoint("BOTTOMLEFT", 7, 7); f.stripe:SetWidth(3)
    -- medallion: ring + round icon
    f.ring = f:CreateTexture(nil, "ARTWORK", nil, 0)
    f.ring:SetSize(48, 48)
    f.ring:SetPoint("TOP", 0, -10)
    f.ring:SetColorTexture(1, 1, 1, 1)
    f.ringInner = f:CreateTexture(nil, "ARTWORK", nil, 1)
    f.ringInner:SetSize(44, 44)
    f.ringInner:SetPoint("CENTER", f.ring)
    f.ringInner:SetColorTexture(0, 0, 0, 1)
    f.icon = f:CreateTexture(nil, "ARTWORK", nil, 2)
    f.icon:SetSize(40, 40)
    f.icon:SetPoint("CENTER", f.ring)
    local r1 = round(f, f.ring, 48)
    round(f, f.ringInner, 44)
    local r3 = round(f, f.icon, 40)
    if r3 then f.icon:SetTexCoord(0.06, 0.94, 0.06, 0.94) else f.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92) end
    f.roundOK = r1 and r3
    -- text
    f.title = f:CreateFontString(nil, "OVERLAY", UI.STORY_FONT.card)
    f.title:SetPoint("TOP", 0, -62)
    f.title:SetWidth(132)
    f.title:SetJustifyH("CENTER")
    f.title:SetWordWrap(true)
    -- (0.43) "Rare · Level 56": the rarity and the level it was earned at, under the title
    f.level = UI.Font(f, "GameFontNormalSmall", "", "CENTER")
    f.level:SetPoint("TOP", f.title, "BOTTOM", 0, -1)
    f.level:SetWidth(132)
    f.level:SetWordWrap(false)
    -- (0.44.6) under the title and rarity: the fact that earned the card first, then its description (quieter)
    f.label = UI.Font(f, "GameFontDisableSmall", "", "CENTER")
    f.label:SetWidth(132)
    f.label:SetWordWrap(true)
    f.stat = UI.Font(f, "GameFontHighlightSmall", "", "CENTER")
    f.stat:SetPoint("TOP", f.level, "BOTTOM", 0, -4)
    f.stat:SetWidth(132)
    f.stat:SetWordWrap(true)
    f.quote = f:CreateFontString(nil, "OVERLAY", UI.STORY_FONT.cardSm)
    -- the quote sits on the ribbon and grows upward, so long stats can never push it onto the name
    f.quote:SetPoint("BOTTOM", f, "BOTTOM", 0, 50)
    f.quote:SetWidth(130)
    f.quote:SetJustifyH("CENTER")
    f.quote:SetWordWrap(true)
    -- ribbon with the holder's name
    f.ribbon = f:CreateTexture(nil, "ARTWORK", nil, 3)
    f.ribbon:SetPoint("BOTTOMLEFT", 2, 24); f.ribbon:SetPoint("BOTTOMRIGHT", -2, 24); f.ribbon:SetHeight(20)
    f.ribbonTop = f:CreateTexture(nil, "ARTWORK", nil, 4)
    f.ribbonTop:SetPoint("BOTTOMLEFT", f.ribbon, "TOPLEFT"); f.ribbonTop:SetPoint("BOTTOMRIGHT", f.ribbon, "TOPRIGHT"); f.ribbonTop:SetHeight(1)
    f.ribbonBot = f:CreateTexture(nil, "ARTWORK", nil, 4)
    f.ribbonBot:SetPoint("TOPLEFT", f.ribbon, "BOTTOMLEFT"); f.ribbonBot:SetPoint("TOPRIGHT", f.ribbon, "BOTTOMRIGHT"); f.ribbonBot:SetHeight(1)
    f.holder = UI.Font(f, "GameFontHighlight", "", "CENTER")
    f.holder:SetPoint("CENTER", f.ribbon)
    f.holder:SetWidth(136)
    f.holder:SetWordWrap(false)
    -- rarity gems
    f.pips = {}
    for i = 1, 5 do f.pips[i] = diamond(f, 6) end
    -- Shiny: a moving gleam, sparkles and a tag
    f.gleamClip = CreateFrame("Frame", nil, f)
    f.gleamClip:SetPoint("TOPLEFT", 2, -2); f.gleamClip:SetPoint("BOTTOMRIGHT", -2, 2)
    if f.gleamClip.SetClipsChildren then f.gleamClip:SetClipsChildren(true) end
    f.gleam = f.gleamClip:CreateTexture(nil, "OVERLAY")
    f.gleam:SetSize(40, 320)
    f.gleam:SetPoint("CENTER", f.gleamClip, "LEFT", -40, 0)
    f.gleam:SetColorTexture(1, 1, 1, 0.18)
    if f.gleam.SetBlendMode then f.gleam:SetBlendMode("ADD") end
    if f.gleam.SetRotation then pcall(f.gleam.SetRotation, f.gleam, -0.45) end
    f.sparks = {}
    for i, pos in ipairs({ { -48, -20 }, { 50, -44 }, { -40, -120 }, { 46, -100 } }) do
        local sp = diamond(f.gleamClip, 5)
        sp:SetPoint("CENTER", f.gleamClip, "TOP", pos[1], pos[2])
        if sp.SetBlendMode then sp:SetBlendMode("ADD") end
        f.sparks[i] = sp
    end
    f.shinyTag = UI.Font(f.gleamClip, "GameFontNormalSmall", "Shiny", "LEFT")
    f.shinyTag:SetPoint("TOPLEFT", 12, -9)
    f.gleamClip:Hide()
    if f.CreateAnimationGroup then
        pcall(function()
            local ag = f.gleamClip:CreateAnimationGroup()
            local tr = ag:CreateAnimation("Translation")
            tr:SetTarget(f.gleam)
            tr:SetOffset(UI.CARD_W + 80, 0)
            tr:SetDuration(2.2)
            if tr.SetStartDelay then tr:SetStartDelay(1.2) end
            ag:SetLooping("REPEAT")
            f.gleamAnim = ag
            local tw = f.gleamClip:CreateAnimationGroup()
            for i, sp in ipairs(f.sparks) do
                local a = tw:CreateAnimation("Alpha")
                a:SetTarget(sp)
                a:SetFromAlpha(0); a:SetToAlpha(1)
                a:SetDuration(0.6)
                if a.SetStartDelay then a:SetStartDelay(i * 0.35) end
                if a.SetOrder then a:SetOrder(1) end
            end
            tw:SetLooping("BOUNCE")
            f.sparkAnim = tw
        end)
    end
    -- count badge (×3) for the collection
    f.badge = f:CreateTexture(nil, "OVERLAY", nil, 5)
    f.badge:SetSize(32, 20)
    f.badge:SetPoint("TOPRIGHT", -8, -23)
    f.badge:SetColorTexture(0, 0, 0, 0.85)
    -- the label band (Legacy, First Discovery, New Personal Best), set into the frame below its top edge
    f.markBg = f:CreateTexture(nil, "OVERLAY", nil, 4)
    f.markBg:SetPoint("TOPLEFT", 26, -7); f.markBg:SetPoint("TOPRIGHT", -26, -7); f.markBg:SetHeight(13)
    f.markBg:SetColorTexture(0, 0, 0, 0.6)
    f.markBg:Hide()
    f.mark = UI.Font(f, "GameFontNormalSmall", "", "CENTER")
    f.mark:SetPoint("CENTER", f.markBg, "CENTER", 0, 0)
    f.badgeText = UI.Font(f, "GameFontNormal", "", "CENTER")
    f.badgeText:SetPoint("CENTER", f.badge)
    -- a small sign that the card turns over
    f.flipIcon = f:CreateTexture(nil, "OVERLAY", nil, 6)
    f.flipIcon:SetSize(12, 12)
    f.flipIcon:SetPoint("BOTTOMRIGHT", -9, 8)
    f.flipIcon:SetTexture("Interface\\Buttons\\UI-RefreshButton")
    f.flipIcon:SetAlpha(0.55)
    -- "New": a family not yet looked at (the collection)
    f.newTag = UI.Font(f, "GameFontNormalSmall", "", "LEFT")
    f.newTag:SetPoint("TOPLEFT", 12, -24)
    -- (0.43) the "60" seal: a card earned at level 60, in the badge corner opposite the count
    -- (a gilded diamond with a dark face; drawn under the words, which sit on the OVERLAY layer)
    f.seal = diamond(f, 20, "ARTWORK")
    if f.seal.SetDrawLayer then f.seal:SetDrawLayer("ARTWORK", 5) end
    f.seal:SetPoint("CENTER", f, "TOPLEFT", 22, -46)
    f.sealFace = diamond(f, 16, "ARTWORK")
    if f.sealFace.SetDrawLayer then f.sealFace:SetDrawLayer("ARTWORK", 6) end
    f.sealFace:SetPoint("CENTER", f.seal, "CENTER", 0, 0)
    f.sealFace:SetVertexColor(0.08, 0.06, 0.03, 1)
    f.sealText = UI.Font(f, "GameFontNormalSmall", "60", "CENTER")
    f.sealText:SetPoint("CENTER", f.seal, "CENTER", 0, 0)
    f.seal:Hide(); f.sealFace:Hide(); f.sealText:Hide()
    -- the gold glow of the selected card (the collection)
    f.glow = {}
    for i = 1, 4 do
        local t = f:CreateTexture(nil, "OVERLAY", nil, 7)
        t:SetColorTexture(1, 0.82, 0.3, 0.8)
        f.glow[i] = t
    end
    f.glow[1]:SetPoint("TOPLEFT", -2, 2); f.glow[1]:SetPoint("TOPRIGHT", 2, 2); f.glow[1]:SetHeight(2)
    f.glow[2]:SetPoint("BOTTOMLEFT", -2, -2); f.glow[2]:SetPoint("BOTTOMRIGHT", 2, -2); f.glow[2]:SetHeight(2)
    f.glow[3]:SetPoint("TOPLEFT", -2, 2); f.glow[3]:SetPoint("BOTTOMLEFT", -2, -2); f.glow[3]:SetWidth(2)
    f.glow[4]:SetPoint("TOPRIGHT", 2, 2); f.glow[4]:SetPoint("BOTTOMRIGHT", 2, -2); f.glow[4]:SetWidth(2)
    -- and a soft halo outside it
    f.halo = f:CreateTexture(nil, "BACKGROUND", nil, -8)
    f.halo:SetPoint("TOPLEFT", -6, 6); f.halo:SetPoint("BOTTOMRIGHT", 6, -6)
    f.halo:SetColorTexture(1, 0.8, 0.3, 0.18)
    f.halo:Hide()
    for _, t in ipairs(f.glow) do t:Hide() end
end

local MAXROWS = 7   -- (0.43) room for two labelled lists (Blessed Are the Clean); the rows that fit are still measured
local function back(f)
    local b = CreateFrame("Frame", nil, f)
    b:SetAllPoints()
    b:SetFrameLevel((f:GetFrameLevel() or 1) + 5)
    b.bg = b:CreateTexture(nil, "BACKGROUND")
    b.bg:SetPoint("TOPLEFT", 2, -2); b.bg:SetPoint("BOTTOMRIGHT", -2, 2)
    b.crest = b:CreateTexture(nil, "ARTWORK")
    b.crest:SetSize(90, 90)
    b.crest:SetPoint("CENTER", 0, 0)
    b.crest:SetAlpha(0.08)
    if b.crest.SetDesaturated then b.crest:SetDesaturated(true) end
    -- the same gilded line as the front
    b.inner = {}
    for i = 1, 4 do b.inner[i] = b:CreateTexture(nil, "BORDER") end
    b.inner[1]:SetPoint("TOPLEFT", 5, -5); b.inner[1]:SetPoint("TOPRIGHT", -5, -5); b.inner[1]:SetHeight(1)
    b.inner[2]:SetPoint("BOTTOMLEFT", 5, 5); b.inner[2]:SetPoint("BOTTOMRIGHT", -5, 5); b.inner[2]:SetHeight(1)
    b.inner[3]:SetPoint("TOPLEFT", 5, -5); b.inner[3]:SetPoint("BOTTOMLEFT", 5, 5); b.inner[3]:SetWidth(1)
    b.inner[4]:SetPoint("TOPRIGHT", -5, -5); b.inner[4]:SetPoint("BOTTOMRIGHT", -5, 5); b.inner[4]:SetWidth(1)
    b.head = b:CreateFontString(nil, "OVERLAY", UI.STORY_FONT.card)
    b.head:SetPoint("TOP", 0, -10)
    b.head:SetWidth(136)
    b.head:SetJustifyH("CENTER")
    b.sub = UI.Font(b, "GameFontNormalSmall", "", "CENTER")
    b.sub:SetPoint("TOP", b.head, "BOTTOM", 0, -2)
    b.sub:SetWidth(136)
    b.sub:SetWordWrap(true)   -- (0.43) two lines at most; it never runs past the card's edge
    b.big = UI.Font(b, "GameFontHighlightLarge", "", "CENTER")
    b.big:SetPoint("TOP", b.sub, "BOTTOM", 0, -5)
    b.big:SetWidth(132)
    b.big:SetWordWrap(true)
    b.unit = UI.Font(b, "GameFontDisableSmall", "", "CENTER")
    b.unit:SetPoint("TOP", b.big, "BOTTOM", 0, -1)
    b.unit:SetWidth(132)
    b.unit:SetWordWrap(true)
    b.rowsTitle = UI.Font(b, "GameFontNormalSmall", "", "LEFT")
    b.rowsTitle:SetPoint("TOPLEFT", 12, 0)
    b.rowsTitle:SetWidth(126)
    b.rowsTitle:SetWordWrap(true)   -- (0.43) a long breakdown title wraps inside the card (two lines at most)
    b.rows = {}
    for i = 1, MAXROWS do
        local r = {}
        r.bar = b:CreateTexture(nil, "ARTWORK")
        r.bar:SetHeight(9)
        r.name = UI.Font(b, "GameFontHighlightSmall", "", "LEFT")
        r.name:SetWidth(84)
        -- (0.40) a long spell or item name wraps to a second line instead of being cut off
        r.name:SetWordWrap(true)
        r.value = UI.Font(b, "GameFontHighlightSmall", "", "RIGHT")
        r.value:SetWidth(46)
        r.value:SetWordWrap(false)   -- (0.43.3) a value never wraps onto the next row; the name gives way instead
        b.rows[i] = r
    end
    -- (0.44) the two-column back (Glass Cannon)
    b.cols = {}
    for k = 1, 2 do
        -- (0.44.6) two equal columns either side of the divider; the totals are the larger figures
        local x, w = (k == 1) and 12 or 81, 60
        local col = { x = x }
        col.head = UI.Font(b, "GameFontNormalSmall", "", "LEFT"); col.head:SetWidth(w); col.head:SetWordWrap(false)
        col.big = UI.Font(b, "GameFontHighlightMedium", "", "LEFT"); col.big:SetWidth(w); col.big:SetWordWrap(false)
        -- (0.44.5) the items wrap: one no-wrap string of several lines showed only "Blizzard..." in the game
        col.items = UI.Font(b, "GameFontHighlightSmall", "", "LEFT"); col.items:SetWidth(w); col.items:SetWordWrap(true)
        col.items:SetSpacing(0)
        b.cols[k] = col
    end
    b.colDiv = b:CreateTexture(nil, "ARTWORK")
    b.colDiv:SetColorTexture(1, 0.82, 0, 0.35)
    b.facts = UI.Font(b, "GameFontHighlightSmall", "", "CENTER")
    b.facts:SetWidth(132)
    b.facts:SetWordWrap(true)
    b.foot = UI.Font(b, "GameFontDisableSmall", "", "CENTER")
    b.foot:SetPoint("BOTTOM", 0, 20)
    b.foot:SetWidth(136)
    b.measure = UI.Font(b, "GameFontDisableSmall", "", "CENTER")
    b.measure:SetWidth(132)
    b.measure:SetWordWrap(true)
    b.hint = UI.Font(b, "GameFontDisableSmall", "click to turn back", "CENTER")
    b.hint:SetPoint("BOTTOM", 0, 8)
    -- (0.44.6) the turn-over mark sits in the same corner on both sides
    b.flipIcon = b:CreateTexture(nil, "OVERLAY")
    b.flipIcon:SetSize(12, 12)
    b.flipIcon:SetPoint("BOTTOMRIGHT", -9, 8)
    b.flipIcon:SetTexture("Interface\\Buttons\\UI-RefreshButton")
    b.flipIcon:SetAlpha(0.55)
    b:Hide()
    f.back = b
end

function UI.CardFrame(parent)
    local f = CreateFrame("Button", nil, parent, BackdropTemplateMixin and "BackdropTemplate" or nil)
    f:SetSize(UI.CARD_W, UI.CARD_H)
    if f.SetBackdrop then
        f:SetBackdrop({ edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 2 })
    end
    front(f)
    back(f)
    f:RegisterForClicks("LeftButtonUp")
    f:SetScript("OnClick", function(self) if self.onClick then self.onClick(self) else UI.FlipCard(self) end end)
    f:SetScript("OnEnter", function(self)
        if self.onEnter then return self.onEnter(self) end
        UI.CardTooltip(self)
    end)
    f:SetScript("OnLeave", GameTooltip_Hide)
    return f
end

function UI.FlipCard(f)
    if not f.back then return end
    f.flipped = not f.flipped
    f.back:SetShown(f.flipped)
    -- (0.44.4) the tooltip open over the card follows the turn, instead of still describing the other side
    if GameTooltip and GameTooltip.GetOwner and GameTooltip:GetOwner() == f and not f.onEnter then UI.CardTooltip(f) end
end

-- (0.44.4) a stat line with no number that only says the label again in other words ("most damage, most deaths"
-- under "Most damage and most deaths") isn't shown a second time
local SAMEW = { the = 1, a = 1, an = 1, of = 1, ["in"] = 1, to = 1, ["and"] = 1, ["or"] = 1, this = 1, with = 1 }
local function wordSet(s)
    local t = {}
    for w in tostring(s or ""):lower():gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gmatch("%a+") do
        if not SAMEW[w] then t[(w:gsub("s$", ""))] = true end
    end
    return t
end
function UI.RepeatsLabel(text, label)
    if not text or not label or text:find("%d") then return false end
    local any = false
    for w in pairs(wordSet(text)) do
        any = true
        if not wordSet(label)[w] then return false end
    end
    return any
end

function UI.CardTooltip(f)
    local card, def = f.cardData, f.cardData and TS.CARDS[f.cardData.c]
    if not def or not GameTooltip then return end
    local qual = q(TS:ShownQ(card, f.holderName))
    GameTooltip:SetOwner(f, "ANCHOR_RIGHT")
    GameTooltip:SetText(TS:CardTitle(def, f.cardClass), qual.color[1], qual.color[2], qual.color[3])
    GameTooltip:AddLine(qual.name .. (card.s and ", Shiny" or "") .. " card", 0.8, 0.8, 0.8)
    local ladder = TS:LadderText(def)
    if ladder then GameTooltip:AddLine(ladder, 0.75, 0.75, 0.75, true)
    elseif def.label then GameTooltip:AddLine(def.label, 1, 1, 1, true) end
    local head, detail = TS.StatParts(card)
    -- (0.39) turned over: every row of the back, names in full
    if f.flipped then
        local data = TS:CardBack(card, f.holderName)
        if data.rowsTitle and #data.rows > 0 then
            GameTooltip:AddLine(" ")
            GameTooltip:AddLine(data.rowsTitle, 0.85, 0.78, 0.6)
            for _, r in ipairs(data.allRows or data.rows) do
                if r.hdr then GameTooltip:AddLine(r[1], 1, 0.82, 0)
                else GameTooltip:AddDoubleLine(r[1], (r[2] and TS.FormatNumber(r[2]) or "") .. (r[5] and ("  " .. r[5]) or ""), 1, 1, 1, 1, 1, 1) end
            end
        end
        -- (0.44.4) the two halves (Glass Cannon), with every name in full
        for _, col in ipairs(data.cols or {}) do
            GameTooltip:AddLine(" ")
            GameTooltip:AddDoubleLine(col.head, col.big or "", 1, 0.82, 0, 1, 1, 1)
            for _, it in ipairs(col.items or {}) do GameTooltip:AddDoubleLine(it[1] or "", it[2] or "", 1, 1, 1, 0.7, 0.7, 0.7) end
        end
        for _, fact in ipairs(data.facts or {}) do GameTooltip:AddLine(fact, 0.85, 0.85, 0.85, true) end
        GameTooltip:AddLine("Click to turn the card back.", 0.5, 0.8, 1)
        GameTooltip:Show()
        return
    end
    if head and not ladder and UI.RepeatsLabel(head, def.label) then head = nil end
    if head then GameTooltip:AddLine(card.c == "repair" and TS.ColorMoney(head) or head, 1, 1, 1, true) end
    if detail then GameTooltip:AddLine(detail, 0.85, 0.85, 0.85, true) end
    if card.mk == "best" and card.pv then
        local v = TS.StatNumber(card)
        local pct = v and card.pv > 0 and math.floor((v - card.pv) / card.pv * 1000 + 0.5) / 10
        GameTooltip:AddLine("New personal best. Previous record: " .. TS.FormatNumber(card.pv) .. (pct and (" (+" .. pct .. "%)") or ""), 1, 0.9, 0.5, true)
    elseif card.mk == "first" then GameTooltip:AddLine("First time earned.", 1, 0.9, 0.5)
    elseif TS:ShownMark(card, f.holderName, card.mk) == "tier" then GameTooltip:AddLine("A higher rarity than ever before.", 1, 0.9, 0.5) end
    if card.pb and card.mk ~= "best" then GameTooltip:AddLine("A new personal best (recorded; it's shown again once it's well past the last one celebrated).", 0.8, 0.8, 0.6, true) end
    if f.legacy then GameTooltip:AddLine("Legacy: earned when this was measured an older way. Still part of the collection; not compared with today's results.", 0.85, 0.75, 0.55, true) end
    -- how sure the credit is (Windfury): seen, or the only shaman who could have
    if card.c == "windfury" and card.how then
        local conf, inf = card.how.confirmed or 0, card.how.inferred or 0
        if inf > 0 then GameTooltip:AddLine(TS.FormatNumber(conf) .. " seen, " .. TS.FormatNumber(inf) .. " inferred (the only shaman present)", 0.75, 0.75, 0.75, true) end
    end
    -- (the rarity steps stay hidden: a new color is meant to be a surprise)
    -- the same card earned more than once: the record
    local copies = f.copies
    if copies and #copies > 1 then
        GameTooltip:AddLine(" ")
        GameTooltip:AddLine("Earned " .. #copies .. " times", 1, 0.82, 0)
        local best, total, numeric = nil, 0, not def.ladder and not def.rate and card.c ~= "repair"
        local shared, legacyBest = 0, nil
        for _, c in ipairs(copies) do
            local v = TS.StatNumber(c)
            if c.sh then shared = shared + 1
            elseif v and TS:IsLegacyCard(c, f.holderName) then if not legacyBest or v > legacyBest then legacyBest = v end
            elseif v then total = total + v; if not best or v > best then best = v end else numeric = false end
        end
        if best then GameTooltip:AddLine("Personal best: " .. TS.FormatNumber(best), 1, 1, 1) end
        if legacyBest then GameTooltip:AddLine("Legacy record: " .. TS.FormatNumber(legacyBest) .. " (measured the old way)", 0.85, 0.75, 0.55) end
        for i, c in ipairs(copies) do
            if i > 8 then GameTooltip:AddLine("... and " .. (#copies - 8) .. " more", 0.6, 0.6, 0.6); break end
            local h = TS.StatParts(c)
            local qq = TS.QUALITY[TS:ShownQ(c, f.holderName)] or TS.QUALITY[1]
            GameTooltip:AddDoubleLine(qq.hex .. qq.name .. "|r  " .. (TS:IsLegacyCard(c, f.holderName) and "|cffc8b48cLegacy|r " or "") .. (c.dn or "?") .. (c.d and ("  " .. date("%b %d", c.d)) or "") .. (c.s and "  |cffffe680Shiny|r" or "") .. (c.sh and "  |cffaaaaaa(shared)|r" or "") .. (c.rec and "  |cffaaaaaa(recorded)|r" or ""),
                h and (c.c == "repair" and TS.ColorMoney(h) or h) or "", 0.8, 0.8, 0.8, 1, 1, 1)
        end
        if numeric and best then
            local unit = (TS.StatParts(card) or ""):match("^[%d,]+%s+(.+)$")
            if card.c == "dispelboth" then unit = "stripped or cleansed" end   -- (0.43) the total of both kinds
            if unit then GameTooltip:AddLine("Lifetime: " .. TS.FormatNumber(total) .. " " .. unit, 0.6, 1, 0.6) end
        end
        if shared > 0 then GameTooltip:AddLine("Shared copies aren't counted in the best or lifetime: their amount belongs to everyone who shared it.", 0.6, 0.6, 0.6, true) end
    end
    if f.fullQuote then GameTooltip:AddLine(f.fullQuote, 0.85, 0.8, 0.7, true) end
    if f.holderFull then GameTooltip:AddLine(f.holderFull, 1, 0.82, 0) end
    if f.whoText and f.whoText ~= "" then GameTooltip:AddLine(f.whoText, 0.7, 0.7, 0.7) end
    GameTooltip:AddLine(f.onClick and "Click to see it full size." or "Click to turn the card over.", 0.5, 0.8, 1)
    GameTooltip:Show()
end

-- Make the words fit between the medallion and the ribbon. The label and the stat get two lines
-- each at most (the rest is in the tooltip); the quote takes what room is left: smaller first, then
-- fewer lines, then none. The whole quote is always in the tooltip.
local TOP, RIBBON = 62, 50
local STOP = { the = 1, a = 1, an = 1, of = 1, ["in"] = 1, all = 1, to = 1, with = 1, ["and"] = 1, run = 1, ["for"] = 1, no = 1, one = 1, more = 1, ["or"] = 1, their = 1, his = 1, her = 1 }
local function words(s)
    local t, n = {}, 0
    for w in tostring(s or ""):lower():gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gmatch("%a+") do
        if not STOP[w] and #w > 1 then
            w = w:gsub("s$", "")
            if not t[w] then t[w] = true; n = n + 1 end
        end
    end
    return t, n
end
-- do two lines on a card say the same thing? (half or more of the result's words are in the description)
function UI.SaysTheSame(label, stat)
    if not label or not stat or label == "" or stat == "" then return false end
    local a = words(label)
    local b, nb = words(stat)
    if nb == 0 then return false end
    -- a description that says why ("Most damage", "First visit") isn't a repeat of the number
    for _, q in ipairs({ "most", "least", "first", "every", "without", "highest", "biggest", "fewest", "longest" }) do
        if a[q] and not b[q] then return false end
    end
    local shared = 0
    for w in pairs(b) do if a[w] then shared = shared + 1 end end
    return shared * 2 >= nb
end
local function h(fs) return (fs:IsShown() and fs:GetText() and fs:GetText() ~= "") and (fs:GetStringHeight() or 0) or 0 end
local function maxLines(fs, n) if fs.SetMaxLines then pcall(fs.SetMaxLines, fs, n) end end
local function lineHeight(fs)
    local lines = (fs.GetNumLines and fs:GetNumLines()) or 1
    return (fs:GetStringHeight() or 10) / math.max(1, lines)
end
-- (0.44.6) Option A order: title, rarity, the fact that earned it, then the description
local function placeStat(f)
    f.stat:ClearAllPoints(); f.label:ClearAllPoints()
    f.stat:SetPoint("TOP", f.level, "BOTTOM", 0, -4)
    if (f.stat:GetText() or "") ~= "" then f.label:SetPoint("TOP", f.stat, "BOTTOM", 0, -3)
    else f.label:SetPoint("TOP", f.level, "BOTTOM", 0, -4) end
end
local function fit(f)
    maxLines(f.title, 2)
    maxLines(f.label, 2)
    maxLines(f.stat, 2)
    placeStat(f)
    f.quote:SetFontObject(UI.STORY_FONT.cardSm)
    maxLines(f.quote, 4)
    f.quote:Show()
    local avail = UI.CARD_H - RIBBON - TOP
    local function top() return h(f.title) + 1 + h(f.level) + 2 + h(f.label) + 4 + h(f.stat) + 6 end
    if top() + h(f.quote) <= avail then return end
    if f.label:IsShown() and h(f.stat) > 0 and top() + 12 > avail then f.label:Hide(); placeStat(f) end
    f.quote:SetFontObject(UI.STORY_FONT.cardTiny)
    if top() + h(f.quote) <= avail then return end
    local lines = math.floor((avail - top()) / math.max(1, lineHeight(f.quote)))
    if lines < 1 then f.quote:Hide() else maxLines(f.quote, lines) end
end

-- card: { c = id, q = quality, s = shiny, st = stat, d = date, dn = dungeon }; holder: name; info: player record or run member
-- count: how many of this card (collection), optional
function UI.SetSelected(f, on)
    for _, t in ipairs(f.glow or {}) do t:SetShown(on and true or false) end
    if f.halo then f.halo:SetShown(on and true or false) end
end

function UI.SetCard(f, card, holder, info, count, copies)
    f.copies = copies
    f.holderName = holder
    local def = TS.CARDS[card.c]
    if not def then f:Hide(); return end
    local class = info and info.class
    local qual = q(TS:ShownQ(card, holder))
    local c = qual.color
    local base = KIND[def.kind or ""] or STONE
    local th = UI.Theme and UI.Theme() or {}
    local gold = th.accent or UI.GOLD

    -- frame and background
    local bc = UI.BorderColor(c)
    if f.SetBackdropBorderColor then f:SetBackdropBorderColor(bc[1], bc[2], bc[3], 1) end
    -- quiet, dark backgrounds so the words read clearly
    gradient(f.bg, { math.min(1, base[1] * 1.45 + c[1] * 0.05), math.min(1, base[2] * 1.45 + c[2] * 0.05), math.min(1, base[3] * 1.45 + c[3] * 0.05), 0.98 },
        { base[1] * 0.35, base[2] * 0.35, base[3] * 0.35, 0.98 })
    local icon = (def.icons and class and def.icons[class]) or def.icon   -- (0.41) class art where a card has it
    f.art:SetTexture(icon)
    for _, t in ipairs(f.inner) do t:SetColorTexture(gold[1], gold[2], gold[3], 0.45) end
    for _, d in ipairs(f.corners) do d:SetVertexColor(bc[1], bc[2], bc[3], 1) end
    local classTitle = def.titles and class and def.titles[class]
    local cc = class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
    if classTitle and cc then f.stripe:SetColorTexture(cc.r, cc.g, cc.b, 0.9); f.stripe:Show() else f.stripe:Hide() end

    -- medallion
    f.ring:SetVertexColor(c[1], c[2], c[3], 1)
    f.ringInner:SetVertexColor(base[1] * 0.4, base[2] * 0.4, base[3] * 0.4, 1)
    f.icon:SetTexture(icon)

    -- words
    f.title:SetText(TS:CardTitle(def, class))
    -- a lighter tint of the rarity color, so a blue or green title reads on its dark background
    local lt = UI.LightTint(c)
    f.title:SetTextColor(lt[1], lt[2], lt[3])
    -- (0.43) "Rare · Level 56" under the title, and the "60" seal for a card earned at 60. A card that saved no
    -- level shows its rarity only (never a guessed level)
    local lvl = TS:CardLevel(card, holder)
    f.levelNum = lvl
    local at60 = lvl and lvl >= (TS.LEGENDARY_LEVEL or 60)
    -- (0.44.6) the level is shown once: the "60" seal says it for a card earned at 60, the line under the title
    -- says it otherwise
    f.level:SetText(qual.hex .. qual.name .. ((lvl and not at60) and (" · Level " .. lvl) or "") .. "|r")
    f.seal:SetVertexColor(gold[1], gold[2], gold[3], 1)
    f.sealText:SetText("|cffffd27a" .. (TS.LEGENDARY_LEVEL or 60) .. "|r")
    f.seal:SetShown(at60 and true or false); f.sealFace:SetShown(at60 and true or false); f.sealText:SetShown(at60 and true or false)
    -- why this one is worth noticing: a first, a new tier, a personal best
    local MARKS = { first = "First Discovery", tier = "New Tier", best = "New Personal Best" }
    local legacy = TS:IsLegacyCard(card, holder)
    f.legacy = legacy
    if f.mark then
        local label = legacy and "|cffc8b48cLegacy|r" or (TS:ShownMark(card, holder, card.mk) and MARKS[card.mk] and ("|cffffe680" .. MARKS[card.mk] .. "|r") or "")
        f.mark:SetText(label)
        f.markBg:SetShown(label ~= "")
    end
    if f.newTag then f.newTag:SetText(info and info.new and "|cff40ff40New|r" or "") end
    -- ladder cards show what you did, not the rung (that's in the tooltip)
    f.label:SetText(def.label or "")
    local head = TS.StatParts(card)
    local statText = head or ""
    if card.c == "repair" and TS.ColorMoney then statText = TS.ColorMoney(statText) end
    -- The Comeback: "Wiped twice, then won" over the boss's name, on lines of their own
    if card.c == "comeback" then
        local w = card.wipes or tonumber((card.st or ""):match("after (%d+) wipes"))
        local boss = card.boss or (card.st or ""):match("^(.-) after %d+ wipes")
        local WORDS = { [2] = "twice", [3] = "three times", [4] = "four times", [5] = "five times" }
        if w and boss then statText = "Wiped " .. (WORDS[w] or (w .. " times")) .. ", then won\n|cffffd200" .. boss .. "|r" end
    end
    f.stat:SetText(statText)
    local qRun = card.r and TS.db and TS.db.runs and TS.db.runs[card.r]
    local qm = qRun and holder and qRun.members and qRun.members[holder]
    local qSpells = qm and qm.stats and (qm.stats.dmgSpells or qm.stats.dmgBy)
    f.fullQuote = "\"" .. (card.qt or TS:CardQuote(def, class, holder ~= "group" and TS.first(holder) or nil, qSpells)) .. "\""
    f.quote:SetText(f.fullQuote)
    f.quote:SetTextColor(0.85, 0.80, 0.70)
    -- the title, the description, the result and the quote should each say something different: a description
    -- that only repeats the result ("No deaths all run" over "0 deaths") stays in the tooltip
    f.label:SetShown(not (def.ladder and head) and not UI.SaysTheSame(def.label, head))
    pcall(fit, f)

    -- ribbon
    gradient(f.ribbon, { base[1] * 0.6 + 0.04, base[2] * 0.6 + 0.03, base[3] * 0.6 + 0.02, 0.95 }, { 0.02, 0.015, 0.01, 0.95 })
    f.ribbonTop:SetColorTexture(gold[1], gold[2], gold[3], 0.8)
    f.ribbonBot:SetColorTexture(gold[1], gold[2], gold[3], 0.8)
    local whoParts = {}
    -- (0.45.19) a long name steps down one font size to fit the ribbon (the full name is in the tooltip)
    f.holder:SetFontObject("GameFontHighlight")
    f.holderFull = nil
    if info and info.hideOwner then
        -- in someone's own collection their name on every card says nothing new: the dungeon instead
        f.holder:SetText("|cffd8c8a0" .. (card.dn or "") .. "|r")
    elseif holder == "group" then
        f.holder:SetText("|cffffd200" .. TS.GroupRibbon(card) .. "|r")
        if card.by and card.by ~= TS.GroupRibbon(card) then f.holderFull = card.by end
    else
        local shown = TS.short(holder)
        f.holder:SetText(TS.ClassColor(class) .. shown .. "|r")
        if (f.holder:GetStringWidth() or 0) > TS.RIBBON_W then
            -- (0.45.19) the small font is the readable minimum; past that the name is cut with an ellipsis
            f.holder:SetFontObject("GameFontHighlightSmall")
            f.holderFull = shown
            f.holder:SetText(TS.ClassColor(class) .. TS.FitName(shown, function(t)
                f.holder:SetText(t); return f.holder:GetStringWidth() or 0 end) .. "|r")
        end
        local P = TS.PHRASES
        local race = info and info.race and P.races[info.race]
        if race then whoParts[#whoParts + 1] = (race.adj:gsub("^%l", string.upper)) end
        if class then whoParts[#whoParts + 1] = P.classNames[class] end
        if info and info.spec then whoParts[#whoParts + 1] = info.spec end
    end
    f.whoText = table.concat(whoParts, " · ")
    f.cardClass = class

    -- rarity gems
    local n = TS:ShownQ(card, holder)
    for i, pip in ipairs(f.pips) do
        if i <= n then
            pip:ClearAllPoints()
            pip:SetPoint("BOTTOM", f, "BOTTOM", (i - (n + 1) / 2) * 11, 11)
            pip:SetVertexColor(c[1], c[2], c[3], 0.6)   -- (0.44.6) quieter: the rarity line and colours carry it
            pip:Show()
        else
            pip:Hide()
        end
    end

    -- Shiny
    f.gleamClip:SetShown(card.s and true or false)
    if card.s then
        f.shinyTag:SetText("|cffffe680Shiny|r")
        for _, sp in ipairs(f.sparks) do sp:SetVertexColor(1, 0.95, 0.7, 1) end
        if f.gleamAnim then f.gleamAnim:Play() end
        if f.sparkAnim then f.sparkAnim:Play() end
    else
        if f.gleamAnim then f.gleamAnim:Stop() end
        if f.sparkAnim then f.sparkAnim:Stop() end
    end

    -- count badge
    if count and count > 1 then
        f.badgeText:SetText("×" .. count)
        f.badge:Show(); f.badgeText:Show()
    else
        f.badge:Hide(); f.badgeText:Hide()
    end

    -- the back: the evidence (see CardBacks.lua)
    local b = f.back
    b.bg:SetColorTexture(base[1] * 0.55, base[2] * 0.55, base[3] * 0.55, 0.98)
    b.crest:SetTexture(icon)
    for _, t in ipairs(b.inner) do t:SetColorTexture(gold[1], gold[2], gold[3], 0.45) end
    b.head:SetText(TS:CardTitle(def, class))
    local blt = UI.LightTint(c)
    b.head:SetTextColor(blt[1], blt[2], blt[3])
    local data = TS:CardBack(card, holder)
    -- (0.45.19) a name cut short on the ribbon is written out in full on the back
    if f.holderFull and holder ~= "group" then table.insert(data.facts, 1, f.holderFull) end
    local subs = { qual.name }
    if lvl then subs[#subs + 1] = "Level " .. lvl end
    if card.s then subs[#subs + 1] = "Shiny" end
    if f.legacy then subs[#subs + 1] = "Legacy" end
    b.sub:SetText(qual.hex .. table.concat(subs, " · ") .. "|r")
    maxLines(b.sub, 2)
    -- the main result: large when it's a number, smaller when it's words (it always stays inside the card)
    b.big:SetText(data.big and (card.c == "repair" and TS.ColorMoney(data.big) or data.big) or "")
    -- (0.44.5) a long phrase ("most damage, most deaths") steps down once more, so it sits on one line
    local bigLen = data.big and #data.big or 0
    b.big:SetFontObject(bigLen > 18 and "GameFontHighlightSmall" or (bigLen > 10 and "GameFontHighlight" or "GameFontHighlightLarge"))
    -- (0.44.6) on a two-column back the columns' totals are the focal figures; the line above them only says how
    -- the card is earned, so it is quieter
    if data.cols then b.big:SetFontObject("GameFontNormalSmall") end
    maxLines(b.big, 2)
    b.unit:SetText(data.unit or "")
    maxLines(b.unit, 2)
    local y = 10 + (b.head:GetStringHeight() or 14) + 2 + (b.sub:GetStringHeight() or 10) + 5
    if data.big then y = y + (b.big:GetStringHeight() or 16) + 1 + (data.unit and (b.unit:GetStringHeight() or 10) or 0) end
    y = y + 6
    -- the room left above the foot and measurement
    b.measure:SetText(data.measure or "")
    b.foot:SetText((card.dn or "") .. (card.d and ((card.dn and " · " or "") .. date("%b %d", card.d)) or "")
        .. ((count and count > 1) and ("  ·  ×" .. count) or ""))
    local bottom = 20 + (b.foot:GetStringHeight() or 10) + 2 + (data.measure and ((b.measure:GetStringHeight() or 0) + 2) or 0)
    b.measure:ClearAllPoints()
    b.measure:SetPoint("BOTTOM", b.foot, "TOP", 0, 2)
    local room = UI.CARD_H - y - bottom
    -- facts (a line or two)
    b.facts:SetText(table.concat(data.facts, "\n"))
    local factsH = (#data.facts > 0) and ((b.facts:GetStringHeight() or 0) + 4) or 0
    -- the breakdown: as many rows as fit, names in class colors, numbers aligned, a small bar for each share
    local maxV = 0
    for _, r in ipairs(data.rows) do if r[2] and r[2] > maxV then maxV = r[2] end end
    local rowH = 12
    -- (0.40) rows can carry their own value text (d[4]: "48.9k · 31%"), which takes more room from the name;
    -- a name that needs two lines gets them, and the rows that fit are counted by their real heights
    local wide = false
    for _, d in ipairs(data.rows) do if d[4] then wide = true end end
    local valueW = wide and 62 or 46
    -- (0.43.3) the value column is as wide as its widest value ("372.8k · 45%"), so a value never wraps; the
    -- name column gives way (a long spell name wraps once, then is cut: "Power Word: Shi...")
    do
        local probe = b.rows[1].value
        for i, d in ipairs(data.rows) do
            if i > MAXROWS then break end
            local txt = d[4] or (d[2] and TS.FormatNumber(d[2]))
            if txt and not d.hdr then
                probe:SetWidth(200)
                probe:SetText(txt)
                local w = math.ceil(probe:GetStringWidth() or 0) + 2
                if w > valueW then valueW = w end
            end
        end
        valueW = math.min(valueW, 78)
    end
    local nameW = 126 - valueW - 4
    local heights, fitRows, used = {}, 0, 0
    -- (0.43) the breakdown's title takes its real height (it may wrap to two lines)
    b.rowsTitle:SetText(data.rowsTitle and ("|cffd8c8a0" .. data.rowsTitle .. "|r") or "")
    maxLines(b.rowsTitle, 2)
    local titleH = data.rowsTitle and math.max(12, (b.rowsTitle:GetStringHeight() or 10) + 2) or 0
    local avail = room - factsH - titleH
    for i, d in ipairs(data.rows) do
        if i > MAXROWS then break end
        local r = b.rows[i]
        r.name:SetWidth(d.hdr and 126 or nameW)
        maxLines(r.name, 2)   -- (0.41) never more than two lines (the full name is in the tooltip)
        r.name:SetText(d[1] or "")
        local h = math.max(rowH, math.min(2 * rowH - 1, (r.name:GetStringHeight() or 10) + 2))
        if used + h > avail then break end
        heights[i], used, fitRows = h, used + h, i
    end
    -- a list label left alone at the bottom with none of its rows says nothing: leave it off
    if fitRows > 0 and data.rows[fitRows].hdr then fitRows = fitRows - 1 end
    -- (0.43.3) the last row carries the "+N more" marker: measure it with the marker, so a marker that pushes the
    -- name onto a second line grows the row instead of drawing over the lines below; if it no longer fits, the
    -- row before it takes the marker
    while fitRows > 0 and #data.rows > fitRows do
        local d, r = data.rows[fitRows], b.rows[fitRows]
        if d.hdr then
            used, fitRows = used - heights[fitRows], fitRows - 1
        else
            r.name:SetWidth(nameW)
            r.name:SetText((d[1] or "") .. "  +" .. (#data.rows - fitRows))
            local h = math.max(rowH, math.min(2 * rowH - 1, (r.name:GetStringHeight() or 10) + 2))
            if used - heights[fitRows] + h <= avail then
                used, heights[fitRows] = used - heights[fitRows] + h, h
                break
            end
            used, fitRows = used - heights[fitRows], fitRows - 1
        end
    end
    b.rowsTitle:ClearAllPoints()
    b.rowsTitle:SetPoint("TOPLEFT", b, "TOPLEFT", 12, -y)
    if fitRows == 0 then b.rowsTitle:SetText("") end
    if fitRows > 0 and data.rowsTitle then y = y + titleH end
    local yy = y
    for i, r in ipairs(b.rows) do
        local d = data.rows[i]
        if d and i <= fitRows then
            local ry = -yy
            yy = yy + heights[i]
            r.value:SetWidth(valueW)
            r.name:ClearAllPoints(); r.name:SetPoint("TOPLEFT", b, "TOPLEFT", 12, ry)
            r.value:ClearAllPoints(); r.value:SetPoint("TOPRIGHT", b, "TOPRIGHT", -12, ry)
            local extra = (i == fitRows and #data.rows > fitRows) and ("  |cff808080+" .. (#data.rows - fitRows) .. "|r") or ""
            if d.hdr then r.name:SetText("|cffffd200" .. d[1] .. "|r")   -- (0.43) a list's label, in gold, no number
            else r.name:SetText((d[3] and TS.ClassColor(d[3]) or "|cffe6dcc8") .. d[1] .. "|r" .. extra) end
            r.value:SetText(d[4] or (d[2] and TS.FormatNumber(d[2])) or "")
            if d[2] and maxV > 0 then
                r.bar:ClearAllPoints()
                r.bar:SetPoint("TOPLEFT", b, "TOPLEFT", 12, ry - heights[i] + 2)
                r.bar:SetWidth(math.max(1, 126 * d[2] / maxV))
                r.bar:SetHeight(1)
                r.bar:SetColorTexture(c[1], c[2], c[3], 0.6)
                r.bar:Show()
            else r.bar:Hide() end
            r.name:Show(); r.value:Show()
        else
            r.name:Hide(); r.value:Hide(); r.bar:Hide()
        end
    end
    if fitRows > 0 then y = yy + 4 end
    -- (0.44) two columns side by side (Glass Cannon): a header, a big figure and up to three name/value pairs each;
    -- every line is one line (clipped, never wrapped), so a value can't run into the next row
    -- (0.44.5) items are whole names (wrapping inside the column) with the figure under each; as many items as
    -- fit above the facts are drawn, the rest are in the tooltip. Nothing is cut into "Blizzard..." any more.
    local colH = 0
    local itemRoom = room - 32 - factsH
    if itemRoom < 24 then itemRoom = room - 32 end
    for k, col in ipairs(b.cols) do
        local d = data.cols and data.cols[k]
        if d then
            col.head:SetText("|cffffd200" .. d.head .. "|r")
            col.big:SetText(d.big or "")
            local function fill(n)
                local lines = {}
                for i = 1, n do
                    local it = d.items[i]
                    lines[#lines + 1] = (it[1] or "")
                    if it[2] and it[2] ~= "" then lines[#lines + 1] = "|cffb0b0b0" .. it[2] .. "|r" end
                end
                if n < #d.items and n > 0 then lines[#lines] = lines[#lines] .. "  |cff808080+" .. (#d.items - n) .. "|r" end
                col.items:SetText(table.concat(lines, "\n"))
                return n > 0 and (col.items:GetStringHeight() or 0) or 0
            end
            local n = #d.items
            local h = fill(n)
            while n > 0 and h > itemRoom do n = n - 1; h = fill(n) end
            col.shownItems = n
            col.head:ClearAllPoints(); col.head:SetPoint("TOPLEFT", b, "TOPLEFT", col.x, -y)
            col.big:ClearAllPoints(); col.big:SetPoint("TOPLEFT", b, "TOPLEFT", col.x, -(y + 12))
            col.items:ClearAllPoints(); col.items:SetPoint("TOPLEFT", b, "TOPLEFT", col.x, -(y + 30))
            col.head:Show(); col.big:Show(); col.items:SetShown(n > 0)
            colH = math.max(colH, 30 + math.ceil(h))
        else col.head:Hide(); col.big:Hide(); col.items:Hide() end
    end
    b.colDiv:SetShown(colH > 0)
    if colH > 0 then
        b.colDiv:ClearAllPoints(); b.colDiv:SetPoint("TOPLEFT", b, "TOPLEFT", 76, -y); b.colDiv:SetSize(1, colH)
        y = y + colH + 4
        room = room - colH - 4
    end
    b.facts:ClearAllPoints()
    b.facts:SetPoint("TOP", b, "TOP", 0, -y)
    b.facts:SetShown(factsH > 0 and factsH <= room)
    if f.flipped and f.lastCard ~= card then f.flipped = false end
    b:SetShown(f.flipped and true or false)
    f.lastCard = card

    f.cardData = card
    f:Show()
end

-- A card shown large, on its own (from the tale's card strip). Click it to turn it over.
local big
function UI.ShowBigCard(card, holder, info)
    if not card then return end
    if not big then
        big = CreateFrame("Frame", "TavernScribeBigCard", UIParent)
        big:SetAllPoints(UIParent)
        big:SetFrameStrata("DIALOG")
        big:EnableMouse(true)
        big.dim = big:CreateTexture(nil, "BACKGROUND")
        big.dim:SetAllPoints()
        big.dim:SetColorTexture(0, 0, 0, 0.55)
        big:SetScript("OnMouseDown", function(self) self:Hide() end)
        big.card = UI.CardFrame(big)
        big.card:SetScale(1.7)
        big.card:SetPoint("CENTER", 0, 10 / 1.7)
        big.hint = UI.Font(big, "GameFontHighlight", "Click the card to turn it over. Click anywhere else (or Esc) to close.", "CENTER")
        big.hint:SetPoint("TOP", big.card, "BOTTOM", 0, -12)
        tinsert(UISpecialFrames, "TavernScribeBigCard")
    end
    big.card.flipped = false
    UI.SetCard(big.card, card, holder, info)
    big:Show()
end
