-- TavernScribe: the pieces a tale is built from - who people are (archetypes), running jokes that
-- start early and pay off at the end (threads), why each card was earned, and memory of past visits.
-- Every line here is only used when the recorded numbers back it up.
-- Tokens: [P] name, [HE]/[HIS]/[HIM], [D] dungeon, [FINAL] last boss, [N] number, [ST] a card's stat,
--         [WEAPON] class weapon, [CLASS] class, [IDENT] "a troll mage"
local ADDON, TS = ...

------------------------------------------------------------------------
-- Archetypes: how a person is introduced, from what they actually did
------------------------------------------------------------------------
TS.ARCHETYPES = {
    bulwark = { "!c who had apparently volunteered to learn what [D] could do to [HIS] [WEAPON]",
                "built, it would turn out, like a closed door", "who would stand between the company and harm" },
    lifeline = { "upon whose patience the company would soon become dangerously dependent",
                 "whose hands would rarely stop glowing", "!c who would keep everyone standing, mostly against their will" },
    floor = { "!c who would come to know the floor of [D] intimately", "!c brave, in the way that ends in a corpse run",
              "who would fall more often than anyone" },
    wrecker = { "who would account for more of the company's damage than anyone", "!c whose enthusiasm for violence was hard to miss",
                "who would leave more of [D]'s defenders broken than anyone" },
    twohanded = { "equally comfortable mending wounds and making them", "who healed with one hand and hit with the other",
                  "!c of two paths, and annoyingly good at both" },
    quiet = { "who did the small, necessary things nobody thanks anyone for", 
              "who saw trouble coming and dealt with it before it arrived" },
    rookie = { "a few levels behind the rest, which is how everyone starts", "the least seasoned of the company" },
    oldhand = { "who had shared the road with [LEAD] before", "a familiar face at [LEAD]'s side" },
}

