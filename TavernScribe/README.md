# TavernScribe

Tales of your adventures, collectible award cards, and a memory for the people you meet.
A GuildWorks companion that also works on its own. It never changes GuildWorks or its data.

## Install
Put the `TavernScribe` folder in `World of Warcraft\_forever_\Interface\AddOns`. GuildWorks is not required.

## What it does
- **Tales.** Every dungeon or raid run becomes a story. Before writing, the scribe decides what the run was about
  (a comeback, a departure, a hybrid's two sides, preparation, the wind one shaman lent, a quiet day among friends,
  familiar ground...), how to open it (through a person, the outcome, the narrator's own idea, history, a contrast,
  or across a tavern table), and its form (tale, anecdote, military account, portrait, fellowship, chronicle, lament,
  tragedy, cautionary tale, satire). Passages relate deeds to each other, the ending returns to the opening, and an
  editor reads each sentence before it's kept. Quiet runs get quiet stories; nothing is exaggerated or invented.
  Every Another Telling (a chosen player, pair, card, vote, length, tone, form or narrator) goes through the same
  composer and changes the focus of the tale, not just its words. Cards appear as deeds, never as card names.
  Players are "he" or "she" as their character is, and "they" when it isn't known. A run with little recorded
  stays modest the whole way through. Narrators keep their own rhythm (Eitrigg speaks in clipped sentences).
  Every telling has a center: a player's telling is about who they were to the company, a card's about the deed,
  a vote's about the guild's word, a hybrid's about how the two roles worked together. A big shared moment (a
  comeback, a departure) is told once, and in a focused telling through what it meant for that person.
  See DESIGN.md for the principles.
- **Guild tales** need a guild run (3+ of 5, half a raid) and are shared with guildmates who use TavernScribe.
  **Your own tales** (solo, or groups that aren't guild runs) stay with you.
- **Cards.** Award cards in WoW item colors, with class versions and the occasional Shiny. Kill medals, secret
  combination cards, dungeon cards, cards for running together, and Walking Pharmacy for coming prepared.
  How good a result has to be for each rarity is a secret: a new level is discovered when its color appears.
  A tale's card strip favors first discoveries, new tiers, real personal bests, Epic and Legendary cards and
  companions with no card yet; routine cards give way first. A tale shows what's new (a First Discovery, a New Tier, a New Personal Best); a card shown in your last few runs
  with nothing new about it is recorded in your history but rests. The collection is an album: one card per family
  (every rung and rarity together), filters for Class / Combat / Company / Curiosities, rarity and Shiny, and
  beside it the chosen card's history: a large card, its five rarities, and every award (click one to see it).
  Cards measured an older way (Windfury before 0.35, which only saw totems dropped before the pull) are kept as Legacy.
  Windfury is credited to the shaman seen giving it, before or right after each fight; when nobody was seen and only
  one shaman was there, it's inferred and the card says how much was seen and how much inferred. Every run is also
  checked against the meter's whole session, so a fight that slipped by isn't lost.
  Turn a card over for its evidence: who the Windfury came through (in class colors, with bars), the spells
  interrupted, healing and damage by spell, potions used, the company that won a comeback.
- **Pug votes.** After every run, guild group or a group of strangers (even with no guild), you can vote on
  everyone from outside your guild who took part (someone in the group with no recorded part isn't asked about
  unless you include them; Exclude from Voting excuses anyone, and is never a ballot). Vote names follow the
  spec, and a hybrid's own name (Spiritfang, Dawnshield, Moonclaw...: each tree has a root, joined in a fixed order): one pick per row of praise, neutral or warning (Bulwark, Saint, Champion, Pillar,
  Kindred, Reckless, Slowfoot...), as many rows as you like, plus the serious ones (Ninja, Troll, Deserter, Venomous),
  which only count when every voter picked one. Votes go to your guild, never to the group: nothing is ever sent to the pug.
- **Tellings.** Every run keeps its First Telling (what happened, written once and never changed). With guild votes it
  also gets the Company's Account, which follows the votes for a day and is then kept. **Another Telling** tells it again:
  pick the narrator, whose story it is, a card or vote to tell it through, the theme, the form, the spirit (solemn or
  light) and the length, or let the scribe surprise you. Keep the ones you like, mark favorites, discard the rest.
  Serious verdicts shape the tale: someone the guild judged a Deserter, Ninja, Troll or Venomous can become the subject
  of a cautionary tale now and then (more often when their conduct mattered); otherwise their skill is acknowledged
  once, against their conduct. A departure is told as recorded, and as ending the run only when you tick "Their
  leaving ended the run" when voting. Classes, specs and hybrids get their own voices, and a hybrid's
  versatility is praised only when the run's numbers show both sides.
