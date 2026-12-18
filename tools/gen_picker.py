"""Builds TavernScribe/Data/PickerVoices.lua from the three reviewed voice files in tools/picker-voices/ (ChatGPT's
drafts, approved 2026-12-18). The text is taken as written (curly quotes made straight). Run:  python tools/gen_picker.py

Each line gets a premise only when the saved run record can confirm everything it says (PREMISE below). Every other
line is written to the waiting list with the reason, and the add-on never uses it."""
import json, os, re
here = os.path.dirname(os.path.abspath(__file__))
SRC = os.path.join(here, "picker-voices")
FILES = ["TavernScribe-Muradin-Uther-Brann-voice-profiles.md", "TavernScribe-Bolvar-Tyrande-voice-profiles.md",
         "TavernScribe-21-picker-voice-drafts.md"]
KEYS = {"Muradin": "muradin", "Uther": "uther", "Brann": "brann", "Bolvar": "bolvar", "Tyrande": "tyrande",
        "Jaina": "jaina", "Magni": "magni", "Gelbin": "mekkatorque", "Mathias": "shaw", "Tirion": "tirion",
        "Thrall": "thrall", "Sylvanas": "sylvanas", "Vol": "voljin", "Cairne": "cairne", "High Overlord": "saurfang",
        "Hamuul": "hamuul", "Gazlowe": "gazlowe", "Varimathras": "varimathras", "Rexxar": "rexxar", "Eitrigg": "eitrigg",
        "Balnazzar": "balnazzar", "Celebras": "celebras", "Keeper Remulos": "remulos", "Marin": "marin",
        "Chromie": "chromie", "Gatekeeper": "rageroar"}
# (voice key, label) -> premise. Premises the record confirms:
#   interrupt   one fighter interrupted at least one cast (the line is told about the party's top interrupter)
#   interrupt2  one fighter interrupted two or more casts
#   wipekill    a boss wiped the party at least once and was killed later in the run
#   wipekill1   the same, with exactly one wipe on that boss (the line says "first attempt ... second")
#   finished    the run was completed
# "guilds" in a premise: the line speaks of "your guildmates", so the run needs two or more guildmates
PREMISE = {
    ("jaina", "Interrupted a cast"): "interrupt",
    ("mekkatorque", "Clean interrupt"): "interrupt",
    ("mekkatorque", "Interrupted consecutive casts"): "interrupt2",
    ("shaw", "Interrupt prevented a cast"): "interrupt",
    ("thrall", "Interrupted a cast"): "interrupt",
    ("sylvanas", "Interrupted a cast"): "interrupt",
    ("voljin", "Interrupted a dangerous cast"): "interrupt",
    ("gazlowe", "Interrupted a cast"): "interrupt",
    ("varimathras", "Interrupted a cast"): "interrupt",
    ("varimathras", "Stopped two successive casts"): "interrupt2",
    ("eitrigg", "Interrupted a cast"): "interrupt",
    ("balnazzar", "Interrupted a cast"): "interrupt",
    ("chromie", "Stopped a cast"): "interrupt",
    ("jaina", "Recovered after a bad pull"): "wipekill",
    ("thrall", "Recovered after a wipe"): "wipekill guilds",
    ("saurfang", "Regrouped after defeat"): "wipekill guilds",
    ("balnazzar", "Recovered from defeat"): "wipekill",
    ("celebras", "Regrouped after a loss"): "wipekill guilds",
    ("chromie", "Changed course after a loss"): "wipekill1",
    ("jaina", "Completed the run"): "finished",
}
# the one accepted line whose fighter is written as "her": told about a man, the same line with "him"
MALE = {("varimathras", "Interrupted a cast"): ("of her to", "of him to")}
# why a supported-looking label was still parked
WHY = {
    ("brann", "A clean interruption"): "names a shield bash; the record has the interrupt, not the ability",
    ("bolvar", "Interrupting a cast"): "names a shield strike; the record has the interrupt, not the ability",
    ("saurfang", "Interrupted with a shield"): "names a shield; the record has the interrupt, not the ability",
    ("marin", "Interrupted a cast"): "names a shield; the record has the interrupt, not the ability",
    ("mekkatorque", "Second attempt succeeded"): "says the strike missed them; no dodge event",
    ("thrall", "Regrouped after a failed fight"): "says who called the party back; no event",
    ("cairne", "Regrouped after a loss"): "a named guildmate asked the party; no event",
    ("eitrigg", "Recovered after a failed charge"): "says they listened to the healer; no healer event",
    ("eitrigg", "Admitted a bad pull and regrouped"): "says whose pull it was; no pull event",
    ("tyrande", "Regrouping after a loss"): "a woman fell and was called by name; no event for who called",
    ("magni", "Guildmate landed the killing blow"): "killing blows are not recorded",
}
TANKFELL = "says who took over after the tank fell; the death is recorded, the takeover is not"