------------------------------------------------------------------------
-- Threads: a running joke or theme, set up early, built in the middle, paid off at the end
------------------------------------------------------------------------
TS.THREADS = {
    -- (0.41) a fighter's signature ability, carried through the dungeon (expedition-wide: never a claim about one boss)
    blade = {
        title = { "[P]'s Edge", "The Blade in [D]" },
        setup = { "[P] came to fight, and [ABILITY] would be [HIS] signature before the day was out.",
                  "[P] carried the company's sharpest answer, and meant to use it." },
        middle = { "Hall after hall, [P]'s [ABILITY] kept finding its mark.", "[P] went on answering [D] with [ABILITY]." },
        payoff = { "[P]'s [ABILITY] had done much of the company's talking by the end.",
                   "By the last fight, [D] had heard a great deal of [P]'s [ABILITY]." },
        plain = { "Much of the company's answer came from [P]'s [ABILITY]." },
    },
    shield = {
        title = { "!c [FINALT] and the Pincushion", "Shield Against [D]", "[P] Stands Firm" },
        setup = { "[P] took the front, and seemed to take it personally.", "Anything that wanted the company would have to go through [P]. That was the arrangement, and [P] kept it." },
        middle = { "!c Every fight kept testing [P]. [P] kept failing to fall over.", "Whatever [D] threw, it threw at [P]. [P] endured, long after lesser defenses might have yielded." },
        payoff = { "!c [P] walked out having taken [N] damage without once meeting the Spirit Healer. [HIS] armor may never recover emotionally.",
                   "!c [N] damage, absorbed by one stubborn [CLASS]. Not a single death. Someone should buy [HIM] a drink.",
                   "[P] took [N] damage, and death never found [HIM]." },
        plain = { "[P] took the worst of it from start to finish, and death never found [HIM].", "Whatever [D] had, it spent on [P]. It was not enough." },
    },
    patience = {
        title = { "The Healer's Patience", "Mending [D]", "What [P] Held Together" },
        setup = { "The company's lives were in [P]'s hands. That would matter more than anyone expected.", "[P]'s part would be measured in lives kept rather than enemies felled." },
        middle = { "The wounds kept coming. So did [P]'s mending.", "[D] exacted its price in wounds. [P] kept paying it back." },
        payoff = { "!c By the end, [P] had restored [N] health to the company, enough to repopulate a modest woodland. The woodland would have been more grateful.",
                   "[P] alone gave [N] healing to keep them upright, and every point of it mattered." },
        plain = { "Every one of them owes [P] at least a drink, and some of them more than one." },
    },
    regular = {
        title = { "!c The Spirit Healer's Regular", "!c [P] Inspects the Floor", "!c Down Again, [P]", "Fall and Rise", "What [D] Asked of [P]" },
        setup = { "Of all of them, [P] would fall the most often.", "!c [D] would come to know [P] better than [P] might have liked." },
        -- (no middle: a fall is told when it starts and when it ends, not counted along the way)
        payoff = { "!c [DEATHS] for [P]. The Spirit Healer will know the face.",
                   "[P] died [TIMES] and came back every time, which is its own kind of courage." },
    },
    cleanser = {
        title = { "Poison Refused", "!c [P] Says No", "The Cure for [D]" },
        setup = { "[D] wanted them sick. [P] had other plans.", "[P] carried cures for things the company hadn't caught yet." },
        middle = { "Poisons and plagues kept landing. [P] kept wiping them away.", "Whatever sickness [D] laid on them, [P] lifted." },
        payoff = { "Something foul took hold, and [N] times [P] cleansed it.", "!c [P] refused [D]'s ailments [N] times. [D] took it badly." },
        plain = { "Much of what [D] laid on them, [P] lifted." },
    },
    -- dispels that mostly stripped the enemy's own enchantments (Purge, Dispel Magic on foes)
    purger = {
        title = { "Power Stripped Away", "What [D] Could Not Keep", "!c [P] Takes It Back" },
        setup = { "[D]'s defenders leaned on their enchantments. [P] was not inclined to let them keep any.", "[P] had an eye for an enemy's borrowed strength." },
        middle = { "Wards and blessings went up among the enemy. [P] took them down again.", "Every enchantment the enemy raised, [P] went looking for." },
        payoff = { "[P] stripped [N] enchantments from the enemy before the end.", "!c [N] enemy blessings, removed by [P] without asking. Rude, and effective." },
        plain = { "The enemy's enchantments did not last long around [P]." },
    },
    -- both: the enemy's wards and the company's afflictions
    dispeller = {
        title = { "Blessed Are the Clean", "Neither Ward Nor Venom", "[P]'s Steady Hand" },
        setup = { "[P] dealt in magic undone: the enemy's wards, and the company's afflictions alike." },
        middle = { "Enemy wards went up and came down; poisons landed and were lifted. [P] saw to both." },
        payoff = { "[N] dispels in all from [P], stripping the enemy's wards and lifting the company's afflictions alike." },
        plain = { "The enemy's wards and the company's afflictions met the same answer: [P]." },
    },
    -- the healer who kept falling: one passage, not a running count
    risen = {
        title = { "The Hand That Rose Again", "Mercy Amid the Fall", "What [P] Held Together" },
        -- (told once, at the end: no setup, no running count)
        payoff = { "[P] fell [TIMES], yet none did more to keep the company standing. There is something to be said for a healer who goes back to the work after tasting defeat.",
                   "Down [TIMES], and still the one whose mending held the company together." },
        plain = { "[P] fell more than once, and kept the company standing anyway." },
    },
    rookie = {
        title = { "[P] Grows Up", "A Level Wiser", "The Making of [P]" },
        setup = { "[P] had the fewest levels in the company. That was about to change.", "[P] came along to learn, and there was plenty here to learn from." },
        middle = { "Somewhere in the fighting, [P] got noticeably harder to kill.", "Somewhere in the fighting, [P] gained a level, and it showed." },
        payoff = { "[P] walked out stronger than [HE] walked in, at level [N].", "[P] reached level [N] in there, and earned every bit of it." },
    },
    kicker = {
        title = { "Silence in [D]", "!c [P] Has Heard Enough", "!c Mid-Sentence" },
        setup = { "[P] had little patience for anyone's incantations.", "In [D], every caster would have to get past [P] first." },
        middle = { "Spells kept starting. [P] kept them from finishing.", "Casters raised their hands. [P] lowered them." },
        payoff = { "!c [N] spells cut off mid-word. Call it a public service.", "[P] stopped [N] spells before they could land. That is [N] things that never happened to the company." },
        plain = { "Spell after spell died in the casters' mouths. [P] saw to that." },
    },
    -- interrupts that silenced the enemy's own healers
    denier = {
        title = { "Denied Salvation", "No Mercy for [D]", "!c [P] Says No to Healing" },
        setup = { "The enemy had healers of its own. [P] had plans for them." },
        middle = { "Each time an enemy reached for a healing prayer, [P] was already there." },
        payoff = { "[P] cut off [N] spells, and [HEALS] of them were the enemy's own healing. That is how fights get shorter.",
                   "Of [N] spells [P] cut short, [HEALS] would have healed the enemy. They didn't." },
        plain = { "The enemy's healers learned to fear [P]." },
    },
}

