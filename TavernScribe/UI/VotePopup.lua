-- TavernScribe: the vote popup after a guild run with pugs (never during combat)
-- Everyone to judge in a list down the left (class icon, how much of the run they took part in, voted or not;
-- it scrolls, so any number fits), and for the one selected a grid of praise / neutral / warning, one pick per
-- row, as many rows as you like. Exclude from Voting excuses someone (yours alone; never a ballot).
local ADDON, TS = ...
local UI = TS.UI

local popup
local pendingRun

local COLS = { "Praise", "Neutral", "Warning" }
local COL_COLOR = { { 0.35, 1, 0.35 }, { 1, 1, 1 }, { 1, 0.7, 0.25 } }
local GRID_W, LABEL_W, CELL_W, ROW_H = 520, 110, 128, 23
local LIST_W, ENTRY_H = 190, 36
local W = GRID_W + LIST_W
local GX = LIST_W + 8 -- where the grid starts

local function cellButton(parent)
    local b = UI.Button(parent, "", CELL_W - 6, ROW_H - 3, function(self) if self.onPick then self.onPick() end end)
    b:SetScript("OnEnter", function(self)
        if not self.vote then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(self.shown or self.vote.v)
        GameTooltip:AddLine(self.vote.tip, 1, 1, 1, true)
        if self.shown and self.shown ~= self.vote.v then
            GameTooltip:AddLine("The " .. string.lower(self.rowLabel or "") .. " vote for their class: it counts exactly like " .. self.vote.v .. ".", 0.7, 0.7, 0.7, true)
        end
        if self.vote.tier == "serious" then GameTooltip:AddLine("Counts only if every guildmate who votes picks something serious.", 1, 0.4, 0.4, true) end
        if self.disabledWhy then GameTooltip:AddLine(self.disabledWhy, 0.7, 0.7, 0.7, true) end
        GameTooltip:Show()
    end)
    b:SetScript("OnLeave", function() GameTooltip:Hide() end)
    return b
end

