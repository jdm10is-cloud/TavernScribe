-- TavernScribe: the narrators' own short tellings (0.45.2; 0.45.3 adds Kin'weelay and the seven new voices;
-- 0.45.4 replaces Rageroar's first telling of five incidents, voice-batch3-patch.md section E).
-- Same shape as Data/ComposeShort.lua, keyed by narrator identity (TS.NARRATORS key), never by voice library:
-- a narrator who borrows another's long-form library still gets only their own short tellings here. A narrator
-- or incident with no entry keeps the common tellings in ComposeShort.lua. Gates, weights, floors and the
-- standard-tale retry are unchanged (Compose.lua). Text: the 0.45.1 short-form voice audit (pass1, the three
-- pass2 reports and pass3-pending7), each block one whole telling; typographic quotes made plain.
local ADDON, TS = ...
TS.COMPOSE = TS.COMPOSE or {}

TS.COMPOSE.shortVoices = {
    neeru = {  -- voice-audit-short-pass1.md
        anecdote = {
            kicker = {
                {
                    hook = "By all means, tell the Warchief who struck the last blow in [D]. If he has a moment afterward, tell him who kept the room quiet enough to strike it.",
                    place = "The Cleft echoes. Down there, a voice carries farther than you'd wish.",
                    act = "[K] cut off [KN] spells before they could be finished.",
                    change = "The company came away with [VICTORIES], which is the part I expect to hear repeated all over Orgrimmar.",
                    close = "Should anyone ask why the casters contributed so little to the account, give them [K]'s name. I'm sure [K] will be delighted to explain.",
                },
            },
        },
        satire = {
            comeback = {
                {
                    hook = "I should like to enter [BOSS] under 'brief disturbances' in my account of [D]. The Warchief has quite enough to read.",
                    setup = "A brief disturbance takes one line. I had already left exactly that much room on the page.",
                    contra = "[BOSS] put the entire company on the stone [BTIMES]. On the [NTH] pull, [BOSS] fell. I can still hear a nib scratching every time I think of that entry.",
                    reverse = "I've kept the one line. The next page is headed 'Further particulars of brief disturbance.'",
                },
            },
        },
    },
    hadrec = {  -- voice-audit-short-pass1.md
        anecdote = {
            reversal = {
                {
                    hook = "Leave a line under [BOSS] in the dispatch from [D]. The first entry says the company fell. I have a second entry to make.",
                    place = "There were [COUNT] on the duty roll. The first account ends with the company on the stone.",
                    act = "They mustered for a second pull. Put that on the same sheet, where the next detail will see it.",
                    change = "On the second pull, [BOSS] fell.",
                    close = "The first line stays. A company reading this before it goes in should know what happened on both pulls, and which one took the keep's defender off the field.",
                },
            },
        },
        satire = {
            comeback = {
                {
                    hook = "I allowed one line for [BOSS] in the dispatch from [D]. A name and its disposition usually fit.",
                    setup = "The paper is rough and the nib catches. That is good reason to keep an entry short when the facts permit it.",
                    contra = "[BOSS] put the company down [BTIMES]. On the [NTH] pull, [BOSS] fell. Each of those pulls goes in the dispatch in the order it happened.",
                    reverse = "The entry for [BOSS] is now one line long. It reads 'See attached sheet.'",
                },
            },
        },
    },
    derrington = {  -- voice-audit-short-pass1.md
        anecdote = {
            kicker = {
                {
                    hook = "Pass this to the relief before the bell. In [D], [K] heard [KN] spells begin and gave none of those [KN] a chance to finish.",
                    place = "You know how a voice travels in a stairwell. By the time it reaches the landing, you can already be late.",
                    act = "[K] cut those spells short while the company was still fighting.",
                    change = "They took [VICTORIES]. The relief will hear that part soon enough from anybody who comes off the road.",
                    close = "When you tell them about [K], start where the spell starts. That's the sound worth listening for.",
                },
            },
        },
        satire = {
            comeback = {
                {
                    hook = "Tell the relief they can call [BOSS] the easy part of [D]. They'll want to know what I mean by easy.",
                    setup = "At a change of watch, easy means I can give you the whole account before the bell and you still have time to do up your coat.",
                    contra = "[BOSS] put the whole company down [BTIMES]. They tried again, and on the [NTH] pull [BOSS] fell. That's the whole account in its shortest form.",
                    reverse = "If you're briefing the relief, start while the bell rope is still hanging loose. It's an easy fight if you have two watches to tell it in.",
                },
            },
        },
    },
    gryshka = {  -- voice-audit-short-pass1.md
        anecdote = {
            prepared = {
                {
                    hook = "Make room for [X] at this end of the bench. Anyone who reached for supplies [XN] times in [D] can have the seat that doesn't wobble.",
                    place = "You can hear dice over a full room in here. I bet you couldn't hear much over a fight down there.",
                    act = "[X] used [XN] helpings from the pack, with a fight on and better things to do.",
                    change = "The company took [VICTORIES]. We'll hear the fellow who landed the last blow soon enough.",
                    close = "Give [X] the first cup while the rest are winding up to tell it.",
                },
            },
        },
        satire = {
            prepared = {
                {
                    hook = "I put a spare mug on the bar for the first one to fall in [D]. [X] had brought supplies in enough to make me think I'd need a whole row of them.",
                    setup = "I do that when I hear a rough tale. Whoever takes the first spill gets something to wash the taste of the floor out of their mouth.",
                    contra = "[X] used supplies [XN] times. The company took [VICTORIES], and nobody fell anywhere in [D].",
                    reverse = "The first one to fall was my spare mug. I knocked it off the bar making room for [X].",
                },
            },
        },
    },
    allison = {  -- voice-audit-short-pass1.md
        anecdote = {
            prepared = {
                {
                    hook = "[X], leave your pack by the hearth for a minute. You reached into it [XN] times in [D]. I think it can stand being out of reach while you have something hot.",
                    place = "The floor by the hearth is dry. My guess is you've been looking at wet stone all evening.",
                    act = "[X] used supplies [XN] times while the company was down there.",
                    change = "They came back with [VICTORIES]. I can keep the bread covered while we hear how that part went.",
                    close = "If the rest of you want seconds, fetch your own plates. [X] has fetched enough for one evening.",
                },
            },
        },
        satire = {
            prepared = {
                {
                    hook = "I had the wrong idea about [X] when I heard how often that pack came open in [D]. I thought I'd better fetch the long bench.",
                    setup = "It's the one by the wall at the Rose. You can lie down on it, provided nobody minds their feet being in the way of the door.",
                    contra = "[X] used supplies [XN] times. The company took [VICTORIES] without a single one of them falling.",
                    reverse = "I did fetch the long bench in the end. It seemed a shame to make the pack stand after all that work.",
                },
            },
        },
    },
    eitrigg = {  -- voice-audit-short-pass2-horde.md
        anecdote = {
            comeback = {
                {
                    hook = "Leave the empty stool where it is. There's room for whoever got up last in [D].",
                    place = "My knees know the sound of mail settling on stone. The ancestors can hear it without my help.",
                    act = "[BOSS] put the company down [BTIMES]. They faced [BOSS] again.",
                    change = "On the [NTH] pull [BOSS] fell. That is how the entry ends.",
                    close = "When you tell it, give the last one to rise as much room as the first. They went back together.",
                },
            },
        },
        satire = {
            kicker = {
                {
                    hook = "The old Horde taught me to let an enemy finish issuing an order.",
                    setup = "If you hear where he means to send his warriors, you know where to stand when they come. I can still hear my old captain saying it over the grind of the whetstone.",
                    contra = "In [D], [K] stopped [KN] spells. The company took [VICTORIES] without waiting for the orders to come out.",
                    reverse = "I'll let my old captain finish. He had a whetstone. The casters had considerably more to work with.",
                },
            },
        },
    },
    thrall = {  -- voice-audit-short-pass2-horde.md
        anecdote = {
            wind = {
                {
                    hook = "When they tell you whose weapon rang loudest in [D], ask who lent it the wind.",
                    place = "At Grommash Hold I can hear air moving under a closed door before I feel it. I think of that small sound when I hear this account.",
                    act = "[W] lent the company Windfury. [U] drew more from it than anyone in the company.",
                    change = "They took [VICTORIES]. Leave a line for the gift as well as the blows.",
                    close = "Read [W]'s aloud first. The wind has already had its turn at being overlooked.",
                },
            },
        },
        satire = {
            comeback = {
                {
                    hook = "I was told [BOSS] could be dealt with in the time it takes a council brazier to go cold.",
                    setup = "I can see the sense in such a measure. It leaves the rest of the evening free for the business that was waiting before [D].",
                    contra = "[BOSS] brought down the entire company [BTIMES]. On the [NTH] pull it was [BOSS] that fell.",
                    reverse = "The brazier is ready for council. Put another shovel of coal on it. We have an account to hear.",
                },
            },
        },
    },
    nara = {  -- voice-audit-short-pass2-horde.md
        anecdote = {
            reversal = {
                {
                    hook = "I'd like to hear the breath they took before they went back to [BOSS] in [D].",
                    place = "Up here on the Rise I can hear the hide on the lodge stir when the wind drops. There is a little space after it.",
                    act = "The company went down to [BOSS] once. They went back into the fight.",
                    change = "The second time it was [BOSS] that fell. The record gives both moments equal space.",
                    close = "Leave a little of that space when you say it aloud. That is where they chose.",
                },
            },
        },
        satire = {
            kicker = {
                {
                    hook = "The first thing an apprentice asks is whether a spell needs a voice with authority.",
                    setup = "If a voice were all that mattered, I could teach a kodo to lead a circle. All it would need is a little encouragement and a good stretch of dry ground.",
                    contra = "[K] broke [KN] casts in [D], and the company came out with [VICTORIES]. Authority seems to have had very little time to speak.",
                    reverse = "Tell the apprentice to bring a stool for [K]. Cancel the kodo.",
                },
            },
        },
    },
    nogg = {  -- voice-audit-short-pass2-horde.md
        anecdote = {
            kicker = {
                {
                    hook = "[K] found the cheapest shutoff switch in [D]. It never needed a spare part.",
                    place = "I've got one of those fancy ones on the bench in the Drag. Smells of hot rubber and takes two hands to get the casing off.",
                    act = "[K] stopped [KN] spells in that place. The company took [VICTORIES].",
                    change = "Funny thing about a switch that works: nobody brings me the screw that fell out.",
                    close = "I'll put [K]'s name on the repair ticket anyway. Used up no stock whatsoever.",
                },
            },
        },
        satire = {
            prepared = {
                {
                    hook = "Listen to that rattle. That's the sound of somebody selling you a bigger emergency kit.",
                    setup = "My supplier swears the measure of a good kit is how impressive it looks when opened. I can give you the price right down to the last brass rivet.",
                    contra = "In [D], [X] used supplies [XN] times. The company took [VICTORIES] without a death on the sheet.",
                    reverse = "I asked my supplier for the plain box that holds whatever [X] had. He offered to stencil EMERGENCY on it for extra.",
                },
            },
        },
    },
    varimathras = {  -- voice-audit-short-pass2-horde.md
        anecdote = {
            comeback = {
                {
                    hook = "Tell me who had reason to be afraid on the [NTH] pull in [D].",
                    place = "There are candles in the Royal Quarter that gutter at the slightest draft. Nobody thanks them for staying lit through dinner.",
                    act = "[BOSS] put out the entire company [BTIMES]. They came back each time.",
                    change = "In the end [BOSS] fell. That is the first interesting thing anyone has said about [BOSS].",
                    close = "If I were setting a watch against that company, I should be very particular about who took the last shift.",
                },
            },
        },
        satire = {
            kicker = {
                {
                    hook = "I trust the casters of [D] prepared a suitably long address for their guests.",
                    setup = "A formal reception takes ages. One waits for the herald, then the titles, then the little pause in which everyone is meant to feel inferior.",
                    contra = "[K] interrupted [KN] spells. The company took [VICTORIES] while their hosts were still trying to get a word out.",
                    reverse = "Send [K] to the next formal reception. I have things to do that evening.",
                },
            },
        },
    },
    goretooth = {  -- voice-audit-short-pass2-horde.md
        anecdote = {
            comeback = {
                {
                    hook = "Throm-ka. Bring me the list with the grease stain. [BOSS] is still on it.",
                    place = "There is a nail in this board that sticks out far enough to catch a glove. Leave the list there until the job's done.",
                    act = "[BOSS] took the company down [BTIMES]. They went to face [BOSS] again.",
                    change = "The [NTH] pull took [BOSS] off the list. Give me the charcoal.",
                    close = "Grunts, leave the earlier marks where they are. Anybody can make the last one look tidy.",
                },
            },
        },
        satire = {
            kicker = {
                {
                    hook = "I had a space on the board for a nice clean account of the spells cast against our grunts in [D].",
                    setup = "I even ruled it. There was a piece of chalk long enough to leave dust all over my hand, right down to the cuff.",
                    contra = "[K] cut off [KN] casts and the company took [VICTORIES]. There is room to spare on my board.",
                    reverse = "Break the chalk in half. Issue [K] the other piece. Apparently that is all an enemy gets.",
                },
            },
        },
    },
    kinweelay = {  -- voice-audit-short-pass2-horde.md
        anecdote = {
            wind = {
                {
                    hook = "Hear da sail rope hum? [U] had a wind worth listening for in [D].",
                    place = "Out at Grom'gol da rope pulls hardest just when the canvas looks like it can take no more. Easy to watch the canvas and miss the rope.",
                    act = "[W] gave da company Windfury and [U] got the most from it.",
                    change = "They took [VICTORIES]. You hear [U] when you tell that part.",
                    close = "Now say [W]. I like to hear where da pull came from.",
                },
            },
        },
        satire = {
            kicker = {
                {
                    hook = "Da casters of [D] were going to sing a long, fine song. That's what a full breath is for.",
                    setup = "You can hear a boatman take that breath before he sings across the water. He expects the shore to wait till he's ready to finish.",
                    contra = "[K] stopped [KN] casts, and da company took [VICTORIES] without waiting for the tune to come round.",
                    reverse = "I'll pay [K] a copper for da song. Same price I pay the boatman when he only takes a breath.",
                },
            },
        },
    },
    faranell = {  -- voice-audit-short-pass2-horde.md
        anecdote = {
            prepared = {
                {
                    hook = "Give me the working inventory from [D]. The one before anybody makes it presentable.",
                    place = "On my slab a rubbed label can tell me more than a fresh one. Something reached for often enough starts to show through the paper.",
                    act = "[X] used supplies [XN] times. The company took [VICTORIES].",
                    change = "That gives me a record of what was used and something useful to ask the person who used it.",
                    close = "Send for [X] before you send for the person with the clean labels.",
                },
            },
        },
        satire = {
            comeback = {
                {
                    hook = "I was assured one exposure to [BOSS] would yield all the useful data.",
                    setup = "I laid out one slide. Damp glass clings to the bench, so I leave myself just enough room at the edge to lift it with a fingernail.",
                    contra = "[BOSS] put the entire company down [BTIMES]. On the [NTH] pull [BOSS] fell. I appear to have underestimated the number of slides.",
                    reverse = "Label the last slide 'single exposure.' File the earlier ones under 'correspondence.'",
                },
            },
        },
    },
    rahauro = {  -- voice-audit-short-pass2-horde.md
        anecdote = {
            comeback = {
                {
                    hook = "The first knot in this cord is for [BOSS]. The last is for the company that went into [D].",
                    place = "Feel how coarse the cord is where I've had to open the twist and braid it back together. Give it a moment under your thumb.",
                    act = "[BOSS] put them all down [BTIMES]. The company went back every time.",
                    change = "At the [NTH] pull, it was [BOSS] that fell.",
                    close = "Pull on the last knot now. The places you thought would give are the ones that hold.",
                },
            },
        },
        satire = {
            kicker = {
                {
                    hook = "A long speech should buy its speaker at least enough time to get to the point.",
                    setup = "I thought that when I was young. I used to draw a line in the dust with my heel for each thing I meant to say.",
                    contra = "In [D], [K] stopped [KN] spells before the casters could finish them. The company took [VICTORIES].",
                    reverse = "If [K] visits the Rise, I shall tell this one standing on a rock. There'll be nowhere to draw my lines.",
                },
            },
        },
    },
    dalar = {  -- voice-audit-short-pass2-horde.md
        anecdote = {
            reversal = {
                {
                    hook = "There are two entries for [BOSS] in the [D] record. The first deserves to stay legible.",
                    place = "Damp at the Sepulcher gets between the leaves of a book. It will lift yesterday's ink if you let the pages touch.",
                    act = "At the first encounter with [BOSS], the entire company fell. They tried again.",
                    change = "The second encounter put [BOSS] among the dead instead.",
                    close = "Keep a slip of dry paper between the entries. I've known scholars who would let the first one blur.",
                },
            },
        },
        satire = {
            comeback = {
                {
                    hook = "I had intended to give [BOSS] one line in the catalogue of [D].",
                    setup = "One line keeps the hand nice and small. A little sand dries the ink and I can have the book shut before the light goes.",
                    contra = "[BOSS] brought down the whole party [BTIMES]. The [NTH] pull ended with [BOSS] dead. I had to leave the catalogue open.",
                    reverse = "There is still one line for [BOSS]. It says 'See appendix: practical objections.'",
                },
            },
        },
    },
    jeneu = {  -- voice-audit-short-pass2-horde.md
        anecdote = {
            wind = {
                {
                    hook = "Someone carried moving air into [D]. I want that name before I hear about the blows.",
                    place = "At Zoram'gar, when a rope creaks above the wash of the water, you can hear what the air is doing even with your eyes shut.",
                    act = "[W] gave the company Windfury. [U] received more of that help than the others.",
                    change = "The company took [VICTORIES]. There will be plenty said about the weapons.",
                    close = "Come sit where the rope is. I will say [W] again, slow enough to hear.",
                },
            },
        },
        satire = {
            kicker = {
                {
                    hook = "I put my ear to the wind, expecting the casters of [D] to have something to say.",
                    setup = "There is an art to listening. You leave room after the first sound, the way you wait between one wave and the next.",
                    contra = "[K] cut off [KN] casts before they ended. The company took [VICTORIES]. I had left a great deal of room.",
                    reverse = "Next time I'll put out two mats. One for me, and one for [K], who can tell me where to stop listening.",
                },
            },
        },
    },
    stonespire = {  -- voice-audit-short-pass2-horde.md
        anecdote = {
            firstFinish = {
                {
                    hook = "The story of [D] used to end in the middle of the path.",
                    place = "I know what it is to have a road in your mind that goes farther than your feet can take you. Even the dust can bring it back.",
                    act = "[PREVTIMES] before, this company had left [D] unfinished. On the [VISIT] visit they finished it.",
                    change = "There is room now for the end they went back for.",
                    close = "I'd have the young ones hear the old ending first. Let them feel what it cost to take another step.",
                },
            },
        },
        satire = {
            comeback = {
                {
                    hook = "I was going to mark [D] on this hide with a single stone for [BOSS].",
                    setup = "It is a good broad hide, though the edge has curled since I laid it out. A single stone keeps the corner down.",
                    contra = "[BOSS] put the company on the ground [BTIMES]. On the [NTH] pull they brought [BOSS] down instead.",
                    reverse = "Bring me the other stones out of the basket. The corner keeps curling up over the part where they went back.",
                },
            },
        },
    },
    brownell = {  -- voice-audit-short-pass2-horde.md
        anecdote = {
            kicker = {
                {
                    hook = "A spell stopped in [D] leaves less work for whoever has to clear the floor.",
                    place = "I know the sound of a bucket handle against a stone step. You can hear it well after the people who made the work have left.",
                    act = "[K] cut off [KN] casts, and the company took [VICTORIES].",
                    change = "Put [K] next to the people who made those kills possible when you write it up.",
                    close = "There is a column for work done. There ought to be one for work spared.",
                },
            },
        },
        satire = {
            comeback = {
                {
                    hook = "The first time I heard [BOSS] mentioned in connection with [D], I allowed one line for the business.",
                    setup = "There was plenty of the paper left. I meant to use it for something that was still going to be a problem by the time the ink dried.",
                    contra = "[BOSS] put the company down [BTIMES]. They got the kill on the [NTH] pull.",
                    reverse = "I have used the rest of the sheet. Turn it over if you want to read about tomorrow.",
                },
            },
        },
    },
    mossmeld = {  -- voice-audit-short-pass2-horde.md
        anecdote = {
            prepared = {
                {
                    hook = "I'm interested in the ordinary things [X] carried into [D]. Remarkable things seldom come labeled.",
                    place = "People glance past the little brown growths on a wall because there's no shine on them. That's how I know where to start looking.",
                    act = "[X] used supplies [XN] times and the company took [VICTORIES].",
                    change = "I would like to hear what was worth reaching for that often.",
                    close = "Leave the relic where it is until I'm done talking to [X].",
                },
            },
        },
        satire = {
            kicker = {
                {
                    hook = "I was hoping the casters in [D] would finish a spell. I wanted to hear how the thing grew.",
                    setup = "You get something similar on a damp wall. At first there is a speck. Leave it alone and a whole pale shelf comes out.",
                    contra = "[K] interrupted [KN] casts. The company left with [VICTORIES] and I'm still waiting to see the shelf.",
                    reverse = "I'll pay [K] to stand beside the mushroom shelf next time I cure leather. Ten minutes of that company and I might at last get a dry boot.",
                },
            },
        },
    },
    vark = {  -- voice-audit-short-pass2-horde.md
        anecdote = {
            wind = {
                {
                    hook = "Even down in [D], a good wind knew where to put its strength.",
                    place = "You can test what the air is doing with a bit of seed fluff. Where it lands tells you more than how hard the branches knock.",
                    act = "[W] gave the company Windfury, and it did more for [U] than anyone else.",
                    change = "They won [VICTORIES]. Those are easy enough to count.",
                    close = "Credit the wind where it started. Next season you'll want to know how it got there.",
                },
            },
        },
        satire = {
            kicker = {
                {
                    hook = "My first thought was to let the spell in [D] grow long enough to find out what kind it was.",
                    setup = "I'd do as much for a new shoot. There is wet soil in the cracks of this table from the last one I brought in to look at.",
                    contra = "[K] cut down [KN] casts before they were finished. The company got [VICTORIES].",
                    reverse = "I have a whole shelf of plants I might have been able to save if I'd met [K] sooner.",
                },
            },
        },
    },
    uthelnay = {  -- voice-audit-short-pass2-horde.md
        anecdote = {
            kicker = {
                {
                    hook = "Dere be a trick to knowing which sound in [D] deserves your ear. [K] has it.",
                    place = "I've heard crystals ring when you can barely see where de light strikes them. Hear that edge and you put down what you're holding.",
                    act = "[K] stopped [KN] spells. That many starts, and none of them paid out for the caster.",
                    change = "[D] yielded [VICTORIES]. Good return for whoever could hear the change in pitch.",
                    close = "I will hear [K] out to the end. Somebody in that place knew what to listen for.",
                },
            },
        },
        satire = {
            comeback = {
                {
                    hook = "I could have priced [BOSS] in [D] off one look. That's what I told myself.",
                    setup = "A crystal can lie to you in fine light. Turn it once against a candle and de crack opens like a mouth.",
                    contra = "[BOSS] dropped everybody [BTIMES]. On de [NTH] pull [BOSS] fell. Now I've had several looks at the bargain.",
                    reverse = "Write 'as seen' on de price. [BOSS] be worth considerably less lying on dat side. I'll throw in de candle if you promise to take the whole lot.",
                },
            },
        },
    },
    felzerul = {  -- voice-audit-short-pass2-horde.md
        anecdote = {
            reversal = {
                {
                    hook = "I keep two marks for [BOSS] in [D]. I could scrape the first away with a nail.",
                    place = "Swamp damp has swelled this board till it almost covers the cuts. You can still feel them if you run a hand across the grain.",
                    act = "[BOSS] brought down the whole company once. They returned to face [BOSS].",
                    change = "On the second pull [BOSS] fell. That mark is the deeper of the two.",
                    close = "Leave the board in reach of whoever has the watch after me. Both cuts belong to their lesson.",
                },
            },
        },
        satire = {
            kicker = {
                {
                    hook = "One of these days I expected a spell from [D] to make it all the way to the end.",
                    setup = "When you stand watch long enough, you know the way a sound comes out of the dark and builds. You prepare for what follows.",
                    contra = "[K] put an end to [KN] casts before they finished. The company took [VICTORIES]. I am still standing here waiting.",
                    reverse = "Change the watch instructions. On hearing the first sound, check whether [K] is on duty before waking anybody.",
                },
            },
        },
    },
    galamav = {  -- voice-audit-short-pass2-horde.md
        anecdote = {
            kicker = {
                {
                    hook = "Can you hold your shot till the last word? [K] had the better answer in [D].",
                    place = "In Kargath the dust gets into the little line where you sight. Wipe it clear and you'll see how small an opening you can use.",
                    act = "[K] interrupted [KN] casts and the company took [VICTORIES].",
                    change = "Those are openings the company got to use before the enemy got its answer in.",
                    close = "Put that on the report where a marksman can find it.",
                },
            },
        },
        satire = {
            comeback = {
                {
                    hook = "I drew [BOSS] on my slate at the sort of range where you expect to fire once.",
                    setup = "The white on the slate had one clean dot. I left the rest bare, just as you leave room for the haze to lift off a distant target.",
                    contra = "[BOSS] brought them all down [BTIMES]. The [NTH] pull killed [BOSS]. My slate took rather more marking than I'd allowed.",
                    reverse = "Before the next briefing, someone sharpen this chalk at both ends.",
                },
            },
        },
    },
    dithers = {  -- voice-audit-short-pass2-horde.md
        anecdote = {
            prepared = {
                {
                    hook = "Wait. What did [X] use in [D]? I can read about the dead later.",
                    place = "Warm stoppered glass has a smell about it, even when there isn't a drop left. Bring me the record while I can still read the marks.",
                    act = "[X] used supplies [XN] times. The company came away with [VICTORIES].",
                    change = "I have underlined the count. There is a reason that part of the account will make it into my notes.",
                    close = "Let me ask [X] what to bring next time.",
                },
            },
        },
        satire = {
            kicker = {
                {
                    hook = "If the casters in [D] are giving demonstrations, I shall want a sample of the finished product.",
                    setup = "I have the glass ready. Tap it with your nail and you can hear how thin it is. Excellent for work where you want to see everything.",
                    contra = "[K] stopped [KN] spells. The company took [VICTORIES]. I have had a disappointing afternoon as far as samples go.",
                    reverse = "Label the empty glass with [K]'s name. I can demonstrate that result quite reliably.",
                },
            },
        },
    },
    kristof = {  -- voice-audit-short-pass2-horde.md
        anecdote = {
            comeback = {
                {
                    hook = "Call the roll from [D] twice before you tell me which way the fight went.",
                    place = "Fog gets into the collar at the watch post. A voice can come out of it sounding a long way off when somebody is standing next to you.",
                    act = "[BOSS] took the whole party down [BTIMES]. The party went back each time.",
                    change = "They killed [BOSS] on the [NTH] pull.",
                    close = "That will do for the fight. Leave me the roll. The report ought to say who answered again.",
                },
            },
        },
        satire = {
            kicker = {
                {
                    hook = "Leave a blank after each spell in the [D] report. That is where I usually put the damage.",
                    setup = "There is space for a few words. More space than I like to see on a night damp enough to make the corners of the paper turn in.",
                    contra = "[K] stopped [KN] casts. The company took [VICTORIES]. The blanks are still quite blank.",
                    reverse = "Very good. I shall send the unused space to the next watch.",
                },
            },
        },
    },
    bashana = {  -- voice-audit-short-pass2-horde.md
        anecdote = {
            firstFinish = {
                {
                    hook = "You can hear where the old account of [D] breaks off if you ask someone to tell it slowly.",
                    place = "It is like rubbing soil away from a little piece of clay and feeling the broken edge under your thumb.",
                    act = "[PREVTIMES] before, this company left it unfinished. They finished on the [VISIT] visit.",
                    change = "We have the other edge of the account now. It belongs with what they told before.",
                    close = "Bring me the old telling, even if nobody remembers it as well. We have something to fit it to.",
                },
            },
        },
        satire = {
            firstFinish = {
                {
                    hook = "I had given the old ending of [D] a place by the fire. It had been there long enough to expect a seat.",
                    setup = "Some accounts get worn like the edge of a hide. You can run a hand over them in darkness and know where they stop.",
                    contra = "[PREVTIMES] before, the company left it unfinished. On the [VISIT] visit they finished and brought us an ending that could keep its place.",
                    reverse = "Move the old ending one seat farther round. It can sit with the things we used to be sure of.",
                },
            },
        },
    },
    zaruk = {  -- voice-audit-short-pass2-horde.md
        anecdote = {
            reversal = {
                {
                    hook = "Two reports on [BOSS] in [D]. I want them both on the table.",
                    place = "Push the lamp nearer. There's dirt in the grain here that looks like ink till you move the light.",
                    act = "The first report has the entire company going down to [BOSS].",
                    change = "The second has [BOSS] dead. Same company went back for the job.",
                    close = "Next time somebody brings me one report and calls the matter settled, I'll put these two in their hands.",
                },
            },
        },
        satire = {
            kicker = {
                {
                    hook = "I had heard the casters of [D] were going to do terrible things to the company.",
                    setup = "It came to me as such news always does. A whisper just loud enough to carry from this side of the yard to the other.",
                    contra = "[K] interrupted [KN] spells. The company took [VICTORIES] and the terrible things never reached the ends of their sentences.",
                    reverse = "Send the account back the way it came. Have [K] decide how much of it gets through.",
                },
            },
        },
    },
    borstan = {  -- voice-audit-short-pass2-horde.md
        anecdote = {
            prepared = {
                {
                    hook = "If [X] asks for a place by my pot after [D], move over.",
                    place = "I can tell you who'll boast about the meat. I want the one who remembers what else went in before the fat had finished hissing.",
                    act = "[X] used supplies [XN] times. The company took [VICTORIES].",
                    change = "That's a pair of hands I'd trust when there's work to do and everything on the table looks equally urgent.",
                    close = "Sit close, [X]. Tell me what you ran through first.",
                },
            },
        },
        satire = {
            kicker = {
                {
                    hook = "The casters of [D] were going to give the company a taste of the house specialty.",
                    setup = "I expected them to take their time. You draw the fat out slow if you want the whole room to smell what's coming.",
                    contra = "[K] stopped [KN] spells. The company took [VICTORIES]. The house never got its specialty off the fire.",
                    reverse = "You can tell [K] I said thanks. If they ask why my pot's empty, say I watched and learned.",
                },
            },
        },
    },
    voidglare = {  -- voice-audit-short-pass2-horde.md
        anecdote = {
            kicker = {
                {
                    hook = "In the [D] account I found [KN] casts missing their endings. [K] can explain the omissions.",
                    place = "I have scraped an ink blot off a leaf thin enough to see the lamp through. It is easy to mistake an omission for an accident.",
                    act = "[K] interrupted those spells, and the company took [VICTORIES].",
                    change = "I've left the gaps visible in my copy. They are the part worth examining.",
                    close = "Have [K] present the omissions. I expect the resulting lecture will be brief.",
                },
            },
        },
        satire = {
            comeback = {
                {
                    hook = "I allowed [BOSS] a footnote in my notes on [D].",
                    setup = "If you give every objection the whole page, your reader starts to think you arrived with no argument. The nib I chose was accordingly very fine.",
                    contra = "[BOSS] defeated the entire company [BTIMES]. The argument concluded on the [NTH] pull, with [BOSS] dead.",
                    reverse = "The footnote has been moved to the top of the page. The argument fits very nicely underneath it.",
                },
            },
        },
    },
    melisara = {  -- voice-audit-short-pass2-horde.md
        anecdote = {
            comeback = {
                {
                    hook = "Skip to the line where [BOSS] falls in [D]. Now bring the account back here.",
                    place = "I want the marks above it while the lamp is still burning. There is a little ash drinking up the light at the edge of the flame.",
                    act = "[BOSS] brought the entire company down [BTIMES]. They went back.",
                    change = "The kill came on the [NTH] pull. There's your line again.",
                    close = "If somebody asks me when they had it won, I'll show them how far up the page they could have stopped.",
                },
            },
        },
        satire = {
            kicker = {
                {
                    hook = "I thought the casters in [D] might say something worth repeating.",
                    setup = "You learn very little from hearing an enemy draw in a breath. It's the sound that follows that tells you whether to stay close or step back.",
                    contra = "[K] cut off [KN] casts and the company took [VICTORIES]. I got my breathing lesson.",
                    reverse = "Next time send [K] with the questions. There can't be much danger of a long interview.",
                },
            },
        },
    },
    kromrosh = {  -- voice-audit-short-pass2-horde.md
        anecdote = {
            comeback = {
                {
                    hook = "Tell me who went back into [D] before you tell me who held it.",
                    place = "There is room by this fire. You can see the sparks jump when the wood settles, even from the spot I keep clear.",
                    act = "[BOSS] put the whole company down [BTIMES]. Each time they went back to face [BOSS].",
                    change = "On the [NTH] pull [BOSS] fell. I can hear the news plainly now.",
                    close = "Tell it from the clear spot. I want everybody to hear the part where they returned.",
                },
            },
        },
        satire = {
            kicker = {
                {
                    hook = "I left the enemy in [D] a line in the report to tell us what they meant to do.",
                    setup = "There is plenty of room under it. I thought a careful reader might learn something from the sounds that came before the harm.",
                    contra = "[K] stopped [KN] casts. The company took [VICTORIES], and the first line has taken care of the rest of the sheet.",
                    reverse = "Put [K] on the report. Put the enemy down as 'requested more time.'",
                },
            },
        },
    },
    mayena = {  -- voice-audit-short-pass2-horde.md
        anecdote = {
            firstFinish = {
                {
                    hook = "Show me the piece of [D] the earlier accounts leave blank.",
                    place = "A crystal changes at the edge when I turn it to this lamp. I know more about that than about what anyone saw down there.",
                    act = "[PREVTIMES] before, they left [D] unfinished. On the [VISIT] visit they finished.",
                    change = "We have an account from people who reached the end now. I can put it beside the earlier ones.",
                    close = "When I catch myself filling in the gap, I'll ask them to turn it to the light.",
                },
            },
        },
        satire = {
            kicker = {
                {
                    hook = "I had thought to study [D] by the sound of one complete spell.",
                    setup = "Some crystals have a good clear note when touched. Hold one wrong and what you hear is mostly your own thumb getting in the way.",
                    contra = "[K] stopped [KN] casts. The company earned [VICTORIES]. I have the beginning of a very thorough collection of beginnings.",
                    reverse = "I'll label it with [K]'s name. A thumb seems to be exactly what I was measuring.",
                },
            },
        },
    },
    mekkatorque = {  -- voice-audit-short-pass2-alliance.md
        anecdote = {
            kicker = {
                {
                    hook = "Put the demonstration on hold! I've found someone who can stop a spell before it reaches the noisy part.",
                    place = "When I set a hood down on the bench after a trial, I can hear the screws roll toward the gap. It pays to know that sound at once.",
                    act = "[K] interrupted [KN] casts in [D]. The company took [VICTORIES].",
                    change = "Think of the number of things they got to finish while somebody else was stuck at the beginning.",
                    close = "Yes, I'll still give my demonstration. [K] may stand by the switch.",
                },
            },
        },
        satire = {
            comeback = {
                {
                    hook = "I drew [BOSS] in [D] as a one-cycle demonstration. See that lovely short arrow?",
                    setup = "You can make it out through a surprisingly thick layer of workshop smoke. That's sound drafting, and it leaves the rest of the board for results.",
                    contra = "[BOSS] put the company down [BTIMES]. On the [NTH] pull they brought [BOSS] down. Hand me the eraser by its clean end.",
                    reverse = "A small drafting correction. The short arrow now goes around the back of the board.",
                },
            },
        },
    },
    magni = {  -- voice-audit-short-pass2-alliance.md
        anecdote = {
            comeback = {
                {
                    hook = "Hear the hammer bounce? The first strike doesna always get a say in how the work ends.",
                    place = "There's a black scale that comes off hot iron and stays warm on the floor long after ye've brought the piece back up.",
                    act = "In [D], [BOSS] put the whole company down [BTIMES]. They took another turn at it each time.",
                    change = "The [NTH] pull finished [BOSS]. There's the piece ye were waiting to see.",
                    close = "Set it by the hammer. Anybody who comes to admire it should get a look at the floor, too.",
                },
            },
        },
        satire = {
            kicker = {
                {
                    hook = "I was promised a fine long song from the casters of [D]. I set out a chair for the occasion.",
                    setup = "A king's chair will take a while to warm. I had a cloak laid over it and expected tae settle in properly.",
                    contra = "[K] stopped [KN] spells, and the company took [VICTORIES]. I could still feel the cold through the cloak.",
                    reverse = "Send the chair to [K]. It's plain who decided when the performance was over.",
                },
            },
        },
    },
    gryan = {  -- voice-audit-short-pass2-alliance.md
        anecdote = {
            kicker = {
                {
                    hook = "Ask who kept the fence wire from snapping in [D]. I heard plenty about who brought the hammer.",
                    place = "Once that wire's under strain, it sings right into your gloves. Anybody who has pulled a post knows how little time you get to do something about it.",
                    act = "[K] stopped [KN] spells. The company took [VICTORIES].",
                    change = "There's your hammer story. Here's the name I'd put next to it when you tell it around Sentinel Hill.",
                    close = "If [K] ever needs a hand with a fence, I've got wire.",
                },
            },
        },
        satire = {
            comeback = {
                {
                    hook = "I figured [BOSS] in [D] for the kind of job you could finish before milking.",
                    setup = "You know the sort. You go out in your work boots and leave the good ones by the stove, expecting to see them again while they're warm.",
                    contra = "[BOSS] laid out the company [BTIMES]. It took the [NTH] pull to bring [BOSS] down.",
                    reverse = "If anybody asks why my good boots are cold, say somebody had to milk the cow while I listened to the whole account.",
                },
            },
        },
    },
    benedictus = {  -- voice-audit-short-pass2-alliance.md
        anecdote = {
            reversal = {
                {
                    hook = "Read the first entry on [BOSS] in [D] aloud. The second will wait.",
                    place = "At the Cathedral, a hand laid on the rail can feel the wood worn smooth by those who came before. Give that first line the same patience.",
                    act = "[BOSS] struck down the whole company once. They returned to meet [BOSS] again.",
                    change = "The second battle ended with [BOSS] fallen. I am glad to hear it.",
                    close = "Keep the first entry for the one who comes in thinking everyone else found it easy.",
                },
            },
        },
        satire = {
            kicker = {
                {
                    hook = "I had allowed the casters of [D] a full reading. I assumed they would bring something substantial.",
                    setup = "The choir knows the weight of that pause before a voice comes in. A man can hear his cuff on the wood while he waits.",
                    contra = "[K] interrupted [KN] spells. The company took [VICTORIES]. No one appears to have needed the full reading.",
                    reverse = "I shall give the unused time back to the congregation. I expect [K] already did.",
                },
            },
        },
    },
    marandis = {  -- voice-audit-short-pass2-alliance.md
        anecdote = {
            wind = {
                {
                    hook = "There was a wind in [D] worth tracing to its root.",
                    place = "A seed makes very little sound when it lands. I look where it comes to rest, then back to where the gust could have lifted it.",
                    act = "[W] brought Windfury. It did more for [U] than anyone else in the company.",
                    change = "They took [VICTORIES], and there will be an account of the blows that won them.",
                    close = "When you turn over [U]'s account, leave a space for [W] on the other side.",
                },
            },
        },
        satire = {
            kicker = {
                {
                    hook = "I thought I might learn what sort of spell [D] was growing if I gave it time to flower.",
                    setup = "A patient gardener leaves an unfamiliar shoot alone until it shows what it is. Then you bring it around where everybody can look at it. You can smell the sap on a blade where someone was less patient.",
                    contra = "[K] stopped [KN] spells. The company took [VICTORIES].",
                    reverse = "Tell [K] I concede the point. If these seedlings start taking prisoners, I'll prune them sooner.",
                },
            },
        },
    },
    brohann = {  -- voice-audit-short-pass2-alliance.md
        anecdote = {
            comeback = {
                {
                    hook = "The part of [D] I want to hear is what the boots had to do.",
                    place = "I've sat on a pack and wrung out a sock with the rest of the road still ahead. Ye get to know the weight of the next mile.",
                    act = "[BOSS] put the company down [BTIMES]. They went back in every time.",
                    change = "On the [NTH] pull [BOSS] fell. They earned that bit of the story.",
                    close = "Give it to them with the wet miles still in it. They walked every one.",
                },
            },
        },
        satire = {
            prepared = {
                {
                    hook = "I'd have called [X]'s load for [D] a mite heavy. I'm usually dead right about what fits on a pack.",
                    setup = "I can tell by the strain on a strap. Once it starts making that little pop, ye're a long way from enjoying the scenery.",
                    contra = "[X] used supplies [XN] times. The company took [VICTORIES] and nobody died. Makes a persuasive sound when you put it like that.",
                    reverse = "I've shortened my advice to travelers. Buy a better strap.",
                },
            },
        },
    },
    valorfist = {  -- voice-audit-short-pass2-alliance.md
        anecdote = {
            reversal = {
                {
                    hook = "Hang both reports on [BOSS] in [D] where a recruit can see them from the fire.",
                    place = "The damp will curl the paper. Use a tack at the bottom as well as the top if you want the second entry to stay in sight.",
                    act = "[BOSS] took down the whole company on the first pull. They went back.",
                    change = "On the second, [BOSS] fell. The same company stands behind both reports.",
                    close = "I want the recruits to see where the first report ends and where the first company decided it didn't.",
                },
            },
        },
        satire = {
            kicker = {
                {
                    hook = "I gave the casters in [D] a full watch on the schedule. I expected to hear from them for some time.",
                    setup = "That schedule is a miserable thing to write in the cold. Your hand goes numb, the ink thickens, and someone always wants one more square.",
                    contra = "[K] stopped [KN] spells. The company took [VICTORIES]. There will be no relief required for the casters.",
                    reverse = "I gave their square to [K]. First time I've heard of anyone relieving the enemy of an entire watch.",
                },
            },
        },
    },
    magellas = {  -- voice-audit-short-pass2-alliance.md
        anecdote = {
            firstFinish = {
                {
                    hook = "Fetch the old folio on [D]. I want the leaf that ends halfway down.",
                    place = "Feel where the paste dried under the corner. A man can turn right over a blank and spend years assuming somebody else filled it.",
                    act = "[PREVTIMES] before, the company left it unfinished. The [VISIT] visit finished the place at last.",
                    change = "Now the Hall of Explorers has an account that reaches the end.",
                    close = "Bind it after the blank page, lad. The blank's got a provenance of its own.",
                },
            },
        },
        satire = {
            kicker = {
                {
                    hook = "I allowed an entire drawer for completed spells from [D].",
                    setup = "A proper drawer has a baize lining, so a fragment can sit on it without rattling when I pull the handle. I paid to have that done. There's enough room left beside the baize for somebody to put a label in a fine large hand.",
                    contra = "[K] stopped [KN] casts. The company took [VICTORIES] and the drawer remains in particularly good order.",
                    reverse = "I've relabeled it 'Catalogue of interruptions.' It holds every one beautifully.",
                },
            },
        },
    },
    shaw = {  -- voice-audit-short-pass2-alliance.md
        anecdote = {
            kicker = {
                {
                    hook = "In the [D] dispatch, read for the words that never got sent.",
                    place = "A seal can look fine until you lift it. I've found a folded scrap underneath where the only useful line was kept out of sight.",
                    act = "[K] stopped [KN] casts. The company took [VICTORIES]. There's plenty of noise on the rest of the page.",
                    change = "I'd put [K] in the margin where a careful reader will find the name.",
                    close = "Let the dispatch make a big thing of the kills. We know what the seal is for.",
                },
            },
        },
        satire = {
            comeback = {
                {
                    hook = "I left one dead drop for the report on [BOSS] in [D]. One brick ought to cover a short assignment.",
                    setup = "There's a scrape on the brick where it lifts. Keep the paper flat and nobody can tell what you've put there.",
                    contra = "[BOSS] put the whole company down [BTIMES]. The kill came on the [NTH] pull. The report has become surprisingly thick.",
                    reverse = "Next time use the brick for the summary. The earlier pulls can have the wall.",
                },
            },
        },
    },
    gershala = {  -- voice-audit-short-pass2-alliance.md
        anecdote = {
            firstFinish = {
                {
                    hook = "The older accounts of [D] all end before the question I asked.",
                    place = "Paper here takes the damp from the shore. I turn the old leaves by the dry corner so they do not tear away where the writing stops.",
                    act = "[PREVTIMES] before, the company left it unfinished. On the [VISIT] visit they saw it through.",
                    change = "I can ask my question of a company that reached the end now.",
                    close = "Keep their words beside the empty place. Someone will want to know how long we waited for them.",
                },
            },
        },
        satire = {
            kicker = {
                {
                    hook = "I thought the spellcasters of [D] might give us a complete example to put in the archive.",
                    setup = "I had even ruled a place for its last line. The dry scrape of that ruler carries farther than you'd think in this room.",
                    contra = "[K] interrupted [KN] spells. The company came away with [VICTORIES]. I have fine examples of how to begin.",
                    reverse = "I've entered [K] as the author of the endings. We will save a great deal of ink on attribution.",
                },
            },
        },
    },
    raleigh = {  -- voice-audit-short-pass2-alliance.md
        anecdote = {
            reversal = {
                {
                    hook = "There are two things worth saying about [BOSS] in [D]. Say the harder one first.",
                    place = "At Southshore the air puts salt on a candlestick. You feel the grit even after the flame has burned long enough to look steady.",
                    act = "[BOSS] brought down the whole company on the first pull. They returned.",
                    change = "On the second pull [BOSS] fell. That ends the account of the fight.",
                    close = "If you spare yourself that first line, you'll spare the company the very thing they did.",
                },
            },
        },
        satire = {
            kicker = {
                {
                    hook = "I was ready to hear the casters of [D] to the end. I expected them to have a case to make.",
                    setup = "I put a clean sheet straight before me and set the old one aside. You owe a witness at least that much room to speak.",
                    contra = "[K] interrupted [KN] casts, and the company took [VICTORIES]. The sheet is still wonderfully clean.",
                    reverse = "I rule that [K] has made the better case. The other side may appeal as soon as they can finish asking.",
                },
            },
        },
    },
    stormpike = {  -- voice-audit-short-pass2-alliance.md
        anecdote = {
            comeback = {
                {
                    hook = "There's a mark under the clean one on this account of [D]. Here, let me angle the light.",
                    place = "A chisel slips a little when the stone turns hard under it. The new cut looks straighter because the old cut taught your hand where to go.",
                    act = "[BOSS] put the company down [BTIMES]. They went back to it each time.",
                    change = "On the [NTH] pull [BOSS] fell. That's the straight cut.",
                    close = "Leave the others in the rubbing. If you straighten the whole thing you'll teach the next crew nothing.",
                },
            },
        },
        satire = {
            kicker = {
                {
                    hook = "I boxed off a handsome square for the remains of a completed spell from [D].",
                    setup = "Aye, with good clean string. Anyone at a dig can tell when a fellow expects somebody important to come by and see the work. Ye can hear the corners twang when the string's been pulled right.",
                    contra = "[K] interrupted [KN] casts. The company took [VICTORIES]. There's nothing inside my handsome square.",
                    reverse = "I'll move the string. The find is [K], and I'll need a larger square.",
                },
            },
        },
    },
    talendria = {  -- voice-audit-short-pass2-alliance.md
        anecdote = {
            firstFinish = {
                {
                    hook = "Read me the last sentence from their first account of [D]. I want to hear where they stopped.",
                    place = "Dust from the road gets in the crease of a fold. You can brush it out and still see the line where the paper wanted to close.",
                    act = "[PREVTIMES] before, the company came back with the business unfinished. On the [VISIT] visit they finished.",
                    change = "Add the new account after the fold. It will open all the way now.",
                    close = "I'll leave the line in the paper. There was a time that was as far as anyone could tell me.",
                },
            },
        },
        satire = {
            kicker = {
                {
                    hook = "I had allotted a page to a spell cast in full in [D]. Our field notes have room for one good description.",
                    setup = "You can set the folio flat on a knee if the ground is too dusty. It keeps the paper quite still while you listen.",
                    contra = "[K] interrupted [KN] spells. There were [VICTORIES] and no complete spell from the counted casts to fill my page.",
                    reverse = "I've decided to enter the folio under [K]. For once the cleanest page is the best observation.",
                },
            },
        },
    },
    maxwell = {  -- voice-audit-short-pass2-alliance.md
        anecdote = {
            comeback = {
                {
                    hook = "Bring the whole report on [BOSS] in [D]. A rider will be here for it before the ink is dry.",
                    place = "The grit on this board has worked its way under the corners. Pin the paper down or the wind will have it.",
                    act = "[BOSS] took down the company [BTIMES]. They returned to face [BOSS] again each time.",
                    change = "The [NTH] pull finished the fight. Write that on the last line.",
                    close = "Send every line. The next company already knows how to read the last one.",
                },
            },
        },
        satire = {
            kicker = {
                {
                    hook = "I left a space in the signal book for everything the casters in [D] were going to send our way.",
                    setup = "The opposite page is empty as well. The wind is trying to turn it for me, as though it knows how long some dispatches run.",
                    contra = "[K] stopped [KN] spells. The company took [VICTORIES]. That ends the traffic for the moment.",
                    reverse = "Tell signals to issue [K] the empty book. It's the best piece of work I've seen in it.",
                },
            },
        },
    },
    afadra = {  -- voice-audit-short-pass2-alliance.md
        anecdote = {
            firstFinish = {
                {
                    hook = "The old leaves about [D] stop before the line I need for the ledger.",
                    place = "I can feel the board under the last page. It has a nick that runs straight through the blank where the next word ought to be.",
                    act = "[PREVTIMES] before, the company left it unfinished. This time, on the [VISIT] visit, they completed it.",
                    change = "We have a leaf to put under the old one now. Leave the earlier ink visible.",
                    close = "Anyone who comes looking for a single neat entry can have the weight of the book in their lap.",
                },
            },
        },
        satire = {
            kicker = {
                {
                    hook = "I'd prepared a fair copy for one complete spell from [D], with a little room for particulars.",
                    setup = "There's enough margin for a second hand, if someone wants to come along later and explain how I ought to have done it.",
                    contra = "[K] stopped [KN] spells and the company took [VICTORIES]. My fair copy has survived in immaculate condition.",
                    reverse = "I'll ask [K] to initial the blank. I doubt I'll hear from the second hand.",
                },
            },
        },
    },
    farsen = {  -- voice-audit-short-pass2-alliance.md
        anecdote = {
            wind = {
                {
                    hook = "Lay your hand on the table while I tell you about the wind in [D].",
                    place = "A draught will lift a feather. A harder one makes the board under your hand hum before the feather has gone anywhere you can see.",
                    act = "[W] gave them Windfury. [U] made more of it than the rest of the company.",
                    change = "They took [VICTORIES]. The part you can hear is what fell.",
                    close = "I'd have you remember the hand on the board when you hear which weapon gets the praise.",
                },
            },
        },
        satire = {
            kicker = {
                {
                    hook = "I set myself to listen until the last syllable of a spell in [D].",
                    setup = "In the quarry you learn to wait. The first sound comes from the pick and the next comes from the stone. The space tells you something.",
                    contra = "[K] broke [KN] casts before they could finish. The company took [VICTORIES]. That's a long stretch of listening for something that won't arrive.",
                    reverse = "I'll put the stone away now. Whatever it was going to tell me, [K] got there first.",
                },
            },
        },
    },
    truman = {  -- voice-audit-short-pass2-alliance.md
        anecdote = {
            reversal = {
                {
                    hook = "Keep your place on the roll while I read the first report on [BOSS] in [D].",
                    place = "Everything here feels damp enough to slide under a thumb. Press the board down with your elbow and you can hold the line.",
                    act = "The first pull ended with the company down. They returned to face [BOSS].",
                    change = "The second ended with [BOSS] dead. Read me the names that went back in.",
                    close = "The next captain will want that part, even after everybody remembers the kill.",
                },
            },
        },
        satire = {
            kicker = {
                {
                    hook = "I had a reserve call ready in case the casters of [D] got properly underway.",
                    setup = "It was written nice and large. A runner has to read it by whatever light he can get, which at the ruins is mostly what leaks around a finger.",
                    contra = "[K] interrupted [KN] spells. The company came away with [VICTORIES] and the call stayed here.",
                    reverse = "I'll use the back for an order recalling the reserve. We can save ourselves a runner.",
                },
            },
        },
    },
    jonathan = {  -- voice-audit-short-pass2-alliance.md
        anecdote = {
            comeback = {
                {
                    hook = "Do not file the dispatch from [D] with only the last line showing.",
                    place = "I've a paperweight here heavy enough to keep a whole morning of reports on my desk. Bring over the full sheet and we'll see what it can hold.",
                    act = "[BOSS] brought the company down [BTIMES]. They went back each time.",
                    change = "The [NTH] pull killed [BOSS]. That line is as short as I expected.",
                    close = "The dispatch belongs where an officer can learn from the length of everything before it.",
                },
            },
        },
        satire = {
            kicker = {
                {
                    hook = "I was asked how much time the casters of [D] should have in the report.",
                    setup = "A quartermaster will give you the weight of his ink before he gives you the ink. I took a page for the casters and put it on the account.",
                    contra = "[K] interrupted [KN] spells. The company took [VICTORIES]. I have used very little of the page.",
                    reverse = "Tell the quartermaster to charge [K] with returning most of what the enemy requisitioned.",
                },
            },
        },
    },
    whelgar = {  -- voice-audit-short-pass2-alliance.md
        anecdote = {
            kicker = {
                {
                    hook = "I found a lot of broken ends in the story of [D]. They all fit [K].",
                    place = "Ye get that at a dig. Rub the grit off the edge and a piece you'd have thrown away shows a perfect join.",
                    act = "[K] cut off [KN] spells, and the company came back with [VICTORIES].",
                    change = "The bosses will make a nice display. I'd put the broken ends where the light's better.",
                    close = "That's where I'd take someone who wanted to know how the crew came back with anything.",
                },
            },
        },
        satire = {
            prepared = {
                {
                    hook = "I was told this company had a clean ledger from [D]. I expected to find a wee little one with no work in it.",
                    setup = "That's usually what you get when someone hands you the dirt count from a trench before they've actually picked up a shovel.",
                    contra = "[X] used supplies [XN] times. They took [VICTORIES] and nobody died. I had to clear a space for that ledger.",
                    reverse = "I'm putting 'clean' on the shelf with the brushes. Takes about the same amount of scrubbing, by the look of it.",
                },
            },
        },
    },
    jacques = {  -- voice-audit-short-pass2-alliance.md
        anecdote = {
            kicker = {
                {
                    hook = "I should like to thank [K] for saving everybody some time in [D].",
                    place = "There's a sound a room makes when a speech has gone on too long. One sleeve brushes the edge of the table and all the eyes follow it.",
                    act = "[K] interrupted [KN] casts. The company took [VICTORIES] while the business was still in its opening words.",
                    change = "I'll write [K] a note while the room is still listening.",
                    close = "Thank you, [K]. Yours, Jacques.",
                },
            },
        },
        satire = {
            comeback = {
                {
                    hook = "I scheduled one audience for [BOSS] in [D]. It was to be brief and cordial.",
                    setup = "The booking card had a clean edge. I could set it beside the lamp without taking the place of any pressing business.",
                    contra = "[BOSS] brought down the entire company [BTIMES]. The [NTH] audience ended with [BOSS] dead. It had to be moved down the card a little.",
                    reverse = "My next notice for [BOSS] will go out under 'Regrets only.'",
                },
            },
        },
    },
    andromath = {  -- voice-audit-short-pass2-alliance.md
        anecdote = {
            kicker = {
                {
                    hook = "The useful part of the [D] demonstration is where the spell fails to resolve.",
                    place = "I can make a piece of chalk squeal by holding it straight up on the slab. An apprentice learns to hear when to change the angle.",
                    act = "[K] stopped [KN] casts. The company took [VICTORIES].",
                    change = "There are excellent examples here of where the cast can be broken. We shall study [K]'s part first.",
                    close = "Anyone who wants the complete spell can explain why to [K].",
                },
            },
        },
        satire = {
            comeback = {
                {
                    hook = "One trial with [BOSS] in [D] would do, I thought, if we were careful with our terms.",
                    setup = "I had left an inch of tablet for the expected result. You can scratch a good clear answer in an inch while the wax is soft.",
                    contra = "[BOSS] brought the company down [BTIMES]. The kill came on the [NTH] pull and left my tablet rather cramped.",
                    reverse = "In future I shall ask the enemy how much wax it requires before we begin.",
                },
            },
        },
    },
    dibbs = {  -- voice-audit-short-pass2-alliance.md
        anecdote = {
            firstFinish = {
                {
                    hook = "I can furnish [D] with several endings, if you want the old ones.",
                    place = "A page feels thinner where it's been scraped for a correction. Hold it to the lamplight and it will tell you what the writer wanted forgotten.",
                    act = "[PREVTIMES] before, the company had left it unfinished. On the [VISIT] visit they finished.",
                    change = "Keep the former accounts with the new one. We can see exactly where the ending moved.",
                    close = "That is a better thing to leave a reader than a page that looks as if it were always right.",
                },
            },
        },
        satire = {
            firstFinish = {
                {
                    hook = "I'd indexed [D] under 'Conclusion: see next account.' A most convenient heading.",
                    setup = "You can use the same slip again and again. This one has a corner as soft as a handkerchief from all the times I moved it.",
                    contra = "[PREVTIMES] before, the company left the place unfinished. On the [VISIT] visit they completed it. I have an actual ending to enter.",
                    reverse = "I'll file the old slip under 'Menaces, defeated.' I'd grown rather afraid of what it would ask of me next.",
                },
            },
        },
    },
    brant = {  -- voice-audit-short-pass2-alliance.md
        anecdote = {
            reversal = {
                {
                    hook = "We keep one place on the board for a report that has to be brought back in a hurry.",
                    place = "The wood there is polished by the hands that have found it in the dark. Let me show you the two cuts from [D].",
                    act = "[BOSS] took down the whole company. They returned for another pull.",
                    change = "On the second pull [BOSS] fell. Put that cut below the first one.",
                    close = "The runner who sees them both will know why we leave room under a bad report.",
                },
            },
        },
        satire = {
            kicker = {
                {
                    hook = "I set a lantern by the gate for the report on the casters in [D]. I figured it would be a long night.",
                    setup = "The glass was already warm. That's about when you start thinking whether to save the last of the oil for the second runner.",
                    contra = "[K] cut off [KN] spells. The company took [VICTORIES]. The report on the completed casts is exceptionally short.",
                    reverse = "Save the whole lantern. I'll read it by the light coming in under the door.",
                },
            },
        },
    },
    amberhall = {  -- voice-audit-short-pass2-alliance.md
        anecdote = {
            firstFinish = {
                {
                    hook = "Until this visit, the most important thing about [D] was a blank in the record.",
                    place = "The corner of the page has gone soft from turning it back. I have braced it with a strip so we can read to the end this time.",
                    act = "[PREVTIMES] before, the company left it unfinished. On the [VISIT] visit they finished it.",
                    change = "That gives the new account something the earlier ones could never supply.",
                    close = "Have those who carried the previous accounts go over the new one with us. They'll know right where to put a finger.",
                },
            },
        },
        satire = {
            kicker = {
                {
                    hook = "I put an extra sheet aside in case the spells of [D] took a while to set down.",
                    setup = "Good ink runs straight on this side. The other side takes a moment to dry, which matters when people start shifting papers under your hand.",
                    contra = "[K] cut off [KN] casts. The company took [VICTORIES]. The extra sheet has remained dry on both sides.",
                    reverse = "I'll send [K] the sheet as a copy of the enemy's completed testimony.",
                },
            },
        },
    },
    mccleary = {  -- voice-audit-short-pass2-alliance.md
        anecdote = {
            kicker = {
                {
                    hook = "Come hear what didn't get said in [D]. It's the best part, and it takes a mouth to tell it.",
                    place = "A marsh can fall quiet all at once. You hear the mud sucking at a boot you'd have sworn was standing still.",
                    act = "[K] stopped [KN] spells. The company took [VICTORIES].",
                    change = "Think of the room they had to work in while those mouths were doing nothing useful.",
                    close = "I'll buy [K] a drink to wet the whistle. You can't say as much for the casters.",
                },
            },
        },
        satire = {
            comeback = {
                {
                    hook = "I had [BOSS] in [D] down as one pull. That's also how I planned to get this boot out of the mud.",
                    setup = "You stand where it's dry and pull from there, I thought. Come put your finger on the seam and feel how wet it still is.",
                    contra = "[BOSS] laid out the company [BTIMES]. On the [NTH] pull they got [BOSS] down.",
                    reverse = "I'll drink to how easy that was. Somebody else can have the boot.",
                },
            },
        },
    },
    bearwalker = {  -- voice-audit-short-pass2-alliance.md
        anecdote = {
            wind = {
                {
                    hook = "I heard [U]'s name in the account of [D]. I was listening for the wind behind it.",
                    place = "Stand near the bough that is moving and you will hear every leaf. Walk toward the trunk. You begin to hear where the strain goes.",
                    act = "[W] lent the company Windfury. [U] took more strength from it than anyone else.",
                    change = "They took [VICTORIES], and a loud part of that story will belong to the weapon.",
                    close = "Come back to the trunk for a moment. There's a name there I would hear again.",
                },
            },
        },
        satire = {
            kicker = {
                {
                    hook = "I gave the casters in [D] time to finish a spell before I meant to judge it.",
                    setup = "In the Enclave you can stand at a distance and hear what even a small animal intends, if you give its sounds the space to settle.",
                    contra = "[K] interrupted [KN] casts. The company took [VICTORIES] with considerably more space to spare than the casters.",
                    reverse = "I think I understand the sound. It was [K] telling me I could stop waiting.",
                },
            },
        },
    },
    timear = {  -- voice-audit-short-pass2-alliance.md
        anecdote = {
            firstFinish = {
                {
                    hook = "The trouble with [D] used to be that I could mark when the company left, but never when the business ended.",
                    place = "A candle marked in hours burns as readily through an unfinished account as any other. Look at the wax at the foot of this one.",
                    act = "[PREVTIMES] before, the company left the place unfinished. They finished on the [VISIT] visit.",
                    change = "I can close the entry now, with both dates still there.",
                    close = "Keep the first date in sight. That is how the reader will know the length of the wait.",
                },
            },
        },
        satire = {
            kicker = {
                {
                    hook = "I allotted the casters of [D] time to complete a spell. A reasonable allowance, by the clock here.",
                    setup = "There is a little noise in the works when a hand moves. I was listening to it while I waited for someone to give me a completed cast to record.",
                    contra = "[K] cut off [KN] spells. The company took [VICTORIES].",
                    reverse = "I checked the clock afterward. It appears to be working perfectly. I have reassigned the allowance to [K].",
                },
            },
        },
    },
    thorius = {  -- voice-audit-short-pass2-alliance.md
        anecdote = {
            firstFinish = {
                {
                    hook = "I have an empty mount for the end of the [D] account. Mind the brass pin.",
                    place = "A mount looks splendid and tells you very little without the thing that belongs in it. We've had this one on the shelf long enough to dust it twice.",
                    act = "[PREVTIMES] before, the company came back unfinished. On the [VISIT] visit they finished the place.",
                    change = "Now we can fix the second piece beside the first in the Hall.",
                    close = "Read the little label between them. That is where I would put the names of the people who went back.",
                },
            },
        },
        satire = {
            kicker = {
                {
                    hook = "I reserved a display case for an intact spell from [D].",
                    setup = "The latch is rather good. It clicks in so neatly that even the fellows at the far table stop to see what I'm putting away.",
                    contra = "[K] stopped [KN] casts. The company took [VICTORIES]. Intact examples of the counted spells have been difficult to obtain.",
                    reverse = "Put the empty case on display just as it is. We finally have a very fine object by [K].",
                },
            },
        },
    },
    thelwater = {  -- voice-audit-short-pass2-alliance.md
        anecdote = {
            reversal = {
                {
                    hook = "If the first count from [D] is bad, take it again before you hand over the keys.",
                    place = "You can tell which ring here has been in use by the way the iron feels against your hand. Keep hold of it until you're sure.",
                    act = "[BOSS] put down the whole company. They went back to face [BOSS].",
                    change = "On the second pull [BOSS] fell. There's the count I was waiting on.",
                    close = "Leave the first one in the book. Anybody covering this post ought to know what they may hear first.",
                },
            },
        },
        satire = {
            kicker = {
                {
                    hook = "I set aside time to hear what the casters of [D] had to say for themselves.",
                    setup = "It's in the book right below the count. The book smells of iron where people have been laying the keys across the page.",
                    contra = "[K] interrupted [KN] casts. The company took [VICTORIES], and we shall require no extension to hear those particular statements.",
                    reverse = "I've signed the hearing over to [K]. Apparently the job takes less time than the keys do.",
                },
            },
        },
    },
    tranrek = {  -- voice-audit-short-pass2-neutral.md
        anecdote = {
            kicker = {
                {
                    hook = "[K] found a market in [D] where it pays to cut people off.",
                    place = "I get salesmen in Gadgetzan who'll talk right through the clink of my till. You have to know which sound to listen for.",
                    act = "[K] interrupted [KN] spells. The company took [VICTORIES].",
                    change = "We can argue the price of a spell when somebody manages to deliver one.",
                    close = "Put [K] on commission. I can think of several people on my street who ought to pay for an interruption.",
                },
            },
        },
        satire = {
            comeback = {
                {
                    hook = "I put a sign on the counter offering one visit to [BOSS] in [D], all costs included.",
                    setup = "Nice thick card. I bent the bottom so it would stand up in a sand gust. You could read the price from across the street.",
                    contra = "[BOSS] knocked everybody down [BTIMES]. The kill came on the [NTH] pull, a slight departure from the advertised service.",
                    reverse = "The price still stands. What you bought was the sign.",
                },
            },
        },
    },
    nalpak = {  -- voice-audit-short-pass2-neutral.md
        anecdote = {
            reversal = {
                {
                    hook = "I wanted to hear about the pause between the two fights with [BOSS] in [D].",
                    place = "There's a place above the caves where you can hear a single drop long after you've stopped hearing the one before it.",
                    act = "[BOSS] brought the company down once. They went back to the fight.",
                    change = "On the second pull [BOSS] fell. The account has a word for the first defeat and a word for the death.",
                    close = "I would keep the space in the middle. It took people to cross it.",
                },
            },
        },
        satire = {
            kicker = {
                {
                    hook = "I had intended to hear a full spell from [D] and tell you what it reminded me of.",
                    setup = "You can learn a great deal sitting here above the caverns. The stone is damp to the touch, but it keeps an echo long enough to listen twice.",
                    contra = "[K] stopped [KN] casts before the endings. The company took [VICTORIES].",
                    reverse = "Whatever those spells sounded like, I can tell you one thing about them. They don't echo far enough to reach me.",
                },
            },
        },
    },
    cavindra = {  -- voice-audit-short-pass2-neutral.md
        anecdote = {
            firstFinish = {
                {
                    hook = "I know the part of the story of [D] where everybody used to stop talking.",
                    place = "At the mouth of the place the stones hold the chill. I can feel it in my palm when nobody has any more to tell me.",
                    act = "[PREVTIMES] before, the company left it unfinished. On the [VISIT] visit they saw it through.",
                    change = "This time I can wait through the silence and there is still a voice on the other side of it.",
                    close = "Please tell me the part that comes after.",
                },
            },
        },
        satire = {
            kicker = {
                {
                    hook = "I counted on any spell from [D] being over before I had to hear it in a dream.",
                    setup = "The half of a word can be worse. Your mind supplies the rest, and you wake up listening for something the room never said.",
                    contra = "[K] interrupted [KN] spells. The company took [VICTORIES]. Anything still trying to finish a sentence has had plenty of time.",
                    reverse = "If I hear the rest tonight, I'll send it round to [K] in the morning.",
                },
            },
        },
    },
    muln = {  -- voice-audit-short-pass3-pending7.md
        anecdote = {
            comeback = {
                {
                    hook = "There is a place in [D] where [BOSS] could have ended this story [BTIMES]. I have put my thumb on it.",
                    place = "The bench beneath you is split along the grain. Feel how far the split runs before it stops.",
                    act = "The company went back on the [NTH] pull. They had reason enough to know the weight of the ground beneath them.",
                    change = "[BOSS] fell on that pull. The place I am pointing to belongs to the company now, whenever they tell it.",
                    close = "Pass the bench along to them. I reckon they have spent enough time getting up off the floor.",
                },
            },
            kicker = {
                {
                    hook = "I could hear the little knock of my cup on the table while they were telling me about [K] in [D]. It is a sound you notice more when the other noise stops.",
                    place = "The bowl beside it smelled of sweetgrass. I let the story reach the room before I touched it.",
                    act = "[K] cut off [KN] spells. The people doing the other work had that much less to listen for.",
                    change = "The company came away with [VICTORIES]. There is a place for the tale of what fell.",
                    close = "Tonight I would lift my cup for what never finished rising. [K] can tell us how much work there was in that quiet.",
                },
            },
            wind = {
                {
                    hook = "Set a second cup by [U]'s before you speak of the blows struck in [D].",
                    place = "The first cup is the one the room will see. The other leaves a wet ring where my hand is covering it.",
                    act = "[W] set the Windfury totem. Of the company, [U] drew the most from it.",
                    change = "The blade was visible from the front. Wind has no edge for a storyteller to point a finger at.",
                    close = "Move my hand and you can see why I set two cups. It takes both rings to tell where that drink belongs.",
                },
            },
        },
        satire = {
            comeback = {
                {
                    hook = "I set one stone by the fire for the trouble with [BOSS] in [D]. I thought that would be enough room for the story.",
                    setup = "It was a pleasant stone to hold, warm underneath and smooth where the water had worn it.",
                    contra = "[BOSS] knocked the whole company down [BTIMES]. They put [BOSS] down on the [NTH] pull. I had to go outside for a few more stones while the account was still going.",
                    reverse = "I kept the first stone for the victory. The rest are to keep the first one from looking too small.",
                },
            },
            kicker = {
                {
                    hook = "I thought we should leave a place at the fire for the loudest voice in [D].",
                    setup = "I set out a clay bowl. The bottom was still warm and the steam smelled of sweetgrass.",
                    contra = "[K] cut off [KN] spells, and the company took [VICTORIES]. I cannot tell from their account what any of the casters meant to say. That makes it hard to know which of them to invite.",
                    reverse = "[K] can have the bowl. The intended guests may finish asking for it whenever they get the chance.",
                },
            },
        },
    },
    modera = {  -- voice-audit-short-pass3-pending7.md
        anecdote = {
            comeback = {
                {
                    hook = "I have found an error in the chronology for [BOSS] in [D]. The victory has been entered as if it were their first business with [BOSS].",
                    place = "Look here at the margin where the nib has cut a furrow in the paper.",
                    act = "The company fell [BTIMES] and took a [NTH] pull. Whoever copied the account neglected to give the earlier attempts a separate line.",
                    change = "[BOSS] fell on the last attempt. That entry is sound.",
                    close = "I have restored the omitted lines. Leave them there when you publish the victory. They are part of what the company had to do to obtain it.",
                },
            },
            kicker = {
                {
                    hook = "Someone has given me a report from [D] with [KN] beginnings and no endings. I should like it filed under [K].",
                    place = "My copy has sand in the fold. It scratches if I draw a finger over the blank part.",
                    act = "[K] interrupted [KN] spells. Those interruptions belong in the account even though the spells themselves supplied no result to describe.",
                    change = "The company recorded [VICTORIES]. There is plenty of ink for that entry.",
                    close = "Put the pages in order. I want the blank parts in front, so the reader knows whose work made them blank.",
                },
            },
        },
        satire = {
            comeback = {
                {
                    hook = "I propose a temporary ban on the word brief in accounts of [BOSS] in [D].",
                    setup = "It was convenient in the margin. The scribe could get all five letters on the paper without moving the saucer under the ink.",
                    contra = "[BOSS] brought the whole company down [BTIMES]. The [NTH] pull finally brought [BOSS] down. We now have accounts of several distinct proceedings where I had allowed for one.",
                    reverse = "The ban can be brief. I have put that word in the only place the record warrants it.",
                },
            },
            kicker = {
                {
                    hook = "I had expected to issue a short glossary of the magic used against our company in [D].",
                    setup = "The proofs are waiting on the table. The compositor has kept the type warm near the stove so it will dry after cleaning.",
                    contra = "[K] interrupted [KN] spells, and the company took [VICTORIES]. We can print the first syllables, but further definitions would require me to supply sounds the witnesses never heard.",
                    reverse = "I have changed the title to Notes on Silence. [K] may have the first copy.",
                },
            },
            prepared = {
                {
                    hook = "I was asked whether the company could have saved a little space in its packs for [D].",
                    setup = "It is always tempting to strike spare provisions from a list. They leave the paper looking rather crowded, and an unused entry looks extravagantly like waste.",
                    contra = "[X] used supplies [XN] times, the company came away with [VICTORIES], and there were no deaths. I can verify each of those statements in that order.",
                    reverse = "The proposed saving has been entered under expenses. We cannot afford it.",
                },
            },
        },
    },
    krazek = {  -- voice-audit-short-pass3-pending7.md
        anecdote = {
            comeback = {
                {
                    hook = "I could have sold the route out of [D] to this crowd after [BOSS] put them down [BTIMES]. I wouldn't have made a copper.",
                    place = "A route out is worth something when somebody wants it. The map paper at my end of the quay smells of fish and tar.",
                    act = "They took the [NTH] pull instead. There's a set of customers you can't sell an exit to when they still want in.",
                    change = "[BOSS] fell. Now everyone listening wants to know the route.",
                    close = "I'll give them my copy. There should be at least one person in Booty Bay who gives change when he was wrong.",
                },
            },
            kicker = {
                {
                    hook = "Whoever writes up [D] ought to give [K] a line where the customer can see it before he pays for the sheet.",
                    place = "There's ink on the heel of my hand from holding the little notices flat in this wind.",
                    act = "[K] cut off [KN] spells. That's work I cannot illustrate with a nice engraving of a fireball because the fireball would be the thing that got away.",
                    change = "The company still took [VICTORIES]. That news will sell.",
                    close = "If a buyer asks why I left all that white paper, read [K]'s name out loud. I paid for that space on purpose.",
                },
            },
        },
        satire = {
            comeback = {
                {
                    hook = "I figured I could print a single return ticket for the company going after [BOSS] in [D].",
                    setup = "I bought red ink for it. A man sees red ink on his ticket and figures someone is going to honor it.",
                    contra = "[BOSS] put the company down [BTIMES]. On the [NTH] pull [BOSS] finally fell. Every time they went back I had to squeeze another punch onto the same scrap of paper.",
                    reverse = "I've framed the ticket. If anybody asks, that lace around the edge is what persistence costs at the quay.",
                },
            },
            kicker = {
                {
                    hook = "I wanted to sell the collected speeches of the casters in [D]. Nice thick book, I thought.",
                    setup = "We could have bound it in sailcloth. A sensible precaution when half your customers buy with one hand still on the rigging.",
                    contra = "[K] interrupted [KN] spells and the company came out with [VICTORIES]. My valuable collection has all the beginnings and nothing a buyer could reasonably call a speech.",
                    reverse = "I'm selling it as a notebook now. [K] gets a cut for leaving the pages blank.",
                },
            },
            firstFinish = {
                {
                    hook = "I was ready to sell this company a return fare from [D] with the outward half already used.",
                    setup = "They had come back unfinished [PREVTIMES]. I was cutting the slips out of the back of a ledger that still smelled of the harbor.",
                    contra = "On the [VISIT] visit they brought down [FINAL] and finished the place. There went my nice reliable traffic in unfinished business.",
                    reverse = "I changed the sign to Souvenirs. Same scraps of paper, only now the company will want them to remember why they need no more.",
                },
            },
        },
    },
    dagrosh = {  -- voice-audit-short-pass3-pending7.md
        anecdote = {
            comeback = {
                {
                    hook = "Lay the first report on the bench for [BOSS] in [D]. I'll weight it with the strap so it stays underneath the last.",
                    place = "The brass buckle is cold enough to leave a mark in your palm when you lift it.",
                    act = "The whole company fell [BTIMES]. Make space for each account before you follow them into the [NTH] pull.",
                    change = "That was the pull where [BOSS] fell. Mark the ground they took and leave the earlier marks visible.",
                    close = "If I send another company up that way, I want them to know there was a road back as well as a road in.",
                },
            },
            kicker = {
                {
                    hook = "Show me on the table where to put [K]. I have room at the front of the account of [D].",
                    place = "The charcoal has worn down so far it blackens my thumb when I draw the company's line.",
                    act = "[K] interrupted [KN] spells. Put a mark for each one, even if nothing else in the report happened at that exact instant.",
                    change = "The company took [VICTORIES]. The report will have names enough on that side of the page.",
                    close = "Keep [K] in front. The relief can see how much work lies between an enemy opening its mouth and the line still being there.",
                },
            },
            reversal = {
                {
                    hook = "I would pin the account of the first pull against [BOSS] beside the account of the second. Start with the one where the company went down.",
                    place = "My pin bends if the two sheets are thick. Get me the one from the strap on the board.",
                    act = "They went back into [D] for the second pull. The report can leave their reasons to the people who made the walk.",
                    change = "On that pull [BOSS] fell.",
                    close = "There. Anyone who wants to copy the successful route can take the first sheet with it. Somebody paid for the ground the second sheet starts on.",
                },
            },
        },
        satire = {
            comeback = {
                {
                    hook = "The shortest way past [BOSS] in [D] looked very fine when I drew it on a board.",
                    setup = "One stroke of charcoal. You could give the order at the fire without anybody waiting for you to finish drawing.",
                    contra = "[BOSS] put the company down [BTIMES]. They went in again and put [BOSS] down on the [NTH] pull. I had left no room on my board for the same stretch of road to be used that often.",
                    reverse = "I kept the stroke. Its new label is Distance on Paper.",
                },
            },
            kicker = {
                {
                    hook = "Our map of [D] has room for the enemy's orders. I sharpened a stick of charcoal so I could write small.",
                    setup = "You can hear a stick snap in this room when it gets down to the bit between the nails.",
                    contra = "[K] cut off [KN] spells, and the company took [VICTORIES]. The enemy left us plenty of starts and no complete instructions to mark on the map.",
                    reverse = "The empty margin stays. I'll put [K] in charge of keeping it that way.",
                },
            },
        },
    },
    trangul = {  -- voice-audit-short-pass3-pending7.md
        anecdote = {
            comeback = {
                {
                    hook = "Let the hide go slack for a moment. I want you to hear what happened after [BOSS] put the whole company down in [D].",
                    place = "It happened [BTIMES]. The sound of a drum travels farther in the cold than most people would guess. A silence feels farther yet.",
                    act = "They made the [NTH] pull. Give the people who went back enough time in the telling to take a breath.",
                    change = "This time [BOSS] fell.",
                    close = "Set the drum down with its face up. I want room on the hide for the pause before they went back in.",
                },
            },
            kicker = {
                {
                    hook = "Listen for the part of [D] the company can tell you only by stopping halfway through a sound.",
                    place = "There is a little seed stuck in the rattle. I can hear the other seeds going round it when I tip the skin.",
                    act = "[K] cut off [KN] spells. I leave a pause for each one so the company has a place in the tale for what was prevented.",
                    change = "They came out with [VICTORIES]. That part makes enough noise to look after itself.",
                    close = "When the rattle stops, name [K]. The silence has work in it.",
                },
            },
            wind = {
                {
                    hook = "Before you clap for the weapon in [D], listen for the part of it that came out of the air.",
                    place = "A drum carries through smoke even when you cannot see the hand that struck it. I think of that when someone points me to the blade alone.",
                    act = "[W] set the Windfury totem. [U] received more of its help than anyone else there.",
                    change = "One name is easier to hear over the fighting. I have brought you the other.",
                    close = "Now when you clap, give it a beat wide enough for both.",
                },
            },
        },
        satire = {
            comeback = {
                {
                    hook = "I had a small drum ready to announce the fall of [BOSS] in [D]. I had rubbed it with enough oil to last an evening.",
                    setup = "The skin has a smoky smell when it has been that close to the fire. I kept it beside me so I could give the word at once.",
                    contra = "[BOSS] put the whole company down [BTIMES]. On the [NTH] pull [BOSS] fell. By then the fire had burned down and I had fetched the drum in and out of its cover often enough to stretch the ties.",
                    reverse = "The drum still works. I have retired the ties.",
                },
            },
            kicker = {
                {
                    hook = "I told the drum maker I would bring him a chant fit to keep time to from [D].",
                    setup = "He stretched the hide until you could smell the fire it had dried beside. I promised him an ending he could play the children home to.",
                    contra = "[K] interrupted [KN] spells, and the company brought back [VICTORIES]. Every chant I might have borrowed ended when [K] got to it.",
                    reverse = "We are teaching the children the pauses. So far no one has come home late.",
                },
            },
        },
    },
    ulka = {  -- voice-audit-short-pass3-pending7.md
        anecdote = {
            comeback = {
                {
                    hook = "I have to correct the roll for [BOSS] in [D]. Leave the old entries where I can see them.",
                    place = "The paper curls in the salt air. Put your cup on the corner with the first account.",
                    act = "[BOSS] dropped the entire company [BTIMES]. On the [NTH] pull they were on duty against [BOSS] again.",
                    change = "This time [BOSS] fell. Put that in the next space down.",
                    close = "A clean copy would give the relief a very tidy victory. This one tells them how many times the company had to report back for it.",
                },
            },
            kicker = {
                {
                    hook = "I have two columns for the report from [D]. The empty one belongs to [K].",
                    place = "See where the paper has gone soft under the edge of the lamp? That is where the enemy's work would go, if there were any of those spells to enter.",
                    act = "[K] interrupted [KN] spells. The company got [VICTORIES], and there is room for those in the ordinary column.",
                    change = "It is tempting to copy out the victories and leave the other side behind when you send the report round.",
                    close = "Keep both columns. The watch that follows ought to be able to see how much ground a blank can cover.",
                },
            },
            firstFinish = {
                {
                    hook = "We can take the marker off the report board for [D]. Leave the hook there for the next watch to see.",
                    place = "[PREVTIMES] the company came back without the finish. There is a bright crescent in the wood where the marker used to rub.",
                    act = "They went in on the [VISIT] visit and made it to the end of the place.",
                    change = "[FINAL] fell. Put the completed report where the people coming off duty can read it.",
                    close = "Leave the crescent alone. A clean board would make it look like the name came off easily.",
                },
            },
        },
        satire = {
            comeback = {
                {
                    hook = "I was going to make one puncture in the board for the fight with [BOSS] in [D].",
                    setup = "The awl is an old one. The grip smells of lamp oil, and one clean hole is about what my wrist cares to put in a hard board.",
                    contra = "[BOSS] put the company down [BTIMES]. They brought [BOSS] down on the [NTH] pull. I have a respectable row of holes where I expected a dot.",
                    reverse = "The quartermaster asks why the board looks like a sieve. I've sent him the company to read it aloud.",
                },
            },
            kicker = {
                {
                    hook = "I planned to take statements from the loudest casters in [D]. A quiet witness can be hard work.",
                    setup = "I put a fresh sheet under the lamp and left room for each speaker to give a name before we got to the substance.",
                    contra = "[K] cut off [KN] spells and the company took [VICTORIES]. The people I had planned to hear never got far enough for me to put a speech to a name.",
                    reverse = "We have taken one statement, from [K]. Shortest set of depositions on the island.",
                },
            },
        },
    },
    rageroar = {  -- voice-audit-short-pass3-pending7.md
        anecdote = {
            comeback = {
                {  -- voice-batch3-patch.md section E
                    hook = "Bring your palms to the resin fire. I can smell Blackmaw on your gear from here, so tell me how your folk went back for [BOSS] in [D].",
                    place = "After a rain the trail there holds every skid, even where the clay has run over the first print.",
                    act = "[BOSS] put them down [BTIMES]. They went back on the [NTH] pull with every bruise they had earned on the earlier ones.",
                    change = "This time [BOSS] fell, and there was a trail home to take.",
                    close = "I'll pass that word to my kin. When a watcher asks me which attempt mattered, I'll start with the first one.",
                },
            },
            kicker = {
                {  -- voice-batch3-patch.md section E
                    hook = "At my post a snapped twig will have my claws out before the branch hits the dirt. Start with what [K] did in [D].",
                    place = "There's one pine root here that lets out a little crack even under a cub's paw. I spend half my watch listening for it.",
                    act = "[K] interrupted [KN] spells, and the group earned [VICTORIES].",
                    change = "You can point to the ground where a boss fell. For the interrupter's work, you have to count the things that stopped halfway through a breath.",
                    close = "That's the part I'll teach the next cub who wants a watcher's place by the root.",
                },
            },
            prepared = {
                {  -- voice-batch3-patch.md section E
                    hook = "Take the dry path to [D] and there's a stone where I sometimes set my bundle down. I thought of that stone when I heard about [X].",
                    place = "The smooth side still smells of crushed needles when the sun reaches it, and a heavy pack sits there easy.",
                    act = "[X] used supplies [XN] times from what they'd carried in.",
                    change = "The party took [VICTORIES]. I know what it takes to shoulder a bundle again when the trail has already rubbed you sore.",
                    close = "I'll leave the stone dry. The next traveller can rest there a while before picking up what they'll need.",
                },
            },
        },
        satire = {
            comeback = {
                {  -- voice-batch3-patch.md section E
                    hook = "I had a twist of pine to burn for every time your folk thought they had [BOSS] cornered in [D].",
                    setup = "Dry resin spits when it catches. I set the twists far enough from my fur that I could sit there and enjoy the smell.",
                    contra = "[BOSS] laid them down [BTIMES]. They brought [BOSS] down on the [NTH] pull. I should have guessed they would come back with a tale long enough to burn right through my supply.",
                    reverse = "I put the last twist away for the next scout who tells me a corner has only one way out.",
                },
            },
            kicker = {
                {  -- voice-batch3-patch.md section E
                    hook = "I'd hoped to learn a little of what the casters in [D] were saying. It helps to know what you're being called before the smoke comes out.",
                    setup = "I had a lump of charcoal ready and a good flat stone the rain had washed clean that morning.",
                    contra = "[K] interrupted [KN] spells. The group came through with [VICTORIES], and I had a whole stone to put away with barely a stroke on it.",
                    reverse = "If my kin ask what the casters said, I'll tell them it was all one syllable. [K] seems to have understood it perfectly.",
                },
            },
        },
    },
}
