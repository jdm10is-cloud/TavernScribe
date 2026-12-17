# TavernScribe: design principles

## The guiding principle
The primary purpose of TavernScribe is to create rich, diverse, imaginative and unique stories that feel personally
written. Everything else serves that: the statistics are the evidence, the cards are the memories, the adventurers are
the characters, the narrator is the author. The story is the reason all of it exists.

Every storytelling update is judged by five questions:
1. Would I enjoy reading this story if I hadn't been in the dungeon?
2. Can I recognize the narrator without seeing their name?
3. Can I recognize the adventurers through their actions and class fantasy?
4. Would another telling of this expedition feel like a genuinely different story?
5. Does the ending feel like a natural conclusion to what came before it?

The goal is not the largest number of sentence combinations. It is the largest number of genuinely distinct,
coherent and memorable stories. Composition comes before adding more one-liners.

## Evidence and accuracy (never relaxed)
- Recorded events, the company's judgments and creative interpretation stay distinct.
- Nothing is invented: no motives, beliefs, relationships, encounter order or causes the record doesn't hold.
- Chronology is used only where it was recorded reliably (boss kill times).
- A departure is told as recorded. It is said to have ended the run only when the player says so
  ("Their leaving ended the run" in the vote window).
- With little recorded (no meter, no stats), the tale claims nothing about deaths or deeds.
- Original tales (the First Telling) are never rewritten. Recorded numbers and earned dates are never changed:
  interpretation (a card's rarity under today's steps) changes, evidence doesn't.
- Credit goes to whoever caused an effect (Windfury to the shaman; inferred credit kept apart from confirmed).

## Votes (finalized in 0.27)
- Serious verdicts are Deserter, Ninja, Troll and Venomous, and need every voter's agreement.
- Oathbreaker, Reckless, Burden and Slowfoot are ordinary warnings. Oathbreaker and Reckless can shape a tale only
  as internal archetypes, when the record supports them (a departure, several falls), and rarely (10%).
- Being a tale's central character is not the same as being its hero. A serious verdict can make someone the
  subject of a cautionary tale, weighted by how much the conduct mattered: 25%; a Deserter on an unfinished run
  35%; with the player's confirmation that the departure ended the run 50%. Most tellings belong to someone else.
- Historical verdicts are never erased. Renewed trust needs at least two favorable runs since the last serious
  verdict; after one, the tale calls it a first step.
- Role rows (0.44.20): a run can have two tanks. Tank = most damage taken on a tank class; or a known Protection
  spec with 40%+ of the top damage taken; or, spec unknown, a tank class with 50%+ of the top damage taken and
  damage taken at least 75% of damage dealt. One tank card is still awarded, to the top.

## How a tale is made (the composer, 0.36; every telling since 0.37)
1. **Recorded evidence**: stats, cards, characters, votes, encounters, history.
2. **Narrative planning**: the theme (what the run was about, with an idea at its heart), the central character
   (or the company), whether there is a turning point at all, and the outcome.
