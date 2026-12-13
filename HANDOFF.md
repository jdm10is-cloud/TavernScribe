# TavernScribe handoff

Read this first in every new thread. Keep it short: overwrite it with each release (history lives in CHANGELOG.md,
lasting rules in TavernScribe/DESIGN.md).

## Current state (2026-12-13)
- **Release:** 0.44.19, on GitHub `main` (75a78ab) with tag `v0.44.19` pushed.
- **Release steps:** commit, tag `v<version>`, push the tag (GitHub Desktop only pushes tags made in Desktop; a
  command-line tag needs `git push origin v<version>`). Zip: TavernScribe-<version>.zip with a TavernScribe folder.
- **Tests:** full suite shows only ts35's 3 by-design failures; stress `bad: 0`.
- **Never touched:** GuildWorks, GuildWorks_Items, Mailwright.

## Waiting on an in-game check (no game client here)
- Saved cards re-rated under the 0.44.19 steps: a 67-interrupt Shocker should now show Purple (65), not Legendary.
- Bear Necessities shows beside its holder's damage-taken card, with a number even when the fights read missed it.
- A pug returning for a second run earns Pull Up a Chair (green); a first-time pug earns no Fresh Meat.
- On Tap and House Rules backs read correctly; Wind at Their Backs shows "Top 5 Contributors".
- `/ts meters` probe results (0.44.17): paste them back, so cards are built only on what the game shows
  (totem cleanses as SPELL_DISPEL, Feign Death, encounter events).

## Next
- Nothing in progress. Pick from the Backlog in DESIGN.md, or the next in-game report.
