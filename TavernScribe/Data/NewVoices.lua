-- TavernScribe: the voices that were still pending (0.45.3).
-- Kin'weelay (voice-batch2e.md) and Muln, Modera, Krazek, Da'grosh, Tran'gul, Ulka and Rageroar
-- (voice-batch3-pending7.md): section A is the home profile, section B the narrator's own middle library.
-- Each row adds one option. The own library starts as a copy of the library the narrator borrowed until now
-- (TS.COMPOSE.voiceLib by voice, after every bank has been applied), so no slot loses a line; the copy never
-- carries that library's own short tellings, which belong to its owner. Loads after BankAdditions.lua.
-- Visiting and rival sections (C, D) are not wired: nothing routes a narrator's _visiting/_rival tables yet.
local ADDON, TS = ...
local C = TS.COMPOSE

TS.NEW_VOICES = {
    kinweelay = {  -- voice-batch2e.md
        profile = {
            deaths = {
                none = { "Everybody came back breathin'. Da spirits had no business with dem today." },
                some = { "There were deaths. Da spirits came close enough to count heads, mon." },
            },
            wipes = { "They all went down [TIMES]. I know how little daylight you can see from underneath." },
            sign = { "Mind da wax on da post. It still be hot.", "Go on, den. Keep ya mojo dry on da walk back.", "Here. Rub lime on your fingers before you go. It takes the smoke smell off." },
            dungeon = {
                ["The Drowned City"] = {
                    focus = { bosses = { "Min'loth" }, mode = "all" },
                    open = { "Da incense won't stay lit in this damp. What came back from [D]?", "Da Gurubashi cut warnings into half da stones in [D]. Which ones did our people walk past?", "The air has that green smell it gets before a downpour. How did our folk fare in [D]?" },
                    verdict = {
                        good = { "Da Serpent be dead. I'll carry dat down to da shore myself." },
                        progress = { "Some of I'lalai's bosses went down. Da Serpent still coilin' under it all." },
                        none = { "No boss fell. I'lalai has swallowed bolder crews than dat." },
                    },
                    titles = {
                        good = { "The Serpent Below the Breakers" },
                        progress = { "Under I'lalai's Roofs" },
                        none = { "What the Sea Kept" },
                    },
                    bosses = {
                        ["Zul'Alai"] = { "Zul'Alai fell. I wonder how much of I'lalai that one could still remember" },
                        ["Var'Taka"] = { "Var'Taka fell, and the Brinescale had one less voice in I'lalai" },
                        Dreadrise = { "Captain Dreadrise fell. A wreck is a poor deck for a captain" },
                        Deathless = { "The Deathless fell. Da loa gonna laugh about dat name" },
                        Primeval = { "The Primeval Elemental fell. The silt may have taken its time settling after that" },
                        Gill = { "Gill fell. Leave him for da crabs" },
                        ["Min'loth"] = { "Min'loth da Serpent fell. Big snake, big mojo, and none of it left now" },
                    },
                },
            },
        },
        lib = {
            idea = {
                loyalty = { "The shrine keeper leaves a live coal for whoever tends da flame next." },
                conduct = { "I've seen a fine spear laid across the doorway where everyone had to trip over it." },
                trustLost = { "A man once sold me river pearls with the holes already bored. I look through the hole first now." },
                resolve = { "I've watched a crab miss the mouth of its burrow, then come at it sideways." },
                remaining = { "When one hand slips off da drum, everybody feels the beat go wrong." },
                balance = { "A good reed knife cuts the stem and splits it fine enough for a whistle." },
                preparation = { "I keep my charms wrapped in oilcloth. Wet juju be no juju at all." },
                lending = { "One person must shade the flame before another can see what it lights." },
                unfinished = { "I've opened oysters that had nothing inside and still brought home enough for supper." },
                endurance = { "By the end of a long crossing, even the little waves feel heavy." },
                familiarity = { "Even in driving rain, I know Grom'gol by the smell of its cooking fires." },
                companionship = { "Old hunting partners know when to wait by the way the other lowers a spear." },
                discovery = { "A stranger taught me to grind bitterroot with a flat stone. I still got dat stone." },
                work = { "Every morning I sweep da sand off da shrine. By noon da wind puts it back." },
            },
            payoff = {
                loyalty = { "Save dat coal for people who keep it lit for each other." },
                conduct = { "Da guild saw dem up close. Dat call belongs to dem." },
                trustLost = { "Somethin' gone sour between dem. Take time before dey share a pot again." },
                resolve = { "Back into it they went. I know how cold the second plunge can feel." },
                remaining = { "I would hear from the ones who felt the change in the pull." },
                balance = { "Two uses for one sharp edge. Keep dat blade close." },
                preparation = { "Whoever thought ahead had more than their own skin to mind." },
                lending = { "Speak of the one who made that possible. I seen a whole rite turn on who held da lamp." },
                unfinished = { "Some of it still shut tight. Start with what opened." },
                endurance = { "That's a long pull. I've come home with salt dried stiff in the bends of my elbows." },
                familiarity = { "They know it the way a swimmer knows which current will turn at the point." },
                companionship = { "Those two can tend a shrine together without reaching for da same firewood." },
                discovery = { "What did the newcomer do that caught their eye?" },
                work = { "Down at the landing, that part would get more ears than the finish." },
            },
            interp = {
                clean = { "Nobody died. Da loa must've been lookin' somewhere else, mon." },
                preparation = { "Somebody had the sense to bring what would be needed. I keep an extra lash on my own gear." },
                ironyHealer = { "Their healer fell more than once. I would ask how that part felt from where the healer stood." },
                lending = { "Dat's da hand to look for next time da river rises." },
            },
            failing = {
                Deserter = { "Deserter, da guild says of [P]. I won't put my own juju on top of dat." },
            },
            cons = {
                departure = { "[P] left before the end. What did the others do from there?" },
                departureCause = { "They say [P] left and that cost dem the finish. Let it come from their mouths." },
                unfinished = { "Start with the part you can finish telling." },
            },
            remained = { "Who stayed until there was nothing more to do that day?" },
            quiet = {
                familiarity = { "Walk the same track every morning and a new stone will find your heel." },
                companionship = { "Two who know each other can pass da flame without either one callin' for it." },
            },
            gift = { "[P] be good wit' [SKILL]. Da loa notice dat kind of thing." },
            rem = {
                comeback = { "[BOSS] put dem down [BTIMES]. Stubborn mojo, dat. In da end [BOSS] fell." },
            },
        },
    },
    muln = {  -- voice-batch3-pending7.md
        profile = {
            dungeon = {
                ["Blackmaw Hold"] = {
                    open = { "Warm your palms before you speak of [D]. I can hear the cold yet in your teeth.", "I have a bowl of water from the plateau. Watch what the surface does when you say what happened in [D].", "There was rot beneath the trees long before this tale reached me. What did our kin find in [D]?" },
                    verdict = {
                        good = { "Bleakhoof fell. Leave the soil time to settle before you call it healed." },
                        progress = { "Some of the Hold's guardians fell. There is still a name I have yet to hear." },
                        some = { "Some of the Hold's guardians fell. There is still a name I have yet to hear." },
                        none = { "No boss fell. Sit a while. Ground that turns you back has something to tell you." },
                    },
                    titles = {
                        good = { "When the Ground Settles" },
                        progress = { "Roots Still in the Earth" },
                        some = { "Roots Still in the Earth" },
                        none = { "At the Edge of the Hold" },
                    },
                    focus = { bosses = { "Bleakhoof" }, mode = "all" },
                    bosses = {
                        Withermaw = { "Withermaw fell. A grove takes longer to mend than a wound" },
                        Bloodmane = { "Bloodmane fell. Hear how the story sounds around the Hold before you speak for its people" },
                        Bleakhoof = { "Varrox Bleakhoof fell. Give the ground time before you call the rot gone" },
                    },
                },
                ["Excavation Site"] = {
                    focus = { bosses = { "Relic Guardian" }, mode = "all" },
                    open = { "Mist will hide a hole long after the ground has given way. Where did the company go in [D]?", "I can smell turned earth on that cloak. Speak of [D].", "Did the light reach you through the mist in [D]? Come tell me where it led." },
                    verdict = {
                        good = { "The Relic Guardian fell. Let the company tell us what it guarded, if they saw it." },
                        progress = { "Some things fell in the mist. The Relic Guardian keeps its place." },
                        some = { "Some things fell in the mist. The Relic Guardian keeps its place." },
                        none = { "No boss fell. There is little ground I would call safe on that much news." },
                    },
                    titles = {
                        good = { "The Old Watch Ended" },
                        progress = { "Marks in the Mist" },
                        some = { "Marks in the Mist" },
                        none = { "Close to the Surface" },
                    },
                    bosses = {
                        Highland = { "The Highland Horror fell. I would go easy on the ground where that one stood" },
                        ["Relic Guardian"] = { "The Relic Guardian fell. There is old work at that site that will outlast its watch" },
                    },
                },
            },
            deaths = {
                none = { "All came back. I will warm the whole pot." },
                some = { "[DEATHS]. Leave room on the hide for the people who have yet to speak." },
            },
            wipes = { "The whole company fell [TIMES]. Tell me where the telling becomes hard." },
            sign = { "Take the warm stone with you. Set it outside when it cools.", "Leave the bowl uncovered. The morning can have what is left.", "Walk back by the grass. The loose stones will wait here." },
        },
        lib = {
            idea = {
                loyalty = { "The young grazers sleep where an old one has put a shoulder to the wind." },
                conduct = { "When a full bowl comes round, look at the hand that is waiting for it." },
                trustLost = { "A split in a water skin always starts smaller than the wet patch." },
                resolve = { "I have watched grass work its way up through a stone dragged across it." },
                remaining = { "You feel a missing hoofbeat a long time after the dust has settled." },
                balance = { "A horn can turn a blow aside or carry a call across the plain." },
                preparation = { "In dry country I fill the skin before I eat." },
                lending = { "Someone has to hold the root down while another cuts away the rot." },
                unfinished = { "A seed will keep a season in your pouch. A season in the ground is another matter." },
                endurance = { "By sundown even a blanket can feel as heavy as a saddle." },
                familiarity = { "I know the plateau by the feel of its grass against the ankle." },
                companionship = { "My best walking companion waits when I stop to listen." },
                discovery = { "A child once showed me where the mice drank in the dry month." },
                work = { "There is always ash left to rake after the warmth is gone." },
            },
            payoff = {
                loyalty = { "Give the sheltered ones the first chance to tell it." },
                conduct = { "Ask those who had a place at that fire how they were treated." },
                trustLost = { "They may have to sit at opposite ends of the hide for a while." },
                resolve = { "They went down into it again. My legs remember the weight of such a walk." },
                remaining = { "Give the people still standing their own part in the telling." },
                balance = { "The same hands did more than one kind of work that day." },
                preparation = { "Let the one who thought to bring it sit near the bowl." },
                lending = { "Give that name time to carry. The others had use for those hands." },
                unfinished = { "Put a finger on the place they reached. We can speak of the rest another day." },
                endurance = { "Set the burden down before you tell me how far it rode on your back." },
                familiarity = { "The familiar ground will have taught them where to put their feet." },
                companionship = { "They could share a load without stopping to shift the rope." },
                discovery = { "What did the stranger see that was hidden from familiar eyes?" },
                work = { "The work is worth hearing with the dirt still on it." },
            },
            interp = {
                clean = { "None fell. There is enough warmth to go round tonight." },
                preparation = { "Someone thought of the need before the need had a voice." },
                ironyHealer = { "The healer fell more than once. Give that one time to catch a breath." },
                lending = { "There is a place at my fire for the hand that held the other up." },
            },
            failing = {
                Deserter = { "The guild calls [P] Deserter. I will hear the people who bore the rest." },
            },
            cons = {
                departure = { "[P] left. Ask what the company carried after that." },
                departureCause = { "They say [P] left them with more weight than they could carry. Hear it from them." },
                unfinished = { "The path ends where they stopped. Tell what lies this side of it." },
            },
            remained = { "Who stayed to feel the last of the heat leave the stones?" },
            quiet = {
                familiarity = { "A known trail has room for a hoofprint you have never seen." },
                companionship = { "Two can share a hide without tugging it back and forth." },
            },
            gift = { "[P] has a practised hand for [SKILL]. It is worth watching closely." },
            rem = {
                comeback = { "[BOSS] put them down [BTIMES]. They had to find their feet before they could take away its footing." },
            },
        },
    },
    modera = {  -- voice-batch3-pending7.md
        profile = {
            dungeon = {
                ["City of Dalaran"] = {
                    open = { "Before you say Dalaran is restored, tell me precisely what fell in [D].", "The air above [D] tastes of scorched copper. Tell me which trouble your company reached.", "You may address the image. I can hear you perfectly well. What did you find in [D]?" },
                    verdict = {
                        good = { "The Shade fell. I can write that in ink. The condition of Dalaran requires a separate report." },
                        progress = { "Some of the city's threats were removed. The Shade remains an open entry." },
                        some = { "Some of the city's threats were removed. The Shade remains an open entry." },
                        none = { "No boss fell. Give me the last position you can be certain of." },
                    },
                    titles = {
                        good = { "The Shade Entered in Ink" },
                        progress = { "A City Still Under Examination" },
                        some = { "A City Still Under Examination" },
                        none = { "Report Without a Finding" },
                    },
                    focus = { bosses = { "Shade of the Archmage" }, mode = "all" },
                    bosses = {
                        Atrexis = { "Atrexis fell. Keep the entry with the report from below the streets" },
                        Enigma = { "The Arcanic Enigma fell. Leave room for a description from someone who saw it" },
                        ["Shade of the Archmage"] = { "The Shade of the Archmage fell. Enter the full name in the report" },
                    },
                },
            },
            deaths = {
                none = { "No deaths. That is a firm finding and a welcome one." },
                some = { "[DEATHS]. I have heard the number. Give me a moment before the next question." },
            },
            wipes = { "The entire party fell [TIMES]. Give each attempt its own account." },
            sign = { "Leave the notes where they are. A breeze does more damage here than my image does.", "Put a saucer under that ink. I can see the stain from here.", "I have enough for a report. I expect the next report to correct it." },
        },
        lib = {
            idea = {
                loyalty = { "I trust the apprentice who checks the next person's figures after finishing her own." },
                conduct = { "An empty chair can affect a council more than the longest speech." },
                trustLost = { "Once a copyist omitted a single stroke. The next reader inherited a different spell." },
                resolve = { "If the first method fails, record it while you can still remember what you tried." },
                remaining = { "Take a voice out of a discussion and you change which questions get asked." },
                balance = { "A good lens serves the reader and the person inspecting the burn in the parchment." },
                preparation = { "The spare vial is the one I inspect before setting out." },
                lending = { "The scholar people quote often owes a debt to the person who held the book open." },
                unfinished = { "A report can have a good first page and an empty last one." },
                endurance = { "Long hours make tiny errors look reasonable." },
                familiarity = { "An old diagram deserves another look whenever a line moves." },
                companionship = { "Two readers who know each other turn the page at the same hesitation." },
                discovery = { "Give a new reader the original. The margins already tell the rest of us where to look." },
                work = { "I would like to see the figures the summary was made from." },
            },
            payoff = {
                loyalty = { "The record should give the company the names it would want beside its own." },
                conduct = { "Let their guild speak to conduct. We can establish what the record actually contains." },
                trustLost = { "The next joint account may need to be taken in two rooms." },
                resolve = { "They made another attempt. There is a reason I leave space after a failed result." },
                remaining = { "Mark where the party had to continue with fewer hands." },
                balance = { "Both contributions belong in the main text." },
                preparation = { "Make room for the supplies alongside the spells. One took thought well before the other." },
                lending = { "Put the helper's name where a reader will see it on the first pass." },
                unfinished = { "Leave the remainder as a question. It will be waiting for the next report." },
                endurance = { "Find a chair for the people who were there through the whole of it." },
                familiarity = { "Habit gave them a measure of what had changed." },
                companionship = { "Those two seemed able to read the same page from opposite sides of a table." },
                discovery = { "I should like to hear the newcomer before the company agrees on a version." },
                work = { "The work deserves a line of its own even if the result takes one word." },
            },
            interp = {
                clean = { "No deaths. I shall retain the numeral as written." },
                preparation = { "Someone made a prudent provision. I prefer to record whose." },
                ironyHealer = { "The healer fell repeatedly. Take that witness's account separately." },
                lending = { "Credit the hand that made the recorded result possible." },
            },
            failing = {
                Deserter = { "The guild labels [P] Deserter. Attribute the judgment to its source." },
            },
            cons = {
                departure = { "[P] departed. Resume the sequence with those still present." },
                departureCause = { "The company attributes the lost finish to [P]'s departure. Keep that attribution." },
                unfinished = { "A partial account is welcome if the boundary is marked." },
            },
            remained = { "Who was still present when the account ends?" },
            quiet = {
                familiarity = { "The usual route is often the best place to see an unusual result." },
                companionship = { "A familiar colleague saves a surprising amount of explanation." },
            },
            gift = { "[P] has a particular facility for [SKILL]. I would retain the example." },
            rem = {
                comeback = { "[BOSS] put the company down [BTIMES] before falling. Preserve the earlier entries." },
            },
        },
    },
    krazek = {  -- voice-batch3-pending7.md
        profile = {
            dungeon = {
                ["The Drowned City"] = {
                    open = { "Off the wet mat with those papers. Is that a story from [D] or a receipt for a new pair of boots?", "Somebody in Booty Bay is selling a map of [D] printed on blotting paper. How did your lot fare?", "I can smell the harbor from the far end of this bench. Come tell me what came up from [D]." },
                    verdict = {
                        good = { "Min'loth is down? I know two map sellers who are about to change the price." },
                        progress = { "Some of the bosses fell. A map to Min'loth still has a market." },
                        some = { "Some of the bosses fell. A map to Min'loth still has a market." },
                        none = { "Nobody took a boss. So much for the fellow selling guaranteed returns at the quay." },
                    },
                    titles = {
                        good = { "The Serpent's Last Quote" },
                        progress = { "A Partial Delivery" },
                        some = { "A Partial Delivery" },
                        none = { "No Sale Below the Tide" },
                    },
                    focus = { bosses = { "Min'loth" }, mode = "all" },
                    bosses = {
                        Dreadrise = { "Captain Dreadrise fell. The berth comes with half a boat" },
                        Deathless = { "The Deathless fell. Somebody owes me a refund for the name" },
                        ["Min'loth"] = { "Min'loth fell. I would give that the whole top line" },
                    },
                },
            },
            deaths = {
                none = { "Nobody died. That's a return the dock can't improve on." },
                some = { "[DEATHS]. Put the ledger aside. Tell me who was there." },
            },
            wipes = { "They all went down [TIMES]. I want the version from the people whose clothes stayed wet." },
            sign = { "Here, take the dry end of the cloth. That much is on the house.", "If you buy a map, make the seller point out where the paper dries.", "Mind the boards by the doorway. The good one is the one without the nail." },
        },
        lib = {
            idea = {
                loyalty = { "The deckhand worth keeping checks the next person's knot on the way past." },
                conduct = { "People tell you how they do business when there is only one dry chair." },
                trustLost = { "A scale can be wrong by a hair for years if the hair is in the seller's favor." },
                resolve = { "I've seen a coin come back to my counter with a new hole and the same spending power." },
                remaining = { "Take one porter off the job and you'll hear about it from every crate." },
                balance = { "A good hook can lift a bundle and fish your keys out from under the boards." },
                preparation = { "A dry rag looks like dead weight right up to the first wave." },
                lending = { "Somebody always has to stop the barrel rolling while the other one taps it." },
                unfinished = { "A shipment can be half unloaded and still take up the whole pier." },
                endurance = { "You can feel a long day in the grain of whatever chair takes you at the end of it." },
                familiarity = { "I know a regular by how far he opens the door before he remembers the latch sticks." },
                companionship = { "Good partners can unload a crate without counting down first." },
                discovery = { "A stranger once showed me what the buyer could see from his side of the scale." },
                work = { "Shop talk starts after the customer leaves." },
            },
            payoff = {
                loyalty = { "I'd give the good bench to anyone the crew would hire again tomorrow." },
                conduct = { "Their guild did the inspecting. Take the verdict from the people who handled the goods." },
                trustLost = { "Next time those two do business, somebody will want payment up front." },
                resolve = { "Back they went. I can hear the second set of wet footprints from here." },
                remaining = { "You find out fast who can move a load when a handle comes off." },
                balance = { "If it's two kinds of work, the invoice gets two lines." },
                preparation = { "Find the person who paid for the weight they had to carry in." },
                lending = { "Credit the person with a hand under the crate." },
                unfinished = { "A half shipment still belongs on the books. Mark it as half." },
                endurance = { "The stool's yours. Anyone who stayed that long gets the one with a back." },
                familiarity = { "They knew the walk well enough to spot a plank that had shifted." },
                companionship = { "I'd put those two on ends of the same rope." },
                discovery = { "What did the new face catch while the regulars were talking?" },
                work = { "That part goes over well on the dock, where people know the weight of a load." },
            },
            interp = {
                clean = { "All came back. That's a good figure however you add it." },
                preparation = { "Somebody stocked up before the sellers saw a chance to raise the price." },
                ironyHealer = { "Their healer fell more than once. Get the account from that end of the bench." },
                lending = { "Remember who put a shoulder under it. That is useful at hiring time." },
            },
            failing = {
                Deserter = { "The guild calls [P] Deserter. I'm quoting them, and the quote is free." },
            },
            cons = {
                departure = { "[P] left before the finish. The bill for the rest went to the people who stayed." },
                departureCause = { "They say [P]'s departure cost them the finish. Ask them how the sums work." },
                unfinished = { "Tell me what actually came off the ship." },
            },
            remained = { "Who was left when there was one crate more than there were hands?" },
            quiet = {
                familiarity = { "Take the same pier every day and you'll still find a splinter the hard way." },
                companionship = { "One hands the other a wrench by the clean end. They've done this before." },
            },
            gift = { "If you're buying [SKILL], ask for [P] by name." },
            rem = {
                comeback = { "[BOSS] put them down [BTIMES]. Then [BOSS] fell. I know which version I'd put in the window." },
            },
        },
    },
    dagrosh = {  -- voice-batch3-pending7.md
        profile = {
            dungeon = {
                ["Krol'dok Stronghold"] = {
                    open = { "Show me the hill with the flat of your hand. Where did the company reach in [D]?", "I can still smell forge smoke on the wind from that slope. Report on [D].", "Give me the ground in order. Start where our people came up to [D]." },
                    verdict = {
                        good = { "Mugg fell. The road below the hill will hear of it before morning." },
                        progress = { "They took ground. Mugg holds what is left of it." },
                        some = { "They took ground. Mugg holds what is left of it." },
                        none = { "No boss fell. Give me the point where the advance stopped." },
                    },
                    titles = {
                        good = { "The Hill Taken" },
                        progress = { "Ground Held Above the Road" },
                        some = { "Ground Held Above the Road" },
                        none = { "Below the Stronghold" },
                    },
                    focus = { bosses = { "Mugg" }, mode = "all" },
                    bosses = {
                        Grox = { "Slavecrusher Grox fell. The approach is better for that" },
                        Zarmok = { "Twilight Commander Zarmok fell. Put a mark where the column met him" },
                        Mugg = { "Overlord Mugg fell. Pass word to the watch at the foot of the hill" },
                    },
                },
            },
            deaths = {
                none = { "Everyone came back. Let the cook hear that first." },
                some = { "[DEATHS]. The company can have a seat before the next question." },
            },
            wipes = { "Everyone fell [TIMES]. Put a mark on the ground where it happened." },
            sign = { "Bring your boots inside. If the leather dries crooked you'll feel it tomorrow.", "Clear a path between the door and the fire.", "Send the last one in. I'll hear the tail of the column too." },
        },
        lib = {
            idea = {
                loyalty = { "Give me someone who waits for the rear of the column at a turn." },
                conduct = { "A scout can be rude as a wet dog and still owe you a truthful report." },
                trustLost = { "Stop trusting a trail mark once and you read every branch after it." },
                resolve = { "I have seen a column turn around on a road with room for one wagon." },
                remaining = { "Move the last shield forward and watch what happens behind it." },
                balance = { "Some people can hold a bend and still have an eye on the people coming up behind." },
                preparation = { "I check the ties before the march. The slope will check them again." },
                lending = { "Someone set a foot where another needed a step." },
                unfinished = { "They have the hill up to that mark. Leave the chalk there." },
                endurance = { "Hard ground feels harder when you carry someone else's kit." },
                familiarity = { "A bend you know can hide a thing you have never seen." },
                companionship = { "Good march partners know which one is about to take the ditch side." },
                discovery = { "Tell me what the newcomer saw from a place none of you thought to stand." },
                work = { "The road is kept by the people who walk it in the rain." },
            },
            payoff = {
                loyalty = { "Those are the names I'd ask for if the road needed walking again." },
                conduct = { "The guild knows what the company was like when the road narrowed." },
                trustLost = { "I'd give those two different places in the column next time." },
                resolve = { "They climbed again. Look at the grade before you call that easy." },
                remaining = { "Let me hear from whoever took the space left open." },
                balance = { "Put down both jobs. Both had to be done." },
                preparation = { "The best time to fix a strap is before the horn." },
                lending = { "Someone put good ground under the other person's boot." },
                unfinished = { "They stopped here. There is work enough going over how they reached it." },
                endurance = { "Sit them by the fire where their boots will dry slowly." },
                familiarity = { "A known approach gave them something to work with." },
                companionship = { "Those two know how to take a rise without pulling the line apart." },
                discovery = { "Ask the new hand what stood out from the back." },
                work = { "Draw the bend again. I'd like to hear how they got round it." },
            },
            interp = {
                clean = { "All alive. Stand down and eat." },
                preparation = { "I want the name of the person who had what was needed ready." },
                ironyHealer = { "Their healer took more than one fall. Hear where the company was when it happened." },
                lending = { "Credit the person who covered the stretch somebody else could cross." },
            },
            failing = {
                Deserter = { "The guild calls [P] Deserter. I did not stand that watch." },
            },
            cons = {
                departure = { "[P] left before the end. The others had to march on from there." },
                departureCause = { "They say the finish went with [P]. Ask them where they felt the gap." },
                unfinished = { "Mark the last ground taken as far as the record goes." },
            },
            remained = { "Who's still on your feet when that report ends?" },
            quiet = {
                familiarity = { "The path never asks how many times you've walked it." },
                companionship = { "Partners like that leave room for a change of footing." },
            },
            gift = { "Put [P] down for [SKILL]. Good to know before the next march." },
            rem = {
                comeback = { "[BOSS] dropped the whole company [BTIMES]. Then they took [BOSS] down. Keep that in order." },
            },
        },
    },
    trangul = {  -- voice-batch3-pending7.md
        profile = {
            dungeon = {
                ["Krol'dok Stronghold"] = {
                    open = { "I have been listening to the hill between gusts. What did you hear in [D]?", "There is a smell of hot iron on your cloak. Put it down and tell me about [D].", "When the fire sinks you can hear a voice a long way off. Speak of [D] now." },
                    verdict = {
                        good = { "Mugg fell. The hill will sound different for the people who live below it." },
                        progress = { "Some of the bosses fell. There is still a voice above the others." },
                        some = { "Some of the bosses fell. There is still a voice above the others." },
                        none = { "No boss fell. Tell me where the company could still hear the chanting." },
                    },
                    titles = {
                        good = { "When the Hill Took Breath" },
                        progress = { "The Chant Continues" },
                        some = { "The Chant Continues" },
                        none = { "Under the Hill's Voice" },
                    },
                    focus = { bosses = { "Mugg" }, mode = "all" },
                    bosses = {
                        Zarmok = { "Zarmok fell. Listen for what answered the last sound" },
                        Ashka = { "War Handler Ashka fell. The hill has a different voice with that one gone" },
                        Mugg = { "Overlord Mugg fell. Leave a breath before you tell the next part" },
                    },
                },
            },
            deaths = {
                none = { "All alive. Sit close enough that I can hear your breath settle." },
                some = { "[DEATHS]. Let the fire speak a while." },
            },
            wipes = { "Everyone fell [TIMES]. Begin again at the sound just before it." },
            sign = { "Carry the ember in a cold pot. Keep the lid loose.", "Leave the rattle by the door. I can hear the seeds swelling in it.", "Wait for the smoke to straighten before you go." },
        },
        lib = {
            idea = {
                loyalty = { "I listen for the drummer who leaves space for another to come in." },
                conduct = { "Watch who keeps a seat for the one who is slow to return." },
                trustLost = { "I have heard one false note spoil the call that would have brought people home." },
                resolve = { "The same song feels different when you have to begin it from the floor." },
                remaining = { "A voice can go missing before anyone knows which part it carried." },
                balance = { "The small drum can lead the dance and call the children in." },
                preparation = { "Dry the skin before stretching it. The fire can only do so much." },
                lending = { "Hear the lower voice that gave the high one room." },
                unfinished = { "A broken chant can leave a piece you will be humming in the morning." },
                endurance = { "I have held a note long enough to hear the drum take a breath." },
                familiarity = { "Along an old path I know the stones that will echo." },
                companionship = { "Two drummers who know each other can share a pause." },
                discovery = { "Let the stranger sing before you tell them how the song goes here." },
                work = { "Set the drum by the door so I can hear the rain hit its skin." },
            },
            payoff = {
                loyalty = { "Let the company name the voice it would follow into that again." },
                conduct = { "Their guild heard the whole song. I heard a piece of it." },
                trustLost = { "Something slipped between those voices. They can find the next note apart." },
                resolve = { "They went back while the echo of the fall was still there." },
                remaining = { "Hear the people who had to carry the tune from that point." },
                balance = { "Those hands carried two parts. Give each part a hearing." },
                preparation = { "Someone had the dry tinder wrapped before the storm." },
                lending = { "Hear who held the beat for the other to come in." },
                unfinished = { "Say how far their voices carried. Leave the rest of the hill to another day." },
                endurance = { "Come closer. You've spent enough breath already." },
                familiarity = { "The familiar echoes would have told them when the place changed its voice." },
                companionship = { "Those two could find the same pause in the dark." },
                discovery = { "An unfamiliar ear may have heard the thing the others stopped noticing." },
                work = { "Tell the work in its own rhythm. The finish can wait." },
            },
            interp = {
                clean = { "Nobody died. I can hear the good in the breaths around this fire." },
                preparation = { "The hands that packed it knew there might be rain." },
                ironyHealer = { "The healer's voice was lost more than once. Hear that part from the healer." },
                lending = { "The sound they will remember might be the other person coming in." },
            },
            failing = {
                Deserter = { "[P] is Deserter in the guild's account. I will leave the word in their mouths." },
            },
            cons = {
                departure = { "[P] left. The rest had to find the next beat." },
                departureCause = { "They lay the lost finish at [P]'s departure. Let them tell how it sounded then." },
                unfinished = { "Tell what you can hear clearly from here." },
            },
            remained = { "Who stayed when the sound went out of the place?" },
            quiet = {
                familiarity = { "You can take a known path and hear rain on a new leaf." },
                companionship = { "The old partners can hear a breath coming." },
            },
            gift = { "There is a sureness in [P]'s [SKILL] that catches the ear." },
            rem = {
                comeback = { "[BOSS] put them down [BTIMES]. Then [BOSS] fell and the sound carried a different way." },
            },
        },
    },
    ulka = {  -- voice-batch3-pending7.md
        profile = {
            dungeon = {
                ["Alcaz Prison"] = {
                    open = { "Who can answer for the rear of the file in [D]? Give me that person's account after yours.", "There is salt on the buckle and rust under it. Put it here and report on [D].", "I can hear the tide through this wall. Speak up about [D]." },
                    verdict = {
                        good = { "The company put down the prison's last defender. I want their roll before I stand the watch down." },
                        progress = { "They took some of the blocks. Keep the watch posted until we know the rest." },
                        some = { "They took some of the blocks. Keep the watch posted until we know the rest." },
                        none = { "No boss fell. Give the relief a place to start looking." },
                    },
                    titles = {
                        good = { "The Relief Comes Early" },
                        progress = { "Watch Kept at Alcaz" },
                        some = { "Watch Kept at Alcaz" },
                        none = { "Report from the Near Side" },
                    },
                    bosses = {
                        ["Ca'zass"] = { "Tidemistress Ca'zass fell. Mark the name on the block report" },
                        Wrex = { "Overseer Wrex fell. Put that in the relief's account" },
                        Blazeroar = { "Blazeroar fell. Send a runner before the tide turns" },
                    },
                },
            },
            deaths = {
                none = { "All present. That will do nicely." },
                some = { "[DEATHS]. Take a seat. I'll have the runner give the bare report." },
            },
            wipes = { "The entire company fell [TIMES]. Have somebody who was at the rear check your account." },
            sign = { "Hang the wet belts where they will dry without curling.", "Get salt out of the buckle before it eats the pin.", "Find the company a bench away from the door." },
        },
        lib = {
            idea = {
                loyalty = { "The one I'd pick for watch brings the relief a pair of dry gloves." },
                conduct = { "I watch how a person speaks to the runner bringing bad news." },
                trustLost = { "Once a guard marked a door checked without trying it. I try the latch myself now." },
                resolve = { "The replacement watch still has to walk past the place the first watch failed." },
                remaining = { "You hear a lot more corridor when a boot stops falling." },
                balance = { "A capable guard can mind the door and still hear what comes down the stairs." },
                preparation = { "I keep the spare pin stitched inside the belt." },
                lending = { "Someone needs to hold up the lantern while the last person checks the floor." },
                unfinished = { "An unfinished round still tells you which doors were reached." },
                endurance = { "After a long watch the latch feels heavier than it did when you took over." },
                familiarity = { "The relief can tell a changed bolt by the feel of it." },
                companionship = { "Two people who know their watch pass the lamp without looking down." },
                discovery = { "Ask the new guard what sounded wrong. The rest of us may have got used to it." },
                work = { "Most of a watch is worth knowing only to the watch coming after it." },
            },
            payoff = {
                loyalty = { "Put those names where the next watch can find them." },
                conduct = { "Hear the guild's account of who did right by whom." },
                trustLost = { "Give that pair separate rounds for a while." },
                resolve = { "They took another round at it. I know what it costs to pick that lantern up again." },
                remaining = { "I want a word with whoever took the empty post." },
                balance = { "Write down both duties so somebody can be assigned to both next time." },
                preparation = { "Tell the quartermaster whose pack had it ready." },
                lending = { "Mark the person who held the lamp for the work." },
                unfinished = { "The rest stays on the board for relief." },
                endurance = { "Get the long watch away from the draft." },
                familiarity = { "Their rounds gave them an ear for a different footstep." },
                companionship = { "Those two can cover the same landing with one call." },
                discovery = { "Ask the new person where their eye went first." },
                work = { "Leave the useful part for whoever takes this post after us." },
            },
            interp = {
                clean = { "Full company back. The runner can carry that message first." },
                preparation = { "Someone packed for more than an easy round." },
                ironyHealer = { "Their healer fell more than once. Hear who was close enough to see." },
                lending = { "One of them had room to work because another kept it clear." },
            },
            failing = {
                Deserter = { "The guild marks [P] Deserter. Keep their judgment with their account." },
            },
            cons = {
                departure = { "[P] left before relief. The others covered the time left." },
                departureCause = { "They say [P]'s departure cost the finish. Put their names on that report." },
                unfinished = { "Bring me the part they got through. The relief needs it." },
            },
            remained = { "Whose name could you still call at the end?" },
            quiet = {
                familiarity = { "Even on a regular round I try the latch again." },
                companionship = { "Those two have learned how to share a dark landing." },
            },
            gift = { "I would put [P] down for [SKILL] on the next roll." },
            rem = {
                comeback = { "[BOSS] put the whole company down [BTIMES]. Then [BOSS] fell. Log every attempt." },
            },
        },
    },
    rageroar = {  -- voice-batch3-pending7.md
        profile = {
            dungeon = {
                ["Blackmaw Hold"] = {
                    open = { "Put your shoulder against the gate while you tell me what fell in [D]. It keeps blowing open.", "Do you smell the wet wood? It reaches right out of [D]. Tell me how far your company went the other way.", "There's grit in the hinge again. You have until I work it out to begin telling me about [D]." },
                    verdict = {
                        good = { "Bleakhoof fell. Come through. I'll have the hinge quiet by the time the news gets down the path." },
                        progress = { "Some of the Hold's bosses fell. Bleakhoof is still on the far side of my gate." },
                        some = { "Some of the Hold's bosses fell. Bleakhoof is still on the far side of my gate." },
                        none = { "No boss fell. Keep your hand on the post until the company is clear of the swing." },
                    },
                    titles = {
                        good = { "The Gate Open for Word" },
                        progress = { "Beyond the Grove" },
                        some = { "Beyond the Grove" },
                        none = { "At the Near Post" },
                    },
                    focus = { bosses = { "Bleakhoof" }, mode = "all" },
                    bosses = {
                        Bonesnout = { "Bonesnout fell. Word can come through the gate now" },
                        Behemoth = { "The Blackmaw Behemoth fell. I would have liked to hear the ground take that weight" },
                        Bleakhoof = { "Varrox Bleakhoof fell. Break out the good lantern for the messenger" },
                    },
                },
            },
            deaths = {
                none = { "All came through alive. Let the gate stand wide till the last one passes." },
                some = { "[DEATHS]. I'll mind the gate. You have enough to mind." },
            },
            wipes = { "Everyone went down [TIMES]. Stand out of the swing and tell me how." },
            sign = { "Wipe your palms before you take the post. Pitch will stick all day.", "Leave the prop where the next watch can reach it.", "Push from the low rail. Save your shoulder." },
        },
        lib = {
            idea = {
                loyalty = { "I know who waits to hold the gate after they have got through themselves." },
                conduct = { "The way someone treats the person on the latch tells me more than their pass." },
                trustLost = { "One bad peg will leave a good gate sagging all summer." },
                resolve = { "When a post gives, you dig another hole before arguing with the wood." },
                remaining = { "Take a brace away and you see what the whole frame leaned on." },
                balance = { "The crossbar will carry a lantern when it isn't holding a gate shut." },
                preparation = { "Pitch your boots before the rain. Afterward you are only sealing the wet in." },
                lending = { "The one holding it level gets as much credit as the one knocking in the pin." },
                unfinished = { "The first leaf swings. I can hear the other one still grinding." },
                endurance = { "A full watch is a long time to spend waiting for a hinge to move." },
                familiarity = { "I can tell which way the wind blows by the rattle on this side." },
                companionship = { "Old partners can lift a gate between them without trampling each other's boots." },
                discovery = { "A child saw which pin was missing while I was looking too high up." },
                work = { "If a hinge runs well nobody asks who put the oil in." },
            },
            payoff = {
                loyalty = { "I'd let that company through on the word of the people it brought back." },
                conduct = { "The guild stood inside with them. Get its account of what they did there." },
                trustLost = { "The wood around that split will need time before I drive another peg into it." },
                resolve = { "Back through the gate they came. It swung both ways for them that day." },
                remaining = { "Ask who took the weight when the old brace gave." },
                balance = { "I see two jobs there. Each would have held somebody's hands full." },
                preparation = { "Find the one who had a pin sized for the hole before there was a break." },
                lending = { "Hold the lantern for the person who held the thing together." },
                unfinished = { "Prop open what moves. There will be a watch for the rest." },
                endurance = { "Sit here out of the wind. The post can take the next shove." },
                familiarity = { "They knew when to pull and when to wait for the wind to ease." },
                companionship = { "Those two lift at the same moment without a call." },
                discovery = { "The newcomer may have been the only one who looked up at the hinge." },
                work = { "Get the part about the work down before the crowd comes for the finish." },
            },
            interp = {
                clean = { "All came back. The gate stays wide for that." },
                preparation = { "Someone brought the right thing from the dry side of the gate." },
                ironyHealer = { "Their healer fell more than once. Ask who saw it from the same ground." },
                lending = { "Give the brace its due. The gate would lean without it." },
            },
            failing = {
                Deserter = { "The guild calls [P] Deserter. Let the people who stood with [P] speak to it." },
            },
            cons = {
                departure = { "[P] left. Tell me what the people inside still had to do." },
                departureCause = { "They say [P] left and the company lost the finish. Let them show you where the weight went." },
                unfinished = { "I'll hear the part that made it back through the gate." },
            },
            remained = { "Who was still there when the rest of the account runs out?" },
            quiet = {
                familiarity = { "A hinge you know will still pinch you when you take your eye off it." },
                companionship = { "An old partner slips a wedge in before you have to ask." },
            },
            gift = { "[P] has a good hand at [SKILL]. I'll remember that when someone asks." },
            rem = {
                comeback = { "[BOSS] dropped them [BTIMES]. Then [BOSS] fell. I reckon the company knows the weight of both sides of that gate." },
            },
        },
    },
}

