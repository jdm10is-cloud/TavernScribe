-- TavernScribe: the dungeons WoW: Forever added (and The Stockade, which was missing).
-- call : how the place is named in a sentence ("the Hall of Thanes")
-- short: what to call the place the second time it comes up in a paragraph
-- Facts here come from Blizzard's dungeon announcement and the quest/boss guides at launch:
-- who is inside, where it is, who sends you there. Nothing else is assumed about them.
-- Boss names are matched by part of the name, so small spelling differences still work.
local ADDON, TS = ...
local D, N = TS.DUNGEONS, TS.NARRATORS
local FB = TS.PHRASES.finalBoss

------------------------------------------------------------------------
-- The Stockade (classic)
------------------------------------------------------------------------
D["The Stockade"] = {
    short = { "the prison" },
    setting = { "Under Stormwind's own canals sat the Stockade, and the prisoners had taken it for themselves.",
                "The Stockade had locks, bars and guards. The riot had made all three decorative." },
    misc = { "Cell by cell, the company took the prison back." },
    beats = { Targorr = { "Targorr the Dread was returned to his cell, permanently" }, Kam = { "Kam Deepfury's grudge ended where it started" },
              Hamhock = { "Hamhock's reign over the cell block was brief" }, Thredd = { "Bazil Thredd, the Defias' man inside, ran out of schemes" },
              Dextren = { "Dextren Ward served the rest of his sentence on the floor" }, Bruegal = { "Bruegal Ironknuckle surfaced, briefly, and regretted it" } },
    outro = { "Back up in the canal district, Stormwind carried on as if nothing had happened. Nothing ever happens in Stormwind." },
    titles = { "Riot in the Stockade", "Lockdown" },
}
D["Stormwind Stockade"] = "The Stockade"

------------------------------------------------------------------------
-- Hall of Thanes (13-18), beneath Ironforge
------------------------------------------------------------------------
D["Hall of Thanes"] = {
    call = "the Hall of Thanes",
    short = { "the halls" },
    underground = true, sacred = true,
    setting = { "Beneath Ironforge lay the Hall of Thanes, where the dwarves laid their kings to rest, and intruders thought to be Dark Iron had come to disturb them.",
                "Old Ironforge, under the throne itself: tombs of dwarven monarchs, and whispers in the halls that were not the wind." },
    settingHorde = { "The Hall of Thanes lay under Ironforge, which meant getting there was its own small war. The Alliance does not leave its doors open for the Horde." },
    acts = {
        { match = { "Faldrim" }, intro = { "The first halls belonged to the dead, and the dead were not resting.", "In the outer tombs, ghosts drifted between the stone kings." } },
        { match = { "Infurnus", "Magmatus", "Plunder" }, intro = { "Deeper in, the Dark Iron intruders had made themselves at home.", "Further down, the heat rose and the company had less time to admire the carvings." } },
    },
    beats = {
        Faldrim = { "Faldrim Anvilmar, whose old grudge had outlived him, was finally laid down", "Faldrim Anvilmar went back to his rest" },
        Infurnus = { "Infurnus burned out", "Infurnus was put out, roughly" },
        Magmatus = { "Magmatus cooled considerably", "Magmatus was put out, roughly" },
        Plunder = { "Plunder was stopped where he stood", "Plunder went no further" },
    },
    final = { matchAny = { "Durgen", "Dirgehammer", "Durgehammer" },
              lines = { "In the Reliquary of Kings, [FINAL] made his stand among the tombs, and fell among them.",
                        "Among the resting kings of Ironforge, [FINAL] fell, and the Reliquary was quiet again." } },
    outro = { "Up the stairs, Ironforge's forges were still roaring, loud enough that nobody above had heard a thing.",
              "They came up into the warm, loud light of Ironforge, and the kings below went quiet again." },
    titles = { "Whispers Under Ironforge", "The Tomb of Kings", "Grave Robbers" },
}
D["The Hall of Thanes"] = "Hall of Thanes"
FB["Hall of Thanes"] = { "Durgen", "Dirgehammer", "Durgehammer" }
N.afadra = { name = "Afadra Dunwall", place = "the Hall of Thanes, Ironforge", faction = "Alliance", voice = "historian", dungeons = { "Hall of Thanes" } }
N.farsen = { name = "Earthseer Farsen", place = "Gol'Bolar Quarry, Dun Morogh", faction = "Alliance", voice = "mystic", dungeons = { "Hall of Thanes" } }
N.magniThanes = { name = "King Magni Bronzebeard", place = "Ironforge", faction = "Alliance", voice = "bard", dungeons = { "Hall of Thanes" } }

