-- TavernScribe: who someone is, in the story's own words. The first stage of the identity catalogue:
--   the class's voice for a deed (the same damage reads differently from a warrior and a rogue), a spec's and a
--   hybrid's imagery, a hybrid that showed both of its sides (only when the numbers show both), two companions
--   whose deeds fit together, a skill set against a serious verdict (in the narrator's voice), and the narrator's
--   own reading of a versatile companion. Race adds a word of cultural colour, never a personality.
-- These are dialogue families, not traits of every player of a class. Only recorded facts pick them.
local ADDON, TS = ...

TS.IDENTITY = {}
local I = TS.IDENTITY

-- the class's voice for the company's leading damage, and for enduring adversity
I.CLASS = {
    WARRIOR = { damage = { "[P] settled disagreements with steel.", "[P]'s steel did most of the arguing, and it did not lose." },
                adversity = { "Steel bends before it breaks. So too did [P] endure." } },
    ROGUE   = { damage = { "By the time [P]'s enemies understood the danger, it was already too late.", "[P] fought the way rogues do: close, quiet, and somewhere the enemy wasn't looking." },
                adversity = { "Even when the company's plans unravelled, [P] found another opening." } },
    HUNTER  = { damage = { "Few escaped [P]'s attention, and fewer escaped [HIS] aim.", "[P] picked targets the way a merchant picks coins: carefully, and all of them." },
                adversity = { "The quarry had proven dangerous. [P] did not abandon the hunt." } },
    MAGE    = { damage = { "[D] was given a lesson in forces it could not contain, and [P] was the one teaching it.", "[P] stood at the back and unmade whatever reached the front." },
                adversity = { "To [P], defeat was merely another problem magic had yet to answer." } },
    WARLOCK = { damage = { "There are powers best left undisturbed. [P] was not of that opinion.", "[P] made [HIS] bargains in private and settled them in public, on [D]'s defenders." },
                adversity = { "Few understand persistence like those used to bargaining with darkness, and [P] understood it well." } },
    PRIEST  = { damage = { "Faith can be a weapon, as [P]'s enemies came to understand.", "[P] prayed, and the enemy suffered for it." },
                adversity = { "Faith was tested in the depths, not merely professed, and [P]'s held." } },
    PALADIN = { damage = { "Judgment fell upon those who stood against the company, and [P] delivered it.", "[P] carried the Light the hard way: at the end of a weapon." },
                adversity = { "The Light offers no promise that the road will be easy. [P] walked it anyway." } },
    DRUID   = { damage = { "[D] learned from [P] that civilization had not tamed the wild.", "The wild came into [D] wearing [P]'s shape." },
                adversity = { "Life finds a way to return, even beneath stone; so did [P]." } },
    SHAMAN  = { damage = { "The elements had found a willing instrument in [P].", "[P] asked the elements for help, and they did not hold back." },
                adversity = { "Storms pass. The earth remains, and so did [P]." } },
}

-- a spec's or a hybrid's imagery for leading the damage (overrides the class line)
I.SPEC = {
    ["SHAMAN:Elemental"]   = { damage = { "[P] brought a storm into [D], and [D] was not ready for it." } },
    ["SHAMAN:Enhancement"] = { damage = { "Every swing [P] made carried something more than the weight of [HIS] weapon." } },
    ["SHAMAN:Restoration"] = { damage = { "The hand that restores life is not incapable of taking it, as [P] showed." } },
    ["SHAMAN:Spiritfang"]  = { damage = { "The ancestors lent strength to [P]'s weapon as readily as they lent mercy to [HIS] hands." } },
    ["SHAMAN:Stormfang"]   = { damage = { "Thunder found its edge in [P], and [D] suffered for it." } },
    ["SHAMAN:Spiritstorm"] = { damage = { "The same elements that sustain life can remind the world how fragile it is. [P] reminded [D]." } },
    ["MAGE:Frost"]         = { damage = { "[D] met a cold it had not prepared for, and its name was [P]." } },
    ["MAGE:Fire"]          = { damage = { "[P] answered [D] with fire, and plenty of it." } },
    ["WARRIOR:Arms"]       = { damage = { "[P] made every swing count, and the enemy felt every one of them." } },
    ["WARRIOR:Fury"]       = { damage = { "[P] fought like a gale with two blades in it." } },
    ["ROGUE:Subtlety"]     = { damage = { "Nobody saw [P] coming, least of all the ones who fell." } },
    ["DRUID:Feral"]        = { damage = { "Something with claws went through [D], and its name was [P]." } },
    ["DRUID:Balance"]      = { damage = { "Moon and star answered [P], and [D] felt the weight of the sky." } },
    ["PRIEST:Shadow"]      = { damage = { "[P] whispered, and [D]'s defenders listened until they fell." } },
}

-- a hybrid showing both of its sides in one run (healing for others AND support or damage), by hybrid name
I.HYBRID = {
    ["SHAMAN:Spiritfang"] = {
        "[P] practised two traditions of the shaman. One lent strength to the weapons of [HIS] companions; the other kept those same hands alive to wield them.",
        "[D] demanded both sides of [P]: the ancestors' mercy for the wounded, and the wind in every blade beside [HIM].",
    },
    ["SHAMAN:Stormfang"] = { "Storm and steel answered [P] alike, and [HE] never had to choose between them." },
    ["SHAMAN:Spiritstorm"] = { "[P] carried both faces of the elements: what destroys, and what renews." },
    ["WARRIOR:Ironfury"] = { "[P] held the line and still found room to tear into it." },
    ["PALADIN:Dawnshield"] = { "Mercy beneath a shield: [P] protected and mended in the same breath." },
    ["DRUID:Moonclaw"] = { "Moonlight and claw: [P] was celestial and primal by turns." },
    ["PRIEST:Graceward"] = { "[P] healed what could not be prevented and prevented what need not be healed." },
}

-- the narrator's own reading of a versatile companion (by narrator id; else the voice's)
I.VERSATILE_NARRATOR = {
    thrall = "A shaman does not serve the elements merely to wield their strength. [P] remembered that strength is also something we lend to others.",
    gryshka = "Between keeping their wounds closed and putting a little extra wind behind their weapons, [P] hardly gave [HIM]self a moment's rest.",
    eitrigg = "[P] served where the company required. The duties changed; the commitment did not.",
    felzerul = "The depths sought to claim their lives. The spirits, through [P], had other designs.",
    tranrek = "A healer who also improves the company's offensive prospects? Now there is an adventurer worth keeping on the payroll.",
}