3. **Narrator interpretation**: each narrator's library decides what the events mean to them.
4. **Paragraph construction**: passages that relate deeds to each other.
5. **Narrative connections**: setup and payoff (an opening idea returns in the ending; a character introduced
   through their remedies is paid off when they're used; a comeback set up early is contrasted later).
6. **Editorial review**: before a sentence is kept, the editor checks for a repeated sentence or idea, the same
   opening word twice in a row, more than two numbers in a paragraph, and fragments.

7. **One ending** (0.37): the narrator's verdict, the payoff of the opening idea, and at most one stage direction.
   No inline sign-off; a narrator with a stake in the dungeon may give the verdict last.

### What 0.37 added
- **Every Another Telling is composed.** A chosen player, pair, card or vote becomes the theme (a Walking Pharmacy
  card is a tale about preparation; a serious vote is a cautionary tale; a pair is a fellowship).
- **Deeds, not card names.** A card is told as what was done.
- **Machinery hidden.** No "made up the rest of the company" roll calls: the lead is always named, others only with
  a reason (a card, a vote, remedies, interrupts, dispels), at most three.
- **Evidence guards.** Pronouns from the character's sex ("they" when unknown); no absolutes ("every wound");
  remedies compared only when both sides were recorded; "bosses", not "fights"; a thin record stays neutral for the
  whole tale; growth only against the same role in a comparable dungeon. A departure's consequence is told only as
  recorded, and when the player confirmed the departure ended the run, the tale says so in every form.
- **Narrator rhythm.** Libraries may mark a narrator `clipped`; the editor then allows runs of short sentences.
- **The edited expansion.** Data/BankAdditions.lua adds the reviewed expansion: 1,515 lines kept, 37 dropped
  (invented events, unsupported claims, machinery phrasing), 26 fixed. Data/ComposeDeeds.lua adds deeds, hybrid
  fight/heal portraits, class payoffs and bridges.

### What 0.38 added: storytelling judgment
- **A center for every telling.** Before writing, the composer decides what makes this telling worth hearing.
  A player's telling is about who they were to the company; a card's, the deed and why it mattered; a vote's,
  the guild's chosen word; a hybrid's, how the two roles worked together, weighted by what the run actually leaned
  on; the Windfury card's, the giver, the one it strengthened, and the result. Side events are context: said once,
  or left out.
- **Shared events keep their place but change their function.** A comeback in a healer's telling is survival, in a
  tank's endurance, in the wind's strength, in the remedies' telling supply. A departure in a vote's telling sets
  the guild's two words side by side.
- **One fact, one telling.** The comeback's failed attempts and a departure are told once per tale; later lines may
  only draw a consequence from them. A hybrid's two halves are explained once.
- **One concluding idea.** The ending is the narrator's verdict or the payoff of the tale's idea, never both. A
  narrator who borrows another's library ends in their own words (their profile's verdict).
- **Lines name the facts they need.** `!req:roster` (the same company as last time), `!req:kill:<boss>`,
  `!req:after` (a boss beaten after someone left), `!req:noleaver`, `!req:cdeathless`, `!req:xkinds`,
  `!req:pairstayed`. A line whose fact isn't in the record is left out.
- **Evidence.** Remedies are counts, never moments. Invented speech and preferences were rewritten as the
  narrator's own qualified opinion. Narrator interpretation stays; a scan lists speech and motive verbs for a
  person to review, and removes nothing.
- **Galamav** has his own library (60 lines): an after-action report by a veteran rifleman, economical, now and
  then showing the person under the soldier.
- **Fixed:** the common library's `payoff` table was declared twice, which erased the endings for a person, a pair,
  a warning and a place.

### What 0.39 added: richness restored, tracking repaired
- **The adventure is the foundation.** Most standard tales follow the road: the setting and the company, the
  encounters in the order they fell, the contributions, the final encounter, a reflection. Conflict is not required.
  The composer now draws on the old writer's whole library through its editor: dungeon atmosphere and lore, the
  boss walk, class, race, spec and hybrid flavor, companions' identities and the guild's words (neutral-tier votes
  included), card deeds, level-ups, repairs, earlier expeditions (a first finish after unfinished visits is its own
  "closure" theme), and the narrator's own verdict. One central theme; supporting characters stay.
- **Lengths.** Standard 250-450 words when the record supports it, Brief 100-180, Chronicle 450-800+. No padding:
  fewer meaningless sentences, not fewer meaningful ones. A lament for a finished run walks the whole road.
- **Tracking.** The built-in meter restarts its session numbering when it is reset mid-run; fights are now read per
  "epoch", and the whole-session totals are banked across resets, so a run is reconciled over its full length.
  Confirmed and inferred attribution stay separate (Windfury seen in the totals but not credited to a fight is
  kept as inferred).
- **Tellings.** Every tale has its own id. The chat notice links the saved tale by id and title; a second notice
  announces the Company's Account. The window shows First Telling, Company's Account and Other Tellings as tabs,
  with a line saying which one is being read. Titles come from the composer (place, narrator, or a vote/contrast
  title only when its hero is in the tale). Original tellings are never rewritten.
