-- TavernScribe: Another Telling. Ask for a run to be told again: by another narrator, about someone else,
-- through a card or a guild vote, in another form, spirit or length. Every choice can stay automatic.
-- The choices change how the run is told, never what happened. The First Telling is never changed.
local ADDON, TS = ...
local UI = TS.UI

local frame
local choice = {}
local currentRun

local AUTO = "__auto"

-- (0.45) how each voice talks, shown under the voice and on hover
local VOICE_NOTES = {
    gryshka = "A warm innkeeper who counts who made it back before she pours.",
    allison = "Stormwind's innkeeper, telling it between rounds.",
    thrall = "A solemn Warchief who remembers how the company stood together.",
    thrallRFC = "A solemn Warchief who remembers how the company stood together.",
    neeru = "Silken praise from a man who'd prefer to brief the Warchief himself.",
    rahauro = "A measured report for Magatha, with the losses read aloud first.",
    nara = "A gentle dreamer who listens for what the wounded land needs.",
    hadrec = "A clipped field report that remembers every missing Deathstalker.",
    dalar = "A dry scholar with little patience for what Arugal called research.",
    jeneu = "Hears distress in the elements and speaks as though it can't wait.",
    nogg = "A tinkerer who'll praise a clever machine while it's still leaking poison.",
    stonespire = "An elder who remembers walking the Barrens when the ground was sacred.",
    varimathras = "A courtly sneer from a dreadlord already calculating what he gained.",
    brownell = "A grim tally of how many recruits the Scourge lost that day.",
    mossmeld = "A cheerful forager who'd put a good mushroom ahead of a titan relic.",
    vark = "A blunt old fighter who takes it personally when a grove stops growing.",
    uthelnay = "A sly eye for crystals and a good story about how they came to hand.",
    felzerul = "A swamp watcher who wonders aloud what the promise of eternity costs.",
    galamav = "A battle report frank enough to say how close the war came to being lost.",
    goretooth = "A commander with a list of names and a voice made for crossing them off.",
    derrington = "A weary commander who measures each victory by what the Bulwark can hold.",
    dithers = "Cheerfully appraises what can be bottled from a dreadful expedition.",
    nalpak = "A cavern watcher who still hears old friends in the beasts below.",
    cavindra = "A soft, urgent voice that keeps coming back to her missing brother.",
    tranrek = "A grinning dealmaker who tells dungeon stories like investment pitches.",
    gryan = "A Westfall commander who weighs each run like a patrol report.",
    gershala = "A night elf scholar who writes down what the deep water gave up.",
    mekkatorque = "Gnomish pluck, told like a proud little anthem.",
    raleigh = "A devout chronicler who sets each deed against the Scarlet fall from grace.",
    benedictus = "A grave, patient archbishop who records it all with a priest's care.",
    stormpike = "A dwarf prospector who writes it up like a find from a dig.",
    talendria = "A watchful chronicler who remembers what the land has lost.",
    marandis = "A quiet keeper who speaks of the earth's hurts and who came to mend them.",
    brohann = "A blunt dwarf who judges a run by who stood their ground.",
    magni = "A king's telling: big-hearted, proud and meant for the halls of Ironforge.",
    maxwell = "A plainspoken marshal who gives it to you as a war report.",
    valorfist = "A commander who counts every soldier the Scourge didn't get.",
    zaruk = "A Hammerfall hand who doesn't act on rumors, and counts who came back.",
    voidglare = "A scholar at Tarren Mill who'd rather be back at his research, and keeps glancing at Dalaran.",
    faranell = "The apothecary, relishing every specimen you carried home.",
    kristof = "A road-weary deathguard who expects the next horror to rise soon.",
    eitrigg = "An old orc who checks on his soldiers first, then asks what was learned.",
    mayena = "An earnest crystal student with more questions after every answer.",
    bashana = "A quiet listener to old stone, sure there is more under it.",
    melisara = "A cold Forsaken voice who lets Dalaran wonder who did its work.",
    kromrosh = "A hard orc who wants the enemy to get the message. Lok'tar.",
    borstan = "A Drag cook who hears every kill as a new recipe.",
    kinweelay = "A jungle mystic reading the signs from Grom'gol.",
    afadra = "An Ironforge historian setting down what happened in the Hall of Thanes.",
    jacques = "A Southshore envoy who passes it on like the news of the day.",
    amberhall = "A Farholde historian writing it up for the keep's records.",
    whelgar = "A prospector who tells it over the noise of the dig.",
    farsen = "An earthseer who asks the stone what the company woke.",
    trangul = "A Rog'mar mystic who speaks of omens as much as deeds.",
    dagrosh = "A Riverglades orc with a soldier's short account.",
    rageroar = "A Timbermaw gatekeeper at Timbermaw Hold who judges who came back through.",
    mccleary = "A marsh talker who tells it the way he heard it.",
    thelwater = "The Stockade's warden, telling it like a report on his own prisoners.",
    timear = "A Dalaran archmage who files the deed among older ones.",
    bearwalker = "A druid of Darnassus who weighs what the wild gained.",
    muln = "A Sunwatcher mystic who listens to the land before he speaks.",
    shaw = "Stormwind's spymaster, giving nothing away he doesn't have to.",
    ulka = "A sergeant on Alcaz who keeps it short and counts heads.",
    brant = "A Farholde soldier's account of who held the line.",
    andromath = "A Stormwind sorcerer who records it for the Sanctum.",
    dibbs = "A Southshore loremaster who can't resist adding the history.",
    krazek = "A Booty Bay goblin who trades this story for the next one.",
    modera = "An archmage's image, speaking calmly from outside her own city.",
    magniThanes = "A king's telling for his own thanes: proud and full of kin.",
    truman = "A captain's report from the ruins, losses and all.",
    jonathan = "A general's measured account, fit for Stormwind's ranks.",
    magellas = "An explorer who files the run beside his finds.",
    thorius = "A curator who describes the deed like a new exhibit.",
}
TS.VOICE_NOTES = VOICE_NOTES
local function voiceNote() return VOICE_NOTES[choice.narrator or ""] or "The scribe picks a voice that fits the run." end
local function opt(list, autoText)
    local out = { { value = AUTO, text = autoText } }
    for _, o in ipairs(list or {}) do out[#out + 1] = o end
    return out
end

local function build()
    local f = CreateFrame("Frame", "TavernScribeTellingFrame", UIParent, "ButtonFrameTemplate")
    f:SetSize(380, 450)
    f:SetPoint("CENTER", 300, 40)
    f:SetFrameStrata("DIALOG")
    f:SetToplevel(true)
    f:EnableMouse(true)
    f:SetMovable(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", f.StopMovingOrSizing)
    if ButtonFrameTemplate_HidePortrait then pcall(ButtonFrameTemplate_HidePortrait, f) end
    if f.Inset then f.Inset:Hide() end
    if f.SetTitle then f:SetTitle("Another Telling") end
    tinsert(UISpecialFrames, "TavernScribeTellingFrame")
    if UI.Skin then UI.Skin(f, "frame") end
    f.sub = UI.Font(f, "GameFontDisableSmall", "", "CENTER")
    f.sub:SetPoint("TOP", 0, -30)
    f.sub:SetWidth(350)
    f.rows = {}
    local y = -52
    local function row(key, label, tip)
        local l = UI.Font(f, "GameFontNormal", label, "LEFT")
        l:SetPoint("TOPLEFT", 16, y)
        local dd = UI.Dropdown(f, 200, function() return f.lists[key] or { { value = AUTO, text = "Automatic" } } end,
            function() return choice[key] or AUTO end,
            function(v) choice[key] = (v ~= AUTO) and v or nil; if key == "narrator" and f.voiceNote then f.voiceNote:SetText(voiceNote()) end; if f.rows[key].Refresh then f.rows[key]:Refresh() end end, "Automatic")
        dd:SetPoint("TOPLEFT", 160, y + 4)
        f.rows[key] = dd
        if key == "narrator" then
            dd:SetWidth(158)
            dd:ClearAllPoints()
            dd:SetPoint("TOPLEFT", 181, y + 4)
            local function hover(w)
                w:HookScript("OnEnter", function(self)
                    GameTooltip:SetOwner(self, "ANCHOR_RIGHT"); GameTooltip:SetText(label); GameTooltip:AddLine(voiceNote(), 1, 1, 1, true); GameTooltip:Show()
                end)
                w:HookScript("OnLeave", function() GameTooltip:Hide() end)
            end
            f.voiceNote = UI.Font(f, "GameFontDisableSmall", voiceNote(), "LEFT")
            f.voiceNote:SetPoint("TOPLEFT", 16, y - 22)
            f.voiceNote:SetWidth(348)
            f.voiceNote:SetWordWrap(true)
            -- the arrows step through the same list the menu shows
            local function step(by)
                local list, at = f.lists.narrator or {}, 1
                if #list == 0 then return end
                for i, o in ipairs(list) do if o.value == (choice.narrator or AUTO) then at = i end end
                -- (0.45.8) a group's label is skipped
                local v
                for k = 1, #list do
                    local o = list[(at - 1 + by * k) % #list + 1]
                    if not o.header then v = o.value break end
                end
                if not v then return end
                choice.narrator = (v ~= AUTO) and v or nil
                if dd.Refresh then dd:Refresh() end
                f.voiceNote:SetText(voiceNote())
            end
            f.voicePrev = UI.Button(f, "<", 22, 22, function() step(-1) end)
            f.voicePrev:SetPoint("TOPLEFT", 156, y + 5)
            f.voiceNext = UI.Button(f, ">", 22, 22, function() step(1) end)
            f.voiceNext:SetPoint("TOPLEFT", 342, y + 5)
            hover(dd); hover(f.voicePrev); hover(f.voiceNext)
            y = y - 26
        end
        if tip then
            l:EnableMouse(true)
            l:SetScript("OnEnter", function(self)
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT"); GameTooltip:SetText(label); GameTooltip:AddLine(tip, 1, 1, 1, true); GameTooltip:Show()
            end)
            l:SetScript("OnLeave", function() GameTooltip:Hide() end)
        end
        y = y - 34
    end
    f.lists = {}
    row("narrator", "Whose Voice?", "Any narrator who could have told this run.")
    row("subject", "Whose Story?", "Anyone in the company, two people something binds, the whole company, the fellowship, or the dungeon itself.")
    row("inspiration", "Told Through", "A card earned this run, or a guild vote. It suggests the subject and the theme.")
    row("theme", "What Shall Be Remembered?", "What the tale is about underneath.")
    row("form", "The Form", "How the tale is built: where it starts, and what it leaves out.")
    row("tone", "In What Spirit?", "Solemn leaves the jokes out; light reaches for them. The narrator stays themselves either way.")
    row("length", "Length", "Brief, standard or a full chronicle.")
    f.note = UI.Font(f, "GameFontDisableSmall", "The choices change how the run is told, never what happened. The First Telling is kept as it is.", "LEFT")
    f.note:SetPoint("TOPLEFT", 16, y - 2)
    f.note:SetPoint("RIGHT", -16, 0)
    f.note:SetWordWrap(true)
    f.tell = UI.Button(f, "Tell Me a Tale", 130, 24, function() TS:TellAnother(false) end)
    f.tell:SetPoint("BOTTOMLEFT", 16, 46)
    f.surprise = UI.Button(f, "Surprise Me, Scribe", 150, 24, function() TS:TellAnother(true) end)
    f.surprise:SetPoint("LEFT", f.tell, "RIGHT", 8, 0)
    f.keep = UI.Button(f, "Commit to Parchment", 150, 24, function()
        if currentRun then TS:CommitTelling(currentRun); TS:RefreshTellingFrame() end
    end)
    f.keep:SetPoint("BOTTOMLEFT", 16, 16)
    f.drop = UI.Button(f, "Discard", 90, 24, function()
        if currentRun then TS:DiscardPreview(currentRun); TS:RefreshTellingFrame() end
    end)
    f.drop:SetPoint("LEFT", f.keep, "RIGHT", 8, 0)
    f.status = UI.Font(f, "GameFontHighlightSmall", "", "LEFT")
    f.status:SetPoint("BOTTOMLEFT", 16, 76)
    f.status:SetPoint("RIGHT", -16, 0)
    f.status:SetWordWrap(true)
    f:SetScript("OnHide", function()
        -- a preview nobody kept is let go when the window closes
        if currentRun and currentRun.tellings and currentRun.tellings.preview then TS:DiscardPreview(currentRun) end
    end)
    return f
end

function TS:RefreshTellingFrame()
    if not frame or not currentRun then return end
    local T = currentRun.tellings or {}
    local preview = T.preview
    frame.keep:SetEnabled(preview ~= nil)
    frame.drop:SetEnabled(preview ~= nil)
    if preview then
        frame.status:SetText("Now showing: |cffffd200" .. (preview.title or "?") .. "|r, told by " .. (preview.narrator or "?")
            .. ", about " .. (preview.about or "?") .. ". Commit it to parchment to keep it.")
    else
        frame.status:SetText("")
    end
    if frame.voiceNote then frame.voiceNote:SetText(voiceNote()) end
    for _, dd in pairs(frame.rows) do if dd.Refresh then dd:Refresh() end end
end

-- Open the window for a run
function TS:ShowAnotherTelling(run)
    if not run then return end
    if InCombatLockdown and InCombatLockdown() then TS.Print("Another Telling waits until the fighting is over."); return end
    frame = frame or build()
    if currentRun ~= run then choice = {} end
    currentRun = run
    local o = self:TellingOptions(run)
    local inspirations = {}
    for _, x in ipairs(o.inspirations) do inspirations[#inspirations + 1] = { value = x.value, text = x.text } end
    frame.inspirationData = o.inspirations
    frame.lists = {
        narrator = opt(o.narrators, "Let the storyteller decide"),
        subject = opt(o.subjects, "Automatic"),
        inspiration = opt(inspirations, "Nothing in particular"),
        theme = opt(o.themes, "Automatic"),
        form = opt(o.forms, "Automatic"),
        tone = { { value = AUTO, text = "The narrator's natural voice" }, { value = "solemn", text = "Solemn" }, { value = "light", text = "Light" } },
        length = { { value = AUTO, text = "Automatic" }, { value = "brief", text = "Brief" }, { value = "standard", text = "Standard" }, { value = "chronicle", text = "Chronicle" } },
    }
    local mins = math.max(1, math.floor(((run.stop or 0) - (run.start or 0)) / 60 + 0.5))
    frame.sub:SetText((run.dungeon or "?") .. " · " .. mins .. " minutes · " .. (run.kills or 0) .. ((run.kills == 1) and " boss" or " bosses"))
    frame:Show()
    self:RefreshTellingFrame()
end

-- Tell Me a Tale (with the choices) or Surprise Me, Scribe (everything automatic)
function TS:TellAnother(surprise)
    local run = currentRun
    if not run then return end
    local opts = {}
    if not surprise then
        opts.narrator, opts.subject, opts.theme, opts.form, opts.tone, opts.length =
            choice.narrator, choice.subject, choice.theme, choice.form, choice.tone, choice.length
        if choice.inspiration then
            for _, x in ipairs(frame.inspirationData or {}) do
                if x.value == choice.inspiration then opts.card, opts.vote = x.card, x.vote end
            end
        end
    end
    local tale = self:AnotherTelling(run, opts)
    if not tale then TS.Print("The scribe couldn't tell it that way. (/ts diag has the details.)") end
    self:RefreshTellingFrame()
end
