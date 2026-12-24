-- TavernScribe (0.44.12): class cards. One plain condition each, rarity by the number reached (Common..Legendary),
-- counts and totals per dungeon run, never level-locked. Four shared pieces feed them:
--   1. a cast counter (any spell, by name, ranks summed; our own casts always, party casts when the game shows them)
--   2. per-run spell totals from the damage meter, summed over every fight read (ranks summed by name)
--   3. an uptime sampler (our own buffs timed on every change; target and party auras checked every second;
--      the first 3 seconds of each fight are skipped and only fights of 20 seconds or more count)
--   4. a nameplate debuff counter (enemies carrying our effect about a second after the cast)
-- A card that rests on something the game may not show has a fallback that switches in by itself, and the card
-- says which number it is. Nothing here reads the combat log.
local ADDON, TS = ...

local function issecret(v) return issecretvalue ~= nil and issecretvalue(v) == true end
local I = "Interface\\Icons\\"
local function now() return GetTime and GetTime() or 0 end
local function spellName(id)
    if id == nil or issecret(id) then return nil end
    local n
    if C_Spell and C_Spell.GetSpellName then n = C_Spell.GetSpellName(id) elseif GetSpellInfo then n = (GetSpellInfo(id)) end
    if issecret(n) or type(n) ~= "string" then return nil end
    return n
end
local function comma(n)
    local s = tostring(math.floor((n or 0) + 0.5))
    local out = s:reverse():gsub("(%d%d%d)", "%1,"):reverse()
    return (out:gsub("^,", ""))
end