- **Cards.** Card backs name every spell in full; damage and healing breakdowns; repair, No Time to Drink and Floor
  Inspector details. Dispels are split: Purifying Hand (Nature's Remedy for druids) for afflictions cleansed from
  the company, Power Stripped Away for enchantments stripped from the enemy, Blessed Are the Clean (Blessed Are the Clean until 0.42) for one person
  doing both in earnest. A name on neither list is placed by the dispeller's class. Rarity is unchanged until
  tracking has been confirmed in play.
- **Errors.** `/ts errors`, `/ts errors session`, `/ts errors clear`; each error carries date, time and version.
- **Fixed:** the composer's scene line clobbered the old writer's (the fallback writer could crash); a returned
  `false` counted as a consequence; a level-up was told twice; a finished run could end on "enough to matter?".

### What 0.40 added: companions remembered
- **Character continuity.** The composer knows who the reader has met. Someone already named is developed (their
  votes, their deeds, by class word when only one shares it), never introduced again. A sentence opening with the
  name the last one opened or ended with takes the pronoun (never a guessed "they").
- **Literary rules.** Encounters that aren't one creature get encounter wording (the Ring of Law is won, not
  killed). No parenthetical counts; numbers sit inside the sentence. No line opening on a bare number. Level-ups in
  prose. The closing line never repeats the final defeat. No phrase that reads as someone leaving the guild.
  A standard tale of a recorded run is never cut to an anecdote; the military account walks the ground too.
- **Identity woven into deeds.** Spec set against the role the run asked for, in one sentence with race and the
  deed ("followed the Balance tradition, though... found greater purpose in mending wounds"), once per tale.
- **Dispels.** Only catalogued names count: harmful effects cleansed from the company, or beneficial effects
  stripped from the enemy. The class proves nothing; uncatalogued names are kept for diagnostics and never count.
  Each card's back shows only its own kind; only Blessed Are the Clean shows both.
- **Evidence on card backs.** Damage and healing by ability, shares of the card's own measure, the rest as Other
  abilities. New Threads (measurement 2): equipment obtained in the run (loot, wins, trades), each with slot,
  quality and whether it was put on; gear swapped from bags never counts; older cards are Legacy, rarity unchanged.
  Deaths placed at a named boss, in other fighting, or unknown. The chain's own company and the bosses inside it.
  A repair bill only when the gear went in unworn and didn't wear afterwards; otherwise the wear alone. Older backs
  show what was recorded then, and say so; nothing is reconstructed.
- **Your Private Journal.** Dated entries, newest first, Add/Edit/Delete. Never sent; tested on every message.
- **The Company's Testimony.** Up to 500 characters per ballot, carried like the ballot (guild only), editable or
  retractable until voting closes; withdrawing the ballot retracts it; the newest version per author wins and a
  retraction can't be undone by an older copy. Not a vote. Shown by expedition on the profile. Not read by the
  storyteller.

### What 0.41 added: trustworthy numbers, one living tale
- **Safe meter reads (the 0.40 inflation, fixed).** In 0.40 a meter read taken while the game was hiding combat
  numbers (the group still fighting, the next pull begun) counted each hidden amount as 0; a total that "fell" was
  taken for a meter reset, and each one counted the meter's whole session again (13 and 14 of them in the long BRD
  runs: totals 4-8 times too high, damage taken too low). Now the meter is read only when the game allows it (out
  of combat lockdown, no addon combat restriction, not in combat), every value is checked, and a hidden value means
  "not ready": nothing from that read is kept, compared, banked or taken for a reset. Retries every 2 seconds while
  anything waits. Learned from the WoW Forever build of Details! (technique only; its code is All rights reserved).
- **The fight ledger is the number.** Each meter session is read into the run by "generation:session id" and
  replaced, never added. A session is captured only from a fully visible read; one that leaves the meter's history
  unread is missing (never zero). A meter reset is believed only from a fully visible session list starting over;
  it begins a new generation and captured fights stay. The run's last read follows the same rules and the cards wait
  for it (up to 90 seconds; then the waiting fights count as missing).
