# TavernScribe handoff

Read this first in every new thread. Keep it short: overwrite it with each release (history lives in CHANGELOG.md,
lasting rules in TavernScribe/DESIGN.md).

## Current state (2026-12-15)
- **Release:** 0.44.24, committed and tagged `v0.44.24` locally. NOT on GitHub yet: this machine has no GitHub
  sign-in, so it still needs `git push origin main v0.44.20 v0.44.21 v0.44.22 v0.44.23 v0.44.24`.
- **Release steps:** commit, tag `v<version>`, push the tag (GitHub Desktop only pushes tags made in Desktop; a
  command-line tag needs `git push origin v<version>`). Zip: `python tools/package.py` -> dist/.
- **Tests:** test_ts66 (Onyxia, Barrow Deeps, the four dungeon brackets, floor removal, Second Helping, re-rating)
  passes 33/33. Full suite: identical to 0.44.23 (old step tests 37/38/40/50/52/58/59 and v11 fail the same way,
  same FAIL counts). Run with `uv run -p 3.12 --with lupa` and TS_DIR=<repo>/TavernScribe.
- **Never touched:** GuildWorks, GuildWorks_Items, Mailwright.
- **Steps (0.44.24):** raid tables for Onyxia and Barrow Deeps, dungeon tables by level below 56 (Awards.lua,
  TS.RAID_STEPS / TS.DUNGEON_BRACKETS / TS.DUNGEON_COUNT_STEPS / TS:RunSteps). Provisional; the user expects to
  beat some in play and will send saved files. Reputation runs: nothing special (user's call).

## Waiting on an in-game check (no game client here)
- 0.44.24 steps: after an Onyxia run, a white (Common) damage/healing/tank card can appear at level 60; a 2M damage
  night should be Epic, not Legendary. Barrow Deeps: 6 interrupts earns nothing, 8 is Common. A level 30 dungeon:
  115k damage is Uncommon. Old Onyxia cards in the collection may now show a lower colour (most were Uncommon+
  by the floor). The collection's rarity ladder tooltip still shows the general steps, not the run's own table.
- Second Helping in a raid: Legendary only at 345,000; an old raid Legendary (over 12k) now shows lower.
- 0.44.23 House Special: one chat line at login about old cards removed/shared ones given; Onyxia shows one
  "House Special (40-man)" Common at 10,800; `/ts housespecial undo`; variant names fit on the card.
- Flip Second Helping, Walk It Off, Bear Necessities, a count card and an uptime card: backs read right.
- Old class cards from before 0.44.21 runs: a short honest line, never blank.
- From 0.44.20: off-tank leads with Tank on the vote screen; `/ts duos always` duo tales look right.
- Still open from 0.44.19: Bear Necessities placement, Pull Up a Chair, On Tap and House Rules backs, `/ts meters`.

## Next
- Raise steps from the user's own saved files after tonight's raid. `/ts calibrate` still compares against the
  general table only.
