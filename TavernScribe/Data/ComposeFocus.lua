-- TavernScribe 0.38: lines for a telling's center, and Galamav's own library.
-- A shared event (a comeback, a departure) is told through what it meant to the telling's subject: survival for a
-- healer, endurance for a tank, strength for the wind, supplies for the prepared, the guild's word for a vote.
-- Lines may name the fact they need ("!req:cdeathless": the central character never fell; "!req:pairstayed").
local ADDON, TS = ...

local common = {
    turnfn = {
        comeback = {
            supply = { "!req:cdeathless [BOSS] fell only on the [NTH] attempt. Through all of them, [C] stayed on [CHIS] feet.",
                       "[BOSS] held them off for [BWIPES] failed attempts. Long fights are where supplies get spent, and [C] had brought some to spend." },
            strength = { "[BOSS] fell on the [NTH] attempt. When it did, [U]'s blows were part of why, and part of their strength was [C]'s.",
                         "[BOSS] beat them back [BTIMES] before it fell. People remember the attempt that worked; if the wind was behind the weapons then, it was [C]'s." },
            survival = { "[BOSS] threw them back [BTIMES] before the [NTH] attempt held. That is a long time to keep a company on its feet, and keeping it there was [C]'s work.",
                         "[BOSS] fell on the [NTH] attempt. A healer counts that differently from everyone else: as [BWIPES] times the company had to be put back together." },
            endurance = { "[BOSS] threw them back [BTIMES]. [C] went in at the front each time, including the time it worked.",
                          "[BOSS] fell on the [NTH] attempt, and the front was [C]'s on every one of them." },
            fight = { "!req:cdeathless [BOSS] fell on the [NTH] attempt, and [C] was still standing when it did.",
                      "[BOSS] fell on the [NTH] attempt, and [C] was part of every one of them." },
            word = { "The hardest stretch was [BOSS]: [BWIPES] failed attempts before the [NTH] held. A guild remembers who was there for stretches like that when it chooses its words." },
            pair = { "!req:pairstayed [BOSS] fell on the [NTH] attempt, and [C] and [Q] were both still there when it did." },
        },
        departure = {
            word = { "The same company that called [C] [VOTE] had a harder word for [P], who left before the end. Each word means more beside the other.",
                     "The guild handed out two words that night. [VOTE] was [C]'s. The other went to [P], for leaving." },
        },
    },
    identity = { hybridName = { "[P] is [IDENT].", "[P] came as [IDENT]." } },
    lead = { plain = { "[P], [IDENT], was in the company as well.", "[P] was there too, [IDENT].", "The company also had [P], [IDENT]." } },
    portrait = {
        stranger = { "[P] came in a stranger to the guild. The guild sent [HIM] off with a word: [VOTE].",
                     "Nobody in the guild knew [P] at the start of the night. By the end, they had a word for [HIM]: [VOTE]." },
        kindred = { "[P] came in a stranger to the guild. By the guild's own account, [HE] left as one of theirs.",
                    "Nobody in the guild knew [P] when the night began. By its end, the guild counted [HIM] as one of their own." },
    },
    rep = { vote = { "The word the guild chose for [P] was [VOTE].", "[P]'s name came back from the guild with one word beside it: [VOTE]." } },
    payoff = {
        reputation = { "Next time [C] signs on with this guild, the word will be there before [CHE] is." },
    },
}

