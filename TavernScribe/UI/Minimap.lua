-- TavernScribe: the minimap button (0.44.7)
-- A round button on the minimap's edge: left-click opens or closes TavernScribe, right-click a small menu
-- (Tales, Cards, Adventurers, Options, Hide button), drag it around the edge. Its place and whether it shows
-- are kept per account in TavernScribeDB.minimap (an optional new field; nothing else in the save changes).
-- No library is bundled: when another addon has loaded LibDataBroker, a launcher is also offered to it, so
-- Titan Panel, ElvUI and other button collectors can show TavernScribe too.
local ADDON, TS = ...
local UI = TS.UI

local ICON = "Interface\\Icons\\INV_Misc_Book_09"
TS.MINIMAP_DEFAULT_ANGLE = 200

local function mm()
    TS.db.minimap = TS.db.minimap or {}
    local m = TS.db.minimap
    if type(m.angle) ~= "number" then m.angle = TS.MINIMAP_DEFAULT_ANGLE end
    return m
end
TS.MinimapSettings = mm

local atan2 = math.atan2 or function(y, x) return math.atan(y, x) end

-- which quarters of a minimap shape are round (the rest are square corners), as LibDBIcon reads them
local SHAPES = {
    ["ROUND"] = { true, true, true, true },
    ["SQUARE"] = { false, false, false, false },
    ["CORNER-TOPLEFT"] = { false, false, false, true },
    ["CORNER-TOPRIGHT"] = { false, false, true, false },
    ["CORNER-BOTTOMLEFT"] = { false, true, false, false },
    ["CORNER-BOTTOMRIGHT"] = { true, false, false, false },
    ["SIDE-LEFT"] = { false, true, false, true },
    ["SIDE-RIGHT"] = { true, false, true, false },
    ["SIDE-TOP"] = { false, false, true, true },
    ["SIDE-BOTTOM"] = { true, true, false, false },
    ["TRICORNER-TOPLEFT"] = { false, true, true, true },
    ["TRICORNER-TOPRIGHT"] = { true, false, true, true },
    ["TRICORNER-BOTTOMLEFT"] = { true, true, false, true },
    ["TRICORNER-BOTTOMRIGHT"] = { true, true, true, false },
}

-- Where the button sits for an angle (degrees, 0 = east, counter-clockwise) on a minimap of width w and
-- height h: the offset from the minimap's centre. On a round edge it rides the circle; in a square corner it
-- is pushed out to the corner and clamped to the edge, so it hugs a square minimap too.
function TS.MinimapButtonOffset(angle, w, h, shape)
    local a = math.rad(angle or TS.MINIMAP_DEFAULT_ANGLE)
    local x, y = math.cos(a), math.sin(a)
    local q = 1
    if x < 0 then q = q + 1 end
    if y > 0 then q = q + 2 end
    local hw, hh = (w or 140) / 2 + 5, (h or 140) / 2 + 5
    local quad = SHAPES[shape or "ROUND"] or SHAPES.ROUND
    if quad[q] then
        return x * hw, y * hh
    end
    local dw, dh = math.sqrt(2 * hw * hw) - 10, math.sqrt(2 * hh * hh) - 10
    return math.max(-hw, math.min(x * dw, hw)), math.max(-hh, math.min(y * dh, hh))
end

-- the angle (0 to 360) from the minimap's centre to a point
function TS.MinimapAngleFor(dx, dy)
    return math.deg(atan2(dy, dx)) % 360
end

local button, menu

local function place()
    if not button then return end
    local shape = GetMinimapShape and GetMinimapShape() or "ROUND"
    local x, y = TS.MinimapButtonOffset(mm().angle, Minimap:GetWidth(), Minimap:GetHeight(), shape)
    button:ClearAllPoints()
    button:SetPoint("CENTER", Minimap, "CENTER", x, y)
    button.x, button.y = x, y
end
TS.PlaceMinimapButton = place

-- while dragging: follow the cursor around the edge
local function dragUpdate(self)
    local mx, my = Minimap:GetCenter()
    if not mx then return end
    local cx, cy = GetCursorPosition()
    local scale = Minimap:GetEffectiveScale() or 1
    mm().angle = TS.MinimapAngleFor(cx / scale - mx, cy / scale - my)
    place()
