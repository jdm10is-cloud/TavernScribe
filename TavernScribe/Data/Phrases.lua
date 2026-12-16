-- TavernScribe: the phrase banks the stories are built from.
-- [P] = a character's first name, [D] = the dungeon, [Z] = the zone, [B] = a boss, [I] = an item link,
-- [N] = a number, [HE] / [HIS] / [HIM] = pronouns of the character.
local ADDON, TS = ...

local P = {}
TS.PHRASES = P

------------------------------------------------------------------------
-- Openings by in-game time of day
------------------------------------------------------------------------
P.dawn = {
    "As the first light crept across Azeroth, the company gathered for another expedition.",
    "Dawn had barely broken when the company set out.",
}
P.morning = {
    "While most sensible folk were still enjoying breakfast, the company prepared for battle.",
    "The morning held promise, opportunity and several questionable decisions.",
}
P.midday = {
    "Beneath the midday sun, the company sought fortune in places where sunlight rarely reached.",
    "At high noon, with the sun at its fiercest, the company went underground.",
}
P.afternoon = {
    "The afternoon's quiet was interrupted by the familiar sounds of adventurers making trouble.",
    "In the lazy hours of the afternoon, the company decided laziness was overrated.",
}
P.dusk = {
    "As the last light faded, the company ventured into the gathering darkness.",
    "The sun was setting over [Z] when the company set out.",
}
P.evening = {
    "While the taverns filled and the hearths warmed, the company had other plans.",
    "The evening was young, and so, in spirit if not in years, was the company.",
}
P.night = {
    "At an hour reserved for thieves, ghosts and poor judgment, the company assembled.",
    "Even the owls had grown tired of watching them.",
    "The company had either risen remarkably early or failed entirely to go to bed.",
}

P.endDay = {
    "By sunset, the company had earned both its spoils and its supper.",
    "What began beneath the morning sun ended beneath an entirely different sky.",
}
P.endNight = {
    "They emerged to find that morning had arrived without them.",
    "The taverns were closing. Their adventure, apparently, was not.",
    "The stars watched over their return, offering no comment on the evening's events.",
    "The expedition concluded at an hour when even the Spirit Healer might reasonably have expected some rest.",
}

