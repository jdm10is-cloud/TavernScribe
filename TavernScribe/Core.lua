-- TavernScribe: tales of your adventures, award cards, and a memory for the people you meet.
-- A GuildWorks companion that works on its own. It never touches GuildWorks' files or data.
local ADDON, TS = ...
_G.TavernScribe = TS

TS.version = (C_AddOns and C_AddOns.GetAddOnMetadata and C_AddOns.GetAddOnMetadata(ADDON, "Version"))
    or (GetAddOnMetadata and GetAddOnMetadata(ADDON, "Version")) or "0.1"

------------------------------------------------------------------------
-- Printing
------------------------------------------------------------------------
local TAG = "|cffc8a165TavernScribe|r"
function TS.Print(...)
    local parts = {}
    for i = 1, select("#", ...) do parts[#parts + 1] = tostring((select(i, ...))) end
    print(TAG .. ": " .. table.concat(parts, " "))
end
function TS.Debug(...)
    if TS.db and TS.db.settings.debug then TS.Print("|cff888888[debug]|r", ...) end
end
-- (0.39) every error with its date, time and addon version; this login's errors are also kept apart, so an old
-- error in the history is never mistaken for a new one
TS.sessionErrors = {}
function TS.CaptureError(where, err)
    local line = date("%m-%d %H:%M") .. " [" .. tostring(TS.version or "?") .. "] " .. tostring(where) .. ": " .. tostring(err)
    table.insert(TS.sessionErrors, 1, line)
    while #TS.sessionErrors > 30 do table.remove(TS.sessionErrors) end
    if TS.db then
        TS.db.lastErrors = TS.db.lastErrors or {}
        table.insert(TS.db.lastErrors, 1, line)
        while #TS.db.lastErrors > 30 do table.remove(TS.db.lastErrors) end
    end
    TS.Debug("error in", where, err)
end
function TS.Safe(where, fn, ...)
    local ok, err = pcall(fn, ...)
    if not ok then TS.CaptureError(where, err) end
    return ok
end

------------------------------------------------------------------------
-- Events (several handlers per event)
------------------------------------------------------------------------
local frame = CreateFrame("Frame")
TS.frame = frame
local handlers = {}
function TS:RegisterEvent(event, fn)
    if not handlers[event] then
        handlers[event] = {}
        local ok = pcall(frame.RegisterEvent, frame, event)
        if not ok then TS.Debug("event not available:", event) end
    end
    table.insert(handlers[event], fn)
end
frame:SetScript("OnEvent", function(_, event, ...)
    for _, fn in ipairs(handlers[event] or {}) do
        local ok, err = pcall(fn, TS, ...)
        if not ok then TS.CaptureError(event, err) end
    end
end)

-- Internal callbacks
local callbacks = {}
function TS:On(name, fn)
    callbacks[name] = callbacks[name] or {}
    table.insert(callbacks[name], fn)
end
function TS:Fire(name, ...)
    for _, fn in ipairs(callbacks[name] or {}) do
        local ok, err = pcall(fn, TS, ...)
        if not ok then TS.CaptureError(name, err) end
    end
end

------------------------------------------------------------------------
-- Small helpers
------------------------------------------------------------------------
function TS.now()
    if GetServerTime then return GetServerTime() end
    return time()
end

local B36 = "0123456789abcdefghijklmnopqrstuvwxyz"
function TS.b36(n)
    n = math.floor(tonumber(n) or 0)
    if n == 0 then return "0" end
    local neg = n < 0
    if neg then n = -n end
    local s = ""
    while n > 0 do
        local r = n % 36
        s = B36:sub(r + 1, r + 1) .. s
        n = math.floor(n / 36)
    end
    return (neg and "-" or "") .. s
end
function TS.unb36(s) return tonumber(s or "", 36) end

-- Small stable string hash (djb2), for run ids and seeds
function TS.hash(s)
    local h = 5381
    for i = 1, #s do h = (h * 33 + s:byte(i)) % 2147483647 end
    return h
end

function TS.split(s, sep)
    local out = {}
    if not s or s == "" then return out end
    local pat = "([^" .. sep .. "]*)" .. sep .. "?"
    for piece in (s .. sep):gmatch("([^" .. sep .. "]*)" .. sep) do out[#out + 1] = piece end
    return out
end

function TS.secret(v)
    return issecretvalue and issecretvalue(v) or false
end

function TS.Debounce(key, delay, fn)
    TS.debounce = TS.debounce or {}
    if TS.debounce[key] then return end
    TS.debounce[key] = true
    C_Timer.After(delay, function()
        TS.debounce[key] = nil
        fn()
    end)
end

------------------------------------------------------------------------
-- Names. On Forever characters have a first name and a surname ("Elowen Ashby");
-- elsewhere names are "Name-Realm". One canonical form is used everywhere.
------------------------------------------------------------------------
function TS.myRealm()
    return (GetNormalizedRealmName and GetNormalizedRealmName()) or (GetRealmName and GetRealmName():gsub("%s", "")) or ""
end
function TS.DetectNames()
    local _, second = UnitName("player")
    TS.surnames = (second ~= nil and second ~= "")
end

-- Known full names by first name (from groups and the guild roster), to resolve "Ashby" -> "Ashby Elowen"
TS.firstNames = {}
function TS.RememberName(full)
    if not full or not TS.surnames then return end
    local first = full:match("^(%S+) ")
    if first then
        first = first:lower()
        if TS.firstNames[first] == nil then TS.firstNames[first] = full
        elseif TS.firstNames[first] ~= full then TS.firstNames[first] = false end
    end
end

function TS.full(name)
    if not name or name == "" or TS.secret(name) then return nil end
    if TS.surnames then
        name = name:gsub("^%s+", ""):gsub("%s+$", "")
        if name:find(" ", 1, true) then return (name:gsub("%-[^%s]*$", "")) end
        local a, b = name:match("^(.-)%-(.+)$")
        if a and a ~= "" then
            if b == TS.myRealm() then name = a else return a .. " " .. b end
        end
        return TS.firstNames[name:lower()] or name
    end
    if not name:find("-", 1, true) then
        local r = TS.myRealm()
        if r ~= "" then name = name .. "-" .. r end
    end
    return name
end

function TS.UnitFull(unit)
    local n, second = UnitName(unit)
    -- check for a hidden (secret) name BEFORE comparing it: comparing a secret value is an error
    if n == nil or TS.secret(n) or n == "" then return nil end
    if TS.secret(second) then second = nil end
    local full
    if second and second ~= "" then
        full = TS.surnames and (n .. " " .. second) or (n .. "-" .. second)
    else
        full = TS.full(n)
    end
    TS.RememberName(full)
    return full
end

-- Display: on Forever the full name; elsewhere drop our own realm
function TS.short(name)
    if not name then return "?" end
    if TS.surnames then return name end
    local base, realm = name:match("^(.-)%-(.+)$")
    if base and realm == TS.myRealm() then return base end
    return name
end
-- The first name only, for stories ("Ashby" rather than "Ashby Elowen"), unless a story's own names say
-- otherwise (see TS.StoryNames: two people in one story who share a name are told apart)
-- While a tale is being written, every companion's name the narrator puts in is marked (\1Name\2), so the page
-- colors exactly those words and never an ordinary one that happens to match a name ("Iron" in "Dark Iron").
TS.MARK_OPEN, TS.MARK_CLOSE = "\1", "\2"
function TS.Unmark(s)
    if type(s) ~= "string" then return s end
    return (s:gsub("[\1\2]", ""))
end
function TS.first(name)
    if not name then return "?" end
    local scope = TS.nameScope
    if scope then
        local d = scope[name] or scope[TS.short(name)]
        if d then
            if TS.markNames then return "\1" .. d .. "\2" end
            return d
        end
    end
    local first = (TS.short(name):match("^(%S+)") or TS.short(name)):gsub("%-.*$", "")
    if TS.markNames and TS.nameMembers and TS.nameMembers[name] then return "\1" .. first .. "\2" end
    return first
end

-- How each person is named in one story (the run's company). First names, as long as they're clear:
--   two people who share a first name ("Ana Stone", "Ana Reed") are both called by their full name;
--   someone whose first name is another's last name ("Stone Ward" beside "Ana Stone") too, both of them,
--   since "Stone" could be either;
--   two who share only a last name ("Ana Stone", "Bo Stone") keep their first names: the stories never
--   name anyone by last name alone, so "Ana" and "Bo" are already clear;
--   two with the very same full name (different realms) get their realm, or else their class, as well.
function TS.StoryNames(members)
    local out, byFirst, byLast, list = {}, {}, {}, {}
    for key, m in pairs(members or {}) do
        local full = TS.short(key):gsub("%-.*$", "")
        local first, last = full:match("^(%S+)%s+(.+)$")
        first = (first or full):lower()
        local e = { key = key, full = full, first = first, last = last and last:lower() or nil, m = m }
        list[#list + 1] = e
        byFirst[first] = (byFirst[first] or 0) + 1
        if e.last then byLast[e.last] = (byLast[e.last] or 0) + 1 end
    end
    for _, e in ipairs(list) do
        local clash = byFirst[e.first] > 1
            or (byLast[e.first] or 0) > (e.last == e.first and 1 or 0)
            or (e.last and byFirst[e.last] and e.last ~= e.first)
        if clash then out[e.key] = e.full end
    end
    -- the very same full name twice: add the realm, or the class
    local seen = {}
    for _, e in ipairs(list) do
        local d = out[e.key] or e.full
        local k = d:lower()
        seen[k] = seen[k] or {}
        table.insert(seen[k], e)
    end
    for _, group in pairs(seen) do
        if #group > 1 then
            for _, e in ipairs(group) do
                local realm = e.key:match("%-(.+)$")
                local cls = e.m and e.m.class and TS.PHRASES and TS.PHRASES.classNames and TS.PHRASES.classNames[e.m.class]
                out[e.key] = e.full .. ((realm and realm ~= TS.myRealm()) and (" of " .. realm) or (cls and (" the " .. cls)) or "")
            end
        end
    end
    -- the same table answers for the name with or without its realm
    local both = {}
    for k, v in pairs(out) do both[k] = v; both[TS.short(k)] = v end
    return both
end

-- Run fn with a story's names in force (and put back whatever was in force before)
function TS.WithStoryNames(members, fn, ...)
    local before, beforeM = TS.nameScope, TS.nameMembers
    TS.nameScope = TS.StoryNames(members)
    TS.nameMembers = members
    local res = { pcall(fn, ...) }
    TS.nameScope, TS.nameMembers = before, beforeM
    if not res[1] then error(res[2], 0) end
    return unpack(res, 2)
end

function TS.ClassColor(class)
    local c = class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
    if c and c.colorStr then return "|c" .. c.colorStr end
    if c then return string.format("|cff%02x%02x%02x", c.r * 255, c.g * 255, c.b * 255) end
    return "|cffffffff"
end

------------------------------------------------------------------------
-- Saved data
------------------------------------------------------------------------
local DEFAULTS = {
    tone = "wink",             -- epic / wink / tavern
    shinyChance = 50,          -- one in N cards is Shiny
    joinNotice = true,         -- tell me (only me) when a remembered adventurer joins my group
    recogWarnings = true,      -- ...including a serious verdict (A Word of Caution)
    recogPositive = true,      -- ...including the well remembered (A Welcome Return, A Deed Remembered)
    recogGuild = false,        -- ...including guildmates (An Old Companion Returns)
    recogNotes = false,        -- ...with my private note on them
    recogDuration = 8,         -- seconds a notice stays (longer while the mouse is over it)
    recogStyle = "each",       -- "each" (a notice each), "combined" (one for everyone who joined), "warnings" (serious only), "chat" (a chat line)
    recogDetail = "standard",  -- how much a notice says: "compact", "standard" or "detailed"
    testThresholds = true,
    hybridMin = 8,             -- a hybrid's second tree: at least this many points...
    hybridRatio = 60,          -- ...and at least this percent of the main tree's (/ts hybrid 8 60)
    pbMinPct = 5,              -- a routine personal best is showcased again only this much over the last one celebrated     -- performance cards' rarity from the running test thresholds (/ts thresholds)
    roads = true,              -- remember who I group with outside dungeons (time nearby, zones, quests together)
    battles = true,            -- remember battlegrounds with the people I queued with and adventurers I remember
    tooltip = true,            -- remembered adventurers in unit tooltips
    votePopup = true,          -- ask me to vote on pugs after a guild run
    storyNotice = true,        -- a quiet chat line when a new tale is written
    shareGuild = true,         -- share guild tales, votes and cards with guildmates who use TavernScribe
    debug = false,
    -- looks
    matchGuildWorks = true,    -- use GuildWorks' theme, colors and sizes when GuildWorks is installed
    theme = "tavern",          -- our own look when not following GuildWorks
    storyFont = "alegreya",    -- the tale's text
    titleFont = "morpheus",    -- tale titles, card titles, the big first letter
    storySize = 14,
    pageStyle = "book",        -- "book" = ink on parchment, "theme" = the window's colors
    colorNames = true,
    narrator = "auto",         -- who tells the tales: "auto", "questgivers" or "innkeepers"         -- names in class colors and bosses in red ink, in the tales
}

function TS:InitDB()
    TavernScribeDB = TavernScribeDB or {}
    local db = TavernScribeDB
    db.settings = db.settings or {}
    for k, v in pairs(DEFAULTS) do if db.settings[k] == nil then db.settings[k] = v end end
    db.runs = db.runs or {}          -- [runId] = tale record
    db.players = db.players or {}    -- [name] = what we remember about an adventurer
    db.recent = db.recent or {}      -- recently used phrases, to keep stories varied
    db.my = db.my or {}              -- my characters on this account
    -- 0.19: the tales read in a book font by default (Morpheus stays for titles); a story font left at the old
    -- default moves over once, a font picked on purpose stays
    if not db.settings.fonts019 then
        db.settings.fonts019 = true
        if db.settings.storyFont == "morpheus" then db.settings.storyFont = "alegreya" end
    end
    db.dbVersion = 1
    self.db = db
end

TS:RegisterEvent("ADDON_LOADED", function(self, name)
    if name ~= ADDON then return end
    self:InitDB()
end)

TS:RegisterEvent("PLAYER_LOGIN", function(self)
    self.DetectNames()
    self.me = self.UnitFull("player")
    local _, class = UnitClass("player")
    self.db.my[self.me] = { class = class, level = UnitLevel("player") }
    -- one chat line the first time a new version loads (however it was installed); nothing on a fresh install
    local seen = self.db.lastVersion
    if seen and seen ~= self.version then self.Print("updated to " .. tostring(self.version) .. " (was " .. tostring(seen) .. ").") end
    self.db.lastVersion = self.version
    self:Fire("READY")
end)

------------------------------------------------------------------------
-- Slash commands
------------------------------------------------------------------------
SLASH_TAVERNSCRIBE1 = "/ts"
SLASH_TAVERNSCRIBE2 = "/tavernscribe"
SlashCmdList.TAVERNSCRIBE = function(msg)
    msg = (msg or ""):lower():gsub("^%s+", ""):gsub("%s+$", "")
    if msg == "meters" then TS:RunMetersCheck()
    elseif msg == "talents" then TS:TalentReport()
    elseif msg == "debug" then
        TS.db.settings.debug = not TS.db.settings.debug
        TS.Print("debug", TS.db.settings.debug and "on" or "off")
    elseif msg == "end" then
        -- (0.41) finishes the current tale, and a paused one too
        if TS.run then TS:EndRun("manual") end
        if TS.paused then TS:FinishPaused("manual") elseif not TS.run then TS.Print("No adventure in progress.") end
    elseif msg == "pause" then
        -- (0.43.1) pause the current tale by hand (carry it on later with /ts resume)
        if TS.run then TS:PauseRun("manual") else TS.Print("No adventure in progress.") end
    elseif msg == "resume" then
        if TS.paused and not TS.run then TS:ResumeRun() else TS.Print("No paused adventure to resume.") end
    elseif msg == "status" then TS:PrintStatus()
    elseif msg == "diag" then TS:PrintStoryDiag()
    elseif msg:find("^hybrid") then
        local a, b = msg:match("^hybrid%s+(%d+)%s+(%d+)")
        if a then TS.db.settings.hybridMin, TS.db.settings.hybridRatio = tonumber(a), tonumber(b) end
        TS.Print("Hybrid: the second tree needs at least " .. TS.db.settings.hybridMin .. " points and " .. TS.db.settings.hybridRatio .. "% of the main tree's. (/ts hybrid <points> <percent>)")
    elseif msg:find("^pbmin") then
        local n = tonumber(msg:match("(%d+)"))
        if n then TS.db.settings.pbMinPct = n end
        TS.Print("A routine personal best is showcased when it's " .. TS.db.settings.pbMinPct .. "% over the last one celebrated. (/ts pbmin <percent>)")
    elseif msg == "errors" or msg == "errors all" then
        -- every stored error, newest first; this login's are marked
        local e = TS.db.lastErrors or {}
        if #e == 0 then TS.Print("No errors recorded.") else
            local now = {}
            for _, l in ipairs(TS.sessionErrors) do now[l] = true end
            local out = { "Errors, newest first (version in brackets; * = since you logged in). /ts errors session: this login only. /ts errors clear: empty the history.", "" }
            for _, l in ipairs(e) do out[#out + 1] = (now[l] and "* " or "  ") .. l end
            TS:ShowCopyBox("TavernScribe errors", table.concat(out, "\n"))
        end
    elseif msg == "errors session" then
        if #TS.sessionErrors == 0 then TS.Print("No errors since you logged in (" .. tostring(TS.version) .. ").") else TS:ShowCopyBox("TavernScribe errors since login", table.concat(TS.sessionErrors, "\n")) end
    elseif msg == "errors clear" then
        local n = #(TS.db.lastErrors or {})
        TS.db.lastErrors = {}
        TS.Print("Cleared " .. n .. " stored error" .. (n == 1 and "" or "s") .. ".")
    elseif msg == "names" then TS:ShowCopyBox("Naming check", (function() local l = TS:NamingCheck(); return #l == 0 and "No clashes in the naming catalogue." or table.concat(l, "\n") end)())
    elseif msg == "dispels" then
        -- (0.40) removed effects not yet in the catalogue: counted toward neither card, kept here for classifying
        local lines = {}
        for name, e in pairs(TS.db.dispelUnknown or {}) do
            local cls = {} for c in pairs(e.classes or {}) do cls[#cls + 1] = c end
            table.sort(cls)
            lines[#lines + 1] = string.format("%s  x%d  (removed by %s; last in %s)", name, e.n or 0, table.concat(cls, ", "), tostring(e.last or "?"))
        end
        table.sort(lines)
        TS:ShowCopyBox("Unclassified dispels", #lines == 0 and "Every removed effect seen so far is in the catalogue." or table.concat(lines, "\n"))
    elseif msg == "repair" then
        -- (0.43) the earlier repairs first, while they're pending; then 0.43-r3
        if not TS.db.repair2 then
            TS:ShowCopyBox("Repair (dry run)", TS:Repair2Report() .. "\n\nRepair " .. TS.REPAIR3_ID .. " (re-rating on the 0.43 steps) follows once these are applied (/ts repair apply does all, in order).")
        else TS:ShowCopyBox("Repair (dry run)", TS:Repair3Report() .. "\n\n" .. TS:Repair4Report()) end
    elseif msg == "repair apply" then
        -- (0.42) 0.41-r1 first where it's still pending, then 0.42-r2, then (0.43) 0.43-r3
        local n = TS:RepairApply()
        if n > 0 then TS.Print(n .. " award(s) repaired (0.41-r1).") end
        local removed, rerated, flags = TS:Repair2Apply()
        if removed then
            TS.Print(string.format("Repair 0.42-r2: %d unverified award(s) removed, %d re-rated, %d flag(s) cleared.", removed, rerated, flags))
        end
        local r3 = TS:Repair3Apply()
        local r4 = TS.db.repair2 and TS:Repair4Apply() or (TS.db.repair3 and TS:Repair4Apply())
        if r4 and r4 > 0 then TS.Print(string.format("Repair %s: %d Counterspeller card(s) raised on the Counterspell steps. /ts repair undo restores.", TS.REPAIR4_ID, r4)) end
        if r3 then TS.Print(string.format("Repair %s: %d award(s) re-rated on the 0.43 steps. /ts repair undo restores; /ts repair confirm makes it permanent.", TS.REPAIR3_ID, r3))
        elseif n == 0 and not removed then TS.Print("Nothing to repair.") end
    elseif msg == "housespecial undo" then
        -- (0.44.22/0.44.23) put back the old House Special cards the one-time cleanups removed
        local n = TS:HouseSpecialUndo()
        TS.Print(n > 0 and (n .. " House Special card(s) put back.") or "Nothing to put back.")
    elseif msg == "repair undo" then
        -- the newest repair first: 0.43-r3, then 0.42-r2, and only then 0.41-r1
        if TS.db.repair4Backup then
            TS:Repair4Undo(); TS.Print("Repair " .. TS.REPAIR4_ID .. " undone. (Again to undo the earlier repairs.)")
        elseif TS.db.repair3Backup then
            TS:Repair3Undo(); TS.Print("Repair " .. TS.REPAIR3_ID .. " undone. (Again to undo the earlier repairs.)")
        elseif TS.db.repair3Final or TS.db.repair2Final then TS.Print("The repairs were confirmed as permanent; there is nothing to undo.")
        elseif TS:Repair2Undo() then TS.Print("Repair 0.42-r2 undone. (Again to undo 0.41-r1.)")
        else
            local n = TS:RepairUndo()
            TS.Print(n > 0 and ("Restored " .. n .. " run(s) to their original values.") or "Nothing to undo.")
        end
    elseif msg == "repair confirm" then
        local n = TS.db.repair2 and not TS.db.repair2Final and TS:RepairConfirm()
        local r3 = TS:Repair3Confirm()
        r3 = TS:Repair4Confirm() or r3
        if n or r3 then TS.Print("Repairs made permanent; the originals kept for undo were dropped" .. (n and (" (" .. n .. " run(s))") or "") .. ".")
        elseif TS.db.repair2Final then TS.Print("The repairs are already permanent.")
        else TS.Print("Apply the repair first (/ts repair, then /ts repair apply).") end
    elseif msg == "recon" or msg == "recon detail" then TS:ShowCopyBox("Reconciliation", TS:ReconReport(nil, msg == "recon detail"))
    elseif msg == "calibrate" then TS:ShowCopyBox("Card calibration", TS:CalibrationReport())
    elseif msg == "export" then   -- (0.45.19) the saved fight exports, newest last
        local lines = {}
        for _, e in ipairs(TS.db.fightExport or {}) do for _, l in ipairs(TS.FightExportLines(e)) do lines[#lines + 1] = l end end
        TS:ShowCopyBox("Fight export", #lines > 0 and table.concat(lines, "\n") or "No fight export yet: one is saved as each run with meter fights ends.")
    elseif msg == "thresholds" then TS.Print(TS:ThresholdsText())
    elseif msg:find("^threshold ") then
        local card, spec = msg:match("^threshold%s+(%S+)%s*(.*)$")
        TS:SetThreshold(card, spec)
    elseif msg:find("^recognize ") then
        -- show the notice for someone we remember, as if they'd just joined
        local want = msg:sub(11)
        local found
        for name in pairs(TS.db.players or {}) do if name:lower() == want or TS.short(name):lower() == want or TS.first(name):lower() == want then found = name end end
        if found then TS:TestRecognition(found) else TS.Print("Nobody by that name in the Adventurers list.") end
    elseif msg == "help" then
        TS.Print("/ts opens the window. /ts meters reports what combat info the game gives addons (do a few fights first). /ts talents checks how this client stores talents. /ts status shows the current run. /ts diag shows how the last tale was chosen. /ts recognize Name shows the notice for someone you remember. /ts errors lists errors with date and version (/ts errors session: since login; /ts errors clear: empty the history). /ts dispels lists removed effects not yet classified. /ts recon explains each run number against the meter (/ts recon detail for more). /ts end finishes the current tale now (and a paused one). /ts pause pauses it. /ts resume carries on a paused tale.")
    else
        TS:ToggleUI()
    end
end
function TavernScribe_Toggle() TS:ToggleUI() end
