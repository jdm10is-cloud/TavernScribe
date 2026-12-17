-- TavernScribe: narrator voices with their own home profile and their own middle library.
-- 0.45.3: Kin'weelay (voice-batch2e.md) and Muln, Modera, Krazek, Da'grosh, Tran'gul, Ulka and Rageroar.
-- 0.45.4: the seven batch-3 voices take voice-batch3-patch.md (Rageroar rewritten as a Timbermaw furbolg),
-- Kin'weelay's Drowned City beats take its punctuation follow-up, and the 19 revised full voices arrive
-- (voice-batch4-fixed19.md). Each narrator's library is its own copy of the shared library it borrowed, taken
-- after every bank and after the shared truth fixes; the shared libraries stay under their own keys (tavern,
-- veteran, cynic) so every other narrator of that voice keeps the lines it had. A copy never carries another
-- owner's short tellings. Loads after BankAdditions.lua. Visiting and rival sections (C, D) are not wired:
-- nothing routes a narrator's _visiting/_rival tables yet.
local ADDON, TS = ...
local C = TS.COMPOSE

TS.NEW_VOICES = {
    kinweelay = {  -- voice-batch2e.md + voice-batch3-patch.md beats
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
                        ["Var'Taka"] = { "Var'Taka fell, and the Brinescale had one less voice in I'lalai" },
                        ["Zul'Alai"] = { "Zul'Alai fell, and I wonder how much of I'lalai that one could still remember" },
                        Dreadrise = { "Captain Dreadrise fell, a wreck for his last deck" },
                        Deathless = { "the Deathless fell, and da loa gonna laugh about dat name" },
                        Primeval = { "the Primeval Elemental fell, though the silt may have taken its time settling after that" },
                        Gill = { "Gill fell, and da crabs can have him" },
                        ["Min'loth"] = { "Min'loth da Serpent fell with all dat mojo spent" },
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
    muln = {  -- voice-batch3-patch.md
        profile = {
            dungeon = {
                ["Blackmaw Hold"] = {
                    open = { "Warm your palms over the coals before you speak of [D]. The wind can wait its turn.", "That's water from Mulgore in the bowl. Watch the ripples while you speak of [D].", "There was rot beneath the trees long before this tale reached me. What did our kin find in [D]?" },
                    verdict = {
                        good = { "Bleakhoof fell. May the Earth Mother settle that torn ground in her own time." },
                        progress = { "Some of the Hold's guardians fell. There is still a name I have yet to hear." },
                        none = { "No boss fell. Sit a while. Ground that turns you back has something to tell you." },
                    },
                    titles = {
                        good = { "When the Ground Settles" },
                        progress = { "Roots Still in the Earth" },
                        none = { "At the Edge of the Hold" },
                    },
                    focus = { bosses = { "Bleakhoof" }, mode = "all" },
                    bosses = {
                        Withermaw = { "Withermaw fell, though a grove takes longer to mend than a wound" },
                        Bloodmane = { "Bloodmane fell, and the folk of the Hold can speak for themselves about that loss" },
                        Bleakhoof = { "Varrox Bleakhoof fell, though the rot will need longer to leave the soil" },
                    },
                },
                ["Excavation Site"] = {
                    focus = { bosses = { "Relic Guardian" }, mode = "all" },
                    open = { "Mist will hide a hole long after the ground has given way. Where did the company go in [D]?", "I can smell turned earth on that cloak. Speak of [D].", "Did the light reach you through the mist in [D]? Come tell me where it led." },
                    verdict = {
                        good = { "The Relic Guardian fell. Let the company tell us what it guarded, if they saw it." },
                        progress = { "Some things fell in the mist. The Relic Guardian keeps its place." },
                        none = { "No boss fell. There is little ground I would call safe on that much news." },
                    },
                    titles = {
                        good = { "The Old Watch Ended" },
                        progress = { "Marks in the Mist" },
                        none = { "Close to the Surface" },
                    },
                    bosses = {
                        Highland = { "the Highland Horror fell, and I'd step lightly on the ground where it stood" },
                        ["Relic Guardian"] = { "the Relic Guardian fell beside stonework older than its watch" },
                    },
                },
            },
            deaths = {
                none = { "All came back. The pot's big enough for every bowl on Elder Rise." },
                some = { "[DEATHS]. Lay another stick on the fire while we speak their names." },
            },
            wipes = { "The whole company fell [TIMES]. Tell me where the telling becomes hard." },
            sign = { "Take the warm stone with you. Set it back on the earth when it cools.", "Leave the bowl uncovered. The morning can have what is left.", "Follow the grass home. A kodo knows better than to put weight on loose shale." },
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
                clean = { "Nobody fell. Put another chip of cedar on the coals for that." },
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
    modera = {  -- voice-batch3-patch.md
        profile = {
            dungeon = {
                ["City of Dalaran"] = {
                    open = { "Before you say Dalaran is restored, tell me precisely what fell in [D].", "The air above [D] tastes of scorched copper. Tell me which trouble your company reached.", "You may address the image. I can hear you perfectly well. What did you find in [D]?" },
                    verdict = {
                        good = { "The Shade fell. I'll put the name before the Council of Six. Dalaran's wards need a separate examination." },
                        progress = { "Some of the city's threats were removed. The Shade remains an open entry." },
                        none = { "No boss fell. Give me the last position you can be certain of." },
                    },
                    titles = {
                        good = { "The Shade Entered in Ink" },
                        progress = { "A City Still Under Examination" },
                        none = { "Report Without a Finding" },
                    },
                    focus = { bosses = { "Shade of the Archmage" }, mode = "all" },
                    bosses = {
                        Atrexis = { "Atrexis fell, a name to set beside the measurements from under the streets" },
                        Enigma = { "the Arcanic Enigma fell, and I'd like a witness's description of its outline" },
                        ["Shade of the Archmage"] = { "the Shade of the Archmage fell, and the full name matters in a city of projections" },
                    },
                },
            },
            deaths = {
                none = { "No deaths. That is a firm finding and a welcome one." },
                some = { "[DEATHS]. I have heard the number. Give me a moment before the next question." },
            },
            wipes = { "The entire party fell [TIMES]. Give each attempt its own account." },
            sign = { "Leave the notes where they are. A breeze does more damage here than my image does.", "Put a saucer under that ink. I can see the stain from here.", "I've enough to bring before the Council. The ward readings can wait until dawn." },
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
                unfinished = { "A ward can light at one end and leave the next arch in darkness." },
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
                unfinished = { "Leave the remainder open. I'll take another reading when the ley lines settle." },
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
            remained = { "Who was still present when the account ended?" },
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
    krazek = {  -- voice-batch3-patch.md
        profile = {
            dungeon = {
                ["The Drowned City"] = {
                    open = { "Off the wet mat with those papers. Did you bring news from [D], or is Blackwater billing me for the mat again?", "Somebody in Booty Bay is selling a map of [D] printed on blotting paper. How did your lot fare?", "Word from [D]? Keep your voice down till I know which end of the quay stands to make coin." },
                    verdict = {
                        good = { "Min'loth is down? I know two map sellers who are about to change the price." },
                        progress = { "Some bosses fell. The map to Min'loth is still full price, and I bet they've raised the rush rate." },
                        none = { "Nobody took a boss. So much for the fellow selling guaranteed returns at the quay." },
                    },
                    titles = {
                        good = { "The Serpent's Last Quote" },
                        progress = { "A Partial Delivery" },
                        none = { "No Sale Below the Tide" },
                    },
                    focus = { bosses = { "Min'loth" }, mode = "all" },
                    bosses = {
                        Dreadrise = { "Captain Dreadrise fell, leaving a berth with half a boat" },
                        Deathless = { "the Deathless fell, and somebody owes me a refund for the name" },
                        ["Min'loth"] = { "Min'loth fell, which buys the whole top line" },
                    },
                },
            },
            deaths = {
                none = { "Nobody died. That's a return the dock can't improve on." },
                some = { "[DEATHS]. Put the ledger aside. Tell me who was there." },
            },
            wipes = { "They all went down [TIMES]. I want the version from the people whose clothes stayed wet." },
            sign = { "Button your coin pouch on the quay. The gulls aren't the only ones watching.", "If you buy a map, make the seller point out where the paper dries.", "The middle board squeaks. For a copper I'll tell you which one doesn't." },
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
    dagrosh = {  -- voice-batch3-patch.md
        profile = {
            dungeon = {
                ["Krol'dok Stronghold"] = {
                    open = { "Put your finger where the path left the reeds. Where did our hunters first get a look at [D]?", "I can smell the smoke when the wind comes down that slope. What did you find in [D]?", "A blade can pass through the reeds without a sound. What gave the first fight away in [D]?" },
                    verdict = {
                        good = { "Mugg fell. The road below the hill will hear of it before morning." },
                        progress = { "They took ground. Mugg holds what is left of it." },
                        none = { "No boss fell. Give me the point where the advance stopped." },
                    },
                    titles = {
                        good = { "The Hill Taken" },
                        progress = { "Ground Held Above the Road" },
                        none = { "Below the Stronghold" },
                    },
                    focus = { bosses = { "Mugg" }, mode = "all" },
                    bosses = {
                        Grox = { "Slavecrusher Grox fell, and the approach is better for that" },
                        Zarmok = { "Twilight Commander Zarmok fell, worth a cut on the map where they found him" },
                        Mugg = { "Overlord Mugg fell, and the watch below the hill can have first word" },
                    },
                },
            },
            deaths = {
                none = { "Everyone came back. Let the cook hear that first." },
                some = { "[DEATHS]. The company can have a seat before the next question." },
            },
            wipes = { "Everyone fell [TIMES]. Put a mark on the ground where it happened." },
            sign = { "Count what you've got before you leave. From my hut to the next fire is a long walk with an empty skin.", "Clear a path between the door and the fire.", "Send the last one in. I'll hear the tail of the column too." },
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
    trangul = {  -- voice-batch3-patch.md
        profile = {
            dungeon = {
                ["Krol'dok Stronghold"] = {
                    open = { "The wind dropped and the hill kept muttering. What carried to you inside [D]?", "There is a smell of hot iron on your cloak. Put it down and tell me about [D].", "A voice travels far once the fire dies. Speak of [D] now." },
                    verdict = {
                        good = { "Mugg fell. The hill will sound different for the people who live below it." },
                        progress = { "Some of the bosses fell. There is still a voice above the others." },
                        none = { "No boss fell. Point to the last place the chanting reached you." },
                    },
                    titles = {
                        good = { "When the Hill Took Breath" },
                        progress = { "The Chant Continues" },
                        none = { "Under the Hill's Voice" },
                    },
                    focus = { bosses = { "Mugg" }, mode = "all" },
                    bosses = {
                        Zarmok = { "Zarmok fell, and I'd listen for what answered the last sound" },
                        Ashka = { "War Handler Ashka fell, leaving a different voice in that hill" },
                        Mugg = { "Overlord Mugg fell, and there's a breath to spare before the next part" },
                    },
                },
            },
            deaths = {
                none = { "All alive. Sit here till your breath settles." },
                some = { "[DEATHS]. Let the fire speak a while." },
            },
            wipes = { "Everyone fell [TIMES]. Begin again at the sound just before it." },
            sign = { "Carry the ember in a cold pot. Keep the lid loose.", "Leave the rattle by the door. The seeds have swollen in this damp.", "Wait for the smoke to straighten before you go." },
        },
        lib = {
            idea = {
                loyalty = { "I listen for the drummer who leaves space for another to come in." },
                conduct = { "Watch who keeps a seat for the one who is slow to return." },
                trustLost = { "I've seen a false note send people down the wrong path in the dark." },
                resolve = { "The same song feels different when you have to begin it from the floor." },
                remaining = { "A voice can go missing before anyone knows which part it carried." },
                balance = { "The small drum can lead the dance and call the children in." },
                preparation = { "Dry the skin before stretching it. The fire can only do so much." },
                lending = { "Mind the lower voice that held up the high one." },
                unfinished = { "A broken chant can leave a piece you will be humming in the morning." },
                endurance = { "Hold a note long enough and the drummer has to breathe before you do." },
                familiarity = { "Along an old path I know the stones that will echo." },
                companionship = { "Two drummers who know each other can share a pause." },
                discovery = { "Let the stranger sing before you tell them how the song goes here." },
                work = { "Set the drum by the door. The first drops should strike its skin." },
            },
            payoff = {
                loyalty = { "Let the company name the voice it would follow into that again." },
                conduct = { "Their guild knows the whole song. I've only got this verse." },
                trustLost = { "Something slipped between those voices. They can find the next note apart." },
                resolve = { "They went back while the echo of the fall was still there." },
                remaining = { "Ask the ones who carried the tune from that point." },
                balance = { "Those hands carried two parts. Give each part a hearing." },
                preparation = { "Someone had the dry tinder wrapped before the storm." },
                lending = { "Someone held the beat so another voice could come in. Name them." },
                unfinished = { "Say how far their voices carried. Leave the rest of the hill to another day." },
                endurance = { "Come closer. You've spent enough breath already." },
                familiarity = { "The familiar echoes would have told them when the place changed its voice." },
                companionship = { "Those two could find the same pause in the dark." },
                discovery = { "A new ear catches what the others have learned to tune out." },
                work = { "Tell the work in its own rhythm. The finish can wait." },
            },
            interp = {
                clean = { "Nobody died. Let every breath by this fire come easy tonight." },
                preparation = { "The hands that packed it knew there might be rain." },
                ironyHealer = { "The healer's voice went quiet more than once. Ask the healer about that stretch." },
                lending = { "The sound they will remember might be the other person coming in." },
            },
            failing = {
                Deserter = { "[P] is Deserter in the guild's account. I will leave the word in their mouths." },
            },
            cons = {
                departure = { "[P] left. The rest had to find the next beat." },
                departureCause = { "They lay the lost finish at [P]'s departure. Let them tell how it sounded then." },
                unfinished = { "Start where the words still come clear." },
            },
            remained = { "Who stayed when the sound went out of the place?" },
            quiet = {
                familiarity = { "On a path you know by heart, rain can find a leaf that wasn't there yesterday." },
                companionship = { "Old partners leave a breath for each other without counting." },
            },
            gift = { "There is a sureness in [P]'s [SKILL] that catches the ear." },
            rem = {
                comeback = { "[BOSS] put them down [BTIMES]. Then [BOSS] fell and the sound carried a different way." },
            },
        },
    },
    ulka = {  -- voice-batch3-patch.md
        profile = {
            dungeon = {
                ["Alcaz Prison"] = {
                    open = { "Kor'kron, give me your count from [D]. I'm still taking word of Commander Folkar.", "Set the harness where I can see the salt line. How far did you get in [D]?", "Defias cloth or naga scales, I want the right names attached. Start with what you saw in [D]." },
                    verdict = {
                        good = { "The company put down the prison's last defender. I want their roll before I stand the watch down." },
                        some = { "They took some of the blocks. Keep the watch posted until we know the rest." },
                        none = { "No boss fell. Give the relief a place to start looking." },
                    },
                    titles = {
                        good = { "The Relief Comes Early" },
                        some = { "Watch Kept at Alcaz" },
                        none = { "Report from the Near Side" },
                    },
                    bosses = {
                        ["Ca'zass"] = { "Tidemistress Ca'zass fell, and the Kor'kron watch will want that name before the rest" },
                        Wrex = { "Overseer Wrex fell, a name for the relief to strike off its slate" },
                        Blazeroar = { "Blazeroar fell, and we can send a runner before the tide turns" },
                        Questioner = { "the Questioner fell, and we can send a runner before the tide turns" },
                        Zarla = { "Zarla Ober fell, and we can send a runner before the tide turns" },
                    },
                },
            },
            deaths = {
                none = { "All present. Good. A Kor'kron roll ought to sound like that." },
                some = { "[DEATHS]. Say the names yourself. The runner can wait." },
            },
            wipes = { "The entire company fell [TIMES]. Have somebody who was at the rear check your account." },
            sign = { "Keep any Defias bandanas apart from the wounded men's dressings.", "Get salt out of the buckle before it eats the pin.", "The Kor'kron watch has water. Take enough for the next guard as well." },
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
    rageroar = {  -- voice-batch3-patch.md
        profile = {
            dungeon = {
                ["Blackmaw Hold"] = {
                    open = { "Stand by the pine where I can catch your scent. What did you find in [D]?", "Rot comes up the path when the wind turns. Where did it catch up with you in [D]?", "Step over the roots. A Timbermaw cub knows which ones roll under a paw. Now, how far into [D] did you get?" },
                    verdict = {
                        good = { "Bleakhoof fell. Come sit by the resin fire. I'll carry that word to my kin myself." },
                        progress = { "Track on top of track in that Hold. Some bosses fell, and I'm still waiting for word of Bleakhoof." },
                        none = { "No boss fell. The Hold kept its teeth today. Show me where you turned back." },
                    },
                    titles = {
                        good = { "Word for the Timbermaw" },
                        progress = { "Tracks into Blackmaw" },
                        none = { "Where the Trail Turned" },
                    },
                    focus = { bosses = { "Bleakhoof" }, mode = "all" },
                    bosses = {
                        Bonesnout = { "Bonesnout fell, a name the next watch can take off its tongue" },
                        Behemoth = { "the Blackmaw Behemoth fell, and I'd have liked to feel that through the ground" },
                        Bleakhoof = { "Varrox Bleakhoof fell, with word for the Timbermaw waiting up the trail" },
                    },
                },
            },
            deaths = {
                none = { "All your tracks lead back this way. Good. I'll stop counting." },
                some = { "[DEATHS]. Come upwind of the smoke. I want to catch every name." },
            },
            wipes = { "The whole band fell [TIMES]. Show me the place with a claw in the dirt, if words are slow to come." },
            sign = { "Rub pine ash into that scrape. The flies give up sooner.", "Take the dry path past the stones. You can smell standing water on the other one.", "Tell the next watch what you found. My kin will be listening." },
        },
        lib = {
            idea = {
                loyalty = { "I trust the one whose tracks double back when the rest are already home." },
                conduct = { "I've seen sharp claws on a paw I'd never let near a cub." },
                trustLost = { "Once a scent turns bad, even a familiar track takes some following." },
                resolve = { "I've had a river take my footing. You learn where to put your weight coming out." },
                remaining = { "Look at the tracks after the rain. You'll see who still walked point." },
                balance = { "A paw that can hold a stone still can usually throw it straight." },
                preparation = { "Wrap your roots against the wet. You can smell a spoiled pack before you open it." },
                lending = { "The one who noses up dry kindling gets first warmth at my fire." },
                unfinished = { "Mark the last stone you reached. Leave the next scout a place to start." },
                endurance = { "Long watch, cold paws. I find a different root to stand on before I start to drift." },
                familiarity = { "I can cross this path in fog by the smell of the sap where the trunks split." },
                companionship = { "Two old scouts can pass a warning with one twig snapped." },
                discovery = { "A young one spotted fresh claw marks below the height I was watching." },
                work = { "By first light the watch has done a good night's work if nothing had to cry out." },
            },
            payoff = {
                loyalty = { "I'd put the ones who doubled back on a trail with my kin." },
                conduct = { "The guild knows that scent better than I do. Ask them what followed it." },
                trustLost = { "I'd take a second scout along before I put my weight on that trail again." },
                resolve = { "They followed the trail a second time with the bruises still fresh." },
                remaining = { "Name who stayed on the path when the others were gone." },
                balance = { "Two kinds of work out of one pair of paws. Put both in the telling." },
                preparation = { "Someone packed for the wet before the sky broke." },
                lending = { "I'd share my fire with the one who kept another's ember warm." },
                unfinished = { "Leave a mark at the last sure place. I can take that much to the next scout." },
                endurance = { "Give them the side of the fire where the wind can't get at the sore places." },
                familiarity = { "They knew that ground well enough to feel when it had changed." },
                companionship = { "Those two still walk as if each knows where the other will put a paw." },
                discovery = { "The new nose on a trail can catch what an old scout walks straight past." },
                work = { "I want the scratches in the dirt while we still know what made them." },
            },
            interp = {
                clean = { "Nobody fell. That's a footfall worth counting all the way home." },
                preparation = { "Someone opened a dry bundle where the rest of the ground was soaked." },
                ironyHealer = { "The healer went down more than once. Ask where the others were when it happened." },
                lending = { "The paw that lends strength seldom leaves the deepest track." },
            },
            failing = {
                Deserter = { "The guild calls [P] Deserter. Let those who walked beside [P] speak first." },
            },
            cons = {
                departure = { "[P] left. Point me to the tracks that carried on." },
                departureCause = { "They say losing [P] cost the finish. Show me where the trail thinned." },
                unfinished = { "We've tracks to this point. The rest can wait for a witness." },
            },
            remained = { "Who was still standing when the tracks gave out?" },
            quiet = {
                familiarity = { "A path you know by scent can still turn slick overnight." },
                companionship = { "An old scout will break a twig where a friend knows to turn." },
            },
            gift = { "[P] knows [SKILL]. I'll remember that when the watch asks who can help." },
            rem = {
                comeback = { "[BOSS] put them down [BTIMES]. Then [BOSS] fell. They can show you where the tracks took a different turn." },
            },
        },
    },
}

-- 0.45.4: the 19 revised full voices (voice-batch4-fixed19.md), the shared-bank truth fixes and the prose notes, as
-- keyed operations applied once after every bank: P = TS.PROFILES, L = the narrator's own library,
-- S = a shared library (cynic, veteran, tranrek). add appends new options; replace keeps only the
-- BankAdditions options already in the slot and appends; swap/drop remove options containing the match
-- ("*BANK*": every BankAdditions option); set replaces the slot; lit sets a literal table; gate puts
-- "!req:noleaver " on matching options. Unmatched swap/drop/gate operations are listed in TS.newVoiceMisses.
TS.VOICE_OPS = {
    { "P", { "thrall", "open" }, "add", { "Leave the door ajar. Let the wind in while I speak of those that went into [D].", "I have the map beneath my hand. Put your finger on [D]. That is where our people went.", "I have heard the tread of armor outside this hall all morning. Let us speak now of the boots that went into [D]." }, nil },  -- voice-batch4-fixed19.md:19
    { "P", { "thrall", "verdict", "good" }, "add", { "I give the party the Warchief's thanks for the work they finished in [D]." }, nil },  -- voice-batch4-fixed19.md:20
    { "P", { "thrall", "verdict", "some" }, "add", { "Tell me what fell in [D]. We can speak of what remains when you are done." }, nil },  -- voice-batch4-fixed19.md:21
    { "P", { "thrall", "verdict", "none" }, "add", { "No foe fell in [D]. Sit with me awhile. There is still the road to speak of." }, nil },  -- voice-batch4-fixed19.md:22
    { "P", { "thrall", "deaths", "none" }, "replace", { "Every one of them came through without a fall. The spirits were kind on that road." }, nil },  -- voice-batch4-fixed19.md:23
    { "P", { "thrall", "deaths", "some" }, "add", { "[DEATHS]. Give me a moment before we speak of the rest." }, nil },  -- voice-batch4-fixed19.md:24
    { "P", { "thrall", "wipes" }, "replace", { "The whole company fell [TIMES]. I know the silence that follows when there is no one left on their feet.", "The whole company fell [TIMES]. Let the hall be quiet awhile." }, nil },  -- voice-batch4-fixed19.md:25
    { "P", { "thrall", "sign" }, "add", { "Leave the fire banked. The wind off Durotar will be cold before dawn.", "May the spirits grant you a quiet night.", "Let the fire burn down. We have heard enough of battle for one evening." }, nil },  -- voice-batch4-fixed19.md:26
    { "P", { "thrall", "dungeon", "Ragefire Chasm", "open" }, "add", { "Orgrimmar goes about its business above the chasm. Listen to the streets, then hear what happened beneath them.", "Lay your hand on the stone. Ragefire is close enough that I think of it whenever the floor grows warm.", "The Searing Blade found a shadow under our own city. [COUNT] of ours went down into that darkness." }, nil },  -- voice-batch4-fixed19.md:27
    { "P", { "thrall", "dungeon", "Ragefire Chasm", "verdict", "good" }, "add", { "Bazzalan and Jergosh fell. I can give Orgrimmar that much good news." }, nil },  -- voice-batch4-fixed19.md:28
    { "P", { "thrall", "dungeon", "Ragefire Chasm", "verdict", "some" }, "add", { "One of the Searing Blade's two leaders fell. Keep the other name before me." }, nil },  -- voice-batch4-fixed19.md:29
    { "P", { "thrall", "dungeon", "Ragefire Chasm", "verdict", "none" }, "add", { "Neither Bazzalan nor Jergosh fell on this journey. I still have cause to watch the chasm." }, nil },  -- voice-batch4-fixed19.md:30
    { "P", { "thrall", "dungeon", "Ragefire Chasm", "verdict", "progress" }, "add", { "The party won fights below our streets. I am still listening for the names Bazzalan and Jergosh." }, nil },  -- voice-batch4-fixed19.md:31
    { "P", { "thrall", "dungeon", "Ragefire Chasm", "bosses", "Bazzalan" }, "add", { "Bazzalan fell beneath Orgrimmar, where the Searing Blade had made a place for him" }, nil },  -- voice-batch4-fixed19.md:32
    { "P", { "thrall", "dungeon", "Ragefire Chasm", "bosses", "Jergosh" }, "add", { "the fall of Jergosh the Invoker struck at the Searing Blade under our streets" }, nil },  -- voice-batch4-fixed19.md:33
    { "P", { "thrall", "dungeon", "Ragefire Chasm", "titles", "good" }, "add", { "Beneath Our Own Streets", "The Hidden Enemy" }, nil },  -- voice-batch4-fixed19.md:34
    { "P", { "thrall", "dungeon", "Ragefire Chasm", "titles", "some" }, "add", { "One Name Remains" }, nil },  -- voice-batch4-fixed19.md:35
    { "P", { "thrall", "dungeon", "Ragefire Chasm", "titles", "none" }, "add", { "Whispers Under Orgrimmar" }, nil },  -- voice-batch4-fixed19.md:36
    { "P", { "thrall", "dungeon", "Blackrock Depths", "open" }, "replace", { "Put another coal on the brazier. I want a little of the mountain's heat while I speak of [D].", "I keep a place on this map for the Dark Iron. Tonight I have a company of the Horde to speak of there.", "A mountain has a deeper voice than any war drum. Hear what happened to the party in [D]." }, nil },  -- voice-batch4-fixed19.md:37
    { "P", { "thrall", "dungeon", "Blackrock Depths", "verdict", "good" }, "add", { "Thaurissan fell. The mountain will burn a little quieter for it." }, nil },  -- voice-batch4-fixed19.md:38
    { "P", { "thrall", "dungeon", "Blackrock Depths", "verdict", "progress" }, "add", { "Thaurissan did not fall. Tell me what the party accomplished in his halls." }, nil },  -- voice-batch4-fixed19.md:39
    { "P", { "thrall", "dungeon", "Blackrock Depths", "verdict", "none" }, "add", { "Thaurissan did not fall. Tell me what met our people beneath his mountain." }, nil },  -- voice-batch4-fixed19.md:40
    { "P", { "thrall", "dungeon", "Blackrock Depths", "bosses", "Thaurissan" }, "add", { "Emperor Dagran Thaurissan fell in the Imperial Seat" }, nil },  -- voice-batch4-fixed19.md:41
    { "P", { "thrall", "dungeon", "Blackrock Depths", "titles", "good" }, "add", { "Fire and Chains", "The Emperor Falls" }, nil },  -- voice-batch4-fixed19.md:42
    { "P", { "thrall", "dungeon", "Blackrock Depths", "titles", "none" }, "add", { "Beneath the Mountain" }, nil },  -- voice-batch4-fixed19.md:43
    { "L", { "thrall", "idea", "loyalty" }, "replace", { "Before I put a name on a muster roll, I ask who will stand beside it." }, nil },  -- voice-batch4-fixed19.md:51
    { "L", { "thrall", "idea", "conduct" }, "replace", { "In Durnholde I knew how well a man could swing a blade. I learned more from how he held it when the other man was down." }, nil },  -- voice-batch4-fixed19.md:52
    { "L", { "thrall", "idea", "remaining" }, "replace", { "I have run a finger down a muster roll after some of the names had gone. Each name still there asked something of me." }, nil },  -- voice-batch4-fixed19.md:53
    { "L", { "thrall", "idea", "unfinished" }, "replace", { "When I ask the earth a question, sometimes I have to wait through a long silence. I can wait here, too." }, nil },  -- voice-batch4-fixed19.md:54
    { "L", { "thrall", "idea", "endurance" }, "replace", { "I still remember the taste of sand in the ring. Tell me the company's part of that story." }, nil },  -- voice-batch4-fixed19.md:55
    { "L", { "thrall", "idea", "companionship" }, "replace", { "In Grommash Hold the officers speak first. Tell me who stood beside whom when the blows fell." }, nil },  -- voice-batch4-fixed19.md:56
    { "L", { "thrall", "idea", "work" }, "replace", { "At dawn in Durotar I can hear axes from the Hold. I sit awhile and listen to the ordinary work of the Horde." }, nil },  -- voice-batch4-fixed19.md:57
    { "L", { "thrall", "payoff", "loyalty" }, "replace", { "There is room on my side of the fire for those who stayed together." }, nil },  -- voice-batch4-fixed19.md:58
    { "L", { "thrall", "payoff", "conduct" }, "replace", { "The company has judged that conduct. Drek'Thar taught me to let others finish before I answer." }, nil },  -- voice-batch4-fixed19.md:59
    { "L", { "thrall", "payoff", "resolve" }, "replace", { "!req:noleaver They stayed after defeat. I will remember who was willing to stand again.", "The company was beaten [BTIMES]. I know what it takes to rise when the sand is still in your teeth." }, nil },  -- voice-batch4-fixed19.md:60
    { "L", { "thrall", "payoff", "remaining" }, "replace", { "Those still there at the end have earned the warm side of my fire tonight." }, nil },  -- voice-batch4-fixed19.md:61
    { "L", { "thrall", "payoff", "balance" }, "replace", { "To hear one voice in the fighting and hear it again where healing is needed gives me heart." }, nil },  -- voice-batch4-fixed19.md:62
    { "L", { "thrall", "payoff", "preparation" }, "replace", { "I have tied my own pack in the dark and gone hungry for what I forgot. That warrior came prepared." }, nil },  -- voice-batch4-fixed19.md:63
    { "L", { "thrall", "payoff", "unfinished" }, "replace", { "That is where they stopped. Leave a coal alive in the brazier awhile." }, nil },  -- voice-batch4-fixed19.md:64
    { "L", { "thrall", "payoff", "endurance" }, "replace", { "In the Durnholde ring the crowd tired long before I did. This company had some of that in them." }, nil },  -- voice-batch4-fixed19.md:65
    { "L", { "thrall", "payoff", "companionship" }, "replace", { "Grom and I once shared a fire and said little all night. I think this company knows that kind of quiet." }, nil },  -- voice-batch4-fixed19.md:66
    { "L", { "thrall", "payoff", "discovery" }, "replace", { "I remember the first fire I shared with warriors who were strangers to me. I wonder if this company will share another." }, nil },  -- voice-batch4-fixed19.md:67
    { "L", { "thrall", "payoff", "work" }, "replace", { "I can let the fire burn low after a telling like that. The smoke smells of dry thorn tonight." }, nil },  -- voice-batch4-fixed19.md:68
    { "L", { "thrall", "interp", "clean" }, "replace", { "No one fell. I can take my hand from the edge of the table now." }, nil },  -- voice-batch4-fixed19.md:69
    { "L", { "thrall", "interp", "ironyHealer" }, "replace", { "The healer fell. May the spirits be gentle with one whose work was mending others." }, nil },  -- voice-batch4-fixed19.md:70
    { "L", { "thrall", "failing", "Deserter" }, "replace", { "Deserter is the company's word for [P]. I set both hands on the table before I lend that word my voice." }, nil },  -- voice-batch4-fixed19.md:71
    { "L", { "thrall", "cons", "departure" }, "replace", { "[P] left before the end. Bring those who stayed closer to the fire in the telling." }, nil },  -- voice-batch4-fixed19.md:72
    { "L", { "thrall", "cons", "departureCause" }, "add", { "The company says [P]'s leaving cost them the finish. Here in the Hold we let the coals settle before answering that." }, nil },  -- voice-batch4-fixed19.md:73
    { "L", { "thrall", "cons", "unfinished" }, "replace", { "Their work stopped there. Show me on the map how far they got." }, nil },  -- voice-batch4-fixed19.md:74
    { "L", { "thrall", "remained" }, "add", { "Tell me who was still there when the last torch burned low." }, nil },  -- voice-batch4-fixed19.md:75
    { "L", { "thrall", "quiet", "familiarity" }, "replace", { "I know the sound of a road told often. It is like the wind at the Hold's door. I still go to hear it." }, nil },  -- voice-batch4-fixed19.md:76
    { "L", { "thrall", "quiet", "companionship" }, "replace", { "Sit here a while. The wind can have the other side of the door." }, nil },  -- voice-batch4-fixed19.md:77
    { "L", { "thrall", "gift" }, "replace", { "[P] showed skill in [SKILL]. Drek'Thar would have marked it from across the camp." }, nil },  -- voice-batch4-fixed19.md:78
    { "L", { "thrall", "rem", "comeback" }, "replace", { "[BOSS] overcame the company [BTIMES]. In the end it was [BOSS] who fell." }, nil },  -- voice-batch4-fixed19.md:79
    { "L", { "thrall", "open", "character", "tank" }, "swap", { "I took the first blows in Durnholde's ring for years. I know what [C] carried at the front." }, { "[C] chose" } },  -- voice-batch4-fixed19.md:85
    { "L", { "thrall", "open", "character", "healer" }, "swap", { "Before we speak of the fighting, tell me how [C] tended the company." }, { "[C]'s work" } },  -- voice-batch4-fixed19.md:86
    { "L", { "thrall", "open", "outcome", "costly" }, "swap", { "The company prevailed in [D]. Give me a breath before I tell you what that cost." }, { "Victory came" } },  -- voice-batch4-fixed19.md:87
    { "L", { "thrall", "interp", "balance" }, "swap", { "[C] had a hand in the fighting. Where the company needed healing, [C] was there too." }, { "[C]'s strength" } },  -- voice-batch4-fixed19.md:88
    { "L", { "thrall", "interp", "growth" }, "swap", { "I remember [GROWN] from before. Tell me what [GROWN] can do now." }, { "[GROWN]'s progress" } },  -- voice-batch4-fixed19.md:89
    { "L", { "thrall", "payoff", "trustRenewed" }, "swap", { "I have heard what [C] did today. What I heard before still sits with me." }, { "I will not call" } },  -- voice-batch4-fixed19.md:90
    { "L", { "thrall", "rel", "complement", "tankHealer" }, "swap", { "[T] took the blows at the front in [D]. I give [H] credit for the healing there.", "No one mended me between blows in the ring. When I hear of [T] at the front, I listen for who kept [T] standing." }, { "*BANK*" } },  -- voice-batch4-fixed19.md:91
    { "L", { "thrall", "rel", "complement", "tankHealerWind" }, "swap", { "[H] healed [T]. The wind lent its strength to [U] while [H] kept up the healing." }, { "[H] held" } },  -- voice-batch4-fixed19.md:92
    { "L", { "thrall", "rel", "unrecorded" }, "swap", { "When the wind drops I listen for what I can still hear. Give me the deeds we know." }, { "I will not tell" } },  -- voice-batch4-fixed19.md:93
    { "L", { "thrall", "turn", "leaving" }, "swap", { "[P] left before the end. Tell me how the rest fared." }, { "[P] had to depart" } },  -- voice-batch4-fixed19.md:94
    { "P", { "magni", "open" }, "add", { "Move that ingot aside. Aye, the little one. I've a report from [D] to lay out.", "Hear that hammer through the floor? Give it a beat. Then I'll tell ye what our lot did in [D].", "I'll stand for this one. The chair can hold my crown while I tell ye about [D]." }, nil },  -- voice-batch4-fixed19.md:138
    { "P", { "magni", "verdict", "good" }, "add", { "Ye saw the job through. That's the word I'll give Ironforge." }, nil },  -- voice-batch4-fixed19.md:139
    { "P", { "magni", "verdict", "some" }, "add", { "There's more to do. I'd still shake the hands that did this much." }, nil },  -- voice-batch4-fixed19.md:140
    { "P", { "magni", "verdict", "none" }, "add", { "No foe fell. Come warm your knuckles and tell me what ye found." }, nil },  -- voice-batch4-fixed19.md:141
    { "P", { "magni", "deaths", "none" }, "add", { "Nobody fell. That's a figure a king can be glad of.", "Here's the part I'd have cried from the gates. Nobody fell in the fighting." }, nil },  -- voice-batch4-fixed19.md:142
    { "P", { "magni", "deaths", "some" }, "add", { "[DEATHS]. Put down that quill a moment. I want to hear those words said aloud.", "[DEATHS]. The smiths can hammer on without us for a breath." }, nil },  -- voice-batch4-fixed19.md:143
    { "P", { "magni", "wipes" }, "add", { "The whole company went down [TIMES]. A king can feel that through the soles of his boots.", "All down [TIMES]. I've heard sweeter sounds out of a cracked anvil." }, nil },  -- voice-batch4-fixed19.md:144
    { "P", { "magni", "sign" }, "add", { "If the Great Forge is still roaring when ye leave, give the smiths my good night.", "The fire's warm yet. Take a minute by it before ye go.", "My throat's dry as forge scale. Someone pour me a Thunderbrew." }, nil },  -- voice-batch4-fixed19.md:145
    { "P", { "magni", "dungeon", "Blackrock Depths", "open" }, "add", { "I've lived above a forge all my life. The thought of Moira beneath that mountain is enough to make the heat here feel cold.", "Say Blackrock aloud in this hall and I'll think of my daughter before ye finish the word. Go on. What happened down there?", "That throne of Thaurissan's has been on my mind long enough to wear a groove. What did our folk do in the Depths?" }, nil },  -- voice-batch4-fixed19.md:146
    { "P", { "magni", "dungeon", "Blackrock Depths", "verdict", "good" }, "add", { "Thaurissan fell. Now, has anyone word of Moira?", "The emperor's down. By the Forge, I've waited to hear those words." }, nil },  -- voice-batch4-fixed19.md:147
    { "P", { "magni", "dungeon", "Blackrock Depths", "verdict", "progress" }, "add", { "Thaurissan didn't fall. If ye won fights under that mountain, I'll hear every one." }, nil },  -- voice-batch4-fixed19.md:148
    { "P", { "magni", "dungeon", "Blackrock Depths", "verdict", "none" }, "add", { "Thaurissan didn't fall. I've got my beard in my fist just saying it." }, nil },  -- voice-batch4-fixed19.md:149
    { "P", { "magni", "dungeon", "Blackrock Depths", "bosses", "Thaurissan" }, "add", { "Dagran Thaurissan fell at his own Imperial Seat" }, nil },  -- voice-batch4-fixed19.md:150
    { "P", { "magni", "dungeon", "Blackrock Depths", "titles", "good" }, "add", { "The Dark Iron Seat", "The Fall of Thaurissan" }, nil },  -- voice-batch4-fixed19.md:151
    { "P", { "magni", "dungeon", "Blackrock Depths", "titles", "none" }, "add", { "Word from Blackrock" }, nil },  -- voice-batch4-fixed19.md:152
    { "P", { "magni", "dungeon", "Hall of Thanes", "open" }, "add", { "My throne sits over the bones of kings. Ye can see why I came off it when I heard word from [D].", "The names in [D] were cut deep enough to outlast the hands that carved them. Tell me what ye found among my dead.", "Dark Iron, they tell me, picking through the tombs of my fathers. I can near taste the dust. Tell me of [D]." }, nil },  -- voice-batch4-fixed19.md:153
    { "P", { "magni", "dungeon", "Hall of Thanes", "verdict", "good" }, "add", { "Durgen Dirgehammer fell among the old kings. By the Forge, that eases something in my chest." }, nil },  -- voice-batch4-fixed19.md:154
    { "P", { "magni", "dungeon", "Hall of Thanes", "verdict", "none" }, "add", { "No foe fell below my throne. I'd hear the rest before I go back up to sit on it." }, nil },  -- voice-batch4-fixed19.md:155
    { "P", { "magni", "dungeon", "Hall of Thanes", "verdict", "progress" }, "add", { "Ye had victories under my throne. I'll hear them, even with Dirgehammer still uncounted." }, nil },  -- voice-batch4-fixed19.md:156
    { "P", { "magni", "dungeon", "Hall of Thanes", "bosses", "Faldrim" }, "add", { "old Faldrim Anvilmar was put back in his tomb, grudge and all" }, nil },  -- voice-batch4-fixed19.md:157
    { "P", { "magni", "dungeon", "Hall of Thanes", "bosses", "Infurnus" }, "add", { "Infurnus went down in the deep heat under my throne" }, nil },  -- voice-batch4-fixed19.md:158
    { "P", { "magni", "dungeon", "Hall of Thanes", "bosses", "Magmatus" }, "add", { "Magmatus fell in the heat of the lower halls" }, nil },  -- voice-batch4-fixed19.md:159
    { "P", { "magni", "dungeon", "Hall of Thanes", "bosses", "Plunder" }, "add", { "Plunder fell down in the halls where we lay our kings" }, nil },  -- voice-batch4-fixed19.md:160
    { "P", { "magni", "dungeon", "Hall of Thanes", "bosses", "Durgen" }, "add", { "Durgen Dirgehammer fell in the Reliquary of Kings, among my own dead" }, nil },  -- voice-batch4-fixed19.md:161
    { "P", { "magni", "dungeon", "Hall of Thanes", "bosses", "Dirgehammer" }, "add", { "Durgen Dirgehammer fell in the Reliquary of Kings, among my own dead" }, nil },  -- voice-batch4-fixed19.md:162
    { "P", { "magni", "dungeon", "Hall of Thanes", "bosses", "Durgehammer" }, "add", { "Durgen Dirgehammer fell in the Reliquary of Kings, among my own dead" }, nil },  -- voice-batch4-fixed19.md:163
    { "P", { "magni", "dungeon", "Hall of Thanes", "titles", "progress" }, "add", { "Blows Beneath the Throne" }, nil },  -- voice-batch4-fixed19.md:164
    { "P", { "magni", "dungeon", "Hall of Thanes", "titles", "good" }, "add", { "Dirgehammer in the Dust" }, nil },  -- voice-batch4-fixed19.md:165
    { "P", { "magni", "dungeon", "Hall of Thanes", "titles", "none" }, "add", { "The Unanswered Hall" }, nil },  -- voice-batch4-fixed19.md:166
    { "L", { "magni", "idea", "loyalty" }, "add", { "When I was in the line, I'd take a familiar shield beside mine any day. A crown hasn't changed that." }, nil },  -- voice-batch4-fixed19.md:176
    { "L", { "magni", "idea", "conduct" }, "add", { "I've seen a fine sword with a rotten grip. Mind what's holding the edge." }, nil },  -- voice-batch4-fixed19.md:177
    { "L", { "magni", "idea", "trustLost" }, "add", { "When a brace gives in the forge, every hand near it feels the jolt." }, nil },  -- voice-batch4-fixed19.md:178
    { "L", { "magni", "idea", "resolve" }, "add", { "I've had my teeth rattled hard enough to taste iron. I want to hear what they did after the blow." }, nil },  -- voice-batch4-fixed19.md:179
    { "L", { "magni", "idea", "remaining" }, "add", { "Once the ranks thin, ye can see whose boots are still on the line." }, nil },  -- voice-batch4-fixed19.md:180
    { "L", { "magni", "idea", "balance" }, "add", { "Some folk can fight with a hammer and be trusted to mend what the hammer broke. Hear this." }, nil },  -- voice-batch4-fixed19.md:181
    { "L", { "magni", "idea", "preparation" }, "add", { "A king sees the muster. A soldier checks what's rattling in his pack." }, nil },  -- voice-batch4-fixed19.md:182
    { "L", { "magni", "idea", "lending" }, "add", { "I've had a bellows boy put more into a piece of steel than the smith whose mark was on it." }, nil },  -- voice-batch4-fixed19.md:183
    { "L", { "magni", "idea", "unfinished" }, "add", { "Bring me the work as it stands. I can judge a piece before all the scale's knocked off." }, nil },  -- voice-batch4-fixed19.md:184
    { "L", { "magni", "idea", "endurance" }, "add", { "I used to count the dents before I handed my armor over. Let's hear what this company's armor would tell ye." }, nil },  -- voice-batch4-fixed19.md:185
    { "L", { "magni", "idea", "familiarity" }, "add", { "I know every worn spot between the throne and the Forge. Ye can know a road that well and still sweat on it." }, nil },  -- voice-batch4-fixed19.md:186
    { "L", { "magni", "idea", "companionship" }, "add", { "The names I liked to hear at muster were the ones I'd already stood beside." }, nil },  -- voice-batch4-fixed19.md:187
    { "L", { "magni", "idea", "discovery" }, "add", { "There's a queer feel to buckling on a shield beside folk ye can barely put a name to. I remember the first time I did it." }, nil },  -- voice-batch4-fixed19.md:188
    { "L", { "magni", "idea", "work" }, "add", { "The Great Forge has hours when all ye hear is good steady hammering. Give me the fighting that sounds like that." }, nil },  -- voice-batch4-fixed19.md:189
    { "L", { "magni", "payoff", "loyalty" }, "add", { "I'd give those who stayed a place in the same rank again." }, nil },  -- voice-batch4-fixed19.md:190
    { "L", { "magni", "payoff", "conduct" }, "add", { "I've heard the company's judgment. I'll take it with me when I go back to the throne." }, nil },  -- voice-batch4-fixed19.md:191
    { "L", { "magni", "payoff", "trustLost" }, "add", { "I've taken a blade back to the Forge for less. I'd want a good look at it before I put my weight on it again." }, nil },  -- voice-batch4-fixed19.md:192
    { "L", { "magni", "payoff", "resolve" }, "add", { "!req:noleaver The whole company stayed after defeat. I'd want those boots beside mine.", "Beaten [BTIMES], and back they went. I can feel my old jaw set just hearing it." }, nil },  -- voice-batch4-fixed19.md:193
    { "L", { "magni", "payoff", "remaining" }, "add", { "Keep the names of those still there at the end. I'd like them read here in Ironforge." }, nil },  -- voice-batch4-fixed19.md:194
    { "L", { "magni", "payoff", "balance" }, "add", { "I'd want that one near me in a fight. Give 'em a cheer for the healing while ye're at it." }, nil },  -- voice-batch4-fixed19.md:195
    { "L", { "magni", "payoff", "preparation" }, "add", { "I'd let the one who packed like that check my own kit before a march." }, nil },  -- voice-batch4-fixed19.md:196
    { "L", { "magni", "payoff", "lending" }, "add", { "I know who put the air in that forge. Give the lender a share of the cheer." }, nil },  -- voice-batch4-fixed19.md:197
    { "L", { "magni", "payoff", "unfinished" }, "add", { "The iron's off the anvil for now. There's heat in it yet." }, nil },  -- voice-batch4-fixed19.md:198
    { "L", { "magni", "payoff", "endurance" }, "add", { "I heard the falls. I can still hear the hammering between them." }, nil },  -- voice-batch4-fixed19.md:199
    { "L", { "magni", "payoff", "familiarity" }, "add", { "I'd trust those boots to find their way through in the dark. Ironforge can be glad of folk who know the road so well." }, nil },  -- voice-batch4-fixed19.md:200
    { "L", { "magni", "payoff", "companionship" }, "add", { "Those names go together like stout and a cold morning." }, nil },  -- voice-batch4-fixed19.md:201
    { "L", { "magni", "payoff", "discovery" }, "add", { "First road together, was it? First round's on me if they take another." }, nil },  -- voice-batch4-fixed19.md:202
    { "L", { "magni", "payoff", "work" }, "add", { "That struck square. I'd hear work like that over the bellows any day." }, nil },  -- voice-batch4-fixed19.md:203
    { "L", { "magni", "interp", "clean" }, "add", { "Nobody fell. Read that out over the Great Forge." }, nil },  -- voice-batch4-fixed19.md:204
    { "L", { "magni", "interp", "preparation" }, "add", { "There's the sort of pack I'd have inspected before I inspected the polish on anyone's boots." }, nil },  -- voice-batch4-fixed19.md:205
    { "L", { "magni", "interp", "ironyHealer" }, "add", { "Our healer gave aid and fell. that's where I'd ask the hammers to stop a moment." }, nil },  -- voice-batch4-fixed19.md:206
    { "L", { "magni", "interp", "lending" }, "add", { "Wind in one set of hands and a blow out of another. I can hear the forge in that." }, nil },  -- voice-batch4-fixed19.md:207
    { "L", { "magni", "failing", "Deserter" }, "add", { "Deserter was the company's word for [P]. I'll hear it from their mouths before I put a king's weight behind it." }, nil },  -- voice-batch4-fixed19.md:208
    { "L", { "magni", "cons", "departure" }, "add", { "[P] left before the finish. What have we from the folk still there?" }, nil },  -- voice-batch4-fixed19.md:209
    { "L", { "magni", "cons", "departureCause" }, "add", { "The company says [P]'s leaving cost them the finish. that's their word on it. Mine can wait." }, nil },  -- voice-batch4-fixed19.md:210
    { "L", { "magni", "cons", "unfinished" }, "add", { "There's work left. I'll hear what they managed before I ask about the rest." }, nil },  -- voice-batch4-fixed19.md:211
    { "L", { "magni", "remained" }, "add", { "Read me the names of the folk who were still there.", "Speak up for the folk who were still there. I want to hear their names over the hammers." }, nil },  -- voice-batch4-fixed19.md:212
    { "L", { "magni", "quiet", "familiarity" }, "add", { "That old road again. I could near feel the wear on the stone just hearing it named." }, nil },  -- voice-batch4-fixed19.md:213
    { "L", { "magni", "quiet", "companionship" }, "add", { "I can hear that one without my hand tightening on the arm of the throne." }, nil },  -- voice-batch4-fixed19.md:214
    { "L", { "magni", "gift" }, "add", { "[P] had a good hand for [SKILL]. I'd know the feel of good work with my eyes shut." }, nil },  -- voice-batch4-fixed19.md:215
    { "L", { "magni", "rem", "comeback" }, "add", { "[BOSS] put them down [BTIMES], and it was [BOSS] that fell in the end." }, nil },  -- voice-batch4-fixed19.md:216
    { "P", { "varimathras", "open" }, "add", { "How will this benefit me? Let us see. [COUNT] went into [D]." }, nil },  -- voice-batch4-fixed19.md:260
    { "P", { "varimathras", "open" }, "add", { "The Crusade crawls over Tirisfal like red ants. [COUNT] went into [D] to step on the largest." }, nil },  -- voice-batch4-fixed19.md:261
    { "P", { "varimathras", "open" }, "add", { "Blood in the news from [D]. How refreshing. Go on." }, nil },  -- voice-batch4-fixed19.md:262
    { "P", { "varimathras", "verdict", "good" }, "add", { "The four names I wanted have been crossed out. Adequate. The Dark Lady will be told you were useful. Do not let it go to your heads." }, nil },  -- voice-batch4-fixed19.md:263
    { "P", { "varimathras", "verdict", "some" }, "add", { "The company crossed out some of my chosen names. I can still make use of that." }, nil },  -- voice-batch4-fixed19.md:264
    { "P", { "varimathras", "verdict", "some" }, "add", { "Some of the Crusade's leaders are dead. The rest still breathe, and half a task is merely an excuse." }, nil },  -- voice-batch4-fixed19.md:265
    { "P", { "varimathras", "verdict", "progress" }, "add", { "Other Crusaders fell. I am still waiting for any of the names I asked about." }, nil },  -- voice-batch4-fixed19.md:266
    { "P", { "varimathras", "verdict", "none" }, "add", { "No foe fell. I am, however, accustomed to disappointment." }, nil },  -- voice-batch4-fixed19.md:267
    { "P", { "varimathras", "deaths", "none" }, "add", { "Nobody died. I do so hate replacing furniture." }, nil },  -- voice-batch4-fixed19.md:268
    { "P", { "varimathras", "deaths", "some" }, "add", { "[DEATHS]. I dislike paying for the Crusade's amusement." }, nil },  -- voice-batch4-fixed19.md:269
    { "P", { "varimathras", "deaths", "some" }, "add", { "Losses among our own. I shall have to revise what I thought this venture would cost." }, nil },  -- voice-batch4-fixed19.md:270
    { "P", { "varimathras", "deaths", "some" }, "add", { "You took [DEATHS] from zealots. I expected better. Not much better." }, nil },  -- voice-batch4-fixed19.md:271
    { "P", { "varimathras", "wipes" }, "add", { "The entire company fell [TIMES]. By humans. Let that sink in." }, nil },  -- voice-batch4-fixed19.md:272
    { "P", { "varimathras", "sign" }, "add", { "Now begone." }, nil },  -- voice-batch4-fixed19.md:273
    { "P", { "varimathras", "sign" }, "add", { "I'm always on the winning side. Today, so were you." }, nil },  -- voice-batch4-fixed19.md:274
    { "P", { "varimathras", "sign" }, "add", { "Go while I am still inclined to think well of you." }, nil },  -- voice-batch4-fixed19.md:275
    { "P", { "varimathras", "titles", "good" }, "add", { "Adequate" }, nil },  -- voice-batch4-fixed19.md:276
    { "P", { "varimathras", "titles", "good" }, "add", { "Red Ants" }, nil },  -- voice-batch4-fixed19.md:277
    { "P", { "varimathras", "titles", "some" }, "add", { "Scarlet Left on the Blade" }, nil },  -- voice-batch4-fixed19.md:278
    { "P", { "varimathras", "titles", "some" }, "add", { "Half a Task" }, nil },  -- voice-batch4-fixed19.md:279
    { "P", { "varimathras", "titles", "none" }, "add", { "Accustomed to Disappointment" }, nil },  -- voice-batch4-fixed19.md:280
    { "P", { "varimathras", "dungeon", "Scarlet Monastery", "open" }, "add", { "Incense over old blood. I can almost smell the Scarlet Monastery from here. What came of [D]?" }, nil },  -- voice-batch4-fixed19.md:288
    { "P", { "varimathras", "dungeon", "Scarlet Monastery", "open" }, "add", { "The Crusade grows pious with other people's blood. [COUNT] went into [D]." }, nil },  -- voice-batch4-fixed19.md:289
    { "P", { "varimathras", "dungeon", "Scarlet Monastery", "open" }, "add", { "The Crusade prays so loudly. If only they knew who reads their letters. What came back from [D]?" }, nil },  -- voice-batch4-fixed19.md:290
    { "P", { "varimathras", "dungeon", "Scarlet Monastery", "bosses", "Vishas" }, "add", { "Interrogator Vishas fell, and I imagine the stones kept his questions" }, nil },  -- voice-batch4-fixed19.md:291
    { "P", { "varimathras", "dungeon", "Scarlet Monastery", "bosses", "Thalnos" }, "add", { "Bloodmage Thalnos fell; whatever he meant to do with the dead can wait" }, nil },  -- voice-batch4-fixed19.md:292
    { "P", { "varimathras", "dungeon", "Scarlet Monastery", "bosses", "Loksey" }, "add", { "Houndmaster Loksey fell beside his kennels in the Library wing" }, nil },  -- voice-batch4-fixed19.md:293
    { "P", { "varimathras", "dungeon", "Scarlet Monastery", "bosses", "Doan" }, "add", { "Arcanist Doan fell with all that learning still on the shelves" }, nil },  -- voice-batch4-fixed19.md:294
    { "P", { "varimathras", "dungeon", "Scarlet Monastery", "bosses", "Herod" }, "add", { "Herod fell; how sweetly the armory must have carried the sound" }, nil },  -- voice-batch4-fixed19.md:295
    { "P", { "varimathras", "dungeon", "Scarlet Monastery", "bosses", "Fairbanks" }, "add", { "Fairbanks fell; the Crusade never did ask what he knew" }, nil },  -- voice-batch4-fixed19.md:296
    { "P", { "varimathras", "dungeon", "Scarlet Monastery", "bosses", "Mograine" }, "add", { "Scarlet Commander Mograine fell where the altar candles burn" }, nil },  -- voice-batch4-fixed19.md:297
    { "P", { "varimathras", "dungeon", "Scarlet Monastery", "bosses", "Whitemane" }, "add", { "High Inquisitor Whitemane fell, which should make the next hymn a little thinner" }, nil },  -- voice-batch4-fixed19.md:298
    { "P", { "varimathras", "dungeon", "Scarlet Monastery", "titles", "progress" }, "add", { "Blood Beyond the List" }, nil },  -- voice-batch4-fixed19.md:299
    { "P", { "varimathras", "stat", "lines" }, "add", { "[P] dealt [N] damage. An interesting figure, should I ever need a favor." }, nil },  -- voice-batch4-fixed19.md:305
    { "P", { "varimathras", "stat", "lines" }, "add", { "[P] did the most damage, [N] of it. The others may learn something." }, nil },  -- voice-batch4-fixed19.md:306
    { "L", { "varimathras", "idea", "loyalty" }, "add", { "A promise from a comrade is useful. I like to see what it will fetch when the bidding starts." }, nil },  -- voice-batch4-fixed19.md:314
    { "L", { "varimathras", "idea", "conduct" }, "add", { "Talent catches the eye. I prefer to watch what its owner does when the eye turns away." }, nil },  -- voice-batch4-fixed19.md:315
    { "L", { "varimathras", "idea", "trustLost" }, "add", { "I know the sound a latch makes when someone has stopped trusting the lock." }, nil },  -- voice-batch4-fixed19.md:316
    { "L", { "varimathras", "idea", "resolve" }, "add", { "Defeat has an aftertaste. Let us see what they made of it." }, nil },  -- voice-batch4-fixed19.md:317
    { "L", { "varimathras", "idea", "remaining" }, "add", { "A thin court makes it so much easier to see who still stands beside the throne." }, nil },  -- voice-batch4-fixed19.md:318
    { "L", { "varimathras", "idea", "balance" }, "add", { "Some hands can draw blood and dress the wound. Keep an eye on those hands." }, nil },  -- voice-batch4-fixed19.md:319
    { "L", { "varimathras", "idea", "preparation" }, "add", { "A potion bought in daylight costs considerably less than a favor begged in the dark." }, nil },  -- voice-batch4-fixed19.md:320
    { "L", { "varimathras", "idea", "lending" }, "add", { "I always look for the hand under the table. Gifts so rarely arrive unassisted." }, nil },  -- voice-batch4-fixed19.md:321
    { "L", { "varimathras", "idea", "unfinished" }, "add", { "Leave the door ajar. There is more to see through it yet." }, nil },  -- voice-batch4-fixed19.md:322
    { "L", { "varimathras", "idea", "endurance" }, "add", { "A defeat may be savored. Several require a palate I have yet to acquire." }, nil },  -- voice-batch4-fixed19.md:323
    { "L", { "varimathras", "idea", "familiarity" }, "add", { "Even a familiar crypt holds a surprise if you wait long enough." }, nil },  -- voice-batch4-fixed19.md:324
    { "L", { "varimathras", "idea", "companionship" }, "add", { "Old allies can tell when to stand close enough to hear a whisper." }, nil },  -- voice-batch4-fixed19.md:325
    { "L", { "varimathras", "idea", "discovery" }, "add", { "How much would you wager on a company that has scarcely learned whose footsteps are whose?" }, nil },  -- voice-batch4-fixed19.md:326
    { "L", { "varimathras", "idea", "work" }, "add", { "Let us have the plain work for once. I can supply the velvet." }, nil },  -- voice-batch4-fixed19.md:327
    { "L", { "varimathras", "payoff", "loyalty" }, "add", { "I shall remember who stayed. I expect they will find that a mixed blessing." }, nil },  -- voice-batch4-fixed19.md:328
    { "L", { "varimathras", "payoff", "conduct" }, "add", { "The company has rendered its judgment. I find guild justice quite diverting when it costs me nothing." }, nil },  -- voice-batch4-fixed19.md:329
    { "L", { "varimathras", "payoff", "trustLost" }, "add", { "I would leave the old favors exactly where they are. The company has fresh reason to weigh them." }, nil },  -- voice-batch4-fixed19.md:330
    { "L", { "varimathras", "payoff", "resolve" }, "add", { "Beaten [BTIMES], and they went back. How disagreeable that must have been for the opposition." }, nil },  -- voice-batch4-fixed19.md:331
    { "L", { "varimathras", "payoff", "remaining" }, "add", { "So much easier to see the useful ones when the room thins out." }, nil },  -- voice-batch4-fixed19.md:332
    { "L", { "varimathras", "payoff", "balance" }, "add", { "One pair of hands dealt injury and relief. I should like to borrow such hands." }, nil },  -- voice-batch4-fixed19.md:333
    { "L", { "varimathras", "payoff", "preparation" }, "add", { "I like someone who arrives with a supply of their own miracles." }, nil },  -- voice-batch4-fixed19.md:334
    { "L", { "varimathras", "payoff", "lending" }, "add", { "The hand that lent its strength deserves a share. Yes, I am capable of saying so." }, nil },  -- voice-batch4-fixed19.md:335
    { "L", { "varimathras", "payoff", "unfinished" }, "add", { "Leave it there for now. I can smell warm blood through a door that is only half open." }, nil },  -- voice-batch4-fixed19.md:336
    { "L", { "varimathras", "payoff", "endurance" }, "add", { "There is a certain pleasure in hearing what they managed between those defeats." }, nil },  -- voice-batch4-fixed19.md:337
    { "L", { "varimathras", "payoff", "familiarity" }, "add", { "They knew the road well enough for the dark to lose some of its entertainment value." }, nil },  -- voice-batch4-fixed19.md:338
    { "L", { "varimathras", "payoff", "companionship" }, "add", { "Familiar company. One can almost hear how little needs saying." }, nil },  -- voice-batch4-fixed19.md:339
    { "L", { "varimathras", "payoff", "discovery" }, "add", { "A fresh company with something worth telling already. I would keep an eye on that." }, nil },  -- voice-batch4-fixed19.md:340
    { "L", { "varimathras", "payoff", "work" }, "add", { "Solid work. The Dark Lady has uses for solid work." }, nil },  -- voice-batch4-fixed19.md:341
    { "L", { "varimathras", "interp", "clean" }, "add", { "No deaths. How very economical." }, nil },  -- voice-batch4-fixed19.md:342
    { "L", { "varimathras", "interp", "preparation" }, "add", { "Someone thought to bring supplies. I admire a little foresight in the living." }, nil },  -- voice-batch4-fixed19.md:343
    { "L", { "varimathras", "interp", "ironyHealer" }, "add", { "Their healer fell. Even I find that an unprofitable turn." }, nil },  -- voice-batch4-fixed19.md:344
    { "L", { "varimathras", "interp", "lending" }, "add", { "I noticed the gift behind the blow. I generally do." }, nil },  -- voice-batch4-fixed19.md:345
    { "L", { "varimathras", "failing", "Deserter" }, "add", { "Deserter, says the company of [P]. A word with a long reach, once spoken among one's own." }, nil },  -- voice-batch4-fixed19.md:346
    { "L", { "varimathras", "cons", "departure" }, "add", { "[P] left early. I am more interested in the chairs still occupied." }, nil },  -- voice-batch4-fixed19.md:347
    { "L", { "varimathras", "cons", "departureCause" }, "add", { "The company attributes the unfinished work to [P]'s departure. That is their accusation." }, nil },  -- voice-batch4-fixed19.md:348
    { "L", { "varimathras", "cons", "unfinished" }, "add", { "Unfinished. Carry on, then. There is still something here worth my attention." }, nil },  -- voice-batch4-fixed19.md:349
    { "L", { "varimathras", "remained" }, "add", { "Let us hear who was still there when the company stopped." }, nil },  -- voice-batch4-fixed19.md:350
    { "L", { "varimathras", "quiet", "familiarity" }, "add", { "Even the hinges on that old road must know the sound of them." }, nil },  -- voice-batch4-fixed19.md:351
    { "L", { "varimathras", "quiet", "companionship" }, "add", { "Old companions. I can speak softly around old companions." }, nil },  -- voice-batch4-fixed19.md:352
    { "L", { "varimathras", "gift" }, "add", { "[P] showed a gift for [SKILL]. A talent worth remembering when a favor is needed." }, nil },  -- voice-batch4-fixed19.md:353
    { "L", { "varimathras", "rem", "comeback" }, "add", { "[BOSS] put them down [BTIMES]. How delicious that [BOSS] should be the one to fall at the end." }, nil },  -- voice-batch4-fixed19.md:354
    { "P", { "shaw", "open" }, "add", { "The seal is intact. Set the dispatch from [D] by the candle stub." }, nil },  -- voice-batch4-fixed19.md:398
    { "P", { "shaw", "open" }, "add", { "I have word from [D]. We can begin without the street version." }, nil },  -- voice-batch4-fixed19.md:399
    { "P", { "shaw", "open" }, "add", { "Close the door. Someone has brought news from [D]." }, nil },  -- voice-batch4-fixed19.md:400
    { "P", { "shaw", "verdict", "good" }, "add", { "The target's down. I'll take the pin out of the map." }, nil },  -- voice-batch4-fixed19.md:401
    { "P", { "shaw", "verdict", "some" }, "add", { "Some of them went down. The others will be sleeping lighter." }, nil },  -- voice-batch4-fixed19.md:402
    { "P", { "shaw", "verdict", "none" }, "add", { "Nothing fell. I've sat a week in the Old Town rain for less." }, nil },  -- voice-batch4-fixed19.md:403
    { "P", { "shaw", "deaths", "none" }, "add", { "Everyone walked out. In my line of work that's rarer than you'd think." }, nil },  -- voice-batch4-fixed19.md:404
    { "P", { "shaw", "deaths", "some" }, "add", { "[DEATHS]. I'll want to know where each one was standing." }, nil },  -- voice-batch4-fixed19.md:405
    { "P", { "shaw", "deaths", "some" }, "add", { "There were deaths. Rougher work than the street will ever hear about." }, nil },  -- voice-batch4-fixed19.md:406
    { "P", { "shaw", "wipes" }, "add", { "The whole company went down [TIMES]. Nobody outside this room needs to hear that." }, nil },  -- voice-batch4-fixed19.md:407
    { "P", { "shaw", "sign" }, "add", { "Leave the original with me." }, nil },  -- voice-batch4-fixed19.md:408
    { "P", { "shaw", "sign" }, "add", { "Pinch out the candle on your way past the door." }, nil },  -- voice-batch4-fixed19.md:409
    { "P", { "shaw", "sign" }, "add", { "If anyone asks, you came about a leaking roof." }, nil },  -- voice-batch4-fixed19.md:410
    { "P", { "shaw", "titles", "good" }, "add", { "Target Confirmed" }, nil },  -- voice-batch4-fixed19.md:411
    { "P", { "shaw", "titles", "some" }, "add", { "A Pin Still in the Map" }, nil },  -- voice-batch4-fixed19.md:412
    { "P", { "shaw", "titles", "none" }, "add", { "A Quiet Watch" }, nil },  -- voice-batch4-fixed19.md:413
    { "P", { "shaw", "dungeon", "Alcaz Prison", "open" }, "add", { "Alcaz. Damp paper and good reasons to keep the door shut. Give me what came from [D]." }, nil },  -- voice-batch4-fixed19.md:421
    { "P", { "shaw", "dungeon", "Alcaz Prison", "open" }, "add", { "There's a rumor about the king in those cells. I've buried rumors before. Tell me about [D]." }, nil },  -- voice-batch4-fixed19.md:422
    { "P", { "shaw", "dungeon", "Alcaz Prison", "open" }, "add", { "Defias and naga in the same prison. Somebody's paying both. What came out of [D]?" }, nil },  -- voice-batch4-fixed19.md:423
    { "P", { "shaw", "dungeon", "Alcaz Prison", "verdict", "good" }, "add", { "The dragon under Alcaz fell. Leave the line about the king open." }, nil },  -- voice-batch4-fixed19.md:424 +boss-name-check
    { "P", { "shaw", "dungeon", "Alcaz Prison", "verdict", "progress" }, "add", { "Others fell at Alcaz. The dragon below the cells wasn't among them." }, nil },  -- voice-batch4-fixed19.md:425 +boss-name-check
    { "P", { "shaw", "dungeon", "Alcaz Prison", "verdict", "none" }, "add", { "Nothing fell at Alcaz. The rumor about the king stays a rumor." }, nil },  -- voice-batch4-fixed19.md:426
    { "P", { "shaw", "dungeon", "Alcaz Prison", "bosses", "Ca'zass" }, "add", { "Tidemistress Ca'zass fell; I've seen what naga leave on the stones when they come ashore" }, nil },  -- voice-batch4-fixed19.md:427
    { "P", { "shaw", "dungeon", "Alcaz Prison", "bosses", "Wrex" }, "add", { "Overseer Wrex fell; the Stockade has men who'd have recognized his way of keeping order" }, nil },  -- voice-batch4-fixed19.md:428
    { "P", { "shaw", "dungeon", "Alcaz Prison", "bosses", "Katerina" }, "add", { "Katerina the Cleaner fell; her chaplains with her" }, nil },  -- voice-batch4-fixed19.md:429
    { "P", { "shaw", "dungeon", "Alcaz Prison", "bosses", "Blazeroar" }, "add", { "Blazeroar fell, and she was no human jailer at the end" }, nil },  -- voice-batch4-fixed19.md:430 +boss-name-check
    { "P", { "shaw", "dungeon", "Alcaz Prison", "bosses", "Questioner" }, "add", { "the Questioner fell with nothing left to ask" }, nil },  -- voice-batch4-fixed19.md:431 +boss-name-check
    { "P", { "shaw", "dungeon", "Alcaz Prison", "titles", "good" }, "add", { "The Dragon Under Alcaz" }, nil },  -- voice-batch4-fixed19.md:432 +boss-name-check
    { "P", { "shaw", "dungeon", "Alcaz Prison", "titles", "progress" }, "add", { "Other Names at Alcaz" }, nil },  -- voice-batch4-fixed19.md:433
    { "P", { "shaw", "dungeon", "Alcaz Prison", "titles", "none" }, "add", { "A Rumor in the Cells" }, nil },  -- voice-batch4-fixed19.md:434
    { "L", { "shaw", "idea", "loyalty" }, "add", { "When I ask who held the line, start with the people the guild expected to find there." }, nil },  -- voice-batch4-fixed19.md:442
    { "L", { "shaw", "idea", "conduct" }, "add", { "The Defias have had some excellent knife hands. I used to ask the Stockade guards what those hands did off duty." }, nil },  -- voice-batch4-fixed19.md:443
    { "L", { "shaw", "idea", "trustLost" }, "add", { "With an old contact, I notice the first time I reach for the second source." }, nil },  -- voice-batch4-fixed19.md:444
    { "L", { "shaw", "idea", "resolve" }, "add", { "They went back. Tell me what we can place between the attempts." }, nil },  -- voice-batch4-fixed19.md:445
    { "L", { "shaw", "idea", "remaining" }, "add", { "At the end, look at who's still in the room. Informants taught me that." }, nil },  -- voice-batch4-fixed19.md:446
    { "L", { "shaw", "idea", "balance" }, "add", { "A good agent carries a knife and a bandage. I trust the ones who know when to use which." }, nil },  -- voice-batch4-fixed19.md:447
    { "L", { "shaw", "idea", "preparation" }, "add", { "I've watched rain run down the Old Town slate while an agent fumbled with his kit. Pack it so you can find things in the dark." }, nil },  -- voice-batch4-fixed19.md:448
    { "L", { "shaw", "idea", "lending" }, "add", { "A useful lead seldom belongs entirely to the person who follows it." }, nil },  -- voice-batch4-fixed19.md:449
    { "L", { "shaw", "idea", "unfinished" }, "add", { "When a contact misses a meeting, the door they used last time is still a place to start." }, nil },  -- voice-batch4-fixed19.md:450
    { "L", { "shaw", "idea", "endurance" }, "add", { "The Stockade taught me to listen after the shouting. What people do in the quiet can tell you more." }, nil },  -- voice-batch4-fixed19.md:451
    { "L", { "shaw", "idea", "familiarity" }, "add", { "I can walk Old Town by the sound of the shutters. I'd still notice a new bolt." }, nil },  -- voice-batch4-fixed19.md:452
    { "L", { "shaw", "idea", "companionship" }, "add", { "Two agents who've worked together don't look at each other before they move." }, nil },  -- voice-batch4-fixed19.md:453
    { "L", { "shaw", "idea", "discovery" }, "add", { "On a first job together, I watch who turns their back on whom." }, nil },  -- voice-batch4-fixed19.md:454
    { "L", { "shaw", "idea", "work" }, "add", { "Most of my work is a wet collar and a long wait. The knife gets all the talk." }, nil },  -- voice-batch4-fixed19.md:455
    { "L", { "shaw", "payoff", "loyalty" }, "add", { "The ones who stayed are the ones I would ask about a second assignment." }, nil },  -- voice-batch4-fixed19.md:456
    { "L", { "shaw", "payoff", "conduct" }, "add", { "The company has made up its mind about them. They were closer to it than I was." }, nil },  -- voice-batch4-fixed19.md:457
    { "L", { "shaw", "payoff", "trustLost" }, "add", { "I'd move the next meeting. Let the old door go unanswered." }, nil },  -- voice-batch4-fixed19.md:458
    { "L", { "shaw", "payoff", "resolve" }, "add", { "Beaten [BTIMES] and they still went back. I've had agents give up a stakeout over a leaky roof." }, nil },  -- voice-batch4-fixed19.md:459
    { "L", { "shaw", "payoff", "remaining" }, "add", { "Those are the faces I'd look for at the next safe house." }, nil },  -- voice-batch4-fixed19.md:460
    { "L", { "shaw", "payoff", "balance" }, "add", { "One pair of hands on both jobs. I'd recruit that." }, nil },  -- voice-batch4-fixed19.md:461
    { "L", { "shaw", "payoff", "preparation" }, "add", { "Someone packed for trouble. I've watched poison take hold while an agent searched the wrong pocket." }, nil },  -- voice-batch4-fixed19.md:462
    { "L", { "shaw", "payoff", "lending" }, "add", { "Every good informant knows the person who opens the door deserves a share." }, nil },  -- voice-batch4-fixed19.md:463
    { "L", { "shaw", "payoff", "unfinished" }, "add", { "There was work worth doing before the trail went cold." }, nil },  -- voice-batch4-fixed19.md:464
    { "L", { "shaw", "payoff", "endurance" }, "add", { "They got work done between setbacks. That's what I pay an agent for when the easy jobs dry up." }, nil },  -- voice-batch4-fixed19.md:465
    { "L", { "shaw", "payoff", "familiarity" }, "add", { "They knew the route. You can spend more time watching windows when you know where your feet are going." }, nil },  -- voice-batch4-fixed19.md:466
    { "L", { "shaw", "payoff", "companionship" }, "add", { "I've seen veteran partners cross a room like that. Each knows which corner the other will take." }, nil },  -- voice-batch4-fixed19.md:467
    { "L", { "shaw", "payoff", "discovery" }, "add", { "First job together and they've already given me something to ask about when they meet again." }, nil },  -- voice-batch4-fixed19.md:468
    { "L", { "shaw", "payoff", "work" }, "add", { "The work stands. It will survive a plain description." }, nil },  -- voice-batch4-fixed19.md:469
    { "L", { "shaw", "interp", "clean" }, "add", { "No deaths. I've had quieter weeks in Old Town, but not many." }, nil },  -- voice-batch4-fixed19.md:470
    { "L", { "shaw", "interp", "preparation" }, "add", { "A full kit earns its weight the first time you reach for it in the dark." }, nil },  -- voice-batch4-fixed19.md:471
    { "L", { "shaw", "interp", "ironyHealer" }, "add", { "The healer fell. In my trade we call that losing the exit." }, nil },  -- voice-batch4-fixed19.md:472
    { "L", { "shaw", "interp", "lending" }, "add", { "There's often a second set of fingerprints on the best work." }, nil },  -- voice-batch4-fixed19.md:473
    { "L", { "shaw", "failing", "Deserter" }, "add", { "The company voted Deserter for [P]. In my trade, anyone who slips out early gets a second look." }, nil },  -- voice-batch4-fixed19.md:474
    { "L", { "shaw", "cons", "departure" }, "add", { "[P] left before the end. Put the time beside the name, if we have it." }, nil },  -- voice-batch4-fixed19.md:475
    { "L", { "shaw", "cons", "departureCause" }, "add", { "The company says [P] leaving is why the job stopped short. That's their word, and they were there." }, nil },  -- voice-batch4-fixed19.md:476
    { "L", { "shaw", "cons", "unfinished" }, "add", { "They stopped short. Even a botched tail can tell you which doors a man avoids." }, nil },  -- voice-batch4-fixed19.md:477
    { "L", { "shaw", "remained" }, "add", { "Now, who was still there at the end?" }, nil },  -- voice-batch4-fixed19.md:478
    { "L", { "shaw", "quiet", "familiarity" }, "add", { "On an old route, you hear the floorboard that used to be quiet." }, nil },  -- voice-batch4-fixed19.md:479
    { "L", { "shaw", "quiet", "companionship" }, "add", { "Old partners. Sometimes a boot scuff is all the warning they need." }, nil },  -- voice-batch4-fixed19.md:480
    { "L", { "shaw", "gift" }, "add", { "[P] showed skill in [SKILL]. I'd remember that when a job comes up." }, nil },  -- voice-batch4-fixed19.md:481
    { "L", { "shaw", "rem", "comeback" }, "add", { "[BOSS] beat them [BTIMES]. Then [BOSS] fell. I'd ask what they saw on the way back in." }, nil },  -- voice-batch4-fixed19.md:482
    { "P", { "eitrigg", "open" }, "add", { "I have watched companies disappear on simpler roads than this. [COUNT] went into [D], and I waited for the report." }, nil },  -- voice-batch4-fixed19.md:526
    { "P", { "eitrigg", "open" }, "add", { "[COUNT] went into [D]. I want the warband heard before we speak of the next march." }, nil },  -- voice-batch4-fixed19.md:527
    { "P", { "eitrigg", "open" }, "add", { "Sit by the coals. Tell me how it went for the warband in [D]." }, nil },  -- voice-batch4-fixed19.md:528
    { "P", { "eitrigg", "verdict", "good" }, "add", { "The work is done. Good. Let them eat before they talk." }, nil },  -- voice-batch4-fixed19.md:529
    { "P", { "eitrigg", "verdict", "some" }, "add", { "Some fell to their blades. Not all. I marched home from the Second War with less." }, nil },  -- voice-batch4-fixed19.md:530
    { "P", { "eitrigg", "verdict", "none" }, "add", { "No foe fell. Some days the mountain wins." }, nil },  -- voice-batch4-fixed19.md:531
    { "P", { "eitrigg", "deaths", "none" }, "add", { "All [COUNT] came back. In the old Horde, a return like that earned a song." }, nil },  -- voice-batch4-fixed19.md:532
    { "P", { "eitrigg", "deaths", "some" }, "add", { "[DEATHS]. Let the warband hear that before anything else." }, nil },  -- voice-batch4-fixed19.md:533
    { "P", { "eitrigg", "deaths", "some" }, "add", { "There were falls, some of them hard. The ancestors stood close today. Sit." }, nil },  -- voice-batch4-fixed19.md:534
    { "P", { "eitrigg", "wipes" }, "add", { "The whole company fell [TIMES]. I led warbands before Thrall was born. It never gets easier to hear." }, nil },  -- voice-batch4-fixed19.md:535
    { "P", { "eitrigg", "sign" }, "add", { "Lok-tar. Rest, all of you." }, nil },  -- voice-batch4-fixed19.md:536
    { "P", { "eitrigg", "sign" }, "add", { "Aka'magosh. Go, rest. I'll be here." }, nil },  -- voice-batch4-fixed19.md:537
    { "P", { "eitrigg", "sign" }, "add", { "Rest the armor. Mend the straps. There will be another march." }, nil },  -- voice-batch4-fixed19.md:538
    { "P", { "eitrigg", "titles", "good" }, "add", { "Their Work" }, nil },  -- voice-batch4-fixed19.md:539
    { "P", { "eitrigg", "titles", "some" }, "add", { "Work Left to Do" }, nil },  -- voice-batch4-fixed19.md:540
    { "P", { "eitrigg", "titles", "none" }, "add", { "Word from the warband" }, nil },  -- voice-batch4-fixed19.md:541
    { "P", { "eitrigg", "dungeon", "Alcaz Prison", "open" }, "add", { "The Kor'kron have gone quiet near Alcaz. Tell me what there is to tell from [D]." }, nil },  -- voice-batch4-fixed19.md:549
    { "P", { "eitrigg", "dungeon", "Alcaz Prison", "open" }, "add", { "Salt eats prison iron. I've heard those hinges scream before. What came out of [D]?" }, nil },  -- voice-batch4-fixed19.md:550
    { "P", { "eitrigg", "dungeon", "Alcaz Prison", "open" }, "add", { "I have waited for word of missing soldiers before. Set the word from [D] by the fire." }, nil },  -- voice-batch4-fixed19.md:551
    { "P", { "eitrigg", "dungeon", "Alcaz Prison", "open" }, "add", { "The Kor'kron do not go silent. When they do, someone must go and find out why. [COUNT] went into [D]." }, nil },  -- voice-batch4-fixed19.md:552
    { "P", { "eitrigg", "dungeon", "Alcaz Prison", "verdict", "good" }, "add", { "The dragon under Alcaz fell. Has there been word of the Kor'kron?" }, nil },  -- voice-batch4-fixed19.md:553 +boss-name-check
    { "P", { "eitrigg", "dungeon", "Alcaz Prison", "verdict", "progress" }, "add", { "Others fell at Alcaz. I have yet to hear that the dragon below fell." }, nil },  -- voice-batch4-fixed19.md:554 +boss-name-check
    { "P", { "eitrigg", "dungeon", "Alcaz Prison", "verdict", "none" }, "add", { "No answers yet. I am old. I have waited for answers before." }, nil },  -- voice-batch4-fixed19.md:555
    { "P", { "eitrigg", "dungeon", "Alcaz Prison", "bosses", "Ca'zass" }, "add", { "Tidemistress Ca'zass fell; the salt stink will hang in those cells a while" }, nil },  -- voice-batch4-fixed19.md:556
    { "P", { "eitrigg", "dungeon", "Alcaz Prison", "bosses", "Wrex" }, "add", { "Overseer Wrex fell; I've known overseers like him, in the camps" }, nil },  -- voice-batch4-fixed19.md:557
    { "P", { "eitrigg", "dungeon", "Alcaz Prison", "bosses", "Katerina" }, "add", { "Katerina the Cleaner fell; the cells will stay dirty a while" }, nil },  -- voice-batch4-fixed19.md:558
    { "P", { "eitrigg", "dungeon", "Alcaz Prison", "bosses", "Blazeroar" }, "add", { "Blazeroar fell; now someone can search the cells" }, nil },  -- voice-batch4-fixed19.md:559 +boss-name-check
    { "P", { "eitrigg", "dungeon", "Alcaz Prison", "bosses", "Questioner" }, "add", { "the Questioner fell; one less voice asking after the Kor'kron" }, nil },  -- voice-batch4-fixed19.md:560 +boss-name-check
    { "P", { "eitrigg", "dungeon", "Alcaz Prison", "titles", "good" }, "add", { "Word After the Dragon" }, nil },  -- voice-batch4-fixed19.md:561 +boss-name-check
    { "P", { "eitrigg", "dungeon", "Alcaz Prison", "titles", "good" }, "add", { "Word After the Dragon" }, nil },  -- voice-batch4-fixed19.md:562 +boss-name-check
    { "P", { "eitrigg", "dungeon", "Alcaz Prison", "titles", "progress" }, "add", { "Fighting in the Cells" }, nil },  -- voice-batch4-fixed19.md:563
    { "P", { "eitrigg", "dungeon", "Alcaz Prison", "titles", "none" }, "add", { "The Quiet of Alcaz" }, nil },  -- voice-batch4-fixed19.md:564
    { "P", { "eitrigg", "dungeon", "Lower Blackrock Spire", "open" }, "add", { "I was Blackrock once. I know what waits in that Spire. [COUNT] went into [D]." }, nil },  -- voice-batch4-fixed19.md:572
    { "P", { "eitrigg", "dungeon", "Lower Blackrock Spire", "open" }, "add", { "I remember the taste of the dust in the lower halls. Tell me what the warband found in [D]." }, nil },  -- voice-batch4-fixed19.md:573
    { "P", { "eitrigg", "dungeon", "Lower Blackrock Spire", "open" }, "add", { "Blackrock was my clan. There are things I still hear when someone says [D]. Go on." }, nil },  -- voice-batch4-fixed19.md:574
    { "P", { "eitrigg", "dungeon", "Lower Blackrock Spire", "verdict", "good" }, "add", { "Wyrmthalak fell. The lower halls will hear of it." }, nil },  -- voice-batch4-fixed19.md:575
    { "P", { "eitrigg", "dungeon", "Lower Blackrock Spire", "verdict", "progress" }, "add", { "The warband won fights in the lower halls. Wyrmthalak did not fall." }, nil },  -- voice-batch4-fixed19.md:576
    { "P", { "eitrigg", "dungeon", "Lower Blackrock Spire", "verdict", "none" }, "add", { "No enemy fell in the lower halls. I'll hear the rest." }, nil },  -- voice-batch4-fixed19.md:577
    { "P", { "eitrigg", "dungeon", "Lower Blackrock Spire", "bosses", "Omokk" }, "add", { "Highlord Omokk fell; ogres never did know their place in a Blackrock hall" }, nil },  -- voice-batch4-fixed19.md:578
    { "P", { "eitrigg", "dungeon", "Lower Blackrock Spire", "bosses", "Vosh" }, "add", { "Shadow Hunter Vosh'gajin fell; that one traded her ancestors for a shadow" }, nil },  -- voice-batch4-fixed19.md:579
    { "P", { "eitrigg", "dungeon", "Lower Blackrock Spire", "bosses", "Voone" }, "add", { "War Master Voone fell where the Dark Horde keeps its soldiers" }, nil },  -- voice-batch4-fixed19.md:580
    { "P", { "eitrigg", "dungeon", "Lower Blackrock Spire", "bosses", "Smolderweb" }, "add", { "Mother Smolderweb fell; the brood in those walls went quiet" }, nil },  -- voice-batch4-fixed19.md:581
    { "P", { "eitrigg", "dungeon", "Lower Blackrock Spire", "bosses", "Urok" }, "add", { "Urok Doomhowl fell, and the ogres around him" }, nil },  -- voice-batch4-fixed19.md:582
    { "P", { "eitrigg", "dungeon", "Lower Blackrock Spire", "bosses", "Zigris" }, "add", { "Quartermaster Zigris fell; the Dark Horde's stores are someone else's now" }, nil },  -- voice-batch4-fixed19.md:583
    { "P", { "eitrigg", "dungeon", "Lower Blackrock Spire", "bosses", "Halycon" }, "add", { "Halycon fell; the Blackrock still let worgs eat from their hands" }, nil },  -- voice-batch4-fixed19.md:584
    { "P", { "eitrigg", "dungeon", "Lower Blackrock Spire", "bosses", "Gizrul" }, "add", { "Gizrul the Slavener fell; the worg den is empty now" }, nil },  -- voice-batch4-fixed19.md:585
    { "P", { "eitrigg", "dungeon", "Lower Blackrock Spire", "bosses", "Wyrmthalak" }, "add", { "Overlord Wyrmthalak fell at his gates" }, nil },  -- voice-batch4-fixed19.md:586
    { "P", { "eitrigg", "dungeon", "Lower Blackrock Spire", "titles", "good" }, "add", { "Wyrmthalak's Gate" }, nil },  -- voice-batch4-fixed19.md:587
    { "P", { "eitrigg", "dungeon", "Lower Blackrock Spire", "titles", "progress" }, "add", { "Below the Gates" }, nil },  -- voice-batch4-fixed19.md:588
    { "P", { "eitrigg", "dungeon", "Lower Blackrock Spire", "titles", "none" }, "add", { "Word from Below" }, nil },  -- voice-batch4-fixed19.md:589
    { "P", { "eitrigg", "dungeon", "Upper Blackrock Spire", "open" }, "add", { "I know the upper halls by the heat that comes through the stones. [COUNT] went into [D] this time." }, nil },  -- voice-batch4-fixed19.md:597
    { "P", { "eitrigg", "dungeon", "Upper Blackrock Spire", "open" }, "add", { "I remember the heat in the upper halls. Put the warband first when you tell me of [D]." }, nil },  -- voice-batch4-fixed19.md:598
    { "P", { "eitrigg", "dungeon", "Upper Blackrock Spire", "open" }, "add", { "I've heard the name Blackhand from much closer than this. Tell me what happened in [D]." }, nil },  -- voice-batch4-fixed19.md:599
    { "P", { "eitrigg", "dungeon", "Upper Blackrock Spire", "verdict", "good" }, "add", { "Rend Blackhand fell. The Dark Horde lost its warchief." }, nil },  -- voice-batch4-fixed19.md:600
    { "P", { "eitrigg", "dungeon", "Upper Blackrock Spire", "verdict", "progress" }, "add", { "Others fell in the Spire. Rend Blackhand did not." }, nil },  -- voice-batch4-fixed19.md:601
    { "P", { "eitrigg", "dungeon", "Upper Blackrock Spire", "verdict", "none" }, "add", { "No foe fell in the upper Spire. We will hear the warband out." }, nil },  -- voice-batch4-fixed19.md:602
    { "P", { "eitrigg", "dungeon", "Upper Blackrock Spire", "bosses", "Emberseer" }, "add", { "Pyroguard Emberseer fell, and the hall cooled for the first time in years" }, nil },  -- voice-batch4-fixed19.md:603
    { "P", { "eitrigg", "dungeon", "Upper Blackrock Spire", "bosses", "Solakar" }, "add", { "Solakar Flamewreath fell; the rookery went quiet" }, nil },  -- voice-batch4-fixed19.md:604
    { "P", { "eitrigg", "dungeon", "Upper Blackrock Spire", "bosses", "Jed" }, "add", { "Jed Runewatcher fell" }, nil },  -- voice-batch4-fixed19.md:605
    { "P", { "eitrigg", "dungeon", "Upper Blackrock Spire", "bosses", "Goraluk" }, "add", { "Goraluk Anvilcrack fell at his forge" }, nil },  -- voice-batch4-fixed19.md:606
    { "P", { "eitrigg", "dungeon", "Upper Blackrock Spire", "bosses", "Rend" }, "add", { "Rend Blackhand fell; the clan I left has one less liar at its head" }, nil },  -- voice-batch4-fixed19.md:607
    { "P", { "eitrigg", "dungeon", "Upper Blackrock Spire", "bosses", "Gyth" }, "add", { "Gyth fell in the arena, and Rend had to come down on his own feet" }, nil },  -- voice-batch4-fixed19.md:608
    { "P", { "eitrigg", "dungeon", "Upper Blackrock Spire", "bosses", "Beast" }, "add", { "the Beast fell; I never learned what the Blackrock fed it" }, nil },  -- voice-batch4-fixed19.md:609
    { "P", { "eitrigg", "dungeon", "Upper Blackrock Spire", "bosses", "Drakkisath" }, "add", { "General Drakkisath fell in his own hall" }, nil },  -- voice-batch4-fixed19.md:610
    { "P", { "eitrigg", "dungeon", "Upper Blackrock Spire", "titles", "good" }, "add", { "The Warchief's Errand" }, nil },  -- voice-batch4-fixed19.md:611
    { "P", { "eitrigg", "dungeon", "Upper Blackrock Spire", "titles", "good" }, "add", { "Rend's End" }, nil },  -- voice-batch4-fixed19.md:612
    { "P", { "eitrigg", "dungeon", "Upper Blackrock Spire", "titles", "progress" }, "add", { "Above the Arena" }, nil },  -- voice-batch4-fixed19.md:613
    { "P", { "eitrigg", "dungeon", "Upper Blackrock Spire", "titles", "none" }, "add", { "The Spire Stands" }, nil },  -- voice-batch4-fixed19.md:614
    { "L", { "eitrigg", "idea", "conduct" }, "add", { "I have seen fine axe work. I still watch the hand beside mine." }, nil },  -- voice-batch4-fixed19.md:624
    { "L", { "eitrigg", "idea", "resolve" }, "add", { "Cold ground under your back. Then someone offers you a hand. I know that moment." }, nil },  -- voice-batch4-fixed19.md:625
    { "L", { "eitrigg", "idea", "endurance" }, "add", { "I have lain in the dirt. Give me what the warband did after its falls." }, nil },  -- voice-batch4-fixed19.md:626
    { "L", { "eitrigg", "idea", "efficiency" }, "add", { "Water. Bandages. Keep enough of each for the march out." }, nil },  -- voice-batch4-fixed19.md:627
    { "L", { "eitrigg", "idea", "discovery" }, "add", { "New boots beside yours. Listen for their step." }, nil },  -- voice-batch4-fixed19.md:628
    { "L", { "eitrigg", "payoff", "resolve" }, "add", { "Beaten [BTIMES], and they returned. I know what it takes to stand up for that." }, nil },  -- voice-batch4-fixed19.md:629
    { "L", { "eitrigg", "payoff", "unfinished" }, "add", { "Work left. Tell the next band what was done." }, nil },  -- voice-batch4-fixed19.md:630
    { "L", { "eitrigg", "payoff", "endurance" }, "add", { "They had falls and still had work in them. I know how that feels in the legs." }, nil },  -- voice-batch4-fixed19.md:631
    { "L", { "eitrigg", "payoff", "discovery" }, "add", { "A first road together. I would give them another." }, nil },  -- voice-batch4-fixed19.md:632
    { "L", { "eitrigg", "payoff", "preparation" }, "add", { "Someone saw to the supplies. I notice that sort of soldier." }, nil },  -- voice-batch4-fixed19.md:633
    { "L", { "eitrigg", "interp", "clean" }, "add", { "Nobody fell in the fighting. Let the warband hear it." }, nil },  -- voice-batch4-fixed19.md:634
    { "L", { "eitrigg", "interp", "escalation" }, "add", { "There was harder fighting to come. I know that ache in the shoulders." }, nil },  -- voice-batch4-fixed19.md:635
    { "L", { "eitrigg", "interp", "preparation" }, "add", { "The pack was ready. I have seen what an empty pack weighs." }, nil },  -- voice-batch4-fixed19.md:636
    { "L", { "eitrigg", "interp", "ironyHealer" }, "add", { "The medic fell. In my years, the medic usually does." }, nil },  -- voice-batch4-fixed19.md:637
    { "L", { "eitrigg", "turn", "comeback" }, "add", { "Beaten [BTIMES] by [BOSS], they went back. [BOSS] fell." }, nil },  -- voice-batch4-fixed19.md:638
    { "L", { "eitrigg", "turn", "leaving" }, "add", { "[P] left before the end. Tell me about those still there." }, nil },  -- voice-batch4-fixed19.md:639
    { "L", { "eitrigg", "cons", "comeback" }, "add", { "They got up and finished it. I'll fill the first bowl myself." }, nil },  -- voice-batch4-fixed19.md:640
    { "L", { "eitrigg", "quiet", "familiarity" }, "add", { "I know that old march. You still have to lift your feet." }, nil },  -- voice-batch4-fixed19.md:641
    { "L", { "eitrigg", "quiet", "companionship" }, "add", { "I've sat by coals with old comrades. We knew where to leave room." }, nil },  -- voice-batch4-fixed19.md:642
    { "L", { "eitrigg", "gift" }, "add", { "[P] showed skill in [SKILL]. Give that work its due." }, nil },  -- voice-batch4-fixed19.md:643
    { "L", { "eitrigg", "rem", "comeback" }, "add", { "[BOSS] put them on the ground [BTIMES]. The last time, [BOSS] stayed there." }, nil },  -- voice-batch4-fixed19.md:644
    { "L", { "eitrigg", "rel", "complement", "tankHealer" }, "add", { "[T] took the front. [H] tended the hurt." }, nil },  -- voice-batch4-fixed19.md:645
    { "L", { "eitrigg", "rel", "complement", "tankHealerLend" }, "add", { "[T] took the front. [H] tended the hurt, and [W] lent strength to [U]." }, nil },  -- voice-batch4-fixed19.md:646
    { "L", { "eitrigg", "sat", "comeback" }, "add", { "Beaten by [BOSS]. They went back." }, nil },  -- voice-batch4-fixed19.md:647
    { "S", { "veteran", "turn", "departure" }, "set", { "Then [P] left. Keep with the warband." }, nil },  -- voice-batch4-fixed19.md:655
    { "S", { "veteran", "cons", "departureCause" }, "set", { "The warband says the departure of [P] left the work unfinished. That is their word." }, nil },  -- voice-batch4-fixed19.md:656
    { "S", { "veteran", "payoff", "unfinished" }, "swap", { "The rest is for another day. Tell me what they managed." }, { "Ground held" } },  -- voice-batch4-fixed19.md:657
    { "S", { "veteran", "cons", "unfinished" }, "swap", { "The work stopped short. Say what the warband got done." }, { "Ground held" } },  -- voice-batch4-fixed19.md:658
    { "S", { "veteran", "remained" }, "swap", { "Count the boots that were there at the end." }, { "A weakened unit may still hold" } },  -- voice-batch4-fixed19.md:659
    { "S", { "veteran", "interp", "ironyHealer" }, "swap", { "The medic fell. Give that one a place in the telling." }, { "Even a good medic can fall" } },  -- voice-batch4-fixed19.md:660
    { "P", { "mekkatorque", "open" }, "add", { "Clear a little room on the bench. We've got news from [D]." }, nil },  -- voice-batch4-fixed19.md:704
    { "P", { "mekkatorque", "open" }, "add", { "I was halfway down a screw thread. It can wait. Tell me about [D]." }, nil },  -- voice-batch4-fixed19.md:705
    { "P", { "mekkatorque", "open" }, "add", { "My fingers smell of gear oil. You might as well get used to it while you tell me about [D]." }, nil },  -- voice-batch4-fixed19.md:706
    { "P", { "mekkatorque", "verdict", "good" }, "add", { "Objective reached. I'd call that fit for the shop floor." }, nil },  -- voice-batch4-fixed19.md:707
    { "P", { "mekkatorque", "verdict", "some" }, "add", { "Some fights won. Half a machine still tells you how the other half should go." }, nil },  -- voice-batch4-fixed19.md:708
    { "P", { "mekkatorque", "verdict", "none" }, "add", { "No foes fell. I've had prototypes do the same. Tell me the rest." }, nil },  -- voice-batch4-fixed19.md:709
    { "P", { "mekkatorque", "deaths", "none" }, "add", { "No deaths. Good. I'd been gripping this wrench so hard I dented it." }, nil },  -- voice-batch4-fixed19.md:710
    { "P", { "mekkatorque", "deaths", "some" }, "add", { "[DEATHS]. Turn the lamp down a little, would you?" }, nil },  -- voice-batch4-fixed19.md:711
    { "P", { "mekkatorque", "deaths", "some" }, "add", { "People went down in the fighting. Hand me that rag; my hands want something to do." }, nil },  -- voice-batch4-fixed19.md:712
    { "P", { "mekkatorque", "wipes" }, "add", { "The whole company went down [TIMES]. I've heard a shop fall silent like that." }, nil },  -- voice-batch4-fixed19.md:713
    { "P", { "mekkatorque", "sign" }, "add", { "Leave the stool where it is. Someone else may need it." }, nil },  -- voice-batch4-fixed19.md:714
    { "P", { "mekkatorque", "sign" }, "add", { "If you pass Tinker Town tomorrow, come see what I'm making." }, nil },  -- voice-batch4-fixed19.md:715
    { "P", { "mekkatorque", "sign" }, "add", { "I think I've forgotten to eat again. Go on. I'll manage a sandwich." }, nil },  -- voice-batch4-fixed19.md:716
    { "P", { "mekkatorque", "titles", "good" }, "add", { "Fit for the Shop Floor" }, nil },  -- voice-batch4-fixed19.md:717
    { "P", { "mekkatorque", "titles", "some" }, "add", { "Half Assembled" }, nil },  -- voice-batch4-fixed19.md:718
    { "P", { "mekkatorque", "titles", "none" }, "add", { "The Gauge at Rest" }, nil },  -- voice-batch4-fixed19.md:719
    { "P", { "mekkatorque", "dungeon", "Gnomeregan", "open" }, "add", { "I still remember when the hum under Gnomeregan meant the lights were coming on. Tell me what you heard of [D]." }, nil },  -- voice-batch4-fixed19.md:727
    { "P", { "mekkatorque", "dungeon", "Gnomeregan", "open" }, "add", { "I sometimes catch myself looking for the keys to the city in my tool drawer. Go on. What happened in [D]?" }, nil },  -- voice-batch4-fixed19.md:728
    { "P", { "mekkatorque", "dungeon", "Gnomeregan", "open" }, "add", { "I can smell the warm oil just thinking of [D]. I wish that were the only thing the city still smelled of." }, nil },  -- voice-batch4-fixed19.md:729
    { "P", { "mekkatorque", "dungeon", "Gnomeregan", "verdict", "good" }, "add", { "Thermaplugg fell. For a second I could almost hear the city before the alarms." }, nil },  -- voice-batch4-fixed19.md:730
    { "P", { "mekkatorque", "dungeon", "Gnomeregan", "verdict", "progress" }, "add", { "Thermaplugg didn't fall. Some other foes did. Let me mark those on the drawing." }, nil },  -- voice-batch4-fixed19.md:731
    { "P", { "mekkatorque", "dungeon", "Gnomeregan", "verdict", "none" }, "add", { "No foes fell in Gnomeregan. The old city drawing can stay where it is." }, nil },  -- voice-batch4-fixed19.md:732
    { "P", { "mekkatorque", "dungeon", "Gnomeregan", "bosses", "Grubbis" }, "add", { "Grubbis fell in the outer works; I laid those tiles myself, near enough" }, nil },  -- voice-batch4-fixed19.md:733
    { "P", { "mekkatorque", "dungeon", "Gnomeregan", "bosses", "Viscous" }, "add", { "the Viscous Fallout went down; I wish the leaks were as easy to stop" }, nil },  -- voice-batch4-fixed19.md:734
    { "P", { "mekkatorque", "dungeon", "Gnomeregan", "bosses", "Electrocutioner" }, "add", { "the Electrocutioner 6000 fell; I used to like the smell of a machine cooling" }, nil },  -- voice-batch4-fixed19.md:735
    { "P", { "mekkatorque", "dungeon", "Gnomeregan", "bosses", "Pummeler" }, "add", { "the Crowd Pummeler 9-60 fell; I signed the work order for that thing" }, nil },  -- voice-batch4-fixed19.md:736
    { "P", { "mekkatorque", "dungeon", "Gnomeregan", "bosses", "Thermaplugg" }, "add", { "Mekgineer Thermaplugg fell in the city he betrayed" }, nil },  -- voice-batch4-fixed19.md:737
    { "P", { "mekkatorque", "dungeon", "Gnomeregan", "titles", "good" }, "add", { "The Traitor's Throne" }, nil },  -- voice-batch4-fixed19.md:738
    { "P", { "mekkatorque", "dungeon", "Gnomeregan", "titles", "good" }, "add", { "When the Sirens Stop" }, nil },  -- voice-batch4-fixed19.md:739
    { "P", { "mekkatorque", "dungeon", "Gnomeregan", "titles", "progress" }, "add", { "Somewhere in the Works" }, nil },  -- voice-batch4-fixed19.md:740
    { "P", { "mekkatorque", "dungeon", "Gnomeregan", "titles", "none" }, "add", { "The Lights Stay Off" }, nil },  -- voice-batch4-fixed19.md:741
    { "L", { "mekkatorque", "idea", "loyalty" }, "add", { "When I swing a lamp over, I like to know whose hands I'll find in the light." }, nil },  -- voice-batch4-fixed19.md:749
    { "L", { "mekkatorque", "idea", "conduct" }, "add", { "I've seen a beautifully machined switch I wouldn't let a child touch. Show me who worked the controls." }, nil },  -- voice-batch4-fixed19.md:750
    { "L", { "mekkatorque", "idea", "trustLost" }, "add", { "There is a screw I used to tighten by feel. The day it stripped I nearly broke my wrist." }, nil },  -- voice-batch4-fixed19.md:751
    { "L", { "mekkatorque", "idea", "resolve" }, "add", { "After a fuse goes, I listen for the click that says somebody is willing to try the switch again." }, nil },  -- voice-batch4-fixed19.md:752
    { "L", { "mekkatorque", "idea", "remaining" }, "add", { "When the workshop empties, you can hear the last motor ticking as it cools." }, nil },  -- voice-batch4-fixed19.md:753
    { "L", { "mekkatorque", "idea", "balance" }, "add", { "Some people can take a machine apart and put a person back together. Give them room." }, nil },  -- voice-batch4-fixed19.md:754
    { "L", { "mekkatorque", "idea", "preparation" }, "add", { "I keep a fresh spring in my pocket. You can tell it from the old one by the way it bites." }, nil },  -- voice-batch4-fixed19.md:755
    { "L", { "mekkatorque", "idea", "lending" }, "add", { "A drive belt never gets its initials engraved on the flywheel. I still check who fitted it." }, nil },  -- voice-batch4-fixed19.md:756
    { "L", { "mekkatorque", "idea", "unfinished" }, "add", { "Leave the housing open. There's good work inside, even at this stage." }, nil },  -- voice-batch4-fixed19.md:757
    { "L", { "mekkatorque", "idea", "endurance" }, "add", { "Ever kept a test running while the floor shook? Your knees remember." }, nil },  -- voice-batch4-fixed19.md:758
    { "L", { "mekkatorque", "idea", "familiarity" }, "add", { "There's a stair I can go up in the dark. My toes still remember how I learned." }, nil },  -- voice-batch4-fixed19.md:759
    { "L", { "mekkatorque", "idea", "companionship" }, "add", { "People who share a bench get to know the sound of one another reaching for a tool." }, nil },  -- voice-batch4-fixed19.md:760
    { "L", { "mekkatorque", "idea", "discovery" }, "add", { "A first day together has a sound all its own. Every drawer opens a little too loudly." }, nil },  -- voice-batch4-fixed19.md:761
    { "L", { "mekkatorque", "idea", "work" }, "add", { "The work a workshop lives on usually sounds like a file going back and forth." }, nil },  -- voice-batch4-fixed19.md:762
    { "L", { "mekkatorque", "payoff", "loyalty" }, "add", { "I'm keeping the spare stools for the ones who stayed." }, nil },  -- voice-batch4-fixed19.md:763
    { "L", { "mekkatorque", "payoff", "conduct" }, "add", { "The guild's made its call. I'll pin it above the vise where I can see it." }, nil },  -- voice-batch4-fixed19.md:764
    { "L", { "mekkatorque", "payoff", "trustLost" }, "add", { "That fit used to feel snug. I'd put the calipers on it again." }, nil },  -- voice-batch4-fixed19.md:765
    { "L", { "mekkatorque", "payoff", "resolve" }, "add", { "Beaten [BTIMES], and back for another attempt. I know that itch in the fingers." }, nil },  -- voice-batch4-fixed19.md:766
    { "L", { "mekkatorque", "payoff", "remaining" }, "add", { "There are still hands at work. Put the lamp where they can use it." }, nil },  -- voice-batch4-fixed19.md:767
    { "L", { "mekkatorque", "payoff", "balance" }, "add", { "Well! I'd have to turn the duty board sideways to fit both jobs beside the same name." }, nil },  -- voice-batch4-fixed19.md:768
    { "L", { "mekkatorque", "payoff", "preparation" }, "add", { "Oh, good. Somebody packed for the day the little red needle moved." }, nil },  -- voice-batch4-fixed19.md:769
    { "L", { "mekkatorque", "payoff", "lending" }, "add", { "I'd like the lending hand on the drawing as well as the one that turned the wheel." }, nil },  -- voice-batch4-fixed19.md:770
    { "L", { "mekkatorque", "payoff", "unfinished" }, "add", { "There's more to fit. Pass me the chalk and we'll mark where the work stops." }, nil },  -- voice-batch4-fixed19.md:771
    { "L", { "mekkatorque", "payoff", "endurance" }, "add", { "I could hear the work through the rattle. That's what I was listening for." }, nil },  -- voice-batch4-fixed19.md:772
    { "L", { "mekkatorque", "payoff", "familiarity" }, "add", { "They knew that route like my thumb knows the burr on my favorite wrench." }, nil },  -- voice-batch4-fixed19.md:773
    { "L", { "mekkatorque", "payoff", "companionship" }, "add", { "I'd give that lot one long bench. They know how to share the light." }, nil },  -- voice-batch4-fixed19.md:774
    { "L", { "mekkatorque", "payoff", "discovery" }, "add", { "First run together, and already there's something to bring back to the workshop." }, nil },  -- voice-batch4-fixed19.md:775
    { "L", { "mekkatorque", "payoff", "work" }, "add", { "That has the feel of a gear going in cleanly under your thumb." }, nil },  -- voice-batch4-fixed19.md:776
    { "L", { "mekkatorque", "interp", "clean" }, "add", { "Nobody fell. When I hear that, I can finally set the screwdriver down." }, nil },  -- voice-batch4-fixed19.md:777
    { "L", { "mekkatorque", "interp", "preparation" }, "add", { "A well-packed kit makes a beautiful sound. Usually it's no sound at all." }, nil },  -- voice-batch4-fixed19.md:778
    { "L", { "mekkatorque", "interp", "ironyHealer" }, "add", { "The healer fell. Give me a moment. I keep thinking about those hands." }, nil },  -- voice-batch4-fixed19.md:779
    { "L", { "mekkatorque", "interp", "lending" }, "add", { "There! You can hear one part of the mechanism lend its force to the next." }, nil },  -- voice-batch4-fixed19.md:780
    { "L", { "mekkatorque", "failing", "Deserter" }, "add", { "The guild called [P] a Deserter. They stood closer to it than I did, so I'll leave the word with them." }, nil },  -- voice-batch4-fixed19.md:781
    { "L", { "mekkatorque", "cons", "departure" }, "add", { "[P] left before the end. Who was still there when the work stopped?" }, nil },  -- voice-batch4-fixed19.md:782
    { "L", { "mekkatorque", "cons", "departureCause" }, "add", { "The company says [P]'s departure stopped them finishing. They were the ones with their hands in the works." }, nil },  -- voice-batch4-fixed19.md:783
    { "L", { "mekkatorque", "cons", "unfinished" }, "add", { "The work stops here for now. Leave a little chalk by the sketch." }, nil },  -- voice-batch4-fixed19.md:784
    { "L", { "mekkatorque", "remained" }, "add", { "Who was still under the lamp at the end? I want to hear." }, nil },  -- voice-batch4-fixed19.md:785
    { "L", { "mekkatorque", "quiet", "familiarity" }, "add", { "I know the feel of the screw that threads straight in on the first turn." }, nil },  -- voice-batch4-fixed19.md:786
    { "L", { "mekkatorque", "quiet", "companionship" }, "add", { "Work with someone long enough and even their cough belongs in the workshop." }, nil },  -- voice-batch4-fixed19.md:787
    { "L", { "mekkatorque", "gift" }, "add", { "[P] showed a knack for [SKILL]. I'd save a drawer for tools like that." }, nil },  -- voice-batch4-fixed19.md:788
    { "L", { "mekkatorque", "rem", "comeback" }, "add", { "[BOSS] put them down [BTIMES]. Then [BOSS] fell. I'd have paid good gold to hear that click." }, nil },  -- voice-batch4-fixed19.md:789
    { "P", { "allison", "open" }, "add", { "Mind the step. The Rose is full of wet boots tonight. Where does the story of [D] begin?" }, nil },  -- voice-batch4-fixed19.md:835
    { "P", { "allison", "open" }, "add", { "I can turn the rooms over after breakfast. Right now I've time for the people who went into [D]." }, nil },  -- voice-batch4-fixed19.md:836
    { "P", { "allison", "open" }, "add", { "Here, use the dry end of the towel. You were saying something about [D]?" }, nil },  -- voice-batch4-fixed19.md:837
    { "P", { "allison", "verdict", "good" }, "add", { "They finished it. I'll cover the bread till the rest of that story's told." }, nil },  -- voice-batch4-fixed19.md:838
    { "P", { "allison", "verdict", "some" }, "add", { "Some of their foes fell. Tell me which while I clear a space here." }, nil },  -- voice-batch4-fixed19.md:839
    { "P", { "allison", "verdict", "none" }, "add", { "Nothing fell. There's time enough to tell me what did happen." }, nil },  -- voice-batch4-fixed19.md:840
    { "P", { "allison", "deaths", "none" }, "add", { "No deaths. That's the news I'd want first if I were keeping a bed for someone." }, nil },  -- voice-batch4-fixed19.md:841
    { "P", { "allison", "deaths", "some" }, "add", { "There were deaths. Sit where I can reach you with the pot." }, nil },  -- voice-batch4-fixed19.md:842
    { "P", { "allison", "wipes" }, "add", { "The whole party went down [TIMES]. I can set the tray down for this part." }, nil },  -- voice-batch4-fixed19.md:843
    { "P", { "allison", "sign" }, "add", { "If you stay, I'll have your shutters closed before the street gets noisy." }, nil },  -- voice-batch4-fixed19.md:844
    { "P", { "allison", "sign" }, "add", { "Mind the latch on the way out. It catches when the wood swells." }, nil },  -- voice-batch4-fixed19.md:845
    { "P", { "allison", "sign" }, "add", { "Your cup can wait here till morning. I'll know whose it is." }, nil },  -- voice-batch4-fixed19.md:846
    { "P", { "allison", "titles", "good" }, "add", { "The Good Table" }, nil },  -- voice-batch4-fixed19.md:850
    { "P", { "allison", "titles", "some" }, "add", { "A Place Kept" }, nil },  -- voice-batch4-fixed19.md:851
    { "P", { "allison", "titles", "none" }, "add", { "The Dry Chair" }, nil },  -- voice-batch4-fixed19.md:852
    { "L", { "allison", "idea", "loyalty" }, "add", { "I know which regulars will wait with a cold cup so a friend needn't walk home alone." }, nil },  -- voice-batch4-fixed19.md:858
    { "L", { "allison", "idea", "conduct" }, "add", { "A guest can mind every rule of swordplay and still make the room wish he'd take his supper upstairs." }, nil },  -- voice-batch4-fixed19.md:859
    { "L", { "allison", "idea", "trustLost" }, "add", { "When a regular stops leaving her parcel with me, I notice." }, nil },  -- voice-batch4-fixed19.md:860
    { "L", { "allison", "idea", "resolve" }, "add", { "There's a customer who always asks for another slice after burning his tongue on the first." }, nil },  -- voice-batch4-fixed19.md:861
    { "L", { "allison", "idea", "remaining" }, "add", { "A dwindling table gives you time to hear the people still at it." }, nil },  -- voice-batch4-fixed19.md:862
    { "L", { "allison", "idea", "balance" }, "add", { "Our cook can bone a fish and bandage a burn in the same minute. I've watched her do both." }, nil },  -- voice-batch4-fixed19.md:863
    { "L", { "allison", "idea", "preparation" }, "add", { "The laundress wraps a spare shift in waxed cloth. I take her advice whenever it rains." }, nil },  -- voice-batch4-fixed19.md:864
    { "L", { "allison", "idea", "lending" }, "add", { "Everyone praises the fire. Nobody thanks the boy who carried the coal up. I do." }, nil },  -- voice-batch4-fixed19.md:865
    { "L", { "allison", "idea", "unfinished" }, "add", { "When a customer leaves a book halfway through, I keep the page turned down." }, nil },  -- voice-batch4-fixed19.md:866
    { "L", { "allison", "idea", "endurance" }, "add", { "At the end of a long shift I can feel every floorboard through my shoes. This sounds like one of those days." }, nil },  -- voice-batch4-fixed19.md:867
    { "L", { "allison", "idea", "familiarity" }, "add", { "Mrs. Tanner can find the loose tread upstairs with her eyes closed. She still catches her toe on it." }, nil },  -- voice-batch4-fixed19.md:868
    { "L", { "allison", "idea", "companionship" }, "add", { "Old friends know whose story to bring up when a room goes quiet." }, nil },  -- voice-batch4-fixed19.md:869
    { "L", { "allison", "idea", "discovery" }, "add", { "Two strangers once reached for the same loaf at breakfast. They've shared a table every Sunday since." }, nil },  -- voice-batch4-fixed19.md:870
    { "L", { "allison", "idea", "work" }, "add", { "The Rose smells of beeswax at this hour. I polish after the rush, while there's time to see what the day left." }, nil },  -- voice-batch4-fixed19.md:871
    { "L", { "allison", "payoff", "loyalty" }, "add", { "The kitchen stays open a little longer for anyone who didn't walk off." }, nil },  -- voice-batch4-fixed19.md:872
    { "L", { "allison", "payoff", "conduct" }, "add", { "The guild has had its say. I'd leave the name off the chalkboard by the door." }, nil },  -- voice-batch4-fixed19.md:873
    { "L", { "allison", "payoff", "trustLost" }, "add", { "It takes time before I'd leave the spare key out again." }, nil },  -- voice-batch4-fixed19.md:874
    { "L", { "allison", "payoff", "resolve" }, "add", { "Oh, they went back? Come round the counter. I want to hear this part properly." }, nil },  -- voice-batch4-fixed19.md:875
    { "L", { "allison", "payoff", "remaining" }, "add", { "Fresh cups for whoever was still at the table. I won't need to count." }, nil },  -- voice-batch4-fixed19.md:876
    { "L", { "allison", "payoff", "balance" }, "add", { "I hope someone else does the pouring for that pair of hands tonight." }, nil },  -- voice-batch4-fixed19.md:877
    { "L", { "allison", "payoff", "preparation" }, "add", { "I'd lend that one my good sewing scissors. They'd come back oiled." }, nil },  -- voice-batch4-fixed19.md:878
    { "L", { "allison", "payoff", "lending" }, "add", { "I'll put a cushion behind the one who helped. That settle's got a knot right where your back goes." }, nil },  -- voice-batch4-fixed19.md:879
    { "L", { "allison", "payoff", "unfinished" }, "add", { "I'll keep the place in the story. My guests can tell me more if there's ever more to tell." }, nil },  -- voice-batch4-fixed19.md:880
    { "L", { "allison", "payoff", "endurance" }, "add", { "I have a bolster stuffed with goose down. This sounds like a night to fetch it." }, nil },  -- voice-batch4-fixed19.md:881
    { "L", { "allison", "payoff", "familiarity" }, "add", { "The usual for this road, then? I can reach for it without looking." }, nil },  -- voice-batch4-fixed19.md:882
    { "L", { "allison", "payoff", "companionship" }, "add", { "I'd give old friends the corner where they can talk without raising their voices." }, nil },  -- voice-batch4-fixed19.md:883
    { "L", { "allison", "payoff", "discovery" }, "add", { "I'll listen if those voices turn up together in another tale." }, nil },  -- voice-batch4-fixed19.md:884
    { "L", { "allison", "payoff", "work" }, "add", { "That's the sort of day's work my breakfast regulars would understand." }, nil },  -- voice-batch4-fixed19.md:885
    { "L", { "allison", "interp", "clean" }, "add", { "Nobody fell. I can let go of the apron string now." }, nil },  -- voice-batch4-fixed19.md:886
    { "L", { "allison", "interp", "preparation" }, "add", { "Someone packed for trouble. You can tell who folds their own spare stockings." }, nil },  -- voice-batch4-fixed19.md:887
    { "L", { "allison", "interp", "ironyHealer" }, "add", { "Their healer fell. If I could, I'd put a warmed brick at the foot of that bed." }, nil },  -- voice-batch4-fixed19.md:888
    { "L", { "allison", "interp", "lending" }, "add", { "I heard who helped. A person can do a great deal from the far end of the table." }, nil },  -- voice-batch4-fixed19.md:889
    { "L", { "allison", "failing", "Deserter" }, "add", { "Deserter is what the guild called [P]. I wouldn't ask the whole taproom to take up the word." }, nil },  -- voice-batch4-fixed19.md:890
    { "L", { "allison", "cons", "departure" }, "add", { "[P] left before the end. Pull the stools a little closer for the rest." }, nil },  -- voice-batch4-fixed19.md:891
    { "L", { "allison", "cons", "departureCause" }, "add", { "They say [P] leaving cost them the finish. They were there; I wasn't." }, nil },  -- voice-batch4-fixed19.md:892
    { "L", { "allison", "cons", "unfinished" }, "add", { "They stopped short. The Rose has room for that sort of story too." }, nil },  -- voice-batch4-fixed19.md:893
    { "L", { "allison", "remained" }, "add", { "Tell me who was still there at the end. I'll remember their places." }, nil },  -- voice-batch4-fixed19.md:894
    { "L", { "allison", "quiet", "familiarity" }, "add", { "There are roads you know as well as the smell of your own front step in the rain." }, nil },  -- voice-batch4-fixed19.md:895
    { "L", { "allison", "quiet", "companionship" }, "add", { "Take the settle by the wall. Old friends can make a little talk last till morning." }, nil },  -- voice-batch4-fixed19.md:896
    { "L", { "allison", "gift" }, "add", { "[P] had a knack for [SKILL]. I like hearing what people can do with a knack." }, nil },  -- voice-batch4-fixed19.md:897
    { "L", { "allison", "rem", "comeback" }, "add", { "[BOSS] put them down [BTIMES]. When [BOSS] fell, I'd have liked to be the one pouring afterwards." }, nil },  -- voice-batch4-fixed19.md:898
    { "P", { "gryshka", "open" }, "add", { "Knock the red grit off your boots. Then give me [D] from the start." }, nil },  -- voice-batch4-fixed19.md:944
    { "P", { "gryshka", "open" }, "add", { "Put that grog down where it won't tip. What happened in [D]?" }, nil },  -- voice-batch4-fixed19.md:945
    { "P", { "gryshka", "open" }, "add", { "I can hear you over the dice. Tell me about [D]." }, nil },  -- voice-batch4-fixed19.md:946
    { "P", { "gryshka", "verdict", "good" }, "add", { "Done, was it? Zug zug. I'll set out the big jug." }, nil },  -- voice-batch4-fixed19.md:947
    { "P", { "gryshka", "verdict", "some" }, "add", { "They put some of them down. That part can stand on its own legs." }, nil },  -- voice-batch4-fixed19.md:948
    { "P", { "gryshka", "verdict", "none" }, "add", { "Nothing fell. Tell it anyway. I've heard sorrier tales from peons on payday." }, nil },  -- voice-batch4-fixed19.md:949
    { "P", { "gryshka", "deaths", "none" }, "add", { "Nobody went down. Good. My floor's seen enough heroes on it." }, nil },  -- voice-batch4-fixed19.md:950
    { "P", { "gryshka", "deaths", "some" }, "add", { "There were deaths. Dice down, mugs down. Let's hear it." }, nil },  -- voice-batch4-fixed19.md:951
    { "P", { "gryshka", "wipes" }, "add", { "The whole lot went down [TIMES]. Quiet in my house for that part." }, nil },  -- voice-batch4-fixed19.md:952
    { "P", { "gryshka", "sign" }, "add", { "Leave the trestle where it is. I'll drag it out myself." }, nil },  -- voice-batch4-fixed19.md:953
    { "P", { "gryshka", "sign" }, "add", { "Settle your tab before the cook comes looking. He's got the cleaver." }, nil },  -- voice-batch4-fixed19.md:954
    { "P", { "gryshka", "sign" }, "add", { "Go on, then. Kick the door low if it sticks." }, nil },  -- voice-batch4-fixed19.md:955
    { "P", { "gryshka", "titles", "good" }, "add", { "The Big Jug" }, nil },  -- voice-batch4-fixed19.md:959
    { "P", { "gryshka", "titles", "some" }, "add", { "Half the Pot" }, nil },  -- voice-batch4-fixed19.md:960
    { "P", { "gryshka", "titles", "none" }, "add", { "Nothing for the Board" }, nil },  -- voice-batch4-fixed19.md:961
    { "L", { "gryshka", "idea", "loyalty" }, "add", { "When a roof beam shifts, I find out quick who's still got a shoulder under it." }, nil },  -- voice-batch4-fixed19.md:967
    { "L", { "gryshka", "idea", "conduct" }, "add", { "A good axe arm can belong to somebody I'd charge twice for a broken bench." }, nil },  -- voice-batch4-fixed19.md:968
    { "L", { "gryshka", "idea", "trustLost" }, "add", { "A cracked mug holds ale for a bit. I watch the crack." }, nil },  -- voice-batch4-fixed19.md:969
    { "L", { "gryshka", "idea", "resolve" }, "add", { "I've put a bent spit back over the fire. You find out whether it can still carry weight." }, nil },  -- voice-batch4-fixed19.md:970
    { "L", { "gryshka", "idea", "remaining" }, "add", { "When the noise dies down I can tell who's still got boots under the trestle." }, nil },  -- voice-batch4-fixed19.md:971
    { "L", { "gryshka", "idea", "balance" }, "add", { "I like a hand that can throw a punch and wrap a split knuckle." }, nil },  -- voice-batch4-fixed19.md:972
    { "L", { "gryshka", "idea", "preparation" }, "add", { "A traveler who packs spare boot leather has my ear. Durotar eats soles." }, nil },  -- voice-batch4-fixed19.md:973
    { "L", { "gryshka", "idea", "lending" }, "add", { "At my place, the one holding the ladder gets a share of what's on the top shelf." }, nil },  -- voice-batch4-fixed19.md:974
    { "L", { "gryshka", "idea", "unfinished" }, "add", { "A split log can sit till tomorrow. Leave the wedge where it bit." }, nil },  -- voice-batch4-fixed19.md:975
    { "L", { "gryshka", "idea", "endurance" }, "add", { "After long enough on your feet, even the packed earth outside my door looks soft." }, nil },  -- voice-batch4-fixed19.md:976
    { "L", { "gryshka", "idea", "familiarity" }, "add", { "Dust from the Valley of Strength gets in every hinge. I know which door will squeal before anyone touches it." }, nil },  -- voice-batch4-fixed19.md:977
    { "L", { "gryshka", "idea", "companionship" }, "add", { "Put old friends on a crooked bench and they'll lean the right way without being asked." }, nil },  -- voice-batch4-fixed19.md:978
    { "L", { "gryshka", "idea", "discovery" }, "add", { "I've put strangers at either end of a trestle and waited to see who moved first." }, nil },  -- voice-batch4-fixed19.md:979
    { "L", { "gryshka", "idea", "work" }, "add", { "I like the scrape a busy room makes at the end of a shift. That's work you can hear." }, nil },  -- voice-batch4-fixed19.md:980
    { "L", { "gryshka", "payoff", "loyalty" }, "add", { "The ones who stayed get a mark on my best keg. That's the rule, and I just made it." }, nil },  -- voice-batch4-fixed19.md:981
    { "L", { "gryshka", "payoff", "conduct" }, "add", { "The guild's spoken. A sharp blade still pays full price for my ale." }, nil },  -- voice-batch4-fixed19.md:982
    { "L", { "gryshka", "payoff", "trustLost" }, "add", { "I'd test that bench with my boot before sitting on it again." }, nil },  -- voice-batch4-fixed19.md:983
    { "L", { "gryshka", "payoff", "resolve" }, "add", { "Stubborn lot. My favorite kind. First round's on me." }, nil },  -- voice-batch4-fixed19.md:984
    { "L", { "gryshka", "payoff", "remaining" }, "add", { "Put the heavy jug at the end of the trestle that held. They can pass it themselves." }, nil },  -- voice-batch4-fixed19.md:985
    { "L", { "gryshka", "payoff", "balance" }, "add", { "I'd hire that hand. I'd have to pay twice, and I'd still come out ahead." }, nil },  -- voice-batch4-fixed19.md:986
    { "L", { "gryshka", "payoff", "preparation" }, "add", { "Give the one who packed for trouble a peg where the wet can't reach." }, nil },  -- voice-batch4-fixed19.md:987
    { "L", { "gryshka", "payoff", "lending" }, "add", { "The help gets a share. I don't care who can lift the biggest barrel." }, nil },  -- voice-batch4-fixed19.md:988
    { "L", { "gryshka", "payoff", "unfinished" }, "add", { "That's where they called it. You can lay down a hammer with the nail still proud." }, nil },  -- voice-batch4-fixed19.md:989
    { "L", { "gryshka", "payoff", "endurance" }, "add", { "They've had a bellyful of the day. Put something with salt in it on the board." }, nil },  -- voice-batch4-fixed19.md:990
    { "L", { "gryshka", "payoff", "familiarity" }, "add", { "The old road again. I could tell that one while scraping a keg." }, nil },  -- voice-batch4-fixed19.md:991
    { "L", { "gryshka", "payoff", "companionship" }, "add", { "Old company. There's room for their elbows at my trestle." }, nil },  -- voice-batch4-fixed19.md:992
    { "L", { "gryshka", "payoff", "discovery" }, "add", { "I'd sit that lot together next time and see who buys first." }, nil },  -- voice-batch4-fixed19.md:993
    { "L", { "gryshka", "payoff", "work" }, "add", { "That's a good shift's work. I know one when I hear it." }, nil },  -- voice-batch4-fixed19.md:994
    { "L", { "gryshka", "interp", "clean" }, "add", { "Nobody fell. Hah. I'll drink with the lot of them." }, nil },  -- voice-batch4-fixed19.md:995
    { "L", { "gryshka", "interp", "preparation" }, "add", { "Somebody thought ahead. I'd trust that one to bring dry kindling." }, nil },  -- voice-batch4-fixed19.md:996
    { "L", { "gryshka", "interp", "ironyHealer" }, "add", { "The healer hit the ground. That'll take the grin off a room." }, nil },  -- voice-batch4-fixed19.md:997
    { "L", { "gryshka", "interp", "lending" }, "add", { "A little push at the right time counts. Ask me next time a barrel sticks." }, nil },  -- voice-batch4-fixed19.md:998
    { "L", { "gryshka", "failing", "Deserter" }, "add", { "The guild called [P] Deserter. That's their word. Keep your elbows down." }, nil },  -- voice-batch4-fixed19.md:999
    { "L", { "gryshka", "cons", "departure" }, "add", { "[P] left early. Shift over and give the rest of the story room." }, nil },  -- voice-batch4-fixed19.md:1000
    { "L", { "gryshka", "cons", "departureCause" }, "add", { "They say the work stopped short because [P] left. You heard who said it." }, nil },  -- voice-batch4-fixed19.md:1001
    { "L", { "gryshka", "cons", "unfinished" }, "add", { "They left work undone. I've closed the shutters on worse." }, nil },  -- voice-batch4-fixed19.md:1002
    { "L", { "gryshka", "remained" }, "add", { "Stand up for the ones who saw it out." }, nil },  -- voice-batch4-fixed19.md:1003
    { "L", { "gryshka", "quiet", "familiarity" }, "add", { "There's a rut on the road to my door you could find in the dark. Every regular knows which foot to lift." }, nil },  -- voice-batch4-fixed19.md:1004
    { "L", { "gryshka", "quiet", "companionship" }, "add", { "Save the wide bench for that lot. They'll decide who gets the wobble." }, nil },  -- voice-batch4-fixed19.md:1005
    { "L", { "gryshka", "gift" }, "add", { "[P] showed a knack for [SKILL]. I'd watch how that one's done." }, nil },  -- voice-batch4-fixed19.md:1006
    { "L", { "gryshka", "rem", "comeback" }, "add", { "[BOSS] put them down [BTIMES]. Then [BOSS] hit the ground. That's the part you can shout." }, nil },  -- voice-batch4-fixed19.md:1007
    { "P", { "benedictus", "open" }, "add", { "The choir stalls are empty now. Tell me who went into [D]." }, nil },  -- voice-batch4-fixed19.md:1053
    { "P", { "benedictus", "open" }, "add", { "Sit near the aisle where the stone has some warmth, and begin with [D]." }, nil },  -- voice-batch4-fixed19.md:1054
    { "P", { "benedictus", "open" }, "add", { "Light the second candle; the first is nearly out. Tell me what the company met in [D]." }, nil },  -- voice-batch4-fixed19.md:1055
    { "P", { "benedictus", "verdict", "good" }, "add", { "Their work is done. I will give thanks for it at the next service." }, nil },  -- voice-batch4-fixed19.md:1056
    { "P", { "benedictus", "verdict", "some" }, "add", { "Some foes fell. Let us remember what the company was able to do." }, nil },  -- voice-batch4-fixed19.md:1057
    { "P", { "benedictus", "verdict", "none" }, "add", { "No foe fell. We may still hear what was asked of them." }, nil },  -- voice-batch4-fixed19.md:1058
    { "P", { "benedictus", "deaths", "none" }, "add", { "No deaths. I will not need the long list tonight." }, nil },  -- voice-batch4-fixed19.md:1059
    { "P", { "benedictus", "deaths", "some" }, "add", { "There were deaths. Let these walls hold a little silence before we go on." }, nil },  -- voice-batch4-fixed19.md:1060
    { "P", { "benedictus", "wipes" }, "add", { "The whole company fell [TIMES]. Let me fold my hands for this part." }, nil },  -- voice-batch4-fixed19.md:1061
    { "P", { "benedictus", "sign" }, "add", { "Go in the Light. The smaller door is still open." }, nil },  -- voice-batch4-fixed19.md:1062
    { "P", { "benedictus", "sign" }, "add", { "Leave the cushion where it lies. I shall stay awhile." }, nil },  -- voice-batch4-fixed19.md:1063
    { "P", { "benedictus", "sign" }, "add", { "Mind the third step down. It has humbled two bishops." }, nil },  -- voice-batch4-fixed19.md:1064
    { "P", { "benedictus", "dungeon", "Razorfen Downs", "open" }, "add", { "The quilboar held those grounds holy before the Scourge came. Let us remember that as we speak of [D]." }, nil },  -- voice-batch4-fixed19.md:1070
    { "P", { "benedictus", "dungeon", "Razorfen Downs", "open" }, "add", { "I asked for the Coldbringer's end from this very rail. What word came from [D]?" }, nil },  -- voice-batch4-fixed19.md:1071
    { "P", { "benedictus", "dungeon", "Razorfen Downs", "open" }, "add", { "A pilgrim left a thorn from the Barrens on the altar rail. I have not moved it. Now, [D]." }, nil },  -- voice-batch4-fixed19.md:1072
    { "P", { "benedictus", "dungeon", "Razorfen Downs", "verdict", "good" }, "add", { "Amnennar the Coldbringer has fallen. I have waited a long while to hear that said." }, nil },  -- voice-batch4-fixed19.md:1073
    { "P", { "benedictus", "dungeon", "Razorfen Downs", "verdict", "progress" }, "add", { "Others fell in the Downs. The Coldbringer still waits at the bottom." }, nil },  -- voice-batch4-fixed19.md:1074
    { "P", { "benedictus", "dungeon", "Razorfen Downs", "verdict", "none" }, "add", { "No foe fell. I will keep a candle lit for the Downs." }, nil },  -- voice-batch4-fixed19.md:1075
    { "P", { "benedictus", "dungeon", "Razorfen Downs", "titles", "good" }, "add", { "The Coldbringer Falls" }, nil },  -- voice-batch4-fixed19.md:1076
    { "P", { "benedictus", "dungeon", "Razorfen Downs", "titles", "progress" }, "add", { "Among the Briars" }, nil },  -- voice-batch4-fixed19.md:1077
    { "P", { "benedictus", "dungeon", "Razorfen Downs", "titles", "none" }, "add", { "Holy Ground in Shadow" }, nil },  -- voice-batch4-fixed19.md:1078
    { "P", { "benedictus", "dungeon", "Razorfen Downs", "bosses", "Tuten" }, "add", { "Tuten'kash fell on ground the quilboar once held sacred" }, nil },  -- voice-batch4-fixed19.md:1079
    { "P", { "benedictus", "dungeon", "Razorfen Downs", "bosses", "Mordresh" }, "add", { "Mordresh Fire Eye fell, and I pray whatever he once was is at peace" }, nil },  -- voice-batch4-fixed19.md:1080
    { "P", { "benedictus", "dungeon", "Razorfen Downs", "bosses", "Glutton" }, "add", { "Glutton fell, a miserable shape for anything that once knew life" }, nil },  -- voice-batch4-fixed19.md:1081
    { "P", { "benedictus", "dungeon", "Razorfen Downs", "bosses", "Ragglesnout" }, "add", { "Ragglesnout fell beneath the thorns of the Downs" }, nil },  -- voice-batch4-fixed19.md:1082
    { "P", { "benedictus", "dungeon", "Razorfen Downs", "bosses", "Amnennar" }, "add", { "Amnennar the Coldbringer fell, and the Downs may thaw at last" }, nil },  -- voice-batch4-fixed19.md:1083
    { "L", { "benedictus", "idea", "loyalty" }, "add", { "In this cathedral I see who waits until the slowest worshipper reaches the steps." }, nil },  -- voice-batch4-fixed19.md:1089
    { "L", { "benedictus", "idea", "conduct" }, "add", { "People hear the bell across the city. Up close I can hear where the bronze has cracked." }, nil },  -- voice-batch4-fixed19.md:1090
    { "L", { "benedictus", "idea", "trustLost" }, "add", { "A man who lied to me once still comes to the rail. I listen to him a little more carefully." }, nil },  -- voice-batch4-fixed19.md:1091
    { "L", { "benedictus", "idea", "resolve" }, "add", { "I have seen a man come back to the rail after words failed him the first time." }, nil },  -- voice-batch4-fixed19.md:1092
    { "L", { "benedictus", "idea", "remaining" }, "add", { "One voice can carry in an empty nave. Let me hear who was still there." }, nil },  -- voice-batch4-fixed19.md:1093
    { "L", { "benedictus", "idea", "balance" }, "add", { "At the infirmary I have seen a sword hand learn the gentler pressure a dressing needs." }, nil },  -- voice-batch4-fixed19.md:1094
    { "L", { "benedictus", "idea", "preparation" }, "add", { "Our attendants fold clean linen before the sick arrive. I am grateful for that quiet hour." }, nil },  -- voice-batch4-fixed19.md:1095
    { "L", { "benedictus", "idea", "lending" }, "add", { "In a crowded service I try to thank the person who opened the doors before anyone came." }, nil },  -- voice-batch4-fixed19.md:1096
    { "L", { "benedictus", "idea", "unfinished" }, "add", { "The bell can break in on a reading. I keep my finger on the page." }, nil },  -- voice-batch4-fixed19.md:1097
    { "L", { "benedictus", "idea", "endurance" }, "add", { "It's a long afternoon when the stones stay cold under your knees." }, nil },  -- voice-batch4-fixed19.md:1098
    { "L", { "benedictus", "idea", "familiarity" }, "add", { "A familiar passage can sound different when you read it aloud." }, nil },  -- voice-batch4-fixed19.md:1099
    { "L", { "benedictus", "idea", "companionship" }, "add", { "People who have kept vigil together know when a silence should be left alone." }, nil },  -- voice-batch4-fixed19.md:1100
    { "L", { "benedictus", "idea", "discovery" }, "add", { "I have seen strangers begin a hymn in different keys. Sometimes they find one together." }, nil },  -- voice-batch4-fixed19.md:1101
    { "L", { "benedictus", "idea", "work" }, "add", { "Much of the cathedral's work is done while the square outside is asleep." }, nil },  -- voice-batch4-fixed19.md:1102
    { "L", { "benedictus", "payoff", "loyalty" }, "add", { "I saw who stayed. I will speak to them when the church has emptied." }, nil },  -- voice-batch4-fixed19.md:1103
    { "L", { "benedictus", "payoff", "conduct" }, "add", { "The guild has said what it saw. I will not add to it from the pulpit." }, nil },  -- voice-batch4-fixed19.md:1104
    { "L", { "benedictus", "payoff", "trustLost" }, "add", { "Trust comes back one pew at a time. I have watched it." }, nil },  -- voice-batch4-fixed19.md:1105
    { "L", { "benedictus", "payoff", "resolve" }, "add", { "They went back after defeat. I shall remember that the next time someone asks me what courage looks like." }, nil },  -- voice-batch4-fixed19.md:1106
    { "L", { "benedictus", "payoff", "remaining" }, "add", { "There is a place by the aisle for every one who saw the work through." }, nil },  -- voice-batch4-fixed19.md:1107
    { "L", { "benedictus", "payoff", "balance" }, "add", { "I would bless those hands for what they gave to the hurt as well as to the fight." }, nil },  -- voice-batch4-fixed19.md:1108
    { "L", { "benedictus", "payoff", "preparation" }, "add", { "Foresight is a kindness I see often in our infirmary." }, nil },  -- voice-batch4-fixed19.md:1109
    { "L", { "benedictus", "payoff", "lending" }, "add", { "Whoever helped from the edges, I hope someone told them so tonight." }, nil },  -- voice-batch4-fixed19.md:1110
    { "L", { "benedictus", "payoff", "unfinished" }, "add", { "We can leave the account here. An unfinished labor may still be remembered." }, nil },  -- voice-batch4-fixed19.md:1111
    { "L", { "benedictus", "payoff", "endurance" }, "add", { "I wish them rest deep enough to put the day's hard sounds out of hearing." }, nil },  -- voice-batch4-fixed19.md:1112
    { "L", { "benedictus", "payoff", "familiarity" }, "add", { "They know that road by now. I hope it was kinder to them for it." }, nil },  -- voice-batch4-fixed19.md:1113
    { "L", { "benedictus", "payoff", "companionship" }, "add", { "May those companions have more days in one another's keeping." }, nil },  -- voice-batch4-fixed19.md:1114
    { "L", { "benedictus", "payoff", "discovery" }, "add", { "I would be glad to hear those names together another day." }, nil },  -- voice-batch4-fixed19.md:1115
    { "L", { "benedictus", "payoff", "work" }, "add", { "I give thanks for steady work. It asks for so little notice." }, nil },  -- voice-batch4-fixed19.md:1116
    { "L", { "benedictus", "interp", "clean" }, "add", { "No one fell. I can put down my beads awhile." }, nil },  -- voice-batch4-fixed19.md:1117
    { "L", { "benedictus", "interp", "preparation" }, "add", { "Someone made ready before the need came. That is a quiet sort of faith." }, nil },  -- voice-batch4-fixed19.md:1118
    { "L", { "benedictus", "interp", "ironyHealer" }, "add", { "Their healer fell. I will speak that part softly." }, nil },  -- voice-batch4-fixed19.md:1119
    { "L", { "benedictus", "interp", "lending" }, "add", { "The help they gave one another was part of the work, seen or not." }, nil },  -- voice-batch4-fixed19.md:1120
    { "L", { "benedictus", "failing", "Deserter" }, "add", { "Deserter is the guild's judgment of [P]. I will repeat it with care." }, nil },  -- voice-batch4-fixed19.md:1121
    { "L", { "benedictus", "cons", "departure" }, "add", { "[P] left before the end. Tell me of those who had to carry on." }, nil },  -- voice-batch4-fixed19.md:1122
    { "L", { "benedictus", "cons", "departureCause" }, "add", { "The company believes [P]'s departure left the work unfinished. I have heard their account." }, nil },  -- voice-batch4-fixed19.md:1123
    { "L", { "benedictus", "cons", "unfinished" }, "add", { "There was work still to do when they stopped. Let us remember what they did." }, nil },  -- voice-batch4-fixed19.md:1124
    { "L", { "benedictus", "remained" }, "add", { "I would hear clearly who remained at the end." }, nil },  -- voice-batch4-fixed19.md:1125
    { "L", { "benedictus", "quiet", "familiarity" }, "add", { "At dusk I know where the last of the colored light will fall. I still stop to look." }, nil },  -- voice-batch4-fixed19.md:1126
    { "L", { "benedictus", "quiet", "companionship" }, "add", { "Friends who have shared hard hours may sit together in this quiet." }, nil },  -- voice-batch4-fixed19.md:1127
    { "L", { "benedictus", "gift" }, "add", { "[P] showed a gift for [SKILL]. A gift like that is meant to be spent." }, nil },  -- voice-batch4-fixed19.md:1128
    { "L", { "benedictus", "rem", "comeback" }, "add", { "[BOSS] overcame them [BTIMES]. In the end [BOSS] fell. I have seen a congregation rise from its knees like that." }, nil },  -- voice-batch4-fixed19.md:1129
    { "P", { "faranell", "open" }, "add", { "That odor is vinegar. You may grow accustomed to it while I hear what happened in [D]." }, nil },  -- voice-batch4-fixed19.md:1175
    { "P", { "faranell", "open" }, "add", { "Set your account of [D] on the bare slate. The rest of this bench is in use." }, nil },  -- voice-batch4-fixed19.md:1176
    { "P", { "faranell", "open" }, "add", { "The stopper fits at last. I can turn my attention to [D]." }, nil },  -- voice-batch4-fixed19.md:1177
    { "P", { "faranell", "verdict", "good" }, "add", { "Complete. I can consider the findings at my leisure." }, nil },  -- voice-batch4-fixed19.md:1178
    { "P", { "faranell", "verdict", "some" }, "add", { "Some foes fell. Separate what you observed from what you hoped to find." }, nil },  -- voice-batch4-fixed19.md:1179
    { "P", { "faranell", "verdict", "none" }, "add", { "Nothing for my tables. How very disappointing." }, nil },  -- voice-batch4-fixed19.md:1180
    { "P", { "faranell", "deaths", "none" }, "add", { "No deaths. Shall I put the smelling salts away?" }, nil },  -- voice-batch4-fixed19.md:1181
    { "P", { "faranell", "deaths", "some" }, "add", { "There were deaths. Temporary ones, I gather. How wasteful." }, nil },  -- voice-batch4-fixed19.md:1182
    { "P", { "faranell", "wipes" }, "add", { "The whole company fell [TIMES]. Every detail, please. Failures teach more, and they are more fun." }, nil },  -- voice-batch4-fixed19.md:1183
    { "P", { "faranell", "sign" }, "add", { "Now leave me. I have work." }, nil },  -- voice-batch4-fixed19.md:1184
    { "P", { "faranell", "sign" }, "add", { "Keep your sleeve above the green line on the bench." }, nil },  -- voice-batch4-fixed19.md:1185
    { "P", { "faranell", "sign" }, "add", { "I would send you out the other door. Something behind it objects." }, nil },  -- voice-batch4-fixed19.md:1186
    { "P", { "faranell", "dungeon", "Ruins of Lordaeron", "open" }, "add", { "The ruins above our heads are full of fascinating specimens. [COUNT] went into [D]." }, nil },  -- voice-batch4-fixed19.md:1192
    { "P", { "faranell", "dungeon", "Ruins of Lordaeron", "open" }, "add", { "I sometimes smell the fog when the lift comes down. Tell me what was moving in it at [D]." }, nil },  -- voice-batch4-fixed19.md:1193
    { "P", { "faranell", "dungeon", "Ruins of Lordaeron", "open" }, "add", { "I have set aside a slate for [D]. If you mention stitches, describe the spacing." }, nil },  -- voice-batch4-fixed19.md:1194
    { "P", { "faranell", "dungeon", "Ruins of Lordaeron", "verdict", "good" }, "add", { "The Baron fell. I have several questions about the seams." }, nil },  -- voice-batch4-fixed19.md:1195
    { "P", { "faranell", "dungeon", "Ruins of Lordaeron", "verdict", "progress" }, "add", { "Other subjects fell. The Baron was not among the results." }, nil },  -- voice-batch4-fixed19.md:1196
    { "P", { "faranell", "dungeon", "Ruins of Lordaeron", "verdict", "none" }, "add", { "Nothing fell above the Undercity. The Baron can keep his stitching a little longer." }, nil },  -- voice-batch4-fixed19.md:1197
    { "P", { "faranell", "dungeon", "Ruins of Lordaeron", "titles", "good" }, "add", { "Fascinating Specimens" }, nil },  -- voice-batch4-fixed19.md:1198
    { "P", { "faranell", "dungeon", "Ruins of Lordaeron", "titles", "progress" }, "add", { "Another Expedition" }, nil },  -- voice-batch4-fixed19.md:1199
    { "P", { "faranell", "dungeon", "Ruins of Lordaeron", "titles", "none" }, "add", { "Empty Tables" }, nil },  -- voice-batch4-fixed19.md:1200
    { "P", { "faranell", "dungeon", "Ruins of Lordaeron", "bosses", "Witherfang" }, "add", { "Witherfang fell; I trust someone thought to bottle what it carried" }, nil },  -- voice-batch4-fixed19.md:1201
    { "P", { "faranell", "dungeon", "Ruins of Lordaeron", "bosses", "Baron" }, "add", { "the Baron fell, and came apart along the lines I'd have predicted" }, nil },  -- voice-batch4-fixed19.md:1202
    { "P", { "faranell", "dungeon", "Ruins of Lordaeron", "bosses", "Butcher" }, "add", { "the Butcher fell; his cleavers, I hope, came home wrapped" }, nil },  -- voice-batch4-fixed19.md:1203
    { "P", { "faranell", "dungeon", "Ruins of Lordaeron", "bosses", "Captain" }, "add", { "the Lordaeron Captain fell, still keeping rank long after the grave had any use for it" }, nil },  -- voice-batch4-fixed19.md:1204
    { "P", { "faranell", "dungeon", "Ruins of Lordaeron", "bosses", "Viktor" }, "add", { "Viktor the Vile fell, and I would dearly like to know what earned the adjective" }, nil },  -- voice-batch4-fixed19.md:1205
    { "P", { "faranell", "dungeon", "Ruins of Lordaeron", "bosses", "Abandoned" }, "add", { "the Abandoned fell, and the name tells me nothing about who left it there" }, nil },  -- voice-batch4-fixed19.md:1206
    { "P", { "faranell", "dungeon", "Ruins of Lordaeron", "bosses", "Bjork" }, "add", { "Bjork fell in the fog, unremarkably" }, nil },  -- voice-batch4-fixed19.md:1207
    { "P", { "faranell", "dungeon", "Ruins of Lordaeron", "bosses", "Rath'mael" }, "add", { "Rath'mael fell among the graves, an excellent place to consider the limits of necromancy" }, nil },  -- voice-batch4-fixed19.md:1208
    { "L", { "faranell", "idea", "loyalty" }, "add", { "I mark which binding holds when the stopper swells." }, nil },  -- voice-batch4-fixed19.md:1214
    { "L", { "faranell", "idea", "conduct" }, "add", { "The steady hand is valuable. I still watch what it reaches for." }, nil },  -- voice-batch4-fixed19.md:1215
    { "L", { "faranell", "idea", "trustLost" }, "add", { "A hairline crack in a flask will hold for weeks. I never fill it again." }, nil },  -- voice-batch4-fixed19.md:1216
    { "L", { "faranell", "idea", "resolve" }, "add", { "A failed preparation is worth repeating if you mean to see what happens next." }, nil },  -- voice-batch4-fixed19.md:1217
    { "L", { "faranell", "idea", "remaining" }, "add", { "When the vapor clears I take stock of what is still on the stand." }, nil },  -- voice-batch4-fixed19.md:1218
    { "L", { "faranell", "idea", "balance" }, "add", { "I have forceps fine enough to close a wound and stout enough to make one." }, nil },  -- voice-batch4-fixed19.md:1219
    { "L", { "faranell", "idea", "preparation" }, "add", { "My assistants learn to set out the antidote before they unstopper anything." }, nil },  -- voice-batch4-fixed19.md:1220
    { "L", { "faranell", "idea", "lending" }, "add", { "A reagent can do its best work after it has vanished into the mixture." }, nil },  -- voice-batch4-fixed19.md:1221
    { "L", { "faranell", "idea", "unfinished" }, "add", { "An interrupted trial goes back on the shelf with its mark intact." }, nil },  -- voice-batch4-fixed19.md:1222
    { "L", { "faranell", "idea", "endurance" }, "add", { "It is tedious to wait for sediment to settle. I recommend it." }, nil },  -- voice-batch4-fixed19.md:1223
    { "L", { "faranell", "idea", "familiarity" }, "add", { "One learns which drawer sticks. One should still look before reaching into it." }, nil },  -- voice-batch4-fixed19.md:1224
    { "L", { "faranell", "idea", "companionship" }, "add", { "Experienced assistants can share a balance without touching one another's weights." }, nil },  -- voice-batch4-fixed19.md:1225
    { "L", { "faranell", "idea", "discovery" }, "add", { "I keep unfamiliar cultures apart until I can watch them together." }, nil },  -- voice-batch4-fixed19.md:1226
    { "L", { "faranell", "idea", "work" }, "add", { "Some mornings the day's chief achievement is a clean set of pipettes." }, nil },  -- voice-batch4-fixed19.md:1227
    { "L", { "faranell", "payoff", "loyalty" }, "add", { "Whoever remained has my attention. Few things do." }, nil },  -- voice-batch4-fixed19.md:1228
    { "L", { "faranell", "payoff", "conduct" }, "add", { "The guild rendered its judgment. Conduct goes in a different column from ability." }, nil },  -- voice-batch4-fixed19.md:1229
    { "L", { "faranell", "payoff", "trustLost" }, "add", { "Trust keeps about as well as blood on a warm bench. Draw a fresh drop." }, nil },  -- voice-batch4-fixed19.md:1230
    { "L", { "faranell", "payoff", "resolve" }, "add", { "They repeated the trial after a failure. Most of my assistants would have gone to lunch." }, nil },  -- voice-batch4-fixed19.md:1231
    { "L", { "faranell", "payoff", "remaining" }, "add", { "I am concerned now with the names still in the mixture at the end." }, nil },  -- voice-batch4-fixed19.md:1232
    { "L", { "faranell", "payoff", "balance" }, "add", { "One practitioner supplied harm and relief. Put their tools side by side. I want to see where the handles are worn." }, nil },  -- voice-batch4-fixed19.md:1233
    { "L", { "faranell", "payoff", "preparation" }, "add", { "Someone understood the value of preparing a remedy before needing it." }, nil },  -- voice-batch4-fixed19.md:1234
    { "L", { "faranell", "payoff", "lending" }, "add", { "The catalyst never gets its name on the result. I put it there anyway." }, nil },  -- voice-batch4-fixed19.md:1235
    { "L", { "faranell", "payoff", "unfinished" }, "add", { "Leave that flask where it stands. The contents are still worth examining." }, nil },  -- voice-batch4-fixed19.md:1236
    { "L", { "faranell", "payoff", "endurance" }, "add", { "That was a long time under strain. Even good glass starts to sing before it breaks." }, nil },  -- voice-batch4-fixed19.md:1237
    { "L", { "faranell", "payoff", "familiarity" }, "add", { "Repeated exposure does teach a subject certain things." }, nil },  -- voice-batch4-fixed19.md:1238
    { "L", { "faranell", "payoff", "companionship" }, "add", { "A practiced pairing is easier to observe. There is less extraneous noise." }, nil },  -- voice-batch4-fixed19.md:1239
    { "L", { "faranell", "payoff", "discovery" }, "add", { "Those cultures took to each other. Grow them together again." }, nil },  -- voice-batch4-fixed19.md:1240
    { "L", { "faranell", "payoff", "work" }, "add", { "Sound work. Fetch the stoppers from the clean drawer." }, nil },  -- voice-batch4-fixed19.md:1241
    { "L", { "faranell", "interp", "clean" }, "add", { "No deaths. That simplifies the account considerably." }, nil },  -- voice-batch4-fixed19.md:1242
    { "L", { "faranell", "interp", "preparation" }, "add", { "Supplies were in hand before the need arose. An encouraging order of operations." }, nil },  -- voice-batch4-fixed19.md:1243
    { "L", { "faranell", "interp", "ironyHealer" }, "add", { "The healer fell. I always take an interest when the remedy itself needs tending." }, nil },  -- voice-batch4-fixed19.md:1244
    { "L", { "faranell", "interp", "lending" }, "add", { "Some help never shows in the result. I can still see where it went in." }, nil },  -- voice-batch4-fixed19.md:1245
    { "L", { "faranell", "failing", "Deserter" }, "add", { "The guild applied the term Deserter to [P]. I record it as their finding, not mine." }, nil },  -- voice-batch4-fixed19.md:1246
    { "L", { "faranell", "cons", "departure" }, "add", { "[P] left before the end. Go on with the names still on the slate." }, nil },  -- voice-batch4-fixed19.md:1247
    { "L", { "faranell", "cons", "departureCause" }, "add", { "They blame [P]'s departure for the unfinished work. Their diagnosis. I have not examined the patient." }, nil },  -- voice-batch4-fixed19.md:1248
    { "L", { "faranell", "cons", "unfinished" }, "add", { "The work ended before completion. I can still examine what happened up to that point." }, nil },  -- voice-batch4-fixed19.md:1249
    { "L", { "faranell", "remained" }, "add", { "Tell me who was still present at the end of the trial." }, nil },  -- voice-batch4-fixed19.md:1250
    { "L", { "faranell", "quiet", "familiarity" }, "add", { "With a familiar substance I can sometimes identify the fumes before I see the vessel." }, nil },  -- voice-batch4-fixed19.md:1251
    { "L", { "faranell", "quiet", "companionship" }, "add", { "Practiced companions. Tell me where one set of hands picked up the other's work." }, nil },  -- voice-batch4-fixed19.md:1252
    { "L", { "faranell", "gift" }, "add", { "[P] showed a facility for [SKILL]. Steady hands are rarer than steady nerves." }, nil },  -- voice-batch4-fixed19.md:1253
    { "L", { "faranell", "rem", "comeback" }, "add", { "[BOSS] put the company down [BTIMES]. When [BOSS] fell, I hope someone had chalk left to mark it." }, nil },  -- voice-batch4-fixed19.md:1254
    { "P", { "gryan", "dungeon", "The Deadmines", "focus" }, "lit", { bosses = { "VanCleef" }, mode = "all" }, nil },  -- voice-batch4-fixed19.md:1300
    { "P", { "gryan", "open" }, "add", { "Pardon the chaff. We were threshing when word came up from [D]." }, nil },  -- voice-batch4-fixed19.md:1301
    { "P", { "gryan", "open" }, "add", { "Tell me what happened in [D]. Out here every tale gets blown halfway to Moonbrook before supper." }, nil },  -- voice-batch4-fixed19.md:1302
    { "P", { "gryan", "open" }, "add", { "A ship under Westfall. I used to think the worst thing a man could hide beneath a field was stolen grain. What happened in [D]?" }, nil },  -- voice-batch4-fixed19.md:1303
    { "P", { "gryan", "dungeon", "The Deadmines", "verdict", "good" }, "add", { "VanCleef fell. This much we can tell the farms before the evening milking." }, nil },  -- voice-batch4-fixed19.md:1304
    { "P", { "gryan", "dungeon", "The Deadmines", "verdict", "progress" }, "add", { "They struck a blow in the mines. We have no word of VanCleef falling." }, nil },  -- voice-batch4-fixed19.md:1305
    { "P", { "gryan", "dungeon", "The Deadmines", "verdict", "none" }, "add", { "No boss fell. We'll have to reckon with the same names tomorrow." }, nil },  -- voice-batch4-fixed19.md:1306
    { "P", { "gryan", "deaths", "none" }, "add", { "No deaths. I can say that part at the fence without lowering my voice." }, nil },  -- voice-batch4-fixed19.md:1307
    { "P", { "gryan", "deaths", "some" }, "add", { "There were deaths. Give me the names first; the rest can wait." }, nil },  -- voice-batch4-fixed19.md:1308
    { "P", { "gryan", "wipes" }, "add", { "All of them went down [TIMES]. Out here that's the part folk ask about first." }, nil },  -- voice-batch4-fixed19.md:1309
    { "P", { "gryan", "sign" }, "add", { "Pull the gate to when you go. If it slams the hens scatter." }, nil },  -- voice-batch4-fixed19.md:1310
    { "P", { "gryan", "sign" }, "add", { "If you see a light high on the hill after dark, that'll be me." }, nil },  -- voice-batch4-fixed19.md:1311
    { "P", { "gryan", "sign" }, "add", { "I've got to see about a missing ewe. The Defias aren't all Westfall has to worry about." }, nil },  -- voice-batch4-fixed19.md:1312
    { "P", { "gryan", "dungeon", "The Deadmines", "titles", "good" }, "add", { "Word for the Farms" }, nil },  -- voice-batch4-fixed19.md:1313
    { "P", { "gryan", "dungeon", "The Deadmines", "titles", "progress" }, "add", { "The Cove Still Holds" }, nil },  -- voice-batch4-fixed19.md:1314
    { "P", { "gryan", "dungeon", "The Deadmines", "titles", "none" }, "add", { "No Word from the Ship" }, nil },  -- voice-batch4-fixed19.md:1315
    { "P", { "gryan", "dungeon", "The Deadmines", "bosses", "Rhahk" }, "add", { "Rhahk'Zor fell, the ogre the miners said ran the lower shafts" }, nil },  -- voice-batch4-fixed19.md:1316
    { "P", { "gryan", "dungeon", "The Deadmines", "bosses", "Sneed" }, "add", { "Sneed fell, and I'd heard his name spoken with more dread than some men give winter" }, nil },  -- voice-batch4-fixed19.md:1317
    { "P", { "gryan", "dungeon", "The Deadmines", "bosses", "Gilnid" }, "add", { "Gilnid fell in the mines where the Brotherhood had its iron worked" }, nil },  -- voice-batch4-fixed19.md:1318
    { "P", { "gryan", "dungeon", "The Deadmines", "bosses", "Smite" }, "add", { "Mr; Smite fell, VanCleef's right hand, and a heavy one" }, nil },  -- voice-batch4-fixed19.md:1319
    { "P", { "gryan", "dungeon", "The Deadmines", "bosses", "Greenskin" }, "add", { "Captain Greenskin fell, a goblin pirate a long way from any sea I'd sail" }, nil },  -- voice-batch4-fixed19.md:1320
    { "P", { "gryan", "dungeon", "The Deadmines", "bosses", "Cookie" }, "add", { "Cookie fell, whose name sounds a good deal milder than his company" }, nil },  -- voice-batch4-fixed19.md:1321
    { "P", { "gryan", "dungeon", "The Deadmines", "bosses", "VanCleef" }, "add", { "VanCleef fell aboard the Brotherhood's ship, below the fields I'd sworn to watch" }, nil },  -- voice-batch4-fixed19.md:1322
    { "L", { "gryan", "idea", "loyalty" }, "add", { "Some of my militia turn up straight from the field with the straw still in their cuffs." }, nil },  -- voice-batch4-fixed19.md:1330
    { "L", { "gryan", "idea", "conduct" }, "add", { "I've seen a man win the wrestling at harvest and be a damned nuisance when it was time to stack the sheaves." }, nil },  -- voice-batch4-fixed19.md:1331
    { "L", { "gryan", "idea", "trustLost" }, "add", { "Once a neighbor stops calling across the furrow, you feel how wide the field is." }, nil },  -- voice-batch4-fixed19.md:1332
    { "L", { "gryan", "idea", "resolve" }, "add", { "A plow can turn on a buried stone. You go back down the row if you want it straight." }, nil },  -- voice-batch4-fixed19.md:1333
    { "L", { "gryan", "idea", "remaining" }, "add", { "A small crew can still bring a field in. They just eat supper later." }, nil },  -- voice-batch4-fixed19.md:1334
    { "L", { "gryan", "idea", "balance" }, "add", { "Our blacksmith can mend a plowshare and set a broken arm the same afternoon. Nobody here waits for the right man." }, nil },  -- voice-batch4-fixed19.md:1335
    { "L", { "gryan", "idea", "preparation" }, "add", { "I tell the farm boys to twist a bit of wire round the scabbard hook before they ride out." }, nil },  -- voice-batch4-fixed19.md:1336
    { "L", { "gryan", "idea", "lending" }, "add", { "Somebody holds the mare still while the farrier does the work everyone remembers." }, nil },  -- voice-batch4-fixed19.md:1337
    { "L", { "gryan", "idea", "unfinished" }, "add", { "When the rain stops a harvest, the cut stalks are still worth bringing in." }, nil },  -- voice-batch4-fixed19.md:1338
    { "L", { "gryan", "idea", "endurance" }, "add", { "After a day behind a plow, a man can feel it pulling long after he's laid it by." }, nil },  -- voice-batch4-fixed19.md:1339
    { "L", { "gryan", "idea", "familiarity" }, "add", { "The low road will take an axle in spring. Ask anyone who's lived here long enough." }, nil },  -- voice-batch4-fixed19.md:1340
    { "L", { "gryan", "idea", "companionship" }, "add", { "A pair who've driven stock together can steer a whole herd with a click of the tongue." }, nil },  -- voice-batch4-fixed19.md:1341
    { "L", { "gryan", "idea", "discovery" }, "add", { "At a barn raising you find out what a stranger can lift before you learn where he's from." }, nil },  -- voice-batch4-fixed19.md:1342
    { "L", { "gryan", "idea", "work" }, "add", { "In Westfall you can hear a scythe being whetted two fields over when the wind drops." }, nil },  -- voice-batch4-fixed19.md:1343
    { "L", { "gryan", "payoff", "loyalty" }, "add", { "I'd make room for that company at my next muster." }, nil },  -- voice-batch4-fixed19.md:1344
    { "L", { "gryan", "payoff", "conduct" }, "add", { "Let the guild's word carry. I've got no quarrel that ought to be added to theirs." }, nil },  -- voice-batch4-fixed19.md:1345
    { "L", { "gryan", "payoff", "trustLost" }, "add", { "I'd let that one help bring in the livestock again. I might go along the first time." }, nil },  -- voice-batch4-fixed19.md:1346
    { "L", { "gryan", "payoff", "resolve" }, "add", { "They tried again. I'd say that before I said how the first attempt ended." }, nil },  -- voice-batch4-fixed19.md:1347
    { "L", { "gryan", "payoff", "remaining" }, "add", { "The smaller company deserves its own telling. Go on with theirs." }, nil },  -- voice-batch4-fixed19.md:1348
    { "L", { "gryan", "payoff", "balance" }, "add", { "If that were one of my militia, the miller would be asking to borrow them every other day." }, nil },  -- voice-batch4-fixed19.md:1349
    { "L", { "gryan", "payoff", "preparation" }, "add", { "I'd like the new recruits to hear this before they hitch up their kit." }, nil },  -- voice-batch4-fixed19.md:1350
    { "L", { "gryan", "payoff", "lending" }, "add", { "Name the helper aloud. Whoever held the ladder gets thanked too." }, nil },  -- voice-batch4-fixed19.md:1351
    { "L", { "gryan", "payoff", "unfinished" }, "add", { "Leave the ending open. There are plenty of jobs around here with the last bit still to do." }, nil },  -- voice-batch4-fixed19.md:1352
    { "L", { "gryan", "payoff", "endurance" }, "add", { "If I were their neighbor I'd fetch their water in the morning." }, nil },  -- voice-batch4-fixed19.md:1353
    { "L", { "gryan", "payoff", "familiarity" }, "add", { "Same road, same ruts. They knew where the wheel would drop before it did." }, nil },  -- voice-batch4-fixed19.md:1354
    { "L", { "gryan", "payoff", "companionship" }, "add", { "Those two work like a pair of oxen that have shared a yoke for years." }, nil },  -- voice-batch4-fixed19.md:1355
    { "L", { "gryan", "payoff", "discovery" }, "add", { "Put those new names on the same watch next time. See if it holds." }, nil },  -- voice-batch4-fixed19.md:1356
    { "L", { "gryan", "payoff", "work" }, "add", { "I could tell this at a harvest supper without having to make anything sound bigger." }, nil },  -- voice-batch4-fixed19.md:1357
    { "L", { "gryan", "interp", "clean" }, "add", { "Nobody died. That's enough to make an ordinary day a good one here." }, nil },  -- voice-batch4-fixed19.md:1358
    { "L", { "gryan", "interp", "preparation" }, "add", { "Someone thought ahead. I like that better than having to mend a buckle in the saddle." }, nil },  -- voice-batch4-fixed19.md:1359
    { "L", { "gryan", "interp", "ironyHealer" }, "add", { "The healer fell more than once. Give that part the same care you'd give a name on the militia roll." }, nil },  -- voice-batch4-fixed19.md:1360
    { "L", { "gryan", "interp", "lending" }, "add", { "Say who helped. The youngest hand can turn a day's work around." }, nil },  -- voice-batch4-fixed19.md:1361
    { "L", { "gryan", "failing", "Deserter" }, "add", { "The guild called [P] a Deserter. That's their word, and I'll say so if anyone asks." }, nil },  -- voice-batch4-fixed19.md:1362
    { "L", { "gryan", "cons", "departure" }, "add", { "[P] left before the work ended. What did the company do after?" }, nil },  -- voice-batch4-fixed19.md:1363
    { "L", { "gryan", "cons", "departureCause" }, "add", { "The company says [P]'s leaving cost them the finish. You have their word for it." }, nil },  -- voice-batch4-fixed19.md:1364
    { "L", { "gryan", "cons", "unfinished" }, "add", { "They stopped short. I still want what the company got done." }, nil },  -- voice-batch4-fixed19.md:1365
    { "L", { "gryan", "remained" }, "add", { "Start with the ones still there when it ended. Give each the time you'd want yourself." }, nil },  -- voice-batch4-fixed19.md:1366
    { "L", { "gryan", "quiet", "familiarity" }, "add", { "There are paths here you can find by where the oats brush your knee." }, nil },  -- voice-batch4-fixed19.md:1367
    { "L", { "gryan", "quiet", "companionship" }, "add", { "Old companions can talk through a job the way two neighbors trade news over a ditch." }, nil },  -- voice-batch4-fixed19.md:1368
    { "L", { "gryan", "gift" }, "add", { "[P] was handy with [SKILL]. We could use that at Sentinel Hill." }, nil },  -- voice-batch4-fixed19.md:1369
    { "L", { "gryan", "rem", "comeback" }, "add", { "They went down [BTIMES] to [BOSS]. Then [BOSS] fell. I'd tell that straight, even to the youngest recruit." }, nil },  -- voice-batch4-fixed19.md:1370
    { "P", { "valorfist", "dungeon", "Scholomance", "focus" }, "lit", { bosses = { "Gandling" }, mode = "all" }, nil },  -- voice-batch4-fixed19.md:1416
    { "P", { "valorfist", "open" }, "add", { "Keep your voice down past the ditch. Here by the coals you can tell me about [D]." }, nil },  -- voice-batch4-fixed19.md:1417
    { "P", { "valorfist", "open" }, "add", { "Across the lake from [D] you can forget how much stone lies below the waterline. Start where the company went in." }, nil },  -- voice-batch4-fixed19.md:1418
    { "P", { "valorfist", "open" }, "add", { "Smell that wet wool? Nothing dries at Chillwind. What word is there from [D]?" }, nil },  -- voice-batch4-fixed19.md:1419
    { "P", { "valorfist", "dungeon", "Scholomance", "verdict", "good" }, "add", { "Gandling fell. That's a name I can say aloud when the relief comes." }, nil },  -- voice-batch4-fixed19.md:1420
    { "P", { "valorfist", "dungeon", "Scholomance", "verdict", "progress" }, "add", { "They cut down foes in the school, but Gandling wasn't among them." }, nil },  -- voice-batch4-fixed19.md:1421
    { "P", { "valorfist", "dungeon", "Scholomance", "verdict", "none" }, "add", { "No boss fell. Caer Darrow will still need eyes on it." }, nil },  -- voice-batch4-fixed19.md:1422
    { "P", { "valorfist", "deaths", "none" }, "add", { "No deaths. I'll tell the sentries that before anything else." }, nil },  -- voice-batch4-fixed19.md:1423
    { "P", { "valorfist", "deaths", "some" }, "add", { "There were deaths. Give me a moment before we go on." }, nil },  -- voice-batch4-fixed19.md:1424
    { "P", { "valorfist", "wipes" }, "add", { "Every member of the company fell [TIMES]. Speak slowly here. I want to hear what followed." }, nil },  -- voice-batch4-fixed19.md:1425
    { "P", { "valorfist", "sign" }, "add", { "Mind the guy ropes. At this hour even the crows have gone quiet." }, nil },  -- voice-batch4-fixed19.md:1426
    { "P", { "valorfist", "sign" }, "add", { "Pass the coals on your way out. The sentry by the path can't feel his toes." }, nil },  -- voice-batch4-fixed19.md:1427
    { "P", { "valorfist", "sign" }, "add", { "Leave me where I can see the lake. The mist's coming in again." }, nil },  -- voice-batch4-fixed19.md:1428
    { "P", { "valorfist", "dungeon", "Scholomance", "titles", "good" }, "add", { "Word Across the Lake" }, nil },  -- voice-batch4-fixed19.md:1429
    { "P", { "valorfist", "dungeon", "Scholomance", "titles", "progress" }, "add", { "The Darkmaster Below" }, nil },  -- voice-batch4-fixed19.md:1430
    { "P", { "valorfist", "dungeon", "Scholomance", "titles", "none" }, "add", { "The Same Watch" }, nil },  -- voice-batch4-fixed19.md:1431
    { "P", { "valorfist", "dungeon", "Scholomance", "bosses", "Kirtonos" }, "add", { "Kirtonos fell, a name I've learned to say quietly after sundown" }, nil },  -- voice-batch4-fixed19.md:1432
    { "P", { "valorfist", "dungeon", "Scholomance", "bosses", "Jandice" }, "add", { "Jandice Barov fell, in the school beneath her family's island" }, nil },  -- voice-batch4-fixed19.md:1433
    { "P", { "valorfist", "dungeon", "Scholomance", "bosses", "Rattlegore" }, "add", { "Rattlegore fell, a heap of bones that had stood up once too often" }, nil },  -- voice-batch4-fixed19.md:1434
    { "P", { "valorfist", "dungeon", "Scholomance", "bosses", "Marduk" }, "add", { "Marduk Blackpool fell; a death knight set to guard a classroom, of all things" }, nil },  -- voice-batch4-fixed19.md:1435
    { "P", { "valorfist", "dungeon", "Scholomance", "bosses", "Vectus" }, "add", { "Vectus fell, and there was another name from the upper halls I could strike" }, nil },  -- voice-batch4-fixed19.md:1436
    { "P", { "valorfist", "dungeon", "Scholomance", "bosses", "Ras" }, "add", { "Ras Frostwhisper fell, a foul cold even by Chillwind's measure" }, nil },  -- voice-batch4-fixed19.md:1437
    { "P", { "valorfist", "dungeon", "Scholomance", "bosses", "Malicia" }, "add", { "Instructor Malicia fell in the school that gave her that rank" }, nil },  -- voice-batch4-fixed19.md:1438
    { "P", { "valorfist", "dungeon", "Scholomance", "bosses", "Theolen" }, "add", { "Doctor Krastinov fell, and his table stands empty" }, nil },  -- voice-batch4-fixed19.md:1439
    { "P", { "valorfist", "dungeon", "Scholomance", "bosses", "Polkelt" }, "add", { "Lorekeeper Polkelt fell, and with him a shelf of things nobody should know" }, nil },  -- voice-batch4-fixed19.md:1440
    { "P", { "valorfist", "dungeon", "Scholomance", "bosses", "Ravenian" }, "add", { "the Ravenian fell, and whatever it was, I needn't learn now" }, nil },  -- voice-batch4-fixed19.md:1441
    { "P", { "valorfist", "dungeon", "Scholomance", "bosses", "Alexei" }, "add", { "Alexei Barov fell where the old family name has so little left to mean" }, nil },  -- voice-batch4-fixed19.md:1442
    { "P", { "valorfist", "dungeon", "Scholomance", "bosses", "Illucia" }, "add", { "Illucia Barov fell, and her bargain was finally called in" }, nil },  -- voice-batch4-fixed19.md:1443
    { "P", { "valorfist", "dungeon", "Scholomance", "bosses", "Gandling" }, "add", { "Gandling fell in the crypts he'd turned into a school" }, nil },  -- voice-batch4-fixed19.md:1444
    { "L", { "valorfist", "idea", "loyalty" }, "add", { "One sentry asked for the post nearest the dead three winters running. He never said why, and I never made him." }, nil },  -- voice-batch4-fixed19.md:1452
    { "L", { "valorfist", "idea", "conduct" }, "add", { "The best blade in camp once left his post to warm his hands. He walked the line till dawn for it all the same." }, nil },  -- voice-batch4-fixed19.md:1453
    { "L", { "valorfist", "idea", "trustLost" }, "add", { "Once a sentry's slept on watch, I hear his footsteps differently. I can't help it." }, nil },  -- voice-batch4-fixed19.md:1454
    { "L", { "valorfist", "idea", "resolve" }, "add", { "Knock a sentry flat and watch what he does next. That's the man I want watching the ditch." }, nil },  -- voice-batch4-fixed19.md:1455
    { "L", { "valorfist", "idea", "remaining" }, "add", { "When the fire burns low enough you can see who's still awake by the glint off their buckles." }, nil },  -- voice-batch4-fixed19.md:1456
    { "L", { "valorfist", "idea", "balance" }, "add", { "I'd have a fighter learn to keep a splint steady in the dark. Some already know." }, nil },  -- voice-batch4-fixed19.md:1457
    { "L", { "valorfist", "idea", "preparation" }, "add", { "Rain gets into a tinderbox through a seam nobody thinks to grease." }, nil },  -- voice-batch4-fixed19.md:1458
    { "L", { "valorfist", "idea", "lending" }, "add", { "Somebody at the back of camp keeps the fire fed so the front can keep its eyes open." }, nil },  -- voice-batch4-fixed19.md:1459
    { "L", { "valorfist", "idea", "unfinished" }, "add", { "At dawn I send the night watch to their blankets. The thing they were watching for can still be out there." }, nil },  -- voice-batch4-fixed19.md:1460
    { "L", { "valorfist", "idea", "endurance" }, "add", { "By the fourth hour of a cold watch you stop feeling your feet. You stand there anyway." }, nil },  -- voice-batch4-fixed19.md:1461
    { "L", { "valorfist", "idea", "familiarity" }, "add", { "An old guard still looks twice where the mist comes through the gap." }, nil },  -- voice-batch4-fixed19.md:1462
    { "L", { "valorfist", "idea", "companionship" }, "add", { "Two people who've stood through a winter night together know when to wake each other with a touch." }, nil },  -- voice-batch4-fixed19.md:1463
    { "L", { "valorfist", "idea", "discovery" }, "add", { "The first watch with a stranger always feels longer. Sometimes you hardly notice the daylight come back." }, nil },  -- voice-batch4-fixed19.md:1464
    { "L", { "valorfist", "idea", "work" }, "add", { "Some nights the only news at dawn is that nobody slept at their post. I've served enough of them to value that." }, nil },  -- voice-batch4-fixed19.md:1465
    { "L", { "valorfist", "payoff", "loyalty" }, "add", { "I'd trust them together where the road bends out of sight." }, nil },  -- voice-batch4-fixed19.md:1466
    { "L", { "valorfist", "payoff", "conduct" }, "add", { "The guild spoke to their conduct. I know better than to hand down a second judgment from here." }, nil },  -- voice-batch4-fixed19.md:1467
    { "L", { "valorfist", "payoff", "trustLost" }, "add", { "I'd give them a post again. For now I'd make it the one nearest mine." }, nil },  -- voice-batch4-fixed19.md:1468
    { "L", { "valorfist", "payoff", "resolve" }, "add", { "They went back in. I know what it costs to go toward a place where you've just fallen." }, nil },  -- voice-batch4-fixed19.md:1469
    { "L", { "valorfist", "payoff", "remaining" }, "add", { "Whoever held to the end gets the first word." }, nil },  -- voice-batch4-fixed19.md:1470
    { "L", { "valorfist", "payoff", "balance" }, "add", { "It helps to know a person can take a second duty without being told twice." }, nil },  -- voice-batch4-fixed19.md:1471
    { "L", { "valorfist", "payoff", "preparation" }, "add", { "Whoever thought ahead spared the company a scramble. Remember who that was." }, nil },  -- voice-batch4-fixed19.md:1472
    { "L", { "valorfist", "payoff", "lending" }, "add", { "The one who helped ought to be told how much it mattered." }, nil },  -- voice-batch4-fixed19.md:1473
    { "L", { "valorfist", "payoff", "unfinished" }, "add", { "I'll remember where it stopped. If there's more word, send it before the mist closes in." }, nil },  -- voice-batch4-fixed19.md:1474
    { "L", { "valorfist", "payoff", "endurance" }, "add", { "I'd put their bedrolls where the dawn won't reach them." }, nil },  -- voice-batch4-fixed19.md:1475
    { "L", { "valorfist", "payoff", "familiarity" }, "add", { "Coming back to the same ground can leave you more tired than coming to it fresh." }, nil },  -- voice-batch4-fixed19.md:1476
    { "L", { "valorfist", "payoff", "companionship" }, "add", { "Old companions have a way of sharing out the dark. One looks out while the other rests his eyes." }, nil },  -- voice-batch4-fixed19.md:1477
    { "L", { "valorfist", "payoff", "discovery" }, "add", { "Keep those names together for now. I'll remember the pair." }, nil },  -- voice-batch4-fixed19.md:1478
    { "L", { "valorfist", "payoff", "work" }, "add", { "That's work I'd trust in a fog so thick you can't see your own boots." }, nil },  -- voice-batch4-fixed19.md:1479
    { "L", { "valorfist", "interp", "clean" }, "add", { "No deaths. Pass that word all the way down the line." }, nil },  -- voice-batch4-fixed19.md:1480
    { "L", { "valorfist", "interp", "preparation" }, "add", { "Somebody prepared for a bad hour. A bare hillside will teach that quickly." }, nil },  -- voice-batch4-fixed19.md:1481
    { "L", { "valorfist", "interp", "ironyHealer" }, "add", { "The healer fell more than once. In my camp that's when the stretcher-bearers stop joking." }, nil },  -- voice-batch4-fixed19.md:1482
    { "L", { "valorfist", "interp", "lending" }, "add", { "Give the helper their due. Who was there when the need came?" }, nil },  -- voice-batch4-fixed19.md:1483
    { "L", { "valorfist", "failing", "Deserter" }, "add", { "Deserter is the guild's word for [P]. I won't issue an order on the strength of my own guess." }, nil },  -- voice-batch4-fixed19.md:1484
    { "L", { "valorfist", "cons", "departure" }, "add", { "[P] went before it was over. Keep with the company from there." }, nil },  -- voice-batch4-fixed19.md:1485
    { "L", { "valorfist", "cons", "departureCause" }, "add", { "The company says it couldn't finish after [P] left. That's what they say happened." }, nil },  -- voice-batch4-fixed19.md:1486
    { "L", { "valorfist", "cons", "unfinished" }, "add", { "They stopped short. Tell me where. It's worth knowing where the account ends." }, nil },  -- voice-batch4-fixed19.md:1487
    { "L", { "valorfist", "remained" }, "add", { "Take the names of the people there at the end. We can speak of the rest separately." }, nil },  -- voice-batch4-fixed19.md:1488
    { "L", { "valorfist", "quiet", "familiarity" }, "add", { "Try the familiar path after a frost. Even ground you know can shift underfoot." }, nil },  -- voice-batch4-fixed19.md:1489
    { "L", { "valorfist", "quiet", "companionship" }, "add", { "Two veterans can pass an hour over a cold fire without either feeling obliged to talk." }, nil },  -- voice-batch4-fixed19.md:1490
    { "L", { "valorfist", "gift" }, "add", { "[P] showed skill at [SKILL]. I make a point of remembering what people can do under strain." }, nil },  -- voice-batch4-fixed19.md:1491
    { "L", { "valorfist", "rem", "comeback" }, "add", { "They fell [BTIMES] against [BOSS]. After that, they brought [BOSS] down. Hold there a moment." }, nil },  -- voice-batch4-fixed19.md:1492
    { "P", { "neeru", "open" }, "add", { "The hides over this stall go warm from below. It is pleasant in winter. Now, what word came from [D]?" }, nil },  -- voice-batch4-fixed19.md:1538
    { "P", { "neeru", "open" }, "add", { "A lowered voice will carry quite well here. Tell me of [D] at whatever volume you think wise." }, nil },  -- voice-batch4-fixed19.md:1539
    { "P", { "neeru", "open" }, "add", { "I have time for [D]. Anyone who says otherwise is welcome to wait outside." }, nil },  -- voice-batch4-fixed19.md:1540
    { "P", { "neeru", "verdict", "good" }, "add", { "Taragaman fell. You have my congratulations. You may repeat them wherever you please." }, nil },  -- voice-batch4-fixed19.md:1541
    { "P", { "neeru", "verdict", "progress" }, "add", { "Bosses fell below. Taragaman's name stays where it is for the moment." }, nil },  -- voice-batch4-fixed19.md:1542
    { "P", { "neeru", "verdict", "none" }, "add", { "No bosses fell. How obliging of the chasm to leave me a familiar set of troubles." }, nil },  -- voice-batch4-fixed19.md:1543
    { "P", { "neeru", "deaths", "none" }, "add", { "No deaths. I like a story with all its witnesses still able to interrupt." }, nil },  -- voice-batch4-fixed19.md:1544
    { "P", { "neeru", "deaths", "some" }, "add", { "There were deaths. Nobody need make them sound handsome for my sake." }, nil },  -- voice-batch4-fixed19.md:1545
    { "P", { "neeru", "wipes" }, "add", { "The entire company fell [TIMES]. I can sit through the particulars. Take as long as you need." }, nil },  -- voice-batch4-fixed19.md:1546
    { "P", { "neeru", "sign" }, "add", { "If someone asks what we spoke of, there's no reason to spoil the story for them." }, nil },  -- voice-batch4-fixed19.md:1547
    { "P", { "neeru", "sign" }, "add", { "Stay until your eyes adjust. The Cleft looks darker on the way out." }, nil },  -- voice-batch4-fixed19.md:1548
    { "P", { "neeru", "sign" }, "add", { "Leave the curtain where it is. I find the market's voices clearer that way." }, nil },  -- voice-batch4-fixed19.md:1549
    { "P", { "neeru", "titles", "good" }, "add", { "Compliments from the Cleft" }, nil },  -- voice-batch4-fixed19.md:1550
    { "P", { "neeru", "titles", "progress" }, "add", { "Particulars from Ragefire" }, nil },  -- voice-batch4-fixed19.md:1551
    { "P", { "neeru", "titles", "none" }, "add", { "The Chasm Keeps Counsel" }, nil },  -- voice-batch4-fixed19.md:1552
    { "P", { "neeru", "bosses", "Oggleflint" }, "add", { "Oggleflint fell, a name people pronounce much too loudly above the chasm" }, nil },  -- voice-batch4-fixed19.md:1553
    { "P", { "neeru", "bosses", "Taragaman" }, "add", { "Taragaman the Hungerer fell, and I am happy for you to quote me on that" }, nil },  -- voice-batch4-fixed19.md:1554
    { "P", { "neeru", "bosses", "Jergosh" }, "add", { "Jergosh the Invoker fell, such a gifted young man by all accounts" }, nil },  -- voice-batch4-fixed19.md:1555
    { "P", { "neeru", "bosses", "Bazzalan" }, "add", { "Bazzalan fell, and I shall ask only the questions I can ask out loud" }, nil },  -- voice-batch4-fixed19.md:1556
    { "L", { "neeru", "idea", "loyalty" }, "add", { "When someone keeps their place beside you, do let them know you noticed. See how they answer." }, nil },  -- voice-batch4-fixed19.md:1564
    { "L", { "neeru", "idea", "conduct" }, "add", { "Usefulness and manners seldom share a room. I have learned to ask after both." }, nil },  -- voice-batch4-fixed19.md:1565
    { "L", { "neeru", "idea", "trustLost" }, "add", { "The first time an old ally lowers their voice for me, I lean a little closer." }, nil },  -- voice-batch4-fixed19.md:1566
    { "L", { "neeru", "idea", "resolve" }, "add", { "What did they say before going back? No, on second thought, tell me what they did." }, nil },  -- voice-batch4-fixed19.md:1567
    { "L", { "neeru", "idea", "remaining" }, "add", { "A conversation changes when someone leaves. Watch who opens their mouth first." }, nil },  -- voice-batch4-fixed19.md:1568
    { "L", { "neeru", "idea", "balance" }, "add", { "I welcome a guest who can do more than one thing. It saves inviting a second." }, nil },  -- voice-batch4-fixed19.md:1569
    { "L", { "neeru", "idea", "preparation" }, "add", { "I appreciate anything laid out before it is needed. Even a well-placed excuse." }, nil },  -- voice-batch4-fixed19.md:1570
    { "L", { "neeru", "idea", "lending" }, "add", { "The hand that supplies the favor need never be the hand that receives the bow." }, nil },  -- voice-batch4-fixed19.md:1571
    { "L", { "neeru", "idea", "unfinished" }, "add", { "Leave a little room in the account. A blank is terribly hard for some people to bear." }, nil },  -- voice-batch4-fixed19.md:1572
    { "L", { "neeru", "idea", "endurance" }, "add", { "A long trial does wonders for the honesty of a person's sigh." }, nil },  -- voice-batch4-fixed19.md:1573
    { "L", { "neeru", "idea", "familiarity" }, "add", { "I like a place I know well enough to tell when the echoes change." }, nil },  -- voice-batch4-fixed19.md:1574
    { "L", { "neeru", "idea", "companionship" }, "add", { "Old associates can leave so much unsaid. In the Cleft that passes for excellent manners." }, nil },  -- voice-batch4-fixed19.md:1575
    { "L", { "neeru", "idea", "discovery" }, "add", { "I introduce strangers where the street can see us. Anyone who steps into the shade has my attention." }, nil },  -- voice-batch4-fixed19.md:1576
    { "L", { "neeru", "idea", "work" }, "add", { "An ordinary day's work? Good. The extraordinary ones bring visitors to the stall." }, nil },  -- voice-batch4-fixed19.md:1577
    { "L", { "neeru", "payoff", "loyalty" }, "add", { "They stayed. Do mention the company when you tell it. One name alone would give the wrong impression." }, nil },  -- voice-batch4-fixed19.md:1578
    { "L", { "neeru", "payoff", "conduct" }, "add", { "The guild has spoken. I shall be courteous enough to leave its words in its mouth." }, nil },  -- voice-batch4-fixed19.md:1579
    { "L", { "neeru", "payoff", "trustLost" }, "add", { "I'd keep the acquaintance. I might change what I told them." }, nil },  -- voice-batch4-fixed19.md:1580
    { "L", { "neeru", "payoff", "resolve" }, "add", { "They came back to the attempt. Some company I know would have remembered a pressing appointment." }, nil },  -- voice-batch4-fixed19.md:1581
    { "L", { "neeru", "payoff", "remaining" }, "add", { "Those still there had a story of their own. I'd like it next." }, nil },  -- voice-batch4-fixed19.md:1582
    { "L", { "neeru", "payoff", "balance" }, "add", { "I could find a use for either talent. It would grieve me to have to choose." }, nil },  -- voice-batch4-fixed19.md:1583
    { "L", { "neeru", "payoff", "preparation" }, "add", { "Someone came ready. There is very little ceremony to it, is there?" }, nil },  -- voice-batch4-fixed19.md:1584
    { "L", { "neeru", "payoff", "lending" }, "add", { "How quietly a person can change the shape of another's success." }, nil },  -- voice-batch4-fixed19.md:1585
    { "L", { "neeru", "payoff", "unfinished" }, "add", { "Leave me the unfinished part. Conclusions travel fast enough without me." }, nil },  -- voice-batch4-fixed19.md:1586
    { "L", { "neeru", "payoff", "endurance" }, "add", { "Quite an ordeal. The short version will probably make it sound agreeable." }, nil },  -- voice-batch4-fixed19.md:1587
    { "L", { "neeru", "payoff", "familiarity" }, "add", { "A familiar place keeps its own account of visits. I like to know what changes." }, nil },  -- voice-batch4-fixed19.md:1588
    { "L", { "neeru", "payoff", "companionship" }, "add", { "There is an ease to people who know each other. You can tell before a name is spoken." }, nil },  -- voice-batch4-fixed19.md:1589
    { "L", { "neeru", "payoff", "discovery" }, "add", { "I'll remember how those names sounded side by side. There may be occasion to seat them so again." }, nil },  -- voice-batch4-fixed19.md:1590
    { "L", { "neeru", "payoff", "work" }, "add", { "It went about its business. I find I can listen to such an account without smiling." }, nil },  -- voice-batch4-fixed19.md:1591
    { "L", { "neeru", "interp", "clean" }, "add", { "No deaths. How restful for the storyteller." }, nil },  -- voice-batch4-fixed19.md:1592
    { "L", { "neeru", "interp", "preparation" }, "add", { "Someone brought what they needed. I do enjoy being spared the recital of what they ought to have brought." }, nil },  -- voice-batch4-fixed19.md:1593
    { "L", { "neeru", "interp", "ironyHealer" }, "add", { "Their healer fell more than once. I doubt that portion will improve with embellishment." }, nil },  -- voice-batch4-fixed19.md:1594
    { "L", { "neeru", "interp", "lending" }, "add", { "I heard the help enter the tale. It made considerably less noise than the praise." }, nil },  -- voice-batch4-fixed19.md:1595
    { "L", { "neeru", "failing", "Deserter" }, "add", { "The guild used the word Deserter for [P]. Ask the guild if you want it embroidered." }, nil },  -- voice-batch4-fixed19.md:1596
    { "L", { "neeru", "cons", "departure" }, "add", { "[P] left early. Please go on from there." }, nil },  -- voice-batch4-fixed19.md:1597
    { "L", { "neeru", "cons", "departureCause" }, "add", { "They say [P]'s departure cost them the ending. I can repeat their words without borrowing their certainty." }, nil },  -- voice-batch4-fixed19.md:1598
    { "L", { "neeru", "cons", "unfinished" }, "add", { "The work ended there. Take care how you decorate the blank after it." }, nil },  -- voice-batch4-fixed19.md:1599
    { "L", { "neeru", "remained" }, "add", { "Give me the names still in the tale at the end. I can keep those straight." }, nil },  -- voice-batch4-fixed19.md:1600
    { "L", { "neeru", "quiet", "familiarity" }, "add", { "A passage you know well can still carry a sound you weren't waiting for." }, nil },  -- voice-batch4-fixed19.md:1601
    { "L", { "neeru", "quiet", "companionship" }, "add", { "Old companions need very few introductions. A blessing in a crowded Cleft." }, nil },  -- voice-batch4-fixed19.md:1602
    { "L", { "neeru", "gift" }, "add", { "[P] had a way with [SKILL]. Useful to know, wouldn't you say?" }, nil },  -- voice-batch4-fixed19.md:1603
    { "L", { "neeru", "rem", "comeback" }, "add", { "[BOSS] put them down [BTIMES] first. It makes the part where [BOSS] fell sound much better." }, nil },  -- voice-batch4-fixed19.md:1604
    { "P", { "nogg", "open" }, "add", { "Set that greasy sack down anywhere. If it's from [D], I want to hear the story before I put my hand in it." }, nil },  -- voice-batch4-fixed19.md:1650
    { "P", { "nogg", "open" }, "add", { "Time is money, friend, and the meter's running. So, [D]. How'd they do?" }, nil },  -- voice-batch4-fixed19.md:1651
    { "P", { "nogg", "open" }, "add", { "Point to [D] on my sketch. The charcoal comes off, so use the end of a tool." }, nil },  -- voice-batch4-fixed19.md:1652
    { "P", { "nogg", "verdict", "good" }, "add", { "Thermaplugg fell. Now, what'd they haul out, and what's it fetch?" }, nil },  -- voice-batch4-fixed19.md:1653
    { "P", { "nogg", "verdict", "progress" }, "add", { "They got some work done below. I'd still leave Thermaplugg on the list." }, nil },  -- voice-batch4-fixed19.md:1654
    { "P", { "nogg", "verdict", "none" }, "add", { "No bosses down. No salvage, no profit. Leave the pry bar where it is." }, nil },  -- voice-batch4-fixed19.md:1655
    { "P", { "nogg", "deaths", "none" }, "add", { "Nobody died. Good. Spirit healers are the one shop in town I can't undercut." }, nil },  -- voice-batch4-fixed19.md:1656
    { "P", { "nogg", "deaths", "none" }, "add", { "Nobody died. Good. I'd sooner wear out a socket than a person." }, nil },  -- voice-batch4-fixed19.md:1657
    { "P", { "nogg", "deaths", "some" }, "add", { "There were deaths. Some costs don't go on the invoice, friend." }, nil },  -- voice-batch4-fixed19.md:1658
    { "P", { "nogg", "wipes" }, "add", { "Whole crew went down [TIMES]. Jumper cables or plain spite? What got them up again?" }, nil },  -- voice-batch4-fixed19.md:1659
    { "P", { "nogg", "sign" }, "add", { "If you find a left-handed nut in the street, it's mine. The gutter ate it yesterday." }, nil },  -- voice-batch4-fixed19.md:1660
    { "P", { "nogg", "sign" }, "add", { "Mind the crate by the door. It says fragile because \"explodes\" scared off the buyers." }, nil },  -- voice-batch4-fixed19.md:1661
    { "P", { "nogg", "sign" }, "add", { "Go easy past the scrap heap. It's got a better edge than anything I sell." }, nil },  -- voice-batch4-fixed19.md:1662
    { "P", { "nogg", "titles", "good" }, "add", { "Thermaplugg Off the List" }, nil },  -- voice-batch4-fixed19.md:1663
    { "P", { "nogg", "titles", "progress" }, "add", { "A Bit of the City Back" }, nil },  -- voice-batch4-fixed19.md:1664
    { "P", { "nogg", "titles", "none" }, "add", { "Pry Bar on the Hook" }, nil },  -- voice-batch4-fixed19.md:1665
    { "P", { "nogg", "bosses", "Grubbis" }, "add", { "Grubbis fell; trogg hide's no good for gaskets, I've tried" }, nil },  -- voice-batch4-fixed19.md:1666
    { "P", { "nogg", "bosses", "Viscous" }, "add", { "the Viscous Fallout fell, and somebody else can mop it up" }, nil },  -- voice-batch4-fixed19.md:1667
    { "P", { "nogg", "bosses", "Electrocutioner" }, "add", { "the Electrocutioner 6000 fell, a gnome's way of making any model sound better by skipping straight to six thousand" }, nil },  -- voice-batch4-fixed19.md:1668
    { "P", { "nogg", "bosses", "Pummeler" }, "add", { "the Crowd Pummeler 9-60 fell with gears worth stripping at this week's scrap prices" }, nil },  -- voice-batch4-fixed19.md:1669
    { "P", { "nogg", "bosses", "Thermaplugg" }, "add", { "Mekgineer Thermaplugg fell, and somebody ought to look at how his rig was bolted together" }, nil },  -- voice-batch4-fixed19.md:1670
    { "L", { "nogg", "idea", "loyalty" }, "add", { "My best helper can hear me swear from the street and tell which socket to fetch." }, nil },  -- voice-batch4-fixed19.md:1678
    { "L", { "nogg", "idea", "conduct" }, "add", { "I once hired a fellow who could cut a beautiful thread in brass. He'd use my coat to wipe the die." }, nil },  -- voice-batch4-fixed19.md:1679
    { "L", { "nogg", "idea", "trustLost" }, "add", { "When I quit giving somebody the good wrench, they usually know before I tell them." }, nil },  -- voice-batch4-fixed19.md:1680
    { "L", { "nogg", "idea", "resolve" }, "add", { "If the puller comes off in your hand, seat it deeper and have another go." }, nil },  -- voice-batch4-fixed19.md:1681
    { "L", { "nogg", "idea", "remaining" }, "add", { "There are jobs you can finish with fewer elbows in the way. That's about all I'll say for it." }, nil },  -- voice-batch4-fixed19.md:1682
    { "L", { "nogg", "idea", "balance" }, "add", { "Anybody who can cut a gasket to size and haul a boiler across the floor can work here." }, nil },  -- voice-batch4-fixed19.md:1683
    { "L", { "nogg", "idea", "preparation" }, "add", { "I keep a bit of soap for bolts that want to take the skin off my knuckles." }, nil },  -- voice-batch4-fixed19.md:1684
    { "L", { "nogg", "idea", "lending" }, "add", { "When I try to pull a shaft on my own I spend the afternoon looking for someone to steady the other end." }, nil },  -- voice-batch4-fixed19.md:1685
    { "L", { "nogg", "idea", "unfinished" }, "add", { "Leave the chalk mark at the cut. I want to know where the work stopped." }, nil },  -- voice-batch4-fixed19.md:1686
    { "L", { "nogg", "idea", "endurance" }, "add", { "I've gone home with the handle of a wrench printed on my palm. Takes a while to wash it out of your head." }, nil },  -- voice-batch4-fixed19.md:1687
    { "L", { "nogg", "idea", "familiarity" }, "add", { "The old hoist has a catch in the middle. I feel for it every time." }, nil },  -- voice-batch4-fixed19.md:1688
    { "L", { "nogg", "idea", "companionship" }, "add", { "A crew that knows each other can turn a load without anybody having to holler which way." }, nil },  -- voice-batch4-fixed19.md:1689
    { "L", { "nogg", "idea", "discovery" }, "add", { "I give new hands a heavy crate between them. I can tell when they've found a pace from the sound of the floorboards." }, nil },  -- voice-batch4-fixed19.md:1690
    { "L", { "nogg", "idea", "work" }, "add", { "Some days it's just two hours of scraping old paint. You can do a lot with what's underneath." }, nil },  -- voice-batch4-fixed19.md:1691
    { "L", { "nogg", "payoff", "loyalty" }, "add", { "I'd lend that lot the handcart. Anybody else can find their own wheels." }, nil },  -- voice-batch4-fixed19.md:1692
    { "L", { "nogg", "payoff", "conduct" }, "add", { "The guild said its piece. I've enough bent nails around here without hammering on that one." }, nil },  -- voice-batch4-fixed19.md:1693
    { "L", { "nogg", "payoff", "trustLost" }, "add", { "I'd start them back on a cheap piece of stock. See how it turns out." }, nil },  -- voice-batch4-fixed19.md:1694
    { "L", { "nogg", "payoff", "resolve" }, "add", { "They had another go. Good. Half my best repairs are the second try." }, nil },  -- voice-batch4-fixed19.md:1695
    { "L", { "nogg", "payoff", "remaining" }, "add", { "Those hands were still on the job at the end. Tell it the way they'd tell it." }, nil },  -- voice-batch4-fixed19.md:1696
    { "L", { "nogg", "payoff", "balance" }, "add", { "Two trades in one pair of hands. In Undermine they'd charge double for that." }, nil },  -- voice-batch4-fixed19.md:1697
    { "L", { "nogg", "payoff", "preparation" }, "add", { "Tell the apprentice how they got ready. He thinks the spares grow in the toolbox." }, nil },  -- voice-batch4-fixed19.md:1698
    { "L", { "nogg", "payoff", "lending" }, "add", { "I'd let the helper write their name on the underside. Where it won't rub off." }, nil },  -- voice-batch4-fixed19.md:1699
    { "L", { "nogg", "payoff", "unfinished" }, "add", { "Well, where did they leave off? I've had plenty of work half done when the light went." }, nil },  -- voice-batch4-fixed19.md:1700
    { "L", { "nogg", "payoff", "endurance" }, "add", { "I'd soak my knuckles if I'd been at it that long." }, nil },  -- voice-batch4-fixed19.md:1701
    { "L", { "nogg", "payoff", "familiarity" }, "add", { "Same job again. I hope they knew to bring the socket that fits." }, nil },  -- voice-batch4-fixed19.md:1702
    { "L", { "nogg", "payoff", "companionship" }, "add", { "That crew could work my floor all day without a single shout." }, nil },  -- voice-batch4-fixed19.md:1703
    { "L", { "nogg", "payoff", "discovery" }, "add", { "If those new hands come round together again, I've an outside job nobody wants to do in this heat." }, nil },  -- voice-batch4-fixed19.md:1704
    { "L", { "nogg", "payoff", "work" }, "add", { "Sounds like a proper day at the shop. The sort where I can take my apron off before dark." }, nil },  -- voice-batch4-fixed19.md:1705
    { "L", { "nogg", "interp", "clean" }, "add", { "No deaths. I can put away the canvas I use when somebody gets hurt." }, nil },  -- voice-batch4-fixed19.md:1706
    { "L", { "nogg", "interp", "preparation" }, "add", { "Someone brought the right stuff. I hear less about that than about whatever was shiny." }, nil },  -- voice-batch4-fixed19.md:1707
    { "L", { "nogg", "interp", "ironyHealer" }, "add", { "Their healer went down more than once. Bad day when the mender needs mending." }, nil },  -- voice-batch4-fixed19.md:1708
    { "L", { "nogg", "interp", "lending" }, "add", { "I caught who did the helping. Takes two to lower a heavy thing without denting it." }, nil },  -- voice-batch4-fixed19.md:1709
    { "L", { "nogg", "failing", "Deserter" }, "add", { "The guild called [P] a Deserter. That's their mark on the job, not my punch." }, nil },  -- voice-batch4-fixed19.md:1710
    { "L", { "nogg", "cons", "departure" }, "add", { "[P] left early. What did the hands still at work make of it?" }, nil },  -- voice-batch4-fixed19.md:1711
    { "L", { "nogg", "cons", "departureCause" }, "add", { "They say losing [P] stopped them finishing. That's how the crew tells it." }, nil },  -- voice-batch4-fixed19.md:1712
    { "L", { "nogg", "cons", "unfinished" }, "add", { "They stopped partway. Tell me where they left the work." }, nil },  -- voice-batch4-fixed19.md:1713
    { "L", { "nogg", "remained" }, "add", { "Tell me who was still there. Those are the people I'd ask how it went." }, nil },  -- voice-batch4-fixed19.md:1714
    { "L", { "nogg", "quiet", "familiarity" }, "add", { "I know which vise leaves a burr in the work. I still check before I take my hand off it." }, nil },  -- voice-batch4-fixed19.md:1715
    { "L", { "nogg", "quiet", "companionship" }, "add", { "Old shopmates know how to give each other room with a sharp tool." }, nil },  -- voice-batch4-fixed19.md:1716
    { "L", { "nogg", "gift" }, "add", { "[P] had the hands for [SKILL]. You can't teach that with a ruler." }, nil },  -- voice-batch4-fixed19.md:1717
    { "L", { "nogg", "rem", "comeback" }, "add", { "[BOSS] put them on the floor [BTIMES], did they? Good thing they gave it another go. Down went [BOSS]." }, nil },  -- voice-batch4-fixed19.md:1718
    { "P", { "brohann", "deaths", "none" }, "add", { "Nobody died. Aye, I'll take that over any relic in the League's cases." }, nil },  -- voice-batch4-fixed19.md:1764
    { "P", { "brohann", "deaths", "some" }, "add", { "Deaths in the company. Hold the map flat a wee moment. I want the names clear in my head." }, nil },  -- voice-batch4-fixed19.md:1765
    { "P", { "brohann", "wipes" }, "add", { "All of them fell [TIMES]. No League survey ever drew that stretch of the tale." }, nil },  -- voice-batch4-fixed19.md:1766
    { "P", { "brohann", "sign" }, "add", { "Here, keep the rubbing flat. The black'll come off on your cuff." }, nil },  -- voice-batch4-fixed19.md:1767
    { "P", { "brohann", "sign" }, "add", { "Shake that damp out of your cloak before you hang it up." }, nil },  -- voice-batch4-fixed19.md:1768
    { "P", { "brohann", "sign" }, "add", { "Leave me the measure of that stair. A dwarf likes to know his footing." }, nil },  -- voice-batch4-fixed19.md:1769
    { "P", { "brohann", "dungeon", "The Temple of Atal'Hakkar", "focus" }, "lit", { bosses = { "Eranikus" }, mode = "all" }, nil },  -- voice-batch4-fixed19.md:1770
    { "P", { "brohann", "dungeon", "The Temple of Atal'Hakkar", "open" }, "add", { "Stormwind cobbles dry in an afternoon. A stone from [D] could sit on my sill a fortnight and still wet the wood." }, nil },  -- voice-batch4-fixed19.md:1771
    { "P", { "brohann", "dungeon", "The Temple of Atal'Hakkar", "open" }, "add", { "I can make out the upper steps of [D] on this sketch. Tell me where the light gives out." }, nil },  -- voice-batch4-fixed19.md:1772
    { "P", { "brohann", "dungeon", "The Temple of Atal'Hakkar", "open" }, "add", { "There's swamp grit on the sample I keep here. You've a tale from [D] to go with it?" }, nil },  -- voice-batch4-fixed19.md:1773
    { "P", { "brohann", "dungeon", "The Temple of Atal'Hakkar", "verdict", "good" }, "add", { "The Shade of Eranikus fell. That name used to be the far edge of what anyone could tell me." }, nil },  -- voice-batch4-fixed19.md:1774
    { "P", { "brohann", "dungeon", "The Temple of Atal'Hakkar", "verdict", "progress" }, "add", { "Bosses fell in the temple, aye. My mark for Eranikus stays on the chart." }, nil },  -- voice-batch4-fixed19.md:1775
    { "P", { "brohann", "dungeon", "The Temple of Atal'Hakkar", "verdict", "none" }, "add", { "No boss fell. Ah well, that temple's kept worse secrets from better diggers." }, nil },  -- voice-batch4-fixed19.md:1776
    { "P", { "brohann", "dungeon", "The Temple of Atal'Hakkar", "titles", "good" }, "add", { "Past the Waterline" }, nil },  -- voice-batch4-fixed19.md:1777
    { "P", { "brohann", "dungeon", "The Temple of Atal'Hakkar", "titles", "progress" }, "add", { "Lower than the Stair" }, nil },  -- voice-batch4-fixed19.md:1778
    { "P", { "brohann", "dungeon", "The Temple of Atal'Hakkar", "titles", "none" }, "add", { "The Temple Holds" }, nil },  -- voice-batch4-fixed19.md:1779
    { "P", { "brohann", "dungeon", "The Temple of Atal'Hakkar", "bosses", "Atal'alarion" }, "add", { "Atal'alarion fell, a fine reason to test each step before you put your weight on it" }, nil },  -- voice-batch4-fixed19.md:1780
    { "P", { "brohann", "dungeon", "The Temple of Atal'Hakkar", "bosses", "Jammal" }, "add", { "Jammal'an fell, and there's a name that takes less room on paper than it did in the temple" }, nil },  -- voice-batch4-fixed19.md:1781
    { "P", { "brohann", "dungeon", "The Temple of Atal'Hakkar", "bosses", "Ogom" }, "add", { "Ogom fell in the prophet's temple, far below any decent light" }, nil },  -- voice-batch4-fixed19.md:1782
    { "P", { "brohann", "dungeon", "The Temple of Atal'Hakkar", "bosses", "Weaver" }, "add", { "Weaver fell, one of the green dragons below the marsh" }, nil },  -- voice-batch4-fixed19.md:1783
    { "P", { "brohann", "dungeon", "The Temple of Atal'Hakkar", "bosses", "Dreamscythe" }, "add", { "Dreamscythe fell, a dragon I'd keep a whole landing away from even now" }, nil },  -- voice-batch4-fixed19.md:1784
    { "P", { "brohann", "dungeon", "The Temple of Atal'Hakkar", "bosses", "Hazzas" }, "add", { "Hazzas fell, a dragon in a place already hard enough to breathe" }, nil },  -- voice-batch4-fixed19.md:1785
    { "P", { "brohann", "dungeon", "The Temple of Atal'Hakkar", "bosses", "Morphaz" }, "add", { "Morphaz fell, a dragon whose bulk still fit a temple built for priests" }, nil },  -- voice-batch4-fixed19.md:1786
    { "P", { "brohann", "dungeon", "The Temple of Atal'Hakkar", "bosses", "Avatar of Hakkar" }, "add", { "the Avatar of Hakkar fell, and mind the word Avatar when ye repeat that" }, nil },  -- voice-batch4-fixed19.md:1787
    { "P", { "brohann", "dungeon", "The Temple of Atal'Hakkar", "bosses", "Eranikus" }, "add", { "the Shade of Eranikus fell in the temple's depths" }, nil },  -- voice-batch4-fixed19.md:1788
    { "L", { "brohann", "idea", "loyalty" }, "add", { "A companion who's willing to walk at the slow one's pace is worth having when the fog comes in." }, nil },  -- voice-batch4-fixed19.md:1794
    { "L", { "brohann", "idea", "conduct" }, "add", { "A man can read a troll inscription from six paces and still tread all over the thing he's come to see." }, nil },  -- voice-batch4-fixed19.md:1795
    { "L", { "brohann", "idea", "trustLost" }, "add", { "Someone you used to trust can do more harm to a journey than a wrong turn." }, nil },  -- voice-batch4-fixed19.md:1796
    { "L", { "brohann", "idea", "resolve" }, "add", { "On a bad crossing I've backed up far enough to wet both boots before finding a better foothold." }, nil },  -- voice-batch4-fixed19.md:1797
    { "L", { "brohann", "idea", "remaining" }, "add", { "Fewer elbows at a narrow turning, aye. Fewer hands to pass things back as well." }, nil },  -- voice-batch4-fixed19.md:1798
    { "L", { "brohann", "idea", "balance" }, "add", { "Give me a companion who can get through a hole and talk sense about what lies on the other side." }, nil },  -- voice-batch4-fixed19.md:1799
    { "L", { "brohann", "idea", "preparation" }, "add", { "You learn the worth of a dry tinderbox when the rain's coming in sideways." }, nil },  -- voice-batch4-fixed19.md:1800
    { "L", { "brohann", "idea", "lending" }, "add", { "Someone has to take the far end when you carry a chest. Funny how seldom that end makes the tale." }, nil },  -- voice-batch4-fixed19.md:1801
    { "L", { "brohann", "idea", "unfinished" }, "add", { "I've come back with half a rubbing and been glad to have that much of the inscription." }, nil },  -- voice-batch4-fixed19.md:1802
    { "L", { "brohann", "idea", "endurance" }, "add", { "Cold buckles are easy to undo in the morning. Try it after you've been waist deep for an hour." }, nil },  -- voice-batch4-fixed19.md:1803
    { "L", { "brohann", "idea", "familiarity" }, "add", { "After the second trip you remember which arch makes you duck." }, nil },  -- voice-batch4-fixed19.md:1804
    { "L", { "brohann", "idea", "companionship" }, "add", { "Two old travelling companions can settle where to camp without breaking stride." }, nil },  -- voice-batch4-fixed19.md:1805
    { "L", { "brohann", "idea", "discovery" }, "add", { "Once a fellow at a stream crossing showed me that the moss I kept brushing away marked a fallen wall." }, nil },  -- voice-batch4-fixed19.md:1806
    { "L", { "brohann", "idea", "work" }, "add", { "There's work in a ruin before you lift anything. Try getting your pack through the entrance." }, nil },  -- voice-batch4-fixed19.md:1807
    { "L", { "brohann", "payoff", "loyalty" }, "add", { "Save that company a place on the next trip out." }, nil },  -- voice-batch4-fixed19.md:1808
    { "L", { "brohann", "payoff", "conduct" }, "add", { "The guild did the walking. Give their judgment the space it deserves." }, nil },  -- voice-batch4-fixed19.md:1809
    { "L", { "brohann", "payoff", "trustLost" }, "add", { "Someone else can keep the only copy of the route for a while." }, nil },  -- voice-batch4-fixed19.md:1810
    { "L", { "brohann", "payoff", "resolve" }, "add", { "They went back for another try. Put a fresh mark where they began again." }, nil },  -- voice-batch4-fixed19.md:1811
    { "L", { "brohann", "payoff", "remaining" }, "add", { "Give the company that stayed enough room in the tale to move about." }, nil },  -- voice-batch4-fixed19.md:1812
    { "L", { "brohann", "payoff", "balance" }, "add", { "That one's worth two loads on a pack mule, and easier to get through a doorway." }, nil },  -- voice-batch4-fixed19.md:1813
    { "L", { "brohann", "payoff", "preparation" }, "add", { "Good. Whoever made ready gets a nod from me before we go a step further." }, nil },  -- voice-batch4-fixed19.md:1814
    { "L", { "brohann", "payoff", "lending" }, "add", { "Put the helper's name right beside the deed. I don't want to go looking for it at the bottom." }, nil },  -- voice-batch4-fixed19.md:1815
    { "L", { "brohann", "payoff", "unfinished" }, "add", { "Give me what they brought away. There'll be time enough to ask what lies beyond it." }, nil },  -- voice-batch4-fixed19.md:1816
    { "L", { "brohann", "payoff", "endurance" }, "add", { "A body's glad of dry stockings after a day like that." }, nil },  -- voice-batch4-fixed19.md:1817
    { "L", { "brohann", "payoff", "familiarity" }, "add", { "They know the way enough for the place to feel smaller." }, nil },  -- voice-batch4-fixed19.md:1818
    { "L", { "brohann", "payoff", "companionship" }, "add", { "Old travelling company, that. Even the silences sound lived in." }, nil },  -- voice-batch4-fixed19.md:1819
    { "L", { "brohann", "payoff", "discovery" }, "add", { "There's a new companion worth talking to on a slow ferry crossing." }, nil },  -- voice-batch4-fixed19.md:1820
    { "L", { "brohann", "payoff", "work" }, "add", { "Tell the bit that would leave a stripe of muck up your back. That's the work I came for." }, nil },  -- voice-batch4-fixed19.md:1821
    { "L", { "brohann", "interp", "clean" }, "add", { "No deaths. Best find of the dig, that." }, nil },  -- voice-batch4-fixed19.md:1822
    { "L", { "brohann", "interp", "preparation" }, "add", { "Somebody came ready for the hard part. What did they bring that made the difference?" }, nil },  -- voice-batch4-fixed19.md:1823
    { "L", { "brohann", "interp", "ironyHealer" }, "add", { "The healer fell more than once. I've known a journey change its sound when the only person who could ease a hurt needed tending." }, nil },  -- voice-batch4-fixed19.md:1824
    { "L", { "brohann", "interp", "lending" }, "add", { "Well lent. There's work you can feel ease on your end the moment someone takes hold." }, nil },  -- voice-batch4-fixed19.md:1825
    { "L", { "brohann", "failing", "Deserter" }, "add", { "The guild put Deserter beside [P]'s name. They've walked with [P], so let them speak." }, nil },  -- voice-batch4-fixed19.md:1826
    { "L", { "brohann", "cons", "departure" }, "add", { "[P] left before the end. Where does the tale pick up after that?" }, nil },  -- voice-batch4-fixed19.md:1827
    { "L", { "brohann", "cons", "departureCause" }, "add", { "The company reckoned [P]'s leaving cost them the finish. That's the account they give." }, nil },  -- voice-batch4-fixed19.md:1828
    { "L", { "brohann", "cons", "unfinished" }, "add", { "There was more ahead of them when they stopped. Tell me what they had behind them by then." }, nil },  -- voice-batch4-fixed19.md:1829
    { "L", { "brohann", "remained" }, "add", { "Give me the company as it stood at the close." }, nil },  -- voice-batch4-fixed19.md:1830
    { "L", { "brohann", "quiet", "familiarity" }, "add", { "You can know a doorway by the patch where a thousand shoulders have rubbed it smooth." }, nil },  -- voice-batch4-fixed19.md:1831
    { "L", { "brohann", "quiet", "companionship" }, "add", { "Some companions can tell who took the last of the good bread from the way the bundle's tied." }, nil },  -- voice-batch4-fixed19.md:1832
    { "L", { "brohann", "gift" }, "add", { "[P] showed a knack for [SKILL]. That's a good knack to reckon with on the next outing." }, nil },  -- voice-batch4-fixed19.md:1833
    { "L", { "brohann", "rem", "comeback" }, "add", { "[BOSS] beat them [BTIMES]. They tried again, and [BOSS] fell. Give both parts the length they need." }, nil },  -- voice-batch4-fixed19.md:1834
    { "P", { "magellas", "deaths", "none" }, "add", { "No deaths. Enter that in a firm hand; Ironforge likes a clean ledger." }, nil },  -- voice-batch4-fixed19.md:1880
    { "P", { "magellas", "deaths", "some" }, "add", { "There were deaths. Give me each name as it should be read in the Hall of Explorers." }, nil },  -- voice-batch4-fixed19.md:1881
    { "P", { "magellas", "wipes" }, "add", { "The whole party fell [TIMES]. A neat route on parchment tells you precious little about the walking of it." }, nil },  -- voice-batch4-fixed19.md:1882
    { "P", { "magellas", "sign" }, "add", { "Set the weight down before you lean on that table. There's old glass beneath the cloth." }, nil },  -- voice-batch4-fixed19.md:1883
    { "P", { "magellas", "sign" }, "add", { "If you've something wrapped in wet linen, bring it out. Damp ruins more finds in Khaz Modan than thieves do." }, nil },  -- voice-batch4-fixed19.md:1884
    { "P", { "magellas", "sign" }, "add", { "Stop at the model of the dam on your way out. Whoever cut those tiny spillways had more patience than I do." }, nil },  -- voice-batch4-fixed19.md:1885
    { "P", { "magellas", "dungeon", "Excavation Site", "focus" }, "lit", { bosses = { "Relic Guardian" }, mode = "all" }, nil },  -- voice-batch4-fixed19.md:1886
    { "P", { "magellas", "dungeon", "Excavation Site", "open" }, "add", { "There's a Wetlands tray on my table. Tell me which part of [D] your company reached." }, nil },  -- voice-batch4-fixed19.md:1887
    { "P", { "magellas", "dungeon", "Excavation Site", "open" }, "add", { "The League can speak for the banners outside [D]. What passed inside is yours to tell." }, nil },  -- voice-batch4-fixed19.md:1888
    { "P", { "magellas", "dungeon", "Excavation Site", "open" }, "add", { "Whelgar's dig is on this side of the mist. Start with what you can place beyond it in [D]." }, nil },  -- voice-batch4-fixed19.md:1889
    { "P", { "magellas", "dungeon", "Excavation Site", "verdict", "good" }, "add", { "The Relic Guardian fell. The League will want testimony from everyone who stood before that titan-work." }, nil },  -- voice-batch4-fixed19.md:1890
    { "P", { "magellas", "dungeon", "Excavation Site", "verdict", "progress" }, "add", { "The dig yielded other victories, though the Guardian's entry stays open in the Hall." }, nil },  -- voice-batch4-fixed19.md:1891
    { "P", { "magellas", "dungeon", "Excavation Site", "verdict", "none" }, "add", { "No bosses fell at the site. Tell me about the ground; every good survey starts there." }, nil },  -- voice-batch4-fixed19.md:1892
    { "P", { "magellas", "dungeon", "Excavation Site", "titles", "good" }, "add", { "The Guardian's Entry" }, nil },  -- voice-batch4-fixed19.md:1893
    { "P", { "magellas", "dungeon", "Excavation Site", "titles", "progress" }, "add", { "Among the Thickets" }, nil },  -- voice-batch4-fixed19.md:1894
    { "P", { "magellas", "dungeon", "Excavation Site", "titles", "none" }, "add", { "The Far Side Unread" }, nil },  -- voice-batch4-fixed19.md:1895
    { "P", { "magellas", "dungeon", "Excavation Site", "bosses", "Saltspine" }, "add", { "Saltspine fell, a foe future visitors to the Wetlands will have reason to ask about" }, nil },  -- voice-batch4-fixed19.md:1896
    { "P", { "magellas", "dungeon", "Excavation Site", "bosses", "Shadetooth" }, "add", { "Shadetooth fell, though the thickets still want a careful visitor" }, nil },  -- voice-batch4-fixed19.md:1897
    { "P", { "magellas", "dungeon", "Excavation Site", "bosses", "Highland" }, "add", { "the Highland Horror fell, an odd inhabitant even by the site's standards" }, nil },  -- voice-batch4-fixed19.md:1898
    { "P", { "magellas", "dungeon", "Excavation Site", "bosses", "Relic Guardian" }, "add", { "the Relic Guardian fell, at the heart of the site, where the titan workings outlasted their makers" }, nil },  -- voice-batch4-fixed19.md:1899
    { "L", { "magellas", "idea", "loyalty" }, "add", { "The League owes much to people who return to finish work begun in somebody else's season." }, nil },  -- voice-batch4-fixed19.md:1905
    { "L", { "magellas", "idea", "conduct" }, "add", { "A lovely inscription loses something when you find the discoverer's initials chipped beside it." }, nil },  -- voice-batch4-fixed19.md:1906
    { "L", { "magellas", "idea", "trustLost" }, "add", { "It's a worse loss when you come to doubt a companion whose word you've used for years." }, nil },  -- voice-batch4-fixed19.md:1907
    { "L", { "magellas", "idea", "resolve" }, "add", { "It took me two goes to get a cast off a coin thin as an onion skin. I kept the bad one on my desk." }, nil },  -- voice-batch4-fixed19.md:1908
    { "L", { "magellas", "idea", "remaining" }, "add", { "By closing time there's often one pair of eyes left to catch what's wrong on a label." }, nil },  -- voice-batch4-fixed19.md:1909
    { "L", { "magellas", "idea", "balance" }, "add", { "A scholar who can fix a torn satchel is a comfort far from Ironforge." }, nil },  -- voice-batch4-fixed19.md:1910
    { "L", { "magellas", "idea", "preparation" }, "add", { "You can save an old scrap of vellum by cutting its bed of felt before you touch it." }, nil },  -- voice-batch4-fixed19.md:1911
    { "L", { "magellas", "idea", "lending" }, "add", { "A careful hand steadies the stand. The visitors remember what sat on it." }, nil },  -- voice-batch4-fixed19.md:1912
    { "L", { "magellas", "idea", "unfinished" }, "add", { "Even a single piece of a broken dish can tell me which way its maker drew the clay." }, nil },  -- voice-batch4-fixed19.md:1913
    { "L", { "magellas", "idea", "endurance" }, "add", { "Dry brushwork leaves the fingers aching in places you scarcely knew had joints." }, nil },  -- voice-batch4-fixed19.md:1914
    { "L", { "magellas", "idea", "familiarity" }, "add", { "After enough visits to a dig, even a small change in the ground looks as plain as a new shelf." }, nil },  -- voice-batch4-fixed19.md:1915
    { "L", { "magellas", "idea", "companionship" }, "add", { "My best pairs of readers hand over a fragment before either has to ask." }, nil },  -- voice-batch4-fixed19.md:1916
    { "L", { "magellas", "idea", "discovery" }, "add", { "A visitor once picked out the mark of a potter on a piece we'd all turned the wrong way up." }, nil },  -- voice-batch4-fixed19.md:1917
    { "L", { "magellas", "idea", "work" }, "add", { "There is no pleasant way of paying for a chest full of ordinary sherds and no sensible way of doing the work without them." }, nil },  -- voice-batch4-fixed19.md:1918
    { "L", { "magellas", "payoff", "loyalty" }, "add", { "Keep that company in mind for work worth seeing to the end." }, nil },  -- voice-batch4-fixed19.md:1919
    { "L", { "magellas", "payoff", "conduct" }, "add", { "Enter the guild's judgment under its own seal. I wasn't there to weigh it for them." }, nil },  -- voice-batch4-fixed19.md:1920
    { "L", { "magellas", "payoff", "trustLost" }, "add", { "Keep the earlier testimony beside the newer judgment. Both belong to the same history." }, nil },  -- voice-batch4-fixed19.md:1921
    { "L", { "magellas", "payoff", "resolve" }, "add", { "The second attempt deserves to stand on its own evidence." }, nil },  -- voice-batch4-fixed19.md:1922
    { "L", { "magellas", "payoff", "remaining" }, "add", { "List the people who were there for the close where a reader can find them." }, nil },  -- voice-batch4-fixed19.md:1923
    { "L", { "magellas", "payoff", "balance" }, "add", { "The League could use a scholar with that many tools in the same satchel." }, nil },  -- voice-batch4-fixed19.md:1924
    { "L", { "magellas", "payoff", "preparation" }, "add", { "Somebody spared the rest a difficulty by considering it early. Give that its place." }, nil },  -- voice-batch4-fixed19.md:1925
    { "L", { "magellas", "payoff", "lending" }, "add", { "Write the helper in the main hand, large enough to read." }, nil },  -- voice-batch4-fixed19.md:1926
    { "L", { "magellas", "payoff", "unfinished" }, "add", { "An honest history can stop short of a conclusion. Let this one do so." }, nil },  -- voice-batch4-fixed19.md:1927
    { "L", { "magellas", "payoff", "endurance" }, "add", { "Their persistence warrants a second folio." }, nil },  -- voice-batch4-fixed19.md:1928
    { "L", { "magellas", "payoff", "familiarity" }, "add", { "An old route can yield new details when you've walked it often enough to look up." }, nil },  -- voice-batch4-fixed19.md:1929
    { "L", { "magellas", "payoff", "companionship" }, "add", { "Those companions seem to know one another's working habits well." }, nil },  -- voice-batch4-fixed19.md:1930
    { "L", { "magellas", "payoff", "discovery" }, "add", { "Ah. I'll look twice when that companion's mentioned again." }, nil },  -- voice-batch4-fixed19.md:1931
    { "L", { "magellas", "payoff", "work" }, "add", { "That's the sort of patient work I like to see represented in the hall." }, nil },  -- voice-batch4-fixed19.md:1932
    { "L", { "magellas", "interp", "clean" }, "add", { "No deaths. Preserve that plain fact." }, nil },  -- voice-batch4-fixed19.md:1933
    { "L", { "magellas", "interp", "preparation" }, "add", { "Someone thought ahead. The result is worth tracing back to that person." }, nil },  -- voice-batch4-fixed19.md:1934
    { "L", { "magellas", "interp", "ironyHealer" }, "add", { "The healer fell more than once. Keep each occurrence distinct when you tell it." }, nil },  -- voice-batch4-fixed19.md:1935
    { "L", { "magellas", "interp", "lending" }, "add", { "Give the help a heading of its own." }, nil },  -- voice-batch4-fixed19.md:1936
    { "L", { "magellas", "failing", "Deserter" }, "add", { "The guild called [P] a Deserter. Put the word down as theirs." }, nil },  -- voice-batch4-fixed19.md:1937
    { "L", { "magellas", "cons", "departure" }, "add", { "[P] left before the close. Continue with those still there." }, nil },  -- voice-batch4-fixed19.md:1938
    { "L", { "magellas", "cons", "departureCause" }, "add", { "The company's account is that [P]'s departure cost them the finish. Record whose judgment that is." }, nil },  -- voice-batch4-fixed19.md:1939
    { "L", { "magellas", "cons", "unfinished" }, "add", { "There is no finish to set beside these findings. There's still evidence worth keeping." }, nil },  -- voice-batch4-fixed19.md:1940
    { "L", { "magellas", "remained" }, "add", { "List the company as it stood at the close." }, nil },  -- voice-batch4-fixed19.md:1941
    { "L", { "magellas", "quiet", "familiarity" }, "add", { "There's a familiar dig in the Wetlands I could recognize from the dust in a specimen bag." }, nil },  -- voice-batch4-fixed19.md:1942
    { "L", { "magellas", "quiet", "companionship" }, "add", { "People who've handled delicate things together know whose way a lid will open." }, nil },  -- voice-batch4-fixed19.md:1943
    { "L", { "magellas", "gift" }, "add", { "[P] showed a knack for [SKILL]. A talent worth describing precisely while the witnesses are here." }, nil },  -- voice-batch4-fixed19.md:1944
    { "L", { "magellas", "rem", "comeback" }, "add", { "The company fell to [BOSS] [BTIMES]. There is a separate entry for their victory over [BOSS]." }, nil },  -- voice-batch4-fixed19.md:1945
    { "P", { "marandis", "deaths", "none" }, "add", { "Elune be thanked. No one fell, and Desolace has had few seasons that kind." }, nil },  -- voice-batch4-fixed19.md:1991
    { "P", { "marandis", "deaths", "some" }, "add", { "There were deaths. Wait for the shutters to stop knocking. Then give me each name; Elune keeps count better than I do." }, nil },  -- voice-batch4-fixed19.md:1992
    { "P", { "marandis", "wipes" }, "add", { "The company fell [TIMES]. The Dream is patient with such things. I am trying to be." }, nil },  -- voice-batch4-fixed19.md:1993
    { "P", { "marandis", "sign" }, "add", { "Ishnu-alah. Fill your flask before you go down the slope." }, nil },  -- voice-batch4-fixed19.md:1994
    { "P", { "marandis", "sign" }, "add", { "Leave the burrs on that mat if you pick them off. I'll see which ones have seed." }, nil },  -- voice-batch4-fixed19.md:1995
    { "P", { "marandis", "sign" }, "add", { "Give the little thorn by the step room. It's only just put on leaves." }, nil },  -- voice-batch4-fixed19.md:1996
    { "P", { "marandis", "dungeon", "Maraudon", "focus" }, "lit", { bosses = { "Theradras" }, mode = "all" }, nil },  -- voice-batch4-fixed19.md:1997
    { "P", { "marandis", "dungeon", "Maraudon", "open" }, "add", { "The wind at Nijel's Point leaves salt on my lips. How far beneath it did your company go in [D]?" }, nil },  -- voice-batch4-fixed19.md:1998
    { "P", { "marandis", "dungeon", "Maraudon", "open" }, "add", { "A trickle of water can carry the taste of a cavern all the way into daylight. Tell me what came of [D]." }, nil },  -- voice-batch4-fixed19.md:1999
    { "P", { "marandis", "dungeon", "Maraudon", "open" }, "add", { "Zaetar rests beneath Desolace. The living have their own business in [D]. What became of yours?" }, nil },  -- voice-batch4-fixed19.md:2000
    { "P", { "marandis", "dungeon", "Maraudon", "verdict", "good" }, "add", { "Theradras fell. Zaetar's grief may rest a little, and the springs may yet run clean." }, nil },  -- voice-batch4-fixed19.md:2001
    { "P", { "marandis", "dungeon", "Maraudon", "verdict", "progress" }, "add", { "Bosses fell below. Theradras still sits at the deepest pool." }, nil },  -- voice-batch4-fixed19.md:2002
    { "P", { "marandis", "dungeon", "Maraudon", "verdict", "none" }, "add", { "No boss fell in Maraudon. The caverns remain a burden this country knows well." }, nil },  -- voice-batch4-fixed19.md:2003
    { "P", { "marandis", "dungeon", "Maraudon", "titles", "good" }, "add", { "Below the Last Pool" }, nil },  -- voice-batch4-fixed19.md:2004
    { "P", { "marandis", "dungeon", "Maraudon", "titles", "progress" }, "add", { "Under Dry Country" }, nil },  -- voice-batch4-fixed19.md:2005
    { "P", { "marandis", "dungeon", "Maraudon", "titles", "none" }, "add", { "The Caverns Keep Their Own" }, nil },  -- voice-batch4-fixed19.md:2006
    { "P", { "marandis", "dungeon", "Maraudon", "bosses", "Noxxion" }, "add", { "Noxxion fell, a creature I'd keep far from any well" }, nil },  -- voice-batch4-fixed19.md:2007
    { "P", { "marandis", "dungeon", "Maraudon", "bosses", "Razorlash" }, "add", { "Razorlash fell, one of the few growing things I was glad to see come down" }, nil },  -- voice-batch4-fixed19.md:2008
    { "P", { "marandis", "dungeon", "Maraudon", "bosses", "Vyletongue" }, "add", { "Lord Vyletongue fell, a satyr the outer caverns can do without" }, nil },  -- voice-batch4-fixed19.md:2009
    { "P", { "marandis", "dungeon", "Maraudon", "bosses", "Celebras" }, "add", { "Celebras the Cursed fell, and his name belongs whole in the telling" }, nil },  -- voice-batch4-fixed19.md:2010
    { "P", { "marandis", "dungeon", "Maraudon", "bosses", "Landslide" }, "add", { "Landslide fell, even the stone below Desolace having been made strange" }, nil },  -- voice-batch4-fixed19.md:2011
    { "P", { "marandis", "dungeon", "Maraudon", "bosses", "Gizlock" }, "add", { "Tinkerer Gizlock fell, in a cavern where a lizard would have been better company" }, nil },  -- voice-batch4-fixed19.md:2012
    { "P", { "marandis", "dungeon", "Maraudon", "bosses", "Rotgrip" }, "add", { "Rotgrip fell, the beast that haunted the deep water" }, nil },  -- voice-batch4-fixed19.md:2013
    { "P", { "marandis", "dungeon", "Maraudon", "bosses", "Theradras" }, "add", { "Princess Theradras fell at the deepest pool, where Zaetar's grief still has a name" }, nil },  -- voice-batch4-fixed19.md:2014
    { "L", { "marandis", "idea", "loyalty" }, "add", { "The green things that grow on a bare slope hold more soil than you would think to look at them." }, nil },  -- voice-batch4-fixed19.md:2020
    { "L", { "marandis", "idea", "conduct" }, "add", { "A traveller can bring back a fine story and leave behind a spring fouled for the next one." }, nil },  -- voice-batch4-fixed19.md:2021
    { "L", { "marandis", "idea", "trustLost" }, "add", { "Once the bank begins to crumble, I test the next step with my heel. It takes a while to stop doing that." }, nil },  -- voice-batch4-fixed19.md:2022
    { "L", { "marandis", "idea", "resolve" }, "add", { "After a washout I try a new channel before the ground hardens." }, nil },  -- voice-batch4-fixed19.md:2023
    { "L", { "marandis", "idea", "remaining" }, "add", { "When a stand has thinned, each stalk gets more light. It still has to bear the weather." }, nil },  -- voice-batch4-fixed19.md:2024
    { "L", { "marandis", "idea", "balance" }, "add", { "The scrub that lives best here can bear a hot afternoon and a bitter night." }, nil },  -- voice-batch4-fixed19.md:2025
    { "L", { "marandis", "idea", "preparation" }, "add", { "Cover a seed before the wind comes up. Afterwards you'll have a long walk to find it." }, nil },  -- voice-batch4-fixed19.md:2026
    { "L", { "marandis", "idea", "lending" }, "add", { "Shade from a low bush can keep a tender shoot alive for an afternoon." }, nil },  -- voice-batch4-fixed19.md:2027
    { "L", { "marandis", "idea", "unfinished" }, "add", { "You can graze a little of a slope while the rest is still in briars." }, nil },  -- voice-batch4-fixed19.md:2028
    { "L", { "marandis", "idea", "endurance" }, "add", { "A hot wind can last until you forget what cool air feels like. I still go out to see what needs tending." }, nil },  -- voice-batch4-fixed19.md:2029
    { "L", { "marandis", "idea", "familiarity" }, "add", { "You learn where the first lizards will be when you've walked the slope through a few seasons." }, nil },  -- voice-batch4-fixed19.md:2030
    { "L", { "marandis", "idea", "companionship" }, "add", { "Old growth leaves room for its nearest neighbours. You can see it in the shape of the branches." }, nil },  -- voice-batch4-fixed19.md:2031
    { "L", { "marandis", "idea", "discovery" }, "add", { "I have found good seed stuck to the hoof of a beast that looked too tired to carry anything." }, nil },  -- voice-batch4-fixed19.md:2032
    { "L", { "marandis", "idea", "work" }, "add", { "Someone must fetch a full jar when the stream has dwindled to a finger's width." }, nil },  -- voice-batch4-fixed19.md:2033
    { "L", { "marandis", "payoff", "loyalty" }, "add", { "I value the company that stood by one another through this." }, nil },  -- voice-batch4-fixed19.md:2034
    { "L", { "marandis", "payoff", "conduct" }, "add", { "Let the guild's judgment lie where they placed it. They know what lies beneath it." }, nil },  -- voice-batch4-fixed19.md:2035
    { "L", { "marandis", "payoff", "trustLost" }, "add", { "It takes more than one sound season to trust a bank that's given way." }, nil },  -- voice-batch4-fixed19.md:2036
    { "L", { "marandis", "payoff", "resolve" }, "add", { "They made another try. Some things grow only after the first sowing fails." }, nil },  -- voice-batch4-fixed19.md:2037
    { "L", { "marandis", "payoff", "remaining" }, "add", { "Tell me how the people who stayed took hold of the work." }, nil },  -- voice-batch4-fixed19.md:2038
    { "L", { "marandis", "payoff", "balance" }, "add", { "A useful breadth of gifts. Desolace would find a place for each of them." }, nil },  -- voice-batch4-fixed19.md:2039
    { "L", { "marandis", "payoff", "preparation" }, "add", { "Care taken early in the day can still be felt after dark." }, nil },  -- voice-batch4-fixed19.md:2040
    { "L", { "marandis", "payoff", "lending" }, "add", { "That help mattered. You don't always feel a windbreak working until you step out from behind it." }, nil },  -- voice-batch4-fixed19.md:2041
    { "L", { "marandis", "payoff", "unfinished" }, "add", { "Give the part they've done the respect you'd give the wet end of a dry ditch." }, nil },  -- voice-batch4-fixed19.md:2042
    { "L", { "marandis", "payoff", "endurance" }, "add", { "Their work was hard on them. I would give them the quiet after it." }, nil },  -- voice-batch4-fixed19.md:2043
    { "L", { "marandis", "payoff", "familiarity" }, "add", { "They know the lay of it. You can feel that in the telling." }, nil },  -- voice-batch4-fixed19.md:2044
    { "L", { "marandis", "payoff", "companionship" }, "add", { "Those old companions already had room for one another." }, nil },  -- voice-batch4-fixed19.md:2045
    { "L", { "marandis", "payoff", "discovery" }, "add", { "Let the newcomer be judged by the work the company saw here." }, nil },  -- voice-batch4-fixed19.md:2046
    { "L", { "marandis", "payoff", "work" }, "add", { "That's a fair piece of work for one company. Let it lie in the open a while." }, nil },  -- voice-batch4-fixed19.md:2047
    { "L", { "marandis", "interp", "clean" }, "add", { "No deaths. I would take that news out into the sun." }, nil },  -- voice-batch4-fixed19.md:2048
    { "L", { "marandis", "interp", "preparation" }, "add", { "Somebody took thought before they had to act. That's a good habit in hard country." }, nil },  -- voice-batch4-fixed19.md:2049
    { "L", { "marandis", "interp", "ironyHealer" }, "add", { "The healer fell more than once. Even a good spring can run low in a hard season." }, nil },  -- voice-batch4-fixed19.md:2050
    { "L", { "marandis", "interp", "lending" }, "add", { "Let the help be seen. So much of what keeps a place alive goes below eye level." }, nil },  -- voice-batch4-fixed19.md:2051
    { "L", { "marandis", "failing", "Deserter" }, "add", { "The guild called [P] a Deserter. I'll let their word stand in their own mouth." }, nil },  -- voice-batch4-fixed19.md:2052
    { "L", { "marandis", "cons", "departure" }, "add", { "[P] left before it was done. Tell what was left for the company to do." }, nil },  -- voice-batch4-fixed19.md:2053
    { "L", { "marandis", "cons", "departureCause" }, "add", { "They say [P]'s leaving cost them the finish. The people who stood there can speak to it." }, nil },  -- voice-batch4-fixed19.md:2054
    { "L", { "marandis", "cons", "unfinished" }, "add", { "The company stopped with more to do. What they reached is still theirs to tell." }, nil },  -- voice-batch4-fixed19.md:2055
    { "L", { "marandis", "remained" }, "add", { "Say the names of those still there at the end. Take your time with them." }, nil },  -- voice-batch4-fixed19.md:2056
    { "L", { "marandis", "quiet", "familiarity" }, "add", { "Once you know the colour of dry moss you can find the shade before you feel it." }, nil },  -- voice-batch4-fixed19.md:2057
    { "L", { "marandis", "quiet", "companionship" }, "add", { "Familiar company can walk quietly even on a day the insects won't let you think." }, nil },  -- voice-batch4-fixed19.md:2058
    { "L", { "marandis", "gift" }, "add", { "[P] showed a knack for [SKILL]. It would be good to see what else comes of it." }, nil },  -- voice-batch4-fixed19.md:2059
    { "L", { "marandis", "rem", "comeback" }, "add", { "[BOSS] brought them down [BTIMES]. The company tried again, and [BOSS] fell. Hold both things in mind." }, nil },  -- voice-batch4-fixed19.md:2060
    { "P", { "nara", "deaths", "none" }, "add", { "No one fell. The Earth Mother kept every one of them close today." }, nil },  -- voice-batch4-fixed19.md:2106
    { "P", { "nara", "deaths", "some" }, "add", { "There were deaths. Set the cup down. Speak the names slowly; the Earth Mother hears them too." }, nil },  -- voice-batch4-fixed19.md:2107
    { "P", { "nara", "wipes" }, "add", { "Everybody fell [TIMES]. Let me burn a little sage before you tell the rest." }, nil },  -- voice-batch4-fixed19.md:2108
    { "P", { "nara", "sign" }, "add", { "Walk with the Earth Mother. The bridge ropes are slick after dusk." }, nil },  -- voice-batch4-fixed19.md:2109
    { "P", { "nara", "sign" }, "add", { "The bridge catches the sun late. Walk that way if you are chilled." }, nil },  -- voice-batch4-fixed19.md:2110
    { "P", { "nara", "sign" }, "add", { "Sit by the totem a while longer if the walk back feels too far." }, nil },  -- voice-batch4-fixed19.md:2111
    { "P", { "nara", "dungeon", "Wailing Caverns", "focus" }, "lit", { bosses = { "Cobrahn", "Anacondra", "Pythas", "Serpentis" }, mode = "all" }, nil },  -- voice-batch4-fixed19.md:2112
    { "P", { "nara", "dungeon", "Wailing Caverns", "open" }, "add", { "I put a bowl outside for the first rain. While we wait for it to fill, tell me of your company's time in [D]." }, nil },  -- voice-batch4-fixed19.md:2113
    { "P", { "nara", "dungeon", "Wailing Caverns", "open" }, "add", { "The Barrens can smell of wet clay long after the rain is gone. What word has your company brought from [D]?" }, nil },  -- voice-batch4-fixed19.md:2114
    { "P", { "nara", "dungeon", "Wailing Caverns", "open" }, "add", { "Naralex's trouble has kept many of us awake. Sit here and tell me how your company fared in [D]." }, nil },  -- voice-batch4-fixed19.md:2115
    { "P", { "nara", "dungeon", "Wailing Caverns", "verdict", "good" }, "add", { "All four of the Fang fell. Naralex's dreaming has four fewer thorns in it." }, nil },  -- voice-batch4-fixed19.md:2116
    { "P", { "nara", "dungeon", "Wailing Caverns", "verdict", "progress" }, "add", { "They struck other foes in the caverns. Word of the Fang's four leaders has yet to come." }, nil },  -- voice-batch4-fixed19.md:2117
    { "P", { "nara", "dungeon", "Wailing Caverns", "verdict", "none" }, "add", { "No boss fell. The Fang still walk those caverns, so I keep my vigil." }, nil },  -- voice-batch4-fixed19.md:2118
    { "P", { "nara", "dungeon", "Wailing Caverns", "titles", "good" }, "add", { "A Vigil for the Four" }, nil },  -- voice-batch4-fixed19.md:2119
    { "P", { "nara", "dungeon", "Wailing Caverns", "titles", "progress" }, "add", { "Word from the Caverns" }, nil },  -- voice-batch4-fixed19.md:2120
    { "P", { "nara", "dungeon", "Wailing Caverns", "titles", "none" }, "add", { "The Vigil Holds" }, nil },  -- voice-batch4-fixed19.md:2121
    { "P", { "nara", "dungeon", "Wailing Caverns", "bosses", "Cobrahn" }, "add", { "Lord Cobrahn fell after growing fangs with the gifts of Cenarius" }, nil },  -- voice-batch4-fixed19.md:2122
    { "P", { "nara", "dungeon", "Wailing Caverns", "bosses", "Anacondra" }, "add", { "Lady Anacondra fell, one of the four we speak of here on Elder Rise" }, nil },  -- voice-batch4-fixed19.md:2123
    { "P", { "nara", "dungeon", "Wailing Caverns", "bosses", "Pythas" }, "add", { "Lord Pythas fell, and Hamuul will want that word before anyone" }, nil },  -- voice-batch4-fixed19.md:2124
    { "P", { "nara", "dungeon", "Wailing Caverns", "bosses", "Serpentis" }, "add", { "Lord Serpentis fell, another of the Fang laid low" }, nil },  -- voice-batch4-fixed19.md:2125
    { "P", { "nara", "dungeon", "Wailing Caverns", "bosses", "Kresh" }, "add", { "Kresh fell, an old turtle grown too large in bad water" }, nil },  -- voice-batch4-fixed19.md:2126
    { "P", { "nara", "dungeon", "Wailing Caverns", "bosses", "Skum" }, "add", { "Skum fell, a thunder lizard bred in bad water whom I won't mourn long" }, nil },  -- voice-batch4-fixed19.md:2127
    { "P", { "nara", "dungeon", "Wailing Caverns", "bosses", "Verdan" }, "add", { "Verdan the Everliving fell, one thing in those caverns I've never made peace with" }, nil },  -- voice-batch4-fixed19.md:2128
    { "P", { "nara", "dungeon", "Wailing Caverns", "bosses", "Mutanus" }, "add", { "Mutanus the Devourer fell, the thing that came out of Naralex's nightmare" }, nil },  -- voice-batch4-fixed19.md:2129
    { "P", { "nara", "dungeon", "Wailing Caverns", "verdict", "some" }, "add", { "Some of the Fang's leaders fell. We still have others to ask after." }, nil },  -- voice-batch4-fixed19.md:2130
    { "P", { "nara", "dungeon", "Wailing Caverns", "titles", "some" }, "add", { "Names Still Unspoken" }, nil },  -- voice-batch4-fixed19.md:2131
    { "P", { "nara", "dungeon", "Blackmaw Hold", "focus" }, "lit", { bosses = { "Bleakhoof" }, mode = "all" }, nil },  -- voice-batch4-fixed19.md:2132
    { "P", { "nara", "dungeon", "Blackmaw Hold", "open" }, "add", { "The Blackmaw have troubles within their own halls. Bring me what your company knows of [D]." }, nil },  -- voice-batch4-fixed19.md:2133
    { "P", { "nara", "dungeon", "Blackmaw Hold", "open" }, "add", { "Set the cup in both hands. The chill can stay with a person a long time after a place like [D]." }, nil },  -- voice-batch4-fixed19.md:2134
    { "P", { "nara", "dungeon", "Blackmaw Hold", "open" }, "add", { "Something has gone wrong in the Blackmaw groves. Speak of [D] as you would of somebody's home." }, nil },  -- voice-batch4-fixed19.md:2135
    { "P", { "nara", "dungeon", "Blackmaw Hold", "verdict", "good" }, "add", { "Varrox Bleakhoof fell. There will still be much for the Blackmaw to tend." }, nil },  -- voice-batch4-fixed19.md:2136
    { "P", { "nara", "dungeon", "Blackmaw Hold", "verdict", "progress" }, "add", { "They fought through the hold, though Bleakhoof's name stays with me for another telling." }, nil },  -- voice-batch4-fixed19.md:2137
    { "P", { "nara", "dungeon", "Blackmaw Hold", "verdict", "none" }, "add", { "None of the bosses fell. The Hold is still someone's home, whatever grows sick there." }, nil },  -- voice-batch4-fixed19.md:2138
    { "P", { "nara", "dungeon", "Blackmaw Hold", "titles", "good" }, "add", { "After Bleakhoof" }, nil },  -- voice-batch4-fixed19.md:2139
    { "P", { "nara", "dungeon", "Blackmaw Hold", "titles", "progress" }, "add", { "The Work in the Hold" }, nil },  -- voice-batch4-fixed19.md:2140
    { "P", { "nara", "dungeon", "Blackmaw Hold", "titles", "none" }, "add", { "Word Still Wanted" }, nil },  -- voice-batch4-fixed19.md:2141
    { "P", { "nara", "dungeon", "Blackmaw Hold", "bosses", "Withermaw" }, "add", { "Withermaw fell in the grotto, where the rot had found a dwelling" }, nil },  -- voice-batch4-fixed19.md:2142
    { "P", { "nara", "dungeon", "Blackmaw Hold", "bosses", "Bonesnout" }, "add", { "Bonesnout the Unbroken fell, and the whole of that title belongs in the telling" }, nil },  -- voice-batch4-fixed19.md:2143
    { "P", { "nara", "dungeon", "Blackmaw Hold", "bosses", "Impaan" }, "add", { "Impaan the Imprisoner fell on the Defiled Peak" }, nil },  -- voice-batch4-fixed19.md:2144
    { "P", { "nara", "dungeon", "Blackmaw Hold", "bosses", "Unbound" }, "add", { "the Unbound Spirit fell, wherever a spirit goes after such a thing" }, nil },  -- voice-batch4-fixed19.md:2145
    { "P", { "nara", "dungeon", "Blackmaw Hold", "bosses", "Bloodmane" }, "add", { "Elder Shaman Bloodmane fell, and his people will feel the weight of that news" }, nil },  -- voice-batch4-fixed19.md:2146
    { "P", { "nara", "dungeon", "Blackmaw Hold", "bosses", "Behemoth" }, "add", { "the Blackmaw Behemoth fell within the hold" }, nil },  -- voice-batch4-fixed19.md:2147
    { "P", { "nara", "dungeon", "Blackmaw Hold", "bosses", "Clawbert" }, "add", { "Clawbert fell among the troubles the Blackmaw have had in their home" }, nil },  -- voice-batch4-fixed19.md:2148
    { "P", { "nara", "dungeon", "Blackmaw Hold", "bosses", "Bleakhoof" }, "add", { "Varrox Bleakhoof fell, and I'll wait for those who still live there to speak" }, nil },  -- voice-batch4-fixed19.md:2149
    { "L", { "nara", "idea", "loyalty" }, "add", { "The person who stays after the songs have ended will see who needs help getting home." }, nil },  -- voice-batch4-fixed19.md:2155
    { "L", { "nara", "idea", "conduct" }, "add", { "A practised hand is worth little to me if someone flinches when it comes near." }, nil },  -- voice-batch4-fixed19.md:2156
    { "L", { "nara", "idea", "trustLost" }, "add", { "When a familiar step fails to come, I wake at the hour I used to expect it." }, nil },  -- voice-batch4-fixed19.md:2157
    { "L", { "nara", "idea", "resolve" }, "add", { "Sometimes the work begins again when a person finds the strength to sit up." }, nil },  -- voice-batch4-fixed19.md:2158
    { "L", { "nara", "idea", "remaining" }, "add", { "When there are fewer hands awake at night, each learns the sound of the others breathing." }, nil },  -- voice-batch4-fixed19.md:2159
    { "L", { "nara", "idea", "balance" }, "add", { "There is a place beside a sickbed for a person who knows when to make a joke." }, nil },  -- voice-batch4-fixed19.md:2160
    { "L", { "nara", "idea", "preparation" }, "add", { "Lay out what you need before twilight. It is hard to tell leaves apart in the dark." }, nil },  -- voice-batch4-fixed19.md:2161
    { "L", { "nara", "idea", "lending" }, "add", { "A person who wets the cloth gives something to the person who holds it to the brow." }, nil },  -- voice-batch4-fixed19.md:2162
    { "L", { "nara", "idea", "unfinished" }, "add", { "A hurt can ease enough for sleep before it has healed enough for walking." }, nil },  -- voice-batch4-fixed19.md:2163
    { "L", { "nara", "idea", "endurance" }, "add", { "The longest hour beside a sickbed comes when the birds begin and you know you've been awake all night." }, nil },  -- voice-batch4-fixed19.md:2164
    { "L", { "nara", "idea", "familiarity" }, "add", { "There are houses on the rise I can find by the smell of breakfast." }, nil },  -- voice-batch4-fixed19.md:2165
    { "L", { "nara", "idea", "companionship" }, "add", { "Old friends know when a person wants company badly enough to sit without speaking." }, nil },  -- voice-batch4-fixed19.md:2166
    { "L", { "nara", "idea", "discovery" }, "add", { "I once learned a stranger's gentleness by the way they asked before lifting my arm." }, nil },  -- voice-batch4-fixed19.md:2167
    { "L", { "nara", "idea", "work" }, "add", { "Somebody has to wash the blankets. A cool clean one can feel like a gift." }, nil },  -- voice-batch4-fixed19.md:2168
    { "L", { "nara", "payoff", "loyalty" }, "add", { "They knew how to stand beside their own." }, nil },  -- voice-batch4-fixed19.md:2169
    { "L", { "nara", "payoff", "conduct" }, "add", { "I'd listen to the guild on this. What your own people say can carry a long way." }, nil },  -- voice-batch4-fixed19.md:2170
    { "L", { "nara", "payoff", "trustLost" }, "add", { "When they next meet, even the first greeting may need time." }, nil },  -- voice-batch4-fixed19.md:2171
    { "L", { "nara", "payoff", "resolve" }, "add", { "They tried once more. It takes something of you to begin again when your body remembers the last fall." }, nil },  -- voice-batch4-fixed19.md:2172
    { "L", { "nara", "payoff", "remaining" }, "add", { "Speak of the ones who stayed at their side until the end." }, nil },  -- voice-batch4-fixed19.md:2173
    { "L", { "nara", "payoff", "balance" }, "add", { "That one had more than one kind of help to give." }, nil },  -- voice-batch4-fixed19.md:2174
    { "L", { "nara", "payoff", "preparation" }, "add", { "Some care reaches a person before they've had cause to ask for it." }, nil },  -- voice-batch4-fixed19.md:2175
    { "L", { "nara", "payoff", "lending" }, "add", { "I hope the helper knows what good came of it." }, nil },  -- voice-batch4-fixed19.md:2176
    { "L", { "nara", "payoff", "unfinished" }, "add", { "There is time yet for the rest of the work. Tell this part as it happened." }, nil },  -- voice-batch4-fixed19.md:2177
    { "L", { "nara", "payoff", "endurance" }, "add", { "I hope there was somewhere quiet for them when it was done." }, nil },  -- voice-batch4-fixed19.md:2178
    { "L", { "nara", "payoff", "familiarity" }, "add", { "I can feel how well they know the place from where you pause in the story." }, nil },  -- voice-batch4-fixed19.md:2179
    { "L", { "nara", "payoff", "companionship" }, "add", { "They've learned the small ways old companions make room for each other." }, nil },  -- voice-batch4-fixed19.md:2180
    { "L", { "nara", "payoff", "discovery" }, "add", { "I would remember how we first learned of that stranger." }, nil },  -- voice-batch4-fixed19.md:2181
    { "L", { "nara", "payoff", "work" }, "add", { "There is honour in such work. I would speak of it quietly." }, nil },  -- voice-batch4-fixed19.md:2182
    { "L", { "nara", "interp", "clean" }, "add", { "Nobody died. Give me a breath to be glad of that." }, nil },  -- voice-batch4-fixed19.md:2183
    { "L", { "nara", "interp", "preparation" }, "add", { "Someone thought to have things ready. There's care in that." }, nil },  -- voice-batch4-fixed19.md:2184
    { "L", { "nara", "interp", "ironyHealer" }, "add", { "The healer fell more than once. I would ask after them first, given the chance." }, nil },  -- voice-batch4-fixed19.md:2185
    { "L", { "nara", "interp", "lending" }, "add", { "That help has a person behind it. Say who it was." }, nil },  -- voice-batch4-fixed19.md:2186
    { "L", { "nara", "failing", "Deserter" }, "add", { "The guild called [P] Deserter. Let the charge stay with the people who made it." }, nil },  -- voice-batch4-fixed19.md:2187
    { "L", { "nara", "cons", "departure" }, "add", { "[P] left before the end. Sit with the ones who stayed before you go on." }, nil },  -- voice-batch4-fixed19.md:2188
    { "L", { "nara", "cons", "departureCause" }, "add", { "Those who stayed say losing [P] cost them the finish. This is how they remember it." }, nil },  -- voice-batch4-fixed19.md:2189
    { "L", { "nara", "cons", "unfinished" }, "add", { "There is an unfinished part to this. I would still like to hear what they did." }, nil },  -- voice-batch4-fixed19.md:2190
    { "L", { "nara", "remained" }, "add", { "Tell me who was still there when it ended. I will sit with you through that part." }, nil },  -- voice-batch4-fixed19.md:2191
    { "L", { "nara", "quiet", "familiarity" }, "add", { "A familiar place has sounds you'd miss if you were trying to find your way through it." }, nil },  -- voice-batch4-fixed19.md:2192
    { "L", { "nara", "quiet", "companionship" }, "add", { "Old friends notice the instant a voice grows tired." }, nil },  -- voice-batch4-fixed19.md:2193
    { "L", { "nara", "gift" }, "add", { "[P] showed a knack for [SKILL]. I hope someone close to [P] saw it." }, nil },  -- voice-batch4-fixed19.md:2194
    { "L", { "nara", "rem", "comeback" }, "add", { "They fell to [BOSS] [BTIMES] before [BOSS] fell in turn. A body can remember all those falls beside the victory." }, nil },  -- voice-batch4-fixed19.md:2195
    { "P", { "goretooth", "deaths", "none" }, "add", { "All alive. Take that to the cook fire yourself." }, nil },  -- voice-batch4-fixed19.md:2241
    { "P", { "goretooth", "deaths", "some" }, "add", { "There were deaths. Stand easy, grunt. Report the rest." }, nil },  -- voice-batch4-fixed19.md:2242
    { "P", { "goretooth", "wipes" }, "add", { "The whole force fell [TIMES]. Even a veteran should listen to how a day can go that wrong." }, nil },  -- voice-batch4-fixed19.md:2243
    { "P", { "goretooth", "sign" }, "add", { "Take that bench back against the wall before you go." }, nil },  -- voice-batch4-fixed19.md:2244
    { "P", { "goretooth", "sign" }, "add", { "Use the lee gate. The wind has been throwing sand through the other one." }, nil },  -- voice-batch4-fixed19.md:2245
    { "P", { "goretooth", "sign" }, "add", { "Clear the walk. The relief is due." }, nil },  -- voice-batch4-fixed19.md:2246
    { "P", { "goretooth", "verdict", "good" }, "add", { "All three targets fell. The lower garrison has felt Kargath now." }, nil },  -- voice-batch4-fixed19.md:2247
    { "P", { "goretooth", "verdict", "some" }, "add", { "Some names crossed off. Read the rest out at muster." }, nil },  -- voice-batch4-fixed19.md:2248
    { "P", { "goretooth", "verdict", "progress" }, "add", { "Bosses fell in the lower halls, but not one name off my list." }, nil },  -- voice-batch4-fixed19.md:2249
    { "P", { "goretooth", "verdict", "none" }, "add", { "No bosses down. The list stays on the wall." }, nil },  -- voice-batch4-fixed19.md:2250
    { "P", { "goretooth", "titles", "good" }, "add", { "Kargath's Order Fulfilled" }, nil },  -- voice-batch4-fixed19.md:2251
    { "P", { "goretooth", "titles", "some" }, "add", { "The Unfinished Muster" }, nil },  -- voice-batch4-fixed19.md:2252
    { "P", { "goretooth", "titles", "progress" }, "add", { "Good Kills, Wrong Targets" }, nil },  -- voice-batch4-fixed19.md:2253
    { "P", { "goretooth", "titles", "none" }, "add", { "Orders Still Open" }, nil },  -- voice-batch4-fixed19.md:2254
    { "P", { "goretooth", "bosses", "Vosh" }, "add", { "Shadow Hunter Vosh'gajin fell without my order, and I'll take it anyway" }, nil },  -- voice-batch4-fixed19.md:2255
    { "P", { "goretooth", "bosses", "Smolderweb" }, "add", { "Mother Smolderweb fell, with eggs left to burn" }, nil },  -- voice-batch4-fixed19.md:2256
    { "P", { "goretooth", "bosses", "Urok" }, "add", { "Urok Doomhowl fell as hard as he howled" }, nil },  -- voice-batch4-fixed19.md:2257
    { "P", { "goretooth", "bosses", "Zigris" }, "add", { "Quartermaster Zigris fell, and the Dark Horde can count its own arrows now" }, nil },  -- voice-batch4-fixed19.md:2258
    { "P", { "goretooth", "bosses", "Halycon" }, "add", { "Halycon fell, a worg that ate like a whole squad" }, nil },  -- voice-batch4-fixed19.md:2259
    { "P", { "goretooth", "bosses", "Gizrul" }, "add", { "Gizrul the Slavener fell, and I want that collar" }, nil },  -- voice-batch4-fixed19.md:2260
    { "P", { "goretooth", "dungeon", "Upper Blackrock Spire", "focus" }, "lit", { bosses = { "Rend" }, mode = "all" }, nil },  -- voice-batch4-fixed19.md:2261
    { "P", { "goretooth", "dungeon", "Upper Blackrock Spire", "open" }, "add", { "Throm-ka. Rend Blackhand heads my list in [D]. Report." }, nil },  -- voice-batch4-fixed19.md:2262
    { "P", { "goretooth", "dungeon", "Upper Blackrock Spire", "open" }, "add", { "Look at the soot worked into that old Spire shield. What happened in [D]?" }, nil },  -- voice-batch4-fixed19.md:2263
    { "P", { "goretooth", "dungeon", "Upper Blackrock Spire", "open" }, "add", { "Rend calls himself Warchief up there. How did our people fare in [D]?" }, nil },  -- voice-batch4-fixed19.md:2264
    { "P", { "goretooth", "dungeon", "Upper Blackrock Spire", "verdict", "good" }, "add", { "Rend is dead. The Warchief's order is done, and I'll drink to whoever carried it out." }, nil },  -- voice-batch4-fixed19.md:2265
    { "P", { "goretooth", "dungeon", "Upper Blackrock Spire", "verdict", "progress" }, "add", { "Bosses fell in the upper halls. Rend still holds his throne." }, nil },  -- voice-batch4-fixed19.md:2266
    { "P", { "goretooth", "dungeon", "Upper Blackrock Spire", "verdict", "none" }, "add", { "They brought down no boss. Rend remains my target." }, nil },  -- voice-batch4-fixed19.md:2267
    { "P", { "goretooth", "dungeon", "Upper Blackrock Spire", "titles", "good" }, "add", { "Blackhand Brought Down" }, nil },  -- voice-batch4-fixed19.md:2268
    { "P", { "goretooth", "dungeon", "Upper Blackrock Spire", "titles", "progress" }, "add", { "A Blow Above the Gates" }, nil },  -- voice-batch4-fixed19.md:2269
    { "P", { "goretooth", "dungeon", "Upper Blackrock Spire", "titles", "none" }, "add", { "The Target Stands" }, nil },  -- voice-batch4-fixed19.md:2270
    { "P", { "goretooth", "dungeon", "Upper Blackrock Spire", "bosses", "Emberseer" }, "add", { "Pyroguard Emberseer fell, one fire the upper halls can do without" }, nil },  -- voice-batch4-fixed19.md:2271
    { "P", { "goretooth", "dungeon", "Upper Blackrock Spire", "bosses", "Solakar" }, "add", { "Solakar Flamewreath fell, and the Spire will hatch fewer whelps for it" }, nil },  -- voice-batch4-fixed19.md:2272
    { "P", { "goretooth", "dungeon", "Upper Blackrock Spire", "bosses", "Jed" }, "add", { "Jed Runewatcher fell, one less watcher on their walls" }, nil },  -- voice-batch4-fixed19.md:2273
    { "P", { "goretooth", "dungeon", "Upper Blackrock Spire", "bosses", "Goraluk" }, "add", { "Goraluk Anvilcrack fell, and the Dark Horde can sharpen its own axes now" }, nil },  -- voice-batch4-fixed19.md:2274
    { "P", { "goretooth", "dungeon", "Upper Blackrock Spire", "bosses", "Rend" }, "add", { "Rend Blackhand fell, the one the Kargath watch will ask about first" }, nil },  -- voice-batch4-fixed19.md:2275
    { "P", { "goretooth", "dungeon", "Upper Blackrock Spire", "bosses", "Gyth" }, "add", { "Gyth fell, and Rend had to fight on his own feet" }, nil },  -- voice-batch4-fixed19.md:2276
    { "P", { "goretooth", "dungeon", "Upper Blackrock Spire", "bosses", "Beast" }, "add", { "the Beast fell, and I'd like a look at the chains they kept it on" }, nil },  -- voice-batch4-fixed19.md:2277
    { "P", { "goretooth", "dungeon", "Upper Blackrock Spire", "bosses", "Drakkisath" }, "add", { "General Drakkisath fell, and the black dragonflight will have to do without that command" }, nil },  -- voice-batch4-fixed19.md:2278
    { "L", { "goretooth", "idea", "loyalty" }, "add", { "At Kargath I watch who stays to tighten the next grunt's harness after their own is fitted." }, nil },  -- voice-batch4-fixed19.md:2284
    { "L", { "goretooth", "idea", "conduct" }, "add", { "I've seen a peon salute so smartly you'd miss what the others were saying about him." }, nil },  -- voice-batch4-fixed19.md:2285
    { "L", { "goretooth", "idea", "trustLost" }, "add", { "When a scout breaks my trust, I send someone else to look at the ground." }, nil },  -- voice-batch4-fixed19.md:2286
    { "L", { "goretooth", "idea", "resolve" }, "add", { "A drill can go wrong before the first rank moves. That's when you start it over." }, nil },  -- voice-batch4-fixed19.md:2287
    { "L", { "goretooth", "idea", "remaining" }, "add", { "Pull a peg out of a shelter and the canvas tugs hard on the ones still driven." }, nil },  -- voice-batch4-fixed19.md:2288
    { "L", { "goretooth", "idea", "balance" }, "add", { "I want a warrior who can feed a wolf and ride it too." }, nil },  -- voice-batch4-fixed19.md:2289
    { "L", { "goretooth", "idea", "preparation" }, "add", { "Check the buckle under the strap. That's the one you won't be able to reach in a hurry." }, nil },  -- voice-batch4-fixed19.md:2290
    { "L", { "goretooth", "idea", "lending" }, "add", { "A shield carried to the line is help, even if somebody else's arm goes through it." }, nil },  -- voice-batch4-fixed19.md:2291
    { "L", { "goretooth", "idea", "unfinished" }, "add", { "A task can outlast the day's march. I keep it where I'll see it at dawn." }, nil },  -- voice-batch4-fixed19.md:2292
    { "L", { "goretooth", "idea", "endurance" }, "add", { "In the Badlands the sun is still on your neck when your spare water is gone." }, nil },  -- voice-batch4-fixed19.md:2293
    { "L", { "goretooth", "idea", "familiarity" }, "add", { "A veteran sees the heel coming loose on the boot ahead." }, nil },  -- voice-batch4-fixed19.md:2294
    { "L", { "goretooth", "idea", "companionship" }, "add", { "Some pairs can dress a rank by the scrape of the other one's greave." }, nil },  -- voice-batch4-fixed19.md:2295
    { "L", { "goretooth", "idea", "discovery" }, "add", { "A new face may have learned a drill you never saw taught." }, nil },  -- voice-batch4-fixed19.md:2296
    { "L", { "goretooth", "idea", "work" }, "add", { "At noon on the Kargath wall you can smell the oil in the hinges." }, nil },  -- voice-batch4-fixed19.md:2297
    { "L", { "goretooth", "payoff", "loyalty" }, "add", { "Put these ones in the same squad again." }, nil },  -- voice-batch4-fixed19.md:2298
    { "L", { "goretooth", "payoff", "conduct" }, "add", { "The guild marched beside them. On conduct, their say outranks mine." }, nil },  -- voice-batch4-fixed19.md:2299
    { "L", { "goretooth", "payoff", "trustLost" }, "add", { "Next time they form up, expect more elbow room between them." }, nil },  -- voice-batch4-fixed19.md:2300
    { "L", { "goretooth", "payoff", "resolve" }, "add", { "They made another attempt. Start there with the new hands." }, nil },  -- voice-batch4-fixed19.md:2301
    { "L", { "goretooth", "payoff", "remaining" }, "add", { "Who lasted to the finish? Step forward if you know." }, nil },  -- voice-batch4-fixed19.md:2302
    { "L", { "goretooth", "payoff", "balance" }, "add", { "That one could train a replacement at both jobs." }, nil },  -- voice-batch4-fixed19.md:2303
    { "L", { "goretooth", "payoff", "preparation" }, "add", { "Someone had the kit ready when it counted. Show the rest what was in it." }, nil },  -- voice-batch4-fixed19.md:2304
    { "L", { "goretooth", "payoff", "lending" }, "add", { "Name who brought the help. Then praise the kill." }, nil },  -- voice-batch4-fixed19.md:2305
    { "L", { "goretooth", "payoff", "unfinished" }, "add", { "What's left, they finish next time. Dismissed." }, nil },  -- voice-batch4-fixed19.md:2306
    { "L", { "goretooth", "payoff", "endurance" }, "add", { "There's a point in a long drill where you can see whose knees have started to shake." }, nil },  -- voice-batch4-fixed19.md:2307
    { "L", { "goretooth", "payoff", "familiarity" }, "add", { "They've done it often enough that a nod will do." }, nil },  -- voice-batch4-fixed19.md:2308
    { "L", { "goretooth", "payoff", "companionship" }, "add", { "Those two can share a watch. Let them sort out the hours." }, nil },  -- voice-batch4-fixed19.md:2309
    { "L", { "goretooth", "payoff", "discovery" }, "add", { "Remember that recruit. Find out what else they know." }, nil },  -- voice-batch4-fixed19.md:2310
    { "L", { "goretooth", "payoff", "work" }, "add", { "Make the recruits do that until it looks ordinary." }, nil },  -- voice-batch4-fixed19.md:2311
    { "L", { "goretooth", "interp", "clean" }, "add", { "No deaths. Bring me that result at every muster." }, nil },  -- voice-batch4-fixed19.md:2312
    { "L", { "goretooth", "interp", "preparation" }, "add", { "Who thought ahead? Put that soldier in charge of the next inspection." }, nil },  -- voice-batch4-fixed19.md:2313
    { "L", { "goretooth", "interp", "ironyHealer" }, "add", { "The healer went down more than once. Ask what it was like to keep working after that." }, nil },  -- voice-batch4-fixed19.md:2314
    { "L", { "goretooth", "interp", "lending" }, "add", { "That help deserves a nod in front of the rank." }, nil },  -- voice-batch4-fixed19.md:2315
    { "L", { "goretooth", "failing", "Deserter" }, "add", { "The guild calls [P] a Deserter. In my day that word meant the stockade." }, nil },  -- voice-batch4-fixed19.md:2316
    { "L", { "goretooth", "cons", "departure" }, "add", { "[P] left before the end. Go on from the break in the line." }, nil },  -- voice-batch4-fixed19.md:2317
    { "L", { "goretooth", "cons", "departureCause" }, "add", { "Back at the palisade, the others said [P]'s leaving cost them the finish." }, nil },  -- voice-batch4-fixed19.md:2318
    { "L", { "goretooth", "cons", "unfinished" }, "add", { "Start with what they got done." }, nil },  -- voice-batch4-fixed19.md:2319
    { "L", { "goretooth", "remained" }, "add", { "Who was still standing with them at the end?" }, nil },  -- voice-batch4-fixed19.md:2320
    { "L", { "goretooth", "quiet", "familiarity" }, "add", { "A sentry who walks the same wall every night knows when a stone has moved." }, nil },  -- voice-batch4-fixed19.md:2321
    { "L", { "goretooth", "quiet", "companionship" }, "add", { "Old comrades know who will take the drafty side of the shelter." }, nil },  -- voice-batch4-fixed19.md:2322
    { "L", { "goretooth", "gift" }, "add", { "I would put [P] where the recruits can see how [SKILL] is done." }, nil },  -- voice-batch4-fixed19.md:2323
    { "L", { "goretooth", "rem", "comeback" }, "add", { "[BOSS] broke their line [BTIMES]. They re-formed, and [BOSS] fell." }, nil },  -- voice-batch4-fixed19.md:2324
    { "P", { "neeru", "deaths", "some" }, "swap", { "[DEATHS], sadly. The chasm is unkind to everyone, prepared or otherwise." }, { "a dangerous place for the unprepared" } },  -- voice-batch4-fixed19.md:2371
    { "P", { "neeru", "bosses", "Taragaman" }, "drop", {  }, { "the demon the Warchief most wished removed" } },  -- voice-batch4-fixed19.md:2372
    { "P", { "nogg", "open" }, "swap", { "I can repair a machine. A whole city? I haven't quite got the parts. [COUNT] went into [D]." }, { "I can repair a machine. A whole city? Well," } },  -- voice-batch4-fixed19.md:2373
    { "S", { "cynic", "turn", "departure" }, "swap", { "Then [P] left. Give me the rest of the company's story." }, { "Desertion, they said" } },  -- voice-batch4-fixed19.md:2374
    { "S", { "cynic", "cons", "departure" }, "swap", { "[HE] made very sure nobody would find out", "Would they have finished with [P]? There is no account of that expedition." }, { "made very sure nobody would find out" } },  -- voice-batch4-fixed19.md:2375
    { "S", { "cynic", "idea", "balance" }, "swap", { "Two useful talents in one adventurer. How convenient for the company." }, { "Oh, a shaman who can do two things" } },  -- voice-batch4-fixed19.md:2376
    { "S", { "cynic", "idea", "unfinished" }, "swap", { "most of the way", "Some of the work got done. The rest is still quite available." }, { "They went most of the way" } },  -- voice-batch4-fixed19.md:2377
    { "S", { "cynic", "payoff", "unfinished" }, "swap", { "There is still an ending to be had. We needn't invent it this evening." }, { "They will go back, of course" } },  -- voice-batch4-fixed19.md:2378
    { "S", { "cynic", "sat", "tank" }, "swap", { "[T] took the brunt. I would much rather tell that part than do it." }, { "Some people simply enjoy being hit" } },  -- voice-batch4-fixed19.md:2379
    { "S", { "cynic", "turn", "leaving" }, "swap", { "[P] left before the end. I am sure someone will have an explanation. It needn't be us." }, { "I am assured it was necessary" } },  -- voice-batch4-fixed19.md:2380
    { "S", { "cynic", "interp", "companions" }, "swap", { "They had worked together before. That does save time." }, { "They trusted one another implicitly" } },  -- voice-batch4-fixed19.md:2381
    { "S", { "cynic", "interp", "lending" }, "swap", { "[W] gave [U] strength to spend. The arrangement has its merits." }, { "asked for no public reward" } },  -- voice-batch4-fixed19.md:2382
    { "S", { "cynic", "interp", "strangers" }, "swap", { "They had little history together. It makes every kindness in the telling worth hearing." }, { "Strangers became friends" } },  -- voice-batch4-fixed19.md:2383
    { "S", { "cynic", "open", "character", "tank" }, "swap", { "[C] stood where the blows landed. It seems to have been a busy place to stand." }, { "offered to meet every blade first" } },  -- voice-batch4-fixed19.md:2384
    { "S", { "cynic", "payoff", "companionship" }, "swap", { "An old company can come through a great deal together. It is a pleasure to hear the particulars." }, { "They came home still fond of one another" } },  -- voice-batch4-fixed19.md:2385
    { "S", { "cynic", "rel", "complement", "tankHealer" }, "swap", { "[T] bore the danger. [H] tended the hurt. I commend anyone willing to do either." }, { "both are expected to do it again", "volunteered for the blows" } },  -- voice-batch4-fixed19.md:2386
    { "S", { "tranrek", "turn", "departure" }, "swap", { "Then [P] left. The rest is the company's business." }, { "The company's judgment was desertion" } },  -- voice-batch4-fixed19.md:2387
    { "S", { "tranrek", "interp", "ironyHealer" }, "swap", { "The healer fell more than once. That's one part of the account I'd read twice." }, { "kept everyone else's costs down" } },  -- voice-batch4-fixed19.md:2388
    { "S", { "tranrek", "turn", "leaving" }, "swap", { "[P] left before settlement. Let's follow the remaining partners." }, { "had to leave before settlement" } },  -- voice-batch4-fixed19.md:2389
    { "P", { "nara", "dungeon", "Wailing Caverns", "verdict", "good" }, "swap", { "The four leaders of the Fang have fallen. The Barrens has time yet to show us what that means." }, { "All four leaders of the Fang have fallen." } },  -- voice-batch4-fixed19.md:2398
    { "P", { "nara", "dungeon", "Wailing Caverns", "verdict", "some" }, "swap", { "Some of the leaders of the Fang fell. Of the rest, I have still to ask." }, { "Some of the Fang's leaders fell. Not all." } },  -- voice-batch4-fixed19.md:2399
    { "P", { "nara", "dungeon", "Wailing Caverns", "verdict", "none" }, "swap", { "Nothing fell in the caverns. I will keep the vigil here." }, { "The Fang's leaders still dream their twisted dream." } },  -- voice-batch4-fixed19.md:2400
    { "P", { "nara", "dungeon", "Wailing Caverns", "bosses", "Serpentis" }, "swap", { "Lord Serpentis fell, one of the druids I have long waited for word of" }, { "Lord Serpentis dreamed no more" } },  -- voice-batch4-fixed19.md:2401
    { "P", { "nara", "dungeon", "Wailing Caverns", "bosses", "Anacondra" }, "swap", { "Lady Anacondra fell, her name still spoken with the others on Elder Rise" }, { "Lady Anacondra, first among them" } },  -- voice-batch4-fixed19.md:2402
    { "P", { "nara", "dungeon", "Blackmaw Hold", "verdict", "good" }, "swap", { "Varrox Bleakhoof has fallen. I would like to hear from the people of the hold when they have something to say." }, { "The hold's last guardian has fallen." } },  -- voice-batch4-fixed19.md:2403
    { "P", { "nara", "deaths", "none" }, "swap", { "Not one of them fell. I am glad to hear it said so plainly." }, { "Not one of them fell. Even in that place, something watched over them." } },  -- voice-batch4-fixed19.md:2404
    { "P", { "nara", "deaths", "some" }, "swap", { "The company suffered [DEATHS]. Give me a moment with that." }, { "[DEATHS] among them. Every one is felt, by me if by no one else." } },  -- voice-batch4-fixed19.md:2405
    { "P", { "magni", "dungeon", "Blackrock Depths", "focus" }, "lit", { bosses = { "Thaurissan" }, mode = "all" }, nil },  -- notes: focus
    { "P", { "magni", "dungeon", "Hall of Thanes", "focus" }, "lit", { bosses = { "Durgen" }, mode = "all" }, nil },  -- notes: focus
    { "P", { "shaw", "dungeon", "Alcaz Prison", "focus" }, "lit", { bosses = { { "Blazeroar", "Zarla" } }, mode = "all" }, nil },  -- notes: focus
    { "P", { "eitrigg", "dungeon", "Alcaz Prison", "focus" }, "lit", { bosses = { { "Blazeroar", "Zarla" } }, mode = "all" }, nil },  -- notes: focus
    { "P", { "eitrigg", "dungeon", "Lower Blackrock Spire", "focus" }, "lit", { bosses = { "Wyrmthalak" }, mode = "all" }, nil },  -- notes: focus
    { "P", { "mekkatorque", "dungeon", "Gnomeregan", "focus" }, "lit", { bosses = { "Thermaplugg" }, mode = "all" }, nil },  -- notes: focus
    { "P", { "benedictus", "dungeon", "Razorfen Downs", "focus" }, "lit", { bosses = { "Amnennar" }, mode = "all" }, nil },  -- notes: focus
    { "P", { "faranell", "dungeon", "Ruins of Lordaeron", "focus" }, "lit", { bosses = { "Baron" }, mode = "all" }, nil },  -- notes: focus
    { "L", { "magni", "approach" }, "lit", { reflective = 2, character = 2, contrast = 2, outcome = 1.5, historical = 1 }, nil },  -- notes: suggested weights
    { "L", { "magni", "forms" }, "lit", { tale = 3, portrait = 1, lament = 1, chronicle = 1 }, nil },  -- notes: suggested weights
    { "L", { "magni", "themes" }, "lit", { strength = 1.4, resolve = 1.3, abandonment = 1.1 }, nil },  -- notes: suggested weights
    { "L", { "varimathras", "approach" }, "lit", { contrast = 3, character = 2, outcome = 1.5, reflective = 1, historical = 0.5 }, nil },  -- notes: suggested weights
    { "L", { "varimathras", "forms" }, "lit", { portrait = 2, tale = 2, chronicle = 1 }, nil },  -- notes: suggested weights
    { "L", { "varimathras", "themes" }, "lit", { abandonment = 1.5, strength = 1.3, resolve = 1.1 }, nil },  -- notes: suggested weights
    { "L", { "shaw", "approach" }, "lit", { outcome = 3, character = 2, historical = 1.5, contrast = 1, reflective = 0.5 }, nil },  -- notes: suggested weights
    { "L", { "shaw", "forms" }, "lit", { chronicle = 3, military = 2, portrait = 1 }, nil },  -- notes: suggested weights
    { "L", { "shaw", "themes" }, "lit", { efficiency = 1.5, preparation = 1.3, resolve = 1.1 }, nil },  -- notes: suggested weights
    { "L", { "mekkatorque", "approach" }, "lit", { character = 3, reflective = 2, contrast = 1.5, outcome = 1, historical = 1 }, nil },  -- notes: suggested weights
    { "L", { "mekkatorque", "forms" }, "lit", { tale = 3, portrait = 2, lament = 0.5 }, nil },  -- notes: suggested weights
    { "L", { "mekkatorque", "themes" }, "lit", { preparation = 1.5, resolve = 1.3, efficiency = 1.1 }, nil },  -- notes: suggested weights
    { "P", { "thrall", "open" }, "set", { "Leave the door ajar. Let the wind in while I speak of those that went into [D].", "I have the map beneath my hand. Put your finger on [D]. That is where our people went.", "I have heard the tread of armor outside this hall all morning. Let us speak now of the boots that went into [D]." }, nil },  -- Thrall notes: generic open is the three new openings
    { "P", { "thrall", "dungeon", "Ragefire Chasm", "open" }, "add", { "There are enemies who march at our gates, and enemies who hide beneath our feet. [COUNT] went into [D] to face the second kind." }, nil },  -- Thrall notes: base opening moved to Ragefire
    { "P", { "thrall", "verdict", "good" }, "swap", { "The company finished its work in [D]. I would thank them here at the Hold." }, { "The threat was ended through the work" } },  -- Thrall notes: bank verdict.good
    { "P", { "thrall", "sign" }, "drop", {  }, { "The Horde is stronger for this day. Remember it." } },  -- Thrall notes: sign-off removed
    { "P", { "gryshka", "verdict", "good" }, "drop", {  }, { "I'd rather serve a victory supper" } },  -- Gryshka notes: bank victory-supper verdict
    { "P", { "varimathras", "deaths", "some" }, "drop", {  }, { "You lost [DEATHS] to zealots" } },  -- Varimathras: replaced by 'You took [DEATHS] from zealots'
    { "P", { "faranell", "deaths", "some" }, "drop", {  }, { "Most of my subjects only die once" } },  -- Faranell notes: deaths.some replaced
    { "P", { "goretooth", "wipes" }, "drop", {  }, { "Defeat offered them [N] chances" } },  -- carry-forward: Goretooth wipe
    { "P", { "goretooth", "verdict", "good" }, "swap", { "Omokk, Voone and Wyrmthalak fell. They went in for honor or oblivion. They will not be forgotten. That is all." }, { "Omokk, Voone and Wyrmthalak are dead" } },  -- carry-forward: Goretooth Lower verdict
    { "P", { "eitrigg", "deaths", "none" }, "gate", {  }, { "All [COUNT] came back" } },  -- carry-forward: Eitrigg all-returned gated
    { "P", { "shaw", "dungeon", "Alcaz Prison", "bosses", "Zarla" }, "add", { "Zarla Ober fell, and she was no human jailer at the end" }, nil },  -- boss-name-check.md: Zarla alias
    { "P", { "eitrigg", "dungeon", "Alcaz Prison", "bosses", "Zarla" }, "add", { "Zarla Ober fell; now someone can search the cells" }, nil },  -- boss-name-check.md: Zarla alias
}

TS.FULL_VOICES = { "thrall", "magni", "varimathras", "shaw", "eitrigg", "mekkatorque", "allison", "gryshka", "benedictus", "faranell", "gryan", "valorfist", "neeru", "nogg", "brohann", "magellas", "marandis", "nara", "goretooth" }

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
-- a departure is not called desertion outside the Deserter vote (voice-batch2e.md notes, Goretooth carry-forward)
local DEPARTURE = { kinweelay = "Then [P] left before the end.", goretooth = "Then [P] left before the end." }
local function fixDeparture(key, own)
    local dep = DEPARTURE[key]
    if dep and own.turn and own.turn.departure then
        local keep = {}
        for _, x in ipairs(own.turn.departure) do if not x:lower():find("desert") then keep[#keep + 1] = x end end
        keep[#keep + 1] = dep
        own.turn.departure = keep
    end
end
-- shared libraries get keys of their own before any narrator copy exists
local SHARED_AS = { gryshka = "tavern", eitrigg = "veteran", neeru = "cynic" }
-- narrators that already read a library under their own key keep its short tellings in their copy
local OWNS_SHORT = { gryshka = true, allison = true, eitrigg = true, neeru = true, thrall = true }

local function bankLines()
    local set = {}
    for _, e in ipairs(TS.BANK_ADDITIONS or {}) do for _, x in ipairs(e[2] or {}) do set[x] = true end end
    return set
end
TS.newVoiceMisses = {}
local function applyOp(rootT, e, BANK)
    local parts, op, val, match = e[2], e[3], e[4], e[5]
    local node = rootT
    for i = 1, #parts - 1 do
        if type(node[parts[i]]) ~= "table" then node[parts[i]] = {} end
        node = node[parts[i]]
    end
    local k = parts[#parts]
    if op == "lit" or op == "set" then node[k] = copy(val) return end
    local cur = node[k]
    if type(cur) == "string" then cur = { cur } end
    cur = cur or {}
    local list, hits = {}, 0
    for _, x in ipairs(cur) do
        local drop = false
        if op == "replace" then
            drop = not BANK[x]
        elseif op == "swap" or op == "drop" then
            for _, m in ipairs(match) do
                if (m == "*BANK*" and BANK[x]) or (m ~= "*BANK*" and x:find(m, 1, true)) then drop = true end
            end
        elseif op == "gate" and not x:find("^!req:") then
            for _, m in ipairs(match) do if x:find(m, 1, true) then x = "!req:noleaver " .. x; hits = hits + 1 break end end
        end
        if drop then hits = hits + 1 else list[#list + 1] = x end
    end
    if (op == "swap" or op == "drop" or op == "gate") and hits == 0 then
        TS.newVoiceMisses[#TS.newVoiceMisses + 1] = e[1] .. "." .. table.concat(parts, ".") .. " " .. op
    end
    if op ~= "drop" and op ~= "gate" then
        local have = {}
        for _, x in ipairs(list) do have[x] = true end
        for _, x in ipairs(val) do if not have[x] then list[#list + 1] = x; have[x] = true end end
    end
    node[k] = list
end

function TS:ApplyNewVoices()
    if TS.newVoicesApplied then return end
    TS.newVoicesApplied = true
    local BANK = bankLines()
    -- 1. the shared libraries get their own keys; voices that borrowed them read them there
    for owner, shared in pairs(SHARED_AS) do
        if C.lib[owner] and not C.lib[shared] then C.lib[shared] = C.lib[owner] end
    end
    for voice, libKey in pairs(C.voiceLib) do if SHARED_AS[libKey] then C.voiceLib[voice] = SHARED_AS[libKey] end end
    for _, pool in pairs(TS.IDENTITY or {}) do
        if type(pool) == "table" and pool.default ~= nil then
            for owner, shared in pairs(SHARED_AS) do if pool[owner] ~= nil and pool[shared] == nil then pool[shared] = pool[owner] end end
        end
    end
    -- 2. truth fixes on the shared libraries, before anyone copies them
    for _, e in ipairs(TS.VOICE_OPS) do
        if e[1] == "S" and C.lib[e[2][1]] then applyOp(C.lib, e, BANK) end
    end
    -- 3. own libraries
    local function install(key, v)
        local n = TS.NARRATORS and TS.NARRATORS[key]
        local base = SHARED_AS[key] or (key == "allison" and "tavern") or (n and C.voiceLib[n.voice or ""]) or "tavern"
        local own
        if key == "thrall" and C.lib.thrall then
            own = C.lib.thrall
        else
            own = copy(C.lib[base] or {})
            if not OWNS_SHORT[key] then own.short = nil end
        end
        if v then add(own, v.lib) end
        fixDeparture(key, own)
        C.lib[key] = own
        for _, pool in pairs(TS.IDENTITY or {}) do
            if type(pool) == "table" and pool.default ~= nil and pool[base] ~= nil and pool[key] == nil then pool[key] = pool[base] end
        end
    end
    for key, v in pairs(TS.NEW_VOICES) do
        local P = TS.PROFILES[key] or {}
        TS.PROFILES[key] = P
        P.pending = nil
        add(P, v.profile)
        install(key, v)
    end
    for _, key in ipairs(TS.FULL_VOICES) do
        TS.PROFILES[key] = TS.PROFILES[key] or {}
        install(key, nil)
    end
    for _, e in ipairs(TS.VOICE_OPS) do
        if e[1] == "P" then applyOp(TS.PROFILES, e, BANK)
        elseif e[1] == "L" and C.lib[e[2][1]] then applyOp(C.lib, e, BANK) end
    end
    -- Goretooth's copy: the retired medic-first line never comes back through a copy
    local g = C.lib.goretooth
    if g and g.interp and g.interp.ironyHealer then
        local keep = {}
        for _, x in ipairs(g.interp.ironyHealer) do if x ~= "The medic falls first. Always has." then keep[#keep + 1] = x end end
        g.interp.ironyHealer = keep
    end
    -- Rageroar is a Timbermaw furbolg (user, 2026-12-17): lines his copy inherited from the borrowed library that
    -- speak of boots, humans or children are left out of it (the borrowed library keeps them)
    local function scrub(t)
        for k, v in pairs(t) do
            if type(v) == "table" and v[1] ~= nil then
                local keep = {}
                for _, x in ipairs(v) do
                    local l = " " .. x:lower():gsub("[^%a]", " ") .. " "
                    if not (l:find(" boots? ") or l:find(" humans? ") or l:find(" child ") or l:find(" children ")) then keep[#keep + 1] = x end
                end
                if #keep > 0 then t[k] = keep end
            elseif type(v) == "table" then scrub(v) end
        end
    end
    if C.lib.rageroar then scrub(C.lib.rageroar) end
    -- 4. aliases: Thrall in Ragefire reads Thrall's library; Magni in the Hall of Thanes is Magni
    C.lib.thrallRFC = C.lib.thrall
    local N = TS.NARRATORS or {}
    if N.magniThanes then N.magniThanes.profile = "magni" end
    if C.lib.magni then C.lib.magniThanes = C.lib.magni end
    local SV = C.shortVoices
    if SV and SV.magni and not SV.magniThanes then SV.magniThanes = SV.magni end
end
TS:ApplyNewVoices()
