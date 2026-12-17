-- TavernScribe: the short forms (0.45.1).
-- An anecdote or a satire tells ONE incident from the record. Each entry below is one whole telling whose lines are
-- written to go together: the hook sets something up and the ending returns to it. The composer picks the incident
-- first (Compose.lua, Plan:chooseIncident), then one telling of it, and walks its slots in order:
--   anecdote: hook, place | act, change | close            (3 passages, at least 70 words)
--   satire:   hook | setup | contra (+ the last boss, if unnamed) | reverse   (4 passages, at least 70 words)
-- A slot may hold one line or several alternatives; "!req:<gate>" lines are used only when the record allows them.
-- A narrator may have tellings of their own (TS.COMPOSE.lib.<key>.short, same shape); otherwise these common ones.
-- Rule 12: a hook in the first line, one concrete detail, a turn or punchline that lands, an ending that means
-- something. Names, numbers, kills and falls come from the record; the scenery and the teller's opinions may not.
-- Tokens as in ComposeVoices.lua: [BOSS] [BWIPES] [BWIPESCAP] [BTIMES] [NTH] the comeback or reversal boss,
-- [X]/[XN]/[XKINDS] the prepared, [K]/[KN] the kicker, [W] Windfury giver and [U] who it helped most,
-- [PREVTIMES] earlier unfinished visits, [VISIT] this visit, [FINAL] the last boss, [D] [COUNT] [KILLS] [VICTORIES].
local ADDON, TS = ...
TS.COMPOSE = TS.COMPOSE or {}