------------------------------------------------------------------------
-- Ruins of Lordaeron (15-20), above the Undercity
------------------------------------------------------------------------
D["Ruins of Lordaeron"] = {
    call = "the Ruins of Lordaeron",
    short = { "the ruins" },
    setting = { "Above the Undercity, the old capital of Lordaeron still stood in pieces, fogged and haunted, and the Scourge had not finished with it.",
                "The ruins of Lordaeron: broken streets, a mist that would not lift, and word of a necromancer gathering power among the dead." },
    settingHorde = { "The Forsaken meant to take back the ruins over their own heads. The Scourge had other ideas, and the Forsaken needed hands." },
    settingAlliance = { "Lordaeron's ruins sat in the middle of Forsaken land, which made the walk there almost as dangerous as the ruins themselves." },
    misc = { "The streets twisted back on themselves, and every square had someone waiting in it.", "Through the fog, street by street, the company found its enemies one at a time." },
    beats = {
        Witherfang = { "Witherfang, carrying a plague the apothecaries very much wanted, was relieved of it", "Witherfang stopped patrolling" },
        Baron = { "The Baron, an abomination with a title, lost both", "The Baron was stitched together badly and came apart easily" },
        Butcher = { "The Butcher was out of business", "The Butcher met sharper blades" },
        Captain = { "the Lordaeron Captain stood his old post one last time", "the Lordaeron Captain finally stood down" },
        Viktor = { "Viktor the Vile lived down to his name and no further", "Viktor the Vile was dealt with" },
        Abandoned = { "The Abandoned was left that way", "The Abandoned stayed abandoned" },
        Bjork = { "Bjork fell in the fog", "Bjork went down" },
    },
    final = { match = "Rath'mael",
              lines = { "In the graveyard at the end, Rath'mael waited among the dead, and joined them.",
                        "Rath'mael made a last stand among the graves of Lordaeron, and fell there." } },
    outro = { "Behind them the fog settled back over the old capital, a little emptier than before.",
              "The ruins went quiet. For Lordaeron, that is as close to peace as it gets." },
    outroHorde = { "Down the lift, the Undercity carried on, a little safer for a night's work upstairs." },
    titles = { "Fog Over Lordaeron", "The Necromancer's Graveyard", "Ruins and Remains" },
}
D["The Ruins of Lordaeron"] = "Ruins of Lordaeron"
FB["Ruins of Lordaeron"] = { "Rath'mael" }
N.kristof = { name = "Deathguard Kristof", place = "between Brill and the Undercity", faction = "Horde", voice = "veteran", dungeons = { "Ruins of Lordaeron" } }
N.faranell = { name = "Master Apothecary Faranell", place = "the Apothecarium, Undercity", faction = "Horde", voice = "cynic", dungeons = { "Ruins of Lordaeron", "Shaper's Terrace" } }
N.truman = { name = "Captain Truman", place = "the Ruins of Lordaeron", faction = "Alliance", voice = "veteran", dungeons = { "Ruins of Lordaeron" } }
N.jonathan = { name = "General Marcus Jonathan", place = "Stormwind", faction = "Alliance", voice = "veteran", dungeons = { "Ruins of Lordaeron" } }

