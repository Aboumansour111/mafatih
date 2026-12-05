"""For review rows: every Arabic line of the source doc that the item lacks (head, gap or tail) must be present in a
sibling item with the same source_url; then the row is a boundary case (the page holds several app items).
Usage: python3 tools/audit/sibling_check.py <file> [--status review]   (prints candidates; never writes)"""
import os, sys, csv, re, json
sys.path.insert(0, os.path.dirname(__file__))
from common import *
import splice
from linecheck import infound, pick_doc
CIT = re.compile(r"(مفاتيح الجنان|الجواب المنير|بحار الأنوار|الموقع الرسمي|التيه|المصدر|اضغط على|تظهر لك|السيد أحمد الحسن|شرائع الإسلام|المصباح للكفعمي|الصحيفة الفاطمية|@)")
def apptext(it): return " " + " ".join(splice.T(" ".join((s.get("arabic") or "") + " " + (s.get("translation") or "") for s in it["sections"]))) + " "
a = sys.argv[1:]; fname = a[0]; status = a[a.index("--status") + 1] if "--status" in a else "review"
rows = list(csv.DictReader(open(MANIFEST, encoding="utf-8")))
allit = {}
for f in FILES:
    for it in load_items(f): allit[it["id"]] = it
byurl = {}
for r in rows: byurl.setdefault(r["source_url"].rstrip("/"), []).append(r["id"])
RAW = splice.raw_docs(); out = []
for r in rows:
    if r["file"] != fname or r["status"] != status: continue
    it = allit.get(r["id"]); url = r["source_url"].replace("/s/", "/")
    doc, own = pick_doc(RAW, url, it)
    if not doc or own != url and own != url.rstrip("/") + "/": continue
    app = apptext(it)
    lines = [l for l in splice.segments(doc, r["source_code"]) if len(splice.T(l)) >= 2]
    found = [infound(l, app) for l in lines]
    if sum(found) < 2: continue
    sib = [s for s in byurl.get(r["source_url"].rstrip("/"), []) if s != r["id"]]
    sibt = {s: apptext(allit[s]) for s in sib if s in allit}
    miss = [l for l, f in zip(lines, found) if not f and splice.is_arabic(l) and not CIT.search(l)]
    if not miss: continue
    cover = {}; bad = []
    for l in miss:
        h = [s for s, t in sibt.items() if infound(l, t)]
        if h: cover[h[0]] = cover.get(h[0], 0) + 1
        else: bad.append(l)
    mine = [l for l, f in zip(lines, found) if f and splice.is_arabic(l)]
    dup = [k for k in cover if mine and sum(infound(l, sibt[k]) for l in mine) / len(mine) >= 0.8]
    if bad and len(bad) <= 2 and "--near" in a: print("NEAR", r["id"], it["title"], cover, " || ".join(b[:90] for b in bad))
    if not bad: out.append((r["id"], len(miss), cover, "DUP" if dup else "", it["title"], [allit[k]["title"] for k in cover]))
for o in out: print("CAND", *o)
print(fname, "candidates:", len(out))