TS.COMPOSE.short = {
    anecdote = {
        -- a boss that put the whole company down twice or more, then fell
        comeback = {
            {
                hook = "There's a patch of floor in front of [BOSS] in [D] that this company knows better than its own bedrolls.",
                place = "[COUNT] of them went down together, and [BOSS] laid every one of them out on that floor [BTIMES] over.",
                act = "They came back a [NTH] time to the same stretch of cold stone, and by then they knew every crack in it.",
                change = "This time it was [BOSS] who stayed down, sprawled across the floor the company had spent the evening getting to know.",
                close = "I tell it because the [NTH] try is the one people remember, and there's only a [NTH] try if nobody goes home after the ones before it.",
            },
            {
                hook = "[BOSS] beat this company [BTIMES] in [D] before anyone thought to take it personally.",
                place = { "!req:noleaver There were [COUNT] in the company, which is [COUNT] people who could have called it a night, and not one of them did.",
                          "[COUNT] of them were down there, and the walk back in after each wipe was long enough to think it over." },
                act = "On the [NTH] pull they went in like the floor owed them something.",
                change = "[BOSS] fell, and what had looked a good deal like stubbornness for most of the evening got to call itself persistence.",
                close = "Most fights are forgotten by supper. The ones that knock you flat [BTIMES] first are the ones you keep.",
            },
        },
        -- a boss that put them down once, then fell on the second pull
        reversal = {
            {
                hook = "[BOSS] won the first round in [D]. Remember that, because it's the only round [BOSS] won all night.",
                place = "[COUNT] of them picked themselves up after that first pull and made the long walk back in.",
                act = "The second pull started the same way the first one had, which is rarely a good sign.",
                change = "It ended differently, though. [BOSS] went down, and the company stayed up to watch it happen.",
                close = "One wipe is a cheap lesson, as lessons go. This company only needed it once, and I've known plenty who needed more.",
            },
            {
                hook = "The first time this company met [BOSS], it ended with every one of them face-down on the stone of [D].",
                place = "There were [COUNT] of them, and the walk back from a wipe is just long enough to decide whether to go again.",
                act = "They went again. The record doesn't say what changed between the two pulls, only that something did.",
                change = "[BOSS] fell on the second try, and the first one stopped being a disaster and became a rehearsal.",
                close = "I keep this one for anyone who loses the first round. The second round is the one that gets told.",
            },
        },
        -- the one who used the most potions, bandages and the like, on a run that took its bosses
        prepared = {
            {
                hook = "Some adventurers pack light. [X] packed for [D] as though [XHE] meant to move in.",
                place = "[COUNT] of them went down together, and only one of them clinked when [XHE] walked.",
                act = { "!req:xkinds By the end of the night [X] had gone through [XKINDS], each one at a moment that seemed to call for it.",
                        "By the end of the night [X] had reached into that pack [XN] times, each one at a moment that seemed to call for it." },
                change = "[D] gave up [VICTORIES] before the evening was out, and the pack went home a great deal lighter than it came.",
                close = "Heroes get the songs. People like [X] get the company home, and I'd rather share a table with the second kind.",
            },
            {
                hook = "[X] reached into [XHIS] pack [XN] times in [D], and not once came up empty-handed.",
                place = "There were [COUNT] in the company, and I'd wager the rest of them were glad of the weight [X] was carrying.",
                act = "Every time a pull turned ugly, [X] went for the pack and went straight back to work.",
                change = "When [D] was done with them, [VICTORIES] to the good, the pack was lighter by every one of those [XN].",
                close = "Count the bosses if you like. I'd rather count what [X] carried in, since somebody ought to.",
            },
        },
        -- the one who interrupted the most spells (five or more), on a run that took its bosses
        kicker = {
            {
                hook = "[K] interrupted [KN] spells in [D]. That's [KN] times somebody down there started a sentence and never got to finish it.",
                place = "[COUNT] of them went in, and one of them spent the whole evening watching hands instead of faces.",
                act = "Whenever a chant started climbing, [K] cut it off before it reached the top.",
                change = "With those spells unsaid the fights came down to blades and stubbornness, and [D] gave up [VICTORIES] that way.",
                close = "Nobody writes songs about an interrupt. I tell it anyway, because the best spells in [D] were the ones nobody heard.",
            },
            {
                hook = "If you want to know what the casters of [D] had planned, don't ask [K]. [KHE] never let them get that far.",
                place = "There were [COUNT] in the company, and only [K] was keeping count of other people's spells.",
                act = "A spell began somewhere in the dark [KN] times, and [KN] times it stopped halfway, with [K] standing next to it.",
                change = "The bosses fell, [KILLS] of them, and a good deal of fire and shadow stayed in the hands that meant to throw it.",
                close = "Next time a dungeon seems strangely quiet, look for whoever is standing nearest the casters. In [D], that was [K].",
            },
        },
        -- Windfury: the shaman whose totem gave the most, and who it helped most
        wind = {
            {
                hook = "There was a wind in [D] that didn't belong to the place. It came off [W]'s totem, and it blew hardest behind [U].",
                place = "[COUNT] of them went down together, and two of them had an arrangement whether they knew it or not.",
                act = "Every so often [U]'s weapon struck twice where it had only swung once, and that second blow was [W]'s doing.",
                change = "By the end of [D], a fair share of what [U] had done carried [W]'s name, written somewhere nobody looks.",
                close = "I tell it so [U] buys the next round for [W]. That seems only fair to me, and I'll be watching to see it paid.",
            },
            {
                hook = "[W] planted the totem and [U] did the harvesting. That's how the good weather worked in [D].",
                place = "There were [COUNT] in the company, and the one standing nearest that totem got the most out of it.",
                act = "Pull after pull, [U] fought inside [W]'s wind, and the extra blows piled up where nobody was counting but the record.",
                change = "The bosses fell, [KILLS] of them, and [U] landed a good many blows [UHE] never actually swung.",
                close = "Ask [U] about [D] and you'll hear about [UHIS] swings. Ask me, and you'll hear about the totem behind them.",
            },
        },
        -- the first time the company finished a place after earlier visits that didn't
        firstFinish = {
            {
                hook = "[PREVTIMES] before, this company walked out of [D] without ever seeing the end of it.",
                place = "[COUNT] of them went back in for the [VISIT] visit, past rooms they knew by heart toward the ones they didn't.",
                act = "They crossed the spot where every earlier trip had ended, and the next room was new to the company.",
                change = "At the bottom of [D] waited [FINAL], and for once the company got to find out how that fight ends.",
                close = "Leaving early only ends an evening. This company came back and ended the place.",
            },
            {
                hook = "There was a door at the bottom of [D] that this company had never walked through. On the [VISIT] visit, they did.",
                place = "[D] had a long memory of this company, all [COUNT] of them, and of every early walk home.",
                act = "The ground they knew went by quickly. The ground they didn't know went by anyway.",
                change = "[FINAL] fell, and [D] stopped being the place that kept sending them home.",
                close = "Every place gets finished eventually by somebody. I'm glad this time it was them, after all those walks back up.",
            },
        },
    },

    satire = {
        -- the expectation: an easy fight; the contradiction: two or more wipes; the reversal: the last line
        comeback = {
            {
                hook = "Every account of [D] I've ever heard calls [BOSS] the warm-up, a fight you do with half your mind still on supper.",
                setup = "[COUNT] of them went in armed, rested and in no particular hurry, which is exactly the right frame of mind for a warm-up.",
                contra = "[BOSS] put them on the floor [BTIMES]. The [NTH] pull is the one that finally brought [BOSS] down, and by then nobody's mind was on supper.",
                reverse = "I still call [BOSS] the warm-up. I've just stopped saying it anywhere this company can hear me.",
            },
            {
                hook = "They say [BOSS] gets easier with practice, and that's the one piece of advice about [D] I can vouch for.",
                setup = "It's sound advice. Every fight is a little kinder the second time, when you know where to stand and which noise means trouble.",
                contra = "This company took it to heart. They practiced on [BOSS] [BTIMES], face-down on the same cold stone, before the [NTH] pull finally went their way.",
                reverse = "So it does get easier with practice, exactly as promised. Nobody ever said how much practice.",
            },
            {
                hook = "There's always a plan for [BOSS], and it's always simple enough to explain on the walk down into [D].",
                setup = "Stand here, hit that, stay out of whatever glows. [COUNT] adventurers can manage that much without being told twice.",
                contra = "[BOSS] told them [BTIMES] anyway, the hard way, and on the [NTH] pull it finally fell.",
                reverse = "The plan was simple, and in the end it worked perfectly. It only needed explaining [BTIMES] first.",
            },
        },
        -- the expectation: disaster; the contradiction: nobody fell at all
        prepared = {
            {
                hook = "[X] went into [D] packed for the worst night of [XHIS] life, and I respect that in an adventurer.",
                setup = { "!req:xkinds It was a sensible precaution. [D] has a reputation, and [X] went through [XKINDS] making sure it never caught [XHIM] short.",
                          "It was a sensible precaution. [D] has a reputation, and [X] reached into that pack [XN] times making sure it never caught [XHIM] short." },
                contra = "Then nobody fell. Not in the first room, not at the last boss, not once in the whole of [D].",
                reverse = "So the worst night of [X]'s life went off without a single fall, and it cost [XHIM] a small fortune in glass.",
            },
            {
                hook = "Every company needs one person who expects the worst. In [D] that was [X], who came prepared to be right.",
                setup = "Prepared means a pack that clinks with every step. [X] dipped into it [XN] times before the evening was through.",
                contra = "And the worst never came. Not one of them fell anywhere in [D], from the first pull to the last.",
                reverse = "[X] was wrong all evening, start to finish, and it's the most expensive way to be wrong that I know of.",
            },
        },
        -- the expectation: the casters' fine speeches; the contradiction: five or more interrupted
        kicker = {
            {
                hook = "The casters of [D] had prepared a great many speeches for this company, some of them quite long.",
                setup = "You could see them working up to it: the hands rising, the light gathering, the first syllable already on its way.",
                contra = "[K] interrupted [KN] of those speeches, and [D] gave up [VICTORIES] while its casters were still clearing their throats.",
                reverse = "I hope the casters of [D] kept their notes. [KN] of their best speeches are still waiting for an ending.",
            },
            {
                hook = "I was raised to let people finish their sentences, and so, I gather, were the casters of [D].",
                setup = "It's the polite way. You let a spell come to its end, you take what it gives you, and you answer in kind.",
                contra = "[K] was not raised that way. [KHE] cut in [KN] times between the first room of [D] and the last, and the bosses fell, [KILLS] of them, mid-sentence.",
                reverse = "Rude, I suppose. But [K]'s company walked out of [D], and the casters with the lovely manners did not.",
            },
        },
        -- the expectation: a place that can't be finished; the contradiction: it was
        firstFinish = {
            {
                hook = "For a while this company had [D] down as impossible, which is a respectable thing for a dungeon to be.",
                setup = "[PREVTIMES] they had gone in and come back out short of the end. That's the kind of record that makes a word like impossible sound reasonable.",
                contra = "On the [VISIT] visit they walked straight through it, and [FINAL] fell like any other boss in any other place.",
                reverse = "[D] was impossible right up until the evening it wasn't, which is how impossible usually goes.",
            },
            {
                hook = "Leaving [D] before the end had become something of a tradition for this company, and I'm fond of a good tradition.",
                setup = "[PREVTIMES] they kept it faithfully: in, down a while, and back out again with the last door still shut.",
                contra = "Then on the [VISIT] visit somebody forgot the tradition, and [FINAL] was left lying at the bottom of [D].",
                reverse = "Traditions are made to be broken, I'm told. This one went down with [FINAL].",
            },
        },
    },
}
