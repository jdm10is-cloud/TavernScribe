-- TavernScribe: /ts talents - where does this client keep talent points?
-- Read-only: it only asks the game questions and writes down the answers. Nothing is changed.
-- The report is shown in a copy box and saved to TavernScribeDB.talentReport.
local ADDON, TS = ...

local function issecret(v) return issecretvalue ~= nil and issecretvalue(v) == true end

local function show(v, depth)
    depth = depth or 0
    if issecret(v) then return "<hidden>" end
    local t = type(v)
    if t == "string" then return '"' .. v:sub(1, 40) .. '"' end
    if t ~= "table" then return tostring(v) end
    if depth >= 2 then return "{...}" end
    local parts, n = {}, 0
    local ok = pcall(function()
        local keys = {}
        for k in pairs(v) do keys[#keys + 1] = k end
        table.sort(keys, function(a, b) return tostring(a) < tostring(b) end)
        for _, k in ipairs(keys) do
            n = n + 1
            if n > 14 then parts[#parts + 1] = "... (" .. #keys .. " keys)"; break end
            parts[#parts + 1] = tostring(k) .. "=" .. show(v[k], depth + 1)
        end
    end)
    if not ok then return "<table can't be read>" end
    return "{" .. table.concat(parts, ", ") .. "}"
end

-- call fn(...) safely and describe every value it returns
local function try(fn, ...)
    if type(fn) ~= "function" then return "missing" end
    local r = { pcall(fn, ...) }
    if not r[1] then return "error: " .. tostring(r[2]):sub(1, 80) end
    local out = {}
    for i = 2, math.max(2, select("#", unpack(r))) do out[#out + 1] = show(r[i]) end
    return table.concat(out, ", ")
end

function TS:TalentReport()
    local L = {}
    local function add(s) L[#L + 1] = s end
    local _, build, _, toc = GetBuildInfo()
    local _, class = UnitClass("player")
    add("TavernScribe " .. self.version .. " talent check, " .. date("%Y-%m-%d %H:%M"))
    add("Client " .. tostring(build) .. " / " .. tostring(toc) .. ", class " .. tostring(class) .. ", level " .. tostring(UnitLevel("player")))
    do local ok, line = pcall(self.TalentSummary, self); add(ok and line or ("TalentSummary error: " .. tostring(line))) end
    add("")
    add("Unspent talent points (UnitCharacterPoints): " .. try(UnitCharacterPoints, "player"))
    add("")

    add("== Old-style talent functions ==")
    add("GetNumTalentTabs(): " .. try(GetNumTalentTabs) .. " | inspect: " .. try(GetNumTalentTabs, true))
    add("GetActiveTalentGroup(): " .. try(GetActiveTalentGroup) .. " | GetNumTalentGroups(): " .. try(GetNumTalentGroups))
    for i = 1, 3 do
        add("GetTalentTabInfo(" .. i .. "): " .. try(GetTalentTabInfo, i))
        add("GetTalentTabInfo(" .. i .. ", false, false, 1): " .. try(GetTalentTabInfo, i, false, false, 1))
        add("GetNumTalents(" .. i .. "): " .. try(GetNumTalents, i))
        for j = 1, 2 do add("  GetTalentInfo(" .. i .. ", " .. j .. "): " .. try(GetTalentInfo, i, j)) end
    end
    add("")

    add("== Specialization functions ==")
    add("GetSpecialization(): " .. try(GetSpecialization))
    add("GetNumSpecializations(): " .. try(GetNumSpecializations))
    local spec = GetSpecialization and select(2, pcall(GetSpecialization))
    if type(spec) == "number" then add("GetSpecializationInfo(" .. spec .. "): " .. try(GetSpecializationInfo, spec)) end
    for i = 1, 3 do add("GetSpecializationInfo(" .. i .. "): " .. try(GetSpecializationInfo, i)) end
    add("GetPrimaryTalentTree(): " .. try(GetPrimaryTalentTree))
    add("")

    -- every C_ namespace that sounds like talents, specs or traits, and what its getters say
    add("== Newer talent systems ==")
    local spaces = {}
    for k, v in pairs(_G) do
        if type(k) == "string" and k:find("^C_") and type(v) == "table"
            and (k:find("Talent") or k:find("Spec") or k:find("Trait")) then
            spaces[#spaces + 1] = k
        end
    end
    table.sort(spaces)
    if #spaces == 0 then add("none found") end
    for _, name in ipairs(spaces) do
        local fns = {}
        for k, v in pairs(_G[name]) do if type(v) == "function" then fns[#fns + 1] = k end end
        table.sort(fns)
        add(name .. ": " .. table.concat(fns, ", "))
    end
    add("")

    -- the newer trait trees: which config is active, which trees, how many points went where
    if C_ClassTalents and C_Traits then
        add("== Talent trees (traits) ==")
        local cid = C_ClassTalents.GetActiveConfigID and select(2, pcall(C_ClassTalents.GetActiveConfigID))
        add("C_ClassTalents.GetActiveConfigID(): " .. show(cid))
        if C_ClassTalents.GetActiveHeroTalentSpec then add("GetActiveHeroTalentSpec(): " .. try(C_ClassTalents.GetActiveHeroTalentSpec)) end
        if type(cid) == "number" then
            local ok, info = pcall(C_Traits.GetConfigInfo, cid)
            add("C_Traits.GetConfigInfo: " .. show(ok and info or "error"))
            local trees = ok and type(info) == "table" and info.treeIDs or {}
            for _, treeID in ipairs(trees) do
                add("Tree " .. tostring(treeID) .. " currencies: " .. try(C_Traits.GetTreeCurrencyInfo, cid, treeID, false))
                local okN, nodes = pcall(C_Traits.GetTreeNodes, treeID)
                if okN and type(nodes) == "table" then
                    local spent, bySub, shownNodes = 0, {}, 0
                    for _, nodeID in ipairs(nodes) do
                        local okI, n = pcall(C_Traits.GetNodeInfo, cid, nodeID)
                        if okI and type(n) == "table" and not issecret(n) then
                            local rank = tonumber(n.currentRank) or 0
                            spent = spent + rank
                            local key = tostring(n.subTreeID or "main")
                            bySub[key] = (bySub[key] or 0) + rank
                            if rank > 0 and shownNodes < 3 then
                                shownNodes = shownNodes + 1
                                add("  sample node " .. tostring(nodeID) .. ": " .. show(n))
                            end
                        end
                    end
                    local subs = {}
                    for k, v in pairs(bySub) do subs[#subs + 1] = k .. "=" .. v end
                    table.sort(subs)
                    add("  " .. #nodes .. " nodes, ranks spent " .. spent .. " (by sub-tree: " .. table.concat(subs, ", ") .. ")")
                else
                    add("  GetTreeNodes: " .. show(nodes))
                end
            end
        end
        add("")
    end

    -- any global talent functions we haven't tried
    add("== Global functions with Talent or Spec in the name ==")
    local globals = {}
    for k, v in pairs(_G) do
        if type(k) == "string" and type(v) == "function" and (k:find("Talent") or k:find("Specializ")) and not k:find("^[%u_]+$") then
            globals[#globals + 1] = k
        end
    end
    table.sort(globals)
    for i = 1, #globals, 6 do add(table.concat(globals, ", ", i, math.min(i + 5, #globals))) end
    add("")

    add("== Talent window addons ==")
    for _, a in ipairs({ "Blizzard_TalentUI", "Blizzard_ClassTalentUI", "Blizzard_PlayerSpells" }) do
        local loaded = C_AddOns and C_AddOns.IsAddOnLoaded and select(2, pcall(C_AddOns.IsAddOnLoaded, a))
        add(a .. ": " .. show(loaded))
    end
    add("(If the trees above look empty, open your talent window once and run /ts talents again.)")

    local text = table.concat(L, "\n")
    self.db.talentReport = text
    TS.Print("Talent check done. The report is in the window and saved for the author.")
    if self.ShowCopyBox then self:ShowCopyBox("TavernScribe talent check", text) end
    return text
end
