# TavernScribe handoff

Read this first in every new thread. Keep it short: overwrite it with each release (history lives in CHANGELOG.md,
lasting rules in TavernScribe/DESIGN.md).

## Current state (2026-12-30)

**0.45.20 (committed on main, not pushed or tagged, not tried in game):** pug-only join notices (UI/Recognition.lua
QueueRecognition: roster wait 5 s, unknown-guild joins dropped until the roster loads, presence recheck; Players.lua
TS:IsGuildmate roster + guild name), independent Onyxia Bring It Down (20 s boss) / Clean Sweep (60 s trash) gates
(RoleCards.lua), and Wailing Caverns focused retellings for Nara, Nalpak, Shaw and Tyrande (RetellFocus.lua, hooked
from Compose.lua). Offline: h/test_ts79-81 pass; full suite matches the 0.45.19 baseline.
- In-game checks: guild raid stays silent and a real pug gets exactly one notice; /reload stays quiet; how long the
  roster takes to load on Forever; Onyxia runs with an uncertain boss/trash split; retellings in the tale window.
- Known limits: no signal that Naralex woke (Nalpak thanks them for Mutanus only); a pug sharing a guildmate's first
  name is treated as a guildmate.

## Previous state (2026-12-22)

**0.45.19 (committed, not pushed, not tried in game):** raid healer and tank votes
(Votes.lua TS.RAID_TANK, TS.RaidHealFloor), raid role tiers (Awards.lua RoleTier), Onyxia tiers for Clear the Floor
and Arcane Invoices (ClassCards.lua RAID_TIERS.onyxia), a cap of 3 copies per title (TS.TALE_COPY_CAP), copy quote
pools (RoleCards.lua TS.CARD_QUOTE_POOL), first-page role cards (TS.FirstPageRoles), Windfury ribbon and name
shrink (UI/Card.lua), and opening deaths for Onyxia (Tracker.lua TS.OpeningDeaths, RaidTales.lua S.O2).
Checked offline against the 2026-12-22 Onyxia dump (harness test_ts75.py, legacy75.py).
- In-game checks: the "Raid Shamans" ribbon and long-name shrink (string widths), the holder tooltip, encStarts
  and deathLog timing on a real Onyxia pull, copy quote lines in The Tale, the first page showing a tank and a
  healer card. Wrinkle's Arcane Invoices: 242,367 in game vs 154,033 offline (Elbow Room took the Arcane
  Explosion share in the fixture); check which card the next mage run gets.
- Bring It Down / Clean Sweep Onyxia steps (RoleCards.lua TS.ROLE_TIERS) are trial values; the offline fixture's
  boss/trash split is not the real one (the dump had no boss fight marked), so check the real card rarities next run.
- Ribbon: names are cut with "..." by TS.FitName using GetStringWidth; check Quarentor Hyperttensor in game.
- Default thresholds to calibrate: heal floor 10% / 1,000; tank Uncommon 3x median; Clear the Floor Onyxia
  Common/Uncommon 2k/7k; Arcane Invoices Legendary 360k; other-raid Clear the Floor ladder topping out at 50k.
