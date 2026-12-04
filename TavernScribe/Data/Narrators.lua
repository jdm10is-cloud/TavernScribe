-- TavernScribe: who tells the tale.
-- Every narrator is a real NPC who sends adventurers of their faction into that dungeon (quest givers
-- and faction representatives), plus each capital's innkeeper for everything else. Their words here are
-- written in their voice for TavernScribe; none of it is quoted from the game.
--
-- voice = how they talk:
--   tavern   warm, wry, has heard ten thousand of these
--   veteran  short sentences, dry, respects competence, counts pulls
--   cynic    sardonic, unimpressed, quietly approving
--   mystic   omens, spirits, the earth and the elements
--   historian precise, formal, a little pedantic
--   folklore an elder's parable, rhythmic and gentle
--   gossip   nosy, playful, knows everyone's business
--   bard     grand, breathless, exaggerates (and admits it)
local ADDON, TS = ...

TS.NARRATORS = {
    -- Innkeepers: the default voices of each faction
    gryshka = { name = "Innkeeper Gryshka", place = "Orgrimmar", faction = "Horde", voice = "tavern", inn = true,
        sign = { "~ Gryshka wiped down the bar. \"Drink up. Another tale for the wall.\"",
                 "\"That's the tale,\" said Gryshka. \"Now pay for your stew.\"" } },
    allison = { name = "Innkeeper Allison", place = "the Gilded Rose, Stormwind", faction = "Alliance", voice = "tavern", inn = true,
        sign = { "~ Allison refilled the mugs. \"And that's how it happened, more or less.\"",
                 "\"Another round,\" said Allison, \"and another tale for the wall.\"" } },

    -- Ragefire Chasm (Horde)
    thrallRFC = { name = "Thrall", place = "Grommash Hold, Orgrimmar", faction = "Horde", voice = "veteran", profile = "thrall", dungeons = { "Ragefire Chasm" } },
    neeru = { name = "Neeru Fireblade", place = "the Cleft of Shadow, Orgrimmar", faction = "Horde", voice = "gossip",
        dungeons = { "Ragefire Chasm" } },
    rahauro = { name = "Rahauro", place = "the Elder Rise, Thunder Bluff", faction = "Horde", voice = "folklore",
        dungeons = { "Ragefire Chasm" } },
    -- Wailing Caverns (both factions)
    nalpak = { name = "Nalpak", place = "above the Wailing Caverns", voice = "mystic", dungeons = { "Wailing Caverns" } },
    nara = { name = "Nara Wildmane", place = "the Elder Rise, Thunder Bluff", faction = "Horde", voice = "mystic", dungeons = { "Wailing Caverns", "Blackmaw Hold" } },
    -- The Deadmines (Alliance)
    gryan = { name = "Gryan Stoutmantle", place = "Sentinel Hill, Westfall", faction = "Alliance", voice = "veteran",
        dungeons = { "The Deadmines", "Deadmines" } },
    -- Shadowfang Keep (Horde)
    hadrec = { name = "High Executor Hadrec", place = "the Sepulcher, Silverpine Forest", faction = "Horde", voice = "cynic",
        dungeons = { "Shadowfang Keep" } },
    dalar = { name = "Dalar Dawnweaver", place = "the Sepulcher, Silverpine Forest", faction = "Horde", voice = "historian",
        dungeons = { "Shadowfang Keep" } },
    -- Blackfathom Deeps
    jeneu = { name = "Je'neu Sancrea", place = "Zoram'gar Outpost, Ashenvale", faction = "Horde", voice = "mystic",
        dungeons = { "Blackfathom Deeps" } },
    gershala = { name = "Gershala Nightwhisper", place = "Auberdine, Darkshore", faction = "Alliance", voice = "historian",
        dungeons = { "Blackfathom Deeps" } },
    -- Gnomeregan
    nogg = { name = "Nogg", place = "the Drag, Orgrimmar", faction = "Horde", voice = "gossip", dungeons = { "Gnomeregan" } },
    mekkatorque = { name = "High Tinker Mekkatorque", place = "Tinker Town, Ironforge", faction = "Alliance", voice = "bard",
        dungeons = { "Gnomeregan" } },
    -- Razorfen Kraul (Horde)
    stonespire = { name = "Auld Stonespire", place = "Thunder Bluff", faction = "Horde", voice = "historian",
        dungeons = { "Razorfen Kraul" } },
    -- Scarlet Monastery
    varimathras = { name = "Varimathras", place = "the Royal Quarter, Undercity", faction = "Horde", voice = "cynic",
        dungeons = { "Scarlet Monastery" } },
    raleigh = { name = "Raleigh the Devout", place = "Southshore", faction = "Alliance", voice = "historian",
        dungeons = { "Scarlet Monastery" } },
    -- Razorfen Downs
    brownell = { name = "Andrew Brownell", place = "the Magic Quarter, Undercity", faction = "Horde", voice = "veteran",
        dungeons = { "Razorfen Downs" } },
    benedictus = { name = "Archbishop Benedictus", place = "the Cathedral of Light, Stormwind", faction = "Alliance", voice = "historian",
        dungeons = { "Razorfen Downs" } },
    -- Uldaman
    mossmeld = { name = "Jarkal Mossmeld", place = "Kargath, Badlands", faction = "Horde", voice = "gossip", dungeons = { "Uldaman" } },
    stormpike = { name = "Prospector Stormpike", place = "Ironforge", faction = "Alliance", voice = "historian", dungeons = { "Uldaman" } },
    -- Zul'Farrak (Gadgetzan, both factions)
    tranrek = { name = "Tran'rek", place = "Gadgetzan", voice = "gossip", dungeons = { "Zul'Farrak" } },
    -- Maraudon
    vark = { name = "Vark Battlescar", place = "Shadowprey Village, Desolace", faction = "Horde", voice = "mystic",
        dungeons = { "Maraudon" } },
    uthelnay = { name = "Uthel'nay", place = "the Valley of Spirits, Orgrimmar", faction = "Horde", voice = "cynic", dungeons = { "Maraudon" } },
    cavindra = { name = "Cavindra", place = "outside Maraudon", voice = "mystic", dungeons = { "Maraudon" } },
    talendria = { name = "Talendria", place = "Nijel's Point, Desolace", faction = "Alliance", voice = "historian",
        dungeons = { "Maraudon" } },
    marandis = { name = "Keeper Marandis", place = "Nijel's Point, Desolace", faction = "Alliance", voice = "mystic",
        dungeons = { "Maraudon" } },
    -- The Temple of Atal'Hakkar
    felzerul = { name = "Fel'zerul", place = "Stonard, Swamp of Sorrows", faction = "Horde", voice = "veteran",
        dungeons = { "The Temple of Atal'Hakkar", "Sunken Temple" } },
    brohann = { name = "Brohann Caskbelly", place = "Stormwind", faction = "Alliance", voice = "veteran",
        dungeons = { "The Temple of Atal'Hakkar", "Sunken Temple" } },
    -- Blackrock Depths
    thrall = { name = "Thrall", place = "Grommash Hold, Orgrimmar", faction = "Horde", voice = "veteran", dungeons = { "Blackrock Depths" } },
    galamav = { name = "Galamav the Marksman", place = "Kargath, Badlands", faction = "Horde", voice = "veteran",
        dungeons = { "Blackrock Depths" } },
    magni = { name = "King Magni Bronzebeard", place = "Ironforge", faction = "Alliance", voice = "bard", dungeons = { "Blackrock Depths" } },
    -- Blackrock Spire
    goretooth = { name = "Warlord Goretooth", place = "Kargath, Badlands", faction = "Horde", voice = "veteran",
        dungeons = { "Lower Blackrock Spire", "Upper Blackrock Spire", "Blackrock Spire" } },
    maxwell = { name = "Marshal Maxwell", place = "Morgan's Vigil, Burning Steppes", faction = "Alliance", voice = "veteran",
        dungeons = { "Lower Blackrock Spire", "Upper Blackrock Spire", "Blackrock Spire" } },
    -- Scholomance
    derrington = { name = "High Executor Derrington", place = "the Bulwark", faction = "Horde", voice = "cynic", dungeons = { "Scholomance" } },
    dithers = { name = "Apothecary Dithers", place = "the Bulwark", faction = "Horde", voice = "historian", dungeons = { "Scholomance" } },
    valorfist = { name = "Commander Ashlam Valorfist", place = "Chillwind Camp", faction = "Alliance", voice = "veteran",
        dungeons = { "Scholomance" } },
}

