-- TavernScribe: one naming catalogue for specs, hybrids and the words a vote is told in.
--   Every talent tree has a permanent root. A hybrid's name joins its two trees' roots in the class's fixed
--   order, whichever tree has more points (Enhancement/Restoration and Restoration/Enhancement are both Spiritfang).
--   The vote words borrow from the same vocabulary but are never the spec or hybrid name itself.
-- Names stay adjustable during testing: TS:NamingCheck() lists any clash (two vote words alike in one identity,
-- a vote word that is a spec, hybrid or card name, or a known Warcraft ability).
local ADDON, TS = ...

-- roots, in each class's fixed naming order
TS.SPEC_ROOTS = {
    SHAMAN  = { { "Restoration", "Spirit" }, { "Elemental", "Storm" }, { "Enhancement", "Fang" } },
    WARRIOR = { { "Protection", "Iron" }, { "Fury", "Fury" }, { "Arms", "Blade" } },
    PALADIN = { { "Holy", "Dawn" }, { "Protection", "Shield" }, { "Retribution", "Hammer" } },
    DRUID   = { { "Balance", "Moon" }, { "Restoration", "Grove" }, { "Feral", "Claw" } },
    PRIEST  = { { "Shadow", "Void" }, { "Holy", "Grace" }, { "Discipline", "Ward" } },
    HUNTER  = { { "Beast Mastery", "Wild" }, { "Marksmanship", "Hawk" }, { "Survival", "Stalker" } },
    ROGUE   = { { "Subtlety", "Shadow" }, { "Assassination", "Venom" }, { "Combat", "Blade" } },
    MAGE    = { { "Arcane", "Rune" }, { "Frost", "Frost" }, { "Fire", "Flame" } },
    WARLOCK = { { "Demonology", "Fel" }, { "Affliction", "Hex" }, { "Destruction", "Flame" } },
}

-- the hybrid's name for two trees (nil unless both are this class's trees)
function TS.HybridName(class, a, b)
    local roots = TS.SPEC_ROOTS[class or ""]
    if not roots or not a or not b or a == b then return nil end
    local ia, ib
    for i, r in ipairs(roots) do
        if r[1] == a then ia = i end
        if r[1] == b then ib = i end
    end
    if not ia or not ib then return nil end
    if ib < ia then ia, ib = ib, ia end
    return roots[ia][2] .. roots[ib][2]:lower()
end

