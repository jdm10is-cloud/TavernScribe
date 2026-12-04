"""Upload a release zip to the TavernScribe project on CurseForge (used by the Release workflow).

Usage: python tools/curseforge_upload.py <zip> <version>

Environment:
  CF_API_TOKEN          CurseForge API token (repository secret). Not set: nothing is uploaded, exit 0.
  CF_PROJECT_ID         CurseForge project id (repository variable). Not set: nothing is uploaded, exit 0.
  CF_GAME_VERSION_ID    optional (repository variable): the game version id to use, if the automatic lookup
                        can't tell which one is WoW Forever.

Follows CurseForge's Upload API (support.curseforge.com, "CurseForge Upload API"):
  - the token goes in the X-Api-Token header;
  - GET /api/game/versions lists game versions ({id, gameVersionTypeID, name, slug});
  - POST /api/projects/{projectId}/upload-file is multipart with "metadata" (JSON) and "file";
    releaseType is "alpha", "beta" or "release"; the answer is {"id": <new file id>}.
The game version comes from "## Interface:" in the .toc (16001 -> "1.60.1"). The upload is tried as a release;
if CurseForge refuses it, it is tried once more as a beta.
"""
import json, os, re, sys, urllib.error, urllib.request, uuid

API = os.environ.get("CF_API_BASE", "https://wow.curseforge.com").rstrip("/")
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def say(msg):
    print(msg, flush=True)


def interface_to_version(n):
    # 16001 -> 1.60.1 ; 11507 -> 1.15.7 ; 100207 -> 10.2.7
    return "%d.%d.%d" % (n // 10000, (n // 100) % 100, n % 100)


def request(method, path, token, body=None, headers=None):
    h = {"X-Api-Token": token, "User-Agent": "TavernScribe-release"}
    h.update(headers or {})
    req = urllib.request.Request(API + path, data=body, headers=h, method=method)
    try:
        with urllib.request.urlopen(req, timeout=60) as r:
            return r.status, r.read().decode("utf-8", "replace")
    except urllib.error.HTTPError as e:
        return e.code, e.read().decode("utf-8", "replace")


def get_json(path, token):
    status, text = request("GET", path, token)
    if status != 200:
        return status, None, text
    try:
        return status, json.loads(text), text
    except ValueError:
        return status, None, text


def pick_game_version(token, wanted):
    override = (os.environ.get("CF_GAME_VERSION_ID") or "").strip()
    if override:
        if not override.isdigit():
            sys.exit("CF_GAME_VERSION_ID must be a number, got %r." % override)
        say("Game version: %s (from CF_GAME_VERSION_ID)." % override)
        return int(override)
    status, versions, text = get_json("/api/game/versions", token)
    if versions is None:
        sys.exit("CurseForge refused the game version list (HTTP %s): %s" % (status, text[:300]))
    matches = [v for v in versions if str(v.get("name")) == wanted]
    if len(matches) > 1:
        # several flavours share the number: keep the one whose version type says Forever
        # (/api/game/version-types isn't in the documentation, so it is only a tie-breaker)
        _, types, _ = get_json("/api/game/version-types", token)
        forever = set()
        for t in types or []:
            label = (str(t.get("name", "")) + " " + str(t.get("slug", ""))).lower()
            if "forever" in label:
                forever.add(t.get("id"))
        matches = [v for v in matches if v.get("gameVersionTypeID") in forever] or matches
    if len(matches) == 1:
        v = matches[0]
        say("Game version: %s (id %s, type %s)." % (wanted, v.get("id"), v.get("gameVersionTypeID")))
        return int(v["id"])
    near = [v for v in versions if str(v.get("name", "")).startswith(wanted.rsplit(".", 1)[0] + ".")]
    listing = "; ".join("%s id=%s type=%s" % (v.get("name"), v.get("id"), v.get("gameVersionTypeID")) for v in (matches or near)[:20])
    sys.exit("Can't tell which CurseForge game version is %s (%s). Set the repository variable CF_GAME_VERSION_ID "
             "to the right id. Candidates: %s" % (wanted, "several match" if matches else "none match", listing or "none"))


def multipart(metadata, path):
    boundary = "----TavernScribe" + uuid.uuid4().hex
    name = os.path.basename(path)
    with open(path, "rb") as fh:
        data = fh.read()
    parts = [
        ("--%s\r\nContent-Disposition: form-data; name=\"metadata\"\r\nContent-Type: application/json\r\n\r\n" % boundary).encode()
        + json.dumps(metadata).encode("utf-8") + b"\r\n",
        ("--%s\r\nContent-Disposition: form-data; name=\"file\"; filename=\"%s\"\r\nContent-Type: application/zip\r\n\r\n"
         % (boundary, name)).encode() + data + b"\r\n",
        ("--%s--\r\n" % boundary).encode(),
    ]
    return b"".join(parts), "multipart/form-data; boundary=" + boundary


def upload(token, project, path, metadata):
    body, ctype = multipart(metadata, path)
    return request("POST", "/api/projects/%s/upload-file" % project, token, body, {"Content-Type": ctype})


def main():
    if len(sys.argv) < 3:
        sys.exit("Usage: curseforge_upload.py <zip> <version>")
    path, version = sys.argv[1], sys.argv[2]
    token = (os.environ.get("CF_API_TOKEN") or "").strip()
    project = (os.environ.get("CF_PROJECT_ID") or "").strip()
    if not token or not project:
        say("CurseForge upload skipped: %s not set." % " and ".join(
            n for n, v in (("the CF_API_TOKEN secret", token), ("the CF_PROJECT_ID variable", project)) if not v))
        return 0
    if not project.isdigit():
        sys.exit("CF_PROJECT_ID must be the project's number, got %r." % project)

    toc = open(os.path.join(ROOT, "TavernScribe", "TavernScribe.toc"), encoding="utf-8-sig").read()
    interface = int(re.search(r"^## Interface:\s*(\d+)", toc, re.M).group(1))
    game_version = pick_game_version(token, interface_to_version(interface))

    meta = {
        "changelog": "TavernScribe %s for WoW Forever." % version,
        "changelogType": "text",
        "displayName": "TavernScribe %s" % version,
        "gameVersions": [game_version],
        "releaseType": "release",
    }
    status, text = upload(token, project, path, meta)
    # a bad token or a wrong project id won't be helped by a beta; any other refusal is tried once as a beta
    if status in (401, 404):
        sys.exit("CurseForge upload failed (HTTP %s): %s" % (status, text[:500]))
    if not 200 <= status < 300:
        say("CurseForge refused the upload as a release (HTTP %s): %s" % (status, text[:500]))
        say("Trying again as a beta.")
        meta["releaseType"] = "beta"
        status, text = upload(token, project, path, meta)
    if not 200 <= status < 300:
        sys.exit("CurseForge upload failed (HTTP %s): %s" % (status, text[:500]))
    try:
        fid = json.loads(text).get("id")
    except ValueError:
        fid = None
    say("Uploaded to CurseForge as a %s: file id %s." % (meta["releaseType"], fid))
    return 0


if __name__ == "__main__":
    sys.exit(main())
