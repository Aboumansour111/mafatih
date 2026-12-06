"""Manually add sections to an item, each text cut VERBATIM from a cached source doc between two markers.
Usage: python3 tools/audit/addsec.py <spec.json>
spec: {"file": "amals", "id": "...", "doc": "docs/audit/cache/erfan/485.txt", "after": <section index or -1 for end>,
       "sections": [{"arabic": [start, end] | "", "translation": [start, end] | ""}...], "note": "..."}
[start, end]: text from the first occurrence of `start` up to and including `end` (searched after start).
Every cut must be found exactly once from the running cursor; otherwise nothing is written.
Writes native/.../<file>.json, mirrors lib/data/<file>.json, sets manifest row fixed with the note."""
import os, sys, csv, json, shutil
sys.path.insert(0, os.path.dirname(__file__))
from common import *

import re, unicodedata
MAP = str.maketrans({"ي": "ی", "ك": "ک", "ى": "ی", "ة": "ه", "أ": "ا", "إ": "ا", "آ": "ا", "ٱ": "ا", "ؤ": "و", "ئ": "ی"})
def skel(t):
    """letters-only skeleton of t plus, for each skeleton char, its index in t (diacritics/zwnj/punct ignored)."""
    out, idx = [], []
    for i, c in enumerate(t):
        if unicodedata.category(c).startswith("M") or c in "\u200c\u200d\u0640": continue
        if not (c.isalpha()): continue
        out.append(c.translate(MAP)); idx.append(i)
    return "".join(out), idx

def cut(t, se, cur):
    s, e = se
    S, I = skel(t)
    k0 = next((k for k, i in enumerate(I) if i >= cur), len(I))
    ks = S.find(skel(s)[0], k0)
    if ks < 0: sys.exit("start not found: " + s[:40])
    ke = S.find(skel(e)[0], ks)
    if ke < 0: sys.exit("end not found: " + e[:40])
    i = I[ks]
    while i > 0 and (t[i - 1] in "﴿«(" or (t[i - 1] == " " and i > 1 and t[i - 2] in "﴿«")): i -= 1
    j = I[ke + len(skel(e)[0]) - 1] + 1
    while j < len(t):  # take trailing marks and punctuation (also " ." / " ؛" after one space)
        if unicodedata.category(t[j]).startswith("M") or t[j] in ".،؛:!؟?»)﴾﴿": j += 1
        elif t[j] == " " and j + 1 < len(t) and t[j + 1] in ".،؛:!؟?»﴾": j += 1
        else: break
    return t[i:j].strip(), j

sp = json.load(open(sys.argv[1], encoding="utf-8"))
t = open(sp["doc"], encoding="utf-8").read()
cur = 0; new = []
for s in sp["sections"]:
    sec = {}
    for k in ("arabic", "translation"):
        if s[k]: sec[k], cur = cut(t, s[k], cur) if isinstance(s[k], list) else (s[k], cur)
        else: sec[k] = ""
    new.append(sec)
path = os.path.join(DATA_DIR, sp["file"] + ".json")
items = json.load(open(path, encoding="utf-8")); it = {i["id"]: i for i in items}[sp["id"]]
pos = 0 if sp["after"] == "start" else len(it["sections"]) if sp["after"] == -1 else sp["after"] + 1
it["sections"][pos:pos] = new
for x in new: print("+", x["arabic"][:60], "|", x["translation"][:60])
if "--dry" in sys.argv: sys.exit()
open(path, "w", encoding="utf-8").write(json.dumps(items, ensure_ascii=False, indent=2) + "\n")
shutil.copy(path, os.path.join("lib/data", sp["file"] + ".json"))
rows = list(csv.DictReader(open(MANIFEST, encoding="utf-8")))
for r in rows:
    if r["file"] == sp["file"] and r["id"] == sp["id"]:
        r["status"] = "fixed"; r["owner"] = r.get("owner") or "hark"; r["notes"] += "; manual fix: " + sp["note"]
w = csv.DictWriter(open(MANIFEST, "w", encoding="utf-8", newline=""), fieldnames=COLUMNS); w.writeheader(); w.writerows(rows)
print("written", sp["id"], "+%d sections" % len(new))