-- someone's trees from their record: { "Enhancement", "Restoration" } (two or three), or nil when not known
function TS.SpecTrees(p)
    if not p or p.spec ~= "Hybrid" or type(p.specTrees) ~= "string" then return nil end
    local t = {}
    for tree in p.specTrees:gmatch("[^/]+") do t[#t + 1] = tree end
    if #t >= 2 then return t end
    return nil
end

-- Who someone is, by spec: the name (a spec, a hybrid's name, "Three-tree hybrid", "Hybrid"), and the trees in words
-- ("Enhancement / Restoration"). Nothing is guessed: a hybrid whose trees aren't reliably known stays "Hybrid".
function TS.SpecIdentity(p)
    if not p or not p.spec then return nil, nil end
    if p.spec ~= "Hybrid" then return p.spec, nil end
    local trees = TS.SpecTrees(p)
    if not trees then return "Hybrid", nil end
    if #trees >= 3 then return "Three-tree hybrid", table.concat(trees, " / ") end
    local name = TS.HybridName(p.class, trees[1], trees[2])
    return name or "Hybrid", table.concat(trees, " / ")
end

------------------------------------------------------------------------
-- The words a vote is told in, by identity: a spec ("SHAMAN:Enhancement") or a hybrid ("SHAMAN:Spiritfang").
-- D = damage (Champion / Striker / Dull Blade), T = tanking (Bulwark / Guardian / Paper Shield),
-- H = healing (Saint / Mender / Bandager). Support, Performance, Companionship, Experience, Playstyle, Pace and
-- Reliability, and the serious verdicts, are the same for everyone.
------------------------------------------------------------------------
local function D(a, b, c) return { Champion = a, Striker = b, ["Dull Blade"] = c } end
local function T(a, b, c) return { Bulwark = a, Guardian = b, ["Paper Shield"] = c } end
local function H(a, b, c) return { Saint = a, Mender = b, Bandager = c } end
local function set(...)
    local out = {}
    for _, t in ipairs({ ... }) do for k, v in pairs(t) do out[k] = v end end
    return out
end

TS.SPEC_VOTE_NAMES = {
    -- Shaman: storms and thunder; fangs, blades and wind; ancestors, spirits and tides
    ["SHAMAN:Elemental"]   = set(D("Stormbringer", "Thunderweaver", "Fading Storm"), T("Earthen Bastion", "Stoneguard", "Fractured Earth"), H("Rainbringer", "Rainweaver", "Fading Rain")),
    ["SHAMAN:Enhancement"] = set(D("Fangforged", "Windstriker", "Dull Fang"), T("Earthwarden", "Stonekeeper", "Crumbling Stone"), H("Ancestral Hand", "Spiritmender", "Waning Grace")),
    ["SHAMAN:Restoration"] = set(D("Ancestral Wrath", "Spiritstriker", "Faltering Spirit"), T("Ancestral Guardian", "Spiritguard", "Fading Ward"), H("Spiritwarden", "Tidemender", "Waning Spirit")),
    ["SHAMAN:Spiritfang"]  = set(D("Spiritforged", "Spiritblade", "Withered Fang"), T("Ancestral Bastion", "Spiritguard", "Fractured Ward"), H("Ancestral Keeper", "Spiritmender", "Fading Spirit")),
    ["SHAMAN:Stormfang"]   = set(D("Tempestfang", "Thunderblade", "Blunted Thunder"), T("Tempestguard", "Stormwarden", "Broken Stone"), H("Rainwarden", "Rainstrider", "Passing Shower")),
    ["SHAMAN:Spiritstorm"] = set(D("Ancestral Tempest", "Stormweaver", "Fading Tempest"), T("Earthen Spirit", "Ancestral Warden", "Waning Ward"), H("Lifebringer", "Spiritweaver", "Fading Tide")),
    -- Warrior: steel, fury and fortitude
    ["WARRIOR:Arms"]       = set(D("Blademaster", "Striker", "Dull Blade"), T("Steelguard", "Bladeguard", "Fractured Steel")),
    ["WARRIOR:Fury"]       = set(D("Berserker", "Ravager", "Waning Fury"), T("Unyielding Fury", "Battlewarden", "Fading Resolve")),
    ["WARRIOR:Protection"] = set(D("Ironfist", "Shieldstriker", "Blunted Steel"), T("Bulwark", "Guardian", "Paper Shield")),
    ["WARRIOR:Ironblade"]  = set(D("Steelforged", "Ironstriker", "Blunted Edge"), T("Iron Bastion", "Steelwarden", "Broken Edge")),
    ["WARRIOR:Ironfury"]   = set(D("Wrathforged", "Ironreaver", "Waning Wrath"), T("Unbroken Iron", "Wrathguard", "Crumbling Iron")),
    ["WARRIOR:Furyblade"]  = set(D("Blade of Wrath", "Ragestriker", "Fading Fury"), T("Battleforged", "Blade Sentinel", "Faltering Steel")),
    -- Paladin: faith, judgment and protection
    ["PALADIN:Holy"]         = set(D("Radiant Wrath", "Lightstriker", "Dimmed Light"), T("Guardian of Grace", "Lightguard", "Fading Grace"), H("Beacon", "Lightkeeper", "Dimmed Grace")),
    ["PALADIN:Protection"]   = set(D("Sanctified Hammer", "Dawnstriker", "Blunted Judgment"), T("Sacred Bastion", "Lightwarden", "Fading Ward"), H("Shield of Mercy", "Wardmender", "Fading Mercy")),
    ["PALADIN:Retribution"]  = set(D("Justicar", "Crusader", "Dimmed Judgment"), T("Avenging Guardian", "Crusaderguard", "Broken Resolve"), H("Hand of Mercy", "Faithmender", "Waning Faith")),
    ["PALADIN:Dawnshield"]   = set(D("Hallowed Wrath", "Radiant Striker", "Fading Radiance"), T("Radiant Bastion", "Dawnwarden", "Dimmed Ward"), H("Radiant Mercy", "Dawnmender", "Dimmed Dawn")),
    ["PALADIN:Dawnhammer"]   = set(D("Herald of Judgment", "Dawnforged", "Dimmed Dawn"), T("Hallowed Guardian", "Judgmentguard", "Waning Light"), H("Grace of Judgment", "Lightmender", "Waning Grace")),
    ["PALADIN:Shieldhammer"] = set(D("Sacred Avenger", "Wardstriker", "Blunted Hammer"), T("Bastion of Judgment", "Hammerguard", "Fractured Shield"), H("Hallowed Mercy", "Shieldmender", "Fading Light")),
    -- Druid: moon, grove and wild
    ["DRUID:Balance"]     = set(D("Starcaller", "Moonweaver", "Waning Moon"), T("Celestial Guardian", "Moonwarden", "Waning Ward"), H("Celestial Grace", "Moonmender", "Dimmed Moon")),
    ["DRUID:Feral"]       = set(D("Apex Predator", "Wildfang", "Dull Claw"), T("Ironhide", "Wildguardian", "Softclaw"), H("Wildheart", "Wildmender", "Fading Life")),
    ["DRUID:Restoration"] = set(D("Nature's Wrath", "Thorncaller", "Withered Thorn"), T("Ancient Oak", "Groveguard", "Withered Bark"), H("Lifebringer", "Grovekeeper", "Withered Bloom")),
    ["DRUID:Moongrove"]   = set(D("Celestial Wrath", "Starbloom", "Waning Bloom"), T("Astral Oak", "Moonwarden", "Fading Roots"), H("Celestial Renewal", "Moonbloom", "Fading Bloom")),
    ["DRUID:Moonclaw"]    = set(D("Lunar Predator", "Moonfang", "Fading Claw"), T("Lunar Bastion", "Moonhide", "Waning Claw"), H("Moonlit Mercy", "Wildhealer", "Waning Grace")),
    ["DRUID:Groveclaw"]   = set(D("Briar Reaver", "Briarfang", "Withered Claw"), T("Briarhide", "Rootwarden", "Splintered Bark"), H("Heart of Renewal", "Rootmender", "Withered Roots")),
    -- Priest: faith, will and shadow
    ["PRIEST:Shadow"]     = set(D("Voidbringer", "Mindweaver", "Faint Whisper"), H("Twilight Mercy", "Duskmender", "Fading Mercy")),
    ["PRIEST:Holy"]       = set(D("Divine Wrath", "Lightweaver", "Dimmed Radiance"), H("Saint", "Mender", "Bandager")),
    ["PRIEST:Discipline"] = set(D("Righteous Hand", "Smitestriker", "Fading Conviction"), H("Aegis", "Wardkeeper", "Fractured Ward")),
    ["PRIEST:Voidgrace"]  = set(D("Twilight Wrath", "Twilightweaver", "Fading Twilight"), H("Grace in Darkness", "Twilightmender", "Waning Grace")),
    ["PRIEST:Voidward"]   = set(D("Mindbreaker", "Voidweaver", "Waning Will"), H("Veiled Aegis", "Voidkeeper", "Fractured Will")),
    ["PRIEST:Graceward"]  = set(D("Sacred Wrath", "Faithstriker", "Dimmed Faith"), H("Sanctuary", "Gracekeeper", "Fading Ward")),
    -- Hunter: the beast, the arrow and the hunt
    ["HUNTER:Beast Mastery"] = D("Beastlord", "Beastkeeper", "Tame Fang"),
    ["HUNTER:Marksmanship"]  = D("Deadeye", "Sharpshooter", "Stray Arrow"),
    ["HUNTER:Survival"]      = D("Predator", "Huntsman", "Blunted Trap"),
    ["HUNTER:Wildhawk"]      = D("Eagleheart", "Wildshot", "Fading Aim"),
    ["HUNTER:Wildstalker"]   = D("Primal Predator", "Fanghunter", "Sluggish Hunt"),
    ["HUNTER:Hawkstalker"]   = D("Unseen Marksman", "Trailshot", "Lost Quarry"),
    -- Rogue: shadow, venom and steel
    ["ROGUE:Assassination"] = D("Deathdealer", "Poisoner", "Weak Venom"),
    ["ROGUE:Combat"]        = D("Blademaster", "Duelist", "Blunt Edge"),
    ["ROGUE:Subtlety"]      = D("Nightblade", "Veilstriker", "Faint Shadow"),
    ["ROGUE:Shadowvenom"]   = D("Silent Death", "Nightvenom", "Fading Venom"),
    ["ROGUE:Shadowblade"]   = D("The Unseen Edge", "Duskstriker", "Blunted Shadow"),
    ["ROGUE:Venomblade"]    = D("Bittersteel", "Venomstriker", "Dulled Venom"),
    -- Mage: runes, frost and flame
    ["MAGE:Arcane"]     = D("Archmage", "Arcanist", "Fading Rune"),
    ["MAGE:Frost"]      = D("Winterbringer", "Frostweaver", "Melting Frost"),
    ["MAGE:Fire"]       = D("Flamecaller", "Pyromancer", "Dying Ember"),
    ["MAGE:Runefrost"]  = D("Glacial Arcanist", "Winterweaver", "Fading Chill"),
    ["MAGE:Runeflame"]  = D("Arcane Inferno", "Emberweaver", "Dimmed Rune"),
    ["MAGE:Frostflame"] = D("Elemental Paradox", "Frostfire Weaver", "Fading Extremes"),
    -- Warlock: pacts, hexes and flame
    ["WARLOCK:Affliction"]  = D("Tormentor", "Hexweaver", "Waning Curse"),
    ["WARLOCK:Demonology"]  = D("Pactmaster", "Demonbinder", "Feeble Pact"),
    ["WARLOCK:Destruction"] = D("Ruinbringer", "Hellcaller", "Dying Flame"),
    ["WARLOCK:Felhex"]      = D("Dreadbinder", "Felweaver", "Fading Hex"),
    ["WARLOCK:Felflame"]    = D("Infernal Fury", "Felburner", "Dying Fel"),
    ["WARLOCK:Hexflame"]    = D("Burning Torment", "Cinderhex", "Waning Flame"),
}

-- Warcraft ability, race and title names a vote word or hybrid name must not be mistaken for
TS.RESERVED_WARCRAFT = {
    "Soul Fire", "Soulfire", "Shadowmend", "Shadowmender", "Lightforged", "Heart of the Wild", "Frostfire Bolt", "Frostfire",
    "Windfury", "Earth Shield", "Lightning Shield", "Stormstrike", "Shadowblade Strike", "Felflame Bolt", "Holy Shield",
    "Ice Barrier", "Mana Shield", "Divine Shield", "Avenging Wrath", "Sacred Shield", "Beacon of Light",
}

-- Every clash in the catalogue: { "what is wrong", ... } (empty when clean)
function TS:NamingCheck()
    local out = {}
    local hybrids, specs, cards, reserved = {}, {}, {}, {}
    for class, roots in pairs(TS.SPEC_ROOTS) do
        for _, r in ipairs(roots) do specs[r[1]] = true end
        for i = 1, 3 do for j = i + 1, 3 do hybrids[TS.HybridName(class, roots[i][1], roots[j][1])] = class end end
    end
    for _, def in pairs(TS.CARDS or {}) do if def.title then cards[def.title] = true end end
    for _, w in ipairs(TS.RESERVED_WARCRAFT) do reserved[w:lower()] = true end
    for id, t in pairs(TS.SPEC_VOTE_NAMES) do
        local seen = {}
        for v, word in pairs(t) do
            if seen[word] and seen[word] ~= v then out[#out + 1] = id .. ": '" .. word .. "' stands for both " .. seen[word] .. " and " .. v end
            seen[word] = v
            if hybrids[word] then out[#out + 1] = id .. ": vote word '" .. word .. "' is a hybrid's name" end
            if cards[word] then out[#out + 1] = id .. ": vote word '" .. word .. "' is a card's title" end
            if reserved[word:lower()] then out[#out + 1] = id .. ": vote word '" .. word .. "' is a Warcraft name" end
            if TS.VOTE_INFO and TS.VOTE_INFO[word] and word ~= v then out[#out + 1] = id .. ": vote word '" .. word .. "' is another vote's own name" end
        end
    end
    for name in pairs(hybrids) do
        if reserved[name:lower()] then out[#out + 1] = "hybrid '" .. name .. "' is a Warcraft name" end
        if cards[name] then out[#out + 1] = "hybrid '" .. name .. "' is a card's title" end
    end
    table.sort(out)
    return out
end
