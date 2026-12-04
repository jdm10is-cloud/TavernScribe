# TavernScribe

A WoW Forever addon: tales of your dungeon runs, collectible award cards, and a memory for the adventurers
you meet. A GuildWorks companion that also works on its own. See `TavernScribe/README.md` for what it does.

## Install
- **WowUp (keeps it updated):** in WowUp, choose your WoW Forever installation, then Get Addons > Install from URL,
  and paste this repository's address.
- **By hand:** download `TavernScribe-<version>-forever.zip` from Releases and unzip it into
  `World of Warcraft\_forever_\Interface\AddOns`.

## Making a release
1. Set `## Version:` in `TavernScribe/TavernScribe.toc` (for example `0.44`) and commit.
2. Create the tag `v0.44` on that commit and push it (GitHub Desktop: History, right-click the commit,
   Create Tag, then Push).
3. The Release workflow builds `TavernScribe-0.44-forever.zip` and `release.json` and publishes the release.
   It stops if the tag and the `.toc` version differ.

To build the same zip locally: `python tools/package.py` (output in `dist/`).

## Layout
- `TavernScribe/`: the addon exactly as it is installed.
- `tools/package.py`: builds the release zip and `release.json` (used by the workflow).
- `.github/workflows/release.yml`: the release workflow.