------------------------------------------------------------------------
-- Why each card was earned, told inside the tale. The card itself (title, numbers, quote) is shown
-- beside the tale, so these lines tell the deed in the narrator's words instead of announcing it.
-- [ST] is the card's stat line ("590,077 damage"); use it sparingly.
------------------------------------------------------------------------
TS.CARD_LINES = {
    -- glory and support
    damage = { "No one brought more force against [D]'s defenders than [P].", "When the fighting was tallied, [P]'s share was the largest." },
    healing = { "No one did more to mend the company's wounds than [P].", "No one gave more back to the company than [P]: [ST]." },
    tank = { "No one took more punishment than [P], and death never once claimed [HIM].", "[D] spent its fury on [P], and [P] was still standing at the end." },
    kicks = { "[ST]: spells that began, and never finished, because of [P].", "Many of the casters' spells ended at [P]'s intervention." },
    purge = { "The enemy's borrowed strength kept vanishing, and [P] was the reason: [ST].", "Whatever the enemy wrapped itself in, [P] took it away again: [ST]." },
    dispelboth = { "[P] worked both sides of the magic: [ST].", "[P] took the enemy's enchantments and lifted the company's afflictions alike: [ST]." },
    dispels = { "Sickness and venom kept finding the company. [P] kept sending them away: [ST].", "What [D] put into their blood, [P] took back out." },
    windfury = { "Wherever [P]'s Windfury Totem stood, the blades around it struck more often.", "The wind fought beside them, and it was [P] who called it." },
    totems = { "The ground near [P] was never bare for long: [ST].", "Totem after totem, [P] kept the company's footing blessed: [ST]." },
    pharmacy = { "[P] reached for potions and bandages more often than anyone: [ST].", "When steel and spells weren't enough, [P] had a bottle or a bandage ready." },
    -- misfortune
    -- (0.40) counts told as words in the sentence, never in brackets
    floor = { "Death found [P] more often than any other companion, [NTIMES] in all, and [HE] got up every time.", "[P] fell [NTIMES], more than anyone, and got up every time." },
    gravity = { "[P] learned, the hard way, what the ground thinks of a long fall." },
    collateral = { "A spell meant to keep the peace was broken, and [P]'s hand was on it." },
    badluck = { "The dice turned their backs on [P]: [ST].", "Fortune found little reason to favor [P]: [ST]." },
    repair = { "[P]'s armor paid for the expedition: [ST].", "!c The blacksmith will be glad to see [P]: [ST]." },
    probation = { "In a school of death, [P] spent the most time studying it: [ST]." },
    lava = { "[P] discovered how the Dark Iron feel about trespassers near the forges." },
    -- luck
    lootgoblin = { "When the dice rolled, they kept landing in [P]'s favor: [ST].", "[P] walked out with more than anyone else had won." },
    lucky = { "The dice smiled on [P]: [ST].", "Fortune leaned close to [P] for a moment: [ST]." },
    natural100 = { "[P] rolled a perfect hundred. The dice may never be so generous again." },
    newthreads = { "[P] left in different armor than [HE] came in with: [ST].", "[P] changed into new gear along the way: [ST]." },
    freshmeat = { "As far as I know, it was [P]'s first time in [D].", "I had never heard of [P] setting foot in [D] before this." },
    -- whole company
    deathless = { "Not one of them fell, from the first step to the last.", "The Spirit Healer waited in vain. Not one of them came." },
    barely = { "It took them [ST] to finish it, and they finished it.", "They were beaten more than once, and won anyway." },
    comeback = { "[ST], and still they came back and won.", "Beaten, and beaten again, and still they won: [ST]." },
    controlledchaos = { "In one fight, a crowd of foes came at them at once, and not one of the company fell: [ST]." },
    captain = { "Edwin VanCleef's ship stayed under the hill. VanCleef did not." },
    chain1 = { "[ST], one fight running straight into the next.", "They kept moving, one fight straight into the next." },
    chain2 = { "[ST], one fight running straight into the next.", "They kept moving, one fight straight into the next." },
    chain3 = { "[ST]. Nobody called for a rest, and nobody got one.", "Fight ran into fight, and nobody called for a rest." },
    chain4 = { "[ST]. Nobody called for a rest, and nobody got one.", "Fight ran into fight, and nobody called for a rest." },
    chain5 = { "They never stopped. [ST], one after another, with no rest at all." },
    pull1 = { "In one fight, a crowd came at them, and [P] did the most to answer it: [ST]." }, pull2 = { "In one fight, a crowd came at them, and [P] did the most to answer it: [ST]." },
    pull3 = { "One fight brought a small army down on them, and [P] did the most to answer it: [ST]." },
    pull4 = { "One fight brought a small army down on them, and [P] did the most to answer it: [ST]." },
    pull5 = { "A host of foes descended on the company in a single battle, and [P] led the answer: [ST]." },
    -- secret combinations
    glasscannon = { "!c No one dealt more damage than [P], and no one fell more often. The two may be related.", "No one dealt more damage than [P], and no one fell more often." },
    luckyidiot = { "!c [P] died the most and looted the most. Death and taxes, as they say.", "[P] fell the most often, and won the most rolls." },
    -- bonds
    familiar = { "[P] and [LEAD] had shared enough roads by now to call it a habit." },
    partners = { "Twenty-five expeditions had made [P] and [LEAD] familiar companions." },
    rideordie = { "Fifty expeditions now, [P] and [LEAD] together. Some bonds are forged slowly." },
}
TS.CARD_LINE_FALLBACK = { "[P] did something worth remembering: [ST].", "[ST], for [P]. That deserves remembering." }