------------------------------------------------------------------------
-- Excavation Site (24-29), Wetlands
------------------------------------------------------------------------
D["Excavation Site"] = {
    call = "the Excavation Site",
    short = { "the dig site" },
    setting = { "Above Whelgar's Excavation, a strange mist had rolled down from the mountains, and lights flashed where no lights should be.",
                "Past the dig site lay a place frozen in time, where stray titan constructs still kept watch and the wildlife had grown bold." },
    settingHorde = { "The Excavation Site sat in dwarven country, with Explorers' League banners at the door, and the Dragonmaw had been seen sneaking around it too." },
    misc = { "The mist parted on wilder ground.", "Out in the thickets, the locals were not friendly." },
    beats = {
        Saltspine = { "Saltspine was the first to learn the company was not lunch", "Saltspine went down in the mud" },
        Shadetooth = { "Shadetooth's ambushes stopped working", "Shadetooth lost the last of its teeth" },
        Highland = { "the Highland Horror, root and all, was pulled up", "the Highland Horror stopped being a horror" },
    },
    final = { match = "Relic Guardian",
              lines = { "At the heart of the site, the Relic Guardian woke to defend whatever the titans had left there, and was taken apart for it.",
                        "The Relic Guardian had kept its watch since before anyone could remember. The company ended its shift." } },
    outro = { "Somewhere, an explorer was going to be very excited about what they brought back.",
              "The mist was still there when they left. The lights were not." },
    titles = { "What the Mist Was Hiding", "Frozen in Time", "Digging Too Deep" },
}
D["Excavation Site: Wetlands"] = "Excavation Site"
FB["Excavation Site"] = { "Relic Guardian" }
N.bashana = { name = "Bashana Runetotem", place = "Elder Rise, Thunder Bluff", faction = "Horde", voice = "historian", dungeons = { "Excavation Site" } }
N.zaruk = { name = "Zaruk", place = "Hammerfall, Arathi Highlands", faction = "Horde", voice = "veteran", dungeons = { "Excavation Site" } }
N.borstan = { name = "Borstan", place = "the Drag, Orgrimmar", faction = "Horde", voice = "gossip", dungeons = { "Excavation Site" } }
N.whelgar = { name = "Prospector Whelgar", place = "Whelgar's Excavation, Wetlands", faction = "Alliance", voice = "gossip", dungeons = { "Excavation Site" } }
N.magellas = { name = "High Explorer Magellas", place = "the Hall of Explorers, Ironforge", faction = "Alliance", voice = "historian", dungeons = { "Excavation Site" } }

------------------------------------------------------------------------
-- City of Dalaran (28-33), Alterac Mountains
------------------------------------------------------------------------
D["City of Dalaran"] = {
    call = "Dalaran",
    short = { "the city" },
    setting = { "The barrier around Dalaran had fallen, and with it every pretense that the city's restoration was going well.",
                "Inside Dalaran, enchantments backfired, constructs ran loose and the air itself crackled with magic nobody was controlling." },
    settingHorde = { "The Kirin Tor do not open their gates for the Horde, so the company went in the other way: through the sewers." },
    settingAlliance = { "The Kirin Tor had asked for help, which the Kirin Tor never does. That alone said how bad it was." },
    acts = {
        { match = { "Atrexis" }, intro = { "The sewers came first, and something old was waiting in them.", "Below the streets, in the dark and the damp, the city's troubles started early." } },
    },
    misc = { "Up in the streets, the city's magic had turned on itself.", "Through the squares and alleys, every path ran into something that crackled." },
    beats = {
        Atrexis = { "Atrexis the Grave Knight, keeping watch where nobody should, was put to rest", "Atrexis the Grave Knight went back to the grave" },
        ["Fel Ancient"] = { "the Fel Ancient in Runeweaver Square was cut down to stump", "the Fel Ancient was felled" },
        ["Fell Ancient"] = { "the Fel Ancient in Runeweaver Square was cut down to stump", "the Fel Ancient was felled" },
        Enigma = { "the Arcanic Enigma was solved, violently", "the Arcanic Enigma stopped being a mystery" },
        Devourer = { "the Mana Devourer finally had more than it could eat", "the Mana Devourer went hungry" },
        Sentinel = { "the Unstable Sentinel came apart, as unstable things do", "the Unstable Sentinel was stabilized, permanently" },
        Lyn = { "Lyn the Ignored was, for one fight, the center of attention", "Lyn the Ignored got noticed at last" },
        Anomaly = { "the Arcane Anomaly was corrected", "the Arcane Anomaly fizzled out" },
        ["Mana Elemental"] = { "a Mana Elemental was drained dry" },
        Wraith = { "the Mana Wraith dispersed", "the Mana Wraith faded" },
    },
    final = { match = "Shade of the Archmage",
              lines = { "In the Violet Chamber, the Shade of the Archmage waited at the source of it all, and the company put out the fire at its root.",
                        "The Shade of the Archmage was the heart of the disruption. When it fell, the city seemed to exhale." } },
    outro = { "Behind them, Dalaran's magic settled, mostly. The Kirin Tor would call it a success.",
              "The streets still sparked a little as they left. It's Dalaran. It always will." },
    outroHorde = { "The Kirin Tor did not say thank you. The Horde did not expect them to." },
    titles = { "Magic Gone Wrong", "Through the Sewers", "The Violet Chamber" },
}
D["Dalaran"] = "City of Dalaran"
FB["City of Dalaran"] = { "Shade of the Archmage" }
N.voidglare = { name = "Magus Wordeen Voidglare", place = "Tarren Mill", faction = "Horde", voice = "cynic", dungeons = { "City of Dalaran" } }
N.melisara = { name = "Melisara", place = "Tarren Mill", faction = "Horde", voice = "veteran", dungeons = { "City of Dalaran" } }
N.jacques = { name = "Emissary Jacques", place = "Southshore", faction = "Alliance", voice = "gossip", dungeons = { "City of Dalaran" } }
N.modera = { name = "Image of Archmage Modera", place = "outside the City of Dalaran", voice = "historian", dungeons = { "City of Dalaran" } }
N.andromath = { name = "High Sorcerer Andromath", place = "the Wizard's Sanctum, Stormwind", faction = "Alliance", voice = "historian", dungeons = { "City of Dalaran" } }

