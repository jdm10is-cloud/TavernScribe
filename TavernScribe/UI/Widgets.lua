-- TavernScribe: small widget helpers on Blizzard templates
local ADDON, TS = ...
local UI = {}
TS.UI = UI

UI.GOLD = { 0.96, 0.82, 0.42 }
UI.INK = { 0.95, 0.92, 0.86 }

function UI.Font(parent, template, text, justify)
    local fs = parent:CreateFontString(nil, "OVERLAY", template or "GameFontHighlightSmall")
    if text then fs:SetText(text) end
    if justify then fs:SetJustifyH(justify) end
    return fs
end

function UI.Button(parent, text, w, h, onClick)
    local b = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    b:SetSize(w or 100, h or 22)
    b:SetText(text)
    if onClick then b:SetScript("OnClick", onClick) end
    if UI.Skin then UI.Skin(b, "button") end
    return b
end

-- A dark tab button (no red panel-button art): a gold frame and brighter fill when selected.
function UI.TabButton(parent, text, w, h, onClick)
    local b = CreateFrame("Button", nil, parent)
    b:SetSize(w, h)
    b.bg = b:CreateTexture(nil, "BACKGROUND"); b.bg:SetAllPoints(); b.bg:SetColorTexture(0.08, 0.07, 0.06, 0.9)
    b.edge = {}
    for i, pts in ipairs({ { "TOPLEFT", "TOPRIGHT", true }, { "BOTTOMLEFT", "BOTTOMRIGHT", true }, { "TOPLEFT", "BOTTOMLEFT", false }, { "TOPRIGHT", "BOTTOMRIGHT", false } }) do
        local t = b:CreateTexture(nil, "BORDER")
        t:SetPoint(pts[1]); t:SetPoint(pts[2])
        if pts[3] then t:SetHeight(1) else t:SetWidth(1) end
        b.edge[i] = t
    end
    b.hl = b:CreateTexture(nil, "HIGHLIGHT"); b.hl:SetAllPoints(); b.hl:SetColorTexture(1, 0.85, 0.4, 0.08)
    b.text = b:CreateFontString(nil, "OVERLAY", "GameFontNormal"); b.text:SetPoint("CENTER")
    function b:SetText(t) self.text:SetText(t) end
    function b:GetText() return self.text:GetText() end
    function b:SetSelected(on)
        self.selected = on
        local r, g, bl, a = 0.35, 0.32, 0.28, 1
        if on then r, g, bl = 1, 0.78, 0.25 end
        for _, t in ipairs(self.edge) do t:SetColorTexture(r, g, bl, a) end
        self.bg:SetColorTexture(on and 0.2 or 0.08, on and 0.16 or 0.07, on and 0.08 or 0.06, 0.95)
    end
    b:SetSelected(false)
    b:SetText(text)
    b:SetScript("OnClick", onClick)
    return b
end

function UI.Check(parent, label, get, set, tooltip)
    local c = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
    c:SetSize(24, 24)
    for _, k in ipairs({ "Text", "text" }) do
        local fs = rawget(c, k)
        if type(fs) == "table" and fs.SetText then fs:SetText("") end
    end
    c.label = UI.Font(c, "GameFontHighlight", label)
    c.label:SetPoint("LEFT", c, "RIGHT", 2, 1)
    c:SetScript("OnClick", function(self) set(self:GetChecked() and true or false) end)
    function c:Refresh() self:SetChecked(get() and true or false) end
    if tooltip then
        c:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText(tooltip, 1, 1, 1, 1, true)
            GameTooltip:Show()
        end)
        c:SetScript("OnLeave", GameTooltip_Hide)
    end
    c:Refresh()
    return c
end

