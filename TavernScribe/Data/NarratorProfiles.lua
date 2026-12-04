-- TavernScribe: who each narrator really is, from their actual quests.
-- A narrator judges the run by what THEY care about, not just by whether the last boss fell:
--   focus     bosses they care about (part of the name). (mode is kept for reference only)
--   verdict   good / some / none: all / some / none of their focus fell (no focus: finished / partial / nothing)
--   open      first words.   bosses    their own line when a focus boss falls (replaces the dungeon's beat)
--   deaths    none / some.   wipes     when the whole company fell
--   stat      the number they notice: { key = "heal" | "dmg" | "taken" | "kicks" | "dispels" | "consum", lines }
--   sign      last words.    titles    by verdict
--   tones     how they lean. serious = true: never reaches for the jokes
--   threads   bias on which running thread they'd follow (multiplier)
--   verify    what was checked (assoc = belongs to this dungeon, objective, dialogue = quest text read,
--             lore, forever = applies to Forever) and the pages it was checked against
--   pending   = true: not enough verified to speak in their own voice yet (the innkeeper tells it instead)
--   dungeon   per-dungeon overrides for narrators tied to more than one dungeon
-- Lines are TavernScribe's own writing in the narrator's voice; none are quotes. Narrators recount; they
-- never claim to have handed the player a quest, given a reward, or seen anything the scribe didn't record.
local ADDON, TS = ...
local W = "https://warcraft.wiki.gg/wiki/"

TS.PROFILES = {
    ------------------------------------------------------------------
    gryshka = {
        tones = { "comedic", "celebratory", "reflective" },
        open = { "Sit. Eat first. Then tell me about [D].", "Lay your axe by the fire. [COUNT] of them went into [D], and here's how it went.",
                 "Every night somebody comes in here with a story about [D]. Tonight it's [COUNT] of them." },
        verdict = { good = { "And they came back through my door, which is the only ending I care about.", "[FINAL] is done for. Good. Now somebody order something." },
                    some = { "They didn't finish it. They came back, though. I'll take that trade every time." },
                    none = { "Nothing much fell. Everyone came back to tell it. Some nights that's the whole tale." } },
        deaths = { none = { "Nobody fell. Not once. I've poured a lot of drinks for a lot of heroes, and that's rarer than you'd think." },
                   some = { "[DEATHS], and they still walked back in here on their own feet. That's the part that matters." } },
        wipes = { "The whole lot of them went down [TIMES]. They got up. That's what I like about this crowd." },
        sign = { "~ Gryshka wiped down the bar. \"Drink up. Another tale for the wall.\"", "\"That's the tale,\" said Gryshka. \"Now eat something.\"" },
        verify = { assoc = "innkeeper (fallback)", lore = "verified", src = { W .. "Innkeeper_Gryshka" } },
    },

    ------------------------------------------------------------------ Ragefire Chasm / Blackrock Depths
    thrall = {
        tones = { "heroic", "reflective", "solemn" }, serious = true,
        threads = { shield = 1.3, patience = 1.3, regular = 0.4 },
        open = { "There are enemies who march at our gates, and enemies who hide beneath our feet. [COUNT] went into [D] to face the second kind." },
        deaths = { none = { "Every one of them came back. A leader can ask for nothing better." },
                   some = { "[DEATHS] along the way. I do not count that lightly. Neither should they." } },
        wipes = { "They were overcome [TIMES], and still they rose and returned to it together. There is a strength in that no weapon gives." },
        sign = { "Lok'tar ogar. Rest well. There will be other battles.", "The Horde is stronger for this day. Remember it." },
        dungeon = {
            ["Ragefire Chasm"] = {
                focus = { bosses = { "Bazzalan", "Jergosh" }, mode = "all" },
                verdict = { good = { "Bazzalan and Jergosh are dead. The Searing Blade has lost its voice beneath Orgrimmar. Whoever whispered to them will have to find new mouths." },
                            some = { "One of the Searing Blade's leaders is dead. The other is not. Half a cure still leaves the wound open." },
                            none = { "The Searing Blade's leaders still live beneath our city. That is not a thing I can ignore for long." } },
                bosses = { Bazzalan = { "Bazzalan, who served the Searing Blade in the dark, was found and ended" },
                           Jergosh = { "Jergosh the Invoker would invoke nothing more for the Shadow Council" } },
                titles = { good = { "Beneath Our Own Streets", "The Hidden Enemy" }, some = { "Half a Cure" }, none = { "Whispers Under Orgrimmar" } },
            },
            ["Blackrock Depths"] = {
                focus = { bosses = { "Thaurissan" }, mode = "all" },
                open = { "Thaurissan rules the Dark Iron through fire and chains. [COUNT] went into [D] to break both." },
                verdict = { good = { "The emperor is dead. The whole Dark Iron kingdom will feel the blow, and the Horde will remember who struck it." },
                            some = { "Thaurissan still sits his throne. The Dark Iron have been hurt. They have not been broken." },
                            progress = { "The company wounded his empire, not conquered it. Thaurissan still sits his throne, and there will be another day." },
                            none = { "The Dark Iron are untouched, and Thaurissan still sits his throne. That will not last forever." } },
                bosses = { Thaurissan = { "In the Imperial Seat, Emperor Dagran Thaurissan fell, and an empire built on chains lost its master" } },
                titles = { good = { "Fire and Chains", "The Emperor Falls" }, some = { "The Throne Still Stands" }, none = { "Beneath the Mountain" } },
            },
        },
        verify = { assoc = "verified", objective = "verified", dialogue = "verified (RFC chain, BRD description)", lore = "verified", forever = "Classic quests present",
                   src = { W .. "Hidden_Enemies", W .. "Neeru_Fireblade", W .. "The_Royal_Rescue", W .. "Thrall" } },
    },

    neeru = {
        tones = { "celebratory" }, -- sincere on the surface. The reader supplies the irony.
        focus = { bosses = { "Taragaman" }, mode = "all" },
        open = { "The Warchief has so many concerns. How fortunate that capable adventurers take an interest in the trouble beneath our streets. [COUNT] of them went into [D].",
                 "Such dedication to the Horde deserves recognition. [COUNT] went into [D], and I take the greatest interest in such things." },
        verdict = { good = { "Taragaman is dead. A most satisfactory result. There is no need to trouble the Warchief with every little detail. I shall tell him myself.",
                             "Taragaman's heart is still. The Warchief will be pleased, and I shall speak very highly of them all." },
                    some = { "They did not reach Taragaman. A pity. Still, they tried, and trying is so important. I shall mention that to the Warchief." },
                    none = { "The chasm kept its secrets this time. These things take patience. I have a great deal of patience." } },
        bosses = { Taragaman = { "Taragaman the Hungerer, the demon the Warchief most wished removed, was removed" },
                   Bazzalan = { "Even Bazzalan fell. The Warchief will be glad to hear it, I'm sure" } },
        deaths = { none = { "And not one of them lost. Remarkable. Truly remarkable." }, some = { "[DEATHS], sadly. The chasm is a dangerous place for the unprepared." } },
        sign = { "Such fine servants of the Horde. I will remember every one of their names.", "Splendid work. Splendid. Do come and see me again." },
        titles = { good = { "A Most Satisfactory Result", "Splendid Work" }, some = { "So Very Close" }, none = { "Patience" } },
        verify = { assoc = "verified", objective = "verified", dialogue = "verified", lore = "verified (secret Burning Blade leader)", forever = "Classic quest present",
                   src = { W .. "Slaying_the_Beast", W .. "Neeru_Fireblade" } },
    },

    rahauro = {
        tones = { "solemn", "reflective" }, serious = true,
        focus = { bosses = { "Oggleflint", "Taragaman", "Jergosh", "Bazzalan" }, mode = "any" },
        open = { "Magatha does not forgive the murder of envoys. The troggs of [D] killed hers. [COUNT] adventurers went below to answer for it." },
        verdict = { good = { "The creatures beneath Orgrimmar are fewer now, and will find the way to the surface harder. Where they came from is a question for another day." },
                    some = { "The troggs are fewer, if not finished. Magatha will want to know how much remains." },
                    none = { "The chasm is as it was. Magatha will not be pleased. I will tell her plainly all the same." } },
        deaths = { none = { "None were lost. I will tell Magatha that first." }, some = { "[DEATHS] among them. I will record that, as she would want." } },
        sign = { "I will report to Magatha. She will want to know how well it was done.", "It is done, as far as it was done. I will see it recorded." },
        verify = { assoc = "verified", objective = "verified", dialogue = "verified", lore = "verified", forever = "Classic quest present",
                   src = { W .. "Testing_an_Enemy%27s_Strength", W .. "Rahauro" } },
    },

    ------------------------------------------------------------------ Wailing Caverns / Blackmaw Hold
    nara = {
        tones = { "mystical", "solemn", "celebratory" }, serious = true,
        threads = { patience = 1.5, cleanser = 1.3, regular = 0.3 },
        dungeon = {
            ["Wailing Caverns"] = {
                focus = { bosses = { "Cobrahn", "Anacondra", "Pythas", "Serpentis" }, mode = "all" },
                open = { "I dreamed of the Druids of the Fang before anyone went down to face them. Noble healers once, lost now to their own visions. [COUNT] went into [D]." },
                verdict = { good = { "All four leaders of the Fang have fallen. What they meant to make of the Barrens will not come to pass. The land may heal now, slowly, as land does." },
                            some = { "Some of the Fang's leaders fell. Not all. Their visions still reach out from those caverns." },
                            none = { "The Fang's leaders still dream their twisted dream. The Barrens wait, as they have waited." } },
                bosses = { Cobrahn = { "Lord Cobrahn, who once healed, fell in the shape he had twisted himself into" },
                           Anacondra = { "Lady Anacondra, first among them, gave up her dream" },
                           Pythas = { "Lord Pythas fell, and his part of the nightmare with him" },
                           Serpentis = { "Lord Serpentis dreamed no more" } },
                titles = { good = { "The Fang's Last Dream", "Four Dreams Ended" }, some = { "Half a Waking" }, none = { "The Dream Goes On" } },
            },
            ["Blackmaw Hold"] = {
                open = { "Nordrassil's youngest roots grow deep beneath the earth, near [D]. Few have seen them. [COUNT] went in." },
                verdict = { good = { "The hold's last guardian has fallen. Whatever grows down there now grows a little freer." },
                            some = { "They did not reach the end of it. The roots will keep. Roots are patient." },
                            none = { "The hold kept its secrets, and its roots with them. Another time." } },
            },
        },
        deaths = { none = { "Not one of them fell. Even in that place, something watched over them." }, some = { "[DEATHS] among them. Every one is felt, by me if by no one else." } },
        stat = { key = "heal", lines = { "[P] gave back [N] in healing. Of all the things done down there, that is the one the land would thank." } },
        sign = { "Thank you. For me, and for the land, which cannot say it.", "Go and rest. Dream gently, if you can." },
        verify = { assoc = "verified (WC; Blackmaw turn-in)", objective = "verified", dialogue = "verified (Leaders of the Fang)", lore = "verified", forever = "Classic WC quest present; Blackmaw is Forever",
                   src = { W .. "Leaders_of_the_Fang", W .. "Nara_Wildmane", "https://www.wowhead.com/forever/quest=92344" } },
    },

    nalpak = {
        tones = { "mystical", "reflective", "solemn" }, serious = true,
        threads = { patience = 1.4, cleanser = 1.4, regular = 0.4 },
        focus = { bosses = { "Mutanus" }, mode = "all" },
        open = { "I have stayed in these caverns longer than I can count, among the beasts my friends became. [COUNT] came to [D]." },
        verdict = { good = { "When Mutanus fell, the nightmare lost its grip on Naralex. I have waited a long time for that. Thank you." },
                    some = { "The deviate beasts are fewer. Every one that falls is one less wound in the earth. Naralex still sleeps." },
                    none = { "The caverns are as they were. I will stay. Someone must." } },
        bosses = { Mutanus = { "Mutanus the Devourer rose out of the nightmare, and was cast down" } },
        deaths = { none = { "None of them fell. In this place, that is a mercy." }, some = { "[DEATHS] among them. The caverns take what they can." } },
        sign = { "Our only hope is to make something good from a bad situation. Today, something good was made.", "Go well. And come back, if the caverns call you." },
        titles = { good = { "The Dreamer Wakes" }, some = { "One Less Wound" }, none = { "The Long Watch" } },
        verify = { assoc = "verified", objective = "verified (retail Deviate Hides)", dialogue = "retail only: Classic/Forever text not read", lore = "verified", forever = "assumed",
                   src = { W .. "Nalpak", W .. "Deviate_Hides" } },
    },

    ------------------------------------------------------------------ Shadowfang Keep
    hadrec = {
        tones = { "gritty", "solemn" }, serious = true,
        threads = { shield = 1.3, regular = 0.3 },
        focus = { bosses = { "Arugal" }, mode = "all" },
        open = { "Shadowfang Keep has swallowed good deathstalkers before. [COUNT] more went into [D]." },
        verdict = { good = { "Arugal is dead. The assault on the keep is no longer a question of if. Write it into the report." },
                    some = { "They came back with the keep's master still alive. It will go into the report as it is." },
                    none = { "Little to report. The keep stands, and so does its master." } },
        deaths = { none = { "All of them returned. I have sent reports with fewer names than that. I am rarely so pleased to be wrong." },
                   some = { "[DEATHS]. Write them down. The Forsaken remember their losses." } },
        wipes = { "The whole company fell [TIMES]. They got back up and went in again. That goes in the report too." },
        sign = { "Dismissed.", "The report is filed. The Dark Lady will have it by morning." },
        titles = { good = { "Report from Shadowfang" }, some = { "An Incomplete Report" }, none = { "Nothing to Report" } },
        verify = { assoc = "verified", objective = "verified", dialogue = "verified", lore = "partial (wiki says little)", forever = "Classic quest present",
                   src = { W .. "Deathstalkers_in_Shadowfang", W .. "High_Executor_Hadrec" } },
    },

    dalar = {
        tones = { "solemn", "gritty" }, serious = true,
        focus = { bosses = { "Arugal" }, mode = "all" },
        open = { "Arugal called the worgen into this world and called it research. I have a different word for it. [COUNT] went into [D]." },
        verdict = { good = { "Arugal is dead, as his crimes deserved. The Dark Lady's claim on Silverpine is stronger for it.",
                             "The vile wizard is dead. I find I take more pleasure in that than a scholar should." },
                    progress = { "They turned back before the archmage fell. The keep still has its master, and I still have my grudge." },
                    some = { "They turned back before the archmage fell. The keep still has its master, and I still have my grudge." },
                    none = { "Arugal's magic is untouched. A pity. It will keep until someone more capable arrives." } },
        bosses = { Arugal = { "At the top of the keep, Archmage Arugal, who had made his madness everyone's problem, met the end his work deserved" } },
        sign = { "Dalaran never listened to me. The Dark Lady does. Remember that." },
        titles = { good = { "The Wizard's End", "Arugal's Folly, Concluded" }, some = { "The Archmage Remains" }, none = { "A Scholar's Grudge" } },
        verify = { assoc = "verified", objective = "verified", dialogue = "verified", lore = "verified (former Kirin Tor)", forever = "Classic quest present",
                   src = { W .. "Arugal_Must_Die", W .. "Dalar_Dawnweaver" } },
    },

    ------------------------------------------------------------------ Blackfathom Deeps
    jeneu = {
        tones = { "mystical", "heroic" }, serious = true,
        focus = { bosses = { "Kelris", "Aku" }, mode = "any" },
        open = { "The elements speak, and in [D] they were crying out. The Twilight's Hammer has made the Moonshrine Ruins its own. [COUNT] answered." },
        verdict = { good = { "The Twilight's Hammer lost ground in the deeps. The water will be calmer for it, and the Earthen Ring will hear what you did." },
                    some = { "The cult was struck, not driven out. If left unchecked, the deeps will be theirs for good. We are not finished." },
                    none = { "The cult holds the ruins still. The elements will keep crying out until someone answers them properly." } },
        bosses = { Kelris = { "Twilight Lord Kelris, who led the cult's rites, was silenced" } },
        deaths = { none = { "None fell. The elements were kind." }, some = { "[DEATHS] among them. The water does not give back easily." } },
        sign = { "For the Horde, and for the elements both. Go in peace.", "The Earthen Ring will remember this." },
        titles = { good = { "The Water Grows Calm" }, some = { "The Cult Remains" }, none = { "Crying Waters" } },
        verify = { assoc = "verified", objective = "verified", dialogue = "verified (Classic)", lore = "verified (Earthen Ring)", forever = "Classic quest present",
                   src = { W .. "Amongst_the_Ruins_(Classic)", W .. "Je%27neu_Sancrea" } },
    },

    ------------------------------------------------------------------ Gnomeregan
    nogg = {
        tones = { "comedic", "gritty" },
        focus = { bosses = { "Thermaplugg" }, mode = "all" },
        open = { "Gnomes build a city full of genius, then flood it with poison. [COUNT] went into [D] where the genius is." },
        verdict = { good = { "Thermaplugg's down. Whatever he was guarding is somebody's to take now. Good. His engineering was the only thing in there worth keeping." },
                    some = { "They didn't get to Thermaplugg. Everything worth having is near him. Of course it is." },
                    none = { "Nothing came of it. Not a bolt. Do you know what my time costs?" } },
        deaths = { none = { "Nobody broke. Machines break all the time. You don't." }, some = { "[DEATHS]? Fine, fine. Things break. You fix 'em and keep going." } },
        stat = { key = "dmg", lines = { "[P] did [N] damage. That's what I call output." } },
        sign = { "Now get out of my shop. If there were just a few more hours in the day...", "Back to work. Somebody has to build better than a gnome." },
        titles = { good = { "The Mekgineer's Safe", "Better Than a Shredder" }, some = { "So Close to the Good Stuff" }, none = { "Wasted Afternoon" } },
        verify = { assoc = "verified", objective = "verified", dialogue = "verified", lore = "verified", forever = "Classic quest present",
                   src = { W .. "Rig_Wars", W .. "Nogg" } },
    },

    ------------------------------------------------------------------ Razorfen Kraul
    stonespire = {
        tones = { "solemn", "gritty", "reflective" }, serious = true,
        threads = { regular = 0.2 },
        focus = { bosses = { "Charlga" }, mode = "all" },
        open = { "My people walked the southern Barrens when that land was holy. The quilboar drove us from it. I am too old to go myself now. [COUNT] went into [D]." },
        verdict = { good = { "Charlga Razorflank is dead. Let the Razorfen learn what it is to lose what they hold dear. Perhaps now I can find some peace." },
                    some = { "Charlga still lives. The old wound stays open another season." },
                    none = { "The Kraul stands, and the crone with it. I have waited this long. I can wait longer. I would rather not." } },
        bosses = { Charlga = { "Deep in the thorns, Charlga Razorflank, the crone who raised an army on stolen land, fell" } },
        deaths = { none = { "All of them came back. Good. The quilboar have taken enough from the tauren." }, some = { "[DEATHS] among them. The quilboar always take something." } },
        sign = { "Thank you. Go now. I would sit with this a while." },
        titles = { good = { "A Debt Paid in the Thorns", "Peace for the Stonespire" }, some = { "The Old Wound" }, none = { "Land That Was Holy" } },
        verify = { assoc = "verified", objective = "verified", dialogue = "verified", lore = "verified", forever = "Classic quest present",
                   src = { W .. "A_Vengeful_Fate", W .. "Auld_Stonespire" } },
    },

    ------------------------------------------------------------------ Scarlet Monastery
    varimathras = {
        tones = { "gritty", "comedic" },
        focus = { bosses = { "Whitemane", "Mograine", "Herod", "Loksey" }, mode = "all" },
        open = { "The Crusade crawls over Tirisfal like red ants. [COUNT] went into [D] to step on the largest.", "How will this benefit me? Let us see. [COUNT] went into [D]." },
        verdict = { good = { "All of the Crusade's leaders are dead. Adequate. The Dark Lady will be told you were useful. Do not let it go to your heads." },
                    some = { "Some of the Crusade's leaders are dead. Some are not. Half of a task is not a task. It is an excuse." },
                    none = { "The Crusade's leaders are untouched. I am, however, accustomed to disappointment." } },
        deaths = { none = { "None of you died. Efficient. I approve of efficiency." }, some = { "You lost [DEATHS] to zealots. I expected better. Not much better." } },
        wipes = { "The entire company was slaughtered [TIMES]. By humans. Let that sink in." },
        stat = { key = "dmg", lines = { "[P] did the most killing, [N] damage of it. The others may learn something." } },
        sign = { "Now begone.", "I'm always on the winning side. Today, so were you." },
        titles = { good = { "Adequate", "Red Ants" }, some = { "Half a Task" }, none = { "Accustomed to Disappointment" } },
        verify = { assoc = "verified", objective = "verified", dialogue = "verified (Classic)", lore = "verified", forever = "Classic quest present",
                   src = { W .. "Into_The_Scarlet_Monastery_(Classic)", W .. "Varimathras" } },
    },

    ------------------------------------------------------------------ Razorfen Downs
    brownell = {
        tones = { "solemn", "gritty" }, serious = true,
        focus = { bosses = { "Amnennar" }, mode = "all" },
        open = { "The quilboar of [D] bound themselves to the Scourge through a lich. The Scourge does not need more soldiers. [COUNT] went to deny it these." },
        verdict = { good = { "Amnennar served the Lich King faithfully. Faithfulness to a Lich King ends one way, and now it has." },
                    progress = { "The Coldbringer still stands, and every day he stands the Scourge grows. They did what they could." },
                    some = { "The Coldbringer still stands, and every day he stands the Scourge grows. They did what they could." },
                    none = { "The Coldbringer is untouched. The Downs belong to the Scourge a while longer." } },
        deaths = { none = { "None fell to the cold. Good." }, some = { "[DEATHS]. Be glad the Scourge did not keep any of them." } },
        sign = { "Of the utmost importance. Remember that, the next time someone asks why it was worth it." },
        titles = { good = { "The Lich's Loyalty", "The Cold Ends" }, some = { "The Coldbringer Stands" }, none = { "Cold Ground" } },
        verify = { assoc = "verified", objective = "verified", dialogue = "verified", lore = "partial", forever = "Classic quest present",
                   src = { W .. "Bring_the_End" } },
    },

    ------------------------------------------------------------------ Uldaman
    mossmeld = {
        tones = { "comedic", "celebratory" },
        open = { "Folks go to [D] for titan secrets. I'm more interested in what grows down there. [COUNT] went in, mushrooms or no mushrooms." },
        verdict = { good = { "Archaedas, though! Big fella. Glad he's somebody else's problem now, you betcha." },
                    some = { "They didn't get to the bottom of it. Bottom's where the interesting stuff grows. Next time." },
                    none = { "Didn't get far. That's alright. Uldaman's been there a while. It'll keep." } },
        deaths = { none = { "Not a single one of 'em fell, and that's the best kind of study there is." }, some = { "[DEATHS], but they came out. Mind the spores next time." } },
        stat = { key = "consum", lines = { "[P] went through [N] potions and such. A fella who appreciates a good brew. I like that." } },
        sign = { "Now if you'll excuse me, I've got some studyin' to do.", "Come back anytime. Bring anything that glows." },
        titles = { good = { "Below the Badlands" }, some = { "Where the Good Stuff Grows" }, none = { "Mind the Spores" } },
        verify = { assoc = "verified", objective = "verified", dialogue = "verified", lore = "partial", forever = "Classic quest present",
                   src = { W .. "Uldaman_Reagent_Run", W .. "Jarkal_Mossmeld" } },
    },

    ------------------------------------------------------------------ Zul'Farrak
    tranrek = {
        tones = { "comedic" },
        focus = { bosses = { "Ukorz" }, mode = "all" },
        open = { "Trolls, sand, and a pyramid full of opportunity. [COUNT] investors went into [D]." },
        verdict = { good = { "Chief Ukorz is out of business. Terrible for him. Wonderful for the market." },
                    some = { "They didn't close the deal at the top. A delay. Delays are just profits that haven't arrived yet." },
                    none = { "Some small returns, nothing at the top. Happens. The desert's not going anywhere." } },
        deaths = { none = { "Nobody lost. That's what I call a sound investment." }, some = { "[DEATHS]. Costs of doing business, friend." } },
        sign = { "Pleasure doing business. Tell my cousin Krazek I said hello.", "Come back anytime. Bring shells." },
        titles = { good = { "Out of Business", "A Sound Investment" }, some = { "Deal Pending" }, none = { "A Slow Quarter" } },
        verify = { assoc = "verified", objective = "verified", dialogue = "verified", lore = "partial", forever = "Classic quest present",
                   src = { W .. "Scarab_Shells", W .. "Tran%27rek" } },
    },

    ------------------------------------------------------------------ Maraudon
    vark = {
        tones = { "reflective", "mystical", "solemn" }, serious = true,
        threads = { patience = 1.3, cleanser = 1.5, regular = 0.3 },
        focus = { bosses = { "Vyletongue" }, mode = "all" },
        open = { "Things should grow in [D]. The satyr Vyletongue made sure they couldn't. [COUNT] went down to argue the point." },
        verdict = { good = { "Vyletongue has fallen. Corruption does not leave with its master, but the vines will have a chance now. There is reason to hope." },
                    some = { "The satyr still holds the vines. Work like this rarely finishes in a day." },
                    none = { "Vyletongue's hold is as strong as ever. I won't pretend otherwise. We'll try again." } },
        bosses = { Vyletongue = { "Lord Vyletongue, who had poisoned the caverns' growing things, said his last word" },
                   Noxxion = { "Noxxion, the corruption given a body, was poured back into the mire" } },
        deaths = { none = { "Nobody fell. I'm grateful for that." }, some = { "[DEATHS] among them. Maraudon doesn't give anything freely." } },
        stat = { key = "dispels", lines = { "[P] cleansed [N] poisons and sicknesses down there. That's healing work, the same as I do for the vines." } },
        sign = { "Thank you. The vines can't say it, so I will.", "Go rest. I'll be here, tending what's left." },
        titles = { good = { "Room to Grow", "The Satyr's Fall" }, some = { "The Vines Still Wait" }, none = { "Corruption Holds" } },
        verify = { assoc = "verified", objective = "verified", dialogue = "verified", lore = "partial", forever = "Classic quest present",
                   src = { W .. "Vyletongue_Corruption_(Horde)", W .. "Vark_Battlescar" } },
    },

    uthelnay = {
        tones = { "gritty", "comedic" },
        open = { "Holy place, de centaur say. Holy places be havin' de best crystals. [COUNT] went into [D]." },
        verdict = { good = { "Ya went all de way down. Good. Most don't get dat far." },
                    some = { "Not every trip needs de deepest chamber. Depends what ya went lookin' for." },
                    none = { "Not much to show for it. De crystals be patient. Uthel'nay be less patient." } },
        deaths = { none = { "Nobody fell. Ya brought friends. Smart." }, some = { "[DEATHS]? Told ya it be dangerous. Ya brought friends. Still cost ya." } },
        sign = { "Now go. Uthel'nay got studyin' to do.", "Off wit' ya. Uthel'nay be busy." },
        titles = { good = { "De Good Stuff" }, some = { "Depends What Ya Want" }, none = { "Patient Crystals" } },
        verify = { assoc = "verified", objective = "verified", dialogue = "verified", lore = "partial", forever = "Classic quest present",
                   src = { W .. "Shadowshard_Fragments", W .. "Uthel%27nay" } },
    },

    cavindra = {
        tones = { "solemn", "mystical", "reflective" }, serious = true,
        threads = { regular = 0.2, patience = 1.3 },
        focus = { bosses = { "Celebras" }, mode = "all" },
        open = { "My brother is somewhere in [D], and he is not himself. [COUNT] went in.", "Since I woke from the nightmare, I have thought of nothing but my brother. [COUNT] went into [D]." },
        verdict = { good = { "They reached my brother. His cursed form has fallen. Whatever else waits in those caverns, that alone was worth the journey." },
                    some = { "They reached him." },
                    none = { "They did not reach him. He wanders still. I will wait. I have learned how." } },
        bosses = { Celebras = { "the cursed form of Celebras, son of Cenarius and brother to the dryad who waits outside, fell" } },
        deaths = { none = { "None of them fell. Maraudon is not always so gentle." }, some = { "[DEATHS] among them. I am sorry for that." } },
        sign = { "Thank you. You cannot know what it means.", "Go gently. These caverns were beautiful once." },
        titles = { good = { "A Brother Released", "Celebras" }, some = { "A Brother Released" }, none = { "He Wanders Still" } },
        verify = { assoc = "verified", objective = "verified", dialogue = "verified", lore = "verified", forever = "Classic quest present",
                   src = { W .. "Legends_of_Maraudon" } },
    },

    ------------------------------------------------------------------ The Temple of Atal'Hakkar
    felzerul = {
        tones = { "gritty", "heroic" }, serious = true,
        focus = { bosses = { "Jammal", "Eranikus" }, mode = "any" },
        open = { "The Warchief charged me with watching their temple, and I have watched long enough to wonder how much blood eternity demands. [COUNT] descended beneath the swamp." },
        verdict = { good = { "The Atal'ai lost ground today. Whether their ritual lost ground too, time will tell. I will keep watching." },
                    some = { "The Atal'ai were hurt, not stopped. I'll keep my eyes on the temple." },
                    none = { "The Atal'ai are untouched. I'll report that to Orgrimmar as it is." } },
        bosses = { Jammal = { "Jammal'an the Prophet, who preached Hakkar's return, preached no more" } },
        deaths = { none = { "None lost. Good." }, some = { "[DEATHS]. The swamp takes its share." } },
        sign = { "A champion of the Horde doesn't need to win every fight. Only the ones that matter.", "Orgrimmar will hear of it." },
        titles = { good = { "The Prophet Silenced" }, some = { "Still Watching" }, none = { "Swamp of Sorrows" } },
        verify = { assoc = "verified", objective = "verified", dialogue = "verified", lore = "partial", forever = "Classic quest present",
                   src = { W .. "The_Temple_of_Atal%27Hakkar_(quest)", W .. "Fel%27zerul" } },
    },

    ------------------------------------------------------------------ Blackrock Depths
    galamav = {
        tones = { "gritty", "heroic" }, serious = true,
        threads = { kicker = 1.5, shield = 1.2 },
        focus = { bosses = { "Angerforge", "Thaurissan", "Argelmach", "Incendius" }, mode = "any" },
        open = { "We were losing this war. I won't pretend otherwise. [COUNT] went into [D] to change that." },
        verdict = { good = { "Their commanders are down. Soldiers without commanders are just a crowd." },
                    some = { "Some of their leaders fell. Enough to matter? We'll know in a week." },
                    none = { "Their commanders are untouched. Remember this one carefully. We'll need to do better." } },
        deaths = { none = { "No losses. That's how you turn a war." }, some = { "It cost [DEATHS]. Wars do." } },
        wipes = { "Thrown back [TIMES]. Remember the failures as carefully as the success. That's where the lessons are." },
        stat = { key = "kicks", lines = { "[P] stopped [N] spells before they landed. In this war, that's how battles are won." } },
        sign = { "Rest. Then we plan the next one.", "The war goes on. A little more in our favor." },
        titles = { good = { "Turning the Tide" }, some = { "A Week Will Tell" }, none = { "Losing Ground" } },
        verify = { assoc = "verified", objective = "verified", dialogue = "verified", lore = "partial", forever = "Classic quest present",
                   src = { W .. "Infiltrating_Shadowforge_City", W .. "Galamav_the_Marksman" } },
    },

    ------------------------------------------------------------------ Blackrock Spire
    goretooth = {
        tones = { "heroic", "gritty" },
        threads = { regular = 0.5, shield = 1.3 },
        focus = { bosses = { "Omokk", "Voone", "Wyrmthalak" }, mode = "all" },
        open = { "Three names on my list: Omokk, Voone, Wyrmthalak. [COUNT] went into [D] to cross them off." },
        verdict = { good = { "Omokk, Voone and Wyrmthalak are dead. They went in for honor or oblivion. They will not be forgotten. That is all." },
                    some = { "Some names crossed off, some not. The Horde does not sing about unfinished lists." },
                    none = { "Not one name crossed off. Fail and be forgotten. Try again before I forget you." } },
        bosses = { Omokk = { "Highlord Omokk, first name on the list, was crossed off" }, Voone = { "War Master Voone, second name on the list, was crossed off" },
                   Wyrmthalak = { "Overlord Wyrmthalak, last name on the list, fell before his own gates" } },
        deaths = { none = { "Not one of them fell. Good soldiers." }, some = { "[DEATHS]. There are worse ways to die than in the Spire." } },
        wipes = { "Defeat offered them [N] chances to be forgotten. They refused." },
        sign = { "~ Goretooth gave a short salute, and that was the end of it.", "Dismissed." },
        titles = { good = { "Three Names", "The List Is Done" }, some = { "An Unfinished List" }, none = { "Honor or Oblivion" } },
        verify = { assoc = "verified", objective = "verified", dialogue = "verified", lore = "verified", forever = "Classic quest present",
                   src = { W .. "Warlord%27s_Command", W .. "Warlord_Goretooth" } },
    },

    ------------------------------------------------------------------ Scholomance
    derrington = {
        tones = { "gritty", "solemn" }, serious = true,
        focus = { bosses = { "Gandling" }, mode = "all" },
        open = { "Every day the Scourge studies in that school, the Bulwark gets harder to hold. [COUNT] went into [D]." },
        verdict = { good = { "Gandling's dead. The Bulwark breathes easier. Not much. Some." },
                    progress = { "Gandling still teaches. They closed a few classrooms. It'll have to do." },
                    some = { "Gandling still teaches. They closed a few classrooms. It'll have to do." },
                    none = { "The school's untouched. We hold the line anyway. That's the job." } },
        deaths = { none = { "Nobody lost. Good." }, some = { "[DEATHS]. We count our losses and we hold the line." } },
        sign = { "Back to the line.", "Politics can wait. The Scourge won't." },
        titles = { good = { "Class Dismissed" }, some = { "A Few Classrooms Fewer" }, none = { "Holding the Line" } },
        verify = { assoc = "verified", objective = "verified", dialogue = "verified", lore = "partial", forever = "Classic quest present",
                   src = { W .. "Scholomance_(Horde)", W .. "High_Executor_Derrington" } },
    },

    dithers = {
        tones = { "comedic", "reflective" },
        threads = { cleanser = 1.3 },
        focus = { bosses = { "Gandling" }, mode = "all" },
        open = { "Scholomance. Dreadful place. Marvellous reagents. [COUNT] went into [D]." },
        verdict = { good = { "Gandling's gone! A remarkable result. I do hope someone thought to collect a few samples on the way." },
                    some = { "Not all the way in? Never mind, never mind. This task was never going to be easy." },
                    none = { "Back already? Well. It is a difficult school. The entrance exam is the worst part." } },
        deaths = { none = { "Not a single fatality! I wish all our potions did this well." }, some = { "[DEATHS]. Unfortunate. Fascinating, but unfortunate." } },
        stat = { key = "consum", lines = { "[P] alone went through [N] remedies! Now that's what I call a well-stocked expedition." } },
        sign = { "My knee aches. Either weather's coming, or someone's about to go back in.", "Do come back. And bring anything that bubbles." },
        titles = { good = { "Marvellous Reagents" }, some = { "The Entrance Exam" }, none = { "Not Easy" } },
        verify = { assoc = "verified", objective = "verified (receives Scholomance)", dialogue = "verified (completion text, gossip)", lore = "partial", forever = "Classic quests present",
                   src = { W .. "Scholomance_(Horde)", W .. "Apothecary_Dithers" } },
    },

    ------------------------------------------------------------------ Ruins of Lordaeron (Forever)
    kristof = {
        tones = { "gritty", "solemn" }, serious = true,
        focus = { bosses = { "Rath'mael" }, mode = "all" },
        open = { "The fog came over the old city, and the Scourge came with it. We did not have the luxury of waiting. [COUNT] went into [D]." },
        verdict = { good = { "Rath'mael is gone. Another will rise to take his place. They always do. Until then, their numbers thin." },
                    some = { "The fog still sits on the graveyard. Rath'mael with it. Not today, then." },
                    none = { "The necromancer still works in the fog. We'll go again." } },
        deaths = { none = { "None of them fell. Good." }, some = { "[DEATHS]. In Tirisfal, even the dead don't rest easy." } },
        sign = { "Back to the road. Someone will need directions.", "Dismissed." },
        titles = { good = { "The Fog Lifts" }, some = { "Fog on the Graveyard" }, none = { "No Luxury of Waiting" } },
        verify = { assoc = "verified", objective = "verified", dialogue = "verified", lore = "partial", forever = "Forever quest",
                   src = { W .. "The_Wrath_of_Rath%27mael", W .. "Deathguard_Kristof" } },
    },

    faranell = {
        tones = { "comedic", "gritty" },
        focus = { bosses = { "Baron" }, mode = "all" },
        dungeon = { ["Shaper's Terrace"] = { pending = true } },
        open = { "The ruins above our heads are full of fascinating specimens. [COUNT] went into [D]." },
        verdict = { good = { "Delicious. Truly. Do come back when you have more." },
                    some = { "Not everything came back that I hoped for. There is always another expedition." },
                    none = { "Nothing for my tables. How very disappointing." } },
        bosses = { Baron = { "The Baron, whose head has been sewn back on more times than anyone should count, lost it once more" } },
        deaths = { none = { "Not one death? How dull. Well done, I suppose." }, some = { "[DEATHS]! How refreshing. Most of my subjects only die once." } },
        sign = { "Now leave me. I have work." },
        titles = { good = { "Fascinating Specimens" }, some = { "Another Expedition" }, none = { "Empty Tables" } },
        verify = { assoc = "verified (Ruins); Shaper's Terrace partial", objective = "verified (Unending Torment)", dialogue = "verified (Unending Torment)", lore = "partial", forever = "Forever quests",
                   src = { W .. "Unending_Torment" } },
    },

    ------------------------------------------------------------------ Excavation Site (Forever)
    bashana = {
        tones = { "mystical", "reflective" }, serious = true,
        focus = { bosses = { "Relic Guardian" }, mode = "all" },
        open = { "The earth keeps old things a long time. Above Whelgar's dig, it has been keeping something very old. [COUNT] went into [D]." },
        verdict = { good = { "The guardian is still. Whatever it watched over, it watched well, and now it rests." },
                    some = { "The guardian still watches. Some things are not ready to be found." },
                    none = { "The dig kept its secrets. The earth is patient. So am I." } },
        deaths = { none = { "None fell. The spirits were kind." }, some = { "[DEATHS] among them. Old places are not gentle." } },
        sign = { "Go well. I feel there is more to learn from this place." },
        titles = { good = { "What the Earth Remembered" }, some = { "The Guardian Watches" }, none = { "Old Things" } },
        verify = { assoc = "verified (turn-in)", objective = "verified", dialogue = "verified", lore = "partial", forever = "Forever quest",
                   src = { W .. "Elder_Knowledge" } },
    },

    zaruk = {
        tones = { "gritty" }, serious = true,
        open = { "Whispers from the Wetlands about the Dragonmaw. I don't act on whispers. [COUNT] went into [D]." },
        verdict = { good = { "They came back. That is more than whispers usually do." },
                    some = { "Part of it confirmed. Part of it not. That's how it usually goes." },
                    none = { "Nothing confirmed. Back to listening." } },
        deaths = { none = { "Nobody lost. Quiet work." }, some = { "[DEATHS]. Not quiet enough." } },
        sign = { "Keep it quiet.", "That's all you need to know." },
        titles = { good = { "Whispers Beneath the Wetlands" }, some = { "Partly Confirmed" }, none = { "Only Whispers" } },
        verify = { assoc = "chain leading to the dungeon quest (Dragonmaw Rumors > Open the Maw)", objective = "verified", dialogue = "verified", lore = "none", forever = "Forever quest",
                   src = { W .. "Dragonmaw_Rumors" } },
    },

    borstan = {
        tones = { "comedic", "celebratory" },
        focus = { bosses = { "Shadetooth", "Saltspine" }, mode = "any" },
        open = { "Orgrimmar deserves better than village stew! There are thicket raptors in [D] the size of a wolf rider. [COUNT] went in." },
        verdict = { good = { "Raptors down! Do you know what a beast that size could do for a menu? Do you?" },
                    some = { "One raptor at least! It's a start. A good menu is built one dish at a time." },
                    none = { "No raptors? Village stew it is, then. Again." } },
        bosses = { Shadetooth = { "Shadetooth, a thicket raptor fit for a feast, went down" }, Saltspine = { "Saltspine went down, and somewhere in Orgrimmar a cook started dreaming" } },
        deaths = { none = { "Everyone came back hungry and whole! The best kind of customer." }, some = { "[DEATHS]! Eat something. You'll feel better." } },
        sign = { "Come by the Firepit. Bring your appetite.", "Orgrimmar will eat well. Eventually." },
        titles = { good = { "A Feast Fit for Orgrimmar" }, some = { "One Dish at a Time" }, none = { "Village Stew, Again" } },
        verify = { assoc = "verified", objective = "verified", dialogue = "verified", lore = "none", forever = "Forever quest",
                   src = { W .. "Changing_Tastes" } },
    },

    muln = { pending = true, verify = { assoc = "guides", objective = "not read", dialogue = "not read", forever = "Forever quests" } },

    ------------------------------------------------------------------ City of Dalaran (Forever)
    voidglare = {
        tones = { "gritty", "reflective" }, serious = true,
        focus = { bosses = { "Shade of the Archmage" }, mode = "all" },
        open = { "I came to Tarren Mill to study. Instead I keep finding reasons to look toward Dalaran. [COUNT] went into [D]." },
        verdict = { good = { "The source of the disruption has fallen. The Dark Lady's interests are served, and the Kirin Tor's too, incidentally." },
                    some = { "They did not reach the heart of it. The city's magic is still loose." },
                    none = { "Little came of it. Dalaran's troubles are its own, for now." } },
        deaths = { none = { "None lost. Good. I have enough to manage." }, some = { "[DEATHS]. Regrettable. I will note it." } },
        sign = { "Now, if you'll excuse me, I have research waiting." },
        titles = { good = { "Into the City" }, some = { "Loose Magic" }, none = { "Not Our Problem" } },
        verify = { assoc = "verified", objective = "verified (Prison Break In)", dialogue = "verified", lore = "partial; his view of the Kirin Tor is NOT stated", forever = "Forever quests",
                   src = { W .. "Prison_Break_In", "https://www.wowhead.com/forever/quest=93680/key-to-the-city" } },
    },

    melisara = {
        tones = { "gritty", "solemn" }, serious = true,
        focus = { bosses = { "Atrexis" }, mode = "all" },
        open = { "Dalaran can burn for all I care. Its grave knight is another matter. [COUNT] went into [D]." },
        verdict = { good = { "Atrexis is dead. Unfit to walk among the dead, so let him lie with them. Let the Kirin Tor wonder who did their work for them." },
                    some = { "The grave knight is dead. The rest of Dalaran's mess is Dalaran's." },
                    none = { "The grave knight still mocks us from their sewers. That will not stand." } },
        bosses = { Atrexis = { "Atrexis the Grave Knight, an insult to every one of the Forsaken, was put down where he hid" } },
        deaths = { none = { "None fell. Good." }, some = { "[DEATHS]. Death is not always the end. Ask any of the Forsaken." } },
        sign = { "The Dark Lady's reach is long. Remember that." },
        titles = { good = { "The Dark Lady's Reach" }, some = { "The Grave Knight Falls" }, none = { "An Insult Unanswered" } },
        verify = { assoc = "verified", objective = "verified", dialogue = "verified", lore = "none", forever = "Forever quest",
                   src = { W .. "The_Grave_Knight" } },
    },

    modera = { pending = true, verify = { assoc = "verified (both factions)", objective = "verified", dialogue = "Alliance description only", forever = "Forever quest",
               src = { W .. "Heart_of_Disruption" } } },

    ------------------------------------------------------------------ The Drowned City (Forever)
    kinweelay = { pending = true, verify = { assoc = "guides", objective = "guides", dialogue = "not read", forever = "Forever quests" } },
    krazek = { pending = true, verify = { assoc = "guides", objective = "not read", dialogue = "not read", forever = "Forever quest" } },

    ------------------------------------------------------------------ Krol'dok Stronghold (Forever)
    kromrosh = {
        tones = { "gritty", "heroic" },
        focus = { bosses = { "Mugg" }, mode = "all" },
        open = { "Most who went into those caves did not come out. The Twilight sacrificed ours. [COUNT] went into [D] to answer." },
        verdict = { good = { "Mugg is dead. Let the Twilight read that message. Lok'tar!" },
                    some = { "They hurt them. Mugg still lives. Not enough. Not yet." },
                    none = { "The stronghold stands. The Twilight laughs. Not for long." } },
        deaths = { none = { "All of them came back. The Twilight can't say the same." }, some = { "[DEATHS]. Ours fall. Theirs fall harder." } },
        sign = { "Lok'tar ogar!", "Let this serve as our message." },
        titles = { good = { "Our Message", "Lok'tar" }, some = { "Not Yet" }, none = { "The Twilight Laughs" } },
        verify = { assoc = "verified", objective = "verified", dialogue = "verified", lore = "none", forever = "Forever quest",
                   src = { W .. "Eye_of_Mugg" } },
    },
    dagrosh = { pending = true, verify = { assoc = "guides", objective = "not read", dialogue = "not read", forever = "Forever quest" } },
    trangul = { pending = true, verify = { assoc = "guides", objective = "not read", dialogue = "not read", forever = "Forever quest" } },

    ------------------------------------------------------------------ Alcaz Prison (Forever)
    eitrigg = {
        tones = { "solemn", "reflective", "heroic" }, serious = true,
        threads = { shield = 1.3, patience = 1.3, regular = 0.3 },
        open = { "The Kor'kron do not go silent. When they do, someone must go and find out why. [COUNT] went into [D]." },
        verdict = { good = { "The company made it through the prison. Now we must learn what can be learned." },
                    some = { "Not all the way through. Some answers, not all. That is how these things go." },
                    none = { "No answers yet. I am old. I have waited for answers before." } },
        deaths = { none = { "All [COUNT] came back. I have sent soldiers out and counted fewer returning. I know what this is worth." },
                   some = { "[DEATHS] among them, and every one walked out again. Not every soldier is so lucky." } },
        sign = { "Lok-tar. Rest, all of you.", "Go. Rest. I'll be here." },
        titles = { good = { "No Orc Left Behind" }, some = { "Some Answers" }, none = { "Waiting for Answers" } },
        dungeon = {
            ["Upper Blackrock Spire"] = {
                -- an old Blackrock warrior who left the clan; Eitrigg's Wisdom: "None know the workings of the Blackrock better than he"
                focus = { bosses = { "Rend" }, mode = "all" },
                open = { "I was Blackrock once. I know what waits in that Spire. [COUNT] went into [D]." },
                verdict = { good = { "Rend Blackhand is dead. The Dark Horde has lost its warchief. Good." },
                            some = { "Rend still lives. The Spire still stands. The work goes on." },
                            progress = { "Ground taken in the Spire. Rend still lives. That is for another day." },
                            none = { "Rend still lives. The Blackrock have not felt it yet." } },
                bosses = { Rend = { "Warchief Rend Blackhand fell, and the Dark Horde with him" } },
                titles = { good = { "The Warchief's Errand", "Rend's End" }, some = { "The Spire Still Stands" }, none = { "The Spire Stands" } },
            },
            ["Lower Blackrock Spire"] = {
                open = { "I was Blackrock once. I know what waits in that Spire. [COUNT] went into [D]." },
                verdict = { good = { "The lower Spire is cleared. The Blackrock will feel it." }, some = { "Ground taken in the Spire. Not all of it." },
                            none = { "The Spire was not moved. It will have to be." } },
            },
        },
        verify = { assoc = "chain to the dungeon quests (The Missing Kor'kron); Blackrock Spire via Eitrigg's Wisdom (Goretooth -> Eitrigg -> Thrall, For The Horde!)", objective = "verified", dialogue = "verified", lore = "verified", forever = "Forever quests (The Missing Kor'kron; Eitrigg's Wisdom)",
                   src = { W .. "The_Missing_Kor%27kron", W .. "Eitrigg%27s_Wisdom" } },
    },
    ulka = { pending = true, verify = { assoc = "guides", objective = "not read", dialogue = "not read", forever = "Forever quests" } },

    ------------------------------------------------------------------ Blackmaw Hold (Forever)
    rageroar = { pending = true, verify = { assoc = "guides", objective = "guides (head of Varrox Bleakhoof)", dialogue = "not read",
                 lore = "CONFLICT: are the Blackmaw victims of the corruption or part of it?", forever = "Forever quests" } },

    ------------------------------------------------------------------ Shaper's Terrace (Forever)
    mayena = {
        tones = { "reflective", "mystical", "celebratory" }, serious = true,
        focus = { bosses = { "Nanaya" }, mode = "all" },
        open = { "I have studied crystals for many years. I know very little of the place they come from. [COUNT] went into [D]." },
        verdict = { good = { "Nanaya has fallen. I wonder what the Terrace was, before it was a test. I have so much to learn." },
                    some = { "They did not reach the pillar. There is more up there than I understand. That is not new." },
                    none = { "The Terrace kept its secrets. I admit I am not surprised. I know so little of it." } },
        deaths = { none = { "None fell. I am glad." }, some = { "[DEATHS] among them. The Terrace's creatures are not gentle." } },
        sign = { "Thank you. I will begin my studies at once.", "Go well. I have years of work ahead, and I am glad of it." },
        titles = { good = { "What the Terrace Taught" }, some = { "So Much to Learn" }, none = { "Crystals and Questions" } },
        verify = { assoc = "verified", objective = "verified", dialogue = "verified", lore = "none", forever = "Forever quest",
                   src = { W .. "Crystalline_Elements" } },
    },
}
