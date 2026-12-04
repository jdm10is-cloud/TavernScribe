-- TavernScribe: reading talent points on WoW Forever.
-- Forever runs the modern client: the classic talent functions are gone, and the three classic trees
-- live inside the modern trait system (C_Traits) as ONE tree per class, laid out as three groups of
-- columns side by side. We find the groups by the two widest gaps between columns, add up the applied
-- ranks in each, and that gives "points per tree" again. Read-only; nothing here changes talents.
-- (The same layout has been mapped and verified on Forever by Road to Forever, ADDON_PLAN 13.10-13.11.)
local ADDON, TS = ...

local function issecret(v) return issecretvalue ~= nil and issecretvalue(v) == true end
local function safe(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, a = pcall(fn, ...)
    if ok and not issecret(a) then return a end
end

local SNAP_FRACTION = 0.2

-- Positions in Blizzard's layout data carry small errors (5020 vs 5030 for one column).
-- Snap values closer than a fifth of a grid step onto one line. Returns value -> snapped value.
local function snapGrid(values)
    local list = {}
    for v in pairs(values) do list[#list + 1] = v end
    table.sort(list)
    local map = {}
    if #list == 0 then return map end
    local gaps = {}
    for i = 2, #list do gaps[#gaps + 1] = list[i] - list[i - 1] end
    table.sort(gaps)
    local step = gaps[math.floor(#gaps / 2) + 1] or 0     -- upper median: real steps outnumber jitter and gutters
    local first = list[1]
    for _, v in ipairs(list) do
        if step > 0 and v - first < SNAP_FRACTION * step then
            map[v] = first
        else
            first = v
            map[v] = v
        end
    end
    return map
end

-- Which of the three trees each snapped column belongs to: cut at the two widest gaps.
local function splitPanes(xs)
    local list = {}
    for v in pairs(xs) do list[#list + 1] = v end
    table.sort(list)
    if #list < 3 then return nil end
    local gaps = {}
    for i = 2, #list do gaps[#gaps + 1] = { size = list[i] - list[i - 1], at = i } end
    table.sort(gaps, function(a, b) return a.size > b.size end)
    if not gaps[2] or (gaps[3] and gaps[2].size == gaps[3].size) then return nil end
    local cut1, cut2 = math.min(gaps[1].at, gaps[2].at), math.max(gaps[1].at, gaps[2].at)
    local pane = {}
    for i, v in ipairs(list) do pane[v] = (i < cut1 and 1) or (i < cut2 and 2) or 3 end
    return pane
end

local function nodeRank(n)
    local r = n.activeRank
    if type(r) ~= "number" then r = n.ranksPurchased end
    if type(r) ~= "number" then r = n.currentRank end
    return (type(r) == "number" and not issecret(r)) and r or 0
end

-- Points per tree for a trait config: { pts = {a, b, c}, nodes = n, how = "..." } or nil, reason
function TS:TraitPoints(configID)
    if not (C_Traits and C_Traits.GetConfigInfo and C_Traits.GetTreeNodes and C_Traits.GetNodeInfo) then
        return nil, "no C_Traits"
    end
    if configID == nil then return nil, "no talent setup found" end
    local info = safe(C_Traits.GetConfigInfo, configID)
    local trees = type(info) == "table" and info.treeIDs
    if type(trees) ~= "table" or #trees == 0 then return nil, "the setup has no trees" end

    local nodes = {}
    for t, treeID in ipairs(trees) do
        local ids = safe(C_Traits.GetTreeNodes, treeID) or {}
        for _, nodeID in ipairs(ids) do
            local n = safe(C_Traits.GetNodeInfo, configID, nodeID)
            if type(n) == "table" and type(n.posX) == "number" and (tonumber(n.maxRanks) or 0) > 0 and n.isVisible ~= false then
                nodes[#nodes + 1] = { x = n.posX, rank = nodeRank(n), tree = t }
            end
        end
    end
    if #nodes == 0 then return nil, "no talents found in the setup" end

    local pts = { 0, 0, 0 }
    if #trees >= 3 then
        -- three separate trees (never seen on Forever, but simple): one tree each, in order
        for _, n in ipairs(nodes) do if n.tree <= 3 then pts[n.tree] = pts[n.tree] + n.rank end end
        return { pts = pts, nodes = #nodes, how = "three trees" }
    end
    local raw = {}
    for _, n in ipairs(nodes) do raw[n.x] = true end
    local snap = snapGrid(raw)
    local cols = {}
    for _, n in ipairs(nodes) do n.sx = snap[n.x]; cols[n.sx] = true end
    local pane = splitPanes(cols)
    if not pane then return nil, "couldn't tell the three trees apart" end
    for _, n in ipairs(nodes) do pts[pane[n.sx]] = pts[pane[n.sx]] + n.rank end
    return { pts = pts, nodes = #nodes, how = "one tree, split by columns" }
end

-- My own active setup
function TS:MyTraitConfig()
    if C_ClassTalents and C_ClassTalents.GetActiveConfigID then
        local id = safe(C_ClassTalents.GetActiveConfigID)
        if id then return id end
    end
    local SI = C_SpecializationInfo
    if SI and SI.GetActiveSpecGroup then
        local group = safe(SI.GetActiveSpecGroup)
        for _, fn in ipairs({ "GetCombatConfigIDForSpecGroup", "GetConfigIDForSpecGroup" }) do
            local f = SI[fn] or (C_ClassTalents and C_ClassTalents[fn])
            local id = group and safe(f, group)
            if id then return id end
        end
    end
end

-- The inspected player's setup (modern clients keep it under a fixed id after NotifyInspect)
function TS:InspectTraitConfig()
    local c = Constants and Constants.TraitConsts and Constants.TraitConsts.INSPECT_TRAIT_CONFIG_ID
    return c or -1
end

-- Points per tree, trait system first, the old functions as a fallback (other clients)
function TS:TreePoints(inspect)
    local res, why = self:TraitPoints(inspect and self:InspectTraitConfig() or self:MyTraitConfig())
    if res then return res.pts, res end
    return nil, why
end

-- The spec rule, shared: 11+ points in the top tree; two trees close together = Hybrid
function TS:SpecFromPoints(class, pts)
    local order = TS.PHRASES.specOrder[class or ""]
    if not order or not pts then return nil end
    local best, second = 1, nil
    for i = 2, 3 do if (pts[i] or 0) > (pts[best] or 0) then best = i end end
    for i = 1, 3 do if i ~= best and (not second or (pts[i] or 0) > (pts[second] or 0)) then second = i end end
    if (pts[best] or 0) < 11 then return nil end
    -- a hybrid also says which trees ("Enhancement/Restoration"): the second tree needs at least hybridMin points and
    -- hybridRatio of the main tree's (adjustable: /ts hybrid 8 60). A third tree that qualifies too makes a
    -- three-tree hybrid; none is left out.
    local st = TS.db and TS.db.settings or {}
    local minPts, ratio = tonumber(st.hybridMin) or 8, (tonumber(st.hybridRatio) or 60) / 100
    local function qualifies(i) return (pts[i] or 0) >= minPts and (pts[i] or 0) >= (pts[best] or 0) * ratio end
    if qualifies(second) then
        local third = 6 - best - second
        if qualifies(third) then return "Hybrid", order[best] .. "/" .. order[second] .. "/" .. order[third] end
        return "Hybrid", order[best] .. "/" .. order[second]
    end
    return order[best]
end
function TS:MySpecTrees()
    local _, class = UnitClass("player")
    local pts = self.TreePoints and self:TreePoints(false)
    if not pts then return nil end
    local _, trees = self:SpecFromPoints(class, pts)
    return trees
end

-- Replace the spec lookups so they try the trait system first
local classicSpec = TS.SpecFromTalents
function TS:SpecFromTalents(class, inspect)
    local pts = self:TreePoints(inspect)
    if pts then
        local total = pts[1] + pts[2] + pts[3]
        if total > 0 then return self:SpecFromPoints(class, pts) end
    end
    return classicSpec(self, class, inspect)
end

-- Keep my spec current when I change talents
local function refreshMySpec()
    local spec = TS:MySpec()
    if TS.run and TS.run.members[TS.me] then
        local m = TS.run.members[TS.me]
        m.spec = spec
        -- the points per tree, for the story diagnostics ("0 / 24 / 21")
        local ok, res = pcall(TS.TraitPoints, TS, TS:MyTraitConfig())
        if ok and type(res) == "table" and res.pts then m.specPts = { res.pts[1], res.pts[2], res.pts[3] } end
        m.specTrees = TS:MySpecTrees()
    end
    local p = TS:Player(TS.me, true)
    p.spec, p.specAt = spec, TS.now()
end
for _, ev in ipairs({ "TRAIT_CONFIG_UPDATED", "PLAYER_TALENT_UPDATE", "CHARACTER_POINTS_CHANGED" }) do
    pcall(TS.RegisterEvent, TS, ev, function() TS.Debounce("myspec", 1, refreshMySpec) end)
end
TS:On("READY", function() C_Timer.After(5, refreshMySpec) end)

-- For /ts talents
function TS:TalentSummary()
    local _, class = UnitClass("player")
    local res, why = self:TraitPoints(self:MyTraitConfig())
    if not res then return "TavernScribe couldn't read your talents: " .. tostring(why) end
    local names = TS.PHRASES.specOrder[class or ""] or { "Tree 1", "Tree 2", "Tree 3" }
    local parts = {}
    for i = 1, 3 do parts[i] = names[i] .. " " .. res.pts[i] end
    return "TavernScribe reads: " .. table.concat(parts, " / ") .. " (" .. res.nodes .. " talents, " .. res.how
        .. ") -> spec: " .. tostring(self:SpecFromPoints(class, res.pts) or "not enough points yet")
end
TS.snapGrid, TS.splitPanes = snapGrid, splitPanes
