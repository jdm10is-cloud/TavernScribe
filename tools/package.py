"""Build the release files for TavernScribe.

Usage: python tools/package.py [tag]
  - Reads the version from TavernScribe/TavernScribe.toc (## Version) and the game build from ## Interface.
  - If a tag is given (e.g. v0.43), it must equal "v" + that version, so a release never ships a mismatched .toc.
  - Writes dist/TavernScribe-<version>-forever.zip (the addon's TavernScribe/ folder at the zip root)
    and dist/release.json (the BigWigs-packager metadata WowUp reads to pick the WoW Forever file).
The GitHub release workflow runs this same script, so a local run builds exactly what a release attaches.
"""
import json, os, re, sys, zipfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ADDON = os.path.join(ROOT, "TavernScribe")
DIST = os.path.join(ROOT, "dist")

toc = open(os.path.join(ADDON, "TavernScribe.toc"), encoding="utf-8-sig").read()
version = re.search(r"^## Version:\s*(\S+)", toc, re.M).group(1)
interface = int(re.search(r"^## Interface:\s*(\d+)", toc, re.M).group(1))

tag = sys.argv[1] if len(sys.argv) > 1 else None
if tag and tag != "v" + version:
    sys.exit("Tag %s does not match the .toc version %s (expected v%s)." % (tag, version, version))

os.makedirs(DIST, exist_ok=True)
name = "TavernScribe-%s-forever.zip" % version
out = os.path.join(DIST, name)
count = 0
with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as z:
    for folder, dirs, files in os.walk(ADDON):
        dirs.sort()
        for f in sorted(files):
            p = os.path.join(folder, f)
            z.write(p, "TavernScribe/" + os.path.relpath(p, ADDON).replace(os.sep, "/"))
            count += 1

meta = {"releases": [{"name": "TavernScribe", "version": version, "filename": name, "nolib": False,
                      "metadata": [{"flavor": "forever", "interface": interface}]}]}
with open(os.path.join(DIST, "release.json"), "w", encoding="utf-8") as fh:
    json.dump(meta, fh, indent=2)

print("built %s (%d files, interface %d)" % (name, count, interface))
if os.environ.get("GITHUB_OUTPUT"):
    with open(os.environ["GITHUB_OUTPUT"], "a", encoding="utf-8") as fh:
        fh.write("version=%s\nzip=dist/%s\n" % (version, name))