------------------------------------------------------------------------
-- Dungeons: opening, success, and what's said when the same place is farmed again and again
------------------------------------------------------------------------
P.dungeons = {
    ["Ragefire Chasm"] = {
        open = { "Beneath the streets of Orgrimmar, trouble had once again become the responsibility of a few volunteers." },
        win = { "The city above remained blissfully unaware of the service rendered beneath its feet." },
        farm = { "At this point, Thrall might reasonably consider putting the company on the payroll." },
    },
    ["Wailing Caverns"] = {
        open = { "The caverns twisted beneath the Barrens, filled with nightmares, serpents and an unfortunate lack of signposts." },
        win = { "The nightmare was ended. Navigating the way out proved a separate challenge." },
        farm = { "They had memorized every winding passage except the correct one." },
    },
    ["The Deadmines"] = {
        open = { "Beneath the fields of Westfall, the Defias had built a rebellion. The company arrived to dismantle it.",
            "Arr. The Brotherhood's gold was buried deep, and the company had brought shovels." },
        win = { "VanCleef's ambitions sank, though the ship remained inconveniently afloat.",
            "The Brotherhood will rise again. They always do." },
        farm = { "The Defias were beginning to question the financial viability of rebuilding their operation." },
    },
    ["Shadowfang Keep"] = {
        open = { "Above the forests of Silverpine, the old keep watched silently as another company approached its gates." },
        win = { "Arugal's ambitions were laid to rest. His architectural choices remained questionable." },
        farm = { "Even the worgen had begun recognizing the company by scent." },
    },
    ["Scarlet Monastery"] = {
        open = { "Within the monastery, faith had become fanaticism. Outside its gates, the company prepared an alternative sermon." },
        win = { "The Crusade received a practical lesson in humility." },
        farm = { "The monastery's congregation was declining at an alarming rate." },
    },
    ["Gnomeregan"] = {
        open = { "Gnomeregan stood as a monument to progress, ambition and insufficient safety regulations." },
        win = { "The expedition was declared a success. Several machines disagreed." },
        farm = { "The company was beginning to qualify as a maintenance crew." },
    },
    ["Zul'Farrak"] = {
        open = { "The sands concealed an ancient city, forgotten treasures and trolls with strong opinions about visitors." },
        win = { "The desert reclaimed its silence, along with several hundred of its inhabitants." },
        farm = { "The Sandfury were considering relocating to a less popular archaeological site." },
    },
    ["Blackrock Depths"] = {
        open = { "Deep beneath the mountain lay an empire of iron and flame. Somewhere within it lay the company's objective. Nobody was entirely certain where." },
        win = { "The company emerged from the mountain older, wiser and considerably less wealthy." },
        farm = { "The expedition was beginning to resemble a permanent mining contract." },
    },
    ["Scholomance"] = {
        open = { "The academy offered an education in death. Enrollment was involuntary." },
        win = { "Class was dismissed with considerably fewer students than it began." },
        farm = { "Several members of the company were now eligible for academic tenure." },
    },
    ["Stratholme"] = {
        open = { "The fires of Stratholme had burned for years. Beneath their glow, another company sought to reclaim what remained." },
        win = { "For a brief moment, the streets belonged to the living once more." },
        farm = { "The city's inhabitants had stopped asking who was at the gate." },
    },
    ["Dire Maul"] = {
        open = { "The remnants of an ancient civilization stood beneath the forests of Feralas, guarded by creatures with little appreciation for history." },
        win = { "Another chapter of forgotten history was uncovered, looted and occasionally disenchanted." },
        farm = { "The ogres were becoming surprisingly familiar with the concept of regime change." },
    },
}
P.genericOpen = {
    "The company gathered at the gates of [D], weapons ready and expectations modest.",
    "[D] had swallowed many adventurers before. The company intended to be indigestible.",
    "Few tales begin with good decisions. This one began at the entrance to [D].",
}
P.genericWin = {
    "When it was over, [D] was a good deal quieter.",
    "The company walked out of [D] richer, wiser, and only slightly singed.",
    "And so [D] was conquered, for now.",
}
P.genericFarm = {
    "This was the [N] time the company had visited [D] that day. The dungeon was starting to take it personally.",
    "I note, with some concern, that this was visit number [N] to [D] today.",
    "By now the company could have cleared [D] blindfolded. On visit [N], someone tried.",
}
-- The last boss of each dungeon (part of a name is enough). Kill none of these and the tale
-- knows the company left before the end.
P.finalBoss = {
    ["Ragefire Chasm"] = { "Taragaman" }, ["Wailing Caverns"] = { "Mutanus" }, ["The Deadmines"] = { "VanCleef" },
    ["Shadowfang Keep"] = { "Arugal" }, ["Blackfathom Deeps"] = { "Aku'mai" }, ["Gnomeregan"] = { "Thermaplugg" },
    ["Razorfen Kraul"] = { "Charlga" }, ["Razorfen Downs"] = { "Amnennar" }, ["Uldaman"] = { "Archaedas" },
    ["Scarlet Monastery"] = { "Thalnos", "Doan", "Herod", "Whitemane" }, ["Zul'Farrak"] = { "Ukorz" },
    ["Maraudon"] = { "Theradras" }, ["The Temple of Atal'Hakkar"] = { "Eranikus" }, ["Sunken Temple"] = { "Eranikus" },
    ["Blackrock Depths"] = { "Thaurissan" }, ["Lower Blackrock Spire"] = { "Wyrmthalak" },
    ["Upper Blackrock Spire"] = { "Drakkisath" }, ["Blackrock Spire"] = { "Wyrmthalak", "Drakkisath" },
    ["Dire Maul"] = { "Gordok", "Tortheldrin", "Alzzin" }, ["Scholomance"] = { "Gandling" },
    ["Stratholme"] = { "Rivendare", "Balnazzar" },
    -- (0.44.25) raids: the last boss on Warcraft Logs' list
    ["Hyjal Summit"] = { "The Wild King" }, ["Barrow Deeps"] = { "Umbrinoth" }, ["Onyxia's Lair"] = { "Onyxia" },
}
-- Left partway: some bosses fell, the last one didn't
P.partial = {
    "The company turned back before [D] gave up its final secret. Its master would keep, for another day.",
    "Not every road reaches its end. This one stopped short, and the deepest halls of [D] stayed quiet.",
    "With the night growing long and the pulls growing longer, the company called it there. [D]'s true master never learned how close they came.",
    "They left with the job half done and the stories fully intact.",
}
P.partialTitles = { "Halfway Through [D]", "The Road Not Finished", "An Early Return from [D]", "[D], Part One" }
P.unfinished = {
    "The tale of [D] ends here, unfinished. Perhaps another day.",
    "The company left [D] with nothing to show but the walk back.",
    "Not every expedition ends in glory. Some simply end.",
}