- **Memory.** Remembered players show in tooltips and you're told (only you) when one joins your group, with a
  heading that fits your history (A Familiar Face, The Road Continues, Bound by the Banner, A Legend Returns...).
  Three or more at once become The Company Assembled, naming the Unwritten Names the record doesn't know yet.
- **Roads Shared.** Outside dungeons TavernScribe remembers time grouped nearby and the zones it was spent in,
  quests turned in together, and battlegrounds with the people you queued with (and adventurers you already
  remember): which one, victory or defeat, and their scoreboard. Kept on your computer, never sent anywhere.
  If a pug installs TavernScribe later, they receive the cards the guild kept for them.

## New in 0.40
- Your Private Journal: dated entries about an adventurer, with Add, Edit and Delete. Kept on your computer only:
  never sent, never shared, never told in tales. An old note is kept as "an earlier note".
- The Company's Testimony: up to 500 characters with your ballot to explain it (praise, criticism or both). It goes
  where your ballot goes (guild members who run TavernScribe; never the group or the adventurer), can be edited or
  retracted while voting is open, and is not a vote. Shown on the adventurer's profile, by expedition.
- Tales introduce each companion once and then build on them; race, spec and role are woven into what people did.
- Cleansing and offensive dispels are fully separate cards; effects not yet catalogued count toward neither.
- Card backs show ability breakdowns, gear obtained (and whether it was put on), deaths by encounter, the
  chain's own company, and only the repair bill that belongs to the expedition. New Threads now counts gear obtained
  in the run, not gear swapped from bags; older New Threads cards are Legacy.

## New in 0.39
- Richer standard tales again: the road through the dungeon, its lore, everyone's part, level-ups and repairs.
- Full-run tracking survives a meter reset, so long runs are counted from start to finish.
- Clickable tale notices; First Telling, Company's Account and Other Tellings are tabs in the window.
- Separate cards for cleansing the company and stripping the enemy's magic, and one for doing both.

## Commands
- `/ts` opens the window (Tales, Cards, Adventurers, Options)
- `/ts meters` checks what combat information this game client gives addons (run it in a dungeon)
- `/ts hybrid 8 60` sets how many points (and what share of the main tree) make a hybrid; `/ts pbmin 5` how far past
  the last celebrated personal best a routine card must go to be shown again; `/ts names` checks the naming catalogue
- `/ts errors` lists stored errors with date, time and addon version (this login's marked *); `/ts errors session`
  shows only errors since you logged in; `/ts errors clear` empties the history
- `/ts dispels` lists removed effects not yet in the dispel catalogue (they count toward no card); copy it to me
  to classify them
- `/ts status` shows the current run and what has been recorded outside dungeons, `/ts end` finishes the current tale now (and a paused one)
- Leaving an unfinished dungeon pauses its tale: come back within 30 minutes with your companions and it carries on
  (or you're asked: Resume Expedition / Begin Another Tale; after 30 minutes you're always asked, and after two
  hours it's told). "A Tale Yet Untold" asks how a paused tale ends (never in combat). `/ts pause` pauses the current
  tale without asking; `/ts resume` carries a paused tale on by hand.
- Guild runs with other TavernScribe users get one shared tale, sealed once the company has voted or skipped (or 15
  minutes after the run). Votes after the seal stay on your computer and only colour your own retellings.
- `/ts recon` explains each run's numbers against the damage meter (`/ts recon detail` for more): how many fights
  were captured, waiting or missing, and how sure each number is
- `/ts repair` shows what the 0.40 tracking fault got wrong and what would be corrected (nothing changes);
  `/ts repair apply` makes those corrections; `/ts repair undo` puts the originals back

## Known limits in 0.1
- Damage, healing, damage taken, interrupts, potions, big pulls and chain pulls come from Blizzard's built-in damage meter (the combat log is closed to addons). Personal killing-blow streaks and Lava, Gravity and Collateral Damage are off for now.
- Other players' specs come from their TavernScribe or from inspecting; otherwise the tale uses their class.
