"""Fill Arabic gaps found by linecheck (code, not AI).
Usage: python3 tools/audit/fill.py <file> [--ids a,b] [--dry] [--max-gaps 15]
For review rows whose source doc (source_url) has Arabic lines missing from the app *inside* the matched span
(every line before and after them is found in the app) and no Arabic tail:
  each gap line is inserted, verbatim from the source, into the app section `arabic` right after the line that
  precedes it in the source (anchor). Persian lines are never inserted (translations differ between editions).
Safety: skip the item (stays review, note says why) if a gap line looks like a header / is undiacritized / has digits,
':' or Persian words, if an anchor cannot be located on a single app line, if gaps exceed --max-gaps lines or 50%
of the item's words. After filling, the row becomes fixed (notes: `fill: +N lines`).
Writes native/.../<file>.json and mirrors to lib/data/<file>.json."""
import os, re, sys, csv, json, shutil
sys.path.insert(0, os.path.dirname(__file__))
from common import *
import splice
from linecheck import infound

def norm_line(l): return " ".join(splice.T(l))

def main():
    a = sys.argv[1:]; fname = a[0]
    ids = set(a[a.index("--ids") + 1].split(",")) if "--ids" in a else None
    dry = "--dry" in a
    maxg = int(a[a.index("--max-gaps") + 1]) if "--max-gaps" in a else 15
    rows = list(csv.DictReader(open(MANIFEST, encoding="utf-8")))
    RAW = splice.raw_docs()
    path = os.path.join(DATA_DIR, fname + ".json")
    items = json.load(open(path, encoding="utf-8")); I = {it["id"]: it for it in items}
    changed = 0
    for r in rows:
        if r["file"] != fname or r["status"] != "review" or (ids and r["id"] not in ids): continue
        if r["source_code"] not in ("ERF", "Y13", "TG1", "TG2"): continue
        doc = RAW.get(r["source_url"].replace("/s/", "/"))
        it = I.get(r["id"])
        if not doc or not it: continue
        secs = it["sections"]
        appn = lambda: " " + " ".join(splice.T(" ".join((s.get("arabic") or "") + " " + (s.get("translation") or "") for s in secs))) + " "
        app = appn()
        lines = [l for l in splice.segments(doc, r["source_code"]) if len(splice.T(l)) >= 2]
        found = [infound(l, app) for l in lines]
        if not any(found): continue
        isar = [splice.is_arabic(l) for l in lines]
        f0 = found.index(True); f1 = len(found) - 1 - found[::-1].index(True)
        gaps = [i for i in range(f0, f1 + 1) if not found[i] and isar[i]]
        tail = [i for i in range(f1 + 1, len(lines)) if isar[i] and not found[i]]
        if not gaps or tail: continue
        notes = [n for n in r["notes"].split("; ") if n and not n.startswith("fill:")]
        def skip(why):
            notes.append("fill: skipped, " + why); r["notes"] = "; ".join(notes); print(r["id"], "| skip |", why)
        gw = sum(len(splice.T(lines[i])) for i in gaps)
        if len(gaps) > maxg or gw > 0.5 * len(app.split()): skip("%d gap lines / %d words: too many" % (len(gaps), gw)); continue
        bad = [lines[i] for i in gaps if len(splice.HARAKA.findall(lines[i])) < 0.6 * len(lines[i].split())
               or lines[i].rstrip().endswith(":") or re.search(r"[0-9۰-۹١-٩]", lines[i]) or splice.MIXED_FA.search(lines[i])
               or splice.JUNK.search(lines[i])]
        if bad: skip("gap looks like a header/undiacritized: " + bad[0][:40]); continue
        new = [dict(s) for s in secs]; ok = True; plan = []
        for i in gaps:
            k = i - 1
            while k >= f0 and not (found[k] and isar[k]): k -= 1
            if k < f0: ok = False; break
            anc = norm_line(lines[k]); anc = anc[:-2] if anc.endswith(" و") else anc
            hit = None
            for si, s in enumerate(new):
                ls = (s.get("arabic") or "").split("\n")
                for li, x in enumerate(ls):
                    if (" " + anc + " ") in (" " + norm_line(x) + " ") or (" و" + anc + " ") in (" " + norm_line(x) + " "):
                        hit = (si, li); break
                if hit: break
            if not hit: ok = False; break
            plan.append((hit, i))
        if not ok: skip("anchor line not found on one app line"); continue
        # apply: consecutive gaps after the same anchor keep source order
        groups = {}
        for (si, li), i in plan: groups.setdefault((si, li), []).append(lines[i])
        for (si, li) in sorted(groups, reverse=True):
            ls = new[si]["arabic"].split("\n")
            blank = "" if "\n\n" in new[si]["arabic"] else None
            ins = []
            for g in groups[(si, li)]:
                if blank is not None: ins.append("")
                ins.append(g)
            new[si]["arabic"] = "\n".join(ls[:li + 1] + ins + ls[li + 1:])
        r["status"] = "fixed"; r["owner"] = r["owner"] or "Hark"; changed += 1
        msg = "+%d arabic lines (%d words) from %s, inserted after their preceding source line; no translation added" % (len(gaps), gw, r["source_url"])
        notes.append("fill: " + msg); r["notes"] = "; ".join(notes)
        print(r["id"], "| fixed |", msg)
        if os.environ.get("SHOW"):
            for i in gaps: print("    +", lines[i][:110])
        if not dry: it["sections"] = new
    if not dry:
        open(path, "w", encoding="utf-8").write(json.dumps(items, ensure_ascii=False, indent=2) + "\n")
        shutil.copy(path, os.path.join(DATA_ROOT, "lib/data", fname + ".json"))
        with open(MANIFEST, "w", encoding="utf-8", newline="") as f:
            w = csv.DictWriter(f, fieldnames=COLUMNS); w.writeheader(); w.writerows(rows)
    print(fname, "fixed:", changed)

if __name__ == "__main__":
    main()