------------------------------------------------------------------------
-- The Drowned City (35-40), off Stranglethorn Vale
------------------------------------------------------------------------
D["The Drowned City"] = {
    short = { "the sunken city" },
    setting = { "Off Stranglethorn's coast, the lost Gurubashi city of I'lalai had risen out of the sea, and three kinds of trouble had moved into it.",
                "The Drowned City: troll ruins dripping seawater, naga in the streets, and the wreck of a pirate ship jammed into the stones." },
    settingHorde = { "From Grom'gol it was only a swim. Getting in meant diving; getting out was the part nobody planned." },
    misc = { "In the streets of I'lalai, the old residents were not the only ones fighting for it.", "Through the dripping ruins, every faction in the city wanted them gone." },
    beats = {
        ["Zul'Alai"] = { "Zul'Alai, dead and still stubborn about it, was made to stay that way", "Zul'Alai went back to the deep" },
        ["Var'Taka"] = { "the Brinescale lost Var'Taka, and with it their claim to the city", "Var'Taka was sent back to the sea" },
        Dreadrise = { "the Saltseers lost their captain when Dreadrise fell", "Captain Dreadrise's voyage ended in the ruins it had crashed into" },
        Deathless = { "the Deathless proved otherwise", "the Deathless found out what the word really meant" },
        Primeval = { "the Primeval Elemental was returned to the water", "the Primeval Elemental broke like a wave" },
        Gill = { "Gill went belly up", "Gill was dealt with" },
    },
    final = { match = "Min'loth",
              lines = { "As the storm rolled over the city, Min'loth the Serpent rose to meet them, and sank for good.",
                        "The sky turned to storm for the last fight. Min'loth the Serpent did not live to see it clear." } },
    outro = { "The storm broke behind them. I'lalai would sink or it wouldn't, but it wouldn't be today's problem.",
              "They swam back out with salt in everything they owned." },
    titles = { "The Storm Over I'lalai", "Risen from the Sea", "Salt and Serpents" },
}
D["Drowned City"] = "The Drowned City"
FB["The Drowned City"] = { "Min'loth" }
N.kinweelay = { name = "Kin'weelay", place = "Grom'gol Base Camp", faction = "Horde", voice = "mystic", dungeons = { "The Drowned City" } }
N.krazek = { name = "Krazek", place = "Booty Bay", voice = "gossip", dungeons = { "The Drowned City" } }
N.dibbs = { name = "Loremaster Dibbs", place = "Southshore", faction = "Alliance", voice = "historian", dungeons = { "The Drowned City" } }

