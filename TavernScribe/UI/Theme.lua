-- TavernScribe: looks. The same themes, colors and sizes as GuildWorks, and by default it simply
-- follows whatever look GuildWorks is set to (read-only: TavernScribe never changes GuildWorks).
-- Plus storybook fonts and a parchment page for the tales.
local ADDON, TS = ...
local UI = TS.UI

local LOOK_KEYS = { "theme", "accent", "border", "bgOpacity", "textBright", "textScale", "windowScale", "rowStripes" }

function UI.GuildWorksLook()
    local db = _G.GuildWorksDB
    return type(db) == "table" and type(db.settings) == "table" and db.settings or nil
end
function UI.FollowingGuildWorks()
    local s = TS.db and TS.db.settings
    return s and s.matchGuildWorks and UI.GuildWorksLook() ~= nil
end
-- where the look comes from: GuildWorks' settings when following it, else our own
function UI.LookSettings()
    if UI.FollowingGuildWorks() then return UI.GuildWorksLook() end
    return TS.db and TS.db.settings or {}
end

local function theme(t)
    t.popupBg = t.popupBg or (t.bg and { t.bg[1], t.bg[2], t.bg[3], 0.97 })
    t.popupBorder = t.popupBorder or (t.border and { t.border[1], t.border[2], t.border[3], 1 })
    t.desat = t.bg ~= nil
    return t