------------------------------------------------------------------------
-- Memory: how many times this company (well, you) has been here
------------------------------------------------------------------------
-- [NTH] = this visit counted ("sixth"), [VISITS] = how many times so far, this one included ("six")
TS.MEMORY = {
    { at = 1, titles = { "Into [D]", "First Steps in [D]" },
      lines = { "As far as I know, [LEAD] had never been here before.", "This was new ground for [LEAD], as far as I know." } },
    { at = 2, titles = { "Once More Into [D]", "Back to [D]" },
      lines = { "Apparently, once had not been enough.", "[LEAD] had been here before. [D] remembered." } },
    { at = 3, titles = { "Familiar Shadows", "The Third Descent" },
      lines = { "This was [LEAD]'s [NTH] time here. The place was becoming a habit." } },
    { at = 5, titles = { "The Familiar Road", "Same Time, Same Place" },
      lines = { "This was [LEAD]'s [NTH] time in [D], and the way down was becoming familiar ground.",
                "!c [VISITSCAP] visits now. The place was starting to feel like a distant relative." } },
    { at = 10, titles = { "A Habit Beneath the Earth", "Regulars" },
      lines = { "[VISITSCAP] journeys into [D] now. I might start naming the company after the place.",
                "!c [VISITSCAP] visits. The difference between adventurers and inhabitants had become largely administrative." } },
    { at = 25, titles = { "The Halls Know Their Names", "Practically Furniture" },
      lines = { "[VISITSCAP] expeditions. Some people collect treasure. [LEAD] seemed to collect [D].",
                "[VISITSCAP] visits. [LEAD] had spent more time in [D] than some of its original residents." } },
    { at = 50, titles = { "The Road Without End" },
      lines = { "[VISITSCAP] times. At some point a place stops being somewhere you visit and starts being somewhere you're from." } },
}
TS.MEMORY_EXTRA = {
    unfinishedBefore = { "There was unfinished business here from last time.", "Last time, [D] had sent [LEAD] home early." },
    record = { "It was [LEAD]'s quickest run here yet.", "Faster than ever before. I noticed, even if nobody else did." },
    returning = { "[P] was back again, which by now surprised no one.", "[P] had been through this with [LEAD] before." },
}

------------------------------------------------------------------------
-- Level-ups and the rest of the toll
------------------------------------------------------------------------
TS.TOLL = {
    levels1 = { "[P] grew stronger in there, and left at level [N].", "Somewhere down there, [P] reached level [N]." },
    levelsMany = { "[LIST] [ALL] came out a level stronger than they went in.", "!c Three cheers, or at least a nod, for [LIST], who [ALL] gained a level in there." },
    gear = { "[P] left with [N] new pieces of gear." },
    repair = { "[P]'s repair bill came to [ST]." },
}

------------------------------------------------------------------------
-- Skyborne: Highborne exiles home from Skywall. Shared, then Windshapers (Horde) and High Order (Alliance).
------------------------------------------------------------------------
TS.SKYBORNE = {
    desc = { "a Skyborne exile, still unused to solid ground", "one of the Skyborne, home after millennia among the clouds",
             "a Skyborne wanderer with the sky still in [HIS] eyes" },
    Horde = { "a Windshaper of the Skyborne, listening for winds that no longer answer", "a Windshaper, trained in the old mysteries of wind and wild" },
    Alliance = { "a High Order Skyborne, dignified even in the mud", "of the High Order, carrying ten thousand years of heritage and a very straight back" },
    classes = { SHAMAN = "a Windshaper shaman, speaking to storms like old friends", MAGE = "a High Order mage, keeper of knowledge older than most kingdoms" },
    moments = {
        all = { "The Skyborne are said to listen for winds even where none blow. If [P] heard any in [D], [HE] kept it to [HIM]self.",
                "For one of the Skyborne, every ceiling is a reminder of how far the sky can be." },
        Horde = { "The Windshapers say that when the winds fall quiet, silence is not without meaning. [D] had a great deal of silence to offer a Windshaper like [P]." },
        Alliance = { "The High Order swore that their survival would never again rest on another's benevolence. [P] fought like someone who meant it." },
        underground = { "For one raised among clouds, this far beneath the earth is a long way from home." },
        elven = { "For [P], ruins like these were not ancient history. They were family history, of a sort." },
        farm = { "Even the most persistent winds eventually change direction. This company, apparently, does not." },
    },
}
