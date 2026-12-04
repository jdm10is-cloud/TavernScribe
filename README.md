# TavernScribe

A WoW Forever addon: tales of your dungeon runs, collectible award cards, and a memory for the adventurers
you meet. A GuildWorks companion that also works on its own. See `TavernScribe/README.md` for what it does.

## Install
- **CurseForge app:** search for TavernScribe under WoW Forever (once the CurseForge project below is set up).
- **WowUp (keeps it updated):** in WowUp, choose your WoW Forever installation, then Get Addons > Install from URL,
  and paste this repository's address.
- **By hand:** download `TavernScribe-<version>-forever.zip` from Releases and unzip it into
  `World of Warcraft\_forever_\Interface\AddOns`.
- **Its own updater (Windows):** install by hand once, then use the updater below. Use one way of updating, not
  several (the updater, WowUp and the CurseForge app would each replace the folder).

## The TavernScribe updater (Windows)
Three files in the `TavernScribe` addon folder:
- **Check for updates now.bat**: checks once. If a newer release is out, it downloads it, saves your current copy
  as a backup and installs the new one.
- **Turn on auto-update.bat**: from then on, a check runs each time Windows starts, in a small minimized window
  that closes itself.
- **Turn off auto-update.bat**: stops that.

Good to know:
- It installs only from this repository's GitHub Releases (the `TavernScribe-<version>-forever.zip` file), and only
  a version newer than yours. It checks the zip first (one `TavernScribe` folder, with a `.toc` whose version
  matches the release) and refuses it otherwise.
- If World of Warcraft is running, it changes nothing and updates next time.
- It never touches your saved data or game settings (they live in the game's `WTF` folder, which it never opens),
  and it never edits the `.toc`.
- The last 3 copies it replaced are kept in `%LOCALAPPDATA%\TavernScribeUpdater\backups`; to go back, copy one
  over the `TavernScribe` folder. Its log is `%LOCALAPPDATA%\TavernScribeUpdater\updater.log`.
- If you remove TavernScribe, the next startup check turns auto-update off by itself.
- The repository must be public: the updater asks GitHub without signing in. (A private repository would need a
  GitHub token stored on the gaming PC, which this updater doesn't do.)
- The repository it uses is set in one line at the top of `updater.ps1` (`$Repo`).
- If Windows warns about the .bat files the first time, choose "More info" then "Run anyway", or before unzipping,
  right-click the downloaded zip, Properties, tick "Unblock", OK.

## Making a release
1. Set `## Version:` in `TavernScribe/TavernScribe.toc` (for example `0.44`) and commit.
2. Create the tag `v0.44` on that commit and push it (GitHub Desktop: History, right-click the commit,
   Create Tag, then Push).
3. The Release workflow builds `TavernScribe-0.44-forever.zip` and `release.json` and publishes the release.
   It stops if the tag and the `.toc` version differ.

4. If CurseForge is set up (below), the same zip is uploaded there too, for the CurseForge app. Until it is set
   up, that step says "skipped" and the release still succeeds.

To build the same zip locally: `python tools/package.py` (output in `dist/`).

## CurseForge (one-time setup)
1. **Create the project.** Sign in at https://authors.curseforge.com with your CurseForge account, create a new
   project for World of Warcraft named TavernScribe, and fill in its description. CurseForge may review a new
   project before it is public. Open the project's overview page and note its **Project ID** (a number).
2. **Create an API token.** At https://authors.curseforge.com/#/settings/api-tokens, generate a token (name it
   "TavernScribe GitHub"). Copy it straight away: you'll paste it in the next step, and nowhere else.
3. **Give GitHub the token and the project ID.** On GitHub, open this repository, then Settings > Secrets and
   variables > Actions.
   - Secrets tab, New repository secret: name `CF_API_TOKEN`, value the token.
   - Variables tab, New repository variable: name `CF_PROJECT_ID`, value the Project ID.
4. Push the next version tag as usual. The Release workflow's "Upload to CurseForge" step reports the file it
   uploaded. It uploads as a release; if CurseForge refuses a release for WoW Forever, it uploads as a beta (in the
   CurseForge app, set TavernScribe to accept beta files in that case).

The game version is looked up from `## Interface:` in the `.toc` (16001 is 1.60.1). If that step ever says it can't
tell which game version to use, it lists the candidates: add a repository variable `CF_GAME_VERSION_ID` with the
right id.

## Layout
- `TavernScribe/`: the addon exactly as it is installed (including `updater.ps1` and the three updater .bat files).
- `tools/package.py`: builds the release zip and `release.json` (used by the workflow).
- `tools/curseforge_upload.py`: uploads the zip to CurseForge (used by the workflow).
- `.github/workflows/release.yml`: the release workflow.