------------------------------------------------------------------------
-- Zones (the world outside the dungeon)
------------------------------------------------------------------------
P.zones = {
    ["Durotar"] = "The red earth of Durotar has little sympathy for weakness.",
    ["Mulgore"] = "The winds swept gently across Mulgore, carrying the promise of a peaceful day. The company had other intentions.",
    ["Tirisfal Glades"] = "The dead stirred beneath Tirisfal. Given the local population, this was hardly newsworthy.",
    ["The Barrens"] = "The Barrens stretched endlessly before them, interrupted only by wandering beasts and deeply philosophical conversations about Chuck Norris.",
    ["Ashenvale"] = "Ancient trees whispered beneath the canopy of Ashenvale. Whatever wisdom they offered was drowned out by the warrior.",
    ["Stranglethorn Vale"] = "In Stranglethorn, everything has teeth, claws or an unreasonable interest in your belongings.",
    ["Eastern Plaguelands"] = "Once a land of proud kingdoms, the Plaguelands offered little welcome to the living.",
    ["Winterspring"] = "The snow fell silently across Winterspring. The company would shortly disturb that silence.",
    ["Searing Gorge"] = "Beneath the shadow of Blackrock Mountain, the air tasted of ash and the promise of expensive repairs.",
    ["Duskwood"] = "Night never truly leaves Duskwood. Neither, apparently, do its problems.",
    ["Elwynn Forest"] = "A peaceful kingdom, provided one avoided its roads, mines and occasionally its livestock.",
    ["Westfall"] = "The harvest had failed, the kingdom had forgotten its people, and the Defias had found employment.",
    ["Dun Morogh"] = "The mountains were cold, the dwarves were warm, and the ale was somewhere in between.",
    ["Tanaris"] = "The sands of Tanaris swallowed footprints, secrets and the occasional poorly prepared adventurer.",
    ["Un'Goro Crater"] = "The wildlife was ancient, enormous and entirely unimpressed by the company's equipment.",
    ["Silithus"] = "Something beneath the sands was waiting. Something with far too many legs.",
    ["Felwood"] = "Even the trees seemed to have made questionable bargains.",
    ["Feralas"] = "The ruins remembered an empire long forgotten by those who walked among them.",
    ["Western Plaguelands"] = "The bells of Lordaeron had long fallen silent, but its troubles remained remarkably vocal.",
    ["Azshara"] = "The shattered coast held ancient secrets, most of which preferred to remain undisturbed.",
    ["Thousand Needles"] = "The stone towers stood like silent witnesses to another expedition of questionable necessity.",
    ["Desolace"] = "Even the landscape appeared to have given up.",
}

------------------------------------------------------------------------
-- Who's who: races, classes, specs
------------------------------------------------------------------------
-- keyed by the race file name UnitRace returns
P.races = {
    Human = { adj = "human", desc = { "a son of Stormwind", "a knight of the old kingdom" },
        line = "Another victory to be exaggerated in the taverns of Stormwind." },
    Dwarf = { adj = "dwarven", desc = { "a stout son of Khaz Modan", "with a beard full of battle" },
        line = "The battle was satisfactory. The availability of ale was not." },
    NightElf = { adj = "night elf", desc = { "a moonlit child of Teldrassil", "silent as the night" },
        line = "In all their centuries, the kaldorei had witnessed few decisions quite so questionable." },
    Gnome = { adj = "gnomish", desc = { "small in stature, mighty in spirit" },
        line = "The results were promising. The casualties were statistically inconvenient." },
    Orc = { adj = "orcish", desc = { "a proud son of the Horde", "with the fury of [HIS] ancestors" },
        line = "A worthy battle, though regrettably short." },
    Troll = { adj = "troll", desc = { "of the Darkspear", "with the loa at [HIS] back" },
        line = "The Loa were either pleased or thoroughly entertained." },
    Tauren = { adj = "tauren", desc = { "a towering child of Mulgore", "steady as the earth" },
        line = "The Earth Mother watched over the company. She had much to watch." },
    Scourge = { adj = "Forsaken", desc = { "a Forsaken soul", "no stranger to the grave" },
        line = "Death was hardly unfamiliar territory for [P]." },
}
P.daughter = { Human = "a daughter of Stormwind", Dwarf = "a stout daughter of Khaz Modan", Orc = "a proud daughter of the Horde",
    Tauren = "a towering daughter of Mulgore" }

P.classNames = { WARRIOR = "warrior", PALADIN = "paladin", HUNTER = "hunter", ROGUE = "rogue", PRIEST = "priest",
    SHAMAN = "shaman", MAGE = "mage", WARLOCK = "warlock", DRUID = "druid" }

