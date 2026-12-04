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

function UI.Dropdown(parent, width, options, getValue, setValue, defaultText)
    local ok, dd = pcall(CreateFrame, "DropdownButton", nil, parent, "WowStyle1DropdownTemplate")
    if ok and dd and dd.SetupMenu then
        dd:SetWidth(width)
        if dd.SetDefaultText then dd:SetDefaultText(defaultText or "Select") end
        dd:SetupMenu(function(_, root)
            for _, opt in ipairs(options()) do
                root:CreateRadio(opt.text, function() return getValue() == opt.value end, function() setValue(opt.value) end, opt.value)
            end
        end)
        function dd:Refresh() if self.GenerateMenu then self:GenerateMenu() end end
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
        if opts[nextIdx] then setValue(opts[nextIdx].value) end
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

function UI.List(parent, rowHeight, setup, onClick)
    local holder = CreateFrame("Frame", nil, parent)
    local box = CreateFrame("Frame", nil, holder, "WowScrollBoxList")
    local bar = CreateFrame("EventFrame", nil, holder, "MinimalScrollBar")
    box:SetPoint("TOPLEFT", 2, -2)
    box:SetPoint("BOTTOMRIGHT", -16, 2)
    bar:SetPoint("TOPLEFT", box, "TOPRIGHT", 3, 0)
    bar:SetPoint("BOTTOMLEFT", box, "BOTTOMRIGHT", 3, 0)
    local view = CreateScrollBoxListLinearView()
    view:SetElementExtent(rowHeight)
    view:SetElementInitializer("Button", function(row, data)
        if not row.tsBuilt then buildRow(row, rowHeight); row.tsBuilt = true end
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
