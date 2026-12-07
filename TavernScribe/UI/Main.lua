-- TavernScribe: the main window
local ADDON, TS = ...
local UI = TS.UI

TS.tabs = {}
function TS:RegisterTab(tab) table.insert(self.tabs, tab) end

local function createFrame()
    local f = CreateFrame("Frame", "TavernScribeFrame", UIParent, "ButtonFrameTemplate")
    local saved = TS.db.settings.window
    f:SetSize(saved and saved.w or 900, saved and saved.h or 600)
    if saved and saved.point then
        f:SetPoint(saved.point, UIParent, saved.point, saved.x or 0, saved.y or 0)
    else
        f:SetPoint("CENTER")
    end
    f:SetFrameStrata("HIGH")
    f:SetToplevel(true)
    f:EnableMouse(true)
    f:SetMovable(true)
    f:SetClampedToScreen(true)
    f:RegisterForDrag("LeftButton")
    local function remember()
        local point, _, _, x, y = f:GetPoint(1)
        TS.db.settings.window = { w = math.floor(f:GetWidth() + 0.5), h = math.floor(f:GetHeight() + 0.5), point = point, x = x, y = y }
    end
    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", function() f:StopMovingOrSizing(); remember() end)
    -- resizable from the bottom-right corner
    if f.SetResizable then f:SetResizable(true) end
    if f.SetResizeBounds then pcall(f.SetResizeBounds, f, 780, 520, 1800, 1200)
    elseif f.SetMinResize then pcall(f.SetMinResize, f, 780, 520) end
    local grip = CreateFrame("Button", nil, f)
    grip:SetSize(16, 16)
    grip:SetPoint("BOTTOMRIGHT", -4, 4)
    grip:SetFrameLevel((f:GetFrameLevel() or 1) + 20)
    pcall(grip.SetNormalTexture, grip, "Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
    pcall(grip.SetHighlightTexture, grip, "Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight")
    pcall(grip.SetPushedTexture, grip, "Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Down")
    grip:SetScript("OnMouseDown", function() f:StartSizing("BOTTOMRIGHT") end)
    grip:SetScript("OnMouseUp", function() f:StopMovingOrSizing(); remember(); TS:RefreshUI() end)
    f.grip = grip
    f:SetScript("OnSizeChanged", function() TS.Debounce("resize", 0.15, function() TS:RefreshUI() end) end)
    if ButtonFrameTemplate_HidePortrait then pcall(ButtonFrameTemplate_HidePortrait, f) end
    if f.SetTitle then f:SetTitle("TavernScribe") end
    if f.Inset then f.Inset:Hide() end
    tinsert(UISpecialFrames, "TavernScribeFrame")
    UI.Skin(f, "frame") -- background, border and title follow the chosen look

    f.panels = {}
    f.Tabs = {}
    table.sort(TS.tabs, function(a, b) return a.order < b.order end)
    for i, tab in ipairs(TS.tabs) do
        local p = CreateFrame("Frame", nil, f)
        p:SetPoint("TOPLEFT", 12, -30)
        p:SetPoint("BOTTOMRIGHT", -10, 12)
        p:Hide()
        p.tab = tab
        f.panels[i] = p
        local t = CreateFrame("Button", "TavernScribeFrameTab" .. i, f, "PanelTabButtonTemplate")
        t:SetText(tab.title)
        t:SetID(i)
        if i == 1 then t:SetPoint("TOPLEFT", f, "BOTTOMLEFT", 12, 2)
        else t:SetPoint("LEFT", f.Tabs[i - 1], "RIGHT", 2, 0) end
        t:SetScript("OnClick", function() TS:SelectTab(i) end)
        if PanelTemplates_TabResize then pcall(PanelTemplates_TabResize, t, 0) end
        UI.Skin(t, "tab")
        f.Tabs[i] = t
    end
    if PanelTemplates_SetNumTabs then PanelTemplates_SetNumTabs(f, #TS.tabs) end
    f:SetScript("OnShow", function() TS:RefreshUI() end)
    return f
end

function TS:TabIndex(key)
    for i, t in ipairs(self.tabs) do if t.key == key then return i end end
end

function TS:SelectTab(i)
    local f = self.frame_ui
    if not f then return end
    self.selectedTab = i
    for j, p in ipairs(f.panels) do
        if j == i then
            if not p.built then p.tab.build(p); p.built = true end
            p:Show()
        else
            p:Hide()
        end
    end
    if PanelTemplates_SetTab then PanelTemplates_SetTab(f, i) end
    self:RefreshUI()
end

function TS:ShowUI(key)
    if not self.frame_ui then self.frame_ui = createFrame() end
    self.frame_ui:Show()
    self:SelectTab((key and self:TabIndex(key)) or self.selectedTab or 1)
end

function TS:ToggleUI()
    if self.frame_ui and self.frame_ui:IsShown() then self.frame_ui:Hide() else self:ShowUI() end
end

function TS:RefreshUI()
    local f = self.frame_ui
    if not f or not f:IsShown() then return end
    -- (0.44.1) a vote put off shows on the Tales tab
    local ti = self:TabIndex("tales")
    if ti and f.Tabs[ti] then
        local n = self.PendingVotes and self:PendingVotes() or 0
        f.Tabs[ti]:SetText(n > 0 and "Tales |cffff9933(vote pending)|r" or "Tales")
    end
    local p = f.panels[self.selectedTab or 1]
    if p and p.built and p.tab.refresh then
        local ok, err = pcall(p.tab.refresh, p)
        if not ok then TS.CaptureError("refresh " .. p.tab.key, err) end
    end
end
TS:On("TALES_CHANGED", function() TS.Debounce("refresh", 0.2, function() TS:RefreshUI() end) end)
