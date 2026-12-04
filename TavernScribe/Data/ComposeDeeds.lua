-- TavernScribe: the composer's material for 0.37.
-- Deeds: what a card stands for, told as the deed itself (never the card's name, never an achievement notice).
-- Hybrid chapters: a hybrid who mostly healed reads differently from one who mostly fought.
-- Ideas for the tellings a player asks for: one person, a pair, a reputation, the place itself.
-- Bridges: a sentence that carries the company's arrangement into the turning point.
-- Merged into TS.COMPOSE (common and the narrators' libraries) when this file loads.
local ADDON, TS = ...

local DEED = {
    windfury = { "[P]'s totem put the wind behind other people's weapons. Much of the company's strength that day began with [HIM] and finished in someone else's hands.",
                 "Some of the hardest blows of the day came from weapons [P] never held. The wind [HE] called did the rest.",
                 "[P] fought, but the larger gift was the one [HE] gave away: a wind that made the others strike harder." },
    pharmacy = { "[P] had come prepared, and the preparation was spent: [ST].",
                 "Remedies are dull to carry and precious to have. [P] carried them, and used them." },
    comeback = { "[BTIMESCAP] the company was turned back by [BOSS], and each time it chose to return. On the [NTH] attempt, it did not need to again.",
                 "Defeat had its say, more than once. The company gave the last word to itself." },
    barely = { "It took them more attempts than anyone would have liked. They finished all the same." },
    totems = { "[P] kept the old tradition of the elements alive in every fight, setting the earth's help down again wherever the company stood.",
               "Totem after totem went into the ground at [P]'s hand. It is quiet work, and the company leaned on it all day." },
    repair = { "[P]'s armor took more of the road than anyone's, and came home showing it. Adventure has a cost, and [HE] paid it in steel.",
               "The blacksmith will have work after this one: [P] brought home armor that had been asked to do a great deal." },
    kicks = { "[P] watched for the moment a spell began and ended it there. The enemy's casters spent the day starting sentences [HE] would not let them finish.",
              "Timing is its own kind of strength. [P] had it, and the enemy's spellcasters learned to hate it." },
    damage = { "When it came to bringing the enemy down, no one in the company did more than [P].",
               "[P] set the pace of the fighting, and the enemy could not keep it." },
    healing = { "The company's wounds were many, and most of them were [P]'s to answer. [HE] answered them.",
                "[P] carried the heaviest responsibility of the day: keeping everyone else in it." },
    tank = { "[P] stood where the enemy struck hardest, and stayed standing from the first fight to the last.",
             "The blows meant for the company found [P] first. None of them put [HIM] down." },
    purge = { "The enemy's wards and blessings did not last long once [P] noticed them.",
              "[P] took the enemy's borrowed power away, one enchantment at a time." },
    dispelboth = { "[P] stripped the enemy's magic and lifted the company's afflictions, and kept doing both." },
    dispels = { "Poison, curse and sickness were all removed by [P] before they could settle in.",
                "[P] undid the enemy's quieter weapons, the ones that work slowly and are noticed late." },
    deathless = { "No one fell. In a place built to kill, that is not luck; it is a company doing its work.",
                  "From the first fight to the last, the company lost no one." },
    controlledchaos = { "A crowd came at them all at once, and the company met it without losing anyone." },
    chain = { "The company moved from fight to fight with hardly a breath between them, and the enemy never found a moment to regroup." },
    pull = { "One fight brought more enemies than any sensible company would choose, and [P] did the most to bring that crowd down." },
    streak = { "For a stretch of the road, the final blow kept landing in [P]'s hands, one after another." },
    floor = { "[P] met the floor more often than anyone else, and got up every time to go on." },
    gravity = { "!c Gravity had a lesson for [P], and taught it the quick way." },
    lava = { "!c The mountain's lava made [P]'s acquaintance, briefly and memorably." },
    glasscannon = { "[P] hit harder than anyone and fell more often than anyone. There is a kind of honesty in that." },
    luckyidiot = { "!c [P] fell more than anyone and came home with more than anyone. Fortune keeps strange accounts." },
    lootgoblin = { "The dice kept choosing [P]. Nobody quite knew why, least of all the dice." },
    lucky = { "[P] rolled nearly as high as a roll can go, and the treasure went home with [HIM]." },
    natural100 = { "[P] rolled a perfect hundred. Some things are not skill, and do not need to be." },
    badluck = { "!c The dice turned their back on [P] at every roll. [HE] kept rolling anyway." },
    newthreads = { "[P] went in wearing one thing and came out wearing something better." },
    freshmeat = { "It was [P]'s first time in [D], and [D] did not go easy on newcomers." },
    familiar = { "[P] and [LEAD] had walked enough roads together that this one felt like another chapter, not a beginning." },
    partners = { "[P] and [LEAD] have shared so many roads that the guild rarely thinks of one without the other." },
    rideordie = { "Fifty roads and more, [P] beside [LEAD]. Some companions become part of the story itself." },
    captain = { "VanCleef's ship carried his ambitions as far as it could. The company ended them on its deck." },
    collateral = { "!c [P] broke something the company had carefully arranged. It was not the enemy." },
    probation = { "!c Scholomance teaches many things. [P] spent the day studying how to die in it, more often than anyone." },
}

-- hybrids by the chapter this run wrote: mostly healing, or mostly fighting (both at once: TS.IDENTITY.HYBRID)
local HYBRID_MODE = {
    ["SHAMAN:Spiritfang"] = {
        heal = { "This road asked more of the healer in [P] than of the fang. [HE] answered with the restorative half of the Spiritfang's calling, and kept the weapon for the moments it could be spared.",
                 "[P] is a Spiritfang, which means [HE] can heal or fight. Today the company needed healing, and [P] gave it." },
        fight = { "The mending could wait; this road wanted the fang. [P] fought in the front, and the wind [HE] called fought beside [HIM].",
                  "[P] left most of the healing to others this time and showed the enemy the other half of the Spiritfang's tradition." },
    },
    ["SHAMAN:Spiritstorm"] = {
        heal = { "[P] kept the storm folded away and let the rain do the work: the company's wounds, one after another." },
        fight = { "This time the rain gave way to lightning. [P] spent the road on the storm half of [HIS] calling." },
    },
    ["SHAMAN:Stormfang"] = {
        fight = { "[P] fought in the front and called the sky down from it, steel and storm from the same pair of hands." },
    },
    ["WARRIOR:Ironfury"] = {
        heal = { "[P] kept the shield up for most of this road; the fury came out only when the line allowed it." },
        fight = { "[P] spent this road on the fury, and the enemy found the shield was mostly a suggestion." },
    },
    ["PALADIN:Dawnshield"] = {
        heal = { "[P] mended more than [HE] shielded this time; the Light came out as healing." },
        fight = { "[P] held the line first, and the Light followed the shield." },
    },
    ["DRUID:Moonclaw"] = {
        fight = { "[P] moved between the moon's power and the claw as the fight required, and the enemy never knew which it would meet." },
    },
    ["PRIEST:Graceward"] = {
        heal = { "Prevention or recovery, [P] gave the company both, and the wounds that got past one met the other." },
    },
}

local common = {
    deed = DEED,
    idea = {
        character = { "Some expeditions are best understood through a single companion.", "A company is many people. Now and then, one of them is worth following closely." },
        partnership = { "Some deeds belong to two people at once, and cannot be told any other way.", "Two companions can make something neither would make alone." },
        reputation = { "The guild keeps a word for some companions. This is the road that earned one.", "A reputation is not given at the gate. It is earned on the road, and named afterward." },
        reputationWarn = { "The guild does not hand out its warnings lightly. This road earned one.", "Not every word the guild keeps is a compliment." },
        place = { "Some places shape the people who go into them as surely as the people shape the tale.", "Before it was a story, it was a place, and the place had a story of its own." },
    },
    payoff = {
        character = { "The others did their part. This was [C]'s road all the same.", "That is the measure of [C] on this road: plain to see, and worth the telling." },
        partnership = { "Neither name stands alone in this account, and neither should.", "Two people, one piece of work. The guild will remember them together." },
        reputation = { "The guild gave [C] a name for this road, and the road agrees with it.", "Names given by a guild tend to stick. This one was earned." },
        reputationWarn = { "The guild has said its piece. What [C] does with it is the next chapter.", "A warning is not a sentence. It is a chance to be proved wrong." },
        place = { "[D] remains what it was. The company left a little less of it standing.", "The place will be there next time. So, by the look of them, will the company." },
    },
    payoff2 = { byClass = {
        SHAMAN = { "The elements answered [C] today. They usually answer those who listen.", "Earth, fire, water, air: [C] asked each of them for something, and none of them said no." },
        WARRIOR = { "Steel is honest. It shows exactly what was asked of it, and [C]'s showed a great deal.", "[C] came out with notched steel and nothing to apologize for." },
        PALADIN = { "The Light keeps its own accounts. [C]'s will read well.", "Hammer, shield and prayer: [C] used all three, and the company was better for each." },
        DRUID = { "The wild does not hurry and does not forget. Neither, it seems, does [C].", "Whatever shape [C] wore, the company knew whose it was." },
        PRIEST = { "Faith is a quiet thing until it isn't. [C]'s was not quiet today.", "[C] prayed, and the prayers did work." },
        MAGE = { "Years of study for an afternoon like this one. [C] would call it a fair trade.", "The spellbook earned its weight today, and so did [C]." },
        WARLOCK = { "Whatever [C] bargained with, the company came out ahead of the bargain.", "Dark arts, honest work. [C] managed both." },
        ROGUE = { "The best of [C]'s work happened where nobody was looking. That is the point.", "[C] was there when it mattered, which is the whole of a rogue's craft." },
        HUNTER = { "[C] chose the targets, and the targets did not get a say.", "Patience, aim, and the beast at [CHIS] side: [C] brought all three home." },
    } },
    rel = {
        partnership = { "[C] and [Q] fought the same road from different sides, and met in the middle.",
                        "Where [C] was, [Q] was rarely far behind, and the company was better for both." },
    },
    turn = {
        reputation = { "That is the road on which the guild came to call [C] what it did." },
    },
    bridge = {
        comeback = { "The arrangement held until the hardest fight of the day.", "All of that was tested soon enough." },
        departure = { "Not everyone stayed to see it through." },
        falls = { "The road was not kind to everyone in it." },
        deed = { "And then came the part of the day the company would remember." },
    },
    open = { character = {
        reputation = { "The guild has a word for [C] now. This is the road that gave it to [CHIM].", "Ask the guild about [C] and you will hear a particular word. This is where it came from." },
        plain = { "[C] went into [D] as [CID], and came out with a road worth telling.", "There were [COUNT] in the company. This account follows [C]." },
    } },
    identity = { hybridName = { "[P] is [IDENT]: two traditions of [HIS] calling in one pair of hands.", "[P] walks the path of [IDENT], which means choosing, fight by fight, which half of that calling the company needs." } },
    lead = {
        plain = { "[P] was with them too, [IDENT], and did [HIS] share of the work." },
        thin = { "[P] was among them, [IDENT].", "[P] went too, [IDENT]." },
    },
}

local NARR = {
    thrall = {
        idea = {
            character = { "I have learned more about my people from one warrior's road than from a hundred reports." },
            reputation = { "The Horde remembers its own. Sometimes it remembers them by a name their companions gave them." },
            partnership = { "I have fought beside companions whose strength I could not separate from my own. This was such a pair." },
        },
        payoff = { character = { "I would be glad to have [C] beside me. That is the highest thing I can say of anyone." },
                   reputation = { "The name the guild gave [C] is an honor. I hope [CHE] carries it well." } },
        bridge = { comeback = { "That bond would soon be tested." } },
    },
    gryshka = {
        rel = { complement = { tankHealer = { "[T] took the knocks and [H] took care of [THIM]. I've seen marriages run on less.",
                                              "[T] went first and [H] kept [THIM] going. I'd bet each of them would tell you the other did the hard part." } } },
        idea = {
            character = { "Now, this one's about [C]. You'll see why." },
            reputation = { "The guild's got a word for [C] now. Here's how they came by it." },
            reputationWarn = { "The guild's got a word for [C], and it isn't the kind you embroider on a pillow." },
            place = { "You've all heard of [D]. Here's what it's like when you're actually in it." },
        },
        payoff = { character = { "So that's [C]. Next round's on [CHIM], if I have anything to say about it." },
                   reputation = { "[C]'s got a name now. I'll be using it whether [CHE] likes it or not." } },

    },
    eitrigg = {
        idea = { character = { "One soldier's record. Read it." }, reputation = { "The guild has named [C]. The record explains why." } },
        payoff = { character = { "[C] did the work. Note it." } },
    },
    tranrek = {
        idea = { character = { "Every venture has one partner worth watching. This time it was [C]." }, reputation = { "A good name is worth money. [C] just earned one." } },
        payoff = { character = { "[C] is a sound investment. I'd put my coin on [CHIM] again." } },
    },
    felzerul = {
        idea = { character = { "The dark watches all who enter it. On this road it watched [C] most closely." }, place = { "Every deep place has a will of its own. [D] has more than most." } },
        payoff = { character = { "The spirits will remember [C]'s name. So will I." } },
    },
    neeru = {
        idea = { character = { "Allow me to direct your attention to [C]. I promise it is worth the effort." }, reputation = { "The guild has given [C] a name. How touching. Let us see whether it fits." } },
        payoff = { character = { "[C], then. I find myself almost impressed. Do not tell anyone." } },
    },
}

local TITLES = {
    portraitOf = { "A Road Worth Following", "[C]'s Road", "One Among the Company" },
    partnership = { "Two Names, One Road", "Side by Side" },
    reputation = { "A Name Well Earned", "What the Guild Called [C]" },
    reputationWarn = { "A Word of Warning", "What the Guild Said" },
    place = { "The Place Itself", "Into [D]" },
}

-- merge (lists are appended; tables are walked)
local function merge(into, from)
    for k, v in pairs(from) do
        if type(v) == "table" and v[1] == nil then
            into[k] = into[k] or {}
            merge(into[k], v)
        elseif type(v) == "table" then
            into[k] = into[k] or {}
            for _, x in ipairs(v) do into[k][#into[k] + 1] = x end
        else
            into[k] = v
        end
    end
end
common.payoff.byClass = common.payoff2.byClass
common.payoff2 = nil
merge(TS.COMPOSE.common, common)
for key, t in pairs(NARR) do
    TS.COMPOSE.lib[key] = TS.COMPOSE.lib[key] or {}
    merge(TS.COMPOSE.lib[key], t)
end
merge(TS.COMPOSE.titles.theme, TITLES)
TS.IDENTITY.HYBRID_MODE = HYBRID_MODE
-- Eitrigg's clipped sentences are his voice, not a fault the editor should smooth away
TS.COMPOSE.lib.eitrigg.clipped = true
