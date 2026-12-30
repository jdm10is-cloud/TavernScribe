# Changelog

## 0.45.20 (join notices for pugs only, Onyxia boss/trash cards, Wailing Caverns retellings)
- **Guildmates get no join notice of any kind** while "Include guildmates" is off (the default): no A Familiar Face, An Old Companion Returns, A Legend Returns, A Complicated History or A Word of Caution, and no place among the Unwritten Names. A guildmate is anyone on the guild roster, or whose guild the game sent and matches mine. Before, only the guild-name check was used (the game often sends no guild in raids) and three headings skipped it. Their record and the Adventurers page are unchanged. "Include guildmates" on brings the guildmate notices back.
- **The group already there at login or /reload is quiet.** For 10 seconds after loading, and on the first look at the group, everyone present counts as known, not as just joined.
- **A join while the guild roster is still loading waits for it** (up to 5 seconds), then a guildmate is dropped and a pug shown. If the roster never comes, only a player the game reports in a different guild is shown; anyone whose guild is unknown gets no notice, and later unknown joins are dropped at once until the roster arrives.
- **A pug who left before their notice showed (a quick join and leave, or one held through a fight) gets no notice.**
- **Bring It Down and Clean Sweep are judged apart.** Each card needs its own time (boss fights 20 s, between-boss fighting 60 s), so a short stretch of trash no longer hides an otherwise good Bring It Down; 43 of 55 audited Onyxia runs fell below the old joint split. A run whose boss/trash split can't be trusted gets the all-fight "DPS" Clean Sweep, rated on the raid's spread only, never on Onyxia's trash steps. Thresholds, steps and other raids are unchanged.
- **Another Telling of Wailing Caverns by Nara Wildmane, Nalpak, Mathias Shaw or Tyrande Whisperwind follows one person's deed** (a guildmate's spell-stopping, healing, tanking or damage; a stranger only when clear of everyone on the damage count), tells the bosses in one line and leaves out the roll call of everyone and the votes. Shaw (on a Horde run) hears it from his man in Ratchet through the loose brick in Old Town; Tyrande (on a Horde run) from a Sentinel on the ridge who saw only who went in and who came out, and she ends on her Elune line and the watch order. Nara closes on a safe return only for a finished run with no one fallen (and not as a rival); Nalpak thanks them himself when Mutanus the Devourer is recorded killed. Survival lines are told only when the record supports them. Automatic tellings and other dungeons are unchanged.
- Saved data: nothing new and nothing rewritten.

## 0.45.19 (raid roles, raid card tiers, copy cap, Onyxia's opening seconds)
- **Raid healers and tanks are found by what they did, not by a share of the whole raid.** A raid healer heals others more than they deal damage, and heals at least a tenth of the raid's top healer (never under 1,000). Healers no longer get damage-rate cards, and Upright is awarded again. A raid tank took at least 1.5 times the raid's median damage taken, with melee hits ("Attack") making up at least 25% of it. Runs with no per-spell record keep the older main-tank and off-tank rules. Every raid tank gets a damage-taken card, and the top one leads.
- **Raid tank and healing tiers.** Common is real role work in at least 3 fights. Uncommon is 3 times the median damage taken (tanks) or a full healer's share (healers), over 60% of the fights. Rare is Uncommon on a finished run with no deaths. The Epic gate is unchanged.
- **Rough Edges counts Deep Wound(s)** as well as Rend.
- **Onyxia tiers for Clear the Floor** (2k / 7k / 15k Rare / 25k Epic / 50k Legendary) and **Arcane Invoices** (100k / 150k / 200k / 250k / 360k). Other raids' Clear the Floor ladder now tops out at 50k (estimated).
- **Windfury group card.** It has its own flavour lines, the ribbon reads "Raid Shamans", and the back shows the full label. Long holder names shrink, with the full name on hover.
- **At most 3 copies of a card title per tale.** Extra copies are kept in the collection. Recurring cards have 3 or more lines, and copies in one tale don't repeat a line.
- **Each class card's top holder is the lead copy**, so it is never rested (Alela's 83,499 Prayer of Mending).
- **The strongest tank card and healer card are on the first page** of the strip (display only).
- **The Onyxia tale counts the people down in the encounter's first 15 seconds** (seven this run), not the night's total deaths. Her fall gets its own sentence before "Who's buyin'?". One attunement line is kept.
- **Flat Onyxia steps for the DPS cards (level-60 players only, trial values).** Bring It Down: Rare 400, Epic 650, Legendary 750. Clean Sweep: Rare 90, Epic 140, no Legendary. Below Rare, the raid's spread decides, up to Uncommon.
- **Clean Sweep has more lines:** "Mind the step. It's still sticky.", "That's the last of them. Leave the broom.", "We can hear our boots again.", "The quartermaster can have the hinges." and "If it twitches, it's yours." "Somebody had to tidy up." stays. Copies in one tale get different lines.
- **Long names on the ribbon:** past the small font, the name is cut with "...", and the full name is on hover and on the card back.
- **Hyjal DPS and HPS steps (level-60 players, provisional).** Bring It Down: Rare 580, Epic 630, Legendary 680. Clean Sweep: Rare 530, Epic 590, Legendary 650. Everyone's Upright: Rare 390, Epic 470, Legendary 500. Taken from 15 public Hyjal logs with boss and trash time kept apart (192 damage dealers, 71 healers): Rare is the 75th percentile, Epic the 90th, Legendary the 97th, each on the card's own number and seconds. Below Rare, the raid's spread decides, up to Uncommon.
- **A role card's Legendary needs a finished run.** On an unfinished run a Legendary number shows Epic (Hyjal and Onyxia).
- **Hyjal utility steps (provisional, from 30 Hyjal logs, best player per run).** Kicks 14 / 20 / 31 / 37 / 60. Dispels 55 / 81 / 125 / 146 / 200 (Legendary raised from 80, which sat under the new Epic). Pharmacy 5 / 8 / 12 / 16 / 40. Totem Keeper 122 / 178 / 209 and tops out at Rare: placement volume isn't sustained support.
- **Elbow Room in Hyjal (provisional):** 95k / 240k / 400k / 620k Epic / 950k Legendary. Barrow Deeps and Onyxia keep the general ladder until they have Arcane Explosion numbers.
- **Fight export (`/ts export`).** As each run's meter is let go, one copy of its fights is saved: per fight the seconds, boss or not, read time, and each member's damage, healing for others and Arcane Explosion; per member the boss and trash damage with the exact seconds Bring It Down and Clean Sweep divide by, so the card's DPS can be rebuilt. Encounter ends (name, kill or wipe, time) are listed too. Numbers the meter didn't give read "unavailable". Other players' totems are always unavailable (no game function reads them, checked in game). The newest 10 runs are kept.
- Saved data: additive only. New run field: encStarts (encounter start times, up to 10 per encounter). New card field: qt (chosen quote line, also synced). New saved key: fightExport (newest 10 runs). New run fields: encLog, fightExported. New fight field: t. Old tales keep their cards and their shown rarity (checked offline against 0.45.18).