-- two companions whose deeds fit together (the first is the one who gave, from the numbers)
I.PAIR_WIND = {
    "[Q] supplied the steel. [P] supplied the wind that carried it. [D] had little appreciation for the distinction.",
    "One commanded the wind, the other carried the steel: [P] and [Q].",
}

-- a serious verdict beside a real skill: the skill is acknowledged, the conduct weighs more
I.SKILL = { kicks = "silencing enemy spellcasters", dispels = "unravelling the enemy's magic", heal = "mending wounds",
    tank = "holding the enemy's attention", dmg = "striking hard", support = "strengthening the company" }
I.CONDUCT = {
    default = { "[P] possessed a talent for [SKILL]. Yet skill alone does not make a dependable companion." },
    thrall = { "[P] possessed a talent for [SKILL]. Power without loyalty serves little purpose." },
    eitrigg = { "[P] had a talent for [SKILL]: a capable fighter, but not one the company could depend upon." },
    gryshka = { "[P] was a fine hand at [SKILL], perhaps. Fine company? That was another matter." },
    tranrek = { "[P]'s talent for [SKILL] was useful. [HIS] departure was considerably less so." },
    felzerul = { "Even a gift for [SKILL] may prove a weakness in the company, as [P] proved." },
}
-- a departure judged as desertion: what is recorded, and (only when the player confirmed it) what it caused
I.DEPARTED = {
    "[P] departed before the company's work was finished. The expedition would ultimately fall short of its purpose.",
}
I.DEPARTED_CAUSE = {
    "[P]'s departure left those who remained unable to finish what they had begun.",
}
I.REMAINED = {
    default = { "Remember those who remained." },
    thrall = { "Power is easily admired. Resolve is harder earned. Remember the ones who stayed." },
    eitrigg = { "The ones who held their posts to the end are the ones worth marching with again." },
    gryshka = { "A round for the ones who stayed. The empty chair can buy its own." },
    tranrek = { "Those who stayed get my respect, and a discount. The other one gets neither." },
}

-- preparation (Walking Pharmacy): a deed worth a line even when it's only green
I.PHARMACY = {
    "[P] had come prepared, and spent the preparation. Such work seldom earns songs, but it has its place in any company worth remembering.",
    "[P] went through potions like a merchant through coin.",
}

-- a word of cultural colour by race (verified Horde lore only; none for races whose lore isn't confirmed)
I.RACE_WORD = { Troll = "the loa", Tauren = "the Earth Mother", Orc = "the ancestors", Scourge = "a faith that outlived death", Undead = "a faith that outlived death" }

-- comeback titles: wipes, then the kill
I.COMEBACK_TITLES = { "[WIPES] Defeats, One Reckoning", "The Company Rose Again", "Down, Not Done", "The [NTH] Attempt" }