def straight(s):
    return s.replace("’", "'").replace("‘", "'").replace("“", '"').replace("”", '"').replace("—", "--")

def keyOf(voice):
    for k, v in KEYS.items():
        if voice.startswith(k): return v
    raise SystemExit("no key for voice " + voice)

def parse():
    out = []; voice = None; slot = None
    for f in FILES:
        lines = open(os.path.join(SRC, f), encoding="utf-8").read().split("\n")
        third = f == FILES[2]
        for i, l in enumerate(lines):
            if l.startswith("## ") and not third: voice = l[3:].strip(); slot = None; continue
            if l.startswith("## ") and third: voice = None; slot = None; continue
            if l.startswith("### "):
                h = l[4:].strip()
                if third: voice = h; slot = None
                else:
                    hl = h.lower()
                    slot = "home" if hl.startswith("home") else "visiting" if hl.startswith("visiting") else "rival" if hl.startswith("rival") else None
                continue
            if l.startswith("#### "):
                hl = l[5:].lower(); slot = "visiting" if "visit" in hl else "rival" if ("rival" in hl or "faction" in hl or "attitude" in hl or "either" in hl) else None
                continue
            m = re.match(r"^\d+\.\s+(?:\*\*(.+?)\*\*\s*)?(.*)$", l)
            if m and slot and voice:
                lab = (m.group(1) or "").strip().rstrip("."); txt = m.group(2).strip()
                if not txt:
                    j = i + 1
                    while not lines[j].strip(): j += 1
                    txt = lines[j].strip()
                s = slot
                if lab.lower().startswith("either faction"): s = "either"; lab = lab.split("·", 1)[1].strip()
                txt = straight(txt.strip()).strip('" ')
                out.append(dict(key=keyOf(voice), slot=s, label=straight(lab) or "Home memory", text=txt))
    return out

def q(s): return '"' + s.replace("\\", "\\\\").replace('"', '\\"') + '"'

def main():
    L = parse()
    use, wait = {}, {}
    for x in L:
        k = (x["key"], x["label"])
        p = PREMISE.get(k)
        if p:
            e = dict(slot=x["slot"], label=x["label"], premise=p.split()[0], guilds=" guilds" in " " + p, text=x["text"])
            if k in MALE: e["textM"] = x["text"].replace(*MALE[k])
            use.setdefault(x["key"], []).append(e)
        else:
            if x["slot"] == "home": why = "home memory; no home dungeon is assigned to this voice yet"
            elif k in WHY: why = WHY[k]
            elif re.search(r"tank|shield bearer|took over|took the weight|first shield", x["label"] + " " + x["text"], re.I) and re.search(r"fell|falls|fall|dropped", x["label"] + " " + x["text"], re.I): why = TANKFELL
            else: why = "waiting on an event the run record does not save"
            wait.setdefault(x["key"], []).append(dict(slot=x["slot"], label=x["label"], why=why, text=x["text"]))
    missing = set(PREMISE) - {(x["key"], x["label"]) for x in L}
    if missing: raise SystemExit("premise for a line not in the files: %r" % missing)
    o = ["-- TavernScribe 0.45.12: the picker voices' own lines. GENERATED by tools/gen_picker.py from tools/picker-voices/*.md;",
         "-- edit the voice files or the generator, never this file. Lines are TavernScribe's own writing in the narrator's voice.",
         "-- lines: used only when the saved run confirms the premise (Retell.lua, Plan:retellPickerBeat).",
         "-- waiting: lines that need an event the run record does not save. Never used; kept for when the event exists.",
         "local ADDON, TS = ...", "TS.PICKER_LINES = {"]
    def emit(tab, fields):
        for key in sorted(tab):
            o.append("    %s = {" % key)
            for e in tab[key]:
                parts = []
                for f in fields:
                    v = e.get(f)
                    if v is None: continue
                    parts.append("%s = %s" % (f, "true" if v is True else "false" if v is False else q(v)))
                o.append("        { " + ", ".join(parts) + " },")
            o.append("    },")
    emit(use, ["slot", "premise", "guilds", "label", "text", "textM"])
    o.append("}")
    o.append("TS.PICKER_WAITING = {")
    emit(wait, ["slot", "label", "why", "text"])
    o.append("}")
    path = os.path.join(here, "..", "TavernScribe", "Data", "PickerVoices.lua")
    open(path, "w", encoding="utf-8", newline="\n").write("\n".join(o) + "\n")
    nu = sum(len(v) for v in use.values()); nw = sum(len(v) for v in wait.values())
    print("lines", len(L), "used", nu, "waiting", nw)
    allk = sorted(set(x["key"] for x in L))
    print("voices", len(allk), "with no usable line:", [k for k in allk if k not in use])
    from collections import Counter
    print(Counter(w["why"] for v in wait.values() for w in v))

if __name__ == "__main__": main()
