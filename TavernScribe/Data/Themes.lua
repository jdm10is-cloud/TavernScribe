-- TavernScribe: what a tale is ABOUT. Each run gets one central theme, picked from what really
-- happened (a wipe, a first visit, a level-up, a shaman's wind...). The theme picks the title, adds a
-- line where the tale opens and where it closes, and decides how long the telling is:
--   anecdote  - a routine run: short and familiar
--   tale      - an ordinary expedition
--   chronicle - something worth the full telling
-- Tokens as in StoryParts ([P] is the theme's hero, when it has one). "!c " marks a joke line.
local ADDON, TS = ...

TS.THEMES = {
    perseverance = {
        titles = { "Down, and Up Again", "What [D] Cost Them", "Beaten, Not Broken", "The Price of Victory", "!c Getting Up Is a Skill" },
        open = { "This is not a tale about an easy road.", "Nothing about this one came cheap." },
        close = { "They paid for every step, and they kept walking. That is the whole of it.",
                  "Some victories are clean. This one was earned." },
    },
    discovery = {
        titles = { "First Steps in [D]", "New Ground", "What Waited in [D]", "Into [D]" },
        open = { "[LEAD] had never been down there before. That changed.", "Every place is strange the first time. This one was stranger than most." },
        close = { "It is known ground now. The next visit will be different.", "Now [LEAD] knows the way. That is worth something." },
    },
    growth = {
        titles = { "The Making of [P]", "[P] Grows Up", "A Level Wiser", "[P]'s Lesson" },
        open = { "Some go down there for treasure. [P] went in to grow, whether [HE] knew it or not." },
        close = { "[P] went in still learning. [P] came out a little less so.", "Every veteran starts somewhere. [P] started here." },
    },
    fellowship = {
        titles = { "[GUILD] Descends", "Old Friends, Old Habits", "Among Friends", "The Usual Company" },
        open = { "[GUILD] does not go anywhere alone, and this was no different." },
        close = { "Good company makes short work of long roads.", "They went in together and came out together. That is what a guild is for." },
    },
    routine = {
        titles = { "Another Night in [D]", "The Usual Route", "Same Time, Same Place", "!c [D], Again", "The Regular Run" },
    },
    hero = {}, -- per card, below
}

-- A standout deed makes its owner the hero of the tale. The card decides how it is told.
TS.HERO = {
    windfury = {
        titles = { "The Wind Answered", "[P] Calls the Wind", "Wind at Their Backs" },
        underground = { "The Wind Beneath the Stone" },
        close = { "When they tell this one, they will talk about the wind [P] called.",
                  "Steel won the day, but it was [P]'s wind that drove it." },
    },
    deathless = {
        titles = { "Not One Fell", "The Spirit Healer's Quiet Night", "Clean Through [D]" },
        close = { "Not one of them fell. Remember that, the next time someone says it can't be done cleanly." },
    },
    comeback = {
        titles = { "Down Twice", "The Comeback", "Not Down for Good" },
        close = { "Beaten, and beaten again, and still they won. Stories like that are why I keep listening." },
    },
    natural100 = {
        titles = { "One Hundred", "The Perfect Roll" },
        close = { "And somewhere in all of it, [P] rolled a perfect hundred. Some nights the dice are on your side." },
    },
    chain3 = { titles = { "The Relentless March", "No Rest in [D]" }, close = { "They never stopped to rest, and the place never had the chance to catch its breath either." } },
    chain4 = { titles = { "Tireless Vanguard", "No Rest in [D]" }, close = { "They never stopped to rest, and the place never had the chance to catch its breath either." } },
    chain5 = { titles = { "The Unending Crusade" }, close = { "They never stopped. I am not sure they have stopped yet." } },
    pull3 = { titles = { "The Gathering Storm", "Against the Many" }, close = { "When the crowd came, [P] answered it. That fight will be told again." } },
    pull4 = { titles = { "Against the Many" }, close = { "When the crowd came, [P] answered it. That fight will be told again." } },
    pull5 = { titles = { "Cataclysm" }, close = { "A whole room came at them at once. [P] is the reason it is a story and not a eulogy." } },
}

-- How two people's deeds fit together, told as one moment (never claiming more than the numbers show)
TS.LINKS = {
    -- the shaman's wind, through someone else's weapon
    wind = { "[TOP] brought the most force against [D]'s defenders, though not all of the fury behind [TOPHIS] blows was [TOPHIS] own. [P] had called the wind, and it answered through the company's weapons.",
             "No one did more damage than [TOP], and not all of that strength was [TOPHIS] own: [P]'s wind was behind it." },
    windSelf = { "The wind [P] called answered most strongly through [P]'s own weapon." },
    windPlain = { "[P] had called the wind, and it answered through the company's weapons.",
                  "Wherever [P]'s totem stood, the blades around it struck more often." },
    -- the one who took the blows, and the one who mended
    steelAndMending = { "[T] took more punishment than anyone, and never fell. [H] gave the company a different sort of endurance. Steel and [SOURCE] both had their place that day.",
                        "[T] stood in front of everything [D] had. [H] made sure [T] could keep doing it." },
}
TS.HEAL_SOURCE = { PRIEST = "the Light", PALADIN = "the Light", DRUID = "nature", SHAMAN = "the spirits" }

-- A race in a place that means something to it (only well-known lore; one per tale at most)
TS.RACE_PLACES = {
    Troll = {
        ["Zul'Farrak"] = { "The Sandfury are trolls, and so was [P]. In Zul'Farrak, that counted for nothing." },
        ["Sunken Temple"] = { "The Atal'ai were trolls too, once loyal to the same old gods as any of [P]'s people. One troll among many in that temple, then, though [P] stood against its defenders." },
        ["Zul'Gurub"] = { "The Gurubashi were [P]'s distant kin, and their blood god was no friend to any troll." },
    },
    Scourge = {
        ["Scholomance"] = { "[P] knew better than most what the Scourge does to the living. Scholomance was where it learned how." },
        ["Stratholme"] = { "For one of the Forsaken, Stratholme is not a ruin. It is where the nightmare began." },
        ["Razorfen Downs"] = { "The Scourge had come to the Downs. [P] had met the Scourge before, and remembered." },
        ["Shadowfang Keep"] = { "The Forsaken have their own business with Arugal's keep, and [P] attended to it." },
    },
    Tauren = {
        ["Razorfen Kraul"] = { "The quilboar had taken the thorns for their own. [P]'s people remember when the Barrens belonged to the tauren." },
        ["Wailing Caverns"] = { "The Barrens are tauren lands. [P] went into the caverns to see what had been done to them." },
        ["Maraudon"] = { "For a tauren, a sickened wild is a wound. [P] walked through Maraudon like someone tending one." },
    },
    Orc = {
        ["Blackrock Depths"] = { "The Blackrock name once belonged to an orcish clan. It grieves me to see what has become of it." },
        ["Blackrock Spire"] = { "The Blackrock orcs of the Spire still served the dragon. [P] had opinions about orcs who serve dragons." },
        ["Ragefire Chasm"] = { "Ragefire runs beneath Orgrimmar itself. For [P], this was cleaning house." },
    },
    Dwarf = {
        ["Uldaman"] = { "The dwarves have long believed their ancestors were made of stone. Uldaman is where they went looking for proof." },
        ["Blackrock Depths"] = { "The Dark Iron are dwarves too. [P] would not have said so out loud." },
    },
    Gnome = {
        ["Gnomeregan"] = { "Gnomeregan was home once. For [P], every corridor was a reminder of what was lost." },
    },
    NightElf = {
        ["Blackfathom Deeps"] = { "Blackfathom was a kaldorei temple once. [P] knew what it had been, and what it had become." },
        ["Maraudon"] = { "Celebras and Zaetar were Cenarius's sons. For one of the kaldorei, that is family." },
        ["Dire Maul"] = { "Eldre'Thalas was built by the Highborne. For [P], these were not strangers' ruins." },
    },
    Human = {
        ["The Deadmines"] = { "The Defias were Stormwind's own, once. [P] had seen what the kingdom owed them, and what they did with it." },
        ["Scarlet Monastery"] = { "The Scarlet Crusade were human zealots. [P] knew how far a good cause can fall." },
        ["Stratholme"] = { "Stratholme was a human city. It is hard to walk its streets and not count the dead." },
    },
}

-- Stock phrases may appear once a tale. The second time they're said differently.
TS.STOCK_SWAPS = {
    { "was dealt with", { "went down", "fell", "was put down" } },
    { "were dealt with", { "went down", "fell together" } },
    { "Along the way", { "Further in", "Before the end", "Deeper in" } },
    { "along the way", { "further in", "before the end" } },
    { "did not survive the meeting", { "did not last", "went down" } },
    { "kept getting hurt", { "kept taking wounds", "kept bleeding" } },
    { "kept standing", { "stayed on [HIS] feet", "would not fall" } },
    { "without a rest", { "without pause", "with no rest between" } },
}
