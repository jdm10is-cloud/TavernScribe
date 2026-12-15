# TavernScribe handoff

Read this first in every new thread. Keep it short: overwrite it with each release (history lives in CHANGELOG.md,
lasting rules in TavernScribe/DESIGN.md).

## Current state (2026-12-14)
- **Release:** 0.44.22, committed and tagged `v0.44.22` locally. NOT on GitHub yet: this machine has no GitHub
  sign-in, so 0.44.20-0.44.22 still need `git push origin main`, `git push origin v0.44.20 v0.44.21 v0.44.22`.
- **Release steps:** commit, tag `v<version>`, push the tag (GitHub Desktop only pushes tags made in Desktop; a
  command-line tag needs `git push origin v<version>`). Zip: `python tools/package.py` -> dist/.
- **Tests:** test_ts64 (House Special: one warlock at most, none when the maker is unknown, past-run cleanup and
  undo, the back) and test_ts63 pass; the rest of the suite fails exactly as on 0.44.21 (old step tests 37/38/40/50/52,
  58, 59; 20-35 vary run to run). Run with `uv run -p 3.12 --with lupa` (no prebuilt lupa for 3.15 on Windows).
- **Never touched:** GuildWorks, GuildWorks_Items, Mailwright. Card steps unchanged (user still deciding; MausBot
  has proposed Second Helping raid steps 50K/95K/180K/265K/345K, not built).

## Waiting on an in-game check (no game client here)
- 0.44.22 House Special: at login after updating, one chat line says how many extra House Special cards were
  removed; the Onyxia run from Dec 14 should have none left (several warlocks, maker not recorded). `/ts housespecial
  undo` puts them back. Next run with a warlock in YOUR party making stones (Create Healthstone) during the run: only
  that warlock gets it. Check that party casts are readable at all (`/ts meters` probe: casts from party, not secret).
  Front text fits on two lines; back lists group total, stones used and why they hold it.
- Flip Second Helping, Walk It Off and Bear Necessities: spells listed with the card's own in gold, its % of their
  healing and rank, "Most in one fight", grey note line (Walk It Off's Gore Drinker). Flip any count card
  (e.g. Library Voice) and an uptime card (Peel Here): run length / how often, minutes up of minutes in combat.
- Old class cards from before 0.44.21 runs: a short honest line, never blank.
- From 0.44.20: off-tank leads with Tank on the vote screen; `/ts duos always` duo tales look right.
- Still open from 0.44.19: re-rated saved cards, Bear Necessities placement, Pull Up a Chair, On Tap and House Rules
  backs, `/ts meters` probe results.

## Next
- Card steps once the user picks (dungeon vs raid, Second Helping, purges/consumables audit).
