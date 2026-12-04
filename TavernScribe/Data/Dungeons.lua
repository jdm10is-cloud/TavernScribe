-- TavernScribe: what each dungeon is like, so a tale feels like it happened somewhere.
-- setting  : atmosphere sentences for the opening
-- acts     : the dungeon's stages in order. intro sets the scene; bosses are matched by part of their name
-- beats    : a clause per boss, so bosses become part of the story instead of a checklist
-- final    : the spotlight for the last boss ([FINAL])
-- outro    : how leaving the place feels after a win
-- titles   : place-flavored titles
-- underground / elven / sacred : hints for race reactions
-- Only established lore is used. A dungeon without a profile gets neutral wording.
local ADDON, TS = ...

TS.DUNGEONS = {
    ["Maraudon"] = {
        underground = true, sacred = true,
        setting = {
            "Maraudon was not merely a cavern. It was a wounded place, where nature had grown strange and the earth itself seemed reluctant to welcome visitors.",
            "Beneath Desolace lay Maraudon, the resting place of Zaetar, son of Cenarius, and the caverns seemed to carry the memory of that grief.",
            "Maraudon greeted them with poisonous pools, twisted roots, and the unmistakable scent of something that should have died centuries ago.",
        },
        acts = {
            { match = { "Noxxion", "Razorlash", "Vyletongue", "Lord Vyletongue" },
              intro = { "In the outer wings, corruption came first.", "The outer caverns were sick, and the sickness had a few names.",
                        "Among the twisted roots of the outer wings, the company made its introductions." } },
            { match = { "Celebras", "Landslide", "Gizlock", "Rotgrip" },
              intro = { "Deeper within the caverns, the stone grew older and the air grew heavier.", "Further down, the cavern opened into older, stranger places.",
                        "The inner caverns were quieter, and that was worse." } },
        },
        beats = {
            Noxxion = { "Noxxion, a walking pool of rot, was poured back into the mire", "Noxxion dissolved into the muck it came from" },
            Razorlash = { "Razorlash discovered the newcomers had little appreciation for the local flora", "!c Razorlash was pruned, firmly" },
            Vyletongue = { "Lord Vyletongue, satyr and liar, said his last spiteful word", "Lord Vyletongue fared no better" },
            Celebras = { "Celebras the Cursed, a son of Cenarius, found an end to his long torment", "Celebras's suffering finally came to an end" },
            Landslide = { "Landslide discovered that even a mountain can be brought to its knees", "!c Landslide was reduced to considerably smaller geological concerns" },
            Gizlock = { "Tinkerer Gizlock's machines fell silent around him", "!c Tinkerer Gizlock's contraptions proved less impressive than their inventor had presumably intended", "!c Gizlock's inventions believed in him more than they should have" },
            Rotgrip = { "Rotgrip, grown fat on careless adventurers, missed one last meal", "!c Rotgrip's diet of adventurers came to an abrupt end" },
        },
        final = {
            match = "Theradras",
            lines = { "At the heart of it all, Princess Theradras rose, grief made of stone, and the company laid her to rest.",
                      "!c By the time Princess Theradras fell, the company moved like people who had been down here before.",
                      "Princess Theradras, mother of the centaur and mourner of Zaetar, made her stand at the deepest pool, and lost." },
        },
        outro = { "Desolace had never looked so welcoming.", "Above them, the grey sky of Desolace waited, unimpressed but very welcome." },
        titles = { "Beneath Stone and Root", "The Grief of Maraudon", "Root and Ruin" },
    },

    ["Ragefire Chasm"] = {
        underground = true,
        setting = { "Beneath Orgrimmar's own streets, Ragefire Chasm smoldered, and the Burning Blade schemed in its heat.",
                    "Ragefire Chasm: a crack of fire and rock under the Horde's capital, with enemies hiding in it." },
        acts = { { match = { "Oggleflint", "Taragaman" }, intro = { "The first caverns belonged to troglodytes and something hungrier." } },
                 { match = { "Jergosh", "Bazzalan" }, intro = { "Deeper in, the cultists of the Searing Blade waited with their rituals." } } },
        beats = { Oggleflint = { "Oggleflint's troggs scattered" }, Taragaman = { "Taragaman the Hungerer finally went hungry" },
                  Jergosh = { "Jergosh the Invoker's last invocation went unanswered" }, Bazzalan = { "Bazzalan's plotting ended at the point of a blade" } },
        outro = { "Up the ramp and into the Cleft of Shadow, Orgrimmar went on with its day, never knowing how close the danger had been." },
        titles = { "Fire Beneath Orgrimmar", "The Searing Blade Dulled" },
    },

    ["Wailing Caverns"] = {
        underground = true,
        setting = { "In the Wailing Caverns, the Druids of the Fang dreamed, and their dreams had teeth.",
                    "The Wailing Caverns breathed out a moan that never stopped, from a dream gone very wrong." },
        acts = { { match = { "Anacondra", "Cobrahn", "Pythas", "Serpentis" }, intro = { "The Druids of the Fang guarded the dream jealously." } },
                 { match = { "Kresh", "Skum", "Verdan" }, intro = { "Through the flooded tunnels, the wildlife had grown wrong." } } },
        beats = { Anacondra = { "Lady Anacondra's serpents lost their mistress" }, Cobrahn = { "Lord Cobrahn's last transformation did him no good" },
                  Pythas = { "Lord Pythas fell mid-incantation" }, Serpentis = { "Lord Serpentis stopped dreaming" },
                  Verdan = { "!c Verdan the Everliving turned out to be less everliving than advertised" } },
        final = { match = "Mutanus", lines = { "When Naralex's waking was at hand, Mutanus the Devourer burst from the nightmare, and the company sent it back." } },
        outro = { "The Barrens wind had never felt so clean." },
        titles = { "Waking the Dreamer", "The Nightmare's Teeth" },
    },

    ["The Deadmines"] = {
        short = { "the mines" },
        underground = true,
        setting = { "In the Deadmines, the Defias Brotherhood had built a pirate's revenge under Westfall's fields.",
                    "The Deadmines were a grudge with a shipyard in it: stonemasons cheated by Stormwind, turned Defias." },
        acts = { { match = { "Rhahk", "Sneed", "Gilnid" }, intro = { "The mines first, full of kobolds and goblin machinery." } },
                 { match = { "Smite", "Greenskin", "Cookie" }, intro = { "Then the cove, and a ship that had no business being underground." } } },
        beats = { Sneed = { "Sneed's shredder was reduced to scrap" }, Gilnid = { "Gilnid's foundry went cold" },
                  Smite = { "Mr. Smite ran out of weapons to switch to" }, Greenskin = { "Captain Greenskin abandoned ship, permanently" } },
        final = { match = "VanCleef", lines = { "On the deck of his hidden ship, Edwin VanCleef made his last stand for the Brotherhood, and lost it." } },
        outro = { "Back up in Westfall, the scarecrows went on not caring." },
        titles = { "Ship Under the Hill", "The Brotherhood's Last Stand" },
    },
    ["Deadmines"] = "The Deadmines",

    ["Shadowfang Keep"] = {
        short = { "the keep" },
        setting = { "Shadowfang Keep loomed over Pyrewood, full of moonlight, worgen and old curses.",
                    "In Shadowfang Keep, Archmage Arugal's mistakes had grown claws." },
        acts = { { match = { "Rethilgore", "Razorclaw", "Silverlaine", "Springvale" }, intro = { "The courtyard and the halls came first, and their haunted keepers." } },
                 { match = { "Odo", "Fenrus", "Nandos" }, intro = { "Higher in the keep, the wolves were waiting." } } },
        beats = { Silverlaine = { "Baron Silverlaine's ghost lost the argument over who owned the keep" }, Springvale = { "Commander Springvale's dark crusade ended" },
                  Fenrus = { "!c Fenrus the Devourer was devoured by his own bad luck" }, Nandos = { "Wolf Master Nandos lost his pack" } },
        final = { match = "Arugal", lines = { "At the top of the keep, Archmage Arugal, who had called the worgen here, finally answered for it." } },
        outro = { "The moon over Silverpine looked a little less threatening on the way out." },
        titles = { "Moonlight and Teeth", "Arugal's Folly" },
    },

    ["Blackfathom Deeps"] = {
        underground = true, elven = true,
        setting = { "Blackfathom Deeps was a drowned night elf temple, and the Twilight's Hammer had made it a shrine to something older.",
                    "Water, ruins and whispering: Blackfathom Deeps had been sacred once, and now it was something else." },
        acts = { { match = { "Ghamoo", "Sarevess", "Gelihast" }, intro = { "The flooded halls belonged to the naga and the murlocs." } },
                 { match = { "Lorgus", "Aquanis", "Kelris", "Serra" }, intro = { "Deeper, the Twilight's Hammer kept its rites." } } },
        beats = { Sarevess = { "Lady Sarevess and her naga lost the high ground, and the low ground" }, Kelris = { "Twilight Lord Kelris's dark sleep became permanent" },
                  Lorgus = { "Lorgus Jett's cult lost its preacher" } },
        final = { match = "Aku", lines = { "In the last pool, Aku'mai, pet of the Old Gods' servants, surfaced for the final time." } },
        outro = { "Ashenvale's trees had never smelled so good." },
        titles = { "Deep Water", "The Drowned Temple" },
    },

    ["Gnomeregan"] = {
        short = { "the city" },
        underground = true,
        setting = { "Gnomeregan had been the gnomes' pride. Now it was a radioactive monument to one very bad betrayal.",
                    "In Gnomeregan, the machines still ran, and so did the leaks." },
        acts = { { match = { "Grubbis", "Viscous", "Electrocutioner" }, intro = { "The outer works were overrun with troggs and things best not touched." } },
                 { match = { "Pummeler" }, intro = { "Deeper in, the machinery took an interest in them." } } },
        beats = { Grubbis = { "Grubbis and his pet were sent back to the dark" }, Viscous = { "the Viscous Fallout was mopped up, mostly" },
                  Electrocutioner = { "the Electrocutioner 6000 short-circuited at last" }, Pummeler = { "the Crowd Pummeler 9-60 pummeled its last crowd" } },
        final = { match = "Thermaplugg", lines = { "In his throne room, Mekgineer Thermaplugg, the traitor who poisoned his own city, got exactly what was coming." } },
        outro = { "Out in the clean snow of Dun Morogh, everyone checked themselves for glowing." },
        titles = { "Fallout", "The Traitor's Throne" },
    },

    ["Razorfen Kraul"] = {
        setting = { "Razorfen Kraul was a maze of thorns, grown, the quilboar say, from the body of the demigod Agamaggan.",
                    "In the thorns of Razorfen Kraul, the quilboar built their warrens and their grudges." },
        acts = { { match = { "Roogug", "Aggem", "Jargba", "Ramtusk" }, intro = { "The warrens were full of quilboar who did not want guests." } },
                 { match = { "Agathelos" }, intro = { "In the deeper thorns, something larger was waiting." } } },
        beats = { Ramtusk = { "Overlord Ramtusk was overruled" }, Agathelos = { "Agathelos the Raging finally ran out of rage" } },
        final = { match = "Charlga", lines = { "Deep in the thorns, Charlga Razorflank, the crone of the Kraul, made her last stand." } },
        outro = { "The open Barrens looked wonderfully thorn-free." },
        titles = { "Thorns", "The Crone of the Kraul" },
    },

    ["Scarlet Monastery"] = {
        short = { "the monastery" },
        setting = { "In the Scarlet Monastery, the Scarlet Crusade prayed loudly and killed louder.",
                    "The Scarlet Monastery: faith with the mercy taken out, and a great many zealots in red." },
        acts = { { match = { "Vishas", "Thalnos" }, intro = { "The graveyard came first, where the Crusade kept its dead and its secrets." } },
                 { match = { "Loksey", "Doan" }, intro = { "In the library, the Crusade guarded knowledge it had no business keeping." } },
                 { match = { "Herod" }, intro = { "The armory rang with steel." } },
                 { match = { "Fairbanks", "Mograine" }, intro = { "And then the cathedral itself." } } },
        beats = { Thalnos = { "Bloodmage Thalnos's experiments came to an end" }, Doan = { "Arcanist Doan's last spell went up in smoke" },
                  Herod = { "Herod, who loved a whirlwind, was finally stopped" }, Mograine = { "Scarlet Commander Mograine fell before the altar" } },
        final = { match = "Whitemane", lines = { "High Inquisitor Whitemane called on the Light to raise her commander one last time, and the company made sure it didn't take." } },
        outro = { "Tirisfal's gloom felt almost honest after all that red." },
        titles = { "Red Robes", "Fanatics", "The Inquisitor's Last Prayer" },
    },

    ["Razorfen Downs"] = {
        setting = { "Razorfen Downs had been the quilboar's holy ground. The Scourge had made it something else.",
                    "In Razorfen Downs, the thorns had died and the dead had not." },
        acts = { { match = { "Tuten", "Mordresh", "Glutton", "Ragglesnout" }, intro = { "The downs were thick with undead quilboar and their keepers." } } },
        beats = { Mordresh = { "Mordresh Fire Eye's fire went out" }, Glutton = { "Glutton finally had enough" } },
        final = { match = "Amnennar", lines = { "In the frozen heart of the downs, Amnennar the Coldbringer, the lich who had corrupted it all, was brought to an end." } },
        outro = { "The warmth of the open air was its own reward." },
        titles = { "The Coldbringer", "Cold Ground" },
    },

    ["Uldaman"] = {
        short = { "the vaults" },
        underground = true,
        setting = { "Uldaman was a titan vault buried under the Badlands, full of stone guardians and dwarves digging where they shouldn't.",
                    "Deep in Uldaman, the titans' first creations slept, and the Dark Iron dug around them." },
        acts = { { match = { "Revelosh", "Baelog", "Ironaya" }, intro = { "The excavations were crowded with troggs and quarrelsome dwarves." } },
                 { match = { "Sentinel", "Stone Keeper", "Galgann", "Grimlok" }, intro = { "Deeper in, the titans' guardians stirred." } } },
        beats = { Ironaya = { "Ironaya, the stone keeper, was put back to sleep" }, Grimlok = { "Grimlok's reign over the troggs ended" },
                  Galgann = { "Galgann Firehammer's digging days were done" } },
        final = { match = "Archaedas", lines = { "In the Chamber of Khaz'mul, Archaedas woke to defend the vault, and was sent back to sleep." } },
        outro = { "The Badlands' sun was hot, dry and very welcome." },
        titles = { "The Titans' Vault", "Stone and Secrets" },
    },

    ["Zul'Farrak"] = {
        short = { "the city" },
        setting = { "Zul'Farrak shimmered in the Tanaris heat, the city of the Sandfury trolls, and they did not care for visitors.",
                    "In Zul'Farrak, sand got everywhere and the Sandfury got everywhere else." },
        acts = { { match = { "Antu", "Theka", "Zum", "Velratha" }, intro = { "The outer city belonged to the Sandfury and their witch doctors." } },
                 { match = { "Nekrum", "Sezz", "Bly", "Gahz" }, intro = { "Then came the stairs, the pyramid, and everything waiting at the top." } } },
        beats = { Theka = { "Theka the Martyr fell beneath the desert sun" }, Zum = { "Witch Doctor Zum'rah's graves stayed closed" },
                  Gahz = { "Gahz'rilla was summoned and dismissed" }, Bly = { "Sergeant Bly's crew chose the wrong side" } },
        final = { match = "Ukorz", lines = { "Chief Ukorz Sandscalp made his last stand at the top of the city, and the Sandfury lost their chief." } },
        outro = { "Gadgetzan's water tower had never looked so beautiful." },
        titles = { "Sandfury", "The Pyramid Steps" },
    },

    ["The Temple of Atal'Hakkar"] = {
        underground = true,
        setting = { "The Temple of Atal'Hakkar sat sunken in the Swamp of Sorrows, where the Atal'ai still worked to summon their blood god.",
                    "In the Sunken Temple, green dragons slept uneasily and the Atal'ai prayed to Hakkar." },
        acts = { { match = { "Atal'alarion", "Jammal", "Ogom" }, intro = { "The Atal'ai held the temple, and their prophet held them." } },
                 { match = { "Weaver", "Dreamscythe", "Hazzas", "Morphaz" }, intro = { "The corrupted green dragonflight lay coiled in the depths." } },
                 { match = { "Avatar of Hakkar" }, intro = { "Deeper still, the Atal'ai ritual reached for their god, and something answered." } } },
        beats = { Jammal = { "Jammal'an the Prophet saw no further future" }, Morphaz = { "Morphaz, last of the dragons below, dreamed no more" },
                  ["Avatar of Hakkar"] = { "the Avatar of Hakkar was cast back before its god could follow" } },
        final = { match = "Eranikus", lines = { "The Shade of Eranikus, consort of a dragon queen, was driven from the temple's heart." } },
        outro = { "Even the Swamp of Sorrows smelled better than that." },
        titles = { "The Sunken Temple", "Blood God's Doorstep" },
    },
    ["Sunken Temple"] = "The Temple of Atal'Hakkar",

    ["Blackrock Depths"] = {
        short = { "the depths" },
        underground = true,
        setting = { "Blackrock Depths: the Dark Iron dwarves' city of fire and forges, ruled by Emperor Dagran Thaurissan.",
                    "Under the mountain, the Dark Iron built a city of tyranny, industry and lava, and called it home." },
        acts = { { match = { "Gerstahn", "Roccor", "Grebmar" }, intro = { "The prisons and the detention block came first." } },
                 { match = { "Loregrain", "Incendius", "Stilgiss", "Fineous", "Bael", "Angerforge", "Argelmach" }, intro = { "Then the forges and the war halls, where the Dark Iron built for war." } },
                 { match = { "Hurley", "Phalanx", "Ribbly", "Plugger", "Flamelash", "Magmus" }, intro = { "The Grim Guzzler, the Lyceum and the halls beyond were not hospitable." } } },
        beats = { Incendius = { "Lord Incendius cooled down considerably" }, Angerforge = { "General Angerforge's army stood down" },
                  Argelmach = { "Golem Lord Argelmach lost his golems" }, Plugger = { "Plugger Spazzring guarded the beer one time too many" },
                  Magmus = { "Magmus, last guard before the throne, was overcome" } },
        final = { match = "Thaurissan", lines = { "In the Imperial Seat, Emperor Dagran Thaurissan fell, and the throne of the Dark Iron sat empty." } },
        outro = { "Out of the mountain at last, the air of Searing Gorge felt almost cool." },
        titles = { "The Emperor's Seat", "Fire and Iron" },
    },

    ["Lower Blackrock Spire"] = {
        short = { "the spire" },
        setting = { "Blackrock Spire was where Rend Blackhand's Dark Horde made its home, a fortress of orcs, ogres and dragonkin." },
        acts = { { match = { "Omokk", "Vosh", "Voone", "Smolderweb" }, intro = { "The lower halls were packed with the Dark Horde's soldiers and their ogre allies." } },
                 { match = { "Urok", "Zigris", "Halycon", "Gizrul" }, intro = { "Further up, the spire's keepers grew larger and angrier." } } },
        beats = { Omokk = { "Highlord Omokk was cut down to size" }, Voone = { "War Master Voone lost the war" } },
        final = { match = "Wyrmthalak", lines = { "Overlord Wyrmthalak, master of the lower spire, fell before his own gates." } },
        outro = { "The Burning Steppes had never felt so open." },
        titles = { "The Dark Horde's Halls", "Lower Spire" },
    },
    ["Upper Blackrock Spire"] = {
        short = { "the spire" },
        setting = { "In Upper Blackrock Spire, Rend Blackhand and General Drakkisath held court over orcs and black dragons." },
        acts = { { match = { "Emberseer", "Solakar", "Jed", "Goraluk" }, intro = { "The upper halls burned with dragonflame." } },
                 { match = { "Rend", "Gyth", "Beast" }, intro = { "Then the arena, where Rend Blackhand waited on his dragon." } } },
        beats = { Rend = { "Warchief Rend Blackhand's rule came to a messy end" }, Beast = { "The Beast stopped being a problem" } },
        final = { match = "Drakkisath", lines = { "General Drakkisath, commander of the black dragonflight's forces, fell in his own hall." } },
        outro = { "Outside, the mountain still smoked, but it smoked a little less smugly." },
        titles = { "The General's Hall", "Upper Spire" },
    },
    ["Blackrock Spire"] = "Lower Blackrock Spire",

    ["Dire Maul"] = {
        short = { "the ruins" },
        elven = true,
        setting = { "Dire Maul had been Eldre'Thalas, a Highborne city, and its ruins still hummed with old arrogance and older magic.",
                    "In the ruins of Dire Maul, the Highborne's last survivors fed on magic and ogres fought over the rest." },
        acts = { { match = { "Pusillin", "Zevrim", "Hydrospawn", "Lethtendris" }, intro = { "The eastern ruins were wild and overgrown." } },
                 { match = { "Tendris", "Illyanna", "Kalendris", "Immol" }, intro = { "In the west, the Shen'dralar's old wards still held." } },
                 { match = { "Mol'dar", "Kreeg", "Fengus", "Slip'kik", "Kromcrush" }, intro = { "In the north, the Gordok ogres guarded their king." } } },
        beats = { Immol = { "Immol'thar, chained demon, was finally unchained from existence" }, Kromcrush = { "Captain Kromcrush stopped crushing" } },
        final = { matchAny = { "Gordok", "Tortheldrin", "Alzzin" }, lines = { "At the end of the wing, [FINAL] fell, and the ruins went a little quieter." } },
        outro = { "Feralas' jungle seemed young and simple after all that history." },
        titles = { "Eldre'Thalas", "The Highborne Ruins" },
    },

    ["Scholomance"] = {
        short = { "the school" },
        underground = true,
        setting = { "Scholomance: the Scourge's school of necromancy, in the crypts beneath Caer Darrow, where death was the curriculum.",
                    "In Scholomance, the faculty were dead and the students wanted to be." },
        acts = { { match = { "Kirtonos", "Jandice", "Rattlegore", "Marduk", "Vectus" }, intro = { "The halls and lecture rooms came first." } },
                 { match = { "Ras", "Malicia", "Theolen", "Polkelt", "Ravenian", "Alexei", "Illucia" }, intro = { "Deeper, the faculty kept their offices." } } },
        beats = { Rattlegore = { "Rattlegore rattled no more" }, Ras = { "Ras Frostwhisper's chill finally lifted" },
                  Jandice = { "Jandice Barov ran out of illusions" }, Alexei = { "the Barovs' family business was dissolved" } },
        final = { match = "Gandling", lines = { "Darkmaster Gandling, headmaster of the school of death, was given his final examination, and failed." } },
        outro = { "Caer Darrow's lake had never looked so lovely." },
        titles = { "School's Out", "The Darkmaster's Examination" },
    },

    ["Stratholme"] = {
        short = { "the city" },
        setting = { "Stratholme still burned in memory, the city Arthas purged, now held by the Scourge and the Scarlet zealots.",
                    "In Stratholme, every street remembered the purge." },
        acts = { { match = { "Unforgiven", "Timmy", "Malor", "Willey", "Galford" }, intro = { "The living side of the city was held by the Scarlet Crusade and the restless dead." } },
                 { match = { "Barthilas", "Nerub", "Anastari", "Maleki", "Ramstein" }, intro = { "On the dead side, the Scourge ruled the ziggurats." } } },
        beats = { Timmy = { "Timmy the Cruel stopped being cruel" }, Anastari = { "Baroness Anastari was banished" }, Ramstein = { "Ramstein the Gorger ate his last meal" } },
        final = { matchAny = { "Rivendare", "Balnazzar" }, lines = { "At the heart of the ruined city, [FINAL] fell, and Stratholme was a little less damned." } },
        outro = { "The Plaguelands' grey sky looked almost hopeful." },
        titles = { "The Burning City", "Stratholme Remembers" },
    },
}

