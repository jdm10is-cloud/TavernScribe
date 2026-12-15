# TavernScribe handoff

Read this first in every new thread. Keep it short: overwrite it with each release (history lives in CHANGELOG.md,
lasting rules in TavernScribe/DESIGN.md).

## Current state (2026-12-15)
- **Release:** 0.44.23, committed and tagged `v0.44.23` locally. NOT on GitHub yet: this machine has no GitHub
  sign-in, so it still needs `git push origin main v0.44.20 v0.44.21 v0.44.22 v0.44.23` (GitHub main had 0.44.21).
- **Release steps:** commit, tag `v<version>`, push the tag (GitHub Desktop only pushes tags made in Desktop; a
  command-line tag needs `git push origin v<version>`). Zip: `python tools/package.py` -> dist/.
- **Tests:** test_ts65 (House Special size variants, shared copies, past-run rework, undo, back) passes 19/19.
  test_ts64 (0.44.22's one-warlock rule) is retired: that rule is gone. The rest fails exactly as on 0.44.22
  (old step tests 37/38/40/50/52, 58, 59; 20-35 vary). Run with `uv run -p 3.12 --with lupa` and
  TS_DIR=<repo>/TavernScribe (no prebuilt lupa for 3.15 on Windows).
- **Never touched:** GuildWorks, GuildWorks_Items, Mailwright. Card steps unchanged except the new House Special
  10/20/40-man variants (user's call, 2026-12-15). Second Helping raid steps 50K/95K/180K/265K/345K proposed by
  MausBot, NOT approved or built.

## Waiting on an in-game check (no game client here)
- 0.44.23 House Special: at login after updating, one chat line says how many old House Special cards were removed
  and how many shared ones given. The Dec 14 Onyxia run should show ONE "House Special (40-man)", Common at 10,800,
  in each warlock's collection marked shared, with no Legendary copies left. `/ts housespecial undo` puts the old
  ones back. A dungeon with a warlock: "House Special (5-man)", same steps as before. Back: who shares it, "not
  proof", stones used, "40-man card: N people in the group". Check the variant names fit on the card and in lists.
- Flip Second Helping, Walk It Off and Bear Necessities: spells listed with the card's own in gold, its % of their
  healing and rank, "Most in one fight", grey note line (Walk It Off's Gore Drinker). Flip any count card
  (e.g. Library Voice) and an uptime card (Peel Here): run length / how often, minutes up of minutes in combat.
- Old class cards from before 0.44.21 runs: a short honest line, never blank.
- From 0.44.20: off-tank leads with Tank on the vote screen; `/ts duos always` duo tales look right.
- Still open from 0.44.19: re-rated saved cards, Bear Necessities placement, Pull Up a Chair, On Tap and House Rules
  backs, `/ts meters` probe results.

## Next
- Card steps once the user picks (dungeon vs raid, Second Helping, purges/consumables audit).
