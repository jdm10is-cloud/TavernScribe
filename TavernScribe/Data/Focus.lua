-- TavernScribe: who a tale is about, and how each narrator sees the world.
--   Narrative significance: every adventurer can become the tale's subject through their cards (rarity counts
--   more than quantity; a ladder like 10/20/35 foes counts once), the guild's vote on them, a level gained,
--   a first-ever card, a shiny. The owner of the addon gets no head start.
--   The narrator's own interests tip close calls (FAVORS). The chosen focus may be one person, two whose
--   deeds fit together, several standouts, an old fellowship, a contrast (great deeds, but a warning from the
--   guild), or the dungeon itself.
-- Tokens as in StoryParts: [P] = the subject, [Q] = their partner in a two-person tale.
-- Guild opinions are always told as the guild's. Lines are TavernScribe's own writing.
local ADDON, TS = ...

-- card rarity -> narrative weight (Common .. Legendary)
TS.SIG_QUALITY = { 1, 2, 4, 7, 12 }

-- What a narrator cares about: card ids, card kinds (comedy, luck, support, glory, bond) and vote names.
local WARM   = { kinds = { comedy = true, bond = true, luck = true }, votes = { Kindred = true, Hearthmate = true },
                 cards = { floor = true, badluck = true, natural100 = true, familiar = true, partners = true, rideordie = true, repair = true,
                 trio5 = true, trio25 = true, trio50 = true, quartet5 = true, quartet25 = true, quartet50 = true,
                 fivesome5 = true, fivesome25 = true, fivesome50 = true } }
local HONOR  = { votes = { Bulwark = true, Oathkeeper = true, Guardian = true, Stalwart = true, Paragon = true },
                 cards = { tank = true, deathless = true, comeback = true, chain3 = true, chain4 = true, chain5 = true } }
local SOLDIER = { votes = { Bulwark = true, Tactician = true, Oathkeeper = true, Trailblazer = true },
                  cards = { tank = true, kicks = true, deathless = true, controlledchaos = true, comeback = true } }
local SPIRIT = { votes = { Pillar = true, Saint = true, Kindred = true, Mender = true },
                 cards = { healing = true, upright = true, dispels = true, windfury = true, totems = true, deathless = true } }
local GOSSIP = { kinds = { luck = true }, votes = { Trailblazer = true, Hearthmate = true },
                 cards = { lootgoblin = true, repair = true, natural100 = true, lucky = true, newthreads = true, pharmacy = true, luckyidiot = true } }
local COLD   = { votes = { Champion = true, Tactician = true }, cards = { damage = true, bringdown = true, cleansweep = true, glasscannon = true, pull3 = true, pull4 = true, pull5 = true, lootgoblin = true } }
local RECORD = { votes = { Delvemaster = true, Oathkeeper = true },
                 cards = { comeback = true, deathless = true, chain3 = true, chain4 = true, chain5 = true, controlledchaos = true, freshmeat = true } }
TS.LENS_FAVORS = { warm = WARM, honor = HONOR, soldier = SOLDIER, spirit = SPIRIT, gossip = GOSSIP, cold = COLD, record = RECORD }
TS.NARRATOR_FAVORS = {
    gryshka = WARM, allison = WARM, eitrigg = HONOR, thrall = HONOR, thrallRFC = HONOR,
    felzerul = { votes = { Oathkeeper = true, Saint = true, Bulwark = true }, cards = { dispels = true, comeback = true, deathless = true, healing = true, upright = true } },
    nara = SPIRIT, nalpak = SPIRIT, rahauro = SPIRIT, cavindra = { votes = { Saint = true, Kindred = true, Oathkeeper = true }, cards = { healing = true, upright = true, dispels = true, deathless = true, comeback = true } },
    tranrek = GOSSIP, nogg = GOSSIP, mossmeld = GOSSIP,
    dithers = { cards = { dispels = true, pharmacy = true, glasscannon = true, luckyidiot = true, controlledchaos = true, healing = true, upright = true } },
    neeru = { votes = { Champion = true, Maverick = true }, cards = { damage = true, bringdown = true, cleansweep = true, glasscannon = true, pull3 = true, pull4 = true, pull5 = true, kicks = true } },
}

-- A vote, or a card, suggests what the tale is about
TS.VOTE_THEMES = {
    Bulwark = "endurance", Guardian = "endurance", Saint = "preservation", Mender = "preservation", Champion = "triumph",
    Paragon = "excellence", Pillar = "sharedStrength", ["Helping Hand"] = "sharedStrength", Kindred = "fellowship", Hearthmate = "fellowship",
    Delvemaster = "experience", Tactician = "ingenuity", Maverick = "ingenuity", Trailblazer = "momentum", Oathkeeper = "loyalty",
    Fledgling = "growth", Promising = "growth",
    -- the guild's warnings: a contrast with what the record shows, never a judgment of the tale's own
    ["Paper Shield"] = "fragility", ["Loose Thread"] = "discord", Reckless = "haste", Oathbreaker = "brokenTrust",
    Burden = "fragility", Grumbler = "discord", Slowfoot = "haste",
}
TS.CARD_THEMES = {
    windfury = "sharedStrength", totems = "sharedStrength", dispels = "preservation", healing = "preservation", pharmacy = "preservation",
    tank = "endurance", repair = "endurance", comeback = "perseverance", damage = "triumph", bringdown = "triumph", cleansweep = "triumph", upright = "preservation", kicks = "ingenuity", controlledchaos = "ingenuity",
    natural100 = "fortune", lucky = "fortune", lootgoblin = "fortune", newthreads = "fortune", luckyidiot = "fortune", badluck = "misfortune",
    floor = "misfortune", probation = "misfortune", gravity = "misfortune", lava = "misfortune", glasscannon = "haste",
    familiar = "fellowship", partners = "fellowship", rideordie = "fellowship", freshmeat = "growth",
    trio5 = "fellowship", trio25 = "fellowship", trio50 = "fellowship", quartet5 = "fellowship", quartet25 = "fellowship",
    quartet50 = "fellowship", fivesome5 = "fellowship", fivesome25 = "fellowship", fivesome50 = "fellowship",
    chain1 = "momentum", chain2 = "momentum", chain3 = "momentum", chain4 = "momentum", chain5 = "momentum",
    pull3 = "triumph", pull4 = "triumph", pull5 = "triumph",
}