-- Galamav the Marksman: a veteran writing an after-action report. Disciplined, economical, a rifleman's eye from
-- the back of the line; now and then the person under the soldier shows.
local galamav = {
    clipped = true,
    approach = { outcome = 2.5, character = 1.5, contrast = 1.5, reflective = 1, historical = 1 },
    forms = { military = 2.5, tale = 2, portrait = 1, chronicle = 0.5 },
    themes = { strength = 1.3, resolve = 1.3, lending = 1.2 },
    enter = { plain = { "[COUNT] went in. I have the names.", "The detail numbered [COUNT]." } },
    idea = {
        loyalty = { "I've written a lot of these reports. The hard ones aren't about the enemy." },
        conduct = { "A good shot who won't hold position is a liability with a rifle." },
        resolve = { "Losing a fight is not the same as losing. The report should show the difference." },
        remaining = { "Count who went in. Count who was still there at the end. Start there." },
        balance = { "Most soldiers do one thing. A few can be sent to do two. You note those names." },
        preparation = { "Nobody gets a medal for packing. Plenty of soldiers are alive because someone did." },
        lending = { "Some of the best work on a field never shows up under the name of the one who did it." },
        unfinished = { "Not every report ends with the objective. You write those anyway." },
        endurance = { "Falling isn't failure. Staying down is." },
        familiarity = { "Same ground again. That's how a front works: you take it, and you take it again." },
        efficiency = { "Short report. Those are the good ones." },
        companionship = { "Units that know each other move faster. You can't drill that in a week." },
        discovery = { "First time on new ground. Everyone's slow until somebody isn't." },
        work = { "Nothing to report but the work. I'll report the work." },
        character = { "One name in this report needs more than a line. [C]." },
        reputation = { "The guild has a word for [C]. My job is to say what was around it." },
        reputationWarn = { "The guild put a warning next to [C]'s name. I'll put down what happened and leave the judging to them." },
    },
    payoff = {
        loyalty = { "Those who stayed get the report. The other one gets a line in it." },
        conduct = { "Good aim. Bad conduct. Both go in the report." },
        resolve = { "Thrown back [BTIMES]. Took it on the [NTH]. That's the part I want the new recruits to read." },
        remaining = { "Fewer at the end than at the start. The ones at the end carried the difference." },
        balance = { "Sent to do two jobs. Did both. I'd take [CHIM] on any detail." },
        preparation = { "Supplies don't win fights. They keep the people who win them in the line longer. Note it." },
        lending = { "Put the kills under the names that made them. Put a line under [W]'s name too." },
        unfinished = { "Not finished. Not lost either. We go back." },
        endurance = { "They kept getting up. Some days that's the whole report." },
        familiarity = { "Known ground, held again. Next." },
        efficiency = { "In and out. I wish they were all like this." },
        companionship = { "!req:noleaver They came back together. I've written enough of the other kind to know what that's worth." },
        discovery = { "New ground, mapped and held. Somebody else gets to go in second." },
        work = { "Work done. I'll sign it." },
        workHard = { "Expensive. Done. I'll sign it anyway." },
        character = { "[C]. Remember the name. I will." },
        reputation = { "[VOTE]. The guild's word, not mine. After this report, I'd use it too." },
        reputationWarn = { "The guild's word stands. Next time out, [C] can change it. That's how it works." },
    },
    open = { outcome = {
        unfinished = { "Report: [KILLSCAP] bosses down. Objective not taken." },
        unfinishedNegative = { "[KILLSCAP] bosses down. Objective not taken. There's a name in this report I'd rather not have written." },
        clean = { "Objective taken. Nobody lost. Short report." },
        costly = { "Objective taken. It cost [DEATHS] falls to take it." },
        comeback = { "Objective taken. Not on the first try." },
        plain = { "Objective taken. Details follow." },
    } },
    interp = {
        escalation = { "The easy ones always come first. That's not luck. That's how the field was set." },
        preparation = { "Somebody who sees to their own supply is one less job for the healer." },
        lending = { "You don't see it from the back of the line. I've been at the back. You see it in what lands." },
        clean = { "Nobody lost. I don't write that sentence often enough." },
        ironyHealer = { "The medic goes down more than anyone. Every unit I've known." },
        growth = { "Better than last time. I keep track." },
    },
    turn = {
        comeback = { "[BOSS] threw them back [BTIMES]. They took it on the [NTH] attempt." },
        departure = { "Then [P] left. The company called it desertion, and I'll write it that way." },
    },
    cons = {
        departure = { "Would [HE] have made the difference? Unknown. I don't put guesses in reports." },
        departureCause = { "With [P] gone, the job couldn't be finished. The company said so itself." },
        unfinished = { "Objective not taken. Position noted. We'll need it next time." },
    },
    mil = {
        supply = { "[X] saw to [XHIS] own supply: [XN] potions and remedies used." },
        praise = { "The guild named [P] [VOTE]. I've no reason to argue." },
        losses = { "Losses: [DEATHS] falls." },
        noLoss = { "Losses: none." },
    },
    remained = { "The ones who stayed did the job. They get the last line." },
    gift = { "[P] was good at [SKILL]. That goes in the report too." },
}