------------------------------------------------------------------------
-- The cards. src: dmg / heal / both = meter lines (exact name, or the name followed by more words);
-- given = a line credited to its caster (Auras.lua); cast = cast count; up = uptime %; fn = its own rule.
------------------------------------------------------------------------
local D = {
    -- DRUID
    { id = "k_dotouch", class = "DRUID", title = "Do Touch", label = "Thorns damage", icon = "Spell_Nature_Thorns", kind = "glory",
      given = "thorns", unit = "Thorns damage", steps = { 2000, 6000, 12000, 20000, 30000 }, quote = "The sign was very clear." },   -- (0.44.16) was 100/300/750/1500/3000: 11k in a 10-man UBRS read Legendary
    { id = "k_nightlights", class = "DRUID", title = "Night Lights", label = "Insect Swarm and Moonfire damage", icon = "Spell_Nature_StarFall", kind = "glory",
      dmg = { "Insect Swarm", "Moonfire" }, unit = "Insect Swarm and Moonfire damage", steps = { 500, 1000, 2500, 5000, 10000 }, quote = "Moon's out. So are the bugs." },
    { id = "k_bearclaws", class = "DRUID", title = "Bear Claws", label = "Bleed damage in Bear Form", icon = "Ability_Racial_BearForm", kind = "glory",
      dmg = { "Lacerate" }, unit = "bleed damage as a bear", steps = { 250, 750, 1500, 3000, 6000 }, quote = "The bear left a receipt." },
    { id = "k_catscratch", class = "DRUID", title = "Cat Scratches", label = "Bleed damage in Cat Form", icon = "Ability_Druid_Disembowel", kind = "glory",
      dmg = { "Rake", "Rip", "Pounce Bleed" }, unit = "bleed damage as a cat", steps = { 500, 1000, 2500, 5000, 10000 }, quote = "It looked shallower at first." },
    { id = "k_roots", class = "DRUID", title = "Put Down Roots", label = "Entangling Roots casts", icon = "Spell_Nature_StrangleVines", kind = "support",
      cast = { "Entangling Roots" }, unit = "Entangling Roots", steps = { 1, 3, 5, 8, 12 }, quote = "They're settling in." },
    { id = "k_bearneeds", class = "DRUID", title = "Bear Necessities", label = "Frenzied Regeneration healing", icon = "Ability_BullRush", kind = "support",
      heal = { "Frenzied Regeneration" }, unit = "Frenzied Regeneration healing", steps = { 5000, 15000, 35000, 70000, 120000 }, quote = "It ate its own temper and felt better." },
    { id = "k_bigbites", class = "DRUID", title = "Big Bites", label = "Ferocious Bite damage, whole dungeon", icon = "Ability_Druid_FerociousBite", kind = "glory",
      dmg = { "Ferocious Bite" }, unit = "Ferocious Bite damage", steps = { 1000, 2500, 5000, 10000, 18000 }, quote = "Chewing was optional." },
    { id = "k_indoorvoice", class = "DRUID", title = "Indoor Voice", label = "Tranquility healing", icon = "Spell_Nature_Tranquility", kind = "support",
      heal = { "Tranquility" }, unit = "Tranquility healing", steps = { 500, 1500, 3000, 6000, 12000 }, quote = "Quiet, please. Everyone is bleeding." },
    { id = "k_keepwater", class = "DRUID", title = "Keep Watering", label = "Kept your heal-over-time effects on the party", icon = "Spell_Nature_Rejuvenation", kind = "support",
      up = true, unit = "of combat with your heals over time running", steps = { 40, 55, 70, 85, 95 }, quote = "Water again before departing." },
    { id = "k_backonshift", class = "DRUID", title = "Back on Shift", label = "Rebirth casts", icon = "Spell_Nature_Reincarnation", kind = "support",
      cast = { "Rebirth" }, unit = "Rebirths", steps = { 1, 2, 3, 4, 5 }, quote = "Break's over." },
    -- HUNTER
    { id = "k_airmail", class = "HUNTER", title = "Air Mail", label = "Hawks summoned", icon = "Spell_Nature_RavenForm", kind = "glory",
      cast = { "*Hawk" }, unit = "hawks summoned", steps = { 1, 3, 5, 8, 12 }, quote = "Delivery was attempted repeatedly.", hawkNote = true },
    { id = "k_settledown", class = "HUNTER", title = "Settle Down", label = "Tranquilizing Shot casts", icon = "Spell_Nature_Drowsy", kind = "support",
      cast = { "Tranquilizing Shot" }, unit = "Tranquilizing Shots", steps = { 1, 2, 4, 6, 10 }, quote = "He took it surprisingly well." },
    { id = "k_shoo", class = "HUNTER", title = "Shoo", label = "Scare Beast casts", icon = "Ability_Druid_Cower", kind = "support",
      cast = { "Scare Beast" }, unit = "Scare Beasts", steps = { 1, 3, 5, 8, 12 }, quote = "Go on. Get." },
    { id = "k_longreceipts", class = "HUNTER", title = "Long Receipts", label = "Sniper Shot damage, whole dungeon", icon = "INV_Weapon_Rifle_01", kind = "glory",
      dmg = { "Sniper Shot" }, unit = "Sniper Shot damage", steps = { 1000, 3000, 6000, 12000, 22000 }, quote = "Signed for at a distance." },
    { id = "k_drybite", class = "HUNTER", title = "Dry Bite", label = "Viper Sting casts", icon = "Ability_Hunter_AimedShot", kind = "support",
      cast = { "Viper Sting" }, unit = "Viper Stings", steps = { 1, 2, 3, 5, 8 }, quote = "Nothing left in the cup." },
    { id = "k_longfuse", class = "HUNTER", title = "Long Fuse", label = "Sting and trap damage", icon = "Ability_Hunter_Quickshot", kind = "glory",
      dmg = { "Serpent Sting", "Wyvern Sting", "Immolation Trap", "Explosive Trap" }, unit = "sting and trap damage", steps = { 500, 1000, 2500, 5000, 10000 }, quote = "It gets worse in a minute." },
    { id = "k_shortstride", class = "HUNTER", title = "Short Stride", label = "Wing Clip casts", icon = "Ability_Rogue_Trip", kind = "support",
      cast = { "Wing Clip" }, unit = "Wing Clips", steps = { 1, 3, 5, 8, 12 }, quote = "Mind the step." },
    -- MAGE (and the shared wand card)
    { id = "k_batteries", classes = { MAGE = true, PRIEST = true, WARLOCK = true }, title = "Spare Batteries", label = "Wand damage", icon = "INV_Wand_01", kind = "glory",
      dmg = { "Shoot" }, unit = "wand damage", steps = { 250, 750, 1500, 3000, 6000 },
      quotes = { MAGE = "The wand has its own mana budget.", PRIEST = "The congregation heard a small click.", WARLOCK = "Even the imp gets a break." } },
    -- (0.45.17) a spell card: Arcane Explosion that carried a real share of the mage's damage (a quarter or more).
    -- When it's earned, Arcane Invoices counts the mage's other Arcane spells only (the same damage isn't paid twice).
    { id = "k_arcaneexplosion", class = "MAGE", title = "Elbow Room", label = "Arcane Explosion damage, whole dungeon", icon = "Spell_Nature_WispSplode", kind = "glory",
      dmg = { "Arcane Explosion" }, share = 0.25, minFights = 3, unit = "Arcane Explosion damage", steps = { 3000, 7500, 12500, 19500, 30000 },
      quote = "The circle around the mage stayed empty for a reason.", supersedes = { k_arcane = "Arcane Explosion" } },
    { id = "k_arcane", class = "MAGE", title = "Arcane Invoices", label = "Arcane spell damage, whole dungeon", icon = "Spell_Nature_WispSplode", kind = "glory",
      dmg = { "Arcane" }, unit = "arcane damage", steps = { 2000, 5000, 10000, 20000, 35000 }, quote = "Payment was due immediately." },
    { id = "k_ovenruns", class = "MAGE", title = "Oven Runs", label = "Pyroblast damage, whole dungeon", icon = "Spell_Fire_Fireball02", kind = "glory",
      dmg = { "Pyroblast" }, unit = "Pyroblast damage", steps = { 1000, 3000, 6000, 12000, 22000 }, quote = "Preheat took a while." },
    { id = "k_icepicks", class = "MAGE", title = "Ice Picks", label = "Ice Lance damage, whole dungeon", icon = "Spell_Frost_FrostBolt02", kind = "glory",
      dmg = { "Ice Lance" }, unit = "Ice Lance damage", steps = { 1000, 2500, 5000, 10000, 18000 }, quote = "Extra ice, as requested." },
    { id = "k_stillcooking", class = "MAGE", title = "Still Cooking", label = "Ignite damage", icon = "Spell_Fire_Incinerate", kind = "glory",
      dmg = { "Ignite" }, unit = "Ignite damage", steps = { 500, 1000, 2500, 5000, 10000 }, quote = "Leave it in a little longer." },
    { id = "k_livestock", class = "MAGE", title = "Temporary Livestock", label = "Polymorph casts", icon = "Spell_Nature_Polymorph", kind = "support",
      cast = { "Polymorph" }, unit = "Polymorphs", steps = { 1, 3, 5, 8, 12 }, quote = "Do we charge for grazing?" },
    -- PALADIN
    { id = "k_shock", class = "PALADIN", title = "Shock Treatment", label = "Holy Shock damage and healing", icon = "Spell_Holy_SearingLight", kind = "support",
      fn = "shock", unit = "Holy Shock damage and healing", steps = { 250, 750, 1500, 3000, 6000 }, quote = "Treatment varied by patient." },
    { id = "k_underglass", class = "PALADIN", title = "Under Glass", label = "Blessing of Protection on someone at 20% health or less", icon = "Spell_Holy_SealOfProtection", kind = "support",
      stat = "underglass", unit = "saves under glass", steps = { 1, 2, 3, 4, 5 }, quote = "Handle with care." },
    { id = "k_allhands", class = "PALADIN", title = "All Hands", label = "Lay on Hands on someone at 20% health or less", icon = "Spell_Holy_LayOnHands", kind = "support",
      stat = "allhands", unit = "Lay on Hands saves", steps = { 1, 2, 3, 4, 5 }, quote = "That took the whole hand." },
    { id = "k_double", classes = { DRUID = true, SHAMAN = true }, title = "On the Double", label = "Nature's Swiftness heals on someone at 20% health or less", icon = "Spell_Nature_RavenForm", kind = "support",
      stat = "double", unit = "swift saves", steps = { 1, 2, 3, 4, 5 },
      quotes = { DRUID = "Grew that one in a hurry.", SHAMAN = "The wind took a shortcut." } },
    { id = "k_choir", class = "PALADIN", title = "Choir Practice", label = "Holy Wrath damage", icon = "Spell_Holy_Excorcism", kind = "glory",
      dmg = { "Holy Wrath" }, unit = "Holy Wrath damage", steps = { 250, 750, 1500, 3000, 6000 }, quote = "They heard us from the street." },
    { id = "k_clearaisle", class = "PALADIN", title = "Clear Aisle", label = "Blessing of Freedom casts", icon = "Spell_Holy_SealOfValor", kind = "support",
      cast = { "Blessing of Freedom" }, unit = "Blessings of Freedom", steps = { 1, 3, 5, 8, 12 }, quote = "Please keep the aisle clear." },
    { id = "k_splitbill", class = "PALADIN", title = "Split the Bill", label = "Blessing of Sacrifice casts", icon = "Spell_Holy_SealOfSacrifice", kind = "support",
      cast = { "Blessing of Sacrifice" }, unit = "Blessings of Sacrifice", steps = { 1, 3, 5, 8, 12 }, quote = "I'll cover that part." },
    { id = "k_getthis", class = "PALADIN", title = "I'll Get This", label = "Used Divine Intervention", icon = "Spell_Nature_TimeStop", kind = "support", quality = 4,
      cast = { "Divine Intervention" }, unit = "Divine Intervention", fixed = true, quote = "Put the rest on my tab." },
    { id = "k_returnsender", class = "PALADIN", title = "Return to Sender", label = "Eye for an Eye damage", icon = "Spell_Holy_EyeforanEye", kind = "glory",
      dmg = { "Eye for an Eye" }, unit = "Eye for an Eye damage", steps = { 100, 300, 750, 1500, 3000 }, quote = "Postage was already paid." },
    { id = "k_thinkover", class = "PALADIN", title = "Think It Over", label = "Repentance casts", icon = "Spell_Holy_PrayerOfHealing", kind = "support",
      cast = { "Repentance" }, unit = "Repentances", steps = { 1, 3, 5, 8, 12 }, quote = "Take as long as you need." },
    -- PRIEST
    { id = "k_onloan", class = "PRIEST", title = "On Loan", label = "Power Infusion given to others", icon = "Spell_Holy_PowerInfusion", kind = "support",
      stat = "onloan", unit = "Power Infusions given", steps = { 1, 3, 5, 8, 12 }, quote = "Bring it back when you're done." },
    { id = "k_openseating", class = "PRIEST", title = "Open Seating", label = "Holy Nova damage and healing", icon = "Spell_Holy_HolyNova", kind = "support",
      both = { "Holy Nova" }, unit = "Holy Nova damage and healing", steps = { 500, 1500, 3000, 6000, 12000 }, quote = "Everyone got something." },
    { id = "k_secondhelp", class = "PRIEST", title = "Second Helping", label = "Prayer of Mending healing", icon = "Spell_Holy_Heal02", kind = "support",
      heal = { "Prayer of Mending" }, unit = "Prayer of Mending healing", steps = { 500, 1500, 3000, 6000, 12000 },
 quote = "There's plenty to go around." },
    { id = "k_afterhours", class = "PRIEST", title = "After Hours", label = "Spirit Tap procs", icon = "Spell_Shadow_Requiem", kind = "glory",
      stat = "spirittap", unit = "Spirit Taps", steps = { 1, 3, 5, 8, 12 }, quote = "The workday had technically ended." },
    { id = "k_closing", class = "PRIEST", title = "Closing Time", label = "Enemies feared by one Psychic Scream, nobody died", icon = "Spell_Shadow_PsychicScream", kind = "glory",
      fn = "fear", fear = "closing", unit = "", steps = { 2, 3, 4, 5, 6 }, castSteps = { 1, 2, 4, 6, 9 }, spell = "Psychic Scream", quote = "Everyone out, please." },
    { id = "k_noise", class = "PRIEST", title = "Noise Complaint", label = "Someone died after your Psychic Scream", icon = "Spell_Shadow_PsychicScream", kind = "comedy", quality = 1,
      fn = "oops", fear = "closing", oops = "died", unit = "", fixed = true, quote = "The neighbors came over." },
    { id = "k_eviction", class = "PRIEST", title = "Eviction Notice", label = "The party wiped after your Psychic Scream", icon = "Spell_Shadow_PsychicScream", kind = "comedy", quality = 2,
      fn = "oops", fear = "closing", oops = "wiped", unit = "", fixed = true, quote = "Everyone did, eventually, leave." },
    { id = "k_dividends", class = "PRIEST", title = "Shadow Dividends", label = "Vampiric Embrace healing", icon = "Spell_Shadow_UnsummonBuilding", kind = "support",
      heal = { "Vampiric Embrace" }, unit = "Vampiric Embrace healing", steps = { 500, 1500, 3000, 6000, 12000 }, quote = "The party gets a cut." },
    { id = "k_goingaround", class = "PRIEST", title = "Something Going Around", label = "Devouring Plague damage", icon = "Spell_Shadow_BlackPlague", kind = "glory",
      dmg = { "Devouring Plague" }, unit = "Devouring Plague damage", steps = { 250, 750, 1500, 3000, 6000 }, quote = "It's been going around." },
    { id = "k_libraryvoice", class = "PRIEST", title = "Library Voice", label = "Silence casts", icon = "Spell_Shadow_ImpPhaseShift", kind = "support",
      cast = { "Silence" }, unit = "Silences", steps = { 1, 3, 5, 8, 12 }, quote = "There are people trying to read." },
    { id = "k_helpyourself", class = "PRIEST", title = "Help Yourself", label = "Lightwell healing", icon = "Spell_Holy_SummonLightwell", kind = "support",
      heal = { "Lightwell" }, unit = "Lightwell healing", steps = { 500, 1500, 3000, 6000, 12000 }, quote = "Cups are by the well." },
    { id = "k_lastrequests", class = "PRIEST", title = "Last Requests", label = "Desperate Prayer healing", icon = "Spell_Holy_Restoration", kind = "support",
      heal = { "Desperate Prayer" }, unit = "Desperate Prayer healing", steps = { 500, 1500, 3000, 6000, 10000 }, quote = "All requests marked urgent." },
    { id = "k_nothingsee", class = "PRIEST", title = "Nothing to See", label = "Mind Soothe casts", icon = "Spell_Holy_MindSooth", kind = "support",
      cast = { "Mind Soothe" }, unit = "Mind Soothes", steps = { 1, 3, 5, 8, 12 }, quote = "Just passing through." },
    { id = "k_tempstaff", class = "PRIEST", title = "Temporary Staff", label = "Mind Control casts", icon = "Spell_Shadow_ShadowWordDominate", kind = "glory",
      cast = { "Mind Control" }, unit = "Mind Controls", steps = { 1, 2, 4, 6, 10 }, quote = "Training was brief." },
    -- ROGUE
    { id = "k_quietcorner", class = "ROGUE", title = "Quiet Corner", label = "Sap casts", icon = "Ability_Sap", kind = "support",
      cast = { "Sap" }, unit = "Saps", steps = { 1, 3, 5, 8, 12 }, quote = "He's having a little sit." },
    { id = "k_overthere", class = "ROGUE", title = "Over There", label = "Distract casts", icon = "Ability_Rogue_Distract", kind = "support",
      cast = { "Distract" }, unit = "Distracts", steps = { 1, 3, 5, 8, 12 }, quote = "Did you see that?" },
    { id = "k_reserved", class = "ROGUE", title = "Reserved Seat", label = "Death Mark casts", icon = "Spell_Shadow_DeathScream", kind = "glory",
      cast = { "Death Mark" }, unit = "Death Marks", steps = { 1, 3, 5, 8, 12 }, quote = "We put your name down." },
    { id = "k_prepshift", class = "ROGUE", title = "Prep Shift", label = "Slice and Dice uptime", icon = "Ability_Rogue_SliceDice", kind = "glory",
      up = true, unit = "of combat with Slice and Dice", steps = { 40, 55, 70, 85, 95 }, quote = "Keep chopping." },
    { id = "k_loosefit", class = "ROGUE", title = "Loose Fittings", label = "Expose Armor uptime on your target", icon = "Ability_Warrior_Riposte", kind = "support",
      up = true, unit = "of combat with Expose Armor on your target", steps = { 30, 50, 65, 80, 95 }, quote = "A few screws were missing." },
    { id = "k_cleancuts", class = "ROGUE", title = "Clean Cuts", label = "Eviscerate damage, whole dungeon", icon = "Ability_Rogue_Eviscerate", kind = "glory",
      dmg = { "Eviscerate" }, unit = "Eviscerate damage", steps = { 1000, 2500, 5000, 10000, 18000 }, quote = "Very little left to trim." },
    { id = "k_loosechange", class = "ROGUE", title = "Loose Change", label = "Pick Pocket casts", icon = "INV_Misc_Bag_11", kind = "comedy",
      cast = { "Pick Pocket" }, unit = "Pick Pockets", steps = { 5, 10, 20, 30, 50 }, quote = "You must've dropped it." },
    { id = "k_steppedout", class = "ROGUE", title = "Stepped Out", label = "Vanish uses", icon = "Ability_Vanish", kind = "glory",
      cast = { "Vanish" }, unit = "Vanishes", steps = { 1, 2, 3, 5, 7 }, quote = "Back in five." },
    { id = "k_eyesshut", class = "ROGUE", title = "Eyes Shut", label = "Blind casts", icon = "Spell_Shadow_MindSteal", kind = "support",
      cast = { "Blind" }, unit = "Blinds", steps = { 1, 2, 4, 6, 10 }, quote = "Tell me when to look." },
    { id = "k_falsebottom", class = "ROGUE", title = "False Bottom", label = "Traps disarmed", icon = "Spell_Shadow_GrimWard", kind = "support",
      cast = { "Disarm Trap" }, unit = "traps disarmed", steps = { 1, 2, 4, 6, 10 }, quote = "That drawer was always sticky." },
    -- SHAMAN
    { id = "k_firmfooting", class = "SHAMAN", title = "Firm Footing", label = "Enemies immobilized by Earthbound", icon = "Spell_Nature_StrengthOfEarthTotem02", kind = "support",
      fn = "earthbound", unit = "", steps = { 1, 3, 6, 10, 16 }, castSteps = { 1, 3, 5, 8, 12 }, quote = "They've decided to stay." },
    { id = "k_livewire", class = "SHAMAN", title = "Live Wire", label = "Chain Lightning damage, whole dungeon", icon = "Spell_Nature_ChainLightning", kind = "glory",
      dmg = { "Chain Lightning" }, unit = "Chain Lightning damage", steps = { 1000, 3000, 7500, 15000, 30000 }, quote = "The wiring is doing its best." },
    { id = "k_fasthands", class = "SHAMAN", title = "Fast Hands", label = "Flurry uptime", icon = "Ability_GhoulFrenzy", kind = "glory",
      up = true, unit = "of combat with Flurry", steps = { 30, 45, 55, 65, 75 }, quote = "We're behind on orders." },
    { id = "k_family", class = "SHAMAN", title = "Family Coverage", label = "Ancestral Fortitude uptime on the party", icon = "Spell_Nature_UndyingStrength", kind = "support",
      up = true, unit = "of combat with Ancestral Fortitude on someone", steps = { 30, 50, 65, 80, 95 }, quote = "The family plan covers this." },
    { id = "k_ontap", class = "SHAMAN", title = "On Tap", label = "Mana Tide Totem casts", icon = "Spell_Frost_SummonWaterElemental", kind = "support",
      cast = { "Mana Tide Totem" }, unit = "Mana Tide Totems", steps = { 2, 5, 10, 16, 25 }, quote = "Refills are included." },
    -- WARLOCK
    { id = "k_slowburn", class = "WARLOCK", title = "Slow Burn", label = "All your DoTs on your target", icon = "Spell_Shadow_AbominationExplosion", kind = "glory",
      up = true, unit = "of combat with all your DoTs on your target", steps = { 25, 45, 65, 80, 95 }, quote = "Everything's on the stove." },
    { id = "k_staffreduction", class = "WARLOCK", title = "Staff Reduction", label = "Used Demonic Sacrifice", icon = "Spell_Shadow_SacrificialShield", kind = "comedy", quality = 2,
      fn = "sacrifice", unit = "", fixed = true, quote = "The position has been eliminated." },
    { id = "k_kitchenfire", class = "WARLOCK", title = "Kitchen Fire", label = "Hellfire damage", icon = "Spell_Fire_Incinerate", kind = "glory",
      dmg = { "Hellfire" }, unit = "Hellfire damage", steps = { 500, 1500, 3000, 6000, 12000 }, quote = "That pan is still good." },
    { id = "k_stillstanding", class = "WARLOCK", title = "Still Standing", label = "Hellfire channels finished alive", icon = "Spell_Fire_Incinerate", kind = "glory",
      stat = "hfAlive", unit = "Hellfires survived", steps = { 1, 4, 8, 12, 16 }, quote = "That's what the apron is for." },
    { id = "k_inthesoup", class = "WARLOCK", title = "In the Soup", label = "Died during Hellfire", icon = "Spell_Fire_Fire", kind = "comedy",
      stat = "hfDied", unit = "Hellfire deaths", steps = { 1, 2, 3, 4, 5 }, quote = "Please move the pan first." },
    { id = "k_lastorders", class = "WARLOCK", title = "Last Orders", label = "Enemies feared by one Howl of Terror, nobody died", icon = "Spell_Shadow_DeathScream", kind = "glory",
      fn = "fear", fear = "lastorders", unit = "", steps = { 2, 3, 4, 5, 6 }, castSteps = { 1, 2, 4, 6, 9 }, spell = "Howl of Terror", quote = "They left their drinks." },
    { id = "k_mixedreviews", class = "WARLOCK", title = "Mixed Reviews", label = "Someone died after your Howl of Terror", icon = "Spell_Shadow_DeathScream", kind = "comedy", quality = 1,
      fn = "oops", fear = "lastorders", oops = "died", unit = "", fixed = true, quote = "The room had notes." },
    { id = "k_deadaudience", class = "WARLOCK", title = "Dead Audience", label = "The party wiped after your Howl of Terror", icon = "Spell_Shadow_DeathScream", kind = "comedy", quality = 2,
      fn = "oops", fear = "lastorders", oops = "wiped", unit = "", fixed = true, quote = "No encore was requested." },
    { id = "k_delivery", class = "WARLOCK", title = "Special Delivery", label = "Inferno damage", icon = "Spell_Shadow_SummonInfernal", kind = "glory",
      fn = "inferno", unit = "", steps = { 1000, 3000, 6000, 10000, 16000 }, castSteps = { 1, 2, 3, 4, 5 }, quote = "We'll need a bigger doorstep." },
    -- (0.44.23) House Special: one shared card per run for the group's warlocks, by group size (a Healthstone
    -- doesn't say who made it). 5-man keeps the dungeon steps; bigger groups scale them by size / 5.
    { id = "k_housespecial", class = "WARLOCK", title = "House Special (5-man)", label = "Group healing from Healthstones", icon = "INV_Stone_04", kind = "support",
      fn = "healthstone", group = true, size = 5, unit = "", steps = { 600, 1800, 3600, 6000, 9600 }, quote = "One per customer, please." },
    { id = "k_housespecial10", class = "WARLOCK", title = "House Special (10-man)", label = "Group healing from Healthstones", icon = "INV_Stone_04", kind = "support",
      fn = "healthstone", group = true, size = 10, unit = "", steps = { 1200, 3600, 7200, 12000, 19200 }, quote = "One per customer, please." },
    { id = "k_housespecial20", class = "WARLOCK", title = "House Special (20-man)", label = "Group healing from Healthstones", icon = "INV_Stone_04", kind = "support",
      fn = "healthstone", group = true, size = 20, unit = "", steps = { 2400, 7200, 14400, 24000, 38400 }, quote = "One per customer, please." },
    { id = "k_housespecial40", class = "WARLOCK", title = "House Special (40-man)", label = "Group healing from Healthstones", icon = "INV_Stone_04", kind = "support",
      fn = "healthstone", group = true, size = 40, unit = "", steps = { 4800, 14400, 28800, 48000, 76800 }, quote = "One per customer, please." },
    { id = "k_timeout", class = "WARLOCK", title = "Time Out", label = "Banish casts", icon = "Spell_Shadow_Cripple", kind = "support",
      cast = { "Banish" }, unit = "Banishes", steps = { 1, 3, 5, 8, 12 }, quote = "Sit there and think about it." },
    { id = "k_shortcontract", class = "WARLOCK", title = "Short Contract", label = "Subjugate Demon casts", icon = "Spell_Shadow_EnslaveDemon", kind = "comedy",
      cast = { "Subjugate Demon", "Enslave Demon" }, unit = "demons subjugated", steps = { 1, 2, 4, 6, 10 }, quote = "The terms were mostly verbal." },
    -- WARRIOR
    { id = "k_roughedges", class = "WARRIOR", title = "Rough Edges", label = "Bleed damage", icon = "Ability_Gouge", kind = "glory",
      dmg = { "Rend", "Deep Wound", "Deep Wounds" }, unit = "bleed damage", steps = { 500, 1000, 2500, 5000, 10000 }, quote = "We'll sand it down later." },
    { id = "k_waitup", class = "WARRIOR", title = "Wait Up", label = "Enemies slowed by Piercing Howl", icon = "Spell_Shadow_DeathScream", kind = "support",
      fn = "howl", unit = "", steps = { 2, 5, 10, 20, 35 }, castSteps = { 1, 3, 5, 8, 12 }, quote = "Some of us have short legs." },
    { id = "k_comingthrough", class = "WARRIOR", title = "Coming Through", label = "Intercept casts", icon = "Ability_Rogue_Sprint", kind = "glory",
      cast = { "Intercept" }, unit = "Intercepts", steps = { 1, 3, 5, 8, 12 }, quote = "Should've used the side door." },
    { id = "k_clearfloor", class = "WARRIOR", title = "Clear the Floor", label = "Whirlwind damage in one fight", icon = "Ability_Whirlwind", kind = "glory",
      fn = "pullmax", pull = { "Whirlwind" }, unit = "Whirlwind damage in one fight", steps = { 500, 1000, 2500, 5000, 10000 }, quote = "Chairs go up at closing." },
    { id = "k_coatcheck", class = "WARRIOR", title = "Coat Check", label = "Disarm casts", icon = "Ability_Warrior_Disarm", kind = "support",
      cast = { "=Disarm" }, unit = "Disarms", steps = { 1, 2, 4, 6, 10 }, quote = "You'll need the ticket." },
    { id = "k_peelhere", class = "WARRIOR", title = "Peel Here", label = "Five Sunder Armor stacks on your target", icon = "Ability_Warrior_Sunder", kind = "support",
      up = true, unit = "of combat with five Sunders on your target", steps = { 25, 45, 65, 80, 95 }, quote = "The label said easy-open." },
    { id = "k_walkitoff", class = "WARRIOR", title = "Walk It Off", label = "Blood Craze healing", icon = "Spell_Shadow_SummonImp", kind = "support",
      heal = { "Blood Craze" }, unit = "Blood Craze healing", steps = { 250, 750, 1500, 3000, 6000 }, quote = "There's a rag under the bar.", goreNote = true },
    { id = "k_houserules", class = "WARRIOR", title = "House Rules", label = "Enemy buffs removed with Shield Slam", icon = "INV_Shield_05", kind = "glory",
      fn = "shieldslam", unit = "", steps = { 2, 5, 10, 20, 35 }, quote = "We don't allow that indoors." },
}
TS.CLASS_CARDS = D
local BY_ID = {}
for _, d in ipairs(D) do
    BY_ID[d.id] = d
    TS.CARDS[d.id] = { id = d.id, title = d.title, label = d.label, quality = d.quality or 1, icon = I .. d.icon, kind = d.kind,
        quote = d.quote, quotes = d.quotes, classCard = true, forClass = d.class, forClasses = d.classes }
end
TS.CLASS_CARD_DEFS = BY_ID
function TS.ClassCardDef(id) return BY_ID[id] end
-- (0.44.27) one rule for every class card (user, Dec 16): Common, Uncommon, Rare, Epic and Legendary sit at
-- 10%, 25%, 42%, 65% and 100% of the card's Legendary number.
--   * damage and healing totals: in a raid the Legendary number is about 1.5 times the best player on a real Hyjal
--     night (Dec 15 meters), so that night's best lands Epic. A card nobody produced a number for: 20 times its
--     dungeon Legendary, an estimate. Onyxia's Lair is short: 0.6 of that. Below level 60 the steps scale by level.
--   * a best-single-fight total doesn't grow with the length of a raid: the same steps everywhere.
--   * House Special is a group total: it scales with the raid's size.
--   * counts: casts need twice as many in a raid; uptime, saves and targets per cast stay as they are.
local SHAPE = { 0.10, 0.25, 0.42, 0.65, 1 }
local RAID_MARK = {
    k_nightlights = 1000000, k_bearclaws = 450000, k_bearneeds = 200000, k_indoorvoice = 40000,
    k_longreceipts = 180000, k_longfuse = 600000, k_arcane = 330000, k_ovenruns = 725000, k_stillcooking = 280000,
    k_secondhelp = 700000, k_dividends = 265000, k_goingaround = 300000, k_cleancuts = 870000,
    k_kitchenfire = 370000, k_roughedges = 80000, k_walkitoff = 7000,
}
-- (0.45) each raid's own Legendary number, from public logs of that raid (about 1 run in 10 reaches it). A card
-- not listed for a raid keeps the general raid number above.
local RAID_TIERS = {
    hyjal = {
        k_dotouch = 130000, k_nightlights = 1400000, k_bearclaws = 500000, k_catscratch = 1300000,
        k_roots = 4, k_bearneeds = 120000, k_bigbites = 170000, k_indoorvoice = 29000, k_keepwater = 92,
        k_backonshift = 7, k_airmail = 670, k_longreceipts = 240000, k_longfuse = 1000000,
        k_shortstride = 120, k_batteries = 31000, k_arcane = 2800000, k_ovenruns = 530000,
        k_stillcooking = 160000, k_livestock = 2, k_shock = 420000, k_choir = 86000, k_clearaisle = 6,
        k_openseating = 14000, k_secondhelp = 1300000, k_dividends = 320000, k_goingaround = 430000,
        k_libraryvoice = 7, k_overthere = 7, k_reserved = 390, k_prepshift = 77, k_cleancuts = 680000,
        k_loosechange = 46, k_steppedout = 38, k_eyesshut = 2, k_firmfooting = 8, k_livewire = 1300000,
        k_fasthands = 70, k_family = 73, k_ontap = 24, k_kitchenfire = 530000, k_timeout = 6,
        k_roughedges = 210000, k_comingthrough = 45,
        -- (0.45.19) Elbow Room, provisional (Coldrice 571k on the Dec 23 run lands Rare; Epic 620k). Barrow Deeps
        -- and Onyxia have no Arcane Explosion numbers yet and keep the general raid ladder.
        k_arcaneexplosion = 950000,
    },
    barrow = {
        k_dotouch = 110000, k_nightlights = 1100000, k_bearclaws = 300000, k_catscratch = 840000,
        k_roots = 12, k_bearneeds = 72000, k_bigbites = 170000, k_indoorvoice = 18000, k_keepwater = 94,
        k_backonshift = 3, k_airmail = 530, k_longreceipts = 220000, k_longfuse = 610000,
        k_shortstride = 410, k_batteries = 22000, k_arcane = 1600000, k_ovenruns = 330000,
        k_stillcooking = 140000, k_livestock = 18, k_shock = 370000, k_choir = 9500, k_clearaisle = 2,
        k_thinkover = 6, k_secondhelp = 840000, k_dividends = 240000, k_goingaround = 270000,
        k_libraryvoice = 7, k_overthere = 7, k_reserved = 250, k_prepshift = 74, k_cleancuts = 780000,
        k_loosechange = 29, k_steppedout = 14, k_firmfooting = 11, k_livewire = 860000, k_fasthands = 70,
        k_family = 65, k_ontap = 13, k_kitchenfire = 340000, k_timeout = 7, k_shortcontract = 4,
        k_roughedges = 110000, k_comingthrough = 30,
    },
    onyxia = {
        k_dotouch = 80000, k_nightlights = 200000, k_bearclaws = 130000, k_catscratch = 520000,
        k_bearneeds = 20000, k_bigbites = 40000, k_indoorvoice = 4700, k_keepwater = 99, k_backonshift = 2,
        k_airmail = 110, k_longreceipts = 70000, k_longfuse = 290000, k_shortstride = 81,
        k_batteries = 26000, k_arcane = 720000, k_ovenruns = 130000, k_icepicks = 60000,
        k_stillcooking = 42000, k_shock = 110000, k_openseating = 17000, k_secondhelp = 230000,
        k_afterhours = 6, k_dividends = 29000, k_goingaround = 120000, k_reserved = 93, k_prepshift = 78,
        k_cleancuts = 150000, k_steppedout = 6, k_firmfooting = 8, k_livewire = 130000, k_fasthands = 73,
        k_family = 63, k_ontap = 6, k_kitchenfire = 300000, k_roughedges = 61000, k_comingthrough = 16,
        k_walkitoff = 4900,
        -- (0.45.19) Whirlwind in one fight, from the Dec 22 run's four warriors: 15k Rare, 25k Epic, 50k Legendary
        k_clearfloor = { 2000, 7000, 15000, 25000, 50000 },
        -- (0.45.19) arcane damage, the Dec 22 run's three mages: 100k Common to 250k Epic
        k_arcane = { 100000, 150000, 200000, 250000, 360000 },
    },
}
local RAID_UNKNOWN = 20       -- no real raid number: this many times the dungeon Legendary
local HS_RAID_MARK20 = 200000 -- House Special Legendary for a 20-player raid
local function nice(x)
    if x <= 0 then return 0 end
    local p = 10 ^ (math.floor(math.log(x) / math.log(10)) - 1)
    return math.floor(x / p + 0.5) * p
end
local function ladder(mark)
    local t = {}
    for i = 1, 5 do t[i] = math.floor((i == 5 and mark or nice(mark * SHAPE[i])) + 0.5) end
    return t
end
local function times(steps, f)
    local t = {}
    for i = 1, 5 do if steps[i] then t[i] = steps[i] * f end end
    return t
end
for _, d in ipairs(D) do
    if d.steps and not d.fixed then
        d.amount = not d.up and d.steps[5] >= 1000
        if d.amount then
            d.steps = ladder(d.steps[5])
            if d.group then d.raidSteps = ladder(HS_RAID_MARK20 * d.size / 20)
            elseif d.fn == "pullmax" then d.raidSteps = ladder(TS.PULLMAX_RAID_MARK or 50000)   -- (0.45.19) a raid fight is bigger: Onyxia's numbers until a raid has its own
            else d.raidSteps = ladder(RAID_MARK[d.id] or d.steps[5] * RAID_UNKNOWN) end
        else
            local more = not d.up and not d.stat and d.fn ~= "fear" and d.steps[5] > 5
            d.raidSteps = times(d.steps, more and 2 or 1)
        end
        if d.castSteps then d.raidCastSteps = times(d.castSteps, 2) end
        for raid, marks in pairs(RAID_TIERS) do
            local top = marks[d.id]
            if top then
                local t
                -- (0.45.19) a raid may set all five steps itself
                if type(top) == "table" then t = {}; for i = 1, 5 do t[i] = top[i] end
                elseif d.amount then t = ladder(top)
                elseif d.up then   -- uptime: the same gaps under the new top
                    t = {}
                    for i = 1, 5 do t[i] = math.max(1, top - (d.steps[5] - d.steps[i])) end
                else               -- counts: 10, 25, 42, 65 and 100 percent, never below one
                    t = {}
                    for i = 1, 5 do t[i] = math.max(1, math.ceil(top * SHAPE[i] - 1e-9)) end
                end
                d.tiers = d.tiers or {}
                d.tiers[raid] = t
            end
        end
    end
end
-- (0.44.24) a raid: its instance type says so, or (old runs saved without one) more than 5 were listed
function TS.ClassRunIsRaid(run)
    if not run then return false end
    if TS.RunRaidKey and TS.RunRaidKey(run) then return true end
    if run.itype then return run.itype == "raid" end
    local n = 0
    for _ in pairs(run.members or {}) do n = n + 1 end
    return n > 5
end
-- the steps a class card is judged on in a run: its raid steps in a raid, else its own; a damage or healing total
-- below level 60 is scaled by the holder's level
function TS.ClassStepsFor(d, run, level)
    local raid = d.raidSteps and TS.ClassRunIsRaid(run)
    local steps = raid and d.raidSteps or d.steps
    local key = raid and TS.RunRaidKey and TS.RunRaidKey(run)
    local own = key and d.tiers and d.tiers[key]
    if own then steps = own end
    if not steps or not d.amount or d.group then return steps end
    local f = 1
    if not own and key == "onyxia" and d.fn ~= "pullmax" then f = 0.6 end
    if level and level < 60 then f = f * math.max(0.2, level / 60) end
    if f == 1 then return steps end
    local out = {}
    for i = 1, 5 do out[i] = math.floor(nice(steps[i] * f) + 0.5) end
    return out
end
local function classOK(d, class)
    if d.classes then return d.classes[class] == true end
    return d.class == class
end

------------------------------------------------------------------------
-- Name matching: "Pyroblast" matches "Pyroblast" and "Pyroblast Effect", never "Pyroblastic";
-- "=Disarm" matches only "Disarm"; "*Hawk" matches any name with Hawk in it except Aspect of the Hawk.
------------------------------------------------------------------------
local function nameIs(name, w)
    if type(name) ~= "string" then return false end
    if w:sub(1, 1) == "=" then return name == w:sub(2) end
    if w:sub(1, 1) == "*" then
        local word = w:sub(2)
        return name:find(word, 1, true) ~= nil and not name:find("Aspect", 1, true)
    end
    if name == w then return true end
    return name:sub(1, #w + 1) == w .. " " or name:sub(1, #w + 1) == w .. ":"
end
local function anyName(name, list)
    for _, w in ipairs(list or {}) do if nameIs(name, w) then return true end end
    return false
end
TS.ClassSpellMatch = anyName   -- (0.44.21) the card backs match spells the same way
TS.ClassCardNameIs = nameIs

-- which cast-counted cards a spell name feeds
local function castCardsFor(name)
    local out
    for _, d in ipairs(D) do
        if d.cast and anyName(name, d.cast) then out = out or {}; out[#out + 1] = d.id end
    end
    return out
end

------------------------------------------------------------------------
-- Per-run storage: run.members[name].stats.k = { casts = {id=n}, up = {id={c,t}}, ...numbers... }
------------------------------------------------------------------------
local function kOf(name)
    local run = TS.run
    local m = run and name and run.members[name]
    if not m then return nil end
    m.stats = m.stats or {}
    m.stats.k = m.stats.k or {}
    return m.stats.k, m
end
local function bump(name, key, n)
    local k = kOf(name)
    if k then k[key] = (k[key] or 0) + (n or 1) end
end
local function unitName(unit)
    if not unit or issecret(unit) then return nil end
    if unit == "player" then return TS.me end
    local n = TS.UnitFull and TS.UnitFull(unit)
    if issecret(n) then return nil end
    return n
end
local PARTY = { "player", "party1", "party2", "party3", "party4" }

local function auraAt(unit, i, filter)
    if C_UnitAuras and C_UnitAuras.GetAuraDataByIndex then
        local ok, a = pcall(C_UnitAuras.GetAuraDataByIndex, unit, i, filter)
        if ok and type(a) == "table" and not issecret(a) then return a end
        return nil
    end
    if UnitAura then
        local ok, name, _, count, _, _, _, source, _, _, spellId = pcall(UnitAura, unit, i, filter)
        if ok and name then return { name = name, applications = count, sourceUnit = source, spellId = spellId } end
    end
end
-- the first aura on a unit that passes test(a); nil when none (or hidden)
local function findAura(unit, filter, test)
    if not (UnitExists and UnitExists(unit)) then return nil end
    for i = 1, 40 do
        local a = auraAt(unit, i, filter)
        if not a then break end
        if not issecret(a.name) and test(a) then return a end
    end
end
local function mine(a) return a.sourceUnit ~= nil and not issecret(a.sourceUnit) and (a.sourceUnit == "player" or a.sourceUnit == "pet") end
local function hostileTarget()
    return UnitExists and UnitExists("target") and UnitCanAttack and UnitCanAttack("player", "target") and not (UnitIsDead and UnitIsDead("target"))
end
local function healthPct(unit)
    if not (UnitHealth and UnitHealthMax) then return nil end
    local h, mx = UnitHealth(unit), UnitHealthMax(unit)
    if issecret(h) or issecret(mx) or type(h) ~= "number" or type(mx) ~= "number" or mx <= 0 then return nil end
    return h / mx * 100
end
local function unitByName(target)
    if type(target) ~= "string" or issecret(target) or target == "" then return nil end
    for _, u in ipairs(PARTY) do
        if UnitExists and UnitExists(u) then
            local n = UnitName and UnitName(u)
            if n and not issecret(n) and (n == target or unitName(u) == target or (TS.first and TS.first(unitName(u) or "") == target)) then return u end
        end
    end
end

------------------------------------------------------------------------
-- 3. Uptime. Own buffs are re-checked on every change to them (timed); target and party auras every second.
------------------------------------------------------------------------
local HOTS = { "Rejuvenation", "Regrowth", "Lifebloom" }
local DOTS = { "Corruption", "Immolate", "Siphon Life", "Unstable Affliction" }
local knownDots -- this run's DoTs the warlock knows (looked up as the run starts)
local function knows(spell)
    local id
    if C_Spell and C_Spell.GetSpellInfo then
        local ok, info = pcall(C_Spell.GetSpellInfo, spell)
        id = ok and type(info) == "table" and info.spellID
    elseif GetSpellInfo then
        local ok, _, _, _, _, _, _, sid = pcall(GetSpellInfo, spell)
        id = ok and sid
    end
    if not id or issecret(id) then return false end
    if IsSpellKnown then
        local ok, k = pcall(IsSpellKnown, id)
        if ok and k ~= nil and not issecret(k) then return k == true end
    end
    return true
end
local function lookupDots()
    knownDots = { list = {}, curse = knows("Curse of Agony") or knows("Curse of Doom") }
    for _, s in ipairs(DOTS) do if knows(s) then knownDots.list[#knownDots.list + 1] = s end end
end
TS.ClassCardKnownDots = function() return knownDots end

-- each uptime card: whose (class), player = only our own buffs (timed on change), ev = covered?, valid = does this second count?
local UP = {
    k_prepshift = { class = "ROGUE", player = true, ev = function() return findAura("player", "HELPFUL", function(a) return a.name == "Slice and Dice" end) ~= nil end },
    k_fasthands = { class = "SHAMAN", player = true, ev = function() return findAura("player", "HELPFUL", function(a) return a.name == "Flurry" end) ~= nil end },
    k_loosefit = { class = "ROGUE", valid = hostileTarget,
        ev = function() return findAura("target", "HARMFUL", function(a) return a.name == "Expose Armor" and mine(a) end) ~= nil end },
    k_peelhere = { class = "WARRIOR", valid = hostileTarget,
        ev = function() return findAura("target", "HARMFUL", function(a) return a.name == "Sunder Armor" and not issecret(a.applications) and (a.applications or 0) >= 5 end) ~= nil end },
    k_keepwater = { class = "DRUID",
        ev = function()
            for _, u in ipairs(PARTY) do
                if findAura(u, "HELPFUL", function(a) return mine(a) and anyName(a.name, HOTS) end) then return true end
            end
            return false
        end },
    k_family = { class = "SHAMAN",
        ev = function()
            for _, u in ipairs(PARTY) do
                if findAura(u, "HELPFUL", function(a) return a.name == "Ancestral Fortitude" and mine(a) end) then return true end
            end
            return false
        end },
    k_slowburn = { class = "WARLOCK", valid = function() return hostileTarget() and knownDots and (#knownDots.list > 0 or knownDots.curse) end,
        ev = function()
            for _, s in ipairs(knownDots.list) do
                if not findAura("target", "HARMFUL", function(a) return a.name == s and mine(a) end) then return false end
            end
            if knownDots.curse and not findAura("target", "HARMFUL", function(a) return mine(a) and a.name:find("^Curse of ") ~= nil end) then return false end
            return true
        end },
}
TS.CLASS_UPTIME = UP
TS.UPTIME_SKIP, TS.UPTIME_MIN_FIGHT, TS.UPTIME_MIN_TOTAL = 3, 20, 60
local fight -- { t0, keys = { id = { on, valid, last, c, t } } }
local function myClass()
    local m = TS.run and TS.run.members[TS.me]
    return (m and m.class) or (UnitClass and select(2, UnitClass("player")))
end
local function sample(id, st, t)
    local u = UP[id]
    local from = math.max(st.last, fight.t0 + TS.UPTIME_SKIP)
    if t > from and st.valid then
        st.t = st.t + (t - from)
        if st.on then st.c = st.c + (t - from) end
    end
    st.last = t
    local okv, v = pcall(function() return (not u.valid) or u.valid() end)
    st.valid = okv and v and true or false
    if st.valid then
        local okc, c = pcall(u.ev)
        st.on = okc and c == true
    else st.on = false end
end
local function sampleAll(onlyPlayer)
    if not fight then return end
    local t = now()
    for id, st in pairs(fight.keys) do
        if not onlyPlayer or UP[id].player then sample(id, st, t) end
    end
end
function TS:UptimeFightStart()
    if not self.run then return end
    local class = myClass()
    fight = { t0 = now(), keys = {} }
    for id, u in pairs(UP) do
        if u.class == class then fight.keys[id] = { on = false, valid = false, last = fight.t0, c = 0, t = 0 } end
    end
    sampleAll()
end
function TS:UptimeFightEnd()
    if not fight then return end
    sampleAll()
    local f = fight
    fight = nil
    if now() - f.t0 < TS.UPTIME_MIN_FIGHT then return end
    local k = kOf(self.me)
    if not k then return end
    k.up = k.up or {}
    for id, st in pairs(f.keys) do
        if st.t > 0 then
            local r = k.up[id] or { c = 0, t = 0 }
            r.c = math.floor((r.c + st.c) * 10 + 0.5) / 10
            r.t = math.floor((r.t + st.t) * 10 + 0.5) / 10
            k.up[id] = r
        end
    end
end

------------------------------------------------------------------------
-- 4. Nameplate debuff counter: distinct enemies carrying an effect, a moment after the cast
------------------------------------------------------------------------
local function countPlates(test)
    local seen, n = {}, 0
    for i = 1, 40 do
        local u = "nameplate" .. i
        if UnitExists and UnitExists(u) and (not UnitCanAttack or UnitCanAttack("player", u)) then
            local g = UnitGUID and UnitGUID(u)
            local key = (g and not issecret(g)) and g or u
            if not seen[key] and findAura(u, "HARMFUL", test) then seen[key] = true; n = n + 1 end
        end
    end
    return n
end
TS.ClassCardCountPlates = countPlates
local function later(sec, fn) if C_Timer and C_Timer.After then C_Timer.After(sec, function() TS.Safe("classcards", fn) end) end end

------------------------------------------------------------------------
-- Pulls (for the fear cards): deaths and wipes during each fight
------------------------------------------------------------------------
local pull
local FEARS = { ["Psychic Scream"] = "closing", ["Howl of Terror"] = "lastorders" }
local function deathsNow()
    local n = 0
    for _, m in pairs(TS.run and TS.run.members or {}) do n = n + ((m.stats and m.stats.deaths) or 0) end
    return n
end
local function allDead()
    local any, alive = false, false
    for _, u in ipairs(PARTY) do
        if UnitExists and UnitExists(u) then
            any = true
            if not (TS.ReallyDead and TS.ReallyDead(u)) then alive = true end
        end
    end
    return any and not alive
end
local function pullStart()
    pull = { d0 = deathsNow(), w0 = TS.run and TS.run.wipes or 0, wipe = false, fears = {} }
end
local function pullEnd()
    local p = pull
    pull = nil
    if not p or not next(p.fears) then return end
    later(2.5, function()
        if not TS.run then return end
        local deaths = deathsNow() - p.d0
        local wiped = p.wipe or ((TS.run.wipes or 0) > p.w0)
        local k = kOf(TS.me)
        if not k then return end
        for key, f in pairs(p.fears) do
            if deaths == 0 and not wiped then
                k[key .. "Casts"] = (k[key .. "Casts"] or 0) + f.casts
                if f.seen then k[key .. "Seen"] = true end
                k[key .. "Best"] = math.max(k[key .. "Best"] or 0, f.best or 0)
            elseif wiped then k[key .. "Wiped"] = (k[key .. "Wiped"] or 0) + 1
            else k[key .. "Died"] = (k[key .. "Died"] or 0) + 1 end
        end
    end)
end

------------------------------------------------------------------------
-- 1. Casts (and the moments that need a look right after a cast)
------------------------------------------------------------------------
local hellfire, lastDeath = nil, -1000
local pending = {} -- castGUID -> stat to bump when the cast succeeds (emergency heals)
local petFamily

function TS:ClassCardCast(unit, castGUID, spellID)
    if not self.run then return end
    local name = spellName(spellID)
    if not name then return end
    local who = unitName(unit)
    if not who or not self.run.members[who] then return end
    local ids = castCardsFor(name)
    if ids then
        local k = kOf(who)
        k.casts = k.casts or {}
        for _, id in ipairs(ids) do k.casts[id] = (k.casts[id] or 0) + 1 end
    end
    -- (0.44.16) when a Mana Tide went down, so the party members who then wear its buff are credited to this shaman
    if name == "Mana Tide Totem" then
        TS.lastManaTide = { who = who, t = now() }
        -- (0.44.19) when each tide went down (clock time, so it survives a reload), for the card's back
        local k = kOf(who)
        k.tideT = k.tideT or {}
        if #k.tideT < 200 then k.tideT[#k.tideT + 1] = time and time() or 0 end
    end
    if unit ~= "player" then return end
    if castGUID and not issecret(castGUID) and pending[castGUID] then
        bump(self.me, pending[castGUID]); pending[castGUID] = nil
    end
    local fearKey = FEARS[name]
    if fearKey then
        pull = pull or { d0 = deathsNow(), w0 = self.run.wipes or 0, wipe = false, fears = {} }
        local f = pull.fears[fearKey] or { casts = 0, best = 0 }
        pull.fears[fearKey] = f
        f.casts = f.casts + 1
        later(1, function()
            local n = countPlates(function(a) return a.name == name and mine(a) end)
            if n > 0 then f.seen = true end
            f.best = math.max(f.best, n)
        end)
    elseif name == "Piercing Howl" then
        later(1, function()
            local n = countPlates(function(a) return a.name == "Piercing Howl" and mine(a) end)
            if n > 0 then bump(self.me, "howlSlowed", n) end
        end)
    elseif name == "Earthbind Totem" then
        later(1, function()
            local n = countPlates(function(a) return a.name == "Earthbound" or (not issecret(a.spellId) and a.spellId == 1222988) end)
            if n > 0 then bump(self.me, "earthbound", n) end
        end)
    elseif name == "Demonic Sacrifice" then
        local k = kOf(self.me)
        k.sacrifice = (UnitCreatureFamily and UnitExists and UnitExists("pet") and UnitCreatureFamily("pet")) or petFamily or k.sacrifice or "?"
        if issecret(k.sacrifice) then k.sacrifice = petFamily or "?" end
    end
end

-- the target of a heal, read before the heal lands (Lay on Hands; a heal made instant by Nature's Swiftness)
local SWIFT_HEALS = { "Healing Touch", "Regrowth", "Healing Wave", "Lesser Healing Wave", "Chain Heal" }
function TS:ClassCardSent(unit, target, castGUID, spellID)
    if not self.run or unit ~= "player" then return end
    local name = spellName(spellID)
    if not name or not castGUID or issecret(castGUID) then return end
    local stat
    if name == "Lay on Hands" then stat = "allhands"
    elseif anyName(name, SWIFT_HEALS) and findAura("player", "HELPFUL", function(a) return a.name == "Nature's Swiftness" end) then stat = "double" end
    if not stat then return end
    local u = unitByName(target) or ((target == nil or target == "") and "player") or nil
    local pct = u and healthPct(u)
    if pct and pct <= 20 then pending[castGUID] = stat end
end

------------------------------------------------------------------------
-- Auras that start on someone: Blessing of Protection (Under Glass), Power Infusion (On Loan), Spirit Tap (After Hours)
------------------------------------------------------------------------
local wearing = {} -- "Name|Aura" -> true while it's on
local WATCH = { ["Blessing of Protection"] = true, ["Power Infusion"] = true, ["Spirit Tap"] = true, ["Mana Tide"] = true, ["Mana Tide Totem"] = true }
-- (0.44.16) who a Mana Tide buff came from: its caster when the game names one of us, else the shaman whose Mana Tide
-- Totem went down in the last 15 s (the buff's source is usually the totem, which names no one)
local function manaTideCaster(caster)
    local run = TS.run
    if caster and run.members[caster] and run.members[caster].class == "SHAMAN" then return caster end
    local l = TS.lastManaTide
    if l and run.members[l.who] and now() - l.t <= 15 then return l.who end
end
local function watchUnit(unit)
    local run = TS.run
    local wearer = unitName(unit)
    if not run or not wearer or not run.members[wearer] then return end
    local found = {}
    if UnitExists and UnitExists(unit) then
        for i = 1, 40 do
            local a = auraAt(unit, i, "HELPFUL")
            if not a then break end
            if not issecret(a.name) and WATCH[a.name] then found[a.name] = a end
        end
    end
    for aura in pairs(WATCH) do
        local key = wearer .. "|" .. aura
        local a = found[aura]
        if a and not wearing[key] then
            wearing[key] = true
            local src = a.sourceUnit
            local caster = (src and not issecret(src)) and unitName(src) or nil
            if aura == "Spirit Tap" then
                if wearer == TS.me then bump(TS.me, "spirittap") end
            elseif aura == "Mana Tide" or aura == "Mana Tide Totem" then
                -- who was refilled (names and how many times each); mana restored isn't readable, so never a number of mana
                local sh = manaTideCaster(caster)
                if sh then
                    local k = kOf(sh)
                    k.tideTo = k.tideTo or {}
                    k.tideTo[wearer] = (k.tideTo[wearer] or 0) + 1
                end
            elseif caster and run.members[caster] then
                if aura == "Blessing of Protection" then
                    local pct = healthPct(unit)
                    if pct and pct <= 20 then bump(caster, "underglass") end
                elseif aura == "Power Infusion" and caster ~= wearer then
                    local k = kOf(caster)
                    k.onloan = (k.onloan or 0) + 1
                    k.onloanTo = k.onloanTo or {}
                    k.onloanTo[wearer] = (k.onloanTo[wearer] or 0) + 1
                end
            end
        elseif not a then wearing[key] = nil end
    end
end

------------------------------------------------------------------------
-- Events
------------------------------------------------------------------------
local cf = CreateFrame("Frame")
pcall(function() cf:RegisterUnitEvent("UNIT_SPELLCAST_SUCCEEDED", "player", "party1", "party2", "party3", "party4") end)
pcall(function() cf:RegisterUnitEvent("UNIT_SPELLCAST_SENT", "player") end)
pcall(function() cf:RegisterUnitEvent("UNIT_SPELLCAST_CHANNEL_START", "player") end)
pcall(function() cf:RegisterUnitEvent("UNIT_SPELLCAST_CHANNEL_STOP", "player") end)
cf:SetScript("OnEvent", function(_, ev, unit, a2, a3, a4)
    if ev == "UNIT_SPELLCAST_SUCCEEDED" then TS.Safe("classcards", TS.ClassCardCast, TS, unit, a2, a3)
    elseif ev == "UNIT_SPELLCAST_SENT" then TS.Safe("classcards", TS.ClassCardSent, TS, unit, a2, a3, a4)
    elseif ev == "UNIT_SPELLCAST_CHANNEL_START" then
        if TS.run and spellName(a3) == "Hellfire" then hellfire = { t0 = now() } end
    elseif ev == "UNIT_SPELLCAST_CHANNEL_STOP" then
        local h = hellfire
        hellfire = nil
        if h and TS.run then
            h.t1 = now()
            later(2.2, function()
                if lastDeath >= h.t0 and lastDeath <= h.t1 + 2 then bump(TS.me, "hfDied") else bump(TS.me, "hfAlive") end
            end)
        end
    end
end)
TS:RegisterEvent("PLAYER_DEAD", function() lastDeath = now() end)
TS:RegisterEvent("PLAYER_REGEN_DISABLED", function(self)
    if not self.run then return end
    pullStart()
    self:UptimeFightStart()
end)
TS:RegisterEvent("PLAYER_REGEN_ENABLED", function(self)
    self:UptimeFightEnd()
    pullEnd()
end)
TS:RegisterEvent("UNIT_AURA", function(self, unit)
    if not self.run or type(unit) ~= "string" or issecret(unit) then return end
    if unit == "player" then sampleAll(true) end
    if unit == "player" or unit:find("^party%d$") then watchUnit(unit) end
end)
TS:On("RUN_STARTED", function(self)
    wearing, pending, pull, fight, hellfire = {}, {}, nil, nil, nil
    lookupDots()
    local k = kOf(self.me)
    if k then
        for _, slot in ipairs({ 16, 17 }) do
            local link = GetInventoryItemLink and GetInventoryItemLink("player", slot)
            if type(link) == "string" and not issecret(link) and link:find("Gore Drinker", 1, true) then k.gore = true end
        end
    end
end)
-- every second during a run: party and target auras, the pet (for Demonic Sacrifice), a wipe in progress
local function tick()
    if not TS.run then return end
    if fight then sampleAll() end
    for _, u in ipairs(PARTY) do watchUnit(u) end
    if pull and not pull.wipe and allDead() then pull.wipe = true end
    if UnitExists and UnitExists("pet") and UnitCreatureFamily then
        local f = UnitCreatureFamily("pet")
        if f and not issecret(f) then petFamily = f end
    end
    local k = TS.run.members[TS.me] and kOf(TS.me)
    if k and not k.gore and findAura("player", "HELPFUL", function(a) return a.name:find("Gore Drinker", 1, true) ~= nil end) then k.gore = true end
end
if C_Timer and C_Timer.NewTicker then C_Timer.NewTicker(1, function() TS.Safe("classcards", tick) end) end
TS.ClassCardTick = tick

------------------------------------------------------------------------
-- 2. Meter totals for the run, by spell, summed over every fight read (ranks share a name)
------------------------------------------------------------------------
local function meterSums(run, name)
    -- (0.45.17) after the run the fights are let go: the per-spell sums kept from them (ApplyMeter)
    if not run.meter then
        local sp = run.members[name] and run.members[name].stats and run.members[name].stats.sp
        if type(sp) ~= "table" then return nil end
        return sp.d or {}, sp.h or {}, sp.dp or {}, sp.du or {}
    end
    local dmg, heal, pullMax, used = {}, {}, {}, {}
    for _, f in pairs(run.meter or {}) do
        local fm = f.members and f.members[name]
        if fm then
            for sn, v in pairs(fm.dmgBy or {}) do
                if type(v) == "number" then
                    dmg[sn] = (dmg[sn] or 0) + v
                    if v > (pullMax[sn] or 0) then pullMax[sn] = v end
                    if v > 0 then used[sn] = (used[sn] or 0) + 1 end
                end
            end
            for sn, v in pairs(fm.healBy or {}) do if type(v) == "number" then heal[sn] = (heal[sn] or 0) + v end end
        end
    end
    return dmg, heal, pullMax, used
end
local function sumOf(by, list, except)
    local s = 0
    for sn, v in pairs(by) do if anyName(sn, list) and not (except and anyName(sn, { except })) then s = s + v end end
    return s
end
-- (0.45.17) the card families read from the meter's fights were dark on live runs (the fights were let go before
-- the cards were given). Brought back, they're held to Rare below level 40 (or with no known level), so a low
-- level run can't open them at the top of a ladder scaled down by level.
TS.CLASS_LOW_CAP, TS.CLASS_LOW_LEVEL = 3, 40
local function meterFamily(d)
    return d.dmg or d.both or d.fn == "shock" or d.fn == "pullmax" or d.fn == "inferno"
end
TS.ClassMeterFamily = meterFamily
local function rarity(v, steps)
    local q = 0
    for i = 1, 5 do if steps[i] and v >= steps[i] then q = i end end
    return q
end

-- Adds the class cards earned in a run (add(cardId, who, stat) from ComputeAwards). Rarity is set here, flat at every level.
function TS:ClassCardAwards(run, add, meter)
    -- (0.44.23) House Special: one shared card for the group's warlocks, by group size
    TS:HouseSpecialAward(run, add, meter)
    local names = {}
    for name in pairs(run.members or {}) do names[#names + 1] = name end
    table.sort(names)
    for _, name in ipairs(names) do
        local m = run.members[name]
        local class = m.class
        local st = m.stats or {}
        local k = st.k or {}
        local dmg, heal, pullMax, used
        if meter then dmg, heal, pullMax, used = meterSums(run, name) end
        local dmgAll = 0
        for _, x in pairs(dmg or {}) do dmgAll = dmgAll + x end
        local lvl = tonumber(m.level)
        local except = {}
        for _, d in ipairs(D) do
            if classOK(d, class) and not d.group then
                local v, steps, label, extra, quoteTxt = nil, TS.ClassStepsFor(d, run, tonumber(m.level)), d.unit, nil, nil
                if d.dmg then
                    if dmg then
                        v = sumOf(dmg, d.dmg, except[d.id])
                        -- a spell card: the spell has to carry its share, over enough fights
                        if d.share and v > 0 then
                            local n = 0
                            for sn, x in pairs(used or {}) do if anyName(sn, d.dmg) and x > n then n = x end end
                            if dmgAll <= 0 or v / dmgAll < d.share or n < (d.minFights or 1) then v = nil
                            else
                                extra = math.floor(v / dmgAll * 100 + 0.5) .. "% of their damage"
                            end
                        end
                    end
                elseif d.heal then
                    if heal then v = sumOf(heal, d.heal) end
                    -- (0.44.19) the fights read can miss a self-heal the whole-session count has (Frenzied
                    -- Regeneration read 0 here while the session had 53.3k): take the larger
                    local whole = meter and (st.healSpells or st.healBy)
                    if type(whole) == "table" then
                        local w = sumOf(whole, d.heal)
                        if w > (v or 0) then v = w end
                    end
                elseif d.both then if dmg then v = sumOf(dmg, d.both) + sumOf(heal, d.both) end
                elseif d.given then if meter then v = st.given and st.given[d.given] or 0 end
                elseif d.cast then v = k.casts and k.casts[d.id] or 0
                elseif d.stat then v = k[d.stat] or 0
                elseif d.up then
                    local r = k.up and k.up[d.id]
                    if r and r.t >= TS.UPTIME_MIN_TOTAL then v = math.floor(r.c / r.t * 100) end
                elseif d.fn == "shock" and dmg then
                    local sd, sh = sumOf(dmg, { "Holy Shock" }), sumOf(heal, { "Holy Shock" })
                    v = sd + sh
                    if v > 0 then
                        local share = sd / v * 100
                        quoteTxt = (share >= 45 and share <= 55) and "Treatment varied by patient."
                            or (share > 55 and "Diagnosis delivered." or "The doctor makes house calls.")
                        extra = comma(sd) .. " damage · " .. comma(sh) .. " healing"
                    end
                elseif d.fn == "fear" then
                    local key = d.fear
                    local best, casts = k[key .. "Best"] or 0, k[key .. "Casts"] or 0
                    if k[key .. "Seen"] and best >= d.steps[1] then
                        v, label = best, "enemies feared by one " .. d.spell .. ", nobody died"
                    else
                        v, steps, label = casts, d.castSteps, d.spell .. (casts == 1 and " cast" or " casts") .. " in pulls nobody died"
                        extra = "Counted by casts: the feared enemies weren't seen"
                    end
                elseif d.fn == "oops" then
                    local key = d.fear
                    local wiped, died = k[key .. "Wiped"] or 0, k[key .. "Died"] or 0
                    -- the wipe line replaces the death line
                    if d.oops == "wiped" and wiped > 0 then v, label = wiped, (wiped == 1 and "wipe" or "wipes") .. " after the fear"
                    elseif d.oops == "died" and wiped == 0 and died > 0 then v, label = died, (died == 1 and "pull" or "pulls") .. " with a death after the fear" end
                elseif d.fn == "earthbound" then
                    local n = k.earthbound or 0
                    if n > 0 then v, label = n, "enemies immobilized by Earthbound"
                    else
                        v, steps = k.casts and k.casts.k_firmfooting_totem or 0, d.castSteps
                        if v == 0 then v = (st.totemBy and st.totemBy["Earthbind Totem"]) or 0 end
                        label = "Earthbind Totems"
                        extra = "Counted by totems: no immobilized enemies were seen"
                    end
                elseif d.fn == "howl" then
                    local n = k.howlSlowed or 0
                    if n > 0 then v, label = n, "enemies slowed by Piercing Howl"
                    else
                        v, steps, label = k.casts and k.casts.k_waitup_cast or 0, d.castSteps, "Piercing Howls"
                        extra = "Counted by casts: the slowed enemies weren't seen"
                    end
                elseif d.fn == "inferno" then
                    local inf = dmg and sumOf(dmg, { "Inferno", "Immolation" }) or 0
                    if inf > 0 then v, label = inf, "damage from Inferno and its Infernal"
                    else
                        v, steps, label = k.casts and k.casts.k_delivery_cast or 0, d.castSteps, "Infernos"
                        extra = "Counted by casts: no Inferno damage was in the meter"
                    end
                elseif d.fn == "pullmax" and pullMax then
                    v = sumOf(pullMax, d.pull)
                elseif d.fn == "shieldslam" then
                    if meter and (st.purged or 0) > 0 then v, label = st.purged, (st.purged == 1 and "enemy buff" or "enemy buffs") .. " removed with Shield Slam" end
                elseif d.fn == "sacrifice" then
                    if k.sacrifice or (k.casts and (k.casts.k_staffreduction_cast or 0) > 0) then
                        v = 1
                        local fam = k.sacrifice or "?"
                        local Q = { Imp = "He had a lot to say.", Voidwalker = "We'll miss the extra security.",
                            Felhunter = "Who wants the leash?", Succubus = "Apparently the safe word was 'sacrifice.'" }
                        quoteTxt = Q[fam]
                        label = Q[fam] and ("the " .. fam .. " was let go") or "a demon was let go"
                    end
                end
                if steps == d.castSteps and steps and TS.ClassRunIsRaid(run) then steps = d.raidCastSteps end
                if v and v > 0 then
                    local q
                    if d.fixed then q = d.quality or 1 else q = rarity(v, steps) end
                    local cap
                    if q > 0 and not d.fixed and meterFamily(d) and not (lvl and lvl >= TS.CLASS_LOW_LEVEL) then
                        cap = TS.CLASS_LOW_CAP
                        if q > cap then q = cap end
                    end
                    if q > 0 and d.supersedes then for id, sn in pairs(d.supersedes) do except[id] = sn end end
                    if q > 0 then
                        local text = (d.fixed and d.fn and label) or (d.up and (v .. "% " .. label)) or (comma(v) .. " " .. label)
                        if d.fixed and d.cast then text = d.unit end
                        if d.id == "k_onloan" and k.onloanTo then
                            local n = 0
                            for _ in pairs(k.onloanTo) do n = n + 1 end
                            extra = n .. (n == 1 and " different teammate" or " different teammates")
                        end
                        if d.hawkNote and dmg then
                            local hd = 0
                            for sn, x in pairs(dmg) do if sn:find("Hawk", 1, true) and not sn:find("Aspect", 1, true) then hd = hd + x end end
                            if hd > 0 then extra = comma(hd) .. " hawk damage" end
                        end
                        if d.goreNote and k.gore then extra = "With Gore Drinker" end
                        if extra then text = text .. " · " .. extra end
                        local c = add(d.id, name, text)
                        if c then
                            c.v, c.q, c.fixedQ = v, q, true
                            if cap then c.qc = cap end
                            if except[d.id] then c.ex = except[d.id] end
                            if not d.fixed then c.tv = table.concat(steps, "/") .. " class" .. (TS.ClassRunIsRaid(run) and " raid" or "") end
                            if quoteTxt then c.qt = quoteTxt end
                        end
                    end
                end
            end
        end
    end
end

-- (0.44.23) House Special by group size: which variant a run gets. Not a raid (a dungeon, even with a swap that
-- listed 6+ people): 5-man. A raid: everyone listed in the group during it, <=5 5-man, <=10 10-man, <=20 20-man,
-- else 40-man. Old runs saved without an instance type count as a raid when more than 5 were listed.
local HS_BY_SIZE = { [5] = "k_housespecial", [10] = "k_housespecial10", [20] = "k_housespecial20", [40] = "k_housespecial40" }
TS.HOUSE_SPECIAL_IDS = { k_housespecial = true, k_housespecial10 = true, k_housespecial20 = true, k_housespecial40 = true }
function TS.HouseSpecialSize(run)
    local n = 0
    for _ in pairs(run and run.members or {}) do n = n + 1 end
    local raid = run and (run.itype == "raid" or (run.itype == nil and n > 5))
    if not raid or n <= 5 then return 5, n end
    if n <= 10 then return 10, n end
    if n <= 20 then return 20, n end
    return 40, n
end
-- the run's one House Special: def, the group's Healthstone healing, its rarity, the warlocks (sorted), the size.
-- fallback: the amount an old card recorded, for runs saved without the group total.
function TS.HouseSpecialFor(run, fallback)
    local locks = {}
    for name, m in pairs(run and run.members or {}) do if m.class == "WARLOCK" then locks[#locks + 1] = name end end
    if #locks == 0 then return nil end
    table.sort(locks)
    local v = (run.unnamedGiven and run.unnamedGiven.hstone) or fallback or 0
    v = math.floor(v)
    if v <= 0 then return nil end
    local size = TS.HouseSpecialSize(run)
    local d = BY_ID[HS_BY_SIZE[size]]
    local q = rarity(v, TS.ClassStepsFor(d, run))
    if q <= 0 then return nil end
    return d, v, q, locks, size
end
function TS.HouseSpecialBy(locks)
    local names = {}
    for i = 1, math.min(5, #locks) do names[i] = TS.first(locks[i]) end
    local more = #locks > 5 and (" and " .. (#locks - 5) .. " more") or ""
    if #locks == 1 then return "Earned by the group with " .. names[1] end
    return "Shared by the warlocks: " .. table.concat(names, ", ") .. more
end
function TS:HouseSpecialAward(run, add, meter)
    if not meter then return end
    local d, v, q, locks = TS.HouseSpecialFor(run)
    if not d then return end
    local c = add(d.id, "group", comma(v) .. " Healthstone healing · group total")
    if c then
        c.v, c.q, c.fixedQ = v, q, true
        c.tv = table.concat(TS.ClassStepsFor(d, run), "/") .. " class" .. (TS.ClassRunIsRaid(run) and " raid" or "")
        c.by, c.with = TS.HouseSpecialBy(locks), locks
    end
end

-- (0.44.23) past runs: House Special went to each warlock alone (before 0.44.22: every warlock; 0.44.22: one at
-- most). Once: take out every per-warlock House Special and award the run's one shared card at its group size,
-- from the group total the run saved (or the old card's amount). The same in each player's collection. A backup is
-- kept; /ts housespecial undo puts the old cards back. The 0.44.22 cleanup no longer runs; its backup stays undoable.
TS.HS_FIX_ID = "0.44.22-hs"
TS.HS_REWORK_ID = "0.44.23-hs"
function TS:HouseSpecialRework()
    local db = self.db
    if not db or db.hsRework then return 0, 0 end
    local fix = { id = TS.HS_REWORK_ID, at = TS.now and TS.now() or 0, runs = {}, copies = {}, added = {} }
    local ids = {}
    for id in pairs(db.runs or {}) do ids[#ids + 1] = id end
    table.sort(ids, function(a, b) return tostring(a) < tostring(b) end)
    local gone, made = {}, 0
    for _, id in ipairs(ids) do
        local run = db.runs[id]
        local oldV, place = nil, nil
        for _, ln in ipairs({ "cards", "recorded" }) do
            local list = run[ln]
            for i = #(list or {}), 1, -1 do
                local c = list[i]
                if TS.HOUSE_SPECIAL_IDS[c.c] and c.who ~= "group" then
                    fix.runs[#fix.runs + 1] = { run = id, list = ln, idx = i, card = c }
                    table.remove(list, i)
                    run.removed = run.removed or {}
                    run.removed[c.c .. "|" .. tostring(c.who)] = TS.HS_REWORK_ID
                    if tonumber(c.v) and tonumber(c.v) > (oldV or 0) then oldV = tonumber(c.v) end
                    place = { ln, i }
                    gone[id] = true
                end
            end
        end
        local had = false
        for _, ln in ipairs({ "cards", "recorded" }) do
            for _, c in ipairs(run[ln] or {}) do if TS.HOUSE_SPECIAL_IDS[c.c] and c.who == "group" then had = true end end
        end
        -- re-award only where a House Special was given before (by this version or 0.44.22's cleanup backup)
        local before = gone[id]
        for _, e in ipairs(db.hsFix and not db.hsFix.undone and db.hsFix.runs or {}) do
            if e.run == id then
                before = true
                if tonumber(e.card.v) and tonumber(e.card.v) > (oldV or 0) then oldV = tonumber(e.card.v) end
            end
        end
        if before and not had then
            local d, v, q, locks = TS.HouseSpecialFor(run, oldV)
            if d then
                local c = { c = d.id, who = "group", q = q, st = comma(v) .. " Healthstone healing · group total", v = v, fixedQ = true,
                    tv = table.concat(TS.ClassStepsFor(d, run), "/") .. " class", by = TS.HouseSpecialBy(locks), with = locks, r = id }
                local ln = place and place[1] or "recorded"
                run[ln] = run[ln] or {}
                local idx = math.min(place and place[2] or (#run[ln] + 1), #run[ln] + 1)
                table.insert(run[ln], idx, c)
                fix.added[#fix.added + 1] = { run = id, list = ln, card = c }
                made = made + 1
                for _, h in ipairs(locks) do
                    local p = self.Player and self:Player(h, true)
                    if p then
                        p.cards = p.cards or {}
                        local cp = { c = c.c, q = q, r = id, d = run.stop, dn = run.dungeon, st = c.st, sh = true, by = c.by, tv = c.tv, hsRework = true }
                        table.insert(p.cards, cp)
                    end
                end
            end
        end
    end
    for pn, p in pairs(db.players or {}) do
        for i = #(p.cards or {}), 1, -1 do
            local pc = p.cards[i]
            if TS.HOUSE_SPECIAL_IDS[pc.c] and not pc.sh and pc.r and gone[pc.r] then
                fix.copies[#fix.copies + 1] = { p = pn, idx = i, card = pc }
                table.remove(p.cards, i)
            end
        end
    end
    db.hsRework = fix
    return #fix.runs, made
end

local function undoRemoved(db, fix, tag)
    -- back in reverse order of removal, so each lands at its old place
    for i = #fix.runs, 1, -1 do
        local e = fix.runs[i]
        local run = db.runs[e.run]
        if run then
            run[e.list] = run[e.list] or {}
            table.insert(run[e.list], math.min(e.idx, #run[e.list] + 1), e.card)
            if run.removed then
                local key = tostring(e.card.c) .. "|" .. tostring(e.card.who)
                if run.removed[key] == tag then run.removed[key] = nil end
                if not next(run.removed) then run.removed = nil end
            end
        end
    end
    for i = #fix.copies, 1, -1 do
        local e = fix.copies[i]
        local p = db.players[e.p]
        if p then p.cards = p.cards or {}; table.insert(p.cards, math.min(e.idx, #p.cards + 1), e.card) end
    end
    fix.undone = true
    return #fix.runs
end
-- puts back what the 0.44.23 rework took out (and takes out the shared cards it gave), then the 0.44.22 cleanup's
function TS:HouseSpecialUndo()
    local db = self.db
    if not db then return 0 end
    local n = 0
    local rw = db.hsRework
    if rw and not rw.undone then
        for _, e in ipairs(rw.added or {}) do
            local run = db.runs[e.run]
            local list = run and run[e.list] or {}
            for i = #list, 1, -1 do if list[i] == e.card then table.remove(list, i) end end
        end
        for _, p in pairs(db.players or {}) do
            for i = #(p.cards or {}), 1, -1 do if p.cards[i].hsRework then table.remove(p.cards, i) end end
        end
        n = n + undoRemoved(db, rw, TS.HS_REWORK_ID)
    end
    if db.hsFix and not db.hsFix.undone then n = n + undoRemoved(db, db.hsFix, TS.HS_FIX_ID) end
    return n
end
TS:RegisterEvent("PLAYER_LOGIN", function(self)
    local ok, n, made = pcall(self.HouseSpecialRework, self)
    if ok and type(n) == "number" and (n > 0 or (made or 0) > 0) then
        self.Print("House Special is now one shared card per run, by group size: " .. n .. " old card(s) removed, " .. made
            .. " shared card(s) given. /ts housespecial undo puts the old ones back.")
    elseif not ok then TS.CaptureError("housespecial", n) end
end)

-- casts some fn-cards count as their fallback (Piercing Howl, Inferno, Demonic Sacrifice, Earthbind Totem)
local EXTRA_CASTS = { ["Piercing Howl"] = "k_waitup_cast", ["Inferno"] = "k_delivery_cast", ["Demonic Sacrifice"] = "k_staffreduction_cast",
    ["Earthbind Totem"] = "k_firmfooting_totem" }
local baseCastFor = castCardsFor
castCardsFor = function(name)
    local out = baseCastFor(name)
    local x = EXTRA_CASTS[name]
    if x then out = out or {}; out[#out + 1] = x end
    return out
end