------------------------------------------------------------------------
-- Voices. Tokens: [TIME] [COUNT] [D] [Z] [LEAD] [GUILD] [FRIENDS] [OTHERS] [P] [N] [FINAL] [NARR]
------------------------------------------------------------------------
TS.VOICES = {
    tavern = {
        open = {
            "[TIME], [COUNT] souls went down into [D] with more courage than sense.",
            "You'll want to sit for this one. [TIME], [COUNT] of them set off for [D].",
            "It started the way these things usually start: [COUNT] adventurers, one bad idea, and [D].",
        },
        guild = { "[LEAD] came with friends from [GUILD]: [FRIENDS].", "[LEAD] brought guild family from [GUILD]: [FRIENDS]." },
        others = { "The road supplied the rest: [OTHERS].", "Filling out the table: [OTHERS].", "And from outside the guild: [OTHERS]." },
        pug = { "[LEAD] fell in with strangers, as one does: [OTHERS].", "[LEAD] answered a call for adventurers and got [OTHERS]." },
        solo = { "[LEAD] went alone. Brave, or stubborn. Usually both." },
        deathsNone = { "Nobody died. I checked twice.", "Not one of them met the Spirit Healer, which is rarer than you'd think." },
        deathsSome = { "Death came calling [TIMES]. Nobody stayed with it for long.", "The floor claimed [DEATHS], and lost every rematch." },
        wipes = { "The whole company fell [TIMES], and nobody wants to talk about it.", "They fell together [TIMES], and got back up together[EVERY]." },
        win = { "When they climbed back out, [FINAL] was finished, and so was the job.", "By the end, [FINAL] lay still, and that was what they had gone in for." },
        partial = { "They didn't finish the job. The job will keep.", "Some business stayed unfinished, which is what tomorrow is for." },
        unfinished = { "Nobody important fell. Some days the dungeon wins the argument.", "They came back with nothing but the walk home, and that's a story too." },
    },
    veteran = {
        open = {
            "[TIME], [COUNT] went into [D]. Good number for it.",
            "I've sent better into [D] and I've sent worse. This lot did fine.",
            "[COUNT] fighters, one dungeon. Here's what happened in [D].",
        },
        guild = { "[LEAD] came with [GUILD]: [FRIENDS]. People who know each other's habits. That matters." },
        others = { "Rounded out by [OTHERS].", "Plus [OTHERS]. New to the company, but not for long." },
        pug = { "[LEAD] went in with strangers: [OTHERS]. A company of strangers is an uncertain thing. You fight with the company you have." },
        solo = { "[LEAD], alone. Bold. I don't recommend it." },
        deathsNone = { "No losses. That's discipline.", "Zero deaths. Write that down." },
        deathsSome = { "[DEATHS]. Acceptable. Learn from it.", "They took [DEATHS] and kept moving. That's the job." },
        wipes = { "The whole company fell [TIMES]. Their expedition did not end there.", "Thrown back [TIMES], they regrouped and went in again." },
        win = { "[FINAL] went down hard. Job done.", "Mission complete. [FINAL] won't trouble anyone again." },
        partial = { "They pulled out before the end. Smart, sometimes. Finish it next time." },
        unfinished = { "Nothing worth reporting fell. Regroup, resupply, go back." },
    },
    cynic = {
        open = {
            "[TIME], [COUNT] heroes went to [D]. As if the world needed more heroes.",
            "Another band of mortals marching into [D], [TIMELOW] this time.",
            "[COUNT] of the living walked into [D] [TIMELOW]. I'll spare you the suspense: they walked out again.",
        },
        guild = { "[LEAD] brought companions of [GUILD]: [FRIENDS]. Loyalty. How quaint." },
        others = { "Also present, for reasons of their own: [OTHERS].", "Strangers came too: [OTHERS]. They usually do." },
        pug = { "[LEAD] trusted strangers: [OTHERS]. A bold strategy." },
        solo = { "[LEAD] went alone. At least there was no one to blame." },
        deathsNone = { "No one died. I confess some disappointment.", "Death was invited and never arrived." },
        deathsSome = { "Death visited [TIMES]. Death, at least, is dependable.", "[DEATHS]. Mortality remains undefeated, merely delayed." },
        wipes = { "They died together [TIMES]. Teamwork, of a sort." },
        win = { "[FINAL] fell. Azeroth will have another just like it by morning.", "Another ancient evil defeated. The supply seems inexhaustible." },
        partial = { "They stopped short of the end, which may be the most sensible thing they did." },
        unfinished = { "They accomplished nothing of note. Refreshingly honest work." },
    },
    mystic = {
        open = {
            "[TIME], the spirits grew restless, and [COUNT] travelers went down into [D].",
            "The earth was uneasy [TIMELOW]. [COUNT] walked into [D] anyway.",
            "Some places remember those who enter them. [TIME], [D] began to remember [COUNT] more.",
        },
        guild = { "[LEAD] walked with kin of [GUILD]: [FRIENDS]." },
        others = { "The winds brought others to their side: [OTHERS].", "Strangers joined them, as the spirits willed: [OTHERS]." },
        pug = { "[LEAD] walked among strangers the spirits had gathered: [OTHERS]." },
        solo = { "[LEAD] walked alone, with only the spirits for company." },
        deathsNone = { "No spirit left its body. The ancestors were watching closely." },
        deathsSome = { "A spirit slipped loose [TIMES], and found its way back[EVERY]." },
        wipes = { "The darkness took them all [TIMES]. The spirits sent them back." },
        win = { "[FINAL] was given rest. The earth breathed easier.", "With [FINAL] gone, the balance tipped back, just slightly." },
        partial = { "They turned back before the heart of it. Some paths are walked in pieces." },
        unfinished = { "The spirits did not open the way this time. There will be other times." },
    },
    historian = {
        open = {
            "Let the record show that [TIMELOW], [COUNT] adventurers entered [D].",
            "Few outsiders venture as deeply into [D] as the company of [COUNT] that set out [TIMELOW].",
            "The following account concerns an expedition of [COUNT] into [D], begun [TIMELOW].",
        },
        guild = { "Leading it was [LEAD], with members of [GUILD]: [FRIENDS]." },
        others = { "They were joined by [OTHERS].", "Also recorded among the company: [OTHERS]." },
        pug = { "[LEAD] traveled with companions recruited for the purpose: [OTHERS]." },
        solo = { "[LEAD] undertook the expedition alone, which is noted without endorsement." },
        deathsNone = { "No casualties were recorded, an outcome worth noting." },
        deathsSome = { "The expedition recorded [DEATHS]." },
        wipes = { "The company was defeated entirely [TIMES], and recovered[EVERY]." },
        win = { "The expedition concluded with the defeat of [FINAL]." },
        partial = { "The expedition withdrew before reaching its final objective." },
        unfinished = { "No notable foe was defeated. The account is preserved for completeness." },
    },
    folklore = {
        open = {
            "The old stories begin like this: [TIMELOW], [COUNT] went down into [D].",
            "Listen. [TIME], [COUNT] wanderers set out for [D].",
            "There is a tale they tell about [D], and it goes like this.",
        },
        guild = { "[LEAD] went with those of [GUILD]: [FRIENDS]." },
        others = { "Others came along the road: [OTHERS].", "And there were strangers too, as there always are: [OTHERS]." },
        pug = { "[LEAD] went with strangers met on the road: [OTHERS]." },
        solo = { "[LEAD] went alone, and the land watched." },
        deathsNone = { "And not one of them fell, which is how you know the land was kind." },
        deathsSome = { "One of them fell [TIMES], and rose[EVERY]. That is how such tales go." },
        wipes = { "They all fell together [TIMES], and rose together[EVERY]." },
        win = { "And [FINAL] fell, and the old stories gained a new verse.", "And so [FINAL] fell, as the proud always do in such tales." },
        partial = { "They did not reach the end. Not every story ends. Some only pause." },
        unfinished = { "Nothing fell to them this time. The land keeps its secrets for the patient." },
    },
    gossip = {
        open = {
            "Oh, you haven't heard? [TIME], [COUNT] of them went into [D]. Sit, sit.",
            "So. [TIME]. [COUNT] adventurers. [D]. You can guess how this goes, but you'd be wrong.",
            "Between us? [D] had visitors [TIMELOW]. [COUNT] of them, and what a bunch.",
        },
        guild = { "[LEAD] brought friends from [GUILD], naturally: [FRIENDS]." },
        others = { "And some new faces, which is where it gets interesting: [OTHERS].", "Plus a few strangers. Don't look at me like that, I didn't invite them: [OTHERS]." },
        pug = { "[LEAD] went with total strangers. Bold! [OTHERS]." },
        solo = { "[LEAD] went alone. Didn't even ask me along." },
        deathsNone = { "Nobody died. I know. I was disappointed too, for the story." },
        deathsSome = { "[DEATHS] among them, in total. I'm not naming names. (I'm naming names.)" },
        wipes = { "The whole company went down [TIMES], and got back up[EVERY]. You didn't hear it from me." },
        win = { "And [FINAL]? Gone. Done. Very dramatic, I'm told." },
        partial = { "They didn't finish. Why? Nobody's telling. I have theories." },
        unfinished = { "Nothing that mattered fell. Don't let anyone tell you otherwise." },
    },
    bard = {
        open = {
            "Hear me! [TIME], [COUNT] heroes descended into [D]!",
            "Sing it loud: [TIME], [COUNT] went down into [D], and the very stones trembled. Probably.",
            "Gather round! This is the ballad of [COUNT] who braved [D] [TIMELOW]!",
        },
        guild = { "At their head, [LEAD], and beside them the stalwarts of [GUILD]: [FRIENDS]!" },
        others = { "And joining them, brave souls from afar: [OTHERS]!" },
        pug = { "[LEAD] and a band of strangers, fate-bound: [OTHERS]!" },
        solo = { "[LEAD], alone against the dark!" },
        deathsNone = { "Not one fell! Not one! Write it in the stars!" },
        deathsSome = { "They fell [TIMES], and rose more glorious[EVERY]! (Roughly.)" },
        wipes = { "The dark swallowed them whole [TIMES], and they burst forth again!" },
        win = { "And [FINAL] fell, and the halls rang with it! Even the stones shall remember!" },
        partial = { "They did not reach the end, but what a middle it was!" },
        unfinished = { "No great foe fell this night, but oh, the walk there was heroic." },
    },
}

-- Time of day, for [TIME] (sentence start) and [TIMELOW] (mid-sentence)
TS.TIMES = {
    night = { "While the taverns filled and the hearths warmed", "Deep in the night", "Long after sensible folk were asleep" },
    morning = { "As the morning mist burned away", "Early, before the bread was out of the oven", "At first light" },
    afternoon = { "In the heat of the afternoon", "Somewhere between lunch and regret", "Under a high afternoon sun" },
    evening = { "As the sun went down", "With the evening lamps being lit", "At dusk, when the shadows stretch" },
}