end

local MENU = {
    { text = "Tales", run = function() TS:ShowUI("tales") end },
    { text = "Cards", run = function() TS:ShowUI("cards") end },
    { text = "Adventurers", run = function() TS:ShowUI("adventurers") end },
    { text = "Options", run = function() TS:ShowUI("options") end },
    { text = "Hide button", run = function() TS:SetMinimapButtonShown(false); TS.Print("Minimap button hidden. /ts minimap brings it back (or the Options tab).") end },
}
TS.MINIMAP_MENU = MENU

local function showMenu(anchor)
    if not menu then
        menu = CreateFrame("Frame", "TavernScribeMinimapMenu", UIParent, BackdropTemplateMixin and "BackdropTemplate" or nil)
        menu:SetFrameStrata("DIALOG")
        menu:SetSize(130, 12 + #MENU * 18)
        menu:EnableMouse(true)
        if menu.SetBackdrop then
            menu:SetBackdrop({ bgFile = "Interface\\Tooltips\\UI-Tooltip-Background", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
                tile = true, tileSize = 16, edgeSize = 12, insets = { left = 3, right = 3, top = 3, bottom = 3 } })
            menu:SetBackdropColor(0.06, 0.05, 0.04, 0.95)
        end
        menu.items = {}
        for i, it in ipairs(MENU) do
            local b = CreateFrame("Button", nil, menu)
            b:SetSize(118, 18)
            b:SetPoint("TOPLEFT", 6, -6 - (i - 1) * 18)
            b.text = UI.Font(b, "GameFontHighlight", it.text, "LEFT")
            b.text:SetPoint("LEFT", 4, 0)
            b.hl = b:CreateTexture(nil, "HIGHLIGHT"); b.hl:SetAllPoints(); b.hl:SetColorTexture(1, 0.85, 0.4, 0.15)
            b:SetScript("OnClick", function() menu:Hide(); it.run() end)
            menu.items[i] = b
        end
        tinsert(UISpecialFrames, "TavernScribeMinimapMenu")
        -- closes on its own after a while without the cursor
        menu:SetScript("OnUpdate", function(self, el)
            if self:IsMouseOver() or (button and button:IsMouseOver()) then self.idle = 0 return end
            self.idle = (self.idle or 0) + (el or 0)
            if self.idle > 2.5 then self:Hide() end
        end)
    end
    menu.idle = 0
    menu:ClearAllPoints()
    menu:SetPoint("TOPRIGHT", anchor, "BOTTOMLEFT", 8, 8)
    menu:Show()
end
TS.ShowMinimapMenu = showMenu

function TS:MinimapClick(which)
    if which == "RightButton" then
        if menu and menu:IsShown() then menu:Hide() else showMenu(button or Minimap) end
    else
        if menu then menu:Hide() end
        self:ToggleUI()
    end
end

local function tooltip(tt)
    tt:AddLine("TavernScribe |cffaaaaaa" .. tostring(TS.version or "") .. "|r")
    tt:AddLine("Left-click: open or close", 1, 1, 1)
    tt:AddLine("Right-click: menu (Tales, Cards, Adventurers, Options)", 1, 1, 1)
    tt:AddLine("Drag: move around the minimap", 1, 1, 1)
end

local function create()
    if button then return button end
    button = CreateFrame("Button", "TavernScribeMinimapButton", Minimap)
    button:SetSize(31, 31)
    button:SetFrameStrata("MEDIUM")
    button:SetFrameLevel(8)
    button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    button:RegisterForDrag("LeftButton")
    button:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
    local bg = button:CreateTexture(nil, "BACKGROUND")
    bg:SetTexture("Interface\\Minimap\\UI-Minimap-Background")
    bg:SetSize(20, 20); bg:SetPoint("CENTER", 0, 1)
    local icon = button:CreateTexture(nil, "ARTWORK")
    icon:SetTexture(ICON)
    icon:SetSize(18, 18); icon:SetPoint("CENTER", 0, 1)
    icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    button.icon = icon
    local border = button:CreateTexture(nil, "OVERLAY")
    border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
    border:SetSize(53, 53); border:SetPoint("TOPLEFT")
    button:SetScript("OnClick", function(self, which) TS:MinimapClick(which) end)
    button:SetScript("OnDragStart", function(self)
        self.dragging = true
        GameTooltip:Hide()
        self:SetScript("OnUpdate", dragUpdate)
    end)
    button:SetScript("OnDragStop", function(self)
        self.dragging = nil
        self:SetScript("OnUpdate", nil)
        place()
    end)
    button:SetScript("OnEnter", function(self)
        if self.dragging then return end
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        tooltip(GameTooltip)
        GameTooltip:Show()
    end)
    button:SetScript("OnLeave", function() GameTooltip:Hide() end)
    place()
    return button
end

function TS:MinimapButton() return button end

function TS:SetMinimapButtonShown(on)
    mm().hide = (not on) or nil
    if on then create():Show(); place() elseif button then button:Hide() end
    if menu and not on then menu:Hide() end
    self:RefreshUI()
end

function TS:MinimapButtonShown() return not mm().hide end

-- a launcher for button collectors, when another addon has loaded LibDataBroker (none is bundled here)
local function broker()
    local LDB = LibStub and LibStub("LibDataBroker-1.1", true)
    if not LDB or TS.ldb then return end
    TS.ldb = LDB:NewDataObject("TavernScribe", {
        type = "launcher", text = "TavernScribe", icon = ICON,
        OnClick = function(_, which) TS:MinimapClick(which) end,
        OnTooltipShow = function(tt) tooltip(tt) end,
    })
end

-- (0.44.15) Make sure the button is up after login. Only an explicit hide (minimap.hide = true) keeps it down;
-- a missing setting means shown. PLAYER_LOGIN can come before the minimap has its final size, and button
-- collectors (One For All and the like) sweep and hide minimap buttons during login, so the button is shown
-- again on entering the world and once more 2 s and 6 s later. A button a collector has re-parented is left
-- where the collector put it (no position fight); we only make sure our own Show state is on.
function TS:EnsureMinimapButton()
    if not TS.db or not TS:MinimapButtonShown() then return end
    local b = create()
    if b:GetParent() == Minimap then place() end
    if not b:IsShown() then b:Show() end
end

local function ensureSoon()
    TS:EnsureMinimapButton()
    if C_Timer and C_Timer.After then
        C_Timer.After(2, function() TS:EnsureMinimapButton() end)
        C_Timer.After(6, function() TS:EnsureMinimapButton() end)
    end
end

TS:On("READY", function()
    if not TS.db then return end
    pcall(broker)
    ensureSoon()
end)

local pew = CreateFrame("Frame")
pew:RegisterEvent("PLAYER_ENTERING_WORLD")
pew:SetScript("OnEvent", function(self)
    self:UnregisterEvent("PLAYER_ENTERING_WORLD")
    ensureSoon()
end)

-- /ts minimap (show or hide it), /ts minimap show, /ts minimap hide, /ts minimap reset
local slash = SlashCmdList.TAVERNSCRIBE
SlashCmdList.TAVERNSCRIBE = function(msg)
    local m = (msg or ""):lower():gsub("^%s+", ""):gsub("%s+$", "")
    local arg = m:match("^minimap%s*(.*)$")
    if not arg then return slash(msg) end
    if arg == "reset" then
        mm().angle = TS.MINIMAP_DEFAULT_ANGLE
        TS:SetMinimapButtonShown(true)
        TS.Print("Minimap button back in its usual place.")
        return
    end
    local on
    if arg == "show" then on = true elseif arg == "hide" then on = false else
        -- a plain toggle: if the setting says shown but something else has hidden the button, show it (one command, not two)
        on = not (TS:MinimapButtonShown() and button and button:IsShown())
    end
    TS:SetMinimapButtonShown(on)
    TS.Print("Minimap button " .. (on and "shown." or "hidden. /ts minimap shows it again."))
end