-- (0.39) a place finished at last, a guild's mixed verdict, a level gained
local closure = {
    common = {
        open = { historical = { firstFinish = {
            "[PREVTIMES] before, [D] had sent [LEAD] home with the work unfinished. The [VISIT] time, it didn't.",
            "[LEAD] had been into [D] before and never seen the end of it. This was the time that changed.",
        } } },
        idea = { closure = { "Some places have to be walked more than once before they let you reach the end." } },
        payoff = { closure = { "Some roads take more than one walk. This one is finished.", "[D] can stop expecting them back for that. They've seen the end of it." } },
        rep = { mixed = {
            "The guild called [P] [PRAISE], and also [WARN]. A capable fighter and a dependable companion are not always the same thing; the guild's account keeps both.",
            "Those who rode with [P] said [PRAISE], and they also said [WARN]. Both belong in the account.",
        } },
        deeds = { ding = { "Somewhere down there, [P] reached level [N].", "[P] left a level stronger than [HE] arrived, at [N].", "Between one fight and the next, [P] reached level [N]." } },
    },
    galamav = {
        open = { historical = { firstFinish = { "Previous reports from [D]: [PREVN], each marked incomplete. This one isn't." } } },
        idea = { closure = { "Some objectives take more than one detail." } },
        payoff = { closure = { "Close the account on [D]. It has been open long enough." } },
        rep = { mixed = { "[P]: [PRAISE]. Also [WARN]. Capability and reliability are different columns in a report. Both get filled in." } },
    },
    gryshka = {
        open = { historical = { firstFinish = { "[PREVTIMES] [LEAD] came back from [D] with the job half done and a long face. Not this time. This time I heard about it before the door shut." } } },
        idea = { closure = { "Some places make you come back until you get it right." } },
        payoff = { closure = { "Finished, finally. I'm writing it on the board so nobody forgets." } },
        rep = { mixed = { "The guild couldn't make up its mind about [P]: [PRAISE], and [WARN] in the same breath. I've known people like that. Good in a fight, harder to count on." } },
    },
    thrall = {
        open = { historical = { firstFinish = { "[PREVTIMES] the company's road through [D] ended short of its purpose. This time it did not." } } },
        payoff = { closure = { "What could not be finished before has been finished now. That is how a people endures." } },
    },
}
TS.COMPOSE.titles.theme.closure = { "Unfinished No Longer", "The Account Closed", "The End of the Road, at Last", "The [VISITCAP] Time" }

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
merge(TS.COMPOSE.common, common)
TS.COMPOSE.lib.galamav = TS.COMPOSE.lib.galamav or {}
merge(TS.COMPOSE.lib.galamav, galamav)
-- (Eitrigg's preparation payoff no longer infers survival from supplies)
if TS.COMPOSE.lib.eitrigg and TS.COMPOSE.lib.eitrigg.payoff then
    TS.COMPOSE.lib.eitrigg.payoff.preparation = { "Supplied. That is half of any campaign. Remember it." }
end
merge(TS.COMPOSE.common, closure.common)
for _, k in ipairs({ "galamav", "gryshka", "thrall" }) do
    TS.COMPOSE.lib[k] = TS.COMPOSE.lib[k] or {}
    merge(TS.COMPOSE.lib[k], closure[k])
end

-- (0.40) a spec trained for one thing, a run that asked for another: race, class, spec, role and deed in one sentence
merge(TS.COMPOSE.common, { identity = { contrast = {
    heal = { "Though [P] followed the [SPEC] path, it was the restorative side of the [CLASS]'s craft that proved most valuable in [D].",
             "[P] was a [SPEC] [CLASS] by training, but [D] needed mending more than anything else [HE] could offer, and [HE] gave it." },
    tank = { "[P] trained as a [SPEC] [CLASS], but [D] needed someone to stand in front, and [P] stood there.",
             "Though [P] followed the [SPEC] path, the company's front line was where [HE] proved [HIS] worth." },
    heal_DRUID_Balance = { "[P] followed the Balance tradition, though in [D] the [RACE] druid found greater purpose in mending wounds[CURSES] than in calling upon the stars." },
    heal_SHAMAN_Elemental = { "[P] was an Elemental shaman by training, but in [D] the spirits were asked for healing more than lightning, and they answered through [HIM]." },
    heal_PRIEST_Shadow = { "[P] walked the Shadow path, yet in [D] it was the Light in [HIS] hands that kept the company standing." },
    heal_PALADIN_Retribution = { "[P] trained for Retribution, but in [D] the Light was needed for mending, and [HE] turned it that way." },
    tank_DRUID_Balance = { "[P] followed the Balance tradition, but in [D] the [RACE] druid took the bear's place at the front." },
    tank_PALADIN_Retribution = { "[P] trained for Retribution, but [D] needed a shield, and the paladin became one." },
} } })