## 0.45.18 (role cards follow the role only; Light's Fury not called self-only)
- **A large total no longer lifts a new tank or healing card past the role gates.** 0.45.17 still let the old total ladder raise these cards where it reached higher. Now a new card's rarity comes only from the fights it covered, its share of the company's total, whether the run was finished and deathless, and (Epic, from level 40) calibrated pressure. Epic stays off until that pressure is calibrated. The raw totals stay on the backs. Older saved cards keep the old re-rating.
- **Light's Fury is no longer treated as the paladin's own ward.** Who it shields isn't known, so it isn't counted as healing for others, and it isn't labelled self-only either. It still counts once (the Absorbs reading is kept apart and never added to healing).
- Saved data: additive only. New member stat: unsureWard (Light's Fury amount held out of healing for others). Nothing old is rewritten.

## 0.45.17 (tank and healer tiers, Arcane Explosion card, deathless tiers)
- **Tank and healing cards are ranked by role, not by the raw total alone.** Common means real role work (in at least 3 fights, with 20% or more of the company's damage taken or healing for others). Uncommon means carrying the role over 6 or more fights and 60% of the run. Rare is Uncommon on a finished run with no deaths. Epic is possible from the 40–49 bracket up, under sustained pressure, but stays off until thresholds are calibrated from real 40+ runs (the calibration report now lists role pressure by bracket). The raw totals stay on the card backs, along with the share and the fights covered. Below level 40, or when a level is unknown, these cards top out at Rare. (0.45.18: the old total ladder no longer applies to new cards.)
- **New Mage card: Elbow Room (Arcane Explosion damage, whole dungeon).** It needs at least 25% of the mage's damage across 3 or more fights. When it is earned, Arcane Invoices no longer counts the same Arcane Explosion damage.
- **Spell cards survive the end of the run.** The cards were worked out after the meter's fight details were cleared, so spell cards such as Arcane Explosion were never awarded (Ruins of Lordaeron, 2026-12-22). Each spell's total, best single fight and number of fights are now kept, and card backs read from them. Meter-based class cards top out at Rare below level 40 or with an unknown level.
- **Deathless tiers.** Finished with no deaths: Rare. Unfinished: Uncommon. Finished with every member known to be 40 or higher: Epic. Legendary needs a verified, finished level-60 raid with every member known to be 60. A missing level never counts as 60.
- **Light's Fury counts once.** The meter reports it under both healing and absorbs, and its target isn't known. It is never counted as healing for others. (0.45.18: no longer labelled the paladin's own ward.)
- **New rarity is kept** in The Tale and the Collection: the old re-rating no longer overwrites it. Older saved cards are re-rated as before.
- Saved data: additive only. New member stats: sp, fights, takenFights and healFights. New run field: fightsRead. New card fields: rq, qc, pm and ex. Nothing old is rewritten.


## 0.45.15 (cards under the tale, rarest first)
- **The card strip under The Tale is sorted by rarity, rarest first, across every page.** Your bond cards (Familiar Face and the other company cards) were put at the front, so two Common Familiar Faces sat ahead of Epics and Rares (Onyxia's Lair, 2026-12-18). They now take their place by rarity like any other card, so white cards are at the back. Cards of the same rarity keep their earlier order. Rarity is the one the card shows.
- Saved data: unchanged (display only).

## 0.45.14 (no peer comparison on white and green cards)
- **Common and Uncommon role cards no longer compare their holder with the rest of the role.** The back of a white or green Bring It Down, Clean Sweep or Upright card showed a line such as "22% below the other 2 damage dealers (average 284)", which read as negative. It is hidden on those cards. The number, its label and the next-rarity line ("Rare from 284") stay. Rare and higher cards keep the comparison.
- Saved data: unchanged (display only).

## 0.45.13 (the top boss DPS is always shown with the tale)
- **The role leader's damage card is no longer set aside.** Each person showed only one damage-rate card (Bring It Down or Clean Sweep) with a tale. When the boss-DPS leader also held a better Clean Sweep, their Bring It Down went to the collection only, and the tale told the next copy (a lower number) as the boss-DPS card. Seen at The Shaper's Terrace (2026-12-18): Tlaloc's 285 was recorded, and Chantelle's 283 was told. The leader's copy of each damage card is now always shown.
- **Runs saved before this version** show the leader's set-aside copy under the tale too, and the tale tells it (display only). Those tales are told again once, so their wording changes.
- Saved data: unchanged.

## 0.45.12 (the picker's own 26 voices)
- **The retell picker now lists the approved 26:** Horde Thrall, Sylvanas Windrunner, Vol'jin, Cairne Bloodhoof, High Overlord Saurfang, Hamuul Runetotem, Gazlowe, Varimathras, Rexxar, Eitrigg; Alliance Muradin Bronzebeard, Jaina Proudmoore, Uther Lightbringer, Brann Bronzebeard, Magni Bronzebeard, Gelbin Mekkatorque, Mathias Shaw, Tirion Fordring, Bolvar Fordragon, Tyrande Whisperwind; neutral Balnazzar, Celebras the Redeemed, Keeper Remulos, Marin Noggenfogger, Chromie, Gatekeeper Rageroar. 19 of them are new narrators (Data/PickerNarrators.lua), with their own opening, verdict and sign-off as a visitor and, for Horde and Alliance voices, as a rival. They have no dungeons, so they are never chosen automatically.
- **Dungeon narrators keep their dungeons.** Every narrator who left the picker still tells their own dungeon's tales automatically and is still offered under "Also of this place". Picked by name, they keep their 0.45.8 visiting and rival framing.
- **A picker voice can add one line of its own (Data/PickerVoices.lua, generated by tools/gen_picker.py from the reviewed voice files).** A line is told only when the saved run confirms everything it says. Otherwise that beat is skipped. 20 lines are in use: stopped casts (13; the "two casts" lines need two interrupts by one fighter), a boss that wiped the party and was then killed (6; "your guildmates" lines need two or more guildmates, and Chromie's "first attempt / second" line needs exactly one wipe), and a completed run (1). The fighter is the party's top interrupter. A pickup player is named rather than called "your guildmate". Varimathras's "her" line is told only when the fighter's sex is recorded, with "him" for a man.
- **182 lines wait for events the run record does not save** (patrols, retreats, healer timing, protecting an ally, pulls, tank takeovers, killing blows, the ability used to interrupt) and the 20 home memories, which have no home dungeon yet. They ship in the same file and are never used.
- A neutral new voice reading a borrowed library never speaks for a faction.
- Saved data: unchanged.

## 0.45.11 (guildmates off the vote list on Forever)
- **A guildmate is no longer put on the vote list like a pug.** When the game had not sent a groupmate's guild, the add-on checks the guild roster. On Forever that check never matched: the group has "Name Surname" while the roster gives the name in another form ("Name Surname-Realm" or "Name-Surname"). Roster names are now read the same way as group names.
- **Runs still open for voting are put right.** When the vote list opens, anyone in the run your current guild roster shows as a guildmate is counted as one. Only your own guild's runs within the 24-hour voting window are changed; older runs stay as saved.
- Saved data: additive only (fills in a missing guild on open runs).

## 0.45.10 (one deed per card, one "nobody died" per tale, narrator variants)
- **A shared role card is told for its best holder only.** Everyone in a role holds their own Clean Sweep, Bring It Down or Everyone's Upright, each at its own rarity. A tale now tells only the top copy (highest rarity, then the higher number, then the name). When that holder's deed is already in the tale through their signature-ability thread, no lesser copy is told in its place. Before, the tale skipped Fizban's Epic Clean Sweep (already told as his Fireball) and told Chomp's Uncommon copy instead.
- **"Nobody died" is said once a tale.** More of the shipped ways of saying it are recognised as the same fact ("Nobody died", "No Horde casualties", "No spirit left its body", "no death to interrupt the journey", "None of the Horde fell"...), matched without regard to case. Once said, other lines saying it are left out, and a beat with nothing else to say is skipped. When the narrator has its own line for it (a rival's "None of the Horde fell..."), shared lines give way to that one.
- **No line in two tales in a row.** A line told again now counts as newly told. Before, an older copy aging out of the recent-lines list cleared the newer one, so a line could return in the next tale. When every choice for a beat was told recently, the one told longest ago is used.
- **Narrators can have their own variants of shared lines** (new Data/VoiceVariants.lua, empty for now): `{ narrator, path to the shared list, { lines } }`, with `narrator:rival` for rival tellings only. In that voice the tale uses them three times in four. Nothing registered, nothing changes.
- Saved data: unchanged (the recent-lines list keeps its shape).

## 0.45.9 (rival voices in short retells)
- **A short retell by a rival voice still sounds like one.** When a brief telling, an anecdote or a satire is told by a voice of the other faction, it ends with one of that voice's own rival lines about how the run ended (its verdict when the run calls for one, else its sign-off). The line goes inside the closing passage, so passage counts and length limits are unchanged, and it is added once. The incident told and its facts are unchanged. Ally, neutral and unknown-faction tellings, and automatic tellings, are unchanged.
- **Rageroar's picker entry reads "Gatekeeper Rageroar (Timbermaw Hold)"** (it said Azshara). He is still Blackmaw Hold's voice.
- Saved data: unchanged.

## 0.45.8 (26 narrators for every retell)
- **Any of 26 narrators can retell any tale.** "Another telling" lists 10 Horde, 10 Alliance and 6 Neutral voices under group labels, sorted by name, followed by "Also of this place" for the dungeon's other voices. Labels can't be picked. Up/Down skip them, Enter picks the highlighted voice, filtering hides the labels, and the list widens to fit the longest name.
- **The narrator's stance follows the party.** A voice of the party's own faction is an ally. A voice of the other faction is a rival, with its own opening, verdict, casualty, wipe and sign-off lines, plus lines it borrows that are cleared of warmth, "our"/"ours" and faction calls. Neutral voices are never rivals. Outside its home dungeon a voice is visiting: its own visiting lines, with no home bosses, titles or home-dungeon names. In its home dungeon (Thrall in Ragefire, Magni in the Hall of Thanes) it speaks as at home.
- **When the party's faction isn't known** (saves from 0.45.7 or older where the members disagree or recorded none), nobody is treated as a rival. Faction calls, "our" lines and warm lines are left out.
- A deathless claim is made only when deaths were recorded. A recorded wipe isn't told twice.
- Fixes: two of Shaw's borrowed lines that served the Horde are replaced (Neeru's library is unchanged). Nalpak and Cavindra have their own lines for loyalty, resolve, preparation and lending. Rageroar's note names Timbermaw Hold.
- Automatic tellings and the company's shared tale are unchanged.
- Saved data: additive only. New runs save `run.faction` (the recording player's faction). Older runs are read as before. No migration.

## 0.45.7
- **Bring It Down and Clean Sweep backs show only their own number.** Bring It Down's back lists only the damage per second on bosses (boss-fight damage over the combined boss time); Clean Sweep's lists only the damage per second between bosses (or every fight, when the bosses couldn't be told apart). Each keeps its own comparison with the other damage dealers and its next-tier line. Before, both backs listed both rows plus all fights. Same on tale copies and Collection copies, old copies included when their run is still in the history. Calculations, eligibility and awards are unchanged, and the run's full boss / between-boss numbers are still saved.
- Saved data: unchanged.

## 0.45.6 (Ragefire Chasm patch: showcase, card backs, Odile's tale)
- **A Common Bring It Down or Clean Sweep stays out of the tale.** When the holder fell below the others in their role, the card is still earned and kept in the Collection, but it is no longer shown under the tale. Clean Sweep and Bring It Down stay separate cards.
- **Nobody Called the Spirit Healer is always shown once under the tale** when earned. It used to lose the one group-card slot to another group card (in Ragefire, No Time to Drink).
- **Collection backs keep the tale copy's details.** Role cards in the Collection now carry the comparison, the next tier and the boss/between-bosses rows. New copies save them; copies saved by 0.45.5 or older read them from the run when the run is still in the history.
- **No Time to Drink back:** the tier line reads "Tier 1 of 5 · next at 20 foes". The "4 fights back to back · 2 minutes without a rest" line is unchanged.
- **Odile and Harlan (Horde duo):** the opening is its own paragraph. "{N} bosses, and nobody had to run back" replaces the roof/second-priest joke and is told only when nobody died. New lines for Fireball (the wet-wood stove), the hardest beating ("Give that one the cushion, Harlan.") and the last boss ("… was the last to fall."), which leads into Harlan's toast. Cut "I'll give that name a little room" and "Leave a seat for them". The marriage joke and the coat line stay. The roof line no longer follows the vows opening.
- Saved data: additive only (Collection copies gain `rk`, with the holder's own number in `rk.v`). No migration; old copies are not rewritten.

## 0.45.5 (dropdown scrollbar, whole-session check fix)
- **Dropdown scrollbar is a real control.** It is wider (10 px hit area), the thumb can be dragged, and a click on the track jumps there. Releasing the button anywhere stops the drag. The mouse wheel, the filter box and picking a row work as before.
- **Whole-session check no longer compares a reading with itself.** In Ragefire Chasm (2026-12-17) every read of the meter's whole session after the start was hidden, so the run's start reading was compared with itself: every difference was 0, and every number was marked UNVERIFIED ("the fights add up to more than the whole session") and earned no card. Now the comparison is only made when a fully visible whole-session reading was taken after the last fight was read. Otherwise the check reports "not available" with the reason, and the numbers stand as "fights only" or "at least", as they do when there is nothing to compare.
- **Small numbers are no longer "exact" against a zero.** The 500-point tolerance is capped at a tenth of the larger number, so 329 healing against a meter 0 is a disagreement. From about 5,000 up nothing changes.
- **A pet or NPC with a hidden amount no longer hides the whole session.** The whole-session read now skips a source whose ID is plainly not a player when its amount is hidden, as the fight-by-fight read already did. A player's hidden amount still hides the whole read. A non-player dropping out of a read is not taken as a meter reset.
- `/ts recon` shows how many whole-session reads were visible and how many were hidden.
- Saved data: additive only (ledger.overallReads, ledger.overallHidden, run.overallWhy). Old runs keep their saved verdicts.

## 0.45.4 (nineteen full voices, batch-3 patch, boss-name fixes)
- **19 voices wired from voice-batch4-fixed19.md**: Thrall, Magni, Varimathras, Shaw, Eitrigg, Mekkatorque, Allison, Gryshka, Benedictus, Faranell, Gryan, Valorfist, Neeru, Nogg, Brohann, Magellas, Marandis, Nara and Goretooth. They work the same way as the 0.45.3 voices:
  - each gets its home profile;
  - each gets its own deep-copied library;
  - the library it borrows from is left unchanged;
  - quotes are plain.
  - The data is in TS.VOICE_OPS in Data/NewVoices.lua: 1371 keyed operations, and every swap, drop and gate matched (`TS.newVoiceMisses = 0`). 149 quotes and 14 beats or titles were corrected. ChatGPT's 27 corrections rows were applied.
- **Shared libraries get keys of their own.** The dead keys eitriggOwn and gryshkaOwn now work through own libraries split off from veteran and tavern. Neeru is split off from cynic the same way.
- **Aliases**: `thrallRFC` uses Thrall's library. `magniThanes` uses Magni's profile, library and short tellings. This is why the short-voice fixture now has 988 checks instead of 977: the 11 new checks are magniThanes' own tellings.
- **Eitrigg's [COUNT] return line** is gated with `!req:noleaver`, so it doesn't show when someone left before the final boss. Someone leaving after the final boss doesn't count.
- **The batch-3 patch from voice-batch3-patch.md:**
  - Rageroar is rewritten as a Timbermaw furbolg.
  - His copied library is scrubbed of boots, human and child lines. One inherited line was removed: "Count the boots…".
  - Patches are applied to Muln, Modera, Krazek, Da'grosh, Tran'gul and Ulka.
  - All 6 of Kin'weelay's beats are replaced.
  - 5 short tellings (Rageroar, section E) are replaced.
- **Boss names, from Gemini's findings:**
  - In Alcaz Prison, the Questioner and Blazeroar/Zarla are separate bosses. Each has its own beat lines. The final boss matches "Blazeroar" or "Zarla" and counts as one boss. Shaw's, Eitrigg's and Ulka's Alcaz lines are rewritten to match.
  - `bossMatches` (Narrative.lua) accepts a list of spellings for one boss.
  - Rog'mar is now spelled correctly in DungeonsForever.lua and AnotherTelling.lua.
  - Magni's focus in Hall of Thanes matches "Durgen". The Hall of Thanes final keeps its old aliases.
  - Tuten'kash, Ca'zass and UBRS are unchanged.
- Magni's "[BTIMES]. and it was" line had a stray full stop. It now reads "[BTIMES], and it was".
- Unchanged:
  - gates, weights and floors (anecdote 3 passages/70 words, satire 4/70);
  - the standard-tale fallback;
  - library separation;
  - SavedVariables. There is no migration.
- **Not wired yet**: the visiting and rival lines (sections C and D) are not routed. 37 generic lines are hidden behind home-dungeon overrides and kept for future visiting tellings.

## 0.45.3 (the eight held narrators get their voices)
- Muln, Modera, Kin'weelay, Krazek, Da'grosh, Tran'gul, Ulka and Rageroar are no longer pending and can now be chosen as narrators. Faranell's Shaper's Terrace hold is a per-dungeon override and stays, as decided earlier.
- New data file Data/NewVoices.lua, loaded last in the TOC. For each of the eight it:
  - merges in the home profile from section A of the voice drafts (opening, verdicts, deaths, wipes, sign-off, titles, boss lines, focus);
  - gives each narrator a library of their own, copied from the library they borrowed, plus their section B lines (41 each). The borrowed library itself is unchanged;
  - lets the IDENTITY pools fall back to the borrowed library's entries.
  - Sources: voice-batch3-pending7.md, and voice-batch2e.md for Kin'weelay.
- Kin'weelay: his departure lines that mention "desert" are dropped, and "Then [P] left before the end." is added, per the batch 2e notes.
- Ulka has no focus boss, following the shipped two-name finish rule.
- Data/ComposeShortVoices.lua: 37 new short tellings (35 for the seven, plus Kin'weelay's 2 that were held). That makes 163 tellings for 71 narrators, with none held. The 126 existing tellings are unchanged.
- Not wired: section C/D lines (visiting and rival) of the drafts. No code routes them yet.
- Text edits: typographic quotes made plain (148 lines). No other prose changes.
- Unchanged: gates, weights, floors (anecdote 3 passages / 70 words, satire 4 / 70), the standard-tale fallback and library separation.
- No SavedVariables changes.

## 0.45.2 (narrators' own short tales)
- New data file Data/ComposeShortVoices.lua (loaded after Data/ComposeShort.lua): 126 anecdote and satire tellings for 63 narrators, from the short-form voice audit (pass 1 and the Horde, Alliance and neutral pass 2 reports).
- Short tellings are now looked up by narrator first, then the common ones. A narrator who borrows another's long-form library (Hadrec and Derrington through Neeru, Allison through Gryshka) gets only their own short tellings. A narrator or incident with no entry keeps the common text.
- Held: Kin'weelay (profile pending). Muln, Modera, Krazek, Da'grosh, Tran'gul, Ulka and Rageroar get nothing until they have a full voice.
- Unchanged: gates, weights, exclusions, floors (anecdote 3 passages / 70 words, satire 4 / 70) and the one standard-tale retry.
- Text edits: typographic quotes made plain (144 lines). No other prose changes.
- Diagnostics: the short record also says where the telling came from (voice, lib or common).
- No SavedVariables changes.

## 0.45.1 (short tales)
- Anecdotes and satires now tell one incident (a comeback, a reversal, a well-supplied clean run, an interrupter, Windfury, a first clear) from hook to payoff; a satire's last line turns its opening around. New data file Data/ComposeShort.lua.
- Minimum size: anecdote 3 passages and 70 words, satire 4 passages and 70 words (story prose only).
- A short draft that can't meet that, has no incident, or misses a beat is told once more as a standard tale, same run, narrator and focus, from fresh state (a "brief" request is cleared). Diagnostics record attempted and final form, counts and the reason.
- Automatic weights: anecdote 1, satire 0.5, only for narrators who tell them and runs with an incident. Satire no longer doubles on, or forces, a negative theme.
- The sentence writer (classic engine, named themes, composer failure) no longer writes a two-sentence anecdote or brief: it writes a standard tale; diagnostics flag a thin result.
- No SavedVariables changes.

## 0.45.0

- **Cards by role, not class.** Damage dealers: **Bring It Down** (damage per second on bosses) and **Clean Sweep** (damage per second on trash). Healers: **Everyone's Upright** (healing per second on others). Each is rated against others in the same role in that run, and the back shows the gap from their average and the boss/trash split.
- Legendary marks per second in raids (bosses / trash / healing): Hyjal 680/650/500, Barrow Deeps 750/600/530, Onyxia 660/600/310, scaled by level below 60. No Legendary for these cards in dungeons yet.
- A damage dealer shows the better of the two damage cards; the other is kept in the record. Without a clear boss/trash split, Clean Sweep covers the whole run. A lone 5-man healer keeps the old healing card.
- **Tanks keep the current card.** The planned tank cards wait on `/ts meters` showing whether threat and dodges can be read.
- **Class card steps are set per raid** (Hyjal, Barrow Deeps, Onyxia) from Warcraft Logs, replacing the 0.44.25/27 raid marks there. Dungeons unchanged.
- **Another Telling:** `<` `>` arrows flip through voices, with a line under each saying how that narrator talks.
- `/ts meters` also lists combat actions per unit, tests whether threat can be read, and shows which fights were marked as bosses.

## 0.44.28

- **Hyjal Summit is harder** (white / green / blue / purple / orange): damage 700k/1.4M/2.2M/3.2M/4.5M; healing 600k/1.2M/2M/2.9M/4M; damage taken 500k/1M/1.7M/2.5M/3.5M; potions and bandages 4/9/16/26/40.
- A damage, healing, tank or count card never shows higher than its own number reaches, including unverified awards, shared cards and with experimental rarity off.
- Custom steps saved with `/ts threshold` are reset once (a copy is kept) and you are told in chat.

## 0.44.27

- One rule for every class card: the five rarities sit at 10%, 25%, 42%, 65% and 100% of the Legendary number. Every card can now reach Legendary in a raid.
- Raid numbers for damage and healing cards come from the Dec 15 Hyjal meters (best player lands Epic). Cards with no real number use 20 times the dungeon Legendary (estimate).
- Scaling: by level below 60 (damage and healing totals), by raid size (House Special, raid Windfury), 0.6 in Onyxia's Lair, casts doubled in raids.
- Windfury in a raid counts the whole raid's total on one card shared by the shamans (it counted only one group before). A saved raid's card is corrected once at login.

## 0.44.26

- **Hyjal Summit has its own steps** (white / green / blue / purple / orange): damage 600k/1.2M/1.8M/2.4M/3.5M; healing 500k/1M/1.6M/2.1M/3.2M; damage taken 400k/800k/1.3M/1.8M/2.7M; Windfury 10k/25k/50k/100k/160k; interrupts 5/12/25/40/60; cleanses 10/15/30/50/80; purges 10/25/60/120/200; totems 40/90/150/220/300; consumables 3/7/12/18/30.
- **Class card raid steps** spread out: Second Helping 75k/170k/300k/450k/700k; Shadow Dividends 25k/60k/110k/170k/265k; Bear Necessities 20k/50k/85k/125k/200k; House Special (20-man) 20k/50k/85k/130k/200k; Indoor Voice 4k/9k/16k/24k/40k; Walk It Off 750/1,750/3,000/4,500/7,000 (now has a Legendary).
- **Cleanses** everywhere else: 10/15/30/50/80 (was 10/15/40/75/125).
- Shared copies of measured cards are re-rated from their number too.
- **Totem Keeper back** lists up to six totems (was three). **Kill and pull cards** show their tier and the next step on the back.

## 0.44.25

- **Raid marks for class cards** (user, 2026-12-16): Legendary in a raid is Second Helping 700,000; Shadow Dividends 265,000; Bear Necessities 200,000; House Special (20-man) 200,000; Indoor Voice 40,000. Every other class card with steps stops at Epic in raids until there is a real raid number for it. Dungeons unchanged.
- **Cards already held** show their rarity under these marks, including shared House Special copies. Saved awards are not rewritten. Card lists and sorting now use the same shown rarity.
- **Raid tales** name the bosses downed and up to three pieces of loot. Hyjal Summit and Barrow Deeps now have a last boss (The Wild King, Umbrinoth, from Warcraft Logs' encounter list), so a night that stops short is told as ground won. Applies to tales written from now on.
- **A Tale Yet Untold** shows a few seconds after you leave the group, or after two minutes outside if still in it (it waited 30 minutes before). Each button has a description, and "Not Every Tale Ends in Victory" writes a lost battle.
- **House Special back:** the "not proof" line and the group-size line are gone.

## 0.44.24

- Card steps now depend on the kind of run (user's call, 2026-12-15, from MausBot's Warcraft Logs pull of 93 Onyxia, 38 Barrow Deeps and 150 dungeon runs). Provisional: to be checked against real play.
- **Onyxia's Lair** (white / green / blue / purple / orange): damage 600k/850k/1.15M/1.4M/2.25M; healing 275k/400k/575k/700k/1.2M; damage taken 400k/575k/800k/1.1M/2M; Windfury 150k/200k/280k/325k/550k; totems 35/45/65/80/150; consumables 2/3/4/6/10. Interrupts, cleanses and purges keep the general steps.
- **Barrow Deeps:** damage 1.7M/2.2M/2.45M/2.65M/3.6M; healing 1.4M/1.7M/2M/2.45M/3M; damage taken 1.05M/1.25M/1.55M/1.8M/2.5M; Windfury 245k/400k/475k/525k/825k; interrupts 8/11/14/20/25; cleanses 35/50/85/110/160; purges 8/11/13/15/18; totems 80/110/135/170/240; consumables 5/7/8/12/28.
- In those two raids the "at level 60 a card is at least Uncommon" rule is gone, so Common (white) shows. Hyjal Summit and other raids: unchanged, rule kept.
- **Dungeons below 56**, by level (white / green / blue / purple, Epic the cap), replacing the level/60 scaling: up to 26 damage 25k/55k/75k/95k, healing 15k/25k/35k/45k, damage taken 20k/25k/30k/40k; 27-38 75k/115k/150k/175k, 30k/40k/55k/75k, 30k/40k/50k/65k; 39-46 110k/130k/170k/225k, 40k/60k/80k/105k, 40k/55k/65k/80k; 47-55 320k/360k/430k/500k, 120k/170k/225k/275k, 110k/155k/200k/225k. Windfury at 39-46: 10k/15k/25k/35k (other levels: scaled as before). Interrupts 3/6/12/20, totems 30/45/65/85, consumables 1/2/3/4, each keeping its old Legendary step (110 / 300 / 30). Levels 56-60: unchanged.
- A Mage's interrupt steps still apply everywhere except Barrow Deeps, which has its own interrupt table. `/ts threshold` overrides still win everywhere.
- **Second Helping** in a raid: Legendary at 345,000 Prayer of Mending healing (500/1,500/3,000/6,000/345,000). Dungeons unchanged.
- Old cards: shown rarity is re-read against their own run's raid or dungeon table (saved awards are never rewritten). A new award also saves which table it used, so it reads right even where its run isn't saved. Reputation runs get nothing special.

## 0.44.23

- House Special is now one shared card per run for the group's warlocks, in four variants by group size: **House Special (5-man)**, **(10-man)**, **(20-man)** and **(40-man)**. Every warlock in the group gets a copy, marked as shared (like the shamans' shared Windfury card), and it never counts toward one warlock's personal best. This replaces 0.44.22's one-warlock rule; who made the stones is no longer looked for.
- Which variant: a dungeon is always 5-man (even if a swap listed 6+ people). A raid goes by everyone listed in the group during it: up to 5 is 5-man, up to 10 is 10-man, up to 20 is 20-man, anything bigger is 40-man. Old runs saved without an instance type count as a raid when more than 5 were listed.
- Steps: 5-man keeps the dungeon steps (600/1,800/3,600/6,000/9,600). The others are those times size/5: 10-man 1,200/3,600/7,200/12,000/19,200; 20-man 2,400/7,200/14,400/24,000/38,400; 40-man 4,800/14,400/28,800/48,000/76,800. A 40-person Onyxia run with 10,800 Healthstone healing is now Common, not Legendary. No other card's steps changed.
- Past runs are reworked once at login: every per-warlock House Special is taken out of the run and each collection, and the run gets its one shared card at the right size and rarity, from the group total the run saved (or, for an older run without it, the old card's amount). This also covers runs 0.44.22's cleanup already touched; that cleanup no longer runs. A backup is kept; `/ts housespecial undo` puts the old cards back (both this rework and 0.44.22's). Removed copies can't come back through a guildmate's older copy of the run.
- Back: who shares it, "Healing from every Healthstone the group used: not proof they made them all", stones used, and "40-man card: N people in the group". Front: "10,800 Healthstone healing · group total".

## 0.44.22

- House Special no longer goes to every warlock. A Healthstone doesn't say who made it, so the group's Healthstone healing used to be handed to each warlock in the group (a 40-person raid could hand out 10 Legendary copies). Now at most one warlock per run gets it: the one seen making the most Healthstones during the run (a tie: nobody); if nobody was seen making any, the only warlock in the group; otherwise nobody. The add-on can only see casts by you and your own party (party1-4), so in a raid a maker outside your subgroup isn't seen.
- Past runs are cleaned once at login: extra House Special cards are removed from the run and from each player's collection, keeping only the holder by the new rule (old runs never recorded who made stones, so that's the only warlock, or nobody). A backup is kept; `/ts housespecial undo` puts them back. Removed copies can't come back through a guildmate's older copy of the run.
- The card's front is shorter so it fits: "10,800 Healthstone healing · group total". The back says it's the group's total and not proof the holder made every stone, how many stones were used, and why they hold it (seen making N, or the only warlock).
- Card steps unchanged. No other card hands a group-only total to every member (Healthstones were the only one).

## 0.44.21

- Class cards now have a back. Second Helping, Walk It Off, Bear Necessities and every other class card were blank on the back (title, number and "click to turn back" only). Spell cards now list the holder's spells with the card's own spell in gold, its share of their total healing or damage and where it ranked, and the most it did in one fight (with how many fights it showed up in). Uptime cards show minutes up out of minutes in combat. Count cards show the run's length and about how often it happened. On Loan lists who received it. Notes like "With Gore Drinker" move to a grey line on the back. Only numbers the run saved are shown; an older card without them says so in one short line.
- Bear Necessities has new flavor: "It ate its own temper and felt better." Walk It Off keeps its title and "There's a rag under the bar."
- Card steps unchanged.

## 0.44.20

- Two-tank runs: the second tank's vote screen now leads with Tank. A known Protection spec counts as a tank when they took at least 40% of the main tank's damage taken. With no spec known, a warrior, druid, paladin or shaman counts as an off-tank when they took at least half the main tank's damage taken and took at least three quarters as much as they dealt, so a fury warrior or a melee who ate a cleave stays Damage. Healers are found as before. Only one tank card is still awarded, to whoever took the most.
- Storyteller duos: some dungeon tales (about 1 in 3) are now told by two voices. Durgan and Bolli tell Alliance runs; Harlan and Odile tell Horde runs. The lead tells the tale and the partner answers one to three times, never more, and the lead keeps at least 75% of the words. Lines are used only when the record supports them (wipes, kills, top damage, healing, damage taken, interrupts, cleanses, guild runs, race); lines still waiting on data are left out. Raids keep their own narrators. `/ts duos always`, `/ts duos some` (default) or `/ts duos off`.

## 0.44.19

- Card steps are fixed, with no run-length scaling, and the gaps widen as rarity rises (white / green / blue / purple / legendary). Damage 150k/400k/900k/2M/3.5M, healing 100k/300k/700k/1.5M/2.5M, damage taken 100k/400k/900k/1.8M/3M, Windfury 20k/75k/200k/450k/800k, interrupts 10/15/35/65/110, cleanses and purges 10/15/40/75/125, House Rules 2/5/10/20/35, On Tap 2/5/10/16/25, Bear Necessities 5k/15k/35k/70k/120k. Boss kills don't limit a card's rarity.
- Saved cards are re-rated from their saved number under today's steps, up or down. Earned dates are unchanged.
- Bear Necessities (Frenzied Regeneration) reads the whole-session healing when the fights read miss it, and it is shown beside its holder's damage-taken card.
- Bear Rug and the other damage-taken cards: the back lists the four heaviest blows and "Everything else". The self-healing and falls lines are gone.
- Wind at Their Backs names up to five, under "Top 5 Contributors".
- House Rules: the back lists each enemy buff Shield Slam took away.
- On Tap: the back shows the casts, who cast them, the average time between casts, and "Up to 1,160 mana each, to the shaman's own party". Nobody is named as refilled, because that isn't visible.
- Pugs no longer get Fresh Meat. A pug who comes back earns Pull Up a Chair, rated by their earlier runs with you: 1 white, 2 green, 5 blue, 10 purple, 20 legendary.

## 0.44.18

- Raid tales: Barrow Deeps, Hyjal Summit and Onyxia's Lair are each told by one of four narrators from the Tavern Works story bank (12 scenes). The scene follows what the record shows (a clean clear, a kill after wipes, a wipe, a raid that stopped short) and the raid's faction: the Stormwind clerk and the Sentinel scout tell Alliance raids, the grunt and the old orc soldier tell Horde raids, the rest tell either, and an unknown faction gets only those. The same scene isn't told twice running for a raid. Lines name only what was recorded (headcount, kills, wipes, deaths, who took the most blows, healed or struck hardest, who left early, the zone you came in from, loot). History is only a narrator's memory. Other places, Another Telling and older saved tales are unchanged.

## 0.44.17

- A silent probe records what the game lets TavernScribe see, so future cards are built only on proof: boss announcements (encounter start/end, boss kills, unit deaths), deaths and Feign Death with a 4-second recheck (death, feign, fast res, or ambiguous), your totem slots in and out of combat (no durations), totem healing lines in the healing meter, who each cleanse is credited to in the dispel meter, and every field the meter's entries carry. No cards, stats or tales change. The results are at the end of /ts meters and saved for the author.

## 0.44.16

- The Companionship vote's middle word "Jester" is now "Hearthmate" ("Warm company at the fire"). Old saved Jester votes read as Hearthmate. New tale lines and short form. The badluck pairing title is now "Bad Luck, Good Company".
- Do Touch (Thorns damage) is retiered: 2,000 / 6,000 / 12,000 / 20,000 / 30,000 (was 100 / 300 / 750 / 1,500 / 3,000). Its back lists who wore the druid's Thorns and the damage each one's Thorns did, with its share.
- On Tap (Mana Tide Totem) back lists who the tide refilled and how many times, only those who use mana (warriors and rogues are left off), with a thankful line. Mana restored isn't readable on this client, so no mana number is shown.- Feign Death no longer counts as a death. A failed boss encounter counts as a wipe only when at least half the company was dead at its end or died during it. A pull and reset is an attempt, not a wipe, so Barely Made It and the comeback lines no longer fire on resets.
- A plain "Blackrock Spire" is told as Upper, Lower or the whole Spire, from the bosses met (it was always told as Lower). Saved runs aren't changed; the wing is read from their bosses.

## 0.44.15

- The minimap button is shown after login, again on entering the world and 2 s and 6 s later, in case a button collector hid it. Only your own hide keeps it down, and a plain /ts minimap shows a button something else hid.

## 0.44.14

- My Tales, Tales You Missed and the "you were there" tick are per character again (0.44.13's account-wide change is reverted).
- The addon talks only to your group and guild: addon messages from anyone not in your party, raid or guild are ignored, whispers go only to group or guild members, and only guild, party, raid, instance and whisper channels are used.

## 0.44.12

- 82 new class cards across all nine classes, in the Class category. Each has one condition. Rarity comes from the number reached, uses flat steps (no level scaling) and counts per dungeon run.
- They draw on four new shared pieces:
  - a cast counter by spell name, with ranks summed (your casts, plus party casts when the game shows them)
  - per-run spell totals from the damage meter, summed over every fight
  - an uptime sampler: your own buffs are timed on change, target and party auras are checked every second, the first 3s of each fight are skipped, and only fights of 20s or more count
  - a nameplate debuff count about 1s after a cast
- Cards built on something the game may not show switch to a fallback automatically and say so on the card. These are: Closing Time, Last Orders, Firm Footing, Wait Up and Special Delivery.
- Card faces can carry a per-award quote. This is used by Shock Treatment (damage vs healing split) and Staff Reduction (which demon).

## 0.44.11

- Company cards (Three for the Road and the other group and pair bond cards) earned in a run now show on that run's tale, first in the card strip. Before, they were only in the collection. Display only: saved data is unchanged, so tales already told (A Remedy for the Road included) show them too.

## 0.44.10

- The Shocker is now harder everywhere, old cards included. Cards awarded before 0.44.8 kept the rarity the old steps (10/20/30/40/60) gave them, so a 67-interrupt run still showed Legendary. Every Shocker is now shown on the current steps for its run's length: the card face, gems, border, tooltip, collection (best copy, rarity filter, Legendary count), history list, profile, tale text and the "New Tier" badge. Saved awards are not rewritten. A card can show lower than it was saved, never higher. If the run isn't saved any more, the base steps apply. If the class is unknown (a Mage's steps differ), the card shows as saved.
- Tales list: the dungeon Ã‚Â· date line now has its own full line and is never cut off. "You were there" is a small tick at the end of the title line, with a tooltip. Only the title is ever shortened. If a dungeon name were ever too long, it is abbreviated (SM - Graveyard) and the date stays whole.

## 0.44.9

- A player's cleansing totems now count toward their cleanses. Every removal the combat log shows a totem they dropped perform on a party member counts, including each tick that removed an aura. These feed The Cure-All, Blessed Are the Clean, the rarity steps and the profile and collection counts. The card back lists them as "<aura> (totem)" and says "Cleansed N, of which by totems M". Only totems seen being summoned by that player are credited; nothing is estimated. Blizzard's meter number is unchanged, and old tales without totem data read as before.

## 0.44.8

- Blessed Are the Clean now replaces The Cure-All and Power Stripped Away for the same person in the same run. New runs award only the combo. Old tales still keep the stored cards but no longer show them, so tales, card strips, profiles, Deeds, the Collection, reputation and the vote popup all count the same way.
- The dispel card backs explain the gap with the meter. Blizzard's Dispels number counts every removal, but a card counts only the auras it can sort as an enemy buff stripped or an ally harm cleansed. Unsorted names are now listed ("+N more on the meter's Dispels, not sorted").
- Totem cleanses: Blizzard's meter doesn't credit totems. When the combat log is available, cleanses by a totem we saw a member summon are listed on the back ("Totems also cleansed N"). They are never added to the card number.
- The Shocker: the base steps are now 10/20/35/55/80 (was 10/20/30/40/60). In runs longer than 60 minutes, steps 2 to 5 scale with run length (minutes/60, capped at 3Ãƒâ€”). Cards already awarded keep their stored rarity.
- Tales list: "(you)" and "You were there" have their own space and no longer overlap the name, Cards button or dungeon line. The dungeon is now in soft gold and the date lighter, one font size up.
## 0.44.7
- Adventurers profile, the numbers: four tiles, each explained on hover, all worked out from the same stored runs as Dungeons Delved Together, so they agree. Runs recorded (every run this chronicle holds with them in it), With you (the ones you were in), Guild runs (the ones recorded as a guild run of your guild: 3+ guild members in a dungeon, or 3+ and at least half a raid, decided when the run ended), Cards (every card award, shared ones included; the hover says how many were shared). Before, "Guild runs" only counted runs where that person was *not* in the recorder's guild, so a guildmate always read 0.
- Cards tile is clickable: it opens their cards, with the category, rarity and Shiny filters cleared so the file never looks empty.
- Dungeons Delved Together lists every run (it used to stop at 4 under a "5 in all" header). Each row opens that run's tale on the Tales tab; past 6 runs a "Show all" toggle appears. When the same dungeon falls on the same day, the time tells them apart, and each row says which spec they played when it's known.
- Deeds on Record: each card is a button; click one to see that card large (click it again to turn it over). For several copies, the rarest then newest is shown. An "All their cards" link opens their file.
- Guildmates get a short Background (where you first crossed paths, runs shared and how many with you, the part they played, the specs seen, a standout deed), from the record only. The Company's Impression stays for pugs. A guildmate with no votes no longer shows an empty Guild Reputation section or the officers' Clear votes button (stored votes still show).
- Specs: with dual spec, the header shows the two specs seen most in our runs, most played first ("Shadow / Holy Priest"; ties go to the most recent). The Runs recorded tile's hover lists them with counts. One known spec, or none, reads as before.
- Minimap button: left-click opens or closes TavernScribe, right-click opens a menu (Tales, Cards, Adventurers, Options, Hide button), drag it around the edge (square minimaps too). Its place is saved per account. Shown by default; turn it off in Options or with /ts minimap (show / hide / reset). If another addon has loaded LibDataBroker, TavernScribe also offers a launcher for Titan Panel, ElvUI and similar. No library is bundled.
- Saved data: only an optional `minimap` entry is added. Old tales and players are read as they are, never rewritten.

## 0.44.6
- Tales, top right: the header is laid out fresh from what's showing each time. Tabs are as wide as their words and appear only when they apply (no empty Company's Account or Other Tellings); Another Telling, Favorite and Discard are actions grouped on the right (on a row of their own when the pane is narrow); the line saying what you're reading has its own row; and the tale's title starts under all of it, so nothing overlaps at any window width. When the pane is too narrow for the tabs, they become one View dropdown.
- Tales filters, by who was there rather than who wrote it down:
  - My Tales (the default): every run this character was in, whoever recorded it, guild or not.
  - Guild Tales: every guild run, yours included.
  - Tales You Missed: guild runs you weren't in. An old tale saved without its company stays in Guild Tales but isn't counted as missed.
  - All tales: everything on this account, your other characters' and other guilds' runs included.
  - Hover a filter for what it lists. "Told by" stays on each row, and in the other lists a "you were there" mark shows on tales you took part in. Switching lists keeps the open tale if it's in the new list; otherwise the first one opens (or a message says the list is empty).
  - Matching is by character (and, for runs from now on, by the character's game ID, so a rename still counts); older tales are read as they are, never rewritten. Nobody else needs the addon for you to be counted.
- Cards, front: title, then rarity, then the fact that earned it, then its description. The level is shown once (the "60" seal for a card earned at 60, otherwise on the rarity line), and the rarity pips are quieter.
- Cards, back: on two-column backs (Glass Cannon) the two totals are the large figures, in two equal, aligned columns, with the line above them quieter; the turn-over mark is in the same corner as on the front. The tooltip still has the full breakdown.
- Fixed: the Kicks card back could fail to draw for a member saved without stats.
## 0.44.5
- Tales list: click a tale to open it and drop its company down under it (a line per member with a Cards button; click a name for their adventure profile). Click the open tale again (or its +/- mark) to fold the company away.
- Tales, top right: the Company button and its floating panel are gone (the list does that now), so nothing covers the tale's text. The tabs sit together with no gap, Another Telling at the end; the line saying what you're reading sits on the row below, beside Discard and a Favorite button (it was a tiny star).
- Card backs: Glass Cannon's two halves show whole names with the figure under each ("Blizzard / 246.3k"), wrapping inside the column instead of "Blizzard..."; whatever doesn't fit is counted ("+1") and is in the tooltip. A long headline ("most damage, most deaths") uses a smaller font so it stays on one line.
- Adventurer profile, Guild Reputation: the verdict list now says what it counts ("Ninja in 1 run") so it doesn't read as contradicting the serious-verdict line under it, which counts ballots ("Ninja 2 votes").
## 0.44.4
- Card tooltips no longer say the same thing twice: a stat line with no number that only repeats the card's label (Glass Cannon, Death and Taxes, Lava Inspector, Fresh Meat) is left out. Numbers are always kept.
- Turning a card over with the mouse on it updates the tooltip straight away: the back's tooltip lists the back (for Glass Cannon, both halves with names in full) and says "Click to turn the card back."

## 0.44.3
- Long dropdowns (like Whose cards on the Cards tab) now open a small list: at most 12 rows, scroll with the mouse wheel, a slim scrollbar, and a filter box at the top (type to narrow, Enter picks the first match, Escape closes).
- The list opens on whichever side of its button has more room and is sized to fit there (fewer rows, then no filter box), so it never covers its own button at any UI scale; with no room at all the game's own menu opens instead.
- A click elsewhere closes it and still reaches what you clicked (another dropdown opens on the first click). The button again, Escape, or closing the window also close it.
- Whose cards: the character you're playing is first, then your other characters A-Z (gold, with a divider), then everyone else A-Z.
- Short dropdowns (12 options or fewer) keep the game's own menu. What each dropdown selects is unchanged.

## 0.44.2
- Guild runs: your cards now appear in the after-run popup once the tale is sealed. Until then the popup shows Vote Now / Vote Later and says the cards come at the seal; nothing is computed or previewed early.
- The cards shown are exactly the sealed ones (Shiny and its sparkle only on the original card), click to flip as before.
- Popup still open when the seal lands: the cards appear in it. Popup already closed: it opens again with just the cards and a Close button (closing it never marks a vote pending). In the vote window or in combat: a small "Your cards are ready" notice with View cards / Later, so voting is never interrupted.
- At most once per run; never for a run that had no after-run popup (re-entry resume) or a seal more than a day after the run.
- Pug and solo runs unchanged (cards shown immediately).

## 0.44.1
- Folded vote window; after-run popup with Vote Now / Vote Later.