local function copy(t)
    if type(t) ~= "table" then return t end
    local r = {}
    for k, v in pairs(t) do r[k] = copy(v) end
    return r
end
-- lists take the new options after the inherited ones; records merge by key
local function add(dst, src)
    for k, v in pairs(src) do
        if type(v) == "table" and v[1] ~= nil and type(dst[k]) == "table" then
            local have = {}
            for _, x in ipairs(dst[k]) do have[x] = true end
            for _, x in ipairs(v) do if not have[x] then dst[k][#dst[k] + 1] = x end end
        elseif type(v) == "table" and v[1] == nil and type(dst[k]) == "table" then
            add(dst[k], v)
        else
            dst[k] = copy(v)
        end
    end
end
-- Kin'weelay's own copy: a departure is not called desertion outside the Deserter vote (voice-batch2e.md notes)
local DEPARTURE = { kinweelay = "Then [P] left before the end." }

function TS:ApplyNewVoices()
    if TS.newVoicesApplied then return end
    TS.newVoicesApplied = true
    for key, v in pairs(TS.NEW_VOICES) do
        local n = TS.NARRATORS and TS.NARRATORS[key]
        local P = TS.PROFILES[key] or {}
        TS.PROFILES[key] = P
        P.pending = nil
        add(P, v.profile)
        local base = C.voiceLib[n and n.voice or ""] or "gryshka"
        local own = copy(C.lib[base] or {})
        own.short = nil
        add(own, v.lib)
        local dep = DEPARTURE[key]
        if dep and own.turn and own.turn.departure then
            local keep = {}
            for _, x in ipairs(own.turn.departure) do if not x:lower():find("desert") then keep[#keep + 1] = x end end
            keep[#keep + 1] = dep
            own.turn.departure = keep
        end
        C.lib[key] = own
        -- identity pools looked up by library key keep answering as they did for the borrowed library
        for _, pool in pairs(TS.IDENTITY or {}) do
            if type(pool) == "table" and pool.default ~= nil and pool[base] ~= nil and pool[key] == nil then pool[key] = pool[base] end
        end
    end
end
TS:ApplyNewVoices()
