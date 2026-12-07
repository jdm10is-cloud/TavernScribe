-- TavernScribe: "Options" tab
local ADDON, TS = ...
local UI = TS.UI

local TONES = {
    { text = "Epic", value = "epic" },
    { text = "Epic with a wink", value = "wink" },
    { text = "Tavern tale", value = "tavern" },
}
local SHINY = {
    { text = "1 in 25", value = 25 },
    { text = "1 in 50", value = 50 },
    { text = "1 in 100", value = 100 },
}

local function build(p)
    local s = function() return TS.db.settings end
    local y = -8
    local function header(text)
        local h = UI.Font(p, "GameFontNormalLarge", text, "LEFT")
        h:SetPoint("TOPLEFT", 10, y)
        y = y - 28
    end
    local function check(label, key, tip)
        local c = UI.Check(p, label, function() return s()[key] end, function(v) s()[key] = v end, tip)
        c:SetPoint("TOPLEFT", 10, y)
        y = y - 28
        p.checks = p.checks or {}
        table.insert(p.checks, c)
    end
    header("Tales")
    local tl = UI.Font(p, "GameFontHighlight", "Storytelling tone", "LEFT")
    tl:SetPoint("TOPLEFT", 14, y - 4)
    p.tone = UI.Dropdown(p, 180, function() return TONES end, function() return s().tone end, function(v)
        s().tone = v
        for _, run in pairs(TS.db.runs) do run.story = nil end
        TS:RefreshUI()
    end, "Epic with a wink")
    p.tone:SetPoint("TOPLEFT", 170, y)
    y = y - 34
    check("Tell me in chat when a new tale is written", "storyNotice")
    check("Share guild tales, votes and cards with guildmates who use TavernScribe", "shareGuild",
        "Your own tales (solo and groups of strangers) are never shared with the guild.")
    -- (0.44.7) the minimap button
    p.minimap = UI.Check(p, "Show the minimap button", function() return TS:MinimapButtonShown() end,
        function(v) TS:SetMinimapButtonShown(v) end, "Left-click opens TavernScribe, right-click shows a menu, drag moves it. Also: /ts minimap")
    p.minimap:SetPoint("TOPLEFT", 10, y)
    y = y - 28
    p.checks = p.checks or {}
    table.insert(p.checks, p.minimap)

    header("Adventurers")
    check("Ask me to vote on pugs after a run", "votePopup")
    check("Show what I remember about players in their tooltips", "tooltip")
    check("Remember who I group with outside dungeons", "roads",
        "Time grouped nearby, the zones, and quests turned in together. Kept on this computer only.")
    check("Remember battlegrounds with the people I queued with", "battles",
        "Which battleground, victory or defeat, and their scoreboard. Random teammates are not stored.")
    -- the notice when someone we remember joins: a second column, so the page doesn't run long
    local saveY = y
    y = saveY + 4 * 28 + 28
    local col2 = 520
    local function check2(label, key, tip)
        local c = UI.Check(p, label, function() return s()[key] end, function(v) s()[key] = v end, tip)
        c:SetPoint("TOPLEFT", col2, y)
        y = y - 24
        p.checks = p.checks or {}
        table.insert(p.checks, c)
    end
    local rh = UI.Font(p, "GameFontNormal", "When someone I remember joins my group", "LEFT")
    rh:SetPoint("TOPLEFT", col2, y)
    y = y - 22
    check2("Show a notice (only to me)", "joinNotice", "Never sent to the group or anyone else.")
    check2("Include serious warnings", "recogWarnings")
    check2("Include the well remembered", "recogPositive")
    check2("Include guildmates", "recogGuild", "An Old Companion Returns, for guildmates with many runs together.")
    check2("Show my private note in it", "recogNotes")
    local sty = UI.Font(p, "GameFontHighlightSmall", "Style", "LEFT")
    sty:SetPoint("TOPLEFT", col2 + 4, y - 4)
    p.recogStyle = UI.Dropdown(p, 170, function() return {
        { text = "A notice for each", value = "each" }, { text = "One notice for everyone", value = "combined" },
        { text = "Serious warnings only", value = "warnings" }, { text = "A chat line instead", value = "chat" } } end,
        function() return s().recogStyle end, function(v) s().recogStyle = v end, "A notice for each")
    p.recogStyle:SetPoint("TOPLEFT", col2 + 50, y)
    y = y - 30
    local dl = UI.Font(p, "GameFontHighlightSmall", "Stays for", "LEFT")
    dl:SetPoint("TOPLEFT", col2 + 4, y - 4)
    p.recogDur = UI.Dropdown(p, 120, function() return { { text = "5 seconds", value = 5 }, { text = "8 seconds", value = 8 },
        { text = "12 seconds", value = 12 }, { text = "20 seconds", value = 20 } } end,
        function() return s().recogDuration end, function(v) s().recogDuration = v end, "8 seconds")
    p.recogDur:SetPoint("TOPLEFT", col2 + 70, y)
    y = y - 30
    local dt = UI.Font(p, "GameFontHighlightSmall", "Detail", "LEFT")
    dt:SetPoint("TOPLEFT", col2 + 4, y - 4)
    p.recogDetail = UI.Dropdown(p, 140, function() return { { text = "Compact", value = "compact" }, { text = "Standard", value = "standard" },
        { text = "Detailed", value = "detailed" } } end,
        function() return s().recogDetail end, function(v) s().recogDetail = v end, "Standard")
    p.recogDetail:SetPoint("TOPLEFT", col2 + 70, y)
    y = saveY

    header("Cards")
    local sl = UI.Font(p, "GameFontHighlight", "Shiny chance", "LEFT")
    sl:SetPoint("TOPLEFT", 14, y - 4)
    p.shiny = UI.Dropdown(p, 120, function() return SHINY end, function() return s().shinyChance end, function(v) s().shinyChance = v end, "1 in 50")
    p.shiny:SetPoint("TOPLEFT", 170, y)
    y = y - 34
    check("Experimental card rarity (live testing)", "testThresholds",
        "Performance cards earn their color from how well you did. What it takes is kept a secret, so a new color is a surprise.")
    y = y - 6

    p.meters = UI.Button(p, "Check combat info (/ts meters)", 230, 24, function() TS:RunMetersCheck() end)
    p.meters:SetPoint("TOPLEFT", 10, y)

    local help = UI.Font(p, "GameFontDisableSmall",
        "Damage, healing, interrupts, dispels, potions and big pulls come from the game's built-in damage meter. The check shows what this client gives addons. Fonts, colors and the parchment page are in the Look tab.", "LEFT")
    help:SetPoint("TOPLEFT", p.meters, "BOTTOMLEFT", 2, -8)
    help:SetWidth(470)
    help:SetWordWrap(true)
    p.version = UI.Font(p, "GameFontDisableSmall", "", "LEFT")
    p.version:SetPoint("BOTTOMLEFT", 10, 6)
end

local function refresh(p)
    p.tone:Refresh()
    p.shiny:Refresh()
    if p.recogStyle then p.recogStyle:Refresh(); p.recogDur:Refresh(); p.recogDetail:Refresh() end
    for _, c in ipairs(p.checks or {}) do c:Refresh() end
    local n = 0
    for _ in pairs(TS.db.runs) do n = n + 1 end
    p.version:SetText("TavernScribe " .. TS.version .. " · " .. n .. " tales recorded" ..
        ((_G.GuildWorks and " · GuildWorks found") or ""))
end

TS:RegisterTab({ key = "options", title = "Options", order = 9, build = build, refresh = refresh })
