# TavernScribe handoff

Read this first in every new thread. Keep it short: overwrite it with each release (history lives in CHANGELOG.md,
lasting rules in TavernScribe/DESIGN.md).

## Current state (2026-12-13)
- **Release:** 0.44.20, on GitHub `main` with tag `v0.44.20` pushed.
- **Release steps:** commit, tag `v<version>`, push the tag (GitHub Desktop only pushes tags made in Desktop; a
  command-line tag needs `git push origin v<version>`). Zip: TavernScribe-<version>.zip with a TavernScribe folder.
- **Tests:** full suite matches 0.44.19 (no new failures); test_ts62 (two tanks, duos, 160-tale stress) all pass.
  The test login sets duos off unless TS_DUOS is set, so older tests keep the usual tellers.
- **Never touched:** GuildWorks, GuildWorks_Items, Mailwright. Card steps unchanged (user still deciding).

## Waiting on an in-game check (no game client here)
- Two-tank run: the off-tank (like Been Outside, Protection Paladin) leads with Tank on the vote screen, same as the
  main tank. A fury warrior or a melee who took a cleave still leads with Damage.
- `/ts duos always`, then a dungeon tale: Durgan and Bolli (Alliance) or Harlan and Odile (Horde), gold speaker
  names, grey stage directions, the partner speaks 1-3 times. `/ts diag` shows the rows used and the lead's share.
  `/ts duos some` returns to about 1 in 3.
- Still open from 0.44.19: re-rated saved cards, Bear Necessities placement, Pull Up a Chair, On Tap and House Rules
  backs, `/ts meters` probe results.

## Next
- Nothing in progress. Pick from the Backlog in DESIGN.md, or the next in-game report.