end
UI.THEMES = {
    tavern = theme { name = "Tavern", -- TavernScribe's own: warm dark wood and candlelight
        bg = { 0.075, 0.058, 0.04, 0.96 }, insetBg = { 0.06, 0.045, 0.03, 0.92 },
        border = { 0.55, 0.42, 0.22 }, button = { 0.70, 0.55, 0.32 },
        accent = { 0.96, 0.82, 0.42 }, text = { 0.95, 0.92, 0.86 }, dim = { 0.80, 0.74, 0.64 } },
    classic = theme { name = "Classic",
        accent = { 1, 0.82, 0 }, text = { 1, 1, 1 }, dim = { 0.78, 0.78, 0.78 },
        popupBg = { 0.05, 0.04, 0.03, 0.95 }, popupBorder = { 0.55, 0.42, 0.18, 1 } },
    dark = theme { name = "Obsidian", -- warm dark stone
        bg = { 0.085, 0.078, 0.07, 0.97 }, insetBg = { 0.045, 0.04, 0.035, 0.92 },
        border = { 0.48, 0.44, 0.38 }, button = { 0.62, 0.57, 0.50 },
        accent = { 0.96, 0.82, 0.42 }, text = { 0.96, 0.95, 0.93 }, dim = { 0.82, 0.79, 0.74 } },
    purple = theme { name = "Shadoweave",
        bg = { 0.085, 0.055, 0.125, 0.97 }, insetBg = { 0.045, 0.028, 0.075, 0.92 },
        border = { 0.55, 0.40, 0.78 }, button = { 0.70, 0.52, 0.95 },
        accent = { 0.86, 0.74, 1 }, text = { 0.97, 0.95, 1 }, dim = { 0.82, 0.78, 0.90 } },
    twilight = theme { name = "Twilight",
        bg = { 0.071, 0.063, 0.165, 0.97 }, insetBg = { 0.039, 0.035, 0.098, 0.92 },
        border = { 0.416, 0.408, 0.69 }, button = { 0.50, 0.49, 0.80 },
        accent = { 0.847, 0.863, 0.96 }, text = { 0.965, 0.953, 1 }, dim = { 0.80, 0.78, 0.886 } },
    midnight = theme { name = "Midnight",
        bg = { 0.045, 0.06, 0.11, 0.97 }, insetBg = { 0.02, 0.03, 0.065, 0.92 },
        border = { 0.40, 0.50, 0.72 }, button = { 0.50, 0.62, 0.88 },
        accent = { 0.72, 0.84, 1 }, text = { 0.95, 0.97, 1 }, dim = { 0.76, 0.80, 0.88 } },
    alliance = theme { name = "Alliance",
        bg = { 0.04, 0.07, 0.14, 0.97 }, insetBg = { 0.02, 0.04, 0.09, 0.92 },
        border = { 0.35, 0.50, 0.85 }, button = { 0.40, 0.55, 0.95 },
        accent = { 1, 0.84, 0.30 }, text = { 0.96, 0.97, 1 }, dim = { 0.78, 0.82, 0.90 } },
    horde = theme { name = "Horde",
        bg = { 0.12, 0.04, 0.035, 0.97 }, insetBg = { 0.07, 0.02, 0.02, 0.92 },
        border = { 0.72, 0.28, 0.20 }, button = { 0.85, 0.35, 0.28 },
        accent = { 1, 0.78, 0.35 }, text = { 1, 0.95, 0.92 }, dim = { 0.88, 0.78, 0.74 } },
    emerald = theme { name = "Emerald Dream",
        bg = { 0.035, 0.09, 0.06, 0.97 }, insetBg = { 0.02, 0.05, 0.035, 0.92 },
        border = { 0.32, 0.62, 0.42 }, button = { 0.40, 0.75, 0.52 },
        accent = { 0.62, 0.95, 0.68 }, text = { 0.94, 1, 0.95 }, dim = { 0.76, 0.86, 0.78 } },
    fel = theme { name = "Felfire",
        bg = { 0.05, 0.06, 0.04, 0.97 }, insetBg = { 0.025, 0.03, 0.02, 0.92 },
        border = { 0.45, 0.75, 0.15 }, button = { 0.50, 0.85, 0.20 },
        accent = { 0.65, 1, 0.25 }, text = { 0.95, 1, 0.92 }, dim = { 0.78, 0.85, 0.72 } },
    frost = theme { name = "Winterspring",
        bg = { 0.06, 0.08, 0.10, 0.97 }, insetBg = { 0.03, 0.045, 0.06, 0.92 },
        border = { 0.50, 0.72, 0.85 }, button = { 0.58, 0.80, 0.95 },
        accent = { 0.65, 0.92, 1 }, text = { 0.95, 0.99, 1 }, dim = { 0.78, 0.86, 0.90 } },
    ironforge = theme { name = "Ironforge",
        bg = { 0.07, 0.07, 0.075, 0.97 }, insetBg = { 0.035, 0.035, 0.04, 0.92 },
        border = { 0.66, 0.48, 0.30 }, button = { 0.72, 0.55, 0.36 },
        accent = { 0.86, 0.66, 0.40 }, text = { 0.96, 0.95, 0.93 }, dim = { 0.80, 0.78, 0.75 } },
    darnassus = theme { name = "Darnassus",
        bg = { 0.03, 0.08, 0.10, 0.97 }, insetBg = { 0.015, 0.045, 0.06, 0.92 },
        border = { 0.30, 0.62, 0.66 }, button = { 0.36, 0.70, 0.74 },
        accent = { 0.62, 0.92, 0.90 }, text = { 0.94, 0.99, 1 }, dim = { 0.74, 0.85, 0.86 } },
    blackrock = theme { name = "Blackrock",
        bg = { 0.07, 0.05, 0.045, 0.97 }, insetBg = { 0.04, 0.025, 0.02, 0.92 },
        border = { 0.75, 0.30, 0.15 }, button = { 0.82, 0.38, 0.20 },
        accent = { 1, 0.55, 0.25 }, text = { 1, 0.95, 0.92 }, dim = { 0.85, 0.76, 0.70 } },
    contrast = theme { name = "High Contrast",
        bg = { 0, 0, 0, 1 }, insetBg = { 0, 0, 0, 1 },
        border = { 0.85, 0.85, 0.85 }, button = { 0.80, 0.80, 0.80 },
        accent = { 1, 0.90, 0.10 }, text = { 1, 1, 1 }, dim = { 0.92, 0.92, 0.92 } },
}