-- When the guild's vote and a card agree, the tale gets their title.
-- (card = the person's card; group = a whole-company card from the same run)
TS.TITLE_PAIRS = {
    { vote = "Bulwark", card = "tank", titles = { "Where the Shield Held", "The Company's Shield" } },
    { vote = "Guardian", card = "tank", titles = { "The Company's Shield" } },
    { vote = "Pillar", card = "windfury", titles = { "The Strength We Share" } },
    { vote = "Pillar", card = "totems", titles = { "The Strength We Share" } },
    { vote = "Saint", card = "dispels", titles = { "A Light Against Corruption" } },
    { vote = "Saint", card = "healing", titles = { "The Light That Remained" } },
    { vote = "Saint", card = "upright", titles = { "The Light That Remained" } },
    { vote = "Mender", card = "healing", titles = { "The Steady Hand" } },
    { vote = "Mender", card = "upright", titles = { "The Steady Hand" } },
    { vote = "Champion", card = "damage", titles = { "The Champion's Due" } },
    { vote = "Champion", card = "bringdown", titles = { "The Champion's Due" } },
    { vote = "Champion", card = "cleansweep", titles = { "The Champion's Due" } },
    { vote = "Kindred", card = "familiar", titles = { "Bound by Battle" } },
    { vote = "Kindred", card = "partners", titles = { "Bound by Battle" } },
    { vote = "Kindred", card = "rideordie", titles = { "Bound by Battle" } },
    -- (0.43.3) the same three, four or five
    { vote = "Kindred", card = "trio5", titles = { "Three for the Road" } },
    { vote = "Kindred", card = "trio25", titles = { "Bound by Battle", "Three Who Stand" } },
    { vote = "Kindred", card = "trio50", titles = { "A Cord of Three Strands" } },
    { vote = "Kindred", card = "quartet5", titles = { "Bound by Battle" } },
    { vote = "Kindred", card = "quartet25", titles = { "Bound by Battle", "Where the Four Winds Meet" } },
    { vote = "Kindred", card = "quartet50", titles = { "The Hall Stands on Four" } },
    { vote = "Kindred", card = "fivesome5", titles = { "Bound by Battle" } },
    { vote = "Kindred", card = "fivesome25", titles = { "Bound by Battle", "Every Finger of the Hand" } },
    { vote = "Kindred", card = "fivesome50", titles = { "Five Against the Dark" } },
    { vote = "Delvemaster", group = "controlledchaos", titles = { "Wisdom Beneath the Stone" } },
    { vote = "Trailblazer", group = "chain", titles = { "The Road Without Rest" } },
    { vote = "Oathkeeper", group = "comeback", titles = { "A Promise Kept" } },
    { vote = "Reckless", card = "glasscannon", titles = { "The Price of Fury" } },
    { vote = "Slowfoot", card = "floor", titles = { "The Last to Arrive" } },
    { vote = "Fledgling", card = "natural100", titles = { "Fortune Favors the Young" } },
    { vote = "Hearthmate", card = "badluck", titles = { "Bad Luck, Good Company" } },
    { vote = "Paper Shield", card = "floor", titles = { "A Shield Too Thin" } },
}

-- Two people whose deeds fit together: by what each did (tank / heal / fight)
TS.PAIR_TITLES = {
    ["tank+heal"] = { "Steel and Grace", "The Shield and the Mending", "[P] and [Q]" },
    ["fight+tank"] = { "Blade and Bulwark", "[P] and [Q]" },
    ["fight+heal"] = { "The Blade and the Balm", "[P] and [Q]" },
    wind = { "The Wind Behind the Blade" },
    any = { "[P] and [Q]", "Two Against [D]" },
}

-- Themes a focus can bring (joining TS.THEMES): titles, an opening line and a closing line
local T = {
    endurance = {
        titles = { "Against All That Came", "Stronger Than [D]", "What [P] Carried" },
        open = { "Some are remembered for what they struck down. This is about what [P] withstood." },
        close = { "Everything [D] had, [P] stood in front of. The rest of the company walked out behind [HIM]." },
    },
    preservation = {
        titles = { "The Light That Remained", "Kept Alive", "What [P] Would Not Let Go" },
        open = { "[P]'s part in this would be measured in lives kept rather than enemies felled." },
        close = { "Count the enemies if you like. I would rather count the companions who walked out, and thank [P] for most of them." },
    },
    triumph = {
        titles = { "The Champion's Due", "[P] Prevails", "A Victory Well Struck" },
        open = { "When the fighting started, it was [P] who set the measure for everyone else." },
        close = { "Others played their part. But if you ask who carried the fight to [D], the answer is [P]." },
    },
    excellence = {
        titles = { "An Adventurer Apart", "The Measure of [P]" },
        open = { "Every company has someone the others measure themselves against. This time it was [P]." },
        close = { "The guild called [P] an example to the rest. The record does not argue." },
    },
    sharedStrength = {
        titles = { "The Strength We Share", "Stronger Together", "[P]'s Gift" },
        open = { "Some make themselves strong. [P] made the people around [HIM] stronger." },
        close = { "Not every victory belongs to whoever struck the last blow. Some of this one belonged to [P]." },
    },
    experience = {
        titles = { "The Delvemaster's Road", "One Who Knew the Way" },
        open = { "[P] knew [D] the way some people know their own kitchen." },
        close = { "There is no substitute for someone who has been there before. [P] had." },
    },
    ingenuity = {
        titles = { "Wisdom Before Steel", "The Clever Way Through" },
        open = { "Strength gets you into [D]. Something else gets you out, and [P] had it." },
        close = { "They won it with their heads as much as their hands, and [P]'s head most of all." },
    },
    momentum = {
        titles = { "The Road Without Rest", "No Pause in [D]" },
        open = { "Nobody stood still for long on this one." },
        close = { "They never let the place catch its breath. Some victories are won that way." },
    },
    loyalty = {
        titles = { "An Oath Remembered", "A Promise Kept" },
        open = { "Whatever else happened, [P] stayed with the company to the end." },
        close = { "The guild said [P]'s word held. On this day, it did." },
    },
    fortune = {
        titles = { "Fortune's Favorite", "The Lucky One", "Fortune Favors [P]" },
        open = { "Skill gets most of the credit in tales like these. This one owes a little to luck." },
        close = { "Some nights the dice are on your side. That night, they were on [P]'s." },
    },
    misfortune = {
        titles = { "Fortune Has a Sense of Humor", "The Floor Knew [P] Well", "!c [P] and the Floor" },
        open = { "Not every tale is about the one who did everything right. This one is about [P]." },
        close = { "[P] will be the butt of a few jokes over this one. [HE] also walked out with everyone else, which is what counts." },
    },
    partnership = {
        titles = { "[P] and [Q]", "Two Against [D]" },
        open = { "It was [P] and [Q] who made the difference, each in their own way." },
        close = { "Neither of them would have done it alone. Together, [P] and [Q] did." },
    },
    ensemble = {
        titles = { "Every Hand Counted", "No One Carried It Alone", "A Company of Equals" },
        open = { "Nobody carried this one alone. Nearly every one of them had something to show for it." },
        close = { "Ask any of them who won it, and you will get [COUNT] different answers. All of them true." },
    },
    -- the guild's warnings, told as the guild's
    haste = {
        titles = { "The Price of Haste", "A Fury Unrestrained" },
        open = { "The guild had a word for [P] afterward, and it wasn't \"careful.\"", "Ask the guild about [P] and you'll hear two things: what [HE] did, and how." },
        close = { "Whatever the guild thought of [HIS] manners, [P] left [HIS] mark on [D]." },
    },
    fragility = {
        titles = { "A Shield Too Thin", "The Weak Link?" },
        open = { "The guild had its doubts about [P]. The fighting had its own story to tell." },
        close = { "Whether the guild's doubts were fair, the next run will tell." },
    },
    discord = {
        titles = { "The Loose Thread", "An Uneasy Company" },
        open = { "Not everyone in the company got along with [P], to hear the guild tell it." },
        close = { "Good company and good fighting don't always arrive in the same person." },
    },
    brokenTrust = {
        titles = { "An Oath Broken", "The Empty Place" },
        open = { "The guild remembers [P], though not for the fighting." },
        close = { "The guild will remember [P]. Not for the reasons [P] might like." },
    },
}
for k, v in pairs(T) do TS.THEMES[k] = TS.THEMES[k] or v end

------------------------------------------------------------------------
-- Several motifs per dungeon: the one that fits the tale's subject is chosen.
-- fits: cards (the subject's cards), kinds (heal / tank / fight), lenses (narrator), themes, votes
------------------------------------------------------------------------
TS.MOTIF_ALTS = {
    ["Alcaz Prison"] = {
        { key = "wind", idea = "the wind against iron", cards = { "windfury", "totems" }, themes = { "sharedStrength" }, votes = { "Pillar" },
          open = { "Alcaz was built to contain things. Men, secrets, perhaps more. But iron has never been much good at holding the wind." },
          middle = { "The cells were built to keep things still. Nothing about this company stayed still for long." },
          fight = { "A prison may hold a man. It cannot hold the wind." }, heal = { "A prison may hold a man. It cannot hold the wind." },
          any = { "A prison may hold a man. It cannot hold the wind." } },
        { key = "light", idea = "a light behind bars", kinds = { "heal" }, themes = { "preservation" }, votes = { "Saint", "Mender" },
          open = { "Prisons are dark places by design. Somebody has to bring the light in with them." },
          middle = { "The deeper they went, the less light there was, save what they carried." },
          heal = { "The prison kept its dark. [P] kept the company's light, and that was enough to walk out by." },
          any = { "The prison kept its dark. The company kept its light." } },
    },
    ["The Temple of Atal'Hakkar"] = {
        { key = "dreams", idea = "dreams and corruption", cards = { "dispels" }, kinds = { "heal" }, lenses = { "spirit" },
          open = { "The temple sank into the swamp long ago. Its dreams did not sink with it, and none of them are good." },
          middle = { "Something in the stones whispered of green dragons and poisoned sleep." },
          heal = { "The temple's dreams poison whoever listens. [P] spent the day undoing the poison, one companion at a time." },
          any = { "Whatever the temple dreams of, it dreams a little less of victory tonight." } },
    },
    ["Maraudon"] = {
        { key = "renewal", idea = "renewal", kinds = { "heal" }, cards = { "dispels", "healing", "upright" }, lenses = { "spirit", "warm" },
          open = { "Maraudon had been a garden once, before grief and poison took it." },
          middle = { "Even down there, between the crystals and the rot, things were still trying to grow." },
          heal = { "Nothing grows back in a day. But [P] kept the company whole, and that is how renewal begins." },
          any = { "Gardens do not come back in a day. Still, a little light reached the roots." } },
        { key = "stone", idea = "stone and memory", kinds = { "tank" }, cards = { "tank" }, lenses = { "record", "honor" },
          open = { "The stone of Maraudon remembers everything: the centaur's beginnings, a princess's grief, the sons of Cenarius." },
          middle = { "The deeper they went, the older the stone, and the longer its memory." },
          tank = { "The stone remembers what it witnesses. Today it watched [P] stand and not break." },
          any = { "The stone will remember them. It remembers everything." } },
    },
    ["Zul'Farrak"] = {
        { key = "opportunity", idea = "opportunity in the sand", lenses = { "gossip", "cold" }, themes = { "fortune" }, cards = { "lootgoblin", "natural100", "lucky", "repair" },
          open = { "The desert offers plenty of opportunity. What it does not offer is a refund." },
          middle = { "Every dune in that city hid something: a grave, a treasure, or a troll with a spear." },
          fight = { "The desert pays those who take what they came for. [P] took it." },
          any = { "The sand gives up its treasures grudgingly. This time, it gave." } },
        { key = "time", idea = "time and buried history", themes = { "experience", "momentum" }, lenses = { "record" },
          open = { "Zul'Farrak was old before the desert came, and the desert is patient." },
          middle = { "Somewhere under all that sand were the bones of a city older than anyone's memory." },
          any = { "The city has outlasted every army that came for it. It did not outlast this company." } },
    },
    ["Blackrock Depths"] = {
        { key = "industry", idea = "ambition and industry", kinds = { "fight" }, cards = { "damage", "bringdown", "cleansweep", "pull3", "pull4", "pull5" }, lenses = { "cold", "soldier" },
          open = { "The Dark Iron built forges where other people build homes. Ambition burns hot down there." },
          middle = { "Hammers rang in the dark, and every one of them was making a weapon." },
          fight = { "The Dark Iron make weapons by the thousand. None of them did more work that day than [P]." },
          any = { "The forges are a little quieter now." } },
    },
    ["Scholomance"] = {
        { key = "lessons", idea = "lessons", themes = { "growth", "experience" }, votes = { "Fledgling", "Promising", "Delvemaster" }, cards = { "freshmeat", "probation" },
          open = { "Scholomance is a school. Most of its students do not graduate. Most do not leave." },
          middle = { "Every corridor taught something. Most of the lessons hurt." },
          any = { "Every visit to the school teaches something. This one taught them the way out." },
          fight = { "[P] learned what the school had to teach, and then taught it something back." } },
    },
    ["Wailing Caverns"] = {
        { key = "awakening", idea = "awakening", kinds = { "heal" }, cards = { "healing", "upright", "dispels" },
          open = { "The druids of the Fang went to sleep to dream the Barrens green. Someone has to wake them." },
          middle = { "The caverns hummed with the sound of dreamers who would not wake." },
          heal = { "In a place made of bad dreams, [P] kept the company waking." },
          any = { "Somewhere below, a dreamer stirs. That is a start." } },
    },
    ["Stratholme"] = {
        { key = "duty", idea = "duty", kinds = { "tank" }, lenses = { "honor", "soldier" }, votes = { "Bulwark", "Oathkeeper" },
          open = { "Stratholme burned because someone believed it was their duty. Duty means something else, now, to those who go back." },
          middle = { "Every street held something that once had been a citizen." },
          tank = { "Stratholme was lost to a duty misunderstood. [P] showed what the word should mean: standing between the company and the dead." },
          any = { "The city is no less dead. But a duty was done in it today." } },
    },
    ["The Deadmines"] = {
        { key = "fortune", idea = "fortune and debt", lenses = { "gossip", "cold" }, themes = { "fortune" }, cards = { "lootgoblin", "natural100", "newthreads" },
          open = { "The Defias say Stormwind never paid what it owed. They have been collecting ever since." },
          middle = { "Gold has a way of turning up in places like that. So do people who want it back." },
          fight = { "The Defias came to collect. [P] settled the account." },
          any = { "The debt is not settled. But the Brotherhood is short a few collectors." } },
    },
}
TS.MOTIF_ALTS["Sunken Temple"] = TS.MOTIF_ALTS["The Temple of Atal'Hakkar"]

------------------------------------------------------------------------
-- Worldview: what a narrator makes of the same moments, said throughout the tale (two asides at most).
-- deaths ([DEATHS], [N]), clean (no deaths), heal / tank / fight (said after the subject's deed), kill (after the last boss)
-- These are the narrator's interpretation, never claims about money spent or what anyone felt.
------------------------------------------------------------------------
TS.WORLDVIEW = {
    tranrek = {
        deaths = { "Costs of doing business, friend.", "Losses go in the ledger. Nobody likes that column." },
        clean = { "Not one loss. You don't see books that clean very often." },
        heal = { "Do you know what all that mending would cost at Gadgetzan prices? [P] practically paid for the expedition." },
        tank = { "Armor's expensive. Replacing a tank is more expensive. [P] saved the company both." },
        fight = { "Results, friend. [P] delivered results." },
        kill = { "That's what I call a return on investment." },
    },
    gryshka = {
        deaths = { "I'll be pouring something strong for that lot." },
        clean = { "Nobody fell. That's a round on the house, almost." },
        heal = { "I'd wager [P] wanted a drink more than anyone by the end of it." },
        tank = { "[P] will be eating standing up for a while, from the look of it." },
        fight = { "[P] has earned a seat by the fire for that." },
        kill = { "Somebody fetch the good ale." },
    },
    eitrigg = {
        deaths = { "Whatever was lost was given in the company's service." },
        clean = { "Not one fell. That is discipline, not luck." },
        heal = { "The company endured more than steel alone could have borne. [P] saw to that." },
        tank = { "[P] did a soldier's duty: stood where the blows fell, and did not yield." },
        fight = { "[P] fought with honor. That is all a warrior can promise." },
        kill = { "Duty done." },
    },
    felzerul = {
        deaths = { "I count them as the temple's price, and note it." },
        heal = { "Every life [P] kept is one less offering to the Atal'ai." },
        kill = { "One more piece of evidence that the temple can be beaten." },
    },
}
TS.WORLDVIEW.allison = TS.WORLDVIEW.gryshka
TS.WORLDVIEW.thrall = TS.WORLDVIEW.eitrigg
-- by kind of narrator, when they have no own lines
TS.WORLDVIEW_LENS = {
    warm = {
        deaths = { "Still, they came back through the door. That's what matters to me." },
        clean = { "Nobody fell, which is the best kind of tale to hear over supper." },
        heal = { "[P] deserves the first plate of stew, if you ask me." },
    },
    honor = {
        deaths = { "What was lost was a sacrifice, and it is remembered." },
        tank = { "There is honor in standing where the blows fall. [P] stood there." },
        heal = { "To keep one's companions alive is its own kind of courage. [P] had it." },
    },
    soldier = {
        deaths = { "Losses taken, the line held." },
        clean = { "No casualties. That's how it should be done." },
        tank = { "[P] held the front. Nothing else matters as much." },
    },
    cold = {
        deaths = { "Acceptable losses, in the end." },
        fight = { "[P] was useful. I do appreciate useful." },
    },
    spirit = {
        deaths = { "The spirits walked close to them that day." },
        heal = { "The spirits do not mend people. [P] did." },
    },
    gossip = {
        deaths = { "Not ideal. Not the worst I've heard, either." },
        fight = { "Everyone's going to want [P] along next time, you mark my words." },
    },
    record = {
        deaths = { "The losses are entered in the record, as they must be." },
    },
}

------------------------------------------------------------------------
-- Forms start at different places (the first lines of the tale)
--   lament: the cost      military: the objective and its outcome      anecdote: the end, then how they got there
--   portrait: its subject  fellowship: the company's history
-- [DEATHSCAP] "Seven deaths", [MINUTESCAP] "Seventy-seven minutes", [BOSSWORD] "seven bosses", [KILLSCAP] "Two",
-- [TOGETHER] how many runs the old companions have shared
------------------------------------------------------------------------
TS.FORM_LINES.lament = TS.FORM_LINES.lament or {}
TS.FORM_LINES.lament.open = { "[DEATHSCAP] in [D]. I have seen cleaner victories, though few more deserving of the name.",
    "It cost [DEATHSLOW] to see [D] through. That is where this tale has to begin." }
TS.FORM_LINES.lament.openWipes = { "The whole company fell [TIMES] in [D] before it was done. That is where this tale has to begin." }
TS.FORM_LINES.military.open = { "Objective: [FINAL]. Status: fallen. The particulars follow.",
    "[FINAL] has fallen. That much is certain; how it was done is in what follows." }
TS.FORM_LINES.military.openPartial = { "[KILLSCAP] of [D]'s masters have fallen. The objective has not. The particulars follow." }
TS.FORM_LINES.military.close = { "Objective met. [D] will still bear watching.", "The objective is taken. The report is complete." }
TS.FORM_LINES.military.closePartial = { "Objective not met. [D] still holds, and will need another company." }
TS.FORM_LINES.anecdote = {
    open = { "[MINUTESCAP] minutes, [BOSSWORD] and [DEATHSLOW]. That's the whole of it, near enough. Sit down, and I'll tell you the rest.",
             "It ended the way these things usually do: [FINAL] down, and the company on its way out. How they got there is quicker to tell." },
    openSubject = { "[MINUTESCAP] minutes in [D], start to finish. Sit down, and I'll tell you about [P]." },
}
TS.FORM_LINES.fellowship = {
    open = { "These [COUNT] have been through more doors together than I could count. [D] was one more of them.",
             "Old companions are the best kind to have in a place like [D]. This company was made of them." },
}
TS.FORM_LINES.portrait.open = {
    "This is [P]'s tale, though [P] did not go alone.",
    "Of the [COUNT] who went in, it is [P] I keep thinking about.",
    "Of everyone who went in, this is mostly [P]'s tale.",
}

------------------------------------------------------------------------
-- Great deeds and a warning from the guild: how each kind of narrator ends such a tale.
-- [STRENGTH] = what the record shows they were good at, [VOTELOW] = the guild's word ("reckless")
------------------------------------------------------------------------
TS.CONTRAST_CLOSE = {
    warm = { "The company spoke well of [P]'s [STRENGTH], and less well of the rest. I've known adventurers like that. Good to have beside you in a fight, as long as somebody keeps an eye on them." },
    honor = { "[P]'s [STRENGTH] served the company. The guild's word for [HIM] was [VOTELOW], and that is remembered too. A warrior is known by both." },
    soldier = { "Useful in a fight. The guild called [HIM] [VOTELOW]. Both go in the report." },
    cold = { "Effective. The guild found [HIM] [VOTELOW]. Effectiveness and good manners rarely arrive together." },
    spirit = { "Strength and restraint are different gifts. The guild says [P] brought only one of them." },
    record = { "Let the record hold both: [P]'s [STRENGTH], and the guild's word for [HIM], [VOTELOW]." },
    gossip = { "Now, nobody's saying [P] didn't pull [HIS] weight. But the guild's word was [VOTELOW], and the guild doesn't hand those out for nothing." },
}
-- what someone's best card says they were good at
TS.STRENGTH_WORDS = { damage = "strength", bringdown = "strength", cleansweep = "strength", upright = "healing", glasscannon = "strength", pull3 = "strength", pull4 = "strength", pull5 = "strength",
    healing = "healing", dispels = "cleansing", tank = "endurance", repair = "endurance", kicks = "quick hands", windfury = "wind",
    totems = "totems", lootgoblin = "luck", natural100 = "luck", lucky = "luck" }
-- the guild's word, said plainly
TS.VOTE_WORDS = { Reckless = "reckless", Grumbler = "a grumbler", Burden = "a burden", ["Paper Shield"] = "a paper shield",
    ["Loose Thread"] = "a loose thread", Slowfoot = "slow on [HIS] feet", Fledgling = "still learning", Oathbreaker = "an oathbreaker",
    Bandager = "short on healing", ["Dull Blade"] = "a dull blade", Ninja = "a looter of other people's loot", Troll = "a saboteur",
    Deserter = "a deserter", Venomous = "venomous" }
-- the contrasts with titles of their own
TS.CONTRAST_TITLES = {
    { card = "damage", vote = "Reckless", titles = { "Fury Without Rein" } },
    { card = "bringdown", vote = "Reckless", titles = { "Fury Without Rein" } },
    { card = "cleansweep", vote = "Reckless", titles = { "Fury Without Rein" } },
    { card = "healing", vote = "Grumbler", titles = { "Grace Without Patience" } },
    { card = "upright", vote = "Grumbler", titles = { "Grace Without Patience" } },
    { card = "tank", vote = "Oathbreaker", titles = { "The Shield and the Broken Word" } },
    { card = "lootgoblin", vote = "Burden", titles = { "Fortune's Unlikely Favorite" } },
    { card = "windfury", vote = "Slowfoot", titles = { "Strength Worth Waiting For" } },
    { card = "damage", vote = "Fledgling", titles = { "Untempered Steel" } },
    { card = "bringdown", vote = "Fledgling", titles = { "Untempered Steel" } },
    { card = "cleansweep", vote = "Fledgling", titles = { "Untempered Steel" } },
}

------------------------------------------------------------------------
-- Ideas said once a tale (and rested when used in many recent tales), however they're worded
------------------------------------------------------------------------
TS.CONCEPTS = {
    healerKeeps = { "lives were in", "keep everyone standing", "lives kept rather than", "upon whose patience", "kept the company waking",
                    "kept them alive", "kept everyone alive", "keep them upright" },
    tankFront = { "go through [P]", "That was the arrangement", "took the front", "stand between the company and harm", "like a closed door",
                  "what [D] could do to" },
    tankTested = { "threw it at", "kept testing", "kept failing to fall over", "endured, long after" },
    priceWounds = { "price in wounds", "The wounds kept coming" },
    hybridHands = { "mending wounds and making them", "healed with one hand", "of two paths" },
    blacksmith = { "blacksmith", "armorers" },
    ale = { "good ale", "a drink", "seat by my fire", "seat by the fire", "first plate of stew" },
}

------------------------------------------------------------------------
-- Two people. The bond decides the title first; then their specs (both trees of a hybrid count); then classes.
-- Keys: "CLASS:Spec+CLASS:Spec" in alphabetical order of the two halves. [P], [Q] = the two.
------------------------------------------------------------------------
TS.BOND_TITLES = {
    wind = { "The Wind Behind the Blade", "Where the Wind Went, [Q] Followed" },
    steel = { "Steel and Grace", "The Shield and the Mending" },
    history = { "Many Roads Together", "Old Companions", "[P] and [Q], Again" },
    votes = { "Two the Guild Would Gladly Have Back" },
}
local SP = {}
local function pair(a, b, titles) local k = (a < b) and (a .. "+" .. b) or (b .. "+" .. a); SP[k] = titles end
-- same class, two specs
pair("PRIEST:Holy", "PRIEST:Holy", { "The Sacred Chorus", "Two Wells of Grace" })
pair("PRIEST:Discipline", "PRIEST:Holy", { "Mercy and Resolve", "The Prayer and the Ward" })
pair("PRIEST:Holy", "PRIEST:Shadow", { "Between Light and Shadow", "The Twilight Covenant" })
pair("PRIEST:Discipline", "PRIEST:Discipline", { "Twin Wards", "The Sacred Resolve" })
pair("PRIEST:Discipline", "PRIEST:Shadow", { "The Ward and the Whisper", "Faith Against the Void" })
pair("PRIEST:Shadow", "PRIEST:Shadow", { "The Chorus of Whispers", "Voices of the Void" })
pair("SHAMAN:Elemental", "SHAMAN:Elemental", { "The Twin Tempests", "Thunder in Accord" })
pair("SHAMAN:Elemental", "SHAMAN:Enhancement", { "The Storm and the Fang", "Thunder Made Flesh" })
pair("SHAMAN:Elemental", "SHAMAN:Restoration", { "Thunder and Healing Rain", "Two Voices of the Elements" })
pair("SHAMAN:Enhancement", "SHAMAN:Enhancement", { "Brothers of the Fang", "Twin Fangs" })
pair("SHAMAN:Enhancement", "SHAMAN:Restoration", { "The Fang and the Spirit", "Fury and Grace" })
pair("SHAMAN:Restoration", "SHAMAN:Restoration", { "The Ancestral Chorus", "The Sacred Waters" })
pair("WARRIOR:Arms", "WARRIOR:Arms", { "The Twin Blades", "Masters of Steel" })
pair("WARRIOR:Arms", "WARRIOR:Fury", { "Discipline and Fury", "Precision and Wrath" })
pair("WARRIOR:Arms", "WARRIOR:Protection", { "Hammer and Anvil", "The Sword and the Shield" })
pair("WARRIOR:Fury", "WARRIOR:Fury", { "Wrath Unbound", "Blood and Thunder" })
pair("WARRIOR:Fury", "WARRIOR:Protection", { "The Storm and the Wall", "Rage and Resolve" })
pair("WARRIOR:Protection", "WARRIOR:Protection", { "The Twin Bastions", "Iron Upon Iron" })
pair("PALADIN:Holy", "PALADIN:Holy", { "Two Hands of Mercy", "The Sacred Wellsprings" })
pair("PALADIN:Holy", "PALADIN:Protection", { "The Sanctuary of Light", "The Shield and the Saint" })
pair("PALADIN:Holy", "PALADIN:Retribution", { "Mercy and Judgment", "The Two Hands of Justice" })
pair("PALADIN:Protection", "PALADIN:Protection", { "The Hallowed Bastion", "Shields of the Light" })
pair("PALADIN:Protection", "PALADIN:Retribution", { "Justice in Steel", "The Hammer and the Shield" })
pair("PALADIN:Retribution", "PALADIN:Retribution", { "The Twin Judgments", "The Holy Reckoning" })
pair("DRUID:Balance", "DRUID:Balance", { "The Celestial Accord", "Twin Moons" })
pair("DRUID:Balance", "DRUID:Feral", { "Moon and Claw", "The Heavens and the Hunt" })
pair("DRUID:Balance", "DRUID:Restoration", { "Moonlight and Renewal", "Heaven and Earth" })
pair("DRUID:Feral", "DRUID:Feral", { "The Primal Kin", "The Pack Unbound" })
pair("DRUID:Feral", "DRUID:Restoration", { "The Claw and the Grove", "Fang and Fern" })
pair("DRUID:Restoration", "DRUID:Restoration", { "The Eternal Spring", "Roots Entwined" })
pair("MAGE:Arcane", "MAGE:Arcane", { "The Arcane Accord", "Masters of the Weave" })
pair("MAGE:Arcane", "MAGE:Fire", { "The Rune and the Flame", "Knowledge Ignited" })
pair("MAGE:Arcane", "MAGE:Frost", { "The Frozen Rune", "Arcane Winter" })
pair("MAGE:Fire", "MAGE:Fire", { "Two Fires, One Purpose", "The Converging Flame" })
pair("MAGE:Fire", "MAGE:Frost", { "Between Fire and Ice", "Winter and Ember" })
pair("MAGE:Frost", "MAGE:Frost", { "The Eternal Winter", "Twin Blizzards" })
pair("WARLOCK:Affliction", "WARLOCK:Affliction", { "The Twin Torments", "A Thousand Curses" })
pair("WARLOCK:Affliction", "WARLOCK:Demonology", { "The Curse and the Pact", "The Bound Abyss" })
pair("WARLOCK:Affliction", "WARLOCK:Destruction", { "Withering and Ruin", "The Long and Sudden Death" })
pair("WARLOCK:Demonology", "WARLOCK:Demonology", { "The Infernal Covenant", "Masters of the Abyss" })
pair("WARLOCK:Demonology", "WARLOCK:Destruction", { "The Pact and the Pyre", "The Infernal Reckoning" })
pair("WARLOCK:Destruction", "WARLOCK:Destruction", { "The Architects of Ruin", "The Burning Abyss" })
pair("ROGUE:Assassination", "ROGUE:Assassination", { "The Twin Venoms", "The Poisoned Covenant" })
pair("ROGUE:Assassination", "ROGUE:Combat", { "Venom and Steel", "The Poisoned Edge" })
pair("ROGUE:Assassination", "ROGUE:Subtlety", { "Death Without a Whisper", "Venom in the Shadows" })
pair("ROGUE:Combat", "ROGUE:Combat", { "The Dance of Blades", "The Steel Accord" })
pair("ROGUE:Combat", "ROGUE:Subtlety", { "The Blade and the Shadow", "Steel and Silence" })
pair("ROGUE:Subtlety", "ROGUE:Subtlety", { "Shadows Among Shadows", "Neither Seen Nor Heard" })
pair("HUNTER:Beast Mastery", "HUNTER:Beast Mastery", { "Lords of the Pack", "Wild Kinship" })
pair("HUNTER:Beast Mastery", "HUNTER:Marksmanship", { "Fang and Arrow", "Instinct and Precision" })
pair("HUNTER:Beast Mastery", "HUNTER:Survival", { "The Untamed Hunt", "Fang and Snare" })
pair("HUNTER:Marksmanship", "HUNTER:Marksmanship", { "The Twin Arrows", "Precision in Accord" })
pair("HUNTER:Marksmanship", "HUNTER:Survival", { "The Arrow and the Snare", "The Calculated Hunt" })
pair("HUNTER:Survival", "HUNTER:Survival", { "The Patient Predators", "Masters of the Trail" })
-- across classes
pair("SHAMAN:Elemental", "WARRIOR:Arms", { "Thunder and Steel" })
pair("SHAMAN:Elemental", "WARRIOR:Fury", { "Two Faces of Fury" })
pair("SHAMAN:Elemental", "WARRIOR:Protection", { "The Tempest and the Bastion" })
pair("SHAMAN:Enhancement", "WARRIOR:Arms", { "The Wind Behind the Blade" })
pair("SHAMAN:Enhancement", "WARRIOR:Fury", { "Fury Unbound" })
pair("SHAMAN:Enhancement", "WARRIOR:Protection", { "The Fang and the Fortress" })
pair("SHAMAN:Restoration", "WARRIOR:Arms", { "Steel and Spirit" })
pair("SHAMAN:Restoration", "WARRIOR:Fury", { "The Fury and the Remedy" })
pair("SHAMAN:Restoration", "WARRIOR:Protection", { "The Spirit Behind the Shield" })
pair("PRIEST:Holy", "WARLOCK:Affliction", { "Mercy and Malady" })
pair("PRIEST:Holy", "WARLOCK:Demonology", { "The Light and the Pact" })
pair("PRIEST:Holy", "WARLOCK:Destruction", { "Salvation and Ruin" })
pair("PRIEST:Discipline", "WARLOCK:Affliction", { "Resolve Against Ruin" })
pair("PRIEST:Discipline", "WARLOCK:Demonology", { "The Ward and the Pact" })
pair("PRIEST:Discipline", "WARLOCK:Destruction", { "Faith Amid the Flames" })
pair("PRIEST:Shadow", "WARLOCK:Affliction", { "The Shared Torment" })
pair("PRIEST:Shadow", "WARLOCK:Demonology", { "The Whisper and the Pact" })
pair("PRIEST:Shadow", "WARLOCK:Destruction", { "Darkness and Desolation" })
pair("DRUID:Balance", "SHAMAN:Elemental", { "Moon and Thunder" })
pair("DRUID:Balance", "SHAMAN:Enhancement", { "Moon and Fang" })
pair("DRUID:Balance", "SHAMAN:Restoration", { "Celestial Renewal" })
pair("DRUID:Feral", "SHAMAN:Elemental", { "Claw and Tempest" })
pair("DRUID:Feral", "SHAMAN:Enhancement", { "The Primal Accord" })
pair("DRUID:Feral", "SHAMAN:Restoration", { "The Claw and the Spirit" })
pair("DRUID:Restoration", "SHAMAN:Elemental", { "Rain Among the Roots" })
pair("DRUID:Restoration", "SHAMAN:Enhancement", { "The Fang and the Grove" })
pair("DRUID:Restoration", "SHAMAN:Restoration", { "The Twin Wellsprings" })
pair("PALADIN:Holy", "PRIEST:Holy", { "Two Voices of the Light" })
pair("PALADIN:Holy", "PRIEST:Discipline", { "Grace and Resolve" })
pair("PALADIN:Holy", "PRIEST:Shadow", { "Light at Dusk" })
pair("PALADIN:Protection", "PRIEST:Holy", { "The Shield and the Prayer" })
pair("PALADIN:Protection", "PRIEST:Discipline", { "The Sacred Bastion" })
pair("PALADIN:Protection", "PRIEST:Shadow", { "The Light Casts a Shadow" })
pair("PALADIN:Retribution", "PRIEST:Holy", { "Judgment and Mercy" })
pair("PALADIN:Retribution", "PRIEST:Discipline", { "The Hammer and the Ward" })
pair("PALADIN:Retribution", "PRIEST:Shadow", { "Judgment at Twilight" })
pair("MAGE:Arcane", "WARLOCK:Affliction", { "The Rune and the Curse" })
pair("MAGE:Arcane", "WARLOCK:Demonology", { "The Rune and the Ritual" })
pair("MAGE:Arcane", "WARLOCK:Destruction", { "Knowledge and Cataclysm" })
pair("MAGE:Fire", "WARLOCK:Affliction", { "Ember and Affliction" })
pair("MAGE:Fire", "WARLOCK:Demonology", { "The Infernal Flame" })
pair("MAGE:Fire", "WARLOCK:Destruction", { "Flames of Two Origins" })
pair("MAGE:Frost", "WARLOCK:Affliction", { "The Cold Torment" })
pair("MAGE:Frost", "WARLOCK:Demonology", { "Winter and the Pact" })
pair("MAGE:Frost", "WARLOCK:Destruction", { "Frost and Ruin" })
pair("HUNTER:Beast Mastery", "ROGUE:Assassination", { "Fang and Venom" })
pair("HUNTER:Marksmanship", "ROGUE:Assassination", { "The Poisoned Arrow" })
pair("HUNTER:Survival", "ROGUE:Assassination", { "The Patient Death" })
pair("HUNTER:Beast Mastery", "ROGUE:Combat", { "Fang and Steel" })
pair("HUNTER:Marksmanship", "ROGUE:Combat", { "The Blade and the Bow" })
pair("HUNTER:Survival", "ROGUE:Combat", { "Steel and Snare" })
pair("HUNTER:Beast Mastery", "ROGUE:Subtlety", { "The Shadow and the Beast" })
pair("HUNTER:Marksmanship", "ROGUE:Subtlety", { "The Silent Pursuit" })
pair("HUNTER:Survival", "ROGUE:Subtlety", { "The Unseen Hunt" })
TS.SPEC_PAIR_TITLES = SP
-- a hybrid with both trees named (whichever matches better is used; these first)
TS.HYBRID_PAIR_TITLES = {
    ["SHAMAN:Enhancement/Restoration+WARRIOR:Arms"] = { "Spirit and Steel" },
    ["SHAMAN:Enhancement/Restoration+WARRIOR:Protection"] = { "The Spirit Behind the Shield" },
    ["SHAMAN:Enhancement/Restoration+WARRIOR:Fury"] = { "The Fury and the Lifeline" },
    ["PALADIN:Holy+SHAMAN:Enhancement/Restoration"] = { "Two Paths of Grace" },
    ["MAGE:Frost+SHAMAN:Elemental/Restoration"] = { "Thunder, Winter and Renewal" },
    ["DRUID:Feral+SHAMAN:Elemental/Enhancement"] = { "The Primal Tempest" },
    ["PRIEST:Holy/Shadow+WARLOCK:Affliction"] = { "Between Mercy and Torment" },
    ["PRIEST:Discipline+WARRIOR:Arms/Protection"] = { "Steel and Sacred Resolve" },
}
-- when nothing more particular is known: the two classes
TS.CLASS_PAIR_TITLES = {
    ["SHAMAN+WARRIOR"] = { "Wind and Steel", "Thunder and the Blade" }, ["DRUID+SHAMAN"] = { "The Wild and the Wind", "Roots and Rain" },
    ["PALADIN+WARLOCK"] = { "The Light and the Pact", "The Sacred and the Forbidden" }, ["PRIEST+ROGUE"] = { "Prayer and Silence" },
    ["MAGE+WARRIOR"] = { "Steel and Sorcery", "Rune and Blade" }, ["DRUID+HUNTER"] = { "Kindred of the Wild" },
    ["MAGE+WARLOCK"] = { "Two Kinds of Forbidden Knowledge", "The Rune and the Pact" }, ["PRIEST+WARLOCK"] = { "Faith and the Pact" },
    ["PALADIN+PRIEST"] = { "Two Voices of the Light" }, ["HUNTER+ROGUE"] = { "The Bow and the Blade" },
    ["PALADIN+WARRIOR"] = { "Steel and the Light" }, ["PRIEST+WARRIOR"] = { "Steel and Prayer" }, ["DRUID+WARRIOR"] = { "Claw and Steel" },
}
-- imagery for a pair: a line to open with and one to close on
TS.PAIR_MOTIFS = {
    ["SHAMAN+WARRIOR"] = { open = { "Wind and steel are an old partnership. [P] and [Q] went into [D] to prove it again." },
                          close = { "The places change, and the enemies. The wind and the blade remain." } },
    ["DRUID+SHAMAN"] = { open = { "Roots and rain, claw and storm: [P] and [Q] carried the wild into [D] between them." },
                        close = { "Whatever [D] took from the land, the two of them gave a little back." } },
    ["PALADIN+WARLOCK"] = { open = { "One drew on the Light, the other on a pact. Their power came from different places; their purpose that day did not." },
                           close = { "Light and pact, side by side. Stranger alliances have built kingdoms." } },
    ["PRIEST+ROGUE"] = { open = { "A prayer and a whisper went into [D] together." }, close = { "One spoke to the Light, the other kept to the shadows. Both came out." } },
    ["MAGE+WARRIOR"] = { open = { "Steel and runes: [P] and [Q] each brought what the other lacked." }, close = { "Sorcery made the steel sharper, and the steel kept the sorcerer standing." } },
    ["DRUID+HUNTER"] = { open = { "Instinct and tracks: [P] and [Q] read [D] like wild country." }, close = { "Two hunters, of a kind. The wild knows its own." } },
    ["MAGE+WARLOCK"] = { open = { "Two scholars of dangerous things went into [D]." }, close = { "Knowledge has a price. That day, [D] paid it." } },
    ["PRIEST+PRIEST"] = { open = { "Two priests, and two answers to the same question." }, close = { "Dawn and dusk, side by side. The day needs both." } },
}
-- a pair and a place: titles of their own
TS.PAIR_PLACE_TITLES = {
    ["SHAMAN+WARRIOR"] = { ["Alcaz Prison"] = "Where Iron Could Not Hold the Wind", ["The Temple of Atal'Hakkar"] = "Thunder Beneath the Swamp",
                          ["Blackrock Depths"] = "Wind in the Forges" },
    ["DRUID+SHAMAN"] = { ["Maraudon"] = "Rain Among Forgotten Roots", ["Wailing Caverns"] = "Waking the Wild" },
    ["PALADIN+WARLOCK"] = { ["Scholomance"] = "The Light Among Forbidden Pages" },
    ["PRIEST+PRIEST"] = { ["Stratholme"] = "Twilight Among the Ashes" },
    ["HUNTER+ROGUE"] = { ["Zul'Farrak"] = "Footprints Lost to the Sand" },
    ["MAGE+WARRIOR"] = { ["Blackrock Depths"] = "Steel Forged in Sorcery" },
}

------------------------------------------------------------------------
-- What a class (or spec) fights with, for endings that would otherwise be about a warrior's arm:
-- [MEANS] "the elements" / "a steady arm", [WEAPONS] "storm" / "blade"
------------------------------------------------------------------------
TS.CLASS_IMAGERY = {
    WARRIOR = { means = { "a steady arm", "honest steel" }, weapons = "blade" },
    ROGUE   = { means = { "a quiet blade", "patience and a sharp edge" }, weapons = "daggers" },
    HUNTER  = { means = { "a steady aim", "instinct and a sure eye" }, weapons = "arrows" },
    MAGE    = { means = { "the arcane", "patient study" }, weapons = "spells" },
    WARLOCK = { means = { "bargains of [HIS] own", "a darker kind of study" }, weapons = "curses" },
    PRIEST  = { means = { "faith", "prayer" }, weapons = "prayers" },
    SHAMAN  = { means = { "the elements", "the spirits of earth and storm" }, weapons = "storm" },
    DRUID   = { means = { "the wild", "the old balance" }, weapons = "fury" },
    PALADIN = { means = { "the Light", "devotion" }, weapons = "hammer" },
}
TS.SPEC_IMAGERY = {
    ["PRIEST:Shadow"] = { means = { "the shadows" }, weapons = "shadows" },
    ["DRUID:Feral"] = { means = { "tooth and claw" }, weapons = "claws" },
    ["DRUID:Balance"] = { means = { "moon and star" }, weapons = "wrath" },
    ["MAGE:Fire"] = { means = { "fire" }, weapons = "fire" },
    ["MAGE:Frost"] = { means = { "winter's own cold" }, weapons = "frost" },
    ["SHAMAN:Enhancement"] = { means = { "wind and steel together" }, weapons = "storm-touched weapons" },
}
-- general endings for a damage dealer, for when a place's own ending has been told recently
TS.MOTIF_FIGHT_GENERIC = {
    "[D] tested what [P] could do. [P] answered with [MEANS].",
    "Whatever [D] had in store, [P] met it with [MEANS], and that was enough.",
}
-- the general one for someone whose best deed was lifting the others (wind, totems)
TS.MOTIF_SUPPORT_GENERIC = { "Some win their fights alone. [P] won [HIS] by making everyone else stronger." }