------------------------------------------------------------------------
-- Krol'dok Stronghold (40-45), Riverglades
------------------------------------------------------------------------
D["Krol'dok Stronghold"] = {
    short = { "the stronghold" },
    setting = { "On a hill above Sunnyglade stood Krol'dok Stronghold, where ogre outrunners brought the travelers they kidnapped.",
                "Krol'dok Stronghold: workshops, war camps and guarded halls, and after dark, chanting that no ogre should know." },
    misc = { "Through the workshops and the camps, the ogres made them pay for every yard.", "Inside the walls, ogre and cultist alike lined up to stop them." },
    beats = {
        Grox = { "Slavecrusher Grox would crush no one else", "Slavecrusher Grox ran out of captives" },
        Zarmok = { "Twilight Commander Zarmok's command ended there", "Twilight Commander Zarmok learned the Twilight has its limits" },
        Ashka = { "War Handler Ashka's beasts lost their handler", "War Handler Ashka was put down" },
        ["Nar'gurk"] = { "Nar'gurk fell like a felled tree", "Nar'gurk went down hard" },
        Toof = { "Bossman Toof was demoted, permanently", "Bossman Toof's bossing days ended" },
    },
    final = { match = "Mugg",
              lines = { "Overlord Mugg held the stronghold's heart, and lost it.", "At the top of it all sat Overlord Mugg. He did not stay up there." } },
    outro = { "Below the hill, Sunnyglade slept a little easier.", "The chanting had stopped by the time they left." },
    titles = { "The Chanting After Dark", "Krol'dok Falls", "Ogres and Omens" },
}
D["Krol'Dok Stronghold"] = "Krol'dok Stronghold"
FB["Krol'dok Stronghold"] = { "Mugg" }
N.dagrosh = { name = "Da'grosh", place = "the Riverglades", faction = "Horde", voice = "veteran", dungeons = { "Krol'dok Stronghold" } }
N.kromrosh = { name = "Krom'rosh", place = "Rog'mar, the Riverglades", faction = "Horde", voice = "veteran", dungeons = { "Krol'dok Stronghold" } }
N.trangul = { name = "Tran'gul", place = "Rog'mar, the Riverglades", faction = "Horde", voice = "mystic", dungeons = { "Krol'dok Stronghold" } }
N.brant = { name = "Demar Brant", place = "Farholde Keep, the Riverglades", faction = "Alliance", voice = "veteran", dungeons = { "Krol'dok Stronghold" } }
N.amberhall = { name = "Ashe Amberhall", place = "Farholde Keep, the Riverglades", faction = "Alliance", voice = "historian", dungeons = { "Krol'dok Stronghold" } }