local function myClass()
    if not UnitClass then return nil end
    local localized, class = UnitClass("player")
    local c = class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
    return localized, c and { c.r, c.g, c.b } or { 0.6, 0.6, 0.6 }
end

-- "Class color": a dark theme tinted with the current character's class color
local function classTheme()
    local cname, c = myClass()
    local r, g, b = c[1], c[2], c[3]
    local function mix(k, base) return { base + r * k, base + g * k, base + b * k } end
    local bg, ins, soft = mix(0.10, 0.03), mix(0.05, 0.015), mix(0.25, 0.72)
    return theme { name = (cname or "Class") .. "'s Banner",
        bg = { bg[1], bg[2], bg[3], 0.97 }, insetBg = { ins[1], ins[2], ins[3], 0.92 },
        border = { r * 0.8, g * 0.8, b * 0.8 }, button = { r * 0.9, g * 0.9, b * 0.9 },
        accent = { r, g, b }, text = { 0.96, 0.96, 0.96 },
        dim = { math.min(1, soft[1]), math.min(1, soft[2]), math.min(1, soft[3]) } }
end

UI.THEME_OPTIONS = {
    { text = "Tavern (TavernScribe)", value = "tavern" },
    { text = "Classic (Blizzard)", value = "classic" },
    { text = "Obsidian", value = "dark" },
    { text = "Shadoweave", value = "purple" },
    { text = "Twilight", value = "twilight" },
    { text = "Midnight", value = "midnight" },
    { text = "Alliance", value = "alliance" },
    { text = "Horde", value = "horde" },
    { text = "Emerald Dream", value = "emerald" },
    { text = "Felfire", value = "fel" },
    { text = "Winterspring", value = "frost" },
    { text = "Ironforge", value = "ironforge" },
    { text = "Darnassus", value = "darnassus" },
    { text = "Blackrock", value = "blackrock" },
    { text = "Class color", value = "class" },
    { text = "High contrast", value = "contrast" },
}

-- Heading and border colors, each with the word it adds to the look's name
UI.COLORS = {
    { value = "gold",     text = "Gold",             word = "Gilded",      color = { 1, 0.82, 0 } },
    { value = "silver",   text = "Moonlight silver", word = "Moonlit",     color = { 0.847, 0.863, 0.96 } },
    { value = "bronze",   text = "Bronze",           word = "Bronzed",     color = { 0.824, 0.604, 0.361 } },
    { value = "rosegold", text = "Rose gold",        word = "Rosy",        color = { 0.906, 0.706, 0.627 } },
    { value = "copper",   text = "Copper",           word = "Burnished",   color = { 0.85, 0.50, 0.32 } },
    { value = "lavender", text = "Lavender",         word = "Dreaming",    color = { 0.80, 0.70, 1 } },
    { value = "frost",    text = "Frost blue",       word = "Frozen",      color = { 0.65, 0.90, 1 } },
    { value = "fel",      text = "Fel green",        word = "Fel-touched", color = { 0.65, 1, 0.25 } },
    { value = "emerald",  text = "Emerald",          word = "Verdant",     color = { 0.45, 0.90, 0.55 } },
    { value = "arcane",   text = "Arcane",           word = "Arcane",      color = { 0.95, 0.55, 0.95 } },
    { value = "ember",    text = "Ember",            word = "Smoldering",  color = { 1, 0.55, 0.20 } },
    { value = "ivory",    text = "Ivory",            word = "Pale",        color = { 1, 0.96, 0.86 } },
    { value = "white",    text = "White",            word = "Radiant",     color = { 1, 1, 1 } },
    { value = "class",    text = "Class color",      word = nil },
}
local COLOR = {}
for _, c in ipairs(UI.COLORS) do COLOR[c.value] = c end