local function buildPopup()
    local f = CreateFrame("Frame", "TavernScribeVoteFrame", UIParent, "ButtonFrameTemplate")
    f:SetSize(W, 470)
    f:SetPoint("CENTER", 0, 80)
    f:SetFrameStrata("DIALOG")
    f:SetToplevel(true)
    f:EnableMouse(true)
    f:SetMovable(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", f.StopMovingOrSizing)
    if ButtonFrameTemplate_HidePortrait then pcall(ButtonFrameTemplate_HidePortrait, f) end
    if f.Inset then f.Inset:Hide() end
    if f.SetTitle then f:SetTitle("How shall they be remembered?") end
    tinsert(UISpecialFrames, "TavernScribeVoteFrame")
    -- (0.43.1) closing the grid (Done, Escape or the close button) is voting or skipping: my part of the judgment is in
    f:SetScript("OnHide", function(self) if self.run and self.run.judging then TS:JudgmentDone(self.run) end end)
    UI.Skin(f, "frame")
    f.intro = UI.Font(f, "GameFontHighlight", "", "LEFT")
    f.intro:SetPoint("TOPLEFT", GX + 8, -30)
    f.intro:SetPoint("RIGHT", -16, 0)
    f.intro:SetWordWrap(true)
    -- the roster down the left
    local sf = CreateFrame("ScrollFrame", nil, f, "UIPanelScrollFrameTemplate")
    sf:SetPoint("TOPLEFT", 10, -30)
    sf:SetSize(LIST_W - 26, 300)
    local body = CreateFrame("Frame", nil, sf)
    body:SetSize(LIST_W - 26, 10)
    sf:SetScrollChild(body)
    f.listSF, f.listBody, f.entries = sf, body, {}
    -- column headings
    f.heads = {}
    for c, name in ipairs(COLS) do
        local h = UI.Font(f, "GameFontNormal", name, "CENTER")
        h:SetWidth(CELL_W)
        h:SetPoint("TOPLEFT", GX + 8 + LABEL_W + (c - 1) * CELL_W, -62)
        h:SetTextColor(COL_COLOR[c][1], COL_COLOR[c][2], COL_COLOR[c][3])
        f.heads[c] = h
    end
    f.rows = {}
    for r = 1, #TS.VOTE_ROWS do
        local row = { label = UI.Font(f, "GameFontHighlightSmall", "", "LEFT"), cells = {} }
        row.label:SetWidth(LABEL_W - 6)
        for c = 1, 3 do row.cells[c] = cellButton(f) end
        f.rows[r] = row
    end
    f.seriousHead = UI.Font(f, "GameFontNormalSmall", "Serious: needs every voter to pick one", "LEFT")
    f.serious = {}
    for i = 1, #TS.VOTE_SERIOUS do f.serious[i] = cellButton(f) end
    f.picks = UI.Font(f, "GameFontHighlightSmall", "", "LEFT")
    -- (0.40) The Company's Testimony: optional words that explain the ballot
    f.testHead = UI.Font(f, "GameFontNormalSmall", "Your testimony (optional)", "LEFT")
    f.testText = UI.Font(f, "GameFontHighlightSmall", "", "LEFT")
    f.testText:SetWordWrap(true)
    f.testBtn = UI.Button(f, "Write testimony", 130, 20, function()
        local run, pug = f.run, f.current
        if not run or not pug then return end
        local ok, why = TS:CanTestify(run, pug)
        if not ok then TS.Print(why) return end
        UI.WriteDialog("Testimony: " .. TS.short(pug),
            ((TS.db.settings.shareGuild and "Visible to your guild's TavernScribe users, with your ballot. " or "Visible to the guildmates who were on this expedition, with your ballot. ")
                .. "Never sent to " .. TS.short(pug) .. " or to the group. Up to " .. TS.TESTIMONY_MAX .. " characters; you can edit or retract it until voting closes."),
            TS:MyTestimony(run, pug) or "", TS.TESTIMONY_MAX, function(text)
                local done, err = TS:SetTestimony(run.id, pug, text)
                if not done and err then TS.Print(err) end
                TS:RefreshVotePopup()
                if TS.RefreshUI then TS:RefreshUI() end
            end)
    end)
    f.testRetract = UI.Button(f, "Retract", 70, 20, function()
        local run, pug = f.run, f.current
        if not run or not pug then return end
        TS:SetTestimony(run.id, pug, "")
        TS:RefreshVotePopup()
        if TS.RefreshUI then TS:RefreshUI() end
    end)
    f.note = UI.Font(f, "GameFontDisableSmall",
        "One pick per row, as many rows as you like. Votes stay in the guild: they're how the guild remembers a stranger, and they color the tale. Nothing is ever sent to the pug.", "LEFT")
    f.note:SetPoint("BOTTOMLEFT", GX + 8, 42)
    f.note:SetPoint("RIGHT", -16, 0)
    f.note:SetWordWrap(true)
    f.done = UI.Button(f, "Done", 90, 22, function() f:Hide() end)
    f.done:SetPoint("BOTTOMRIGHT", -14, 12)
    f.nextPug = UI.Button(f, "Next >", 80, 22, function() if f.nextIndex then f.sel = f.nextIndex; TS:RefreshVotePopup() end end)
    f.nextPug:SetPoint("RIGHT", f.done, "LEFT", -6, 0)
    f.prevPug = UI.Button(f, "< Previous", 90, 22, function() if f.prevIndex then f.sel = f.prevIndex; TS:RefreshVotePopup() end end)
    f.prevPug:SetPoint("RIGHT", f.nextPug, "LEFT", -6, 0)
    f.count = UI.Font(f, "GameFontDisableSmall", "", "LEFT")
    f.count:SetPoint("BOTTOMLEFT", 16, 16)
    -- excuse someone from judgment, or judge someone with no recorded part
    f.exclude = UI.Button(f, "Exclude from voting", 150, 22, function()
        local run, name = f.run, f.current
        if not run or not name then return end
        if TS:Participation(run, name) == "roster" and not TS:IsVoteIncluded(run, name) then
            TS:SetVoteIncluded(run, name, true)
        else
            TS:SetVoteExcluded(run, name, not TS:IsVoteExcluded(run, name))
        end
        TS:RefreshVotePopup()
        if TS.RefreshUI then TS:RefreshUI() end
    end)
    f.exclude:SetPoint("BOTTOMLEFT", GX + 8, 12)
    -- for someone who left a run that was left unfinished: did their leaving end it? (the player's account)
    f.ended = UI.Check(f, "Their leaving ended the run", function() return f.run and f.current and TS:DepartureEnded(f.run, f.current) end,
        function(v) if f.run and f.current then TS:SetDepartureEnded(f.run, f.current, v) end end)
    f.ended:SetPoint("LEFT", f.exclude, "RIGHT", 12, 0)
    f.excludedNote = UI.Font(f, "GameFontHighlight", "", "LEFT")
    f.excludedNote:SetWordWrap(true)
    return f
end

local function setCell(b, vote, on, enabled, why, onPick, shown, rowLabel)
    b.vote, b.onPick, b.disabledWhy, b.shown, b.rowLabel = vote, onPick, why, shown, rowLabel
    shown = shown or (vote and vote.v) or ""
    b:SetText(shown)
    b:SetShown(vote ~= nil)
    if b.SetEnabled then b:SetEnabled(enabled) end
    local fs = b.GetFontString and b:GetFontString()
    if on then
        if b.LockHighlight then b:LockHighlight() end
        if fs then fs:SetTextColor(1, 0.82, 0) end
        b:SetText("|cffffd100> " .. shown .. " <|r")
    else
        if b.UnlockHighlight then b:UnlockHighlight() end
        if fs then fs:SetTextColor(enabled and 1 or 0.5, enabled and 1 or 0.5, enabled and 1 or 0.5) end
    end
end

function TS:RefreshVotePopup()
    local f = popup
    if not f or not f.run then return end
    local run = f.run
    -- everyone to judge first, then anyone I excused, then those with no recorded part
    local all = self:PugsAll(run)
    if #all == 0 then f:Hide() return end
    local order = {}
    local function rank(name)
        if self:IsVoteExcluded(run, name) then return 2 end
        if self:Participation(run, name) == "roster" and not self:IsVoteIncluded(run, name) then return 3 end
        return 1
    end
    for _, name in ipairs(all) do order[#order + 1] = { name = name, r = rank(name) } end
    table.sort(order, function(a, b) if a.r ~= b.r then return a.r < b.r end return a.name < b.name end)
    local pugs = {}
    for i, e in ipairs(order) do pugs[i] = e.name end
    f.sel = math.min(f.sel or 1, #pugs)
    local pug = pugs[f.sel]
    f.current = pug
    local m = run.members[pug]
    local excluded = self:IsVoteExcluded(run, pug)
    local state, stateText = self:Participation(run, pug)
    local rosterOnly = state == "roster" and not self:IsVoteIncluded(run, pug)
    -- the roster
    local judged, total = 0, 0
    for i, e in ipairs(order) do
        local name = e.name
        local row = f.entries[i]
        if not row then
            row = CreateFrame("Button", nil, f.listBody)
            row:SetSize(LIST_W - 26, ENTRY_H - 2)
            row.bg = row:CreateTexture(nil, "BACKGROUND")
            row.bg:SetAllPoints()
            row.icon = row:CreateTexture(nil, "ARTWORK")
            row.icon:SetSize(24, 24)
            row.icon:SetPoint("LEFT", 4, 0)
            row.name = UI.Font(row, "GameFontHighlightSmall", "", "LEFT")
            row.name:SetPoint("TOPLEFT", 32, -3)
            row.name:SetPoint("RIGHT", -4, 0)
            row.sub = UI.Font(row, "GameFontDisableSmall", "", "LEFT")
            row.sub:SetPoint("TOPLEFT", row.name, "BOTTOMLEFT", 0, -2)
            row.sub:SetPoint("RIGHT", -4, 0)
            row:SetScript("OnClick", function(b) f.sel = b.index; TS:RefreshVotePopup() end)
            f.entries[i] = row
        end
        row.index = i
        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", 0, -(i - 1) * ENTRY_H)
        local mm = run.members[name] or {}
        if TS.SetAdventurerIcon then TS.SetAdventurerIcon(row.icon, mm) end
        local picks = #self:MyPicks(run, name)
        local st, stText = self:Participation(run, name)
        local status
        if e.r == 2 then status = "|cff808080excluded|r"
        elseif e.r == 3 then status = "|cff808080no recorded part|r"
        else
            total = total + 1
            if picks > 0 then judged = judged + 1 end
            status = (st == "full" and "took part" or stText) .. (picks > 0 and "  |cff40ff40voted|r" or "")
        end
        row.name:SetText((e.r == 1 and TS.ClassColor(mm.class) or "|cff909090") .. TS.short(name) .. "|r")
        row.sub:SetText(status)
        if i == f.sel then row.bg:SetColorTexture(1, 0.82, 0, 0.18) else row.bg:SetColorTexture(0, 0, 0, 0) end
        row:Show()
    end
    for i = #order + 1, #f.entries do f.entries[i]:Hide() end
    f.listBody:SetHeight(math.max(10, #order * ENTRY_H))
    f.count:SetText(judged .. " of " .. total .. " reviewed")
    f.intro:SetText(TS.ClassColor(m.class) .. TS.short(pug) .. "|r  |cffaaaaaa(" .. stateText .. ")|r: " ..
        (TS:MyGuild() and "how should the guild remember them?" or "how should they be remembered?"))
    -- excused, or no recorded part: no grid, just the choice
    local blocked = excluded or rosterOnly
    local leftEarly = TS:LeftEarly(run, m)
    f.ended:SetShown(leftEarly and not TS:RunFinished(run) and not blocked or false)
    if f.ended.Refresh then f.ended:Refresh() end
    f.exclude:SetText(rosterOnly and "Include in voting" or (excluded and "Include again" or "Exclude from voting"))
    for _, h in ipairs(f.heads) do h:SetShown(not blocked) end
    f.seriousHead:SetShown(not blocked)
    f.picks:SetShown(not blocked)
    f.testHead:SetShown(not blocked); f.testText:SetShown(not blocked)
    if blocked then f.testBtn:Hide(); f.testRetract:Hide() end
    f.excludedNote:SetShown(blocked)
    if blocked then
        for _, row in ipairs(f.rows) do row.label:Hide(); for c = 1, 3 do row.cells[c]:Hide() end end
        for _, b in ipairs(f.serious) do b:Hide() end
        f.excludedNote:ClearAllPoints()
        f.excludedNote:SetPoint("TOPLEFT", GX + 8, -70)
        f.excludedNote:SetWidth(GRID_W - 32)
        f.excludedNote:SetText(rosterOnly
            and "They were in the group during the run, but nothing shows them taking part: no damage, healing or damage taken, and no fight. They aren't up for a vote unless you include them."
            or "Excluded from your voting. This isn't a vote and doesn't count as a ballot; their history and anything they did in the run stay as they are.")
        f:SetHeight(math.max(240, math.min(#order, 9) * ENTRY_H + 120))
        f.listSF:SetHeight(f:GetHeight() - 110)
        f.nextIndex = (f.sel < #pugs) and (f.sel + 1) or nil
        f.prevIndex = (f.sel > 1) and (f.sel - 1) or nil
        f.nextPug:SetShown(f.nextIndex ~= nil)
        f.prevPug:SetShown(f.prevIndex ~= nil)
        return
    end
    -- only the combat rows their class can fill (or that the run shows they filled): what they did first, then
    -- what their spec brings, both highlighted; the rest in the usual order. The window shrinks to fit.
    local rows = self:VoteRows(run, pug)
    local mine = self:MyPicks(run, pug)
    local picked = {}
    for _, v in ipairs(mine) do picked[v] = true end
    local leftEarly = TS:LeftEarly(run, m)
    local y = -80
    for i, row in ipairs(f.rows) do
        local r = rows[i]
        row.label:SetShown(r ~= nil)
        for c = 1, 3 do row.cells[c]:SetShown(r ~= nil) end
        if r then
            local def = r.def
            row.label:ClearAllPoints()
            row.label:SetPoint("TOPLEFT", GX + 10, y - 5)
            local color = (r.did and "|cffffd200") or (r.hi and "|cffe6c27a") or ""
            row.label:SetText(color .. def.label .. (color ~= "" and "|r" or ""))
            for c = 1, 3 do
                local vote = TS.VOTE_INFO[def[c][1]]
                local on = picked[vote.v]
                local why
                local enabled = true
                if vote.leftOnly and not leftEarly then enabled, why = false, "Only for someone who left before the end." end
                local b = row.cells[c]
                b:ClearAllPoints()
                b:SetPoint("TOPLEFT", GX + 8 + LABEL_W + (c - 1) * CELL_W + 3, y)
                setCell(b, vote, on, enabled, why, function()
                    TS:TogglePick(run.id, pug, vote.v)
                    TS:RefreshVotePopup()
                end, TS:VoteName(vote.v, m), def.label)
            end
            y = y - ROW_H
        end
    end
    y = y - 6
    f.seriousHead:ClearAllPoints()
    f.seriousHead:SetPoint("TOPLEFT", GX + 10, y - 4)
    y = y - 20
    local sw = (GRID_W - 32) / #TS.VOTE_SERIOUS
    for i, def in ipairs(TS.VOTE_SERIOUS) do
        local vote = TS.VOTE_INFO[def[1]]
        local on = picked[vote.v]
        local enabled, why = true, nil
        if vote.leftOnly and not leftEarly then enabled, why = false, "Only for someone who left before the end." end
        local b = f.serious[i]
        b:SetWidth(sw - 6)
        b:ClearAllPoints()
        b:SetPoint("TOPLEFT", GX + 8 + (i - 1) * sw + 3, y)
        b:Show()
        setCell(b, vote, on, enabled, why, function()
            TS:TogglePick(run.id, pug, vote.v)
            TS:RefreshVotePopup()
        end)
        local fs = b.GetFontString and b:GetFontString()
        if fs and not on then fs:SetTextColor(enabled and 1 or 0.5, enabled and 0.35 or 0.3, enabled and 0.35 or 0.3) end
    end
    y = y - ROW_H - 6
    f.picks:ClearAllPoints()
    f.picks:SetPoint("TOPLEFT", GX + 10, y)
    local shownPicks = {}
    for i, v in ipairs(mine) do shownPicks[i] = TS:VoteName(v, m) end
    f.picks:SetText("Your picks (one per row, " .. #mine .. " so far): " .. (#mine > 0 and table.concat(shownPicks, ", ") or "none yet"))
    -- (0.40) the testimony under the picks
    y = y - 18
    f.testHead:ClearAllPoints()
    f.testHead:SetPoint("TOPLEFT", GX + 10, y)
    local mineText = TS:MyTestimony(run, pug)
    local canWrite, whyNot = TS:CanTestify(run, pug)
    f.testBtn:ClearAllPoints()
    f.testBtn:SetPoint("LEFT", f.testHead, "RIGHT", 10, 0)
    f.testBtn:SetText(mineText and "Edit testimony" or "Write testimony")
    f.testBtn:SetShown(canWrite)
    f.testRetract:ClearAllPoints()
    f.testRetract:SetPoint("LEFT", f.testBtn, "RIGHT", 6, 0)
    f.testRetract:SetShown(canWrite and mineText ~= nil)
    y = y - 22
    f.testText:ClearAllPoints()
    f.testText:SetPoint("TOPLEFT", GX + 10, y)
    f.testText:SetWidth(GRID_W - 20)
    f.testText:SetText(mineText and ("|cffe6dcc8" .. mineText .. "|r") or ("|cff808080" .. (canWrite and "None written. Testimony explains your ballot to the guild; it is not a vote." or whyNot) .. "|r"))
    y = y - math.max(14, (f.testText:GetStringHeight() or 12)) - 6
    f:SetHeight(math.max(-y + 110, math.min(#order, 9) * ENTRY_H + 120))
    f.listSF:SetHeight(f:GetHeight() - 110)
    f.nextIndex = (f.sel < #pugs) and (f.sel + 1) or nil
    f.prevIndex = (f.sel > 1) and (f.sel - 1) or nil
    f.nextPug:SetShown(f.nextIndex ~= nil)
    f.prevPug:SetShown(f.prevIndex ~= nil)
end

function TS:ShowVotePopup(run)
    if InCombatLockdown() then
        pendingRun = run
        return
    end
    popup = popup or buildPopup()
    popup.run = run
    popup.sel = 1
    -- open on the first one still waiting for my vote
    local list = self:Pugs(run)
    for i, name in ipairs(list) do if #self:MyPicks(run, name) == 0 then popup.sel = i; break end end
    self:RefreshVotePopup()
    popup:Show()
end

TS:RegisterEvent("PLAYER_REGEN_ENABLED", function(self)
    if pendingRun then
        local run = pendingRun
        pendingRun = nil
        C_Timer.After(2, function() TS:ShowVotePopup(run) end)
    end
end)
