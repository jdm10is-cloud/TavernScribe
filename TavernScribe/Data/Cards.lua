-- TavernScribe: the card deck
-- quality: 1 Common, 2 Uncommon, 3 Rare, 4 Epic, 5 Legendary (WoW item colors)
-- title: one title for everyone, or titles[class] for class versions
-- quote / quotes[class]: the flavor line ({name} = the holder's first name)
-- group = true: the whole run shares it. secret = true: hidden in the collection until earned.
-- needsLog = true: only works when the game gives addons the combat log (see /ts meters). On WoW: Forever the
--   combat log is closed, so these can't be earned yet; the rest run off Blizzard's damage meter.
local ADDON, TS = ...

TS.QUALITY = {
    [1] = { name = "Common", color = { 1, 1, 1 }, hex = "|cffffffff" },
    [2] = { name = "Uncommon", color = { 0.12, 1, 0 }, hex = "|cff1eff00" },
    [3] = { name = "Rare", color = { 0, 0.44, 0.87 }, hex = "|cff0070dd" },
    [4] = { name = "Epic", color = { 0.64, 0.21, 0.93 }, hex = "|cffa335ee" },
    [5] = { name = "Legendary", color = { 1, 0.5, 0 }, hex = "|cffff8000" },
}

local I = "Interface\\Icons\\"
TS.CARDS = {
    ------------------------------------------------------------------
    -- Misfortune
    ------------------------------------------------------------------
    floor = { title = "Floor Inspector", label = "Most deaths", quality = 1, icon = I .. "INV_Misc_Bone_HumanSkull_01", kind = "comedy",
        quote = "The floor has been thoroughly inspected.",
        quotes = {
            WARRIOR = "Plate armor, it turns out, is not a promise.", PALADIN = "The Light provides. Not always in time.", HUNTER = "That one wasn't feigned.",
            PRIEST = "Physician, heal thyself.", MAGE = "Even the arcane can't argue with the floor.", WARLOCK = "A soul, briefly misplaced.",
            ROGUE = "Some shadows are deeper than others.", SHAMAN = "The ancestors know {name} by name now.", DRUID = "Timber!",
        } },
    gravity = { title = "Gravity's Pupil", label = "Died from falling", quality = 2, icon = I .. "Spell_Magic_FeatherFall", kind = "comedy", needsLog = true,
        quote = "Gravity: still working." },
    collateral = { title = "Collateral Damage", label = "Broke crowd control", quality = 1, icon = I .. "Spell_Nature_Polymorph", kind = "comedy", needsLog = true,
        quote = "It was sheeped. Was.",
        quotes = { HUNTER = "The trap was a suggestion.", WARRIOR = "Cleave doesn't check for sheep." } },
    badluck = { title = "Bad Luck Brian", label = "Lost every roll (3 or more)", quality = 1, icon = I .. "INV_Misc_Coin_02", kind = "comedy",
        quote = "The dice have a grudge." },
    repair = { title = "Repair Bill Specialist", label = "Gear took a beating (15%+ durability lost)", quality = 1, icon = I .. "Trade_BlackSmithing", kind = "comedy",
        quote = "The blacksmith thanks you for your continued business." },

    ------------------------------------------------------------------
    -- Glory
    ------------------------------------------------------------------
    damage = { title = "Head of Demolition", label = "Most damage", quality = 2, icon = I .. "Ability_DualWield", kind = "glory",
        quote = "Nothing in the room was left standing.",
        quotes = {
            WARRIOR = "Steel, and plenty of it.", MAGE = "The solution was more fire.", WARLOCK = "The darkness pays its debts.",
            HUNTER = "A thousand arrows, give or take.", ROGUE = "Death by a thousand cuts.", DRUID = "Nature's wrath, delivered.",
            PALADIN = "Justice, in hammer-shaped portions.", SHAMAN = "The storm answered.", PRIEST = "The shadows did the work.",
        },
        -- (0.43.5) one class, several themes: the quote follows the school of the spells that did the damage
        -- (quotesBy[class][school]); with no spell data, or no clear school, the class's neutral line is used
        quotesBy = {
            MAGE = { fire = "The solution was more fire.", frost = "Everything in the room cooled, then shattered.", arcane = "Raw magic, and not a spell to spare." },
            PRIEST = { shadow = "The shadows did the work.", holy = "The Light was not gentle." },
            SHAMAN = { nature = "The storm answered.", fire = "The earth itself was set alight.", frost = "A cold snap, with intent." },
            WARLOCK = { shadow = "The darkness pays its debts.", fire = "Everything burned that could burn." },
        },
        quotesNeutral = { MAGE = "Nothing in the room was left standing.", PRIEST = "The room was left in no state to argue.",
            SHAMAN = "The elements did the rest.", WARLOCK = "The debt was collected in full." } },
    healing = { label = "Most healing", quality = 2, icon = I .. "Spell_Holy_FlashHeal", kind = "support",
        title = "Head Nurse",
        titles = { PRIEST = "Head Nurse", DRUID = "Tree Hugger", SHAMAN = "Totem Doctor", PALADIN = "Light Bulb" },
        quote = "You're welcome. Again.",
        quotes = { PRIEST = "Mend, mend, and mend again.", DRUID = "Every wound, tended.",
            SHAMAN = "The waters answered, and kept answering.", PALADIN = "By the Light, you'll live." } },
    tank = { label = "Took the most punishment as tank", quality = 2, icon = I .. "INV_Shield_06", kind = "support",
        title = "Accidental Tank",
        titles = { WARRIOR = "Professional Pincushion", PALADIN = "Holy Punching Bag", DRUID = "Bear Rug" },
        -- (0.41) class art: a bear for the druid, Holy protection for the paladin, stone for a shaman (warriors keep the shield)
        icons = { DRUID = I .. "Ability_Racial_BearForm", PALADIN = I .. "Spell_Holy_DevotionAura", SHAMAN = I .. "Spell_Nature_StoneSkinTotem" },
        quote = "Everything hit {name}. {name} hit back.",
        quotes = { WARRIOR = "Is that all you've got?", PALADIN = "The Light holds. So does the shield.", DRUID = "Nature's armor held." } },
    kicks = { label = "Interrupted the enemy's spells", quality = 2, icon = I .. "Ability_Kick", kind = "glory",
        title = "The Silencer",
        titles = { ROGUE = "The Kicker", WARRIOR = "The Pummeler", MAGE = "The Counterspeller", SHAMAN = "The Shocker",
            PRIEST = "The Silencer", WARLOCK = "The Spell Locker" },
        quote = "Not one cast finished.",
        quotes = { ROGUE = "Every cast, kicked.", WARRIOR = "Spells stopped. Fists used.", MAGE = "Your spell is canceled.",
            SHAMAN = "Quiet down, caster.", PRIEST = "Hush.", WARLOCK = "Good boy." } },
    -- (0.39) defensive cleanses: afflictions lifted from the company. Stripping the enemy's own magic is its own card
    dispels = { label = "Cleansed afflictions from the company", quality = 2, icon = I .. "Spell_Holy_DispelMagic", kind = "support",
        title = "Purifying Hand",
        titles = { SHAMAN = "The Cure-All", PRIEST = "The Exorcist", PALADIN = "The Purifier", DRUID = "Nature's Remedy",
            MAGE = "The Curse Breaker", WARLOCK = "The Spell Eater" },
        quote = "Whatever it was, it's gone now.",
        quotes = { SHAMAN = "Poison, plague, whatever. The spirits take it all.", PRIEST = "Begone, foul magic. You too, disease.",
            PALADIN = "The Light disinfects.", DRUID = "Curses and venom, both are just bad weather.",
            MAGE = "Curses are just bad spells.", WARLOCK = "The felhunter was hungry." } },
    purge = { title = "Power Stripped Away", label = "Stripped enchantments from the enemy", quality = 2, icon = I .. "Spell_Nature_Purge", kind = "glory",
        quote = "Your shield? Gone. Your armor? Also gone.",
        quotes = { SHAMAN = "The spirits don't care much for borrowed power.", PRIEST = "Your blessings were only on loan.",
            HUNTER = "Calm down.", WARLOCK = "The felhunter was hungry." } },
    dispelboth = { title = "Blessed Are the Clean", label = "Stripped foes and cleansed friends", quality = 3,
        icon = I .. "Spell_Holy_DispelMagic", kind = "glory", quote = "No spell stayed where it was put." },
    windfury = { title = "Wind at Their Backs", label = "Extra swings for the party", quality = 3, icon = I .. "Spell_Nature_Windfury", kind = "support",
        quote = "The wind fought beside them, courtesy of {name}.",
        groupQuotes = { "The shamans brought the wind. The axes did the rest.", "Every totem a small gale, and every blade swung twice for it.",
            "Somebody's totem, everybody's extra swing." } },
    totems = { title = "Totem Keeper", label = "Kept the totems planted", quality = 2, icon = I .. "Spell_Nature_ManaRegenTotem", kind = "support",
        quote = "The ground was never empty while {name} was around." },
    pharmacy = { title = "Walking Pharmacy", label = "Potions and bandages in battle", quality = 1, icon = I .. "INV_Potion_54", kind = "support",
        quote = "A potion for every problem." },
    lootgoblin = { title = "Loot Goblin", label = "Won the most rolls", quality = 1, icon = I .. "INV_Misc_Bag_10", kind = "luck",
        quote = "It's for my alt." },
    lucky = { title = "Lucky Roll", label = "Won with 98 or 99", quality = 2, icon = I .. "INV_Misc_Coin_01", kind = "luck",
        quote = "The dice smiled." },
    natural100 = { title = "Natural 100", label = "Won with a perfect roll", quality = 3, icon = I .. "INV_Misc_Coin_01", kind = "luck",
        quote = "One hundred. Not a point less." },
    newthreads = { title = "New Threads", label = "Found new gear during the run", quality = 1, icon = I .. "INV_Chest_Cloth_17", kind = "luck",
        quote = "Looking sharp." },
    freshmeat = { title = "Fresh Meat", label = "First recorded visit to this dungeon", quality = 1, icon = I .. "INV_Misc_Food_14", kind = "comedy",
        quote = "Welcome. Don't touch anything." },
    -- (0.44.19) a pug who came back; rarity by earlier runs with us (1 / 2 / 5 / 10 / 20), set when awarded
    pullchair = { title = "Pull Up a Chair", label = "A pug who came back to run with the company again", quality = 1, icon = I .. "INV_Drink_05", kind = "support",
        quote = "By now, someone saves you a seat." },

    ------------------------------------------------------------------
    -- Whole-run cards
    ------------------------------------------------------------------
    deathless = { title = "Nobody Called the Spirit Healer", label = "No deaths all run", quality = 3, icon = I .. "Spell_Holy_Resurrection", group = true, kind = "support",
        quote = "The Spirit Healer had a quiet evening." },
    barely = { title = "Barely Made It", label = "Finished after 3+ wipes", quality = 2, icon = I .. "Spell_Holy_SealOfMight", group = true, kind = "comedy",
        quote = "It counts. It definitely counts." },

    ------------------------------------------------------------------
    -- Kill medals (tiers are separate cards)
    ------------------------------------------------------------------
    chain1 = { title = "No Time to Drink", label = "10 foes without a rest", quality = 1, icon = I .. "Ability_Whirlwind", group = true, kind = "glory", quote = "Mana is for later." },
    chain2 = { title = "Keep It Moving", label = "20 foes without a rest", quality = 2, icon = I .. "Ability_Whirlwind", group = true, kind = "glory", quote = "Pull. Kill. Repeat." },
    chain3 = { title = "The Relentless March", label = "35 foes without a rest", quality = 3, icon = I .. "Ability_Whirlwind", group = true, kind = "glory", quote = "Rest was for after." },
    chain4 = { title = "Tireless Vanguard", label = "50 foes without a rest", quality = 4, icon = I .. "Ability_Whirlwind", group = true, kind = "glory", quote = "Fifty foes, and no pause between them." },
    chain5 = { title = "The Unending Crusade", label = "75+ foes without a rest", quality = 5, icon = I .. "Ability_Whirlwind", group = true, kind = "glory", quote = "They never stopped. They may never stop." },

    pull1 = { title = "Party Pack", label = "5 foes in one fight", quality = 1, icon = I .. "Spell_Frost_IceStorm", group = true, kind = "glory", quote = "A modest gathering." },
    pull2 = { title = "Crowd Pleaser", label = "8 foes in one fight", quality = 2, icon = I .. "Spell_Frost_IceStorm", group = true, kind = "glory", quote = "Everyone was invited." },
    pull3 = { title = "The Gathering Storm", label = "12 foes in one fight", quality = 3, icon = I .. "Spell_Frost_IceStorm", group = true, kind = "glory",
        quote = "Expect heavy losses.", quotes = { MAGE = "A storm of a different kind.", WARRIOR = "Steel in every direction.", WARLOCK = "Fire fell, and so did they." } },
    pull4 = { title = "Against the Many", label = "16 foes in one fight", quality = 4, icon = I .. "Spell_Frost_IceStorm", group = true, kind = "glory", quote = "The room is empty now." },
    pull5 = { title = "Cataclysm", label = "20+ foes in one fight", quality = 5, icon = I .. "Spell_Frost_IceStorm", group = true, kind = "glory",
        quote = "An entire room. One weather forecast." },

    streak1 = { title = "Hat Trick", label = "3 killing blows in a row", quality = 1, icon = I .. "Ability_Rogue_Eviscerate", kind = "glory", needsLog = true, quote = "Three for three." },
    streak2 = { title = "Kill Stealer", label = "5 killing blows in a row", quality = 2, icon = I .. "Ability_Rogue_Eviscerate", kind = "glory", needsLog = true, quote = "Mine. Also mine." },
    streak3 = { title = "Not Sharing", label = "8 killing blows in a row", quality = 3, icon = I .. "Ability_Rogue_Eviscerate", kind = "glory", needsLog = true, quote = "Get your own." },
    streak4 = { title = "Hogger", label = "10 killing blows in a row", quality = 3, icon = I .. "Ability_Rogue_Eviscerate", kind = "glory", needsLog = true,
        quote = "The real Hogger was the friend who took every kill." },
    streak5 = { title = "Main Character", label = "15 killing blows in a row", quality = 4, icon = I .. "Ability_Rogue_Eviscerate", kind = "glory", needsLog = true, quote = "Everyone else was an extra." },
    streak6 = { title = "One-Man Raid", label = "20 killing blows in a row", quality = 4, icon = I .. "Ability_Rogue_Eviscerate", kind = "glory", needsLog = true, quote = "Why did we bring four others?" },
    streak7 = { title = "Leave Some for the Rest of Us", label = "30 killing blows in a row", quality = 5, icon = I .. "Ability_Rogue_Eviscerate", kind = "glory", needsLog = true,
        quote = "The rest of us were also here." },

    ------------------------------------------------------------------
    -- Dungeon cards
    ------------------------------------------------------------------
    captain = { title = "You're Not the Captain", label = "Defeated VanCleef", quality = 1, icon = I .. "INV_Misc_Map_01", kind = "glory", group = true,
        dungeon = "The Deadmines", quote = "The ship stays. The captain doesn't." },
    lava = { title = "Lava Inspector", label = "Died in lava", quality = 2, icon = I .. "Spell_Fire_Fire", kind = "comedy", needsLog = true,
        dungeon = "Blackrock Depths", quote = "It was warmer than expected." },
    probation = { title = "Academic Probation", label = "Most deaths in Scholomance", quality = 2, icon = I .. "INV_Misc_Book_11", kind = "comedy",
        dungeon = "Scholomance", quote = "See me after class." },

    ------------------------------------------------------------------
    -- Secret combinations
    ------------------------------------------------------------------
    glasscannon = { title = "Glass Cannon", label = "Most damage and most deaths", quality = 3, icon = I .. "INV_Misc_Gem_Crystal_01", kind = "comedy", secret = true,
        quote = "Hits hard. Breaks easily." },
    controlledchaos = { title = "Controlled Chaos", label = "A 12+ foe pull with no deaths", quality = 4, icon = I .. "Spell_Nature_ChainLightning", group = true, kind = "glory", secret = true,
        quote = "That was the plan. Probably." },
    luckyidiot = { title = "Death and Taxes", label = "Most deaths and most loot", quality = 3, icon = I .. "INV_Misc_Coin_04", kind = "comedy", secret = true,
        quote = "Died a lot. Got paid anyway." },
    comeback = { title = "The Comeback", label = "Wiped twice, then won", quality = 3, icon = I .. "Ability_Warrior_Revenge", group = true, kind = "glory", secret = true,
        quote = "Down twice. Not down for good." },

    ------------------------------------------------------------------
    -- Relationship cards (earned with one other adventurer)
    ------------------------------------------------------------------
    familiar = { title = "Familiar Face", label = "5 runs together", quality = 1, icon = I .. "INV_Misc_GroupNeedMore", kind = "bond", quote = "Didn't we do this last week?" },
    partners = { title = "Partners in Crime", label = "25 runs together", quality = 3, icon = I .. "INV_Misc_GroupNeedMore", kind = "bond", quote = "The usual, then." },
    rideordie = { title = "Ride or Die", label = "50 runs together", quality = 4, icon = I .. "INV_Misc_GroupNeedMore", kind = "bond", quote = "Wherever you go, I go." },

    ------------------------------------------------------------------
    -- (0.43.3) Group bonds: the same three, four or five, every one of them there (Sync.lua AwardGroupBonds)
    ------------------------------------------------------------------
    trio5 = { title = "Three for the Road", label = "5 runs, the same three", quality = 2, icon = I .. "INV_Misc_GroupNeedMore", kind = "bond",
        quote = "One to lead, one to argue, one to bring snacks." },
    trio25 = { title = "The Three-Legged Stool", label = "25 runs, the same three", quality = 3, icon = I .. "INV_Misc_GroupNeedMore", kind = "bond",
        quote = "Take one leg away and see what happens." },
    trio50 = { title = "A Cord of Three Strands", label = "50 runs, the same three", quality = 4, icon = I .. "INV_Misc_GroupNeedMore", kind = "bond",
        quote = "Not quickly broken." },
    quartet5 = { title = "Four Corners", label = "5 runs, the same four", quality = 2, icon = I .. "Spell_Holy_PrayerOfHealing02", kind = "bond",
        quote = "Every side of the room covered." },
    quartet25 = { title = "The Four Winds", label = "25 runs, the same four", quality = 4, icon = I .. "Spell_Holy_PrayerOfHealing02", kind = "bond",
        quote = "Whichever way it blows, it's one of us." },
    quartet50 = { title = "Pillars of the Hall", label = "50 runs, the same four", quality = 5, icon = I .. "Spell_Holy_PrayerOfHealing02", kind = "bond",
        quote = "The roof stays up because we do." },
    fivesome5 = { title = "A Full Table", label = "5 runs, the same five", quality = 3, icon = I .. "Spell_Holy_PrayerOfFortitude", kind = "bond",
        quote = "Pull up a chair. No, not that one, that's taken." },
    fivesome25 = { title = "The Whole Hand", label = "25 runs, the same five", quality = 4, icon = I .. "Spell_Holy_PrayerOfFortitude", kind = "bond",
        quote = "Close it, and it's a fist." },
    fivesome50 = { title = "Five Against the Dark", label = "50 runs, the same five", quality = 5, icon = I .. "Spell_Holy_PrayerOfFortitude", kind = "bond",
        quote = "The dark keeps sending more. We keep coming back." },
}

for id, c in pairs(TS.CARDS) do c.id = id end

-- Card ladders: the same feat at rising thresholds. On the card you see what you did; the tooltip
-- says which rung it is and what the next one needs.
TS.LADDERS = {
    chain  = { what = "foes without a rest", short = "foes", steps = { 10, 20, 35, 50, 75 } },
    pull   = { what = "foes in one fight",    steps = { 5, 8, 12, 16, 20 } },
    streak = { what = "killing blows in a row", steps = { 3, 5, 8, 10, 15, 20, 30 } },
}
for fam, L in pairs(TS.LADDERS) do
    for i, need in ipairs(L.steps) do
        local c = TS.CARDS[fam .. i]
        if c then c.ladder, c.rung, c.need = fam, i, need end
    end
end
function TS:LadderText(def)
    local L = def and def.ladder and TS.LADDERS[def.ladder]
    if not L then return nil end
    local s = "Tier " .. def.rung .. " of " .. #L.steps .. ": " .. def.need .. " or more " .. L.what
    local nxt = TS.CARDS[def.ladder .. (def.rung + 1)]
    if nxt then s = s .. "\nNext: " .. nxt.title .. " at " .. nxt.need
    else s = s .. "\nThe top of the ladder." end
    return s
end

-- A card's stat in two parts: the short line on the card ("34 cleanses") and the breakdown for the
-- tooltip ("Shadow Word: Pain 13, Serpent Sting 9, ..."). Older cards kept it all in one line.
function TS.StatParts(c)
    local st = c and c.st
    if not st or st == "" then return nil, nil end
    if c.sd then return st, c.sd end
    if c.c == "repair" then return st, nil end
    local head, rest = st:match("^(.-): (.+)$")
    if not head then head = st end
    head = head:gsub("extra damage", "Windfury damage")
    -- the breakdown lists only the biggest few: say so, so the parts aren't read as the whole
    if rest and (c.c == "totems" or c.c == "windfury") and not rest:find("^Top ") then
        local n = select(2, rest:gsub(",%s*%a", "")) + 1
        if n > 1 then rest = "Top " .. n .. ": " .. rest end
    end
    return head, rest
end

-- the first number in a stat (for best copy and lifetime totals)
function TS.StatNumber(c)
    local head = TS.StatParts(c)
    -- (0.43) Blessed Are the Clean counts both kinds: its number is the total (17 stripped · 6 cleansed = 23)
    if c and c.c == "dispelboth" and head then
        local p, cl = head:match("^([%d,]+) stripped · ([%d,]+) cleansed")
        if p then return tonumber((p:gsub(",", ""))) + tonumber((cl:gsub(",", ""))) end
    end
    local n = head and head:match("^([%d,]+)")
    return n and tonumber((n:gsub(",", ""))) or nil
end

-- The title a given class sees on a card
function TS:CardTitle(card, class)
    return (card.titles and class and card.titles[class]) or card.title or card.label
end
-- (0.43.5) the school a spell belongs to, by name, for the classes with more than one theme
local SCHOOL_WORDS = {
    MAGE = { frost = { "frost", "blizzard", "cone of cold", "ice ", "frozen" }, fire = { "fire", "flame", "scorch", "pyroblast", "blast wave", "dragon", "living bomb" },
        arcane = { "arcane" } },
    PRIEST = { shadow = { "shadow", "mind blast", "mind flay", "vampiric", "devouring" }, holy = { "smite", "holy", "penance" } },
    SHAMAN = { nature = { "lightning", "earth shock", "nature" }, fire = { "flame shock", "fire", "searing", "magma" }, frost = { "frost" } },
    WARLOCK = { shadow = { "shadow", "corruption", "agony", "drain", "curse of", "siphon", "unstable" }, fire = { "immolate", "conflagrate", "searing pain", "soul fire", "fire", "hellfire", "rain of fire" } },
}
-- the school most of the damage came from (a list of spell -> damage), or nil when there is no clear one
function TS.DamageSchool(class, spells)
    local words = SCHOOL_WORDS[class]
    if not words or type(spells) ~= "table" then return nil end
    local sums, total = {}, 0
    for spell, v in pairs(spells) do
        if type(v) == "number" and v > 0 then
            total = total + v
            local s = tostring(spell):lower() .. " "
            for school, list in pairs(words) do
                local hit
                for _, w in ipairs(list) do if s:find(w, 1, true) then hit = true; break end end
                if hit then sums[school] = (sums[school] or 0) + v; break end
            end
        end
    end
    local best, bv, second = nil, 0, 0
    for school, v in pairs(sums) do
        if v > bv then second = bv; best, bv = school, v elseif v > second then second = v end
    end
    if best and total > 0 and bv / total >= 0.4 and bv > second then return best end
    return nil
end
function TS:CardQuote(card, class, name, spells)
    local q
    if card.quotesBy and class and card.quotesBy[class] then
        local school = TS.DamageSchool(class, spells)
        q = (school and card.quotesBy[class][school]) or (card.quotesNeutral and card.quotesNeutral[class])
    end
    -- (0.45.19) a card shared by a group (no one name) has lines of its own, never "courtesy of they"
    if not q and not name and card.groupQuotes then q = card.groupQuotes[1] end
    q = q or (card.quotes and class and card.quotes[class]) or card.quote or ""
    return (q:gsub("{name}", name or "they"))
end

------------------------------------------------------------------------
-- Collection categories (a card can be in more than one): Class (a class's own mechanic), Combat (what someone
-- did in the fighting), Company (the whole company's, and running together), Curiosities (mishaps and luck)
------------------------------------------------------------------------
local CAT = {
    Class = { windfury = 1, totems = 1 },
    Combat = { bringdown = 1, cleansweep = 1, upright = 1, damage = 1, healing = 1, tank = 1, kicks = 1, dispels = 1, purge = 1, dispelboth = 1, pharmacy = 1, glasscannon = 1, controlledchaos = 1, comeback = 1 },
    Company = { deathless = 1, barely = 1, captain = 1, controlledchaos = 1, comeback = 1, familiar = 1, partners = 1, rideordie = 1, pullchair = 1 },
    Curiosities = { floor = 1, gravity = 1, collateral = 1, badluck = 1, repair = 1, lootgoblin = 1, lucky = 1, natural100 = 1,
        newthreads = 1, freshmeat = 1, lava = 1, probation = 1, glasscannon = 1, luckyidiot = 1, barely = 1 },
}
TS.CARD_CATEGORIES = { "Class", "Combat", "Company", "Curiosities" }
function TS.CardCategories(id)
    local def = TS.CARDS[id]
    local out = {}
    for _, cat in ipairs(TS.CARD_CATEGORIES) do
        local hit = CAT[cat][id]
        if def and def.classCard then hit = cat == "Class" or (cat == "Curiosities" and def.kind == "comedy")
        elseif not hit and def then
            -- ladders: the foes in a row and in one fight are the company's; killing blows are combat
            if def.ladder == "chain" or def.ladder == "pull" then hit = cat == "Company"
            elseif def.ladder == "streak" then hit = cat == "Combat"
            elseif cat == "Curiosities" then hit = def.kind == "comedy" or def.kind == "luck"
            elseif cat == "Company" then hit = def.group or def.kind == "bond" end
        end
        if hit then out[#out + 1] = cat end
    end
    return out
end

------------------------------------------------------------------------
-- How each performance card's number is measured. When a measurement changes, its version goes up, and awards
-- measured the old way become Legacy: still collectibles, never compared with the new ones.
--   windfury 3: also seen right after each fight, or the only shaman present (0.35); 2: seen before the pull only
--   (0.21-0.34); 1: the party's whole total
--   healing 2: healing for others, one's own Ice Barrier or Victory Rush left out (0.31)
------------------------------------------------------------------------
-- dispels 2: defensive cleanses only (0.39); 1: every dispel, either kind
-- newthreads 2: equipment obtained during the run (0.40); 1: anything put on during the run, swaps included
TS.MEASURE = { windfury = 3, healing = 2, damage = 1, tank = 1, kicks = 1, dispels = 2, purge = 1, totems = 1, newthreads = 2 }
-- cards whose measurement changed after measurement versions existed: an unversioned one is the old way
local CHANGED_SINCE_033 = { dispels = true, newthreads = true }

-- Is this award Legacy (measured the old way)? Awards since 0.33 carry their version; older Windfury cards are
-- checked against their run: credited to a shaman by the buff (given.wf) is the current way, anything else the old.
function TS:IsLegacyCard(c, holder)
    local cur = TS.MEASURE[c.c]
    if not cur then return false end
    if c.mv then return c.mv < cur end
    -- before measurement versions (0.33) every Windfury card was counted an older way (1 or 2)
    if c.c == "windfury" then return true end
    if CHANGED_SINCE_033[c.c] then return true end
    return false
end
