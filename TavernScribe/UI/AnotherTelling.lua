-- TavernScribe: Another Telling. Ask for a run to be told again: by another narrator, about someone else,
-- through a card or a guild vote, in another form, spirit or length. Every choice can stay automatic.
-- The choices change how the run is told, never what happened. The First Telling is never changed.
local ADDON, TS = ...
local UI = TS.UI

local frame
local choice = {}
local currentRun

local AUTO = "__auto"
local function opt(list, autoText)
    local out = { { value = AUTO, text = autoText } }
    for _, o in ipairs(list or {}) do out[#out + 1] = o end
    return out
end

local function build()
    local f = CreateFrame("Frame", "TavernScribeTellingFrame", UIParent, "ButtonFrameTemplate")
    f:SetSize(380, 420)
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
            function(v) choice[key] = (v ~= AUTO) and v or nil; if f.rows[key].Refresh then f.rows[key]:Refresh() end end, "Automatic")
        dd:SetPoint("TOPLEFT", 160, y + 4)
        f.rows[key] = dd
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
