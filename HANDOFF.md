# TavernScribe handoff

Read this first in every new thread. Keep it short: overwrite it with each release (history lives in CHANGELOG.md,
lasting rules in TavernScribe/DESIGN.md).

## Current state (2026-12-22)

**0.45.19 (branch cards-0.45.19, committed locally, not pushed, not tried in game):** raid healer and tank votes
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