local function colorOptions(defaultText)
    local o = { { text = defaultText, value = "default" } }
    for _, c in ipairs(UI.COLORS) do o[#o + 1] = { text = c.text, value = c.value } end
    return o
end
UI.ACCENT_OPTIONS = colorOptions("Theme default")
UI.BORDER_OPTIONS = colorOptions("Theme default")

local function pickColor(key)
    if not key or key == "default" then return nil end
    if key == "class" then return select(2, myClass()) end
    return COLOR[key] and COLOR[key].color
end

UI.BRIGHTNESS_OPTIONS = {
    { text = "Soft", value = "soft" },
    { text = "Normal", value = "normal" },
    { text = "Bright", value = "bright" },
}
UI.OPACITY_OPTIONS = {
    { text = "Solid", value = 1 },
    { text = "90%", value = 0.9 },
    { text = "75%", value = 0.75 },
    { text = "60%", value = 0.6 },
}
UI.TEXT_SIZE_OPTIONS = {
    { text = "Normal", value = 1 },
    { text = "Large", value = 1.15 },
    { text = "Larger", value = 1.3 },
}
UI.SCALE_OPTIONS = {
    { text = "80%", value = 0.8 },
    { text = "90%", value = 0.9 },
    { text = "100%", value = 1 },
    { text = "110%", value = 1.1 },
    { text = "125%", value = 1.25 },
}

-- Special names for some combinations of theme and heading color
local SPECIAL = {
    ["fel+fel"] = "Legion's Fury",
    ["frost+frost"] = "Frostsaber's Den",
    ["blackrock+ember"] = "Molten Core",
    ["twilight+arcane"] = "Twilight's Hammer",
    ["ironforge+gold"] = "The Great Forge",
    ["darnassus+silver"] = "Elune's Light",
    ["emerald+emerald"] = "The Dreaming",
    ["horde+ember"] = "Blood and Thunder",
    ["alliance+gold"] = "For the Alliance",
    ["purple+arcane"] = "Shadow and Flame",
    ["class+class"] = "True %s",
}

-- "Moonlit Twilight", "Mage's Obsidian", "Molten Core"...
function UI.LookName()
    local s = UI.LookSettings()
    local tkey, akey = s.theme or "tavern", s.accent or "default"
    local base = (tkey == "class" and classTheme()) or UI.THEMES[tkey] or UI.THEMES.tavern
    local special = SPECIAL[tkey .. "+" .. akey]
    local cname = myClass()
    if special then return (special:gsub("%%s", cname or "Hero")), true end
    if akey == "default" then return base.name end
    local word = (akey == "class") and ((cname or "Hero") .. "'s") or (COLOR[akey] and COLOR[akey].word)
    if not word then return base.name end
    return word .. " " .. base.name
end

function UI.Theme()
    local s = UI.LookSettings()
    local key = s.theme or "tavern"
    local base = (key == "class" and classTheme()) or UI.THEMES[key] or UI.THEMES.tavern
    local th = {}
    for k, v in pairs(base) do th[k] = v end
    local op = tonumber(s.bgOpacity) or 1
    if th.bg and op < 1 then
        th.bg = { th.bg[1], th.bg[2], th.bg[3], (th.bg[4] or 1) * op }
        th.insetBg = th.insetBg and { th.insetBg[1], th.insetBg[2], th.insetBg[3], (th.insetBg[4] or 1) * op }
    end
    local accent = pickColor(s.accent)
    if accent then th.accent = accent end
    local border = pickColor(s.border)
    if border then
        th.border = { border[1] * 0.85, border[2] * 0.85, border[3] * 0.85 }
        th.button = { border[1] * 0.95, border[2] * 0.95, border[3] * 0.95 }
        th.popupBorder = { border[1], border[2], border[3], 1 }
        th.desat = true
    end
    local b = s.textBright or "normal"
    if b == "soft" then
        th.text = { th.text[1] * 0.9, th.text[2] * 0.9, th.text[3] * 0.9 }
        th.dim = { th.dim[1] * 0.85, th.dim[2] * 0.85, th.dim[3] * 0.85 }
    elseif b == "bright" then
        th.text = { 1, 1, 1 }
        th.dim = { (th.dim[1] + 1) / 2, (th.dim[2] + 1) / 2, (th.dim[3] + 1) / 2 }
    end
    return th, key
end


------------------------------------------------------------------------
-- Window fonts: our own copies of Blizzard's, colored and sized by the look
------------------------------------------------------------------------
local FONTS = {
    GameFontHighlightSmall = { "TavernScribeFontSmall",       11, "text" },
    GameFontDisableSmall   = { "TavernScribeFontDim",         11, "dim" },
    GameFontDisable        = { "TavernScribeFontDimLarge",    12, "dim" },
    GameFontHighlight      = { "TavernScribeFontText",        13, "text" },
    GameFontNormal         = { "TavernScribeFontAccent",      13, "accent" },
    GameFontNormalSmall    = { "TavernScribeFontAccentSmall", 11, "accent" },
    GameFontNormalLarge    = { "TavernScribeFontAccentLarge", 16, "accent" },
}
UI.fontMap = {}
if CreateFont then
    for template, f in pairs(FONTS) do
        local base = _G[template]
        if base then
            local obj = _G[f[1]] or CreateFont(f[1])
            if obj.CopyFontObject then obj:CopyFontObject(base) end
            UI.fontMap[template] = f[1]
        end
    end
end
local plainFont = UI.Font
function UI.Font(parent, template, text, justify)
    return plainFont(parent, UI.fontMap[template or "GameFontHighlightSmall"] or template, text, justify)
end

------------------------------------------------------------------------
-- Fonts: the game's own, and the ones TavernScribe brings (Fonts folder, SIL Open Font License)
------------------------------------------------------------------------
local OWN = "Interface\\AddOns\\TavernScribe\\Fonts\\"
local FONTS = {
    -- reading fonts (with an italic for quotes)
    alegreya  = { text = "Alegreya (old chronicle)",        path = OWN .. "Alegreya-Regular.ttf",      italic = OWN .. "Alegreya-Italic.ttf", read = true },
    imfell    = { text = "IM Fell English (manuscript)",    path = OWN .. "IMFellEnglish-Regular.ttf", italic = OWN .. "IMFellEnglish-Italic.ttf", read = true },
    garamond  = { text = "EB Garamond (fantasy novel)",     path = OWN .. "EBGaramond-Regular.ttf",    italic = OWN .. "EBGaramond-Italic.ttf", read = true },
    vollkorn  = { text = "Vollkorn (rustic)",               path = OWN .. "Vollkorn-Regular.ttf",      italic = OWN .. "Vollkorn-Italic.ttf", read = true },
    crimson   = { text = "Crimson Pro (refined)",           path = OWN .. "CrimsonPro-Regular.ttf",    italic = OWN .. "CrimsonPro-Italic.ttf", read = true },
    lora      = { text = "Lora (clean)",                    path = OWN .. "Lora-Regular.ttf",          italic = OWN .. "Lora-Italic.ttf", read = true },
    -- title fonts
    cinzel    = { text = "Cinzel (heroic)",                 path = OWN .. "Cinzel-Regular.ttf" },
    cinzeldec = { text = "Cinzel Decorative (majestic)",    path = OWN .. "CinzelDecorative-Regular.ttf" },
    uncial    = { text = "Uncial Antiqua (mystical)",       path = OWN .. "UncialAntiqua-Regular.ttf" },
    medieval  = { text = "MedievalSharp (rustic medieval)", path = OWN .. "MedievalSharp-Regular.ttf" },
    almendra  = { text = "Almendra (calligraphic)",         path = OWN .. "Almendra-Regular.ttf" },
    -- the game's
    morpheus  = { text = "Morpheus (Warcraft storybook)",   path = "Fonts\\MORPHEUS.TTF", game = true },
    friz      = { text = "Friz Quadrata (game font)",       path = "Fonts\\FRIZQT__.TTF", game = true, read = true },
    skurri    = { text = "Skurri (carved runes)",           path = "Fonts\\SKURRI.TTF", game = true },
    arialn    = { text = "Arial Narrow (plain)",            path = "Fonts\\ARIALN.TTF", game = true, read = true },
}
UI.FONTS = FONTS
local function opts(keys)
    local t = {}
    for _, k in ipairs(keys) do t[#t + 1] = { value = k, text = FONTS[k].text } end
    return t
end
-- the story menu has the reading fonts; the title menu has all of them
UI.STORY_FONTS = opts({ "alegreya", "imfell", "garamond", "vollkorn", "crimson", "lora", "morpheus", "friz", "arialn" })
UI.TITLE_FONTS = opts({ "morpheus", "cinzel", "cinzeldec", "uncial", "medieval", "almendra", "skurri",
    "alegreya", "imfell", "garamond", "vollkorn", "crimson", "lora", "friz", "arialn" })
-- one pick sets both
UI.FONT_PRESETS = {
    { value = "warcraft",   text = "Warcraft-inspired",    title = "morpheus",  story = "alegreya" },
    { value = "chronicle",  text = "Ancient chronicle",    title = "cinzeldec", story = "alegreya" },
    { value = "manuscript", text = "Weathered manuscript", title = "uncial",    story = "imfell" },
    { value = "tavern",     text = "Rustic tavern",        title = "almendra",  story = "vollkorn" },
    { value = "novel",      text = "Epic fantasy novel",   title = "cinzel",    story = "garamond" },
}
function UI.CurrentPreset()
    local s = TS.db and TS.db.settings or {}
    for _, p in ipairs(UI.FONT_PRESETS) do
        if p.title == (s.titleFont or "morpheus") and p.story == (s.storyFont or "alegreya") then return p.value end
    end
    return "custom"
end
local FONT_PATH, ITALIC_PATH = {}, {}
for k, f in pairs(FONTS) do FONT_PATH[k] = f.path; ITALIC_PATH[k] = f.italic or f.path end
UI.STORY_SIZES = {
    { text = "Small", value = 12 }, { text = "Normal", value = 14 }, { text = "Large", value = 16 }, { text = "Larger", value = 18 },
}
UI.NARRATOR_OPTIONS = {
    { text = "Let the tavern decide", value = "auto" },
    { text = "Quest givers when possible", value = "questgivers" },
    { text = "Innkeepers only", value = "innkeepers" },
}
UI.PAGE_STYLES = {
    { text = "Parchment page", value = "book" },
    { text = "Window colors", value = "theme" },
}

-- Named font objects for the tales and the cards
-- { font object, which font setting, size relative to the story size, or a fixed size (cards never change size) }
local STORY = {
    body    = { "TavernScribeStoryBody",  "storyFont", 1 },
    title   = { "TavernScribeStoryTitle", "titleFont", 1.55 },
    sub     = { "TavernScribeStorySub",   "storyFont", 0.8 },
    italic  = { "TavernScribeStoryItalic", "storyFont", 0.95, nil, true }, -- a narrator's stage direction
    cap     = { "TavernScribeDropCap",    "titleFont", 3.0 },
    card    = { "TavernScribeCardTitle",  "titleFont", nil, 13 },
    cardSm  = { "TavernScribeCardSmall",  "storyFont", nil, 11, true },   -- quotes: the story font's italic
    cardTiny = { "TavernScribeCardTiny",  "storyFont", nil, 9, true },
}
for _, f in pairs(STORY) do
    if CreateFont and not _G[f[1]] then
        local obj = CreateFont(f[1])
        if obj.CopyFontObject and GameFontHighlight then obj:CopyFontObject(GameFontHighlight) end
    end
end
UI.STORY_FONT = {}
for k, f in pairs(STORY) do UI.STORY_FONT[k] = f[1] end

local function setStoryFonts()
    local s = TS.db and TS.db.settings or {}
    local size = tonumber(s.storySize) or 14
    for _, f in pairs(STORY) do
        local obj = _G[f[1]]
        if obj and obj.SetFont then
            local key = s[f[2]] or (f[2] == "storyFont" and "alegreya" or "morpheus")
            local path = (f[5] and ITALIC_PATH[key]) or FONT_PATH[key] or FONT_PATH.morpheus
            local px = f[4] or math.floor(size * f[3] + 0.5)
            local ok, set = pcall(obj.SetFont, obj, path, px, "")
            if not ok or set == false then pcall(obj.SetFont, obj, FONT_PATH.friz, px, "") end
        end
    end
end

-- Class colors chosen to read well on parchment (the usual ones are made for dark backgrounds)
UI.PARCHMENT_CLASS = {
    WARRIOR = { 0.47, 0.28, 0.06 },  -- deep bronze
    DRUID   = { 0.80, 0.34, 0.00 },  -- burnt orange
    ROGUE   = { 0.55, 0.43, 0.00 },  -- dark gold
    PRIEST  = { 0.25, 0.31, 0.42 },  -- slate
    PALADIN = { 0.74, 0.22, 0.46 },  -- deep rose
    HUNTER  = { 0.16, 0.40, 0.08 },  -- forest green
    WARLOCK = { 0.42, 0.22, 0.68 },  -- royal purple
    MAGE    = { 0.04, 0.40, 0.60 },  -- deep sky
    SHAMAN  = { 0.00, 0.32, 0.72 },  -- deep sea
}
function UI.NameColor(class, pc)
    if pc and pc.book and UI.PARCHMENT_CLASS[class or ""] then return UI.PARCHMENT_CLASS[class] end
    local c = class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
    if not c then return pc and pc.ink or { 1, 1, 1 } end
    return { c.r, c.g, c.b }
end

-- Page colors: ink on parchment, or the window's own colors
function UI.PageColors()
    local s = TS.db and TS.db.settings or {}
    local th = UI.Theme()
    if (s.pageStyle or "book") == "book" then
        return { book = true, ink = { 0.09, 0.05, 0.02 }, title = { 0.30, 0.12, 0.01 }, sub = { 0.24, 0.17, 0.09 },
            boss = { 0.62, 0.00, 0.06 }, cap = { 0.50, 0.24, 0.00 }, rule = { 0.36, 0.24, 0.10 }, nameDim = 0.6 }
    end
    -- the telling in a soft parchment tone, so names (a priest's pure white among them) stand out from it
    local t = th.text or { 1, 1, 1 }
    local ink = { t[1] * 0.86, t[2] * 0.82, t[3] * 0.72 }
    return { book = false, ink = ink, title = th.accent, sub = th.dim, boss = { 1, 0.45, 0.35 },
        cap = th.accent, rule = th.border or th.accent, nameDim = 1 }
end

local function applyFonts(th)
    local s = UI.LookSettings()
    local scale = tonumber(s.textScale) or 1
    for template, f in pairs(FONTS) do
        local obj, base = _G[f[1]], _G[template]
        if obj and base and obj.SetFont and base.GetFont then
            local path, _, flags = base:GetFont()
            if path then obj:SetFont(path, math.floor(f[2] * scale + 0.5), flags or "") end
            local c = th[f[3]]
            if c and obj.SetTextColor then obj:SetTextColor(c[1], c[2], c[3]) end
        end
    end
    setStoryFonts()
end

------------------------------------------------------------------------
-- Skinning: windows, panels, buttons, tabs and popups register themselves
------------------------------------------------------------------------
local skinned = { frame = {}, panel = {}, button = {}, tab = {}, popup = {} }

local function part(w, key)
    local v = rawget(w, key)
    if v == nil then local ok, x = pcall(function() return w[key] end); if ok then v = x end end
    return type(v) == "table" and v or nil
end
local function textures(frame, fn)
    if type(frame) ~= "table" or not frame.GetRegions then return end
    for _, r in ipairs({ frame:GetRegions() }) do
        if r and r.GetObjectType and r:GetObjectType() == "Texture" then fn(r) end
    end
end
local function tint(tex, color, desat)
    if not tex then return end
    if tex.SetDesaturated then tex:SetDesaturated(desat and true or false) end
    if tex.SetVertexColor then
        if color then tex:SetVertexColor(color[1], color[2], color[3]) else tex:SetVertexColor(1, 1, 1) end
    end
end

local apply = {}
function apply.frame(f, th)
    if not f.tsBg then
        f.tsBg = f:CreateTexture(nil, "BACKGROUND", nil, 2)
        f.tsBg:SetPoint("TOPLEFT", 3, -21)
        f.tsBg:SetPoint("BOTTOMRIGHT", -3, 3)
    end
    if th.bg then f.tsBg:SetColorTexture(th.bg[1], th.bg[2], th.bg[3], th.bg[4] or 1); f.tsBg:Show() else f.tsBg:Hide() end
    textures(part(f, "NineSlice"), function(t) tint(t, th.border, th.desat) end)
    local streaks = part(f, "TopTileStreaks")
    if streaks then streaks:SetShown(th.bg == nil) end
    local tc = part(f, "TitleContainer")
    local title = part(f, "TitleText") or (tc and part(tc, "TitleText"))
    if title and title.SetTextColor then title:SetTextColor(th.accent[1], th.accent[2], th.accent[3]) end
end
function apply.panel(f, th)
    if not f.SetBackdropColor then return end
    local c = th.insetBg or { 0.02, 0.02, 0.02, 0.55 }
    f:SetBackdropColor(c[1], c[2], c[3], c[4] or 0.9)
    local b = th.border or { 0.55, 0.42, 0.22 }
    if f.SetBackdropBorderColor then f:SetBackdropBorderColor(b[1], b[2], b[3], 1) end
end
function apply.button(b, th)
    for _, k in ipairs({ "Left", "Middle", "Right" }) do tint(part(b, k), th.button, th.desat) end
end
function apply.tab(t, th)
    textures(t, function(tex) tint(tex, th.button, th.desat) end)
end
function apply.popup(f, th)
    if f.SetBackdropColor and th.popupBg then
        f:SetBackdropColor(unpack(th.popupBg))
        if f.SetBackdropBorderColor and th.popupBorder then f:SetBackdropBorderColor(unpack(th.popupBorder)) end
    end
end

function UI.Skin(widget, kind)
    if not widget or not apply[kind] then return widget end
    skinned[kind][#skinned[kind] + 1] = widget
    local ok, err = pcall(apply[kind], widget, UI.Theme())
    if not ok then TS.Debug("skin " .. kind .. ": " .. tostring(err)) end
    return widget
end

function UI.ApplyTheme()
    if not TS.db then return end
    local th = UI.Theme()
    applyFonts(th)
    local s = UI.LookSettings()
    UI.accentColor = th.accent
    UI.rowStripes = s.rowStripes and true or false
    local scale = tonumber(s.windowScale) or 1
    for _, f in ipairs(skinned.frame) do
        if f.GetParent and f:GetParent() == UIParent and f.SetScale then f:SetScale(scale) end
    end
    for kind, list in pairs(skinned) do
        for _, w in ipairs(list) do pcall(apply[kind], w, th) end
    end
    TS:Fire("LOOK_CHANGED")
    TS:RefreshUI()
end

-- When GuildWorks changes its look, follow along (a quiet listener; GuildWorks is untouched)
local hooked = false
local function hookGuildWorks()
    if hooked then return end
    local gw = _G.GuildWorks
    if gw and gw.UI and type(gw.UI.ApplyTheme) == "function" and hooksecurefunc then
        hooked = true
        hooksecurefunc(gw.UI, "ApplyTheme", function()
            if UI.FollowingGuildWorks() then pcall(UI.ApplyTheme) end
        end)
    end
end
TS:RegisterEvent("ADDON_LOADED", function(self, name)
    if name == ADDON or name == "GuildWorks" then hookGuildWorks(); pcall(UI.ApplyTheme) end
end)
TS:RegisterEvent("PLAYER_LOGIN", function() hookGuildWorks(); pcall(UI.ApplyTheme) end)
