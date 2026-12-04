-- TavernScribe: "Look" tab - the window theme (or GuildWorks' look), story fonts and the tale's page
local ADDON, TS = ...
local UI = TS.UI

local function setEnabled(w, on)
    if w.SetEnabled then pcall(w.SetEnabled, w, on) end
    if w.EnableMouse then w:EnableMouse(on) end
    w:SetAlpha(on and 1 or 0.45)
end

local SAMPLE_TITLE = "The Fall of Princess Theradras"
local SAMPLE_TEXT = "As the last light faded, the company ventured into the gathering darkness. "
    .. "Deeper in, Razorlash's long rule came to an end. Thewar fell three times. The floor has been thoroughly inspected."

local function build(p)
    local s = function() return TS.db.settings end
    local changed = function() UI.ApplyTheme() end

    ------------------------------------------------------------------
    -- Left: the window
    ------------------------------------------------------------------
    local h1 = UI.Font(p, "GameFontNormalLarge", "Window look", "LEFT")
    h1:SetPoint("TOPLEFT", 10, -8)
    p.match = UI.Check(p, "Match GuildWorks' look", function() return s().matchGuildWorks end, function(v)
        s().matchGuildWorks = v; changed()
    end, "Use the same theme, colors and sizes as GuildWorks. Change them in GuildWorks and TavernScribe follows. "
        .. "(TavernScribe only reads GuildWorks' settings, it never changes them.)")
    p.match:SetPoint("TOPLEFT", 10, -36)
    p.matchNote = UI.Font(p, "GameFontDisableSmall", "", "LEFT")
    p.matchNote:SetPoint("TOPLEFT", 40, -62)
    p.matchNote:SetWidth(360)

    p.rows = {}
    local y = -88
    local function row(label, options, key, default, width)
        local l = UI.Font(p, "GameFontHighlight", label, "LEFT")
        l:SetPoint("TOPLEFT", 14, y - 4)
        local dd = UI.Dropdown(p, width or 200, function() return options end, function() return s()[key] or default end,
            function(v) s()[key] = v; changed() end, "")
        dd:SetPoint("TOPLEFT", 170, y)
        p.rows[#p.rows + 1] = { label = l, dd = dd }
        y = y - 34
        return dd
    end
    row("Theme", UI.THEME_OPTIONS, "theme", "tavern")
    row("Heading color", UI.ACCENT_OPTIONS, "accent", "default")
    row("Border color", UI.BORDER_OPTIONS, "border", "default")
    row("Background", UI.OPACITY_OPTIONS, "bgOpacity", 1)
    row("Text brightness", UI.BRIGHTNESS_OPTIONS, "textBright", "normal")
    row("Text size", UI.TEXT_SIZE_OPTIONS, "textScale", 1)
    row("Window size", UI.SCALE_OPTIONS, "windowScale", 1)
    p.stripes = UI.Check(p, "Striped rows in lists", function() return s().rowStripes end, function(v) s().rowStripes = v; changed() end)
    p.stripes:SetPoint("TOPLEFT", 10, y)
    y = y - 40
    p.lookPanel = UI.Panel(p)
    p.lookPanel:SetPoint("TOPLEFT", 10, y)
    p.lookPanel:SetSize(380, 54)
    p.lookName = UI.Font(p.lookPanel, "GameFontNormalLarge", "", "CENTER")
    p.lookName:SetPoint("CENTER", 0, 6)
    p.lookFrom = UI.Font(p.lookPanel, "GameFontDisableSmall", "", "CENTER")
    p.lookFrom:SetPoint("TOP", p.lookName, "BOTTOM", 0, -3)

    ------------------------------------------------------------------
    -- Right: the tales and the cards
    ------------------------------------------------------------------
    local x = 440
    local h2 = UI.Font(p, "GameFontNormalLarge", "Tales and cards", "LEFT")
    h2:SetPoint("TOPLEFT", x, -8)
    local y2 = -40
    local function row2(label, options, key, default)
        local l = UI.Font(p, "GameFontHighlight", label, "LEFT")
        l:SetPoint("TOPLEFT", x + 4, y2 - 4)
        local dd = UI.Dropdown(p, 200, function() return options end, function() return s()[key] or default end,
            function(v) s()[key] = v; changed() end, "")
        dd:SetPoint("TOPLEFT", x + 150, y2)
        p.rows2 = p.rows2 or {}
        p.rows2[#p.rows2 + 1] = dd
        y2 = y2 - 34
    end
    -- a preset sets both fonts at once; "Custom" when they were picked one by one
    do
        local l = UI.Font(p, "GameFontHighlight", "Font style", "LEFT")
        l:SetPoint("TOPLEFT", x + 4, y2 - 4)
        local list = {}
        for _, pr in ipairs(UI.FONT_PRESETS) do list[#list + 1] = { value = pr.value, text = pr.text } end
        list[#list + 1] = { value = "custom", text = "Custom (your own picks)" }
        local dd = UI.Dropdown(p, 200, function() return list end, function() return UI.CurrentPreset() end, function(v)
            for _, pr in ipairs(UI.FONT_PRESETS) do
                if pr.value == v then s().titleFont, s().storyFont = pr.title, pr.story end
            end
            changed()
        end, "")
        dd:SetPoint("TOPLEFT", x + 150, y2)
        p.rows2 = p.rows2 or {}
        p.rows2[#p.rows2 + 1] = dd
        y2 = y2 - 34
    end
    row2("Story font", UI.STORY_FONTS, "storyFont", "alegreya")
    row2("Title font", UI.TITLE_FONTS, "titleFont", "morpheus")
    row2("Story size", UI.STORY_SIZES, "storySize", 14)
    row2("Page", UI.PAGE_STYLES, "pageStyle", "book")
    row2("Storyteller", UI.NARRATOR_OPTIONS, "narrator", "auto")
    p.colorNames = UI.Check(p, "Names in class colors, bosses in red ink", function() return s().colorNames end, function(v)
        s().colorNames = v; changed()
    end)
    p.colorNames:SetPoint("TOPLEFT", x, y2)
    y2 = y2 - 36

    -- a small preview page
    local prev = CreateFrame("Frame", nil, p, BackdropTemplateMixin and "BackdropTemplate" or nil)
    prev:SetPoint("TOPLEFT", x, y2)
    prev:SetSize(400, 150)
    if prev.SetBackdrop then
        prev:SetBackdrop({ edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 12, insets = { left = 3, right = 3, top = 3, bottom = 3 } })
    end
    prev.paper = prev:CreateTexture(nil, "BACKGROUND")
    prev.paper:SetPoint("TOPLEFT", 3, -3)
    prev.paper:SetPoint("BOTTOMRIGHT", -3, 3)
    prev.title = prev:CreateFontString(nil, "OVERLAY", UI.STORY_FONT.title)
    prev.title:SetPoint("TOP", 0, -12)
    prev.title:SetWidth(380)
    prev.title:SetJustifyH("CENTER")
    prev.rule = UI.Ornament(prev, 180)
    prev.rule:SetPoint("TOP", prev.title, "BOTTOM", 0, -6)
    prev.text = prev:CreateFontString(nil, "OVERLAY", UI.STORY_FONT.body)
    prev.text:SetPoint("TOPLEFT", 16, -60)
    prev.text:SetWidth(368)
    prev.text:SetJustifyH("LEFT")
    prev.text:SetWordWrap(true)
    p.preview = prev
    local hint = UI.Font(p, "GameFontDisableSmall",
        "Morpheus, Friz Quadrata, Skurri and Arial Narrow come with the game; the rest come with TavernScribe (free fonts, see Fonts\\LICENSES.txt). The decorative ones are for titles only: they're tiring to read for long.", "LEFT")
    hint:SetPoint("TOPLEFT", prev, "BOTTOMLEFT", 2, -8)
    hint:SetWidth(400)
    hint:SetWordWrap(true)
end

local function refresh(p)
    local gw = UI.GuildWorksLook()
    local following = UI.FollowingGuildWorks()
    p.match:Refresh()
    setEnabled(p.match, gw ~= nil)
    if not gw then
        p.matchNote:SetText("GuildWorks isn't installed or loaded, so TavernScribe uses its own look below.")
    elseif following then
        p.matchNote:SetText("Following GuildWorks. Change the look in GuildWorks' Appearance tab, or untick this to choose one here.")
    else
        p.matchNote:SetText("Using TavernScribe's own look.")
    end
    for _, r in ipairs(p.rows) do
        r.dd:Refresh()
        setEnabled(r.dd, not following)
        r.label:SetAlpha(following and 0.5 or 1)
    end
    p.stripes:Refresh()
    setEnabled(p.stripes, not following)
    for _, dd in ipairs(p.rows2 or {}) do dd:Refresh() end
    p.colorNames:Refresh()
    p.lookName:SetText(UI.LookName())
    p.lookFrom:SetText(following and "from GuildWorks" or "your TavernScribe look")

    -- preview
    local pc = UI.PageColors()
    local prev = p.preview
    if pc.book then
        prev.paper:SetColorTexture(0.86, 0.78, 0.60, 1)
        if prev.SetBackdropBorderColor then prev:SetBackdropBorderColor(0.45, 0.32, 0.16, 1) end
    else
        local th = UI.Theme()
        local c = th.insetBg or th.bg or { 0.05, 0.04, 0.03, 0.9 }
        prev.paper:SetColorTexture(c[1], c[2], c[3], 0.9)
        local b = th.border or { 0.55, 0.42, 0.22 }
        if prev.SetBackdropBorderColor then prev:SetBackdropBorderColor(b[1], b[2], b[3], 1) end
    end
    prev.title:SetFontObject(UI.STORY_FONT.title)
    prev.title:SetText(SAMPLE_TITLE)
    prev.title:SetTextColor(pc.title[1], pc.title[2], pc.title[3])
    prev.rule:SetColor(pc.rule)
    prev.text:SetFontObject(UI.STORY_FONT.body)
    local text = SAMPLE_TEXT
    if TS.db.settings.colorNames then
        local c = UI.NameColor("MAGE", pc)
        local b = pc.boss
        text = text:gsub("Thewar", string.format("|cff%02x%02x%02xThewar|r", math.floor(c[1] * 255), math.floor(c[2] * 255), math.floor(c[3] * 255)))
        text = text:gsub("Razorlash", string.format("|cff%02x%02x%02xRazorlash|r", math.floor(b[1] * 255), math.floor(b[2] * 255), math.floor(b[3] * 255)))
    end
    prev.text:SetText(text)
    prev.text:SetTextColor(pc.ink[1], pc.ink[2], pc.ink[3])
    for _, fs in ipairs({ prev.text, prev.title }) do
        if fs.SetShadowOffset then if pc.book then fs:SetShadowOffset(0, 0) else fs:SetShadowOffset(1, -1) end end
    end
end

TS:RegisterTab({ key = "look", title = "Look", order = 8, build = build, refresh = refresh })
