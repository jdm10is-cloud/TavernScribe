-- TavernScribe: when someone we remember joins the group, a small notice, only to me.
-- Its heading fits our history with them (A Familiar Face, Another Chapter Begins, A Welcome Return, Familiar
-- Strength, Paths Cross Again, The Road Continues, Bound by the Banner, An Old Companion Returns, A Legend Returns,
-- A Deed Remembered, A Complicated History, It Has Been Some Time, A Name from the Past, A Word of Caution).
-- Click it to open their profile. Never sent to the group or anyone else. Held back during combat; not repeated
-- when someone drops and rejoins. When three or more join at once: one notice, The Company Assembled (or The
-- Fellowship Reunites, when some of them ran with me together before), with the Unwritten Names: those who
-- joined that the record doesn't know yet. How much a notice says: compact, standard or detailed.
local ADDON, TS = ...
local UI = TS.UI

local queue = {}
local unwritten = {}      -- joined at the same time, but not in the record (for The Company Assembled)
local shownAt = {}        -- name -> when we last told about them (no repeats within two hours)
local REPEAT = 2 * 3600
local toasts = {}
TS.RecognitionToasts = toasts   -- (for tests)

local function settings() return TS.db.settings end

-- one short line for the notice: what the guild said, else what the record shows
function TS:RecognitionLine(name, kind)
    local text = self:Impression(name)
    local sentences = {}
    for s in text:gmatch("[^%.]+%.") do sentences[#sentences + 1] = s:gsub("^%s+", "") end
    for _, s in ipairs(sentences) do
        if s:find("^The guild") then return s end
    end
    return sentences[2] or sentences[1] or ""
end

local function footer(name, p, detail)
    local runs = TS:AdventurerRuns(name)
    local n, tier = TS:Familiarity(name)
    local parts = {}
    if n >= 1 then parts[1] = n .. (n == 1 and " time together" or " times together") .. (tier and (" (" .. tier .. ")") or "") end
    if detail ~= "compact" then
        if runs[1] then parts[#parts + 1] = "last run: " .. (runs[1].dungeon or "?") .. ", " .. date("%b %d", runs[1].stop or runs[1].start or 0) end
        local road = TS.RoadShort and TS:RoadShort(name, detail == "detailed" and 3 or 1)
        if road then parts[#parts + 1] = road end
    end
    return table.concat(parts, " · ")
end

local function makeToast(i)
    local f = CreateFrame("Button", "TavernScribeRecognition" .. i, UIParent, BackdropTemplateMixin and "BackdropTemplate" or nil)
    f:SetSize(360, 128)
    f:SetFrameStrata("DIALOG")
    if f.SetBackdrop then
        f:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 2 })
        f:SetBackdropColor(0.07, 0.05, 0.03, 0.94)
    end
    f.heading = UI.Font(f, "GameFontNormalLarge", "", "CENTER")
    f.heading:SetPoint("TOP", 0, -8)
    f.heading:SetWidth(340)
    f.icon = f:CreateTexture(nil, "ARTWORK")
    f.icon:SetSize(40, 40)
    f.icon:SetPoint("TOPLEFT", 12, -32)
    f.name = UI.Font(f, "GameFontHighlight", "", "LEFT")
    f.name:SetPoint("TOPLEFT", f.icon, "TOPRIGHT", 10, 0)
    f.name:SetPoint("RIGHT", -12, 0)
    f.ident = UI.Font(f, "GameFontDisableSmall", "", "LEFT")
    f.ident:SetPoint("TOPLEFT", f.name, "BOTTOMLEFT", 0, -2)
    f.ident:SetPoint("RIGHT", -12, 0)
    f.verdict = UI.Font(f, "GameFontHighlightSmall", "", "LEFT")
    f.verdict:SetPoint("TOPLEFT", f.ident, "BOTTOMLEFT", 0, -3)
    f.verdict:SetPoint("RIGHT", -12, 0)
    f.verdict:SetWordWrap(true)
    f.line = UI.Font(f, "GameFontHighlightSmall", "", "LEFT")
    f.line:SetPoint("TOPLEFT", f.icon, "BOTTOMLEFT", 0, -10)
    f.line:SetPoint("RIGHT", -12, 0)
    f.line:SetWordWrap(true)
    f.foot = UI.Font(f, "GameFontDisableSmall", "", "LEFT")
    f.foot:SetPoint("TOPLEFT", f.line, "BOTTOMLEFT", 0, -4)
    f.foot:SetPoint("RIGHT", -12, 0)
    f.foot:SetWordWrap(true)
    f.close = UI.Button(f, "x", 18, 18, function() f:Hide() end)
    f.close:SetPoint("TOPRIGHT", -4, -4)
    f:SetScript("OnClick", function(self)
        if self.who then TS:ShowAdventurer(self.who) end
        self:Hide()
    end)
    f:SetScript("OnEnter", function(self) self.hover = true end)
    f:SetScript("OnLeave", function(self) self.hover = false end)
    f:Hide()
    return f
end

-- (0.41) measured at the notice's real width (anchors resolve late, so the text widths are set explicitly first),
-- with the footer wrapping too: every name, title and the instruction fit inside the gold border
local function fitHeight(f)
    local w = math.max(200, (f:GetWidth() or 380) - 24)
    f.line:SetWidth(w); f.foot:SetWidth(w)
    if f.foot.SetWordWrap then f.foot:SetWordWrap(true) end
    if f.line.SetText then f.line:SetText(f.line:GetText() or "") end
    if f.foot.SetText then f.foot:SetText(f.foot:GetText() or "") end
    local h = 32 + 40 + 10 + (f.line:GetStringHeight() or 12) + 6 + (f.foot:GetStringHeight() or 12) + 16
    f:SetHeight(math.max(110, math.ceil(h)))
end

local function place()
    local y = -110
    for _, f in ipairs(toasts) do
        if f:IsShown() then
            f:ClearAllPoints()
            f:SetPoint("TOP", UIParent, "TOP", 0, y)
            y = y - (f:GetHeight() or 120) - 6
        end
    end
end

local function showFor(f, seconds)
    f:Show()
    f.until_ = GetTime() + seconds
    local function tick()
        if not f:IsShown() then place(); return end
        if f.hover then f.until_ = math.max(f.until_, GetTime() + 2) end
        if GetTime() >= f.until_ then f:Hide(); place(); return end
        C_Timer.After(0.5, tick)
    end
    C_Timer.After(0.5, tick)
    place()
end

local function freeToast()
    for _, f in ipairs(toasts) do if not f:IsShown() then return f end end
    if #toasts >= 3 then return nil end
    local f = makeToast(#toasts + 1)
    toasts[#toasts + 1] = f
    return f
end

-- one notice for one adventurer
local function showOne(e)
    local f = freeToast()
    if not f then return false end
    local p = e.p
    local caution = e.kind == "caution"
    f.who = e.name
    if f.SetBackdropBorderColor then
        if caution then f:SetBackdropBorderColor(0.85, 0.15, 0.15, 1) else
            local g = UI.GOLD or { 1, 0.82, 0 }
            f:SetBackdropBorderColor(g[1], g[2], g[3], 0.9)
        end
    end
    f.heading:SetText((caution and "|cffff4040" or "|cffffd200") .. e.title .. "|r")
    TS.SetAdventurerIcon(f.icon, p)
    f.name:SetText(TS.ClassColor(p.class) .. TS.short(e.name) .. "|r" .. (p.level and ("  |cff9d9d9dLevel " .. p.level .. "|r") or ""))
    f.ident:SetText(TS.AdventurerSpecText(p))
    local verdict = TS:ReputationText(e.name, true)
    local sup = caution and TS:SeriousSupportText(e.name, p)
    f.verdict:SetText(verdict .. (sup and ("\n|cffff8080" .. sup .. "|r") or ""))
    local detail = settings().recogDetail or "standard"
    local line = (detail == "compact" and "") or (detail == "detailed" and TS:Impression(e.name)) or TS:RecognitionLine(e.name, e.kind)
    -- (0.40) your newest journal entry (on your screen only)
    local jl = p.journal and #p.journal > 0 and p.journal
    local newest
    for _, e in ipairs(jl or {}) do if not newest or (e.t or 0) > (newest.t or 0) then newest = e end end
    local jtext = (newest and newest.text) or p.note
    if settings().recogNotes and jtext and jtext ~= "" then line = line .. (line ~= "" and "\n" or "") .. "|cffaaaaaaYour journal: " .. jtext .. "|r" end
    f.line:SetText(line)
    f:SetWidth(detail == "detailed" and 420 or 360)
    f.heading:SetWidth(detail == "detailed" and 400 or 340)
    f.foot:SetText(footer(e.name, p, detail) .. "  |cff808080(click for their record)|r")
    fitHeight(f)
    showFor(f, (settings().recogDuration or 8) + (caution and 4 or 0))
    return true
end

local function rep(name)
    local t = TS:ReputationText(name, true)
    return (t ~= "" and (" · " .. t)) or ""
end

-- one notice for several who joined at once: The Company Assembled, with the Unwritten Names
local function showCombined(list, strangers)
    local f = freeToast()
    if not f then return end
    strangers = strangers or {}
    local caution = false
    local names = {}
    for _, e in ipairs(list) do
        if e.kind == "caution" then caution = true end
        names[#names + 1] = e.name
    end
    f.who = list[1].name
    if f.SetBackdropBorderColor then
        if caution then f:SetBackdropBorderColor(0.85, 0.15, 0.15, 1) else f:SetBackdropBorderColor(1, 0.82, 0, 0.9) end
    end
    f:SetWidth(380); f.heading:SetWidth(360)
    local title = TS:FellowshipReunites(names) and "The Fellowship Reunites" or "The Company Assembled"
    f.heading:SetText("|cffffd200" .. title .. "|r")
    f.icon:SetTexture("Interface\\Icons\\INV_Misc_GroupNeedMore"); f.icon:SetTexCoord(0, 1, 0, 1)
    f.name:SetText(#list .. (#list == 1 and " adventurer you remember" or " adventurers you remember")
        .. (#strangers > 0 and (", " .. #strangers .. (#strangers == 1 and " new name" or " new names")) or ""))
    f.ident:SetText("")
    f.verdict:SetText("")
    local lines = {}
    -- the serious ones first
    table.sort(list, function(a, b)
        local ca, cb = a.kind == "caution", b.kind == "caution"
        if ca ~= cb then return ca end
        return a.name < b.name
    end)
    for i, e in ipairs(list) do
        if i > 6 then lines[#lines + 1] = "|cffaaaaaa+" .. (#list - 6) .. " more|r"; break end
        lines[#lines + 1] = TS.ClassColor(e.p.class) .. TS.short(e.name) .. "|r: " .. ((e.kind == "caution") and "|cffff4040" or "|cffffd200") .. e.title .. "|r" .. rep(e.name)
    end
    if #strangers > 0 then
        local u = {}
        for _, n in ipairs(strangers) do u[#u + 1] = TS.short(n) end
        table.sort(u)
        lines[#lines + 1] = "|cffaaaaaaUnwritten Names: " .. table.concat(u, ", ") .. " (not yet in the record)|r"
    end
    f.line:SetText(table.concat(lines, "\n"))
    f.foot:SetText("|cff808080Click to open the Adventurers page|r")
    fitHeight(f)
    showFor(f, (settings().recogDuration or 8) + 4)
end

local scanned = {} -- (0.45.20) names queued from a real join: dropped at show time if they already left
local function flush()
    if InCombatLockdown and InCombatLockdown() then return end -- shown when the fighting ends
    local list, strangers = {}, {}
    for _, e in ipairs(queue) do
        if not scanned[e.name] or TS:InGroupNow(e.name) then list[#list + 1] = e else shownAt[e.name] = nil end
    end
    for _, n in ipairs(unwritten) do
        if not scanned[n] or TS:InGroupNow(n) then strangers[#strangers + 1] = n end
    end
    queue, unwritten, scanned = {}, {}, {}
    if #list == 0 then return end -- nobody we remember: no notice
    local s = settings()
    local style = s.recogStyle or "each"
    if style == "chat" then
        for _, e in ipairs(list) do
            TS.Print(((e.kind == "caution") and "|cffff4040" or "|cffffd200") .. e.title .. "|r: " .. TS.ClassColor(e.p.class) .. TS.short(e.name) .. "|r" .. rep(e.name))
        end
        return
    end
    if #list + #strangers >= 3 or (style == "combined" and #list > 1) then showCombined(list, strangers); return end
    for _, e in ipairs(list) do if not showOne(e) then break end end
end

-- someone joined: decide whether (and how) to tell me
-- (0.45.20) a join that arrives while my guild roster is still loading waits for it (or HOLD seconds)
local held = {}
local HOLD = 5
local holdTimer = false
function TS:ResolveHeldRecognition()
    local list = held
    held = {}
    for name, prevSeen in pairs(list) do
        if self:InGroupNow(name) then self:QueueRecognition(name, prevSeen or nil, true, true) end
    end
end

function TS:QueueRecognition(name, prevSeen, fromScan, resolved)
    local s = settings()
    if not s.joinNotice then return end
    if shownAt[name] and TS.now() - shownAt[name] < REPEAT then return end -- dropped and rejoined
    local p = self:Player(name)
    -- (0.45.20) pug joins only: a guildmate gets no notice of any kind, nor a place among the Unwritten
    -- Names, unless "Include guildmates" is on. Their record and the Adventurers page are untouched.
    if not s.recogGuild then
        if self:IsGuildmateNow(name, p) then return end
        -- (0.45.20) roster not loaded yet: only a player the game reports in a different guild is a known pug.
        -- Anyone else is unknown: held up to HOLD seconds for the roster, then dropped (no popup), and later
        -- unknown joins are dropped at once until the roster arrives.
        if not TS.guildRosterReady and IsInGuild and IsInGuild() then
            local mine = self:MyGuild()
            local outsider = mine and p and p.guild and p.guild ~= "" and p.guild ~= mine
            if not outsider then
                if fromScan and not resolved and not TS.guildRosterLate then
                    held[name] = prevSeen or false
                    if C_GuildInfo and C_GuildInfo.GuildRoster then pcall(C_GuildInfo.GuildRoster) end
                    if not holdTimer then
                        holdTimer = true
                        C_Timer.After(HOLD, function() holdTimer = false; TS.guildRosterLate = not TS.guildRosterReady; TS:ResolveHeldRecognition() end)
                    end
                end
                return
            end
        end
    end
    if fromScan then scanned[name] = true end
    local kind, title = self:RecognitionKind(name, p, prevSeen)
    if not kind then
        -- not in the record yet: named among the Unwritten Names if others arrive with them
        if s.recogStyle ~= "warnings" and name ~= self.me then
            unwritten[#unwritten + 1] = name
            TS.Debounce("recognition", 1.5, flush)
        end
        return
    end
    if (kind == "companion" or kind == "guild") and not s.recogGuild then return end
    if kind == "caution" and not s.recogWarnings then return end
    if (kind == "welcome" or kind == "deed" or kind == "strength" or kind == "legend") and not s.recogPositive then return end
    if (s.recogStyle == "warnings") and kind ~= "caution" then return end
    shownAt[name] = TS.now()
    queue[#queue + 1] = { name = name, p = p, kind = kind, title = title }
    -- a moment, so everyone joining together arrives as one batch
    TS.Debounce("recognition", 1.5, flush)
end
TS:RegisterEvent("PLAYER_REGEN_ENABLED", function() if #queue > 0 then C_Timer.After(2, flush) end end)

-- for testing a notice (/ts recognize Name)
function TS:TestRecognition(name)
    shownAt[name] = nil
    self:QueueRecognition(name, self:Player(name) and self:Player(name).lastSeen)
end
