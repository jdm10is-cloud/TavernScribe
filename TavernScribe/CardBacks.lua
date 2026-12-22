-- TavernScribe: what the back of a card says. The front celebrates the deed; the back keeps the evidence:
-- the main number, the breakdown behind it (people in their class colors, spells, totems), where and when,
-- and how it was measured. Only what was recorded: an older card may have a short back, and that's fine.
-- (0.45.17) a role-tiered tanking or healing card: the share of the company's total and the fights it covered
local function roleFact(card, out)
    local pm = type(card.pm) == "table" and card.pm
    if not pm or not pm.sh then return end
    local what = card.c == "tank" and "of the company's damage taken" or "of the company's healing"
    out.facts[#out.facts + 1] = pm.sh .. "% " .. what .. ((tonumber(pm.n) or 0) > 0 and (" · in " .. (pm.f or 0) .. " of " .. pm.n .. " fights") or "")
end
local ADDON, TS = ...

local function num(s) return tonumber((tostring(s or ""):gsub(",", ""))) end

-- "Garrick 48,958, Elowen 41,122" -> { { "Garrick", 48958 }, ... } (names can hold colons or spaces)
local function pairsOf(detail)
    local out = {}
    if not detail then return out end
    detail = detail:gsub("^Top %d+:%s*", "")
    -- split at ", " before a name (never inside a number like 48,958)
    detail = detail:gsub(",%s+(%a)", "\1%1")
    for part in (detail .. "\1"):gmatch("%s*(.-)\1") do
        local name, n = part:match("^(.-)%s+([%d,]+)$")
        if name and num(n) then out[#out + 1] = { name, num(n) } end
    end
    return out
end

-- a first name's class, from the run if it's here, else anyone we remember by that name
local function classOf(first, run)
    for name, m in pairs(run and run.members or {}) do
        if TS.first(name) == first or TS.short(name) == first then return m.class end
    end
    for name, p in pairs(TS.db.players or {}) do
        if TS.first(name) == first then return p.class end
    end
    return nil
end

local function sortedPairs(t)
    local out = {}
    for k, v in pairs(t or {}) do if type(v) == "number" then out[#out + 1] = { k, v } end end
    table.sort(out, function(a, b) if a[2] ~= b[2] then return a[2] > b[2] end return a[1] < b[1] end)
    return out
end

-- { big, unit, rows = { { name, value, class } }, rowsTitle, facts = { "..." }, measure }
-- (0.43.3) the falls, each place once with how often: "Fell 3 times: twice between bosses, once unrecorded".
-- The most frequent place first; places that tie keep the order they first happened in.
local function times(n) return n == 1 and "once" or n == 2 and "twice" or (n .. " times") end
function TS.FellLine(falls)
    if #falls == 0 then return "Never fell" end
    local count, order = {}, {}
    for _, w in ipairs(falls) do
        if not count[w] then count[w] = 0; order[#order + 1] = w end
        count[w] = count[w] + 1
    end
    if #order == 1 then
        return "Fell " .. times(#falls) .. (#falls == 1 and ": " or #falls == 2 and ", both " or ", all ") .. order[1]
    end
    local pos = {}
    for i, w in ipairs(order) do pos[w] = i end
    table.sort(order, function(a, b) if count[a] ~= count[b] then return count[a] > count[b] end return pos[a] < pos[b] end)
    local parts = {}
    for _, w in ipairs(order) do parts[#parts + 1] = times(count[w]) .. " " .. w end
    return "Fell " .. times(#falls) .. ": " .. table.concat(parts, ", ")
end

function TS:CardBack(card, holder)
    local def = TS.CARDS[card.c]
    local run = card.r and self.db.runs and self.db.runs[card.r]
    local m = run and holder and run.members and run.members[holder]
    local head, detail = TS.StatParts(card)
    local out = { rows = {}, facts = {} }
    -- the main number, and what it counts
    local n, unit = (head or ""):match("^([%d,]+)%s+(.+)$")
    if n then out.big, out.unit = n, unit else out.big = head end

    if TS.IsGroupBond and TS.IsGroupBond(card.c) then
        -- (0.43.3) a group bond: how many runs the same company had shared when it was earned, and who they are
        local need = tonumber(card.c:match("(%d+)$"))
        local n = tonumber(card.n) or need
        out.big, out.unit = tostring(n), "runs together"
        out.rowsTitle = "The company"
        local names = {}
        for nm in tostring(card.w or ""):gmatch("[^,]+") do
            local pl = self.db.players and self.db.players[nm]
            names[#names + 1] = { TS.first(nm), nil, (run and run.members[nm] and run.members[nm].class) or (pl and pl.class) }
        end
        table.sort(names, function(a, b) return a[1] < b[1] end)
        out.rows = names
        return out
    elseif card.c == "windfury" then
        -- (0.44.19) up to five, from the full saved list when there is one (older cards saved only three)
        local raidWF = type(card.tv) == "string" and card.tv:find(" wfraid", 1, true) ~= nil
        if not raidWF and m and m.stats and m.stats.givenTo and m.stats.givenTo.wf then
            for _, pr in ipairs(sortedPairs(m.stats.givenTo.wf)) do
                if #out.rows < 6 then out.rows[#out.rows + 1] = { TS.first(pr[1]), math.floor(pr[2]), run.members[pr[1]] and run.members[pr[1]].class } end
            end
        end
        if #out.rows == 0 then
            for _, pr in ipairs(pairsOf(detail)) do if #out.rows < 6 then out.rows[#out.rows + 1] = { pr[1], pr[2], classOf(pr[1], run) } end end
        end
        out.rowsTitle = #out.rows >= 5 and ("Top " .. #out.rows .. " Contributors") or "Top Contributors"
        -- (how it was measured lives in the tooltip; the back is the deed's evidence)
        if (card.sh or raidWF) and card.by then out.facts[#out.facts + 1] = card.by end
    elseif card.c == "k_dotouch" then
        -- (0.44.16) who wore this druid's Thorns, and the damage each one's Thorns did (the meter lists Thorns under
        -- its wearer; Auras.lua credits it to the druid who cast it)
        out.rowsTitle = "Who wore the Thorns"
        local to = m and m.stats and m.stats.givenTo and m.stats.givenTo.thorns
        local total = tonumber(card.v) or 0
        for _, pr in ipairs(sortedPairs(to)) do
            local v = math.floor(pr[2])
            local pct = total > 0 and (" · " .. math.floor(v / total * 100 + 0.5) .. "%") or ""
            out.rows[#out.rows + 1] = { TS.first(pr[1]), v, run.members[pr[1]] and run.members[pr[1]].class, TS.ShortNumber(v) .. pct, pct:sub(4) }
        end
        if #out.rows == 0 then out.facts[#out.facts + 1] = "Who wore it wasn't recorded for this expedition" end
    elseif card.c == "k_ontap" then
        -- (0.44.19) only what was seen: the casts, who cast them, and the gap between them. Who stood in the tide
        -- can't be seen on this client, so nobody is named as refilled.
        local k = m and m.stats and m.stats.k or {}
        local n = tonumber(card.v) or (k.casts and k.casts.k_ontap) or 0
        out.big, out.unit = tostring(n), n == 1 and "Mana Tide Totem cast" or "Mana Tide Totems cast"
        out.rowsTitle = "Cast by"
        if holder and holder ~= "group" then
            out.rows[1] = { TS.first(holder), n, m and m.class, n .. (n == 1 and " cast" or " casts"), nil }
        end
        local ts = k.tideT
        if type(ts) == "table" and #ts >= 2 and (ts[#ts] or 0) > (ts[1] or 0) then
            local gap = (ts[#ts] - ts[1]) / (#ts - 1)
            out.facts[#out.facts + 1] = "One every " .. math.floor(gap / 60 + 0.5) .. " minutes, on average"
        end
        out.facts[#out.facts + 1] = "Up to 1,160 mana each, to the shaman's own party"
        out.facts[#out.facts + 1] = "|cff9a9a9aWho stood in the tide isn't visible here|r"
    elseif card.c == "k_houserules" then
        -- (0.44.19) each enemy buff Shield Slam took away, like the cleanse and purge cards
        local s = m and m.stats or {}
        local by = s.purgeBy
        if not by and s.dispelBy and TS.DispelSplit then by = select(3, TS.DispelSplit(s.dispelBy)) end
        out.rowsTitle = "Buffs taken away"
        for _, pr in ipairs(sortedPairs(by)) do out.rows[#out.rows + 1] = { pr[1], pr[2] } end
        if #out.rows == 0 then out.facts[#out.facts + 1] = "Which buffs they were wasn't recorded for this expedition" end
    elseif def and def.classCard and TS.ClassCardDef and TS.ClassCardDef(card.c) then
        -- (0.44.21) every other class card: the evidence behind the number, from what the run saved. A spell card shows
        -- the holder's spells with this card's own in gold, its share of their total, and its biggest single fight;
        -- a cast, uptime or count card shows how often, over how long. Nothing the run didn't keep.
        local d = TS.ClassCardDef(card.c)
        local s = m and m.stats or {}
        local k = s.k or {}
        local match = TS.ClassSpellMatch
        local mins = run and math.floor(((run.stop or 0) - (run.start or 0)) / 60 + 0.5) or 0
        local both = d.both or (d.fn == "shock" and { "Holy Shock" })
        local list = d.heal or d.dmg or both or d.pull
        local heal = d.heal ~= nil
        if d.fn == "healthstone" then
            -- (0.44.23) one shared card for the group's warlocks, by group size: the group's total, never proof
            if card.by then out.facts[#out.facts + 1] = card.by end
            local uses = 0
            for _, om in pairs(run and run.members or {}) do
                for sn, x in pairs(om.stats and om.stats.consumBy or {}) do if type(x) == "number" and sn:find("Healthstone", 1, true) then uses = uses + x end end
            end
            if uses > 0 then out.facts[#out.facts + 1] = uses .. (uses == 1 and " Healthstone used" or " Healthstones used") end
        elseif list and match then
            local whole = s[heal and "healSpells" or "dmgSpells"] or s[heal and "healBy" or "dmgBy"]
            -- the meter's fights: the biggest single fight, and how many fights it showed up in
            local best, used, fights = 0, 0, 0
            for _, f in pairs(run and run.meter or {}) do
                local fm = f.members and holder and f.members[holder]
                if fm then
                    fights = fights + 1
                    local x = 0
                    for _, by in ipairs(both and { fm.dmgBy, fm.healBy } or { heal and fm.healBy or fm.dmgBy }) do
                        for sn, v in pairs(by or {}) do if type(v) == "number" and match(sn, list) then x = x + v end end
                    end
                    if x > 0 then used = used + 1; if x > best then best = x end end
                end
            end
            -- (0.45.17) the fights were let go after the run: what was kept of them (a spell's best fight, and the
            -- most fights any one matching spell was used in; a lower bound when several spells match)
            local sp = s.sp
            if fights == 0 and type(sp) == "table" and (tonumber(s.fights) or 0) > 0 then
                fights = tonumber(s.fights)
                local function scan(peaks, uses)
                    for sn, v in pairs(peaks or {}) do
                        if type(v) == "number" and match(sn, list) then
                            if v > best then best = v end
                            local u = uses and tonumber(uses[sn]) or 0
                            if u > used then used = u end
                        end
                    end
                end
                if both then scan(sp.dp, sp.du); scan(sp.hp, sp.hu)
                else scan(heal and sp.hp or sp.dp, heal and sp.hu or sp.du) end
            end
            local mine = 0
            if type(whole) == "table" then
                local all = sortedPairs(whole)
                local total = tonumber(s[heal and "heal" or "dmg"]) or 0
                local sum = 0
                for _, pr in ipairs(all) do sum = sum + pr[2] end
                if total < sum then total = sum end
                local function pct(v) return total > 0 and (" · " .. math.floor(v / total * 100 + 0.5) .. "%") or "" end
                local rank
                for i, pr in ipairs(all) do if match(pr[1], list) then mine = mine + pr[2]; rank = rank or i end end
                -- their top spells, and this card's spells always among the rows (in gold)
                local rows, shown = {}, 0
                for i, pr in ipairs(all) do
                    local ours = match(pr[1], list)
                    if (#rows < 4 and (ours or #rows < 3 or i <= 4)) or (ours and #rows < 5) then
                        local nm = ours and ("|cffffd200" .. pr[1] .. "|r") or pr[1]
                        rows[#rows + 1] = { nm, pr[2], nil, TS.ShortNumber(pr[2]) .. pct(pr[2]), pct(pr[2]):sub(4) }
                        shown = shown + pr[2]
                    end
                end
                if total - shown > 0 and #rows > 0 then rows[#rows + 1] = { "Other abilities", total - shown, nil, TS.ShortNumber(total - shown) .. pct(total - shown), pct(total - shown):sub(4) } end
                if mine > 0 then
                    out.rowsTitle = (both and "Their damage by ability") or (heal and "Their healing by spell" or "Their damage by ability")
                    out.rows = rows
                    if total > 0 and not both then
                        out.facts[#out.facts + 1] = (mine >= total and "All of their " or (math.floor(mine / total * 100 + 0.5) .. "% of all their ")) .. (heal and "healing" or "damage")
                            .. (rank and #all > 1 and (rank == 1 and ", more than any other spell" or (", their No. " .. rank .. " " .. (heal and "healing spell" or "ability"))) or "")
                    end
                end
            end
            if best > 0 then out.facts[#out.facts + 1] = "Most in one fight: " .. TS.ShortNumber(best) .. (fights > 0 and (" · used in " .. used .. " of " .. fights .. " fights") or "") end
            if mine == 0 and best == 0 then out.facts[#out.facts + 1] = "The spell breakdown wasn't recorded for this expedition" end
        elseif d.up then
            local r = k.up and k.up[d.id]
            if r and (r.t or 0) > 0 then
                out.facts[#out.facts + 1] = "Up for " .. math.floor(r.c / 60 + 0.5) .. " of " .. math.floor(r.t / 60 + 0.5) .. " minutes in combat"
            else out.facts[#out.facts + 1] = "The minutes behind it weren't recorded for this expedition" end
        elseif d.id == "k_onloan" and k.onloanTo then
            out.rowsTitle = "Lent to"
            for _, pr in ipairs(sortedPairs(k.onloanTo)) do out.rows[#out.rows + 1] = { TS.first(pr[1]), pr[2], run.members[pr[1]] and run.members[pr[1]].class } end
        end
        -- how often, over how long: counts of every kind
        local n = tonumber(card.v)
        if (d.cast or d.stat or d.castSteps) and n and n > 0 and mins > 0 then
            local per = mins / n
            out.facts[#out.facts + 1] = mins .. " minutes" .. (run.dungeon and (" in " .. run.dungeon) or "") .. (n >= 2 and per >= 1 and (" · about one every " .. math.floor(per + 0.5) .. " minutes") or "")
        end
        -- what the card's own line added after its unit (Gore Drinker, the damage and healing split, the fallback count)
        local u, extra = (out.unit or ""):match("^(.-) · (.+)$")
        if u then out.unit = u; out.facts[#out.facts + 1] = "|cff9a9a9a" .. extra .. "|r" end
        if detail and detail ~= "" then out.facts[#out.facts + 1] = "|cff9a9a9a" .. detail .. "|r" end
        if not run then out.facts[#out.facts + 1] = "The details weren't kept for this expedition" end
        if run and #out.rows == 0 and #out.facts == 0 then
            out.facts[#out.facts + 1] = (mins > 0 and (mins .. " minutes") or "") .. (run.dungeon and ((mins > 0 and " in " or "") .. run.dungeon) or "")
                .. ((run.kills or 0) > 0 and (" · " .. run.kills .. (run.kills == 1 and " boss" or " bosses")) or "")
        end
    elseif card.c == "totems" then
        out.rowsTitle = "Totems planted"
        -- (0.44.26) up to six, from the saved run when there is one (older cards saved only three in their line)
        for _, pr in ipairs(sortedPairs(m and m.stats and m.stats.totemBy)) do
            if #out.rows < 6 then out.rows[#out.rows + 1] = { (pr[1]:gsub(" Totem$", "")), pr[2] } end
        end
        if #out.rows == 0 then for _, pr in ipairs(pairsOf(detail)) do out.rows[#out.rows + 1] = { pr[1], pr[2] } end end
    elseif card.c == "kicks" then
        out.rowsTitle = "Spells cut off"
        for _, pr in ipairs(sortedPairs(m and m.stats and m.stats.kickBy)) do out.rows[#out.rows + 1] = { pr[1], pr[2] } end
        local heals = TS.InterruptedHeals and m and m.stats and TS.InterruptedHeals(m.stats.kickBy) or 0   -- (0.44.6) a member saved without stats
        if heals > 0 then out.facts[#out.facts + 1] = heals .. " of them the enemy's healing" end
    elseif card.c == "purge" or card.c == "dispelboth" or card.c == "dispels" then
        -- (0.39) what each kind removed, every spell named. (0.40) Each card shows only its own kind; only Bane of
        -- Enchantments shows both. An older card is sorted the same way from the names it saved
        local s = m and m.stats or {}
        local pBy, cBy = s.purgeBy, s.cleanseBy
        if not pBy and not cBy and TS.DispelSplit then
            local by = s.dispelBy
            if not by then by = {} for _, pr in ipairs(pairsOf(detail)) do by[pr[1]] = tonumber(pr[2]) end end
            local _, _, p0, c0 = TS.DispelSplit(by)
            pBy, cBy = p0, c0
        end
        local purge = card.c ~= "dispels" and pBy
        local cleanse = card.c ~= "purge" and cBy
        if card.c == "dispelboth" then
            -- (0.43) the big number is the total; under it the split; then two labelled lists. No footer: the split
            -- is already under the number. The totals come from the card's own line, so an older card reads the same.
            local np, nc = (card.st or ""):match("^(%d+) stripped · (%d+) cleansed")
            np, nc = tonumber(np), tonumber(nc)
            if not np then
                np, nc = 0, 0
                for _, n in pairs(purge or {}) do np = np + n end
                for _, n in pairs(cleanse or {}) do nc = nc + n end
            end
            out.big, out.unit = tostring(np + nc), np .. " stripped · " .. nc .. " cleansed"
            out.rowsTitle = "Foes laid bare, friends made clean"
            -- both lists must be seen on the card, so together they take five rows at most (two labels, three
            -- spells): each list gets a row, the longer list the spare one; a list with more than its rows shows
            -- its biggest, then the rest together ("3 others"). Every spell is in the tooltip.
            local lists = { { "Enemies stripped", sortedPairs(purge) }, { "Allies cleansed", sortedPairs(cleanse) } }
            local present = {}
            for _, g in ipairs(lists) do if #g[2] > 0 then present[#present + 1] = g end end
            local spare = 5 - 2 * #present
            for _, g in ipairs(present) do g.slots = 1 end
            while spare > 0 do
                local best
                for _, g in ipairs(present) do if #g[2] > g.slots and (not best or #g[2] - g.slots > #best[2] - best.slots) then best = g end end
                if not best then break end
                best.slots, spare = best.slots + 1, spare - 1
            end
            out.allRows = {}
            for _, g in ipairs(present) do
                local hdr = { g[1], hdr = true }
                out.rows[#out.rows + 1] = hdr
                out.allRows[#out.allRows + 1] = hdr
                local shown = #g[2] <= g.slots and #g[2] or g.slots - 1
                local rest, nrest = 0, 0
                for i, pr in ipairs(g[2]) do
                    out.allRows[#out.allRows + 1] = { pr[1], pr[2] }
                    if i <= shown then out.rows[#out.rows + 1] = { pr[1], pr[2] } else rest, nrest = rest + pr[2], nrest + 1 end
                end
                if nrest > 0 then out.rows[#out.rows + 1] = { nrest .. " others", rest } end
            end
        elseif purge and cleanse then
            out.rowsTitle = "Stripped from the enemy, then cleansed from the company"
            for _, pr in ipairs(sortedPairs(purge)) do out.rows[#out.rows + 1] = { pr[1], pr[2] } end
            for _, pr in ipairs(sortedPairs(cleanse)) do out.rows[#out.rows + 1] = { pr[1], pr[2] } end
        elseif purge then
            out.rowsTitle = "Enchantments stripped"
            for _, pr in ipairs(sortedPairs(purge)) do out.rows[#out.rows + 1] = { pr[1], pr[2] } end
        elseif cleanse then
            out.rowsTitle = "Afflictions cleansed"
            for _, pr in ipairs(sortedPairs(cleanse)) do out.rows[#out.rows + 1] = { pr[1], pr[2] } end
        end
        -- (0.44.8) why the meter's Dispels can read higher than the card: removals whose name isn't known to be a
        -- foe's enchantment or an ally's affliction are counted by the meter but on neither card. Named, never counted.
        local uBy = s.unknownDispelBy
        if not uBy and s.dispelBy and TS.DispelSplit then uBy = select(5, TS.DispelSplit(s.dispelBy)) end
        local nu, names = 0, {}
        for _, pr in ipairs(sortedPairs(uBy)) do nu = nu + pr[2]; names[#names + 1] = pr[1] .. " " .. pr[2] end
        if nu > 0 then
            out.facts[#out.facts + 1] = "|cff9a9a9a+" .. nu .. " more on the meter's Dispels, not sorted: " .. table.concat(names, ", ", 1, math.min(3, #names)) .. (#names > 3 and ", ..." or "") .. "|r"
        end
        -- (0.44.9) a cleansing totem's removals count as its shaman's cleanses (from the combat log; Blizzard's meter
        -- leaves them out). The split is spelled out so the number can be checked against the meter.
        local tc = 0
        for _, n in pairs(s.totemCleanseBy or {}) do if type(n) == "number" then tc = tc + n end end
        if card.c ~= "purge" and tc > 0 then
            local nc = tonumber((card.st or ""):match("(%d+) cleansed")) or tonumber((card.st or ""):match("^(%d+) cleanses"))
            if s.totemCleansed and nc then
                out.facts[#out.facts + 1] = "|cff9a9a9aCleansed " .. nc .. ", of which by totems " .. tc .. " (each totem tick that removed something; totems aren't on the meter)|r"
            else
                out.facts[#out.facts + 1] = "|cff9a9a9aTotems also cleansed " .. tc .. " (not in this card's number)|r"
            end
        end
    elseif card.c == "repair" then
        -- (0.40) the wear first, then the bill: only a bill that belongs to this expedition alone
        local s = m and m.stats or {}
        if s.durLoss then out.big, out.unit = math.floor(s.durLoss) .. "%", "Durability lost"
        else out.big, out.unit = nil, nil end
        out.facts[#out.facts + 1] = "|cffd8c8a0The blacksmith's bill|r"
        if s.repairCopper and TS.Money then out.facts[#out.facts + 1] = TS.ColorMoney and TS.ColorMoney(TS.Money(s.repairCopper)) or TS.Money(s.repairCopper)
        elseif s.repairUnisolated then out.facts[#out.facts + 1] = "Not recorded: other wear was mixed into the bill"
        elseif s.repairPending then out.facts[#out.facts + 1] = "Payment awaits the next repair."
        elseif (card.st or ""):match("^Repair bill: (.+)$") then
            -- an older card kept the bill it was given at the time; shown as it was recorded, not re-measured
            local bill = card.st:match("^Repair bill: (.+)$")
            out.facts[#out.facts + 1] = (TS.ColorMoney and TS.ColorMoney(bill) or bill)
            out.facts[#out.facts + 1] = "As recorded at the time"
        else out.facts[#out.facts + 1] = "Not recorded for this expedition" end
    elseif card.c == "comeback" then
        -- the wipes, the boss, and the company that was there for the kill
        local wipes = card.wipes or tonumber((card.st or ""):match("after (%d+) wipes"))
        local boss = card.boss or (card.st or ""):match("^(.-) after %d+ wipes")
        out.big = wipes and (wipes .. (wipes == 1 and " wipe" or " wipes")) or nil
        out.unit = wipes and ("Victory on attempt " .. (wipes + 1)) or nil
        if boss then out.facts[#out.facts + 1] = "|cffffd200" .. boss .. "|r" end
        -- (0.41) more than one boss won back: each one this holder was there for
        if type(card.ev) == "table" and #card.ev > 1 then
            for i = 2, #card.ev do
                local e = card.ev[i]
                out.facts[#out.facts + 1] = "|cffffd200" .. tostring(e.boss) .. "|r, after " .. tostring(e.wipes) .. " wipes"
            end
        end
        if run then
            out.rowsTitle = "The victorious company"
            local names = {}
            for name, mm in pairs(run.members or {}) do
                local t = card.killT
                local there = not t or ((not mm.joined or mm.joined <= t) and (not mm.left or mm.left > t))
                local part = TS.Participation and TS:Participation(run, name)
                if there and (name == TS.me or part ~= "roster") then names[#names + 1] = { TS.first(name), nil, mm.class } end
            end
            table.sort(names, function(a, b) return a[1] < b[1] end)
            out.rows = names
        end
    elseif card.c == "pharmacy" then
        out.rowsTitle = "Used in battle"
        for _, pr in ipairs(sortedPairs(m and m.stats and m.stats.consumBy)) do out.rows[#out.rows + 1] = { pr[1], pr[2] } end
    elseif def and def.rate then
        TS.RoleBack(card, out, run, holder)
    elseif card.c == "healing" or card.c == "damage" then
        roleFact(card, out)
        -- the run's own breakdown: the whole-session count when it was kept, else the fights read (never another run's).
        -- (0.40) Only what the card measures: healing excludes the self-only heals and wards it never counted.
        -- Shares are of the card's own number; whatever the breakdown doesn't name is "Other abilities"
        local heal = card.c == "healing"
        local spells = m and m.stats and (m.stats[heal and "healSpells" or "dmgSpells"] or m.stats[heal and "healBy" or "dmgBy"])
        if spells then
            local list, sum = {}, 0
            for _, pr in ipairs(sortedPairs(spells)) do
                if not (heal and TS.NotForOthers and TS.NotForOthers(pr[1])) then list[#list + 1] = pr; sum = sum + pr[2] end
            end
            local total = math.max(tonumber(card.v) or 0, sum)
            local function share(v) return total > 0 and (" · " .. math.floor(v / total * 100 + 0.5) .. "%") or "" end
            out.rowsTitle = heal and "Healing by spell" or "Damage by ability"
            local shown = 0
            for i = 1, math.min(4, #list) do
                local pr = list[i]
                out.rows[#out.rows + 1] = { pr[1], pr[2], nil, TS.ShortNumber(pr[2]) .. share(pr[2]), share(pr[2]):sub(4) }
                shown = shown + pr[2]
            end
            local rest = total - shown
            if rest > 0 and #list > 0 then out.rows[#out.rows + 1] = { "Other abilities", rest, nil, TS.ShortNumber(rest) .. share(rest), share(rest):sub(4) } end
        else
            out.facts[#out.facts + 1] = "The ability breakdown wasn't recorded for this expedition"
        end
    elseif card.c == "tank" then
        roleFact(card, out)
        -- (0.41) the punishment endured: the hardest-hitting attacks, their own recovery (only abilities that can
        -- heal no one else), and their falls. Dodges, parries, blocks and mitigation aren't readable: left off.
        local taken = m and m.stats and m.stats.takenBy
        if taken then
            out.rowsTitle = "The heaviest blows"
            local list = sortedPairs(taken)
            local total = tonumber(card.v) or 0
            local shown = 0
            -- (0.44.19) four blows and "Everything else": the space the recovery and falls lines used
            for i = 1, math.min(4, #list) do
                local pr = list[i]
                local pct = total > 0 and (" · " .. math.floor(pr[2] / total * 100 + 0.5) .. "%") or ""
                out.rows[#out.rows + 1] = { pr[1], pr[2], nil, TS.ShortNumber(pr[2]) .. pct, pct:sub(4) }
                shown = shown + pr[2]
            end
            if total > shown and #list > 0 then
                local pct = " · " .. math.floor((total - shown) / total * 100 + 0.5) .. "%"
                out.rows[#out.rows + 1] = { "Everything else", total - shown, nil, TS.ShortNumber(total - shown) .. pct, pct:sub(4) }
            end
        end
        -- (0.44.19) the self-healing (Frenzied Regeneration has its own card now) and the falls are no longer here
        if not taken and #out.facts == 0 then out.facts[#out.facts + 1] = "What hit them wasn't recorded for this expedition" end
    elseif card.c == "glasscannon" then
        -- (0.44) "Two halves": the Cannon (damage, its top three abilities) beside the Glass (the falls and where each
        -- happened), and the damage for every fall under them. Only what was stored: nothing for a half that isn't.
        local s = m and m.stats or {}
        local spells = s.dmgSpells or s.dmgBy
        local list = sortedPairs(spells)
        local total = tonumber(s.dmg) or 0
        if total == 0 then for _, pr in ipairs(list) do total = total + pr[2] end end
        local falls = {}
        for _, d in ipairs(run and run.deathLog or {}) do
            if d.who == holder then falls[#falls + 1] = d.kind == "boss" and (d.enc or "A boss") or (d.kind == "trash" and "Between bosses" or "Unrecorded") end
        end
        local nfalls = #falls > 0 and #falls or (tonumber(s.deaths) or 0)
        local cannon = { head = "Cannon", big = total > 0 and TS.ShortNumber(total) or nil, items = {} }
        for i = 1, math.min(3, #list) do cannon.items[#cannon.items + 1] = { list[i][1], TS.ShortNumber(list[i][2]) } end
        local glass = { head = "Glass", big = nfalls > 0 and (nfalls .. (nfalls == 1 and " fall" or " falls")) or nil, items = {} }
        local where, order = {}, {}
        for _, w in ipairs(falls) do
            if not where[w] then where[w] = 0; order[#order + 1] = w end
            where[w] = where[w] + 1
        end
        local pos = {}
        for i, w in ipairs(order) do pos[w] = i end
        table.sort(order, function(a, b) if where[a] ~= where[b] then return where[a] > where[b] end return pos[a] < pos[b] end)
        for i = 1, math.min(3, #order) do glass.items[#glass.items + 1] = { order[i], "x" .. where[order[i]] } end
        if #order == 0 and nfalls > 0 then glass.items[1] = { "Where wasn't recorded", "" } end
        out.cols = { cannon, glass }
        if total > 0 and nfalls > 0 then
            out.facts[#out.facts + 1] = TS.ShortNumber(math.floor(total / nfalls)) .. " damage for every fall"
        end
        out.facts[#out.facts + 1] = "|cff9a9a9aHit the hardest. Broke the most.|r"
    elseif card.c == "floor" and run and run.deathLog then
        -- (0.40) each fall and where it happened: a boss by name, other fighting, or not known
        out.rowsTitle = "Where they fell"
        local here = {}
        for _, d in ipairs(run.deathLog) do
            if d.who == holder then
                local where = d.kind == "boss" and (d.enc or "A boss") or (d.kind == "trash" and "Between bosses" or "Unknown")
                here[where] = (here[where] or 0) + 1
            end
        end
        for _, pr in ipairs(sortedPairs(here)) do out.rows[#out.rows + 1] = { pr[1], pr[2] } end
        local minutes = math.floor(((run.stop or 0) - (run.start or 0)) / 60 + 0.5)
        out.facts[#out.facts + 1] = (run.dungeon or "") .. (minutes > 0 and (" · " .. minutes .. " minutes") or "")
    elseif card.c == "floor" then
        -- the falls, and the run they happened in (where each one happened wasn't recorded before 0.40)
        if run then
            local minutes = math.floor(((run.stop or 0) - (run.start or 0)) / 60 + 0.5)
            out.facts[#out.facts + 1] = (run.dungeon or "") .. (minutes > 0 and (" · " .. minutes .. " minutes") or "")
            local total = 0
            for _, mm in pairs(run.members or {}) do total = total + ((mm.stats and mm.stats.deaths) or 0) end
            if total > 0 then out.facts[#out.facts + 1] = total .. " falls in the whole company" end
            out.facts[#out.facts + 1] = "Where each fall happened wasn't recorded"
        end
    elseif card.c == "newthreads" then
        -- (0.40) the pieces obtained in the run, in their quality colors, and whether each was put on
        local got = m and m.stats and m.stats.gearGot
        if got then
            out.rowsTitle = "The adventurer's spoils"
            local worn = 0
            for _, g in ipairs(got) do
                local QCOL = { [2] = "|cff1eff00", [3] = "|cff0070dd", [4] = "|cffa335ee", [5] = "|cffff8000" }
                local col = ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[g.q] and ITEM_QUALITY_COLORS[g.q].hex or QCOL[g.q] or "|cffe6dcc8"
                out.rows[#out.rows + 1] = { col .. g.name .. "|r" .. (g.worn and " |cff8fbf8f(worn)|r" or ""), nil, nil, g.slot or "", g.worn and "worn" or nil }
                if g.worn then worn = worn + 1 end
            end
            local more = (m.stats.gearMore or 0) > 0 and (" (" .. m.stats.gearMore .. " more not listed)") or ""
            out.facts[#out.facts + 1] = math.max(#got, m.stats.newGear or 0) .. " obtained" .. more .. " · " .. worn .. " put on"
        else
            out.facts[#out.facts + 1] = "Counted the older way (gear put on during the run, swaps included). Item names weren't recorded"
        end
    elseif card.c == "deathless" or (def and def.ladder) or card.c == "barely" or card.c == "controlledchaos" then
        -- (0.44.26) which tier of its family this is, and what the next one needs
        local L = def and def.ladder and TS.LADDERS[def.ladder]
        if L then
            out.facts[#out.facts + 1] = "Tier " .. def.rung .. " of " .. #L.steps
                .. (L.steps[def.rung + 1] and (" · next at " .. L.steps[def.rung + 1] .. " " .. (L.short or L.what)) or " · the top tier")
        end
        if run then
            local minutes = math.floor(((run.stop or 0) - (run.start or 0)) / 60 + 0.5)
            if minutes > 0 then out.facts[#out.facts + 1] = minutes .. " minutes" .. ((run.kills or 0) > 0 and (" · " .. run.kills .. (run.kills == 1 and " boss" or " bosses")) or "") end
            -- the longest push without a rest: how many fights, how long (when recorded)
            if card.c:find("^chain") and run.bestChainFights and run.bestChainFights > 0 then
                out.facts[#out.facts + 1] = run.bestChainFights .. " fights back to back" .. (run.bestChainSecs and run.bestChainSecs >= 60 and (" · " .. math.floor(run.bestChainSecs / 60 + 0.5) .. " minutes without a rest") or "")
            end
            if card.c:find("^chain") and run.bestChainBosses then
                out.facts[#out.facts + 1] = "Through " .. table.concat(run.bestChainBosses, ", ")
            end
            -- (0.40) a chain's company is who fought through it; older chains didn't record that, so the run's
            local chainWho = card.c:find("^chain") and run.bestChainWho
            out.rowsTitle = chainWho and "Through the whole chain" or "The company"
            local names = {}
            if chainWho then
                for _, name in ipairs(chainWho) do names[#names + 1] = { TS.first(name), nil, run.members[name] and run.members[name].class } end
            else
                for name, mm in pairs(run.members or {}) do
                    local part = TS.Participation and TS:Participation(run, name)
                    if name == TS.me or name == holder or part ~= "roster" then names[#names + 1] = { TS.first(name), nil, mm.class } end
                end
            end
            table.sort(names, function(a, b) return a[1] < b[1] end)
            out.rows = names
        end
    end
    -- nothing recorded behind it beyond the result: a short back is fine. (Rarity steps and measurement notes
    -- are for diagnostics, never the card.)
    return out
end