------------------------------------------------------------------------
-- Alcaz Prison (48-53), Dustwallow Marsh
------------------------------------------------------------------------
D["Alcaz Prison"] = {
    short = { "the prison" },
    setting = { "Alcaz Island's prison had kept its secrets a long time. Rumor said it held King Varian Wrynn himself.",
                "Inside Alcaz Prison, the Defias Brotherhood and the naga were at war over the cells, and neither side wanted visitors." },
    settingHorde = { "Some of the Kor'kron had gone missing near Alcaz. The Horde does not leave its own behind." },
    settingAlliance = { "If the rumors were true, the Alliance's king was somewhere inside. That was reason enough." },
    misc = { "Cell block by cell block, they fought through.", "Down the prison corridors, every guard had a reason to stop them." },
    beats = {
        ["Ca'zass"] = { "Tidemistress Ca'zass was sent back to the tide", "Tidemistress Ca'zass's sea magic ran dry" },
        Wrex = { "Overseer Wrex's shift ended early", "Overseer Wrex lost control of the floor" },
        Katerina = { "even Katerina the Cleaner could not rid the prison of its intruders", "Katerina the Cleaner and her chaplains fell together" },
        Blazeroar = { "Blazeroar showed her true dragon shape, which only made her a larger target", "Blazeroar turned dragon mid-fight and fell all the same" },
        -- 0.45.4: the Questioner is an earlier boss, not the final one; Zarla Ober is Blazeroar's other name (boss-name-check.md)
        Questioner = { "the Questioner ran out of questions", "the Questioner got the last answer from the company" },
        Zarla = { "Zarla Ober showed her true dragon shape, which only made her a larger target", "Zarla Ober turned dragon mid-fight and fell all the same" },
    },
    final = { matchAny = { "Blazeroar", "Zarla" },
              lines = { "At the bottom of the prison, [FINAL] dropped the disguise. The company brought down the dragon underneath.",
                        "Deep in the prison, [FINAL] made a final stand, and lost." } },
    outro = { "Whatever remained unanswered on Alcaz would have to wait for another expedition.", "They left Alcaz with more questions than they came with." },
    titles = { "The Secret Prison", "Cells and Secrets", "Rumors of a King" },
}
D["Alcaz Island Prison"] = "Alcaz Prison"
FB["Alcaz Prison"] = { "Blazeroar", "Zarla" }
-- (also Blackrock Spire: Goretooth sends you to him with Eitrigg's Wisdom, and he to Thrall to hunt Rend)
N.eitrigg = { name = "Eitrigg", place = "Orgrimmar", faction = "Horde", voice = "veteran",
    dungeons = { "Alcaz Prison", "Lower Blackrock Spire", "Upper Blackrock Spire", "Blackrock Spire" } }
N.ulka = { name = "Sergeant Ulka", place = "Alcaz Island", faction = "Horde", voice = "veteran", dungeons = { "Alcaz Prison" } }
N.shaw = { name = "Mathias Shaw", place = "Stormwind", faction = "Alliance", voice = "cynic", dungeons = { "Alcaz Prison" } }
N.mccleary = { name = "Sully McCleary", place = "Dustwallow Marsh", faction = "Alliance", voice = "gossip", dungeons = { "Alcaz Prison" } }

------------------------------------------------------------------------
-- Blackmaw Hold (55-60), Azshara
------------------------------------------------------------------------
D["Blackmaw Hold"] = {
    short = { "the hold" },
    underground = true, sacred = true,
    setting = { "Past a gate in Azshara sealed for ages lay Blackmaw Hold, a furbolg city, and something rotten had taken root in its groves.",
                "The Blackmaw clan were fighting a corruption in their own home, through groves and mountain tunnels, and losing ground." },
    acts = {
        { match = { "Withermaw", "Bonesnout", "Impaan" }, intro = { "Out in the groves, the corruption showed first.", "The grove and its thickets came first, sick with something old." } },
        { match = { "Unbound", "Bloodmane", "Behemoth", "Clawbert" }, intro = { "Inside the hold itself, the furbolgs' home had turned against them.", "Over the bridge and into the hold, the rot went deeper." } },
    },
    beats = {
        Withermaw = { "Withermaw rotted in its own grotto", "Withermaw was cut out of the Festering Grotto" },
        Bonesnout = { "Bonesnout the Unbroken was, eventually, broken", "Bonesnout lost his title" },
        Impaan = { "Impaan the Imprisoner was locked away for good", "Impaan the Imprisoner fell on the Defiled Peak" },
        Unbound = { "the Unbound Spirit was finally laid to rest", "the Unbound Spirit was set loose for the last time" },
        Bloodmane = { "Elder Shaman Bloodmane's devotees lost their elder", "Elder Shaman Bloodmane fell among his devotees" },
        Behemoth = { "the Blackmaw Behemoth came down like a landslide", "the Blackmaw Behemoth went down" },
        Clawbert = { "Clawbert went first, as he should have", "Clawbert stopped helping" },
    },
    final = { match = "Bleakhoof",
              lines = { "In the cave behind the Behemoth, Varrox Bleakhoof made the last stand of Blackmaw Hold, and fell.",
                        "The last of them was Varrox Bleakhoof. When he fell, the hold seemed to breathe again." } },
    outro = { "Behind them the hold went on into the deep, farther than anyone had gone. That was a tale for another night.",
              "Azshara's air had never tasted so clean." },
    titles = { "The Rot Beneath the Hold", "Blackmaw Rising", "Root and Rot" },
}
FB["Blackmaw Hold"] = { "Bleakhoof" }
N.muln = { name = "Muln Earthfury", place = "Sunwatcher Plateau, Mulgore", faction = "Horde", voice = "mystic", dungeons = { "Blackmaw Hold", "Excavation Site" } }
N.rageroar = { name = "Gatekeeper Rageroar", place = "Timbermaw Hold", voice = "veteran", dungeons = { "Blackmaw Hold" } }
N.bearwalker = { name = "Mathrengyl Bearwalker", place = "the Cenarion Enclave, Darnassus", faction = "Alliance", voice = "mystic", dungeons = { "Blackmaw Hold" } }
N.timear = { name = "Archmage Timear", place = "Dalaran", faction = "Alliance", voice = "historian", dungeons = { "Blackmaw Hold", "The Drowned City" } }

------------------------------------------------------------------------
-- Shaper's Terrace (58-60), Un'Goro Crater
------------------------------------------------------------------------
D["Shaper's Terrace"] = {
    short = { "the terrace" },
    setting = { "High above Un'Goro sat Shaper's Terrace, an ancient titan facility, and the crater's beasts had moved in.",
                "Shaper's Terrace was Un'Goro, only worse: bigger dinosaurs, angrier elementals, and titan consoles that wanted power crystals." },
    misc = { "Around the terrace, the crystals went into their panels, and every panel woke something up.", "Up and down the terrace paths, the locals took turns trying to eat them." },
    beats = {
        Cinder = { "Cinder burned out", "Cinder was stamped out" },
        Titanosaur = { "the Titanosaur, patrolling the main road, was taken off it", "the Titanosaur went extinct" },
        Snowtalon = { "Snowtalon melted", "Snowtalon was put on ice" },
        ["Tor'Rel"] = { "Tor'Rel and Izha'Rel stopped guarding their gate", "the raptors Tor'Rel and Izha'Rel fell together" },
        Vitrix = { "Vitrix, which had no business being that strong, fell", "Vitrix went down, to general relief" },
        Direhorn = { "the Direhorn Matriarch lost her herd", "the Direhorn Matriarch went down" },
        Thunderhoof = { "Thunderhoof was finally quiet", "Thunderhoof fell with a thud" },
        Venomridge = { "Venomridge sank into the tar", "Venomridge stopped spitting" },
        Bolt = { "Bolt was grounded", "Bolt struck once too often" },
        Ravasaur = { "the Ravasaur Hunters were hunted", "the Ravasaur Hunters went down" },
        ["King Op"] = { "King Op was dethroned", "King Op lost his crown" },
    },
    final = { match = "Nanaya",
              lines = { "With all four panels lit, the Pillar of Assimilation woke, and Nanaya came down to meet them, and fell.",
                        "Nanaya rose from the Pillar of Assimilation, and the terrace's last challenge ended there." } },
    outro = { "Below them, Un'Goro steamed and roared as if nothing had happened up on the terrace.",
              "They came down from the terrace into the crater's heat, which felt almost friendly now." },
    titles = { "The Shaper's Challenge", "Four Panels and a Pillar", "Above the Crater" },
}
FB["Shaper's Terrace"] = { "Nanaya" }
N.mayena = { name = "Mayena Earthseeker", place = "Sunwatcher Plateau, Mulgore", faction = "Horde", voice = "mystic", dungeons = { "Shaper's Terrace" } }
N.thorius = { name = "Curator Thorius", place = "the Hall of Explorers, Ironforge", faction = "Alliance", voice = "historian", dungeons = { "Shaper's Terrace" } }
N.thelwater = { name = "Warden Thelwater", place = "Stormwind", faction = "Alliance", voice = "veteran", dungeons = { "The Stockade" } }