- **The whole session is a check, never a source.** Compared only between fully visible readings, banked only on a
  reset both the session list and the totals confirm. Each person's damage, healing, damage taken, interrupts and
  dispels get a reliability: exact (they agree), fights only (nothing to compare), at least (fights known missing: a
  verified minimum), unverified (they disagree with no known cause). Never the larger of the two. An unverified
  number earns no card; a verified minimum earns its card but never a personal best. /ts recon explains it all.
- **Historical repair** (/ts repair: a dry run; /ts repair apply; /ts repair undo). A 0.40 run the fault touched
  (more whole-session resets than the session list confirmed) is repaired from its own saved evidence: the fight
  count is a verified minimum, the inflated count an upper bound. A card is corrected only where that decides it
  (rarity on the steps it was originally judged by; leadership only if no one else could have had more); the rest
  stay as earned, marked Unverified (no personal best, calibration or title). Shiny and tales never change.
- **Expedition continuity.** Leaving an unfinished dungeon pauses its tale. Back within 30 minutes with companions
  from before (two, or one with the meter still counting on): it carries on. Mixed evidence, or a return later:
  "Resume Expedition / Begin Another Tale". (0.43.1) From 30 minutes to 2 hours it always asks; a pause ends only
  after 2 hours, with another dungeon, /ts end, or the answer to "A Tale Yet Untold" (Our Work Here Is Done / The
  Road Awaits / Not Every Tale Ends in Victory, asked when a tale pauses, never in combat; /ts pause asks nothing).
  Companions leaving never ends a tale. Presence is kept per person (joined, left, time away);
  nothing done while someone was away is theirs. Wear and repairs while away aren't the tale's.
- **The Company's Judgment (0.43.1).** A guild run with another TavernScribe user from the guild gets one tale,
  written by an elected author (the alphabetically first guild member in the run on 0.43.1 or later) and sealed 15
  minutes after the run, or once every user has voted or skipped. Everyone keeps the sealed tale, votes, verdicts and
  awards exactly as sent. If the author doesn't seal, the next takes over a minute later; two seals: the higher term
  wins, the other stays its writer's own telling. Votes after the seal are private and count for nothing. The
  narrator comes from the run id and Shiny is a fixed 1 in 50. A solo player writes the tale alone, as before.
