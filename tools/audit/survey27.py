"""ERFSURVEY with fixed reciter-label handling (label + undiacritized name words removed, next Arabic word intact). Parallel."""
import sys, re, difflib, json, os
from multiprocessing import Pool
sys.path.insert(0, "/workspace/work/s27")
from kit import *
LBL = re.compile(r"پخش صوت(?::(?:\s+[^\s\u064B-\u0652]+){0,5}?(?=\s+\S*[\u064B-\u0652]|\s*$|\s+پخش صوت))?")
def page(e):
    p = f"{R}/docs/audit/cache/erfan/{e}.txt"
    if not os.path.exists(p): return None
    return ns(LBL.sub(" ", open(p, encoding="utf-8").read()))
def one(arg):
    i, e, title, a = arg
    D = page(e)
    if D is None: return (i, e, title, "NOCACHE", "", "", "")
    if not D: return (i, e, title, "EMPTY", "", "", "")
    sm = difflib.SequenceMatcher(None, a, D, autojunk=False)
    ops = [o for o in sm.get_opcodes() if o[0] != "equal"]
    m = sum(b.size for b in sm.get_matching_blocks())
    chg = sum(max(i2 - i1, j2 - j1) for _, i1, i2, j1, j2 in ops)
    return (i, e, title, round(m / len(a), 3), round(m / len(D), 3), len(ops), chg)
if __name__ == "__main__":
    st = {r[1]: r[7] for r in man_rows()[1:]}
    jobs = []
    for f in FILES:
        for x in load(f):
            e = str(x.get("erfan_id") or "")
            if not e or st.get(x["id"]) != "ok": continue
            a = "".join(ns(s.get("arabic")) + ns(s.get("translation")) for s in x["sections"])
            if a: jobs.append((x["id"], e, x["title"], a))
    lo, hi = int(sys.argv[1]), int(sys.argv[2])
    with Pool(8) as p: out = p.map(one, jobs[lo:hi], chunksize=4)
    json.dump(out, open(f"/workspace/work/s27/surv_{lo}.json", "w"), ensure_ascii=False)
    print(len(jobs), lo, hi, len(out))