-- A place with no profile yet: neutral words, no invented history
TS.DUNGEON_NEUTRAL = {
    setting = { "[D] waited, as such places do.", "Nobody goes into [D] for the scenery." },
    acts = {},
    misc = { "Along the way, the company met resistance." },
    outro = { "The open air had never felt better." },
}

-- Generic ways to say bosses fell, when a boss has no beat of its own
-- (0.40) encounters that are an event, not one creature: never "fell" or "went down"
TS.ENCOUNTER_LINES = {
    ["Ring of Law"] = { "the Ring of Law was won, to the crowd's disappointment", "the company came out of the Ring of Law on its own feet" },
    ["The Seven"] = { "the Seven were laid back in their tomb", "the tomb of the Seven fell quiet" },
    ["Tomb of the Seven"] = { "the Seven were laid back in their tomb", "the tomb of the Seven fell quiet" },
    ["Summoner's Tomb"] = { "the Summoner's Tomb was quieted" },
}
TS.FELL = { "[LIST] fell", "[LIST] did not survive the meeting", "[LIST] went down", "[LIST] were dealt with" }
TS.FELL1 = { "[LIST] fell", "[LIST] did not survive the meeting", "[LIST] went down", "[LIST] was dealt with" }
TS.FINAL_GENERIC = { "At the end of it all, [FINAL] made a final stand, and lost.", "[FINAL] was the last to challenge them." }