-- talent tree order per class (the game's own tab order)
P.specOrder = {
    WARRIOR = { "Arms", "Fury", "Protection" }, PALADIN = { "Holy", "Protection", "Retribution" },
    HUNTER = { "Beast Mastery", "Marksmanship", "Survival" }, ROGUE = { "Assassination", "Combat", "Subtlety" },
    PRIEST = { "Discipline", "Holy", "Shadow" }, SHAMAN = { "Elemental", "Enhancement", "Restoration" },
    MAGE = { "Arcane", "Fire", "Frost" }, WARLOCK = { "Affliction", "Demonology", "Destruction" },
    DRUID = { "Balance", "Feral", "Restoration" },
}

P.classLines = {
    WARRIOR = {
        "Where others saw danger, [P] saw an opportunity to charge.",
        "The shield held. The patience of the healer did not.",
        "Diplomacy was attempted briefly, with an axe.",
        "Rage was plentiful. Foresight was not.",
        "When the dust settled, [P] was still standing. So was very little else.",
        "The enemy struck with everything it had. [P] took this personally.",
    },
    SHAMAN = {
        "The elements answered [P]'s call. Subtlety was not among them.",
        "The ancestors offered guidance. Whether it was followed remains unclear.",
        "Thunder rolled through the halls, despite the conspicuous absence of a sky.",
        "The earth itself seemed reluctant to let [P] fall.",
        "Four totems, one plan, and absolutely no intention of explaining either.",
        "The wind carried whispers of caution. The shaman preferred lightning.",
    },
    MAGE = {
        "[P] demonstrated why entire schools of magic require supervision.",
        "The temperature dropped considerably. So did the local population.",
        "The company enjoyed complimentary refreshments before committing further atrocities.",
        "One sheep became two problems when the warrior arrived.",
        "An impressive display of arcane mastery, followed by several minutes of drinking.",
        "The laws of nature were treated as loose recommendations.",
    },
    PRIEST = {
        "The Light was merciful. [P] was considerably less so.",
        "Several miracles were performed, none of which improved the warrior's judgment.",
        "[P] kept the company alive through faith, discipline and increasingly audible sighs.",
        "The dead were raised, the wounded restored, and the foolish forgiven. Temporarily.",
        "The shadows whispered. For once, someone listened.",
    },
    ROGUE = {
        "Nobody saw [P] enter the room. Several enemies never saw anything again.",
        "The enemy's final words were interrupted by a boot.",
        "The rogue's contribution was difficult to observe but impossible to deny.",
        "[P] disappeared at precisely the moment responsibility arrived.",
        "Several pockets were considerably lighter by the expedition's conclusion.",
    },
    HUNTER = {
        "[P] brought a loyal companion. The companion brought several additional enemies.",
        "The prey never stood a chance. The surrounding wildlife fared little better.",
        "The trap was expertly placed. The warrior expertly ignored it.",
        "The beast received praise, treats and arguably more recognition than its master.",
        "The hunter maintained a safe distance from both danger and accountability.",
    },
    WARLOCK = {
        "The expedition was financed through several questionable spiritual transactions.",
        "[P] assured the company that everything was perfectly under control. The demon disagreed.",
        "The enemy surrendered its life. Its soul was apparently included.",
        "The company benefited greatly from magic it preferred not to understand.",
        "Somewhere in the Twisting Nether, an accountant was having a very productive evening.",
    },
    DRUID = {
        "Nature demanded balance. [P] achieved it through overwhelming violence.",
        "The bear endured what no sensible creature would willingly approach.",
        "The company was reminded that trees are remarkably difficult to kill.",
        "Several enemies became intimately acquainted with the local root system.",
        "Whether fur, claw or leaf, [P] arrived suitably dressed for the occasion.",
    },
    PALADIN = {
        "Justice was delivered in generous, hammer-shaped portions.",
        "The Light protected [P] from everything except questionable decisions.",
        "The righteous stood firm. The unrighteous were considerably less fortunate.",
        "Divine intervention was requested with unusual frequency.",
        "The company received blessings, protection and an unsolicited sermon.",
    },
}

-- spec: desc (used when introducing someone) and lines (used in the tale)
P.specs = {
    WARRIOR = {
        Arms = { desc = "master of the blade", lines = {
            "[P]'s greataxe rose and fell with the patience of a woodsman and the mercy of none.",
            "Mortal Strike landed, and the enemy's healers suddenly found their work much harder.",
            "There was no flourish to [P]'s style. There was only the next swing, and the next body.",
            "A well-timed Overpower taught the enemy that dodging only makes things worse." } },
        Fury = { desc = "a storm of steel", lines = {
            "Two weapons, one temper, and no plan beyond the nearest enemy.",
            "[P] Whirlwinded through the pack like a dust devil through the Barrens.",
            "The enrage came first. The reasons came later, if at all.",
            "Rage built, rage spent, rage built again. The healer's mana was not so renewable." } },
        Protection = { desc = "an unbreakable wall", lines = {
            "Every blade in the room found [P]'s shield, and every blade was turned aside.",
            "[P] taunted the beast and dared it to try again. It did. It regretted it.",
            "Behind the shield, the company found shelter. In front of it, the enemy found only frustration.",
            "Sunder Armor, Sunder Armor, Sunder Armor. A warrior's prayer, in five verses." } },
    },
    PALADIN = {
        Holy = { desc = "a beacon of healing", lines = {
            "The Light poured through [P] like sunrise through a cathedral window.",
            "Holy Light landed just as hope was running out. It usually did.",
            "[P] kept the company standing, armored in plate and unshakable faith.",
            "Even the enemy seemed to pause when the Light shone that bright." } },
        Protection = { desc = "a holy bulwark", lines = {
            "Consecration burned beneath [P]'s feet, and the enemy came anyway. Their mistake.",
            "Blessed by the Light and backed by a very large shield, [P] held the line.",
            "Righteous Fury drew every foe to [P], which was precisely the idea.",
            "The Light protects. The shield helps." } },
        Retribution = { desc = "the Light's vengeance", lines = {
            "Seal of Command, a two-handed hammer, and a righteous grudge.",
            "[P] judged the enemy and found it wanting. The sentence was carried out immediately.",
            "The Light, it turns out, hits very hard when it's angry.",
            "Vengeance stacked, and so did the bodies." } },
    },
    HUNTER = {
        ["Beast Mastery"] = { desc = "bonded to the wild", lines = {
            "[P] and the beast moved as one. The beast, if asked, would claim it was leading.",
            "Bestial Wrath was unleashed, and the room learned what fear looks like with fur.",
            "The pet took the glory, the damage and most of the credit. [P] took the loot.",
            "A loyal companion fought at [P]'s side, and a trail of very surprised enemies lay behind it." } },
        Marksmanship = { desc = "whose arrows never missed", lines = {
            "Aimed Shot loosed, and somewhere across the room, something fell over.",
            "[P] kept a careful distance and a very steady aim.",
            "Trueshot Aura steadied every hand in the company. The enemy found this unfair.",
            "From the back of the room, [P] decided who would fall next." } },
        Survival = { desc = "a master of traps and tricks", lines = {
            "The trap was set before the enemy knew there was a floor.",
            "[P] fought close, fought dirty, and walked away.",
            "Deterrence, Disengage, Feign Death: [P] had a way out of everything.",
            "The wilds teach one lesson above all others: survive. [P] listened." } },
    },
    ROGUE = {
        Assassination = { desc = "poison in the shadows", lines = {
            "The blades were coated, the target was chosen, and the outcome was never in doubt.",
            "Every strike carried a little something extra. The enemy did not appreciate the gift.",
            "Cold Blood, then a single Eviscerate. Some fights are decided in a heartbeat.",
            "[P] believed in fair fights, provided the poison was fair too." } },
        Combat = { desc = "a whirlwind of daggers", lines = {
            "Blade Flurry turned one rogue into an inconvenience for everyone in reach.",
            "Adrenaline Rush, and suddenly [P] was everywhere at once.",
            "No shadows, no tricks. Just very fast stabbing.",
            "Sinister Strike, Sinister Strike, Sinister Strike. Simple. Effective. Relentless." } },
        Subtlety = { desc = "who struck unseen from the dark", lines = {
            "Nobody saw [P] arrive. Several enemies never saw anything again.",
            "Premeditation, Ambush, and a quiet end to a very short fight.",
            "[P] was there, then wasn't, then was standing behind you.",
            "The shadows had a favorite, and it was [P]." } },
    },
    PRIEST = {
        Discipline = { desc = "whose shields turned death aside", lines = {
            "Power Word: Shield shimmered into place a heartbeat before the blow landed.",
            "[P] did not wait for wounds. [P] prevented them.",
            "Inner Focus, a deep breath, and the company was whole again.",
            "Faith, in [P]'s hands, came in the shape of a bubble." } },
        Holy = { desc = "a vessel of the Light", lines = {
            "Prayer of Healing swept over the company like a warm summer wind.",
            "The Light answered [P]'s every call, and [P] called often.",
            "Even death paused for a moment, waiting to see if [P] would allow it.",
            "The wounded rose, the weary steadied, and the warrior charged again. Sigh." } },
        Shadow = { desc = "who wielded the darkness itself", lines = {
            "The shadows whispered, and [P] whispered back.",
            "Mind Flay drained the enemy's will, and much of its life with it.",
            "Shadowform settled over [P] like a cloak of night. The healer's job just got harder.",
            "A shadow priest healed the group that day. They don't talk about it." } },
    },
    SHAMAN = {
        Elemental = { desc = "who called down the storm", lines = {
            "Lightning crackled from [P]'s hands, and the room smelled of rain and burnt enemies.",
            "Chain Lightning leapt from foe to foe, eager to make everyone's acquaintance.",
            "The elements obeyed [P]. Mostly.",
            "Elemental Mastery, one Lightning Bolt, and one less problem." } },
        Enhancement = { desc = "the storm in a warrior's body", lines = {
            "Windfury struck once, twice, three times. The enemy didn't see the fourth coming.",
            "[P] carried a two-handed weapon and the spirits of the wind. Both hit hard.",
            "Stormstrike landed, and thunder followed.",
            "The ancestors watched [P] fight and nodded approvingly. Then winced." } },
        Restoration = { desc = "whose totems held the line", lines = {
            "Chain Heal leapt through the company like water finding its way downhill.",
            "Mana Tide rose, and the company breathed easier.",
            "[P] planted the totems, called the spirits, and refused to let anyone fall.",
            "The ancestors whispered healing, and [P] translated." } },
    },
    MAGE = {
        Arcane = { desc = "who bent raw magic to [HIS] will", lines = {
            "Arcane Power surged, and the laws of nature filed a complaint.",
            "Arcane Missiles streamed across the room like violet hornets.",
            "[P] understood magic the way others understand breathing: constantly, and to excess.",
            "Presence of Mind, a Pyroblast, and a smug expression." } },
        Fire = { desc = "whose flames scorched the halls", lines = {
            "The solution, according to [P], was considerably more fire.",
            "Pyroblast arrived like a small, angry sun.",
            "Ignite spread, and so did the panic.",
            "The room was warmer when [P] left it. The enemy, less so." } },
        Frost = { desc = "who froze foes where they stood", lines = {
            "Frost Nova pinned them in place, and [P] stepped back to admire the view.",
            "Blizzard fell indoors, which should not be possible, yet here we are.",
            "The temperature dropped considerably. So did the local population.",
            "Ice Block, then patience. Frost mages always wait their turn." } },
    },
    WARLOCK = {
        Affliction = { desc = "a curse upon all foes", lines = {
            "Corruption, Curse of Agony, Siphon Life. The enemy was dying before it knew it.",
            "[P] didn't kill quickly. [P] killed thoroughly.",
            "Drain Life restored [P] as the enemy wasted away. A fair trade, by warlock standards.",
            "Every foe carried a little of [P]'s malice. Most carried several." } },
        Demonology = { desc = "who bent demons to [HIS] will", lines = {
            "The demon obeyed. Grudgingly, and with complaints, but it obeyed.",
            "Soul Link bound [P] and the demon together. Neither enjoyed it.",
            "The voidwalker did most of the work. [P] supervised.",
            "Somewhere in the Twisting Nether, a demon updated its list of grievances." } },
        Destruction = { desc = "who rained fire from the Nether", lines = {
            "Shadow Bolt after Shadow Bolt, each one a small, violent opinion.",
            "Conflagrate turned a burning enemy into a former enemy.",
            "Rain of Fire fell on the just and the unjust. Mostly the unjust.",
            "[P] tapped life for mana, then spent it all on destruction. Priorities." } },
    },
    DRUID = {
        Balance = { desc = "who called down the moon's fury", lines = {
            "Starfire fell like the wrath of Elune herself.",
            "Moonfire flickered on every foe, a reminder that the moon is always watching.",
            "Moonkin form was assumed. The dancing was not optional.",
            "Hurricane swept the room, and nature restored its balance the hard way." } },
        Feral = { desc = "in the shape of a great bear", lines = {
            "[P] became a bear, and the enemy became very concerned.",
            "In cat form, [P] stalked, pounced and left nothing but scratches and silence.",
            "Maul, Swipe, Maul. The bear had opinions about the enemy.",
            "Faerie Fire glowed on the target, and the claws followed." } },
        Restoration = { desc = "a keeper of life", lines = {
            "Rejuvenation bloomed on every wounded ally like flowers after rain.",
            "Swiftmend, and the warrior lived to make the same mistake again.",
            "Tranquility washed over the company, and for a moment even the dungeon was calm.",
            "[P] tended the company like a garden. Some of the plants were very reckless." } },
    },
}

P.hybrid = {
    WARRIOR = { "half wall, half whirlwind", "who carried a shield for emergencies and a temper for everything else" },
    PALADIN = { "who healed with one hand and judged with the other, by the grace of the Light", "a holy soldier with a hammer for every occasion" },
    HUNTER = { "part marksman, part beastmaster, entirely dangerous", "whose pet and arrows shared the work, and the credit" },
    ROGUE = { "who stabbed from the shadows and in broad daylight alike", "who kept poisons, flurries and tricks all in the same pocket" },
    PRIEST = { "who wielded both Light and Shadow, as only a priest dares", "a healer with a darker side, and a shield for every occasion" },
    SHAMAN = { "who heeded both the earth's call and the storm's fury, as the Ancestors taught", "equal parts thunder and totem" },
    MAGE = { "who never settled on fire or frost, and used both freely", "a student of every school, master of the explosive arts" },
    WARLOCK = { "who cursed, burned and summoned, often in the same breath", "whose demon and dark magic shared the workload" },
    DRUID = { "who went from bear to cat to tree and back, as Cenarius intended", "at home in any shape the moment demanded" },
}

-- race + class: rarer, more personal lines
P.combos = {
    ["Tauren SHAMAN"] = "The Earth Mother granted patience. The elements granted considerably less.",
    ["Troll SHAMAN"] = "The Loa offered their blessing, though none accepted responsibility for what followed.",
    ["Orc SHAMAN"] = "The spirits called for balance. The orc interpreted this as equal amounts of thunder and bloodshed.",
    ["Scourge PRIEST"] = "The dead administering last rites was an irony not lost on the company.",
    ["Gnome WARRIOR"] = "Courage, it seemed, was not measured in inches.",
    ["Dwarf HUNTER"] = "The beast was loyal, the rifle dependable, and the ale tragically absent.",
    ["Orc WARLOCK"] = "The ancestors had several objections. The demons had none.",
    ["NightElf DRUID"] = "Centuries of ancient wisdom culminated in the decision to become a very angry bear.",
    ["Human PALADIN"] = "The Light had chosen its champion. The champion had chosen a rather large hammer.",
    ["Scourge ROGUE"] = "The shadows concealed what the grave had failed to keep.",
    ["Troll HUNTER"] = "The Loa favored the hunter. The prey would have preferred otherwise.",
    ["Gnome MAGE"] = "The experiment was a success, although the room was no longer available for further experiments.",
}

------------------------------------------------------------------------
-- Levels, carries, dings
------------------------------------------------------------------------
P.young = { "young but brave beyond [HIS] years", "barely past [HIS] first steps" }
P.veteran = { "a seasoned veteran guiding the young", "a legend walking among novices" }
P.carryLead = { "[P] led [N] young adventurers through [D].", "Under [P]'s watchful eye, the young ones braved [D]." }
P.ding = { "Somewhere along the way, [P] grew stronger, and reached level [N].", "And [P], somewhere between one fight and the next, reached level [N]." }

------------------------------------------------------------------------
-- Pugs, painted by the guild's vote
------------------------------------------------------------------------
P.votes = {
    -- the guild's verdict, always told as the guild's: the narrator didn't see it happen. "!c" lines are jokes.
    -- praise
    Bulwark = { "[P], whom the guild called their shield, and meant it as the highest praise", "[P], a bulwark by the guild's own reckoning" },
    Saint = { "[P], a saint in all but name, by the company's reckoning", "[P], whom the guild called a saint" },
    Champion = { "[P], remembered by the guild as a champion of the fighting", "[P], whom the company named a champion" },
    Pillar = { "[P], whom the guild called a pillar: the reason the others stood taller", "[P], who, by the company's account, made everyone around [HIM] stronger" },
    Paragon = { "[P], held up by the guild as an example of what an adventurer ought to be", "[P], a paragon by the guild's own reckoning" },
    Kindred = { "[P], a stranger who, by the guild's account, ended the night as one of their own", "[P], someone the guild would gladly welcome again" },
    Delvemaster = { "[P], whom the guild reckoned knew the place better than most know their own cellars", "[P], a delvemaster, as the company saw it" },
    Tactician = { "[P], whose choices, the guild agreed, were sound ones", "[P], whom the company called a tactician" },
    Trailblazer = { "[P], who, by the guild's account, kept the whole expedition moving", "[P], whom the company called a trailblazer" },
    Oathkeeper = { "[P], whom the guild called an oathkeeper: when [HE] pledged to the road, the road was walked", "[P], whose word, the guild agreed, held firm" },
    -- neutral
    Guardian = { "[P], a [CLASS] the guild counted a reliable guardian", "[P], whose defense, the company agreed, held well enough" },
    Mender = { "[P], a dependable mender, as the guild saw it", "[P], whose healing the company called steady" },
    Striker = { "[P], a reliable striker, by the guild's account", "[P], whom the company counted a solid blade" },
    ["Helping Hand"] = { "[P], who lent a useful hand, by the guild's account", "[P], whom the company called a helping hand" },
    Stalwart = { "[P], a [CLASS] the guild judged steady and sure", "[P], whom the guild called dependable" },
    Hearthmate = { "[P], who, the guild agreed, was warm company at the fire", "[P], the sort the guild would save a seat for by the hearth" },
    Promising = { "[P], in whom the guild saw promise. Time will tell", "[P], whom the company called promising" },
    Maverick = { "[P], a maverick by the guild's account: unconventional, and it worked", "[P], whose ways, the company admitted, were [HIS] own" },
    Steady = { "[P], who kept a fair pace, by the guild's account", "[P], whom the company called steady" },
    ["Called Away"] = { "[P], called away before the end, as the guild records it, and no less honored for it", "[P], who had to leave early, called by obligations beyond these walls" },
    -- warnings: the guild's memory, for next time
    ["Paper Shield"] = { "[P], though the company had hoped for a stronger shield between themselves and the enemy", "!c [P], whose shield, the guild noted, was more paper than plate" },
    Bandager = { "[P], whose healing the company spoke of less kindly than the expedition itself", "!c [P], whom the guild called a bandager, and not as a compliment" },
    ["Dull Blade"] = { "[P], though the guild remembered a blade that could have been sharper", "[P], whose damage, the company felt, fell short" },
    ["Loose Thread"] = { "[P], who, by the guild's reckoning, did not quite hold with the rest", "[P], from whom the company had hoped for a little more" },
    Burden = { "[P], whom the guild remembered as one more burden than they had planned to carry", "[P], who, the company felt, needed carrying" },
    Grumbler = { "[P], whose complaints the guild remembered almost as well as [HIS] name", "!c [P], proof, by the company's account, that the dungeon was not the only source of unpleasant noises" },
    Fledgling = { "[P], still learning the ways of the deep, as the guild saw it", "[P], a fledgling, the guild called [HIM]. Even the great ones start somewhere" },
    Reckless = { "[P], whom the guild found too quick to rush in", "[P], among whose virtues, the company felt, caution was not" },
    Slowfoot = { "[P], always a few paces behind, or so the guild judged", "!c [P], the company's Slowfoot: the dungeon wasn't going anywhere, and neither, it seemed, was [HE]" },
    Oathbreaker = { "[P], who, the guild felt, did not honor [HIS] word to the company", "[P], whom the company remembers for a promise not kept" },
    -- serious: only with every voter agreeing something serious happened
    Ninja = { "[P], whom the guild named the Grasping, for loot they felt belonged in worthier hands" },
    Troll = { "[P], whom the guild named the Wicked, for spoiling the run on purpose" },
    Deserter = { "[P], whom the guild named the Faithless, for leaving when the danger rose", "[P], whose empty place the guild remembered more clearly than the name that once filled it" },
    Venomous = { "[P], whose tongue, the guild agreed, is best forgotten", "[P], whose words, by the company's account, were more poisonous than anything below" },
}
-- the second thing the guild said about someone, tacked onto the first ("..., and a kindred spirit besides")
P.voteTail = {
    Bulwark = "a bulwark", Saint = "a saint", Champion = "a champion", Pillar = "a pillar of the company", Paragon = "a paragon",
    Kindred = "someone they'd gladly have back", Delvemaster = "a delvemaster", Tactician = "a sound tactician", Trailblazer = "a trailblazer",
    Oathkeeper = "a keeper of [HIS] word", Guardian = "a reliable guardian", Mender = "a steady mender", Striker = "a solid striker",
    ["Helping Hand"] = "a helping hand", Stalwart = "dependable", Hearthmate = "good company by the fire", Promising = "promising", Maverick = "a maverick",
    Steady = "steady on the road", ["Called Away"] = "called away early", ["Paper Shield"] = "a thinner shield than hoped",
    Bandager = "short on healing", ["Dull Blade"] = "a blade that could be sharper", ["Loose Thread"] = "a loose thread",
    Burden = "a burden", Grumbler = "a grumbler", Fledgling = "still learning", Reckless = "reckless", Slowfoot = "slow on [HIS] feet",
    Oathbreaker = "careless with [HIS] word", Ninja = "grasping with the loot", Troll = "a spoiler of the run", Deserter = "a deserter",
    Venomous = "venomous of tongue",
}
P.weapon = { WARRIOR = "shield", PALADIN = "hammer", HUNTER = "bow", ROGUE = "blade", PRIEST = "light", SHAMAN = "totems",
    MAGE = "spellfire", WARLOCK = "dark magic", DRUID = "claws" }
P.strangers = { "a stranger", "a wandering adventurer", "an unfamiliar face" }

------------------------------------------------------------------------
-- The run itself
------------------------------------------------------------------------
P.bossKill = {
    "[B] fell.", "[B] was defeated.", "[B] made a final stand, and lost.", "The company made short work of [B].",
    "[B]'s long rule came to an end.",
}
-- joining words, so the fighting reads as one story instead of a list
P.bossLead = { "Deeper in,", "At last,", "Then came the reckoning:", "In time,", "Further down,", "Before long," }
P.bossNext = { "Later,", "After that,", "Not long after,", "Then," }
P.deathLead = { "Not everyone fared so well.", "Victory had its price.", "Along the way,", "It was not without cost." }
P.bossAfterWipes = {
    "[B] held for [N] attempts, but fell on the next.", "It took [N] tries, a corpse run and a stern talk, but [B] fell.",
    "After [N] wipes, the company learned [B]'s tricks, and [B] learned the company's.",
}
P.wipeOnly = {
    "[B] proved too much, this time.", "[B] stood victorious, and the company took the long walk back from the graveyard.",
}
P.loot = {
    "[P] walked away with [I].", "[I] found a new home with [P].", "[P] claimed [I].",
}
P.lootRoll100 = { "[P] rolled a perfect hundred and claimed [I]. Nobody argued." }
P.deathsMany = {
    "[P] fell [N] times. The floor has been thoroughly inspected.",
    "The Spirit Healer saw [P] [N] times that day and started saving [HIM] a seat.",
}
P.deathless = { "Not one of them fell. The Spirit Healer had a quiet day.", "Remarkably, everyone walked out on their own feet.",
    "It was, by the company's usual standards, remarkably uneventful." }
P.bigPull = {
    "Then [P] gathered half the dungeon and burned it down in one go. [N] fell in a single fight.",
    "In one glorious, terrible moment, [N] enemies fell, most of them to [P].",
}
P.chain = { "The company pulled and pulled without stopping to drink. [N] enemies fell before anyone sat down.",
    "No time to drink: [N] kills in one breathless push." }
P.streak = { "For a while, every killing blow belonged to [P]: [N] in a row.", "[P] took [N] kills in a row. The others were mostly spectators." }
P.healer = { "[P] kept them all alive, which was no small task.", "Without [P]'s healing, this would be a much shorter tale." }
P.tankLine = { "[P] took every blow the dungeon had to offer, and stood.", "Everything in the room hit [P]. [P] hit back." }
P.kicker = { "[P] interrupted [N] spells. The casters were not pleased." }

------------------------------------------------------------------------
-- Endings and asides, by tone
------------------------------------------------------------------------
P.close = {
    epic = { "And so another chapter was written.", "Their names were spoken in the taverns that night.", "The deeds were done. The tale is told." },
    wink = { "The repair bill arrived shortly after.", 
        "Raise a tankard! There would be no shortage of stories tonight.", "Somebody should probably tell the healer it's over." },
    tavern = { "Or so the dwarf at the bar tells it, and he was there. Mostly.", "Another round! And someone pay for the last one.",
        "Some of this may have happened. The ale says all of it did." },
}
P.titles = {
    win = { "The Fall of [B]", "The Last Stand of [B]", "[D] Does Not Forgive", "A Tale of [D]", "The Road to [B]" },
    wipes = { "Three Wipes and a Miracle", "The Long Walk Back", "Persistence in [D]" },
    unfinished = { "The Unfinished Tale of [D]", "A Short Visit to [D]" },
    farm = { "[D], Again", "Back to [D]", "[D]: The Sequel" },
    solo = { "[P] Alone in [D]", "A Solitary Road" },
}

-- personal (solo or non-guild) openings
P.soloOpen = { "[P] set out alone into [D], as one does when nobody else is online.",
    "No company this time. Just [P], [D], and a questionable amount of confidence." }
P.smallOpen = { "[P] set out for [D] with a few friends from the guild and whoever else would come.",
    "Not quite a guild expedition, but [P] had familiar faces along for [D]." }
P.pugOpen = { "[P] joined a band of strangers bound for [D].", "Fate, and the Looking For Group channel, brought [P] to [D]." }