------------------------------------------------------------------------
-- 0.44.3 Long dropdown lists: a small themed list (at most UI.MENU_MAX_ROWS rows) that scrolls with the
-- mouse wheel, shows a slim scrollbar, has a filter box, and opens below its button (above when there's no room).
-- Short lists keep the game's own dropdown menu.
------------------------------------------------------------------------
UI.MENU_MAX_ROWS = 12
local MENU_ROW_H, MENU_PAD, MENU_FILTER_H, MENU_BAR_W = 18, 6, 22, 10
local listMenu

-- (0.45.5) where the list should be scrolled for a thumb whose top edge is `pos` pixels down a track of height
-- trackH (thumb height th): clamped to 0..maxOff and rounded to whole rows
function UI.ScrollOffsetFor(pos, trackH, th, maxOff)
    local span = (trackH or 0) - (th or 0)
    if (maxOff or 0) <= 0 or span <= 0 then return 0 end
    local frac = math.max(0, math.min(1, pos / span))
    return math.floor(frac * maxOff + 0.5)
end

local function plainText(s) return ((s or ""):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")) end

local function menuFrame()
    if listMenu then return listMenu end
    -- A click anywhere else closes the list and still reaches what was clicked (another dropdown opens on the
    -- first click). Uses the game's mouse-down event; only a client without it gets a full-screen catcher.
    local m = UI.Panel(UIParent, 0.97)
    m.passThrough = pcall(m.RegisterEvent, m, "GLOBAL_MOUSE_DOWN")
    if m.passThrough then m:UnregisterEvent("GLOBAL_MOUSE_DOWN") end
    local blocker = CreateFrame("Button", nil, UIParent)
    blocker:SetAllPoints(UIParent)
    blocker:SetFrameStrata("FULLSCREEN_DIALOG"); blocker:SetFrameLevel(1)
    if blocker.RegisterForClicks then blocker:RegisterForClicks("AnyUp") end
    blocker:Hide()
    local function over(f) return f and f.IsMouseOver and f:IsMouseOver() and true or false end
    m:SetScript("OnEvent", function(self, event)
        if event == "GLOBAL_MOUSE_DOWN" and self:IsShown() and not over(self) and not over(self.owner) then self:Hide() end
    end)
    m:SetScript("OnShow", function(self)
        if self.passThrough then self:RegisterEvent("GLOBAL_MOUSE_DOWN") else self.blocker:Show() end
    end)
    _G.TavernScribeListMenu = m
    if UISpecialFrames then table.insert(UISpecialFrames, "TavernScribeListMenu") end   -- Escape closes it
    m:SetFrameStrata("FULLSCREEN_DIALOG"); m:SetFrameLevel(20)
    m:SetClampedToScreen(true)
    m:EnableMouse(true); m:EnableMouseWheel(true)
    m.blocker = blocker
    blocker:SetScript("OnClick", function() m:Hide() end)
    m:SetScript("OnHide", function(self) self.blocker:Hide(); self.owner = nil; self:UnregisterEvent("GLOBAL_MOUSE_DOWN"); if self.filter then self.filter:ClearFocus() end end)
    m:SetScript("OnMouseWheel", function(self, delta) self:ScrollBy(-delta * 2) end)
    m.filter = UI.Search(m, 100, function(text) if m.filterText ~= text then m.filterText = text; m.offset = 0; m:Update() end end)
    m.filter:SetPoint("TOPLEFT", MENU_PAD + 4, -MENU_PAD); m.filter:SetPoint("TOPRIGHT", -MENU_PAD, -MENU_PAD)
    m.filter:SetHeight(20)
    m.filter:SetScript("OnEscapePressed", function() m:Hide() end)
    -- (0.45.8) Enter takes the highlighted row, else the first choice (a group's label is never one);
    -- Up and Down move the highlight (the filter box has the keyboard while the list is open)
    m.filter:SetScript("OnEnterPressed", function()
        local o = m.cursor and m.shown[m.cursor]
        if not o or o.header then o = nil; for _, x in ipairs(m.shown) do if not x.header then o = x break end end end
        if o then m:Pick(o) end
    end)
    m.filter:SetScript("OnArrowPressed", function(_, key)
        if key == "UP" then m:MoveCursor(-1) elseif key == "DOWN" then m:MoveCursor(1) end
    end)
    -- (0.45.5) the scrollbar is a real control: drag the thumb, or click the track to jump there
    m.bar = CreateFrame("Button", nil, m)
    m.bar:SetWidth(MENU_BAR_W); m.bar:SetFrameLevel(m:GetFrameLevel() + 5)
    m.bar:EnableMouse(true)
    m.track = m.bar:CreateTexture(nil, "ARTWORK"); m.track:SetWidth(MENU_BAR_W - 4); m.track:SetColorTexture(1, 1, 1, 0.08)
    m.thumb = m.bar:CreateTexture(nil, "OVERLAY"); m.thumb:SetWidth(MENU_BAR_W - 4)
    local function cursorFromTop()
        local _, cy = GetCursorPosition()
        local top = m.bar:GetTop()
        if not cy or not top then return nil end
        return top - cy / m.bar:GetEffectiveScale()
    end
    local function dragTo(rel)
        if not rel or not m.thumbH then return end
        local maxOff = math.max(0, #(m.shown or {}) - (m.visible or 0))
        local off = UI.ScrollOffsetFor(rel - (m.grab or 0), m.trackH, m.thumbH, maxOff)
        if off ~= m.offset then m.offset = off; m:Update() end
    end
    local function stopDrag()
        if m.dragging then m.dragging = nil; m.bar:SetScript("OnUpdate", nil); if m:IsShown() then m:Update() end end
    end
    m.bar:SetScript("OnMouseDown", function(_, button)
        if button ~= "LeftButton" or not m.thumbH or not m.thumb:IsShown() then return end
        local rel = cursorFromTop()
        if not rel then return end
        if rel >= m.thumbTop and rel <= m.thumbTop + m.thumbH then
            m.grab = rel - m.thumbTop          -- grabbed the thumb: the same point stays under the cursor
        else
            m.grab = m.thumbH / 2              -- clicked the track: jump so the thumb centres there
            dragTo(rel)
        end
        m.dragging = true
        m.bar:SetScript("OnUpdate", function()
            -- released anywhere (off the bar or off the list too): stop following the cursor
            if not m.dragging or (IsMouseButtonDown and not IsMouseButtonDown("LeftButton")) then return stopDrag() end
            dragTo(cursorFromTop())
        end)
    end)
    m.bar:SetScript("OnMouseUp", stopDrag)
    m.bar:SetScript("OnHide", stopDrag)
    m.rows = {}
    for i = 1, UI.MENU_MAX_ROWS do
        local r = CreateFrame("Button", nil, m)
        r:SetHeight(MENU_ROW_H)
        r.sel = r:CreateTexture(nil, "BACKGROUND"); r.sel:SetAllPoints()
        r.hl = r:CreateTexture(nil, "HIGHLIGHT"); r.hl:SetAllPoints()
        r.text = UI.Font(r, "GameFontHighlightSmall", "", "LEFT")
        r.text:SetPoint("LEFT", 8, 0); r.text:SetPoint("RIGHT", -6, 0); r.text:SetWordWrap(false)
        r.div = r:CreateTexture(nil, "ARTWORK"); r.div:SetHeight(1)
        r.div:SetPoint("BOTTOMLEFT", 6, 0); r.div:SetPoint("BOTTOMRIGHT", -6, 0)
        r:SetScript("OnClick", function(self) if self.opt and not self.opt.header then m:Pick(self.opt) end end)
        m.rows[i] = r
    end
    function m:ScrollBy(n)
        local maxOff = math.max(0, #self.shown - self.visible)
        self.offset = math.max(0, math.min(maxOff, (self.offset or 0) + n))
        self:Update()
    end
    -- (0.45.8) the keyboard highlight: steps over group labels, scrolls to stay in view
    function m:MoveCursor(by)
        local n = #self.shown
        if n == 0 then return end
        local at = self.cursor
        if not at then
            local cur = self.getValue and self.getValue()
            for i, o in ipairs(self.shown) do if o.value == cur then at = i end end
        end
        at = at or (by > 0 and 0 or n + 1)
        local i = at + by
        while i >= 1 and i <= n and self.shown[i].header do i = i + by end
        if i < 1 or i > n then return end
        self.cursor = i
        if i <= self.offset then self.offset = i - 1
        elseif i > self.offset + self.visible then self.offset = i - self.visible end
        -- (a label just above the first choice comes into view with it)
        if self.offset > 0 and self.shown[self.offset] and self.shown[self.offset].header and i == self.offset + 1 then self.offset = self.offset - 1 end
        self:Update()
    end
    function m:Pick(opt)
        if opt and opt.header then return end
        local set = self.setValue
        self:Hide()
        if set then set(opt.value) end
    end
    function m:Update()
        local q = (self.filterText or ""):lower()
        self.shown = {}
        for _, opt in ipairs(self.opts or {}) do
            -- (0.45.8) group labels show only in the unfiltered list
            if (q == "" or plainText(opt.text):lower():find(q, 1, true)) and not (opt.header and q ~= "") then self.shown[#self.shown + 1] = opt end
        end
        if self.cursor and (self.cursor > #self.shown or (self.shown[self.cursor] and self.shown[self.cursor].header)) then self.cursor = nil end
        local maxOff = math.max(0, #self.shown - self.visible)
        self.offset = math.max(0, math.min(maxOff, self.offset or 0))
        local a, cur = UI.accentColor or UI.GOLD, self.getValue and self.getValue()
        local top = self.useFilter and (MENU_PAD + MENU_FILTER_H) or MENU_PAD
        for i, r in ipairs(self.rows) do
            local opt = i <= self.visible and self.shown[i + self.offset]
            r:ClearAllPoints()
            r:SetPoint("TOPLEFT", MENU_PAD, -(top + (i - 1) * MENU_ROW_H))
            r:SetPoint("RIGHT", self, "RIGHT", -(MENU_PAD + MENU_BAR_W + 2), 0)
            r.opt = opt or nil
            if opt and opt.header then
                -- a group's label: gold, not a choice
                r.text:SetText(opt.text)
                local g = UI.GOLD or a
                r.text:SetTextColor(g[1], g[2], g[3])
                r.sel:Hide(); r.hl:SetColorTexture(0, 0, 0, 0)
                r.div:SetColorTexture(a[1], a[2], a[3], 0.35); r.div:Show()
                r:Show()
            elseif opt then
                r.text:SetText(opt.text)
                local c = opt.pinned and UI.GOLD or UI.INK
                r.text:SetTextColor(c[1], c[2], c[3])
                local isCursor = self.cursor and (i + self.offset) == self.cursor
                r.sel:SetColorTexture(a[1], a[2], a[3], isCursor and 0.38 or 0.22); r.sel:SetShown(opt.value == cur or isCursor and true or false)
                r.hl:SetColorTexture(a[1], a[2], a[3], 0.12)
                local nxt = self.shown[i + self.offset + 1]
                r.div:SetColorTexture(a[1], a[2], a[3], 0.35)
                r.div:SetShown(opt.pinned and nxt ~= nil and not nxt.pinned and true or false)
                r:Show()
            else
                r:Hide()
            end
        end
        local n = #self.shown
        local trackH = self.visible * MENU_ROW_H
        self.bar:ClearAllPoints(); self.bar:SetPoint("TOPRIGHT", -(MENU_PAD - 2), -top); self.bar:SetHeight(trackH)
        self.track:ClearAllPoints(); self.track:SetPoint("TOP", 0, 0); self.track:SetHeight(trackH)
        if n > self.visible then
            local th = math.max(16, trackH * self.visible / n)
            local tt = (trackH - th) * self.offset / (n - self.visible)
            self.trackH, self.thumbH, self.thumbTop = trackH, th, tt
            self.thumb:ClearAllPoints()
            self.thumb:SetPoint("TOP", 0, -tt)
            self.thumb:SetHeight(th); self.thumb:SetColorTexture(a[1], a[2], a[3], self.dragging and 1 or 0.8)
            self.bar:Show(); self.track:Show(); self.thumb:Show()
        else
            self.trackH, self.thumbH, self.thumbTop = nil, nil, nil
            self.bar:Hide(); self.track:Hide(); self.thumb:Hide()
        end
    end
    listMenu = m
    m:Hide()
    return m
end

-- Opens the themed scrolling list for a dropdown button; clicking the same button again closes it.
function UI.ListMenu(owner, opts, getValue, setValue)
    local m = menuFrame()
    if m:IsShown() and m.owner == owner then m:Hide(); return m end
    m:Hide()
    m.owner, m.opts, m.getValue, m.setValue = owner, opts or {}, getValue, setValue
    -- Room below and above the button, in this list's own units (any UI scale). The list goes on the side with more
    -- room and is sized to fit there, so it never has to be pushed back on screen over its own button: fewer rows
    -- first, then no filter box; if not even one row fits, nil (the caller opens the game's own menu instead).
    local s, os = m:GetEffectiveScale() or 1, owner.GetEffectiveScale and owner:GetEffectiveScale() or 1
    local bottom, topY = owner.GetBottom and owner:GetBottom(), owner.GetTop and owner:GetTop()
    local screenH = UIParent:GetHeight()
    local below, above
    if bottom and topY and screenH and screenH > 0 then
        below = bottom * os / s - 4
        above = screenH - topY * os / s - 4
    end
    local up = below and above > below or false
    local room = below and math.max(below, above) or math.huge
    local want = math.min(#m.opts, UI.MENU_MAX_ROWS)
    local function rowsFor(filterH) return math.min(want, math.floor((room - 2 * MENU_PAD - filterH) / MENU_ROW_H)) end
    m.useFilter = #m.opts > UI.MENU_MAX_ROWS
    m.visible = rowsFor(m.useFilter and MENU_FILTER_H or 0)
    if m.useFilter and m.visible < 3 then m.useFilter = false; m.visible = rowsFor(0) end
    if m.visible < 1 then m.owner = nil; return nil end
    m.filterText, m.cursor = "", nil
    m.filter:SetText(""); m.filter:SetShown(m.useFilter)
    local h = 2 * MENU_PAD + (m.useFilter and MENU_FILTER_H or 0) + m.visible * MENU_ROW_H
    -- (0.45.8) wide enough for the longest choice (a name and its place), up to 340
    local widest, probe = 0, m.rows[1] and m.rows[1].text
    if probe and probe.GetStringWidth then
        for _, opt in ipairs(m.opts) do
            probe:SetText(opt.text or "")
            widest = math.max(widest, probe:GetStringWidth() or 0)
        end
        probe:SetText("")
    end
    local need = widest + 8 + 6 + 2 * MENU_PAD + MENU_BAR_W + 4
    m:SetSize(math.min(340, math.max(owner.GetWidth and owner:GetWidth() or 0, 180, need)), h)
    m.height = h
    m:ClearAllPoints()
    if up then
        m:SetPoint("BOTTOMLEFT", owner, "TOPLEFT", 0, 2); m.opensUp = true
    else
        m:SetPoint("TOPLEFT", owner, "BOTTOMLEFT", 0, -2); m.opensUp = false
    end
    -- start with the current choice in view
    local cur, idx = getValue and getValue(), 1
    for i, opt in ipairs(m.opts) do if opt.value == cur then idx = i; break end end
    m.offset = math.max(0, idx - m.visible)
    m:Update()
    m:Show()
    if m.useFilter and m.filter.SetFocus then m.filter:SetFocus() end
    return m
end

function UI.Dropdown(parent, width, options, getValue, setValue, defaultText)
    local ok, dd = pcall(CreateFrame, "DropdownButton", nil, parent, "WowStyle1DropdownTemplate")
    if ok and dd and dd.SetupMenu then
        dd:SetWidth(width)
        if dd.SetDefaultText then dd:SetDefaultText(defaultText or "Select") end
        dd:SetupMenu(function(_, root)
            local opts = options()
            for _, opt in ipairs(opts) do
                if opt.header then
                    if root.CreateTitle then root:CreateTitle(opt.text) end
                else
                local r = root:CreateRadio(opt.text, function() return getValue() == opt.value end, function() setValue(opt.value) end, opt.value)
                -- (0.44.6) an option may carry a one-line explanation
                if opt.tooltip and type(r) == "table" and r.SetTooltip then
                    r:SetTooltip(function(tip) tip:SetText(opt.text); tip:AddLine(opt.tooltip, 1, 1, 1, true) end)
                end
                end
            end
            -- safety net if the game's menu ever opens for a long list: cap it and let it scroll
            if #opts > UI.MENU_MAX_ROWS and root.SetScrollMode then pcall(root.SetScrollMode, root, UI.MENU_MAX_ROWS * 20) end
        end)
        function dd:Refresh() if self.GenerateMenu then self:GenerateMenu() end end
        -- long lists open the themed scrolling list instead of the game's full-height menu
        local openMenu = dd.OpenMenu
        dd.OpenMenu = function(self, ...)
            local opts = options()
            if #opts > UI.MENU_MAX_ROWS then
                local m = UI.ListMenu(self, opts, getValue, function(v) setValue(v); if self.Refresh then self:Refresh() end end)
                if m then return m end          -- nil: no room for the list at all, the game's menu (capped) opens
            end
            if openMenu then return openMenu(self, ...) end
        end
        dd:HookScript("OnHide", function(self) if listMenu and listMenu.owner == self then listMenu:Hide() end end)
        return dd
    end
    local b = UI.Button(parent, defaultText or "Select", width, 22)
    function b:Refresh()
        local cur = getValue()
        for _, opt in ipairs(options()) do if opt.value == cur then self:SetText(opt.text); return end end
        self:SetText(defaultText or "Select")
    end
    b:SetScript("OnClick", function(self)
        local opts, cur, nextIdx = options(), getValue(), 1
        for i, opt in ipairs(opts) do if opt.value == cur then nextIdx = i % #opts + 1 end end
        for _ = 1, #opts do if opts[nextIdx] and opts[nextIdx].header then nextIdx = nextIdx % #opts + 1 end end
        if opts[nextIdx] and not opts[nextIdx].header then setValue(opts[nextIdx].value) end
        self:Refresh()
    end)
    b:Refresh()
    return b
end

function UI.EditBox(parent, w)
    local e = CreateFrame("EditBox", nil, parent, "InputBoxTemplate")
    e:SetSize(w or 120, 20)
    e:SetAutoFocus(false)
    e:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    e:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
    return e
end

function UI.Search(parent, w, onChange)
    local ok, e = pcall(CreateFrame, "EditBox", nil, parent, "SearchBoxTemplate")
    if not ok or not e then e = UI.EditBox(parent, w) end
    e:SetSize(w or 160, 20)
    e:SetAutoFocus(false)
    e:HookScript("OnTextChanged", function(self) onChange(self:GetText() or "") end)
    return e
end

-- A dark, warm panel (tavern wood) with a thin gold border
function UI.Panel(parent, alpha)
    local f = CreateFrame("Frame", nil, parent, BackdropTemplateMixin and "BackdropTemplate" or nil)
    if f.SetBackdrop then
        f:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
            edgeSize = 12, insets = { left = 3, right = 3, top = 3, bottom = 3 } })
        f:SetBackdropColor(0.06, 0.045, 0.03, alpha or 0.92)
        f:SetBackdropBorderColor(0.55, 0.42, 0.22, 1)
    end
    if UI.Skin then UI.Skin(f, "panel") end
    return f
end

-- A small ornamental divider:  ———— ◆ ————
function UI.Ornament(parent, width)
    local f = CreateFrame("Frame", nil, parent)
    width = width or 220
    f:SetSize(width, 10)
    f.left = f:CreateTexture(nil, "ARTWORK")
    f.left:SetPoint("LEFT", 0, 0); f.left:SetPoint("RIGHT", f, "CENTER", -8, 0); f.left:SetHeight(1)
    f.right = f:CreateTexture(nil, "ARTWORK")
    f.right:SetPoint("RIGHT", 0, 0); f.right:SetPoint("LEFT", f, "CENTER", 8, 0); f.right:SetHeight(1)
    f.gem = f:CreateTexture(nil, "ARTWORK")
    f.gem:SetSize(6, 6)
    f.gem:SetPoint("CENTER")
    if f.gem.SetRotation then pcall(f.gem.SetRotation, f.gem, math.pi / 4) end
    function f:SetColor(c)
        c = c or UI.GOLD
        self.left:SetColorTexture(c[1], c[2], c[3], 0.7)
        self.right:SetColorTexture(c[1], c[2], c[3], 0.7)
        self.gem:SetColorTexture(c[1], c[2], c[3], 1)
        if self.left.SetGradient and CreateColor then
            pcall(self.left.SetGradient, self.left, "HORIZONTAL", CreateColor(c[1], c[2], c[3], 0), CreateColor(c[1], c[2], c[3], 0.8))
            pcall(self.right.SetGradient, self.right, "HORIZONTAL", CreateColor(c[1], c[2], c[3], 0.8), CreateColor(c[1], c[2], c[3], 0))
        end
    end
    f:SetColor()
    return f
end

------------------------------------------------------------------------
-- Scrolling list
------------------------------------------------------------------------
local function buildRow(row, h)
    row:SetHeight(h)
    row:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    local a = UI.accentColor or UI.GOLD
    row.stripe = row:CreateTexture(nil, "BACKGROUND", nil, -1)
    row.stripe:SetAllPoints()
    row.stripe:SetColorTexture(1, 1, 1, 0.035)
    row.stripe:Hide()
    row.hl = row:CreateTexture(nil, "HIGHLIGHT")
    row.hl:SetAllPoints()
    row.hl:SetColorTexture(a[1], a[2], a[3], 0.10)
    row.sel = row:CreateTexture(nil, "BACKGROUND")
    row.sel:SetAllPoints()
    row.sel:SetColorTexture(a[1], a[2], a[3], 0.20)
    row.sel:Hide()
    row.icon = row:CreateTexture(nil, "ARTWORK")
    row.icon:SetSize(math.min(h - 6, 26), math.min(h - 6, 26))
    row.icon:SetPoint("LEFT", 4, 0)
    row.text = UI.Font(row, "GameFontHighlight", "", "LEFT")
    row.text:SetPoint("TOPLEFT", 36, -4)
    row.text:SetPoint("RIGHT", -70, 0)
    row.text:SetWordWrap(false)
    row.sub = UI.Font(row, "GameFontDisableSmall", "", "LEFT")
    row.sub:SetPoint("BOTTOMLEFT", 36, 4)
    row.sub:SetPoint("RIGHT", -6, 0)
    row.sub:SetWordWrap(false)
    row.right = UI.Font(row, "GameFontHighlightSmall", "", "RIGHT")
    row.right:SetPoint("TOPRIGHT", -6, -5)
    row:SetScript("OnEnter", function(self) if self.onEnter then self.onEnter(self) end end)
    row:SetScript("OnLeave", function() GameTooltip_Hide() end)
end

-- extentOf (0.44.5, optional): a row's own height from its data (data.extent), for lists that mix tall and
-- short rows (the tales with their company under them); rows without one keep rowHeight
function UI.List(parent, rowHeight, setup, onClick, extentOf)
    local holder = CreateFrame("Frame", nil, parent)
    local box = CreateFrame("Frame", nil, holder, "WowScrollBoxList")
    local bar = CreateFrame("EventFrame", nil, holder, "MinimalScrollBar")
    box:SetPoint("TOPLEFT", 2, -2)
    box:SetPoint("BOTTOMRIGHT", -16, 2)
    bar:SetPoint("TOPLEFT", box, "TOPRIGHT", 3, 0)
    bar:SetPoint("BOTTOMLEFT", box, "BOTTOMRIGHT", 3, 0)
    local view = CreateScrollBoxListLinearView()
    view:SetElementExtent(rowHeight)
    if extentOf and view.SetElementExtentCalculator then
        view:SetElementExtentCalculator(function(_, data) return extentOf(data) or rowHeight end)
    end
    view:SetElementInitializer("Button", function(row, data)
        if not row.tsBuilt then buildRow(row, rowHeight); row.tsBuilt = true end
        if extentOf then row:SetHeight(extentOf(data) or rowHeight) end
        row.data = data
        row.onEnter = nil
        row.text:SetText(""); row.sub:SetText(""); row.right:SetText(""); row.icon:SetTexture(nil)
        setup(row, data)
        row.sel:SetShown(holder.selectedKey ~= nil and data.key == holder.selectedKey)
        local a = UI.accentColor or UI.GOLD
        row.sel:SetColorTexture(a[1], a[2], a[3], 0.20)
        row.hl:SetColorTexture(a[1], a[2], a[3], 0.10)
        local i = holder.index and holder.index[data]
        row.stripe:SetShown(UI.rowStripes and i ~= nil and i % 2 == 0 or false)
        row:SetScript("OnClick", function(self, button) if onClick then onClick(self.data, button, self) end end)
    end)
    ScrollUtil.InitScrollBoxListWithScrollBar(box, bar, view)
    holder.box = box
    holder.empty = UI.Font(holder, "GameFontDisable", "", "CENTER")
    holder.empty:SetPoint("LEFT", 16, 0)
    holder.empty:SetPoint("RIGHT", -30, 0)
    holder.empty:SetWordWrap(true)
    function holder:SetData(list, emptyText)
        self.list = list
        self.index = setmetatable({}, { __mode = "k" })
        for i, d in ipairs(list) do self.index[d] = i end
        box:SetDataProvider(CreateDataProvider(list), ScrollBoxConstants and ScrollBoxConstants.RetainScrollPosition)
        self.empty:SetText(#list == 0 and (emptyText or "") or "")
    end
    function holder:Select(key)
        self.selectedKey = key
        box:ForEachFrame(function(row) row.sel:SetShown(row.data ~= nil and key ~= nil and row.data.key == key) end)
    end
    return holder
end

------------------------------------------------------------------------
-- Copy box (for /ts meters and sharing a tale)
------------------------------------------------------------------------
local copyBox
function TS:ShowCopyBox(title, text)
    if not copyBox then
        local f = CreateFrame("Frame", "TavernScribeCopyFrame", UIParent, "ButtonFrameTemplate")
        copyBox = f
        f:SetSize(620, 420)
        f:SetPoint("CENTER")
        f:SetFrameStrata("DIALOG")
        f:SetToplevel(true)
        f:EnableMouse(true)
        f:SetMovable(true)
        f:RegisterForDrag("LeftButton")
        f:SetScript("OnDragStart", f.StartMoving)
        f:SetScript("OnDragStop", f.StopMovingOrSizing)
        if ButtonFrameTemplate_HidePortrait then pcall(ButtonFrameTemplate_HidePortrait, f) end
        if f.Inset then f.Inset:Hide() end
        tinsert(UISpecialFrames, "TavernScribeCopyFrame")
        if UI.Skin then UI.Skin(f, "frame") end
        local sf = CreateFrame("ScrollFrame", nil, f, "UIPanelScrollFrameTemplate")
        sf:SetPoint("TOPLEFT", 14, -30)
        sf:SetPoint("BOTTOMRIGHT", -32, 34)
        local eb = CreateFrame("EditBox", nil, sf)
        eb:SetMultiLine(true)
        eb:SetFontObject(ChatFontNormal or "GameFontHighlightSmall")
        eb:SetWidth(560)
        eb:SetAutoFocus(false)
        eb:SetScript("OnEscapePressed", function() f:Hide() end)
        sf:SetScrollChild(eb)
        f.edit = eb
        local hint = UI.Font(f, "GameFontDisableSmall", "Ctrl+A then Ctrl+C to copy.", "LEFT")
        hint:SetPoint("BOTTOMLEFT", 14, 12)
    end
    if copyBox.SetTitle then copyBox:SetTitle(title) end
    copyBox.edit:SetText(text)
    copyBox:Show()
    copyBox.edit:SetFocus()
    copyBox.edit:HighlightText()
end

------------------------------------------------------------------------
-- (0.40) A writing dialog: a title, a line about who will see it, a multiline editor with a character limit,
-- Save and Cancel. Used for journal entries and testimony. One dialog, reused.
------------------------------------------------------------------------
local writer
function UI.WriteDialog(title, notice, text, maxLetters, onSave)
    if not writer then
        local f = CreateFrame("Frame", "TavernScribeWriteFrame", UIParent, "ButtonFrameTemplate")
        writer = f
        f:SetSize(460, 300)
        f:SetPoint("CENTER", 0, 60)
        f:SetFrameStrata("DIALOG")
        f:SetToplevel(true)
        f:EnableMouse(true)
        f:SetMovable(true)
        f:RegisterForDrag("LeftButton")
        f:SetScript("OnDragStart", f.StartMoving)
        f:SetScript("OnDragStop", f.StopMovingOrSizing)
        if ButtonFrameTemplate_HidePortrait then pcall(ButtonFrameTemplate_HidePortrait, f) end
        if f.Inset then f.Inset:Hide() end
        tinsert(UISpecialFrames, "TavernScribeWriteFrame")
        if UI.Skin then UI.Skin(f, "frame") end
        f.notice = UI.Font(f, "GameFontHighlightSmall", "", "LEFT")
        f.notice:SetPoint("TOPLEFT", 16, -30)
        f.notice:SetPoint("RIGHT", -16, 0)
        f.notice:SetWordWrap(true)
        local sf = CreateFrame("ScrollFrame", nil, f, "UIPanelScrollFrameTemplate")
        sf:SetPoint("TOPLEFT", 16, -70)
        sf:SetPoint("BOTTOMRIGHT", -34, 44)
        local eb = CreateFrame("EditBox", nil, sf)
        eb:SetMultiLine(true)
        eb:SetFontObject(ChatFontNormal or "GameFontHighlight")
        eb:SetWidth(400)
        eb:SetAutoFocus(false)
        eb:SetScript("OnEscapePressed", function() f:Hide() end)
        eb:SetScript("OnTextChanged", function(self)
            local n = #(self:GetText() or "")
            f.count:SetText(n .. " / " .. (f.max or 0))
        end)
        sf:SetScrollChild(eb)
        f.edit = eb
        f.count = UI.Font(f, "GameFontDisableSmall", "", "LEFT")
        f.count:SetPoint("BOTTOMLEFT", 18, 18)
        f.save = UI.Button(f, "Save", 90, 22, function()
            local t = f.edit:GetText() or ""
            f:Hide()
            if f.onSave then f.onSave(t) end
        end)
        f.save:SetPoint("BOTTOMRIGHT", -14, 12)
        f.cancel = UI.Button(f, "Cancel", 90, 22, function() f:Hide() end)
        f.cancel:SetPoint("RIGHT", f.save, "LEFT", -6, 0)
    end
    local f = writer
    if f.SetTitle then f:SetTitle(title or "") end
    f.notice:SetText(notice or "")
    f.max = maxLetters or 1000
    if f.edit.SetMaxLetters then f.edit:SetMaxLetters(f.max) end
    f.onSave = onSave
    f.edit:SetText(text or "")
    f.count:SetText(#(text or "") .. " / " .. f.max)
    f:Show()
    f.edit:SetFocus()
    return f
end