- **Card corrections.** Ties: every tied leader. A leader whose number is unverified: no leadership card.
  Interrupts, cleanses and purges: everyone reaching the first step (0.42: the run's leader on each measured card is always shown, never left resting). Blessed Are the Clean is earned beside the two
  dispel cards, never instead (tiered by its weaker side once approved: settings.baneTiers). Tanking no longer
  needs a deathless run. Barely Made It needs a verified finish. Every Comeback boss, each with who was there.
  Company cards go to who was there for the deed. Fresh Meat: first recorded visit. Album filters match one real
  copy; dormant (combat-log) cards don't count toward totals or titles. A copy of a run from another client never
  drops a local award or re-rolls its Shiny. Gear: one acquisition counted once, every piece counted.
- **Healing and absorbs.** Absorbs are kept apart and never added to healing (Healing Done already holds some).
  Self-only heals and wards stay out of healing for others (Touch of the Grave added).
- **Tanking card backs.** The heaviest incoming abilities, their own recovery (abilities that can heal no one
  else), and their falls. Dodge, parry, block and mitigation aren't readable: left off, never 0. Class art: bear
  form for Bear Rug, Holy protection for Holy Punching Bag, stone for shamans.
- **Calibration.** Current, harder and prestige profiles side by side (comparison only), unverified results left
  out, percentiles, small-sample warnings, rates per minute in combat (research only: total-based cards stay total).
- **One living tale (runs finished by 0.41 on).** Votes enrich the tale with the same seed, narrator, form and
  title (a serious verdict may still reshape it); the version before the votes stays in its history; the notice
  says the company's judgment was added. Earlier runs keep their First Telling and Company's Account unchanged.
- **Literary.** Judgments in the narrator's own voice (no "ballots"); no name twice in a list; someone with a real
  share gets who they are (calling or signature ability) rather than a roster mention; a signature-ability thread
  weaves a fighter through the dungeon walk (a third thread for four or more); strangers only where no recorded run
  or guild links them.

### What 0.44 added: cards on proof, fixed steps (0.44.0-0.44.19)
- **Fixed card steps (0.44.19).** No run-length scaling; gaps widen as rarity rises (white / green / blue /
  purple / legendary). Damage 150k/400k/900k/2M/3.5M, healing 100k/300k/700k/1.5M/2.5M, damage taken
  100k/400k/900k/1.8M/3M, Windfury 20k/75k/200k/450k/800k, interrupts 10/15/35/65/110, cleanses and purges
  10/15/40/75/125, House Rules 2/5/10/20/35, On Tap 2/5/10/16/25, Bear Necessities 5k/15k/35k/70k/120k. Boss kills
  don't limit rarity. This replaces the 0.44.8 Shocker scaling.
- **Rarity follows today's steps.** A saved card is re-rated from its saved number, up or down; the number and the
  earned date never change (the evidence stays, the judgment of it moves).
- **Proof before cards (0.44.17).** A card is built only on what the game is shown to report (the `/ts meters`
  probe). Class cards (0.44.12: 82, one condition each, flat steps, per run) switch to a named fallback when the
  game hides their data, and say so on the card.
- **Dispels.** Blessed Are the Clean replaces The Cure-All and Power Stripped Away for the same person in the same
  run. Unsorted names on the meter are listed on the back, never added to the number. Cleansing-totem removals
  count only for totems seen summoned by that player.
- **Pugs.** No Fresh Meat for pugs. A returning pug earns Pull Up a Chair by earlier runs with you: 1 white,
  2 green, 5 blue, 10 purple, 20 legendary.
- **Class card backs (0.44.21).** Every class card has a back. Spell cards list the holder's spells with the card's own in gold, its share of their total and its rank, and the biggest single fight; uptime cards show minutes up of minutes in combat; count cards show the run length and how often; On Loan lists who got it. Only what the run saved; an old card without it says so in one short line.
- **Card backs.** Damage-taken cards list the four heaviest blows and "Everything else" (no self-healing or falls
  lines). On Tap names nobody as refilled (not visible). Wind at Their Backs shows Top 5 Contributors. Bear
  Necessities sits beside its holder's damage-taken card. Company cards show first on their run's tale.
- **Deaths and wipes (0.44.16).** Feign Death is not a death. A failed encounter is a wipe only when at least half
  the company died; a pull and reset is an attempt.
- **Raid tales (0.44.18).** Barrow Deeps, Hyjal Summit and Onyxia's Lair: four faction-aware narrators, 12 scenes
  chosen by what the record shows; no repeat scene twice running.
- **Votes and privacy.** Vote window folds (0.44.1); Jester is now Hearthmate (0.44.16). The addon talks only to
  group and guild (0.44.14).

### Themes (each with several approaches)
Positive: the Third Attempt, a Second Attempt, the Strength of the Company (someone left), Endurance (many falls),
the Spiritfang's Burden (any hybrid showing both sides), Preparation, the Strength We Lend, a Victory Unfinished,
Renewed Trust / a First Step, a Deed (Epic and up).
Quiet (no turning point needed, none manufactured): Familiarity, Companionship, Efficiency, Discovery, Honest Work.
Cautionary: Abandonment, the Flawed Champion, the Villain of the Tale, the Fallen Companion, the Reckless
Adventurer, the Unkept Word.

Approaches to opening: character-driven, outcome-driven, reflective (the narrator's idea), historical,
contrast-driven (only contrasts the record holds), anecdotal. The approach changes what follows: an outcome-first
opening tells the middle as how it came to that; a reflective one tests its idea and returns to it.

Relationships between deeds: complement, contrast, escalation (only with recorded times), reversal, parallel,
irony, historical comparison, confirmed consequence, reflection. Transitions need their two sides: a contrast needs
two contrasting facts, a consequence an established event, a callback something introduced.

Forms: tale, tavern anecdote, military account, character portrait, fellowship chronicle, chronicle, lament,
tragedy, cautionary tale, satirical account. Each has its own order of beats and pacing.

### Narrators
Narrators differ in rhythm, humor, interests, values, moral judgment and what they leave out, not only vocabulary:
- **Thrall**: reflective, measured, first person; honor, loyalty, what a leader asks of others.
- **Gryshka** (and Allison): conversational, warm, observant, mischievous; the table and the people at it.
- **Eitrigg**: disciplined, concise, short sentences; duty and collective responsibility. Verified for Alcaz
  Prison (The Missing Kor'kron) and Blackrock Spire (Eitrigg's Wisdom, from Warlord Goretooth, leading to Thrall
  and Rend).
- **Tran'rek**: practical, transactional; costs, returns, what something was worth.
- **Fel'zerul**: spiritual, atmospheric, foreboding; omens and what the dark remembers.
- **Neeru Fireblade**: cynical and cutting, sincere on the surface; contradictions and weakness.
Other narrators borrow the nearest temperament (tavern, veteran, cynic, mystic, gossip) with their own verdicts,
titles and sign-offs. Narrators speak only where their quest ties to the dungeon are verified.

### Storyteller duos (0.44.20)
- Durgan and Bolli (Alliance, drunk dwarves) and Harlan and Odile (Horde, bickering Forsaken) tell some dungeon
  tales, never raids. Lines come word for word from the approved duo file (Data/DuoLines.lua, generated).
- The lead tells it; the partner replies 1-3 times: the ending always gets a reply, a setback or kill may get a
  second, a third only from a beat's own reply. Replies are dropped if the lead's share of words falls under 75%.
- Every line is gated on recorded facts; rows still waiting on data are not shipped. Shared tales decide by run
  hash only, so every reader sees the same telling.

### Character identity
Class, specialization, hybrid identity (only when the run shows both sides), race (cultural flavor from verified
lore), actual role, unique accomplishments, reputation and shared history. Positive and negative portraits get
equal creative attention; a negative portrait uses the class fantasy against the conduct, never a claimed motive.

## Raid class cards, raid tales, unfinished runs (0.44.25)
- Class cards in a raid: Legendary only at a mark taken from a real raid number (about 1.5 times the best); without one, Epic is the cap.
- Raid tales name bosses and loot from the record. A night that stops before the last boss is told as progress, unless the player chose the lost battle.
- Unfinished-run popup: at once after leaving the group, after two minutes outside otherwise; never in combat.

## Role cards (0.45.0)

- Performance cards judge a role (damage, healer), never a class, per second, against others in that role in the run.
  Bosses and trash are read apart for damage. Legendary stays attainable (raid marks in `RoleCards.lua`).
- Tank cards wait until the game is shown to let add-ons read threat or dodges.

## Backlog
- Testimony in tales: attributed as one person's view, kept apart from recorded evidence and narrator
  interpretation. Private journal entries never.
- Equipment cards: Dressed for Battle (obtained and equipped), A Fortunate Find (rare), Spoils of the Depths
  (many drops), A New Edge (a new weapon equipped).
- A verified WoW Forever dispel catalogue, grown from the uncatalogued effects kept in diagnostics.
- Forms: reminiscence (growth across expeditions), letter or correspondence.
- Themes: The Mountain Remembered (returning after an earlier expedition, once earlier visits are compared reliably).
- Full libraries for more narrators (Galamav, Goretooth, Cavindra, Nara, Hadrec, Varimathras...).
- Paragraph families with more alternatives per relationship; class and spec lines throughout, not only the
  leading damage.
- Show Undiscovered filter, fellowships, class signature cards after calibration (0.42: the first verified batch).
- The canonical-tale option for older runs ("Revisit the Tale"), on request only.
- Cooperative addon data while away (company deeds supplied by another client during my absence).

## Scope rules
GuildWorks, GuildWorks_Items and Mailwright are never changed. Versions are three-part since 0.43.1 (0.44.19). Zips are TavernScribe-<version>.zip with a
TavernScribe folder inside.
