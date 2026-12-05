"""Replace a range of an item's sections with sections cut VERBATIM from a cached source doc (same cut rules as addsec.py).
Usage: python3 tools/audit/rebuild.py <spec.json> [--dry]
spec: {"file","id","doc","replace": [from, to_exclusive] | "all", "start": "<optional marker to start the cursor at>",
       "sections": [{"arabic": [start,end] | "" , "translation": [start,end] | ""}...], "note": "..."}
Cuts are taken in order (arabic then translation of each section) from a running cursor.
Writes native/.../<file>.json, mirrors lib/data, sets the manifest row fixed with the note."""
import os, sys, csv, json, shutil
sys.path.insert(0, os.path.dirname(__file__))
src = open(os.path.join(os.path.dirname(__file__), "addsec.py"), encoding="utf-8").read()
exec(src[:src.index("sp = json.load")])  # skel(), cut()
sp = json.load(open(sys.argv[1], encoding="utf-8"))
t = open(sp["doc"], encoding="utf-8").read()
cur = 0
if sp.get("start"):
    S, I = skel(t); k = S.find(skel(sp["start"])[0]); assert k >= 0, "start marker not found"; cur = I[k]
new = []
for s in sp["sections"]:
    sec = {}
    for k in ("arabic", "translation"):
        if isinstance(s[k], list): sec[k], cur = cut(t, s[k], cur)
        else: sec[k] = s[k]
    new.append(sec)
for x in new: print("+", x["arabic"][:50], "…", x["arabic"][-30:], "|", x["translation"][:40], "…", x["translation"][-30:])
if "--dry" in sys.argv: sys.exit()
path = os.path.join(DATA_DIR, sp["file"] + ".json")
items = json.load(open(path, encoding="utf-8")); it = {i["id"]: i for i in items}[sp["id"]]
a, b = (0, len(it["sections"])) if sp["replace"] == "all" else sp["replace"]
it["sections"][a:b] = new
open(path, "w", encoding="utf-8").write(json.dumps(items, ensure_ascii=False, indent=2) + "\n")
shutil.copy(path, os.path.join("lib/data", sp["file"] + ".json"))
rows = list(csv.DictReader(open(MANIFEST, encoding="utf-8")))
for r in rows:
    if r["file"] == sp["file"] and r["id"] == sp["id"]:
        r["status"] = "fixed"; r["owner"] = r.get("owner") or "Hark"; r["notes"] += "; manual fix: " + sp["note"]
w = csv.DictWriter(open(MANIFEST, "w", encoding="utf-8", newline=""), fieldnames=COLUMNS); w.writeheader(); w.writerows(rows)
print("written", sp["id"], "sections %d..%d -> %d" % (a, b, len(new)))
