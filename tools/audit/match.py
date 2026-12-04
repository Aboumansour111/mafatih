"""Automatic matching of app items against cached sources (run fetch_sources.py first).
Fills source_code, source_url, match_percent, status, translation, notes in docs/audit/manifest.csv.
Rows whose status is fixed (or ok set by a human: notes contain 'manual') are left untouched.

Method: every source is a token stream (ERF/Y13: pages concatenated, TG1/TG2: posts in id order,
SAH: PDF pages). Word 4-gram shingles. For each item, the densest cluster of rare shared shingles in
each stream gives the aligned source passage (span). containment = share of the app's shingles found
in the cluster (used to pick the best source; linked sources preferred when close). coverage
(= match_percent) = share of the source passage's shingles present in the app. When the passage lies
in a single ERF/Y13 page that no other item matches, the whole page is the passage.
status: ok (coverage>=95), incomplete (50..95), review (<50, or weak containment 0.3..0.5, or empty item),
no_source (containment<0.3 everywhere)."""
import os, re, csv, json, bisect, collections, sys
from common import *

N = 4; RARE = 6; GAP = 400
TG = {"MahdiMedia5": "TG1", "MAFATIH10313": "TG2"}
PRIO = ["Y13", "ERF", "TG1", "TG2", "SAH"]

def canon_word(w):
    # The Sahifa PDF's text layer swaps letters inside ligatures (المهدویه -> املهدویه, احمد -> امحد),
    # so for SAH both sides are compared as words with their letters sorted.
    return "".join(sorted(w))

class Stream:
    def __init__(self, code, docs, canon=False):  # docs: list of (url, text)
        self.code, self.urls, self.starts, self.sh, self.canon = code, [], [], [], canon
        for url, text in docs:
            t = tokens(text)
            if canon: t = [canon_word(w) for w in t]
            if len(t) < N: continue
            self.urls.append(url); self.starts.append(len(self.sh))
            self.sh.extend(" ".join(t[i:i + N]) for i in range(len(t) - N + 1))
            self.sh.append("\u0000")  # doc separator
        self.ends = self.starts[1:] + [len(self.sh)]
        self.idx = collections.defaultdict(list)
        for p, s in enumerate(self.sh): self.idx[s].append(p)
    def doc(self, p): return bisect.bisect_right(self.starts, p) - 1

def streams():
    c = CACHE; out = []
    d = os.path.join(c, "erfan")
    if os.path.isdir(d):
        ids = sorted((f[:-4] for f in os.listdir(d)), key=int)
        out.append(Stream("ERF", [("https://erfan.ir/mafatih%s/" % i, open(os.path.join(d, i + ".txt"), encoding="utf-8").read()) for i in ids]))
    d = os.path.join(c, "yamani")
    if os.path.isdir(d):
        docs = []
        for f in sorted(os.listdir(d)):
            txt = open(os.path.join(d, f), encoding="utf-8").read(); url, _, body = txt.partition("\n")
            docs.append((url, body))
        out.append(Stream("Y13", docs))
    for chan, code in TG.items():
        p = os.path.join(c, "telegram", chan + ".json")
        if os.path.exists(p):
            posts = json.load(open(p, encoding="utf-8"))
            out.append(Stream(code, [("https://t.me/%s/%s" % (chan, k), posts[k]) for k in sorted(posts, key=int)]))
    p = os.path.join(c, "sahifa", "pages.json")
    if os.path.exists(p):
        out.append(Stream("SAH", [("docs/audit/sources/sahifa-mahdawiya-2026-03.pdf#page=%d" % (i + 1), t) for i, t in enumerate(json.load(open(p, encoding="utf-8")))], canon=True))
    return out

def best_cluster(st, sh):
    pos = sorted(p for s in sh for p in st.idx.get(s, ()) if len(st.idx[s]) <= RARE)
    if not pos: return None
    best, cur = None, [pos[0]]
    for p in pos[1:] + [None]:
        if p is not None and p - cur[-1] <= GAP: cur.append(p); continue
        if best is None or len(set(cur)) > len(set(best)): best = cur
        if p is not None: cur = [p]
    lo, hi = best[0], best[-1] + 1
    hits = len(sh & set(st.sh[lo:hi]))
    return lo, hi, hits

def linked(it):
    us = [it.get("source_url") or "", it.get("telegram_link") or ""]
    if it.get("erfan_id"): us.append("https://erfan.ir/mafatih%s/" % it["erfan_id"])
    return [u for u in us if u]

def main():
    S = streams(); print("streams:", {s.code: len(s.urls) for s in S})
    rows = list(csv.DictReader(open(MANIFEST, encoding="utf-8")))
    R = {(r["file"], r["id"]): r for r in rows}
    res = {}; claims = collections.Counter()
    for name in FILES:
        for it in load_items(name):
            r = R[(name, it["id"])]
            ar, fa = item_text(it); ta, tf = tokens(ar), tokens(fa)
            r["translation"] = ("AI" if it.get("ترجمه_ماشینی") else "") or ("needed" if len(ta) >= 5 and len(tf) == 0 else "fa_only" if len(ta) < 5 and tf else "present" if ta else "empty")
            if r["status"] == "fixed" or "manual" in r.get("notes", ""): continue
            allsh = shingles(ta + ["\u0001"] + tf, N) if ta and tf else shingles(ta or tf, N)
            key = shingles(ta, N) if len(ta) >= 20 else allsh
            ca = [canon_word(w) for w in ta]; cf_ = [canon_word(w) for w in tf]
            callsh = shingles(ca + ["\u0001"] + cf_, N) if ca and cf_ else shingles(ca or cf_, N)
            ckey = shingles(ca, N) if len(ca) >= 20 else callsh
            if len(allsh) < 3:
                res[(name, it["id"])] = None; continue
            lk = " ".join(linked(it)); cands = []
            for st in S:
                k = ckey if st.canon else key
                c = best_cluster(st, k)
                if not c: continue
                lo, hi, hits = c; cont = hits / len(k)
                d0, d1 = st.doc(lo), st.doc(hi - 1)
                url = st.urls[d0]
                isl = any(u.rstrip("/").split("/")[-1] == url.rstrip("/").split("/")[-1] and u.split("/")[2:3] == url.split("/")[2:3] for u in linked(it)) if lk else False
                cands.append(dict(code=st.code, st=st, lo=lo, hi=hi, d0=d0, d1=d1, cont=cont, linked=isl, allsh=callsh if st.canon else allsh))
            if not cands: res[(name, it["id"])] = None; continue
            top = max(c["cont"] for c in cands)
            pick = sorted(cands, key=lambda c: (-(c["cont"] >= top - 0.1 and c["linked"]), -(c["cont"] >= top - 0.05), PRIO.index(c["code"]), -c["cont"]))[0]
            pick["others"] = cands
            res[(name, it["id"])] = pick
            if pick["d0"] == pick["d1"]: claims[(pick["code"], pick["d0"])] += 1
    counts = collections.Counter()
    for (name, iid), p in res.items():
        r = R[(name, iid)]; notes = [n for n in r.get("notes", "").split("; ") if n and not n.startswith("auto:")]
        if p is None:
            r.update(source_code="", source_url="", match_percent="", status="review"); notes.append("auto: empty/too short app text")
        elif p["cont"] < 0.3:
            r.update(source_code="", source_url="", match_percent="", status="no_source"); notes.append("auto: best %s containment %.0f%%" % (p["code"], 100 * p["cont"]))
        else:
            st = p["st"]; lo, hi = p["lo"], p["hi"]
            whole = p["d0"] == p["d1"] and p["code"] in ("ERF", "Y13") and claims[(p["code"], p["d0"])] == 1
            if whole: lo, hi = st.starts[p["d0"]], st.ends[p["d0"]]
            span = set(st.sh[lo:hi]) - {"\u0000"}
            cov = len(span & p["allsh"]) / max(1, len(span))
            url = st.urls[p["d0"]]
            if p["d1"] != p["d0"]: notes.append("auto: passage spans %s .. %s" % (url.split("/")[-1], st.urls[p["d1"]].split("/")[-1]))
            if p["code"] != "SAH":
                sah = [c for c in p.get("others", []) if c["code"] == "SAH" and c["cont"] >= 0.5]
                if sah: notes.append("auto: also in SAH %s (%.0f%%)" % (sah[0]["st"].urls[sah[0]["d0"]].split("#")[-1], 100 * sah[0]["cont"]))
            notes.append("auto: containment %.0f%%%s%s" % (100 * p["cont"], ", whole page" if whole else "", "" if p["linked"] else ", not the linked source"))
            status = "ok" if cov >= 0.95 else "incomplete" if cov >= 0.5 else "review"
            if p["cont"] < 0.5: status = "review"
            r.update(source_code=p["code"], source_url=url, match_percent="%d" % round(100 * cov), status=status)
        r["notes"] = "; ".join(notes)
    for r in rows: counts[r["status"]] += 1
    with open(MANIFEST, "w", encoding="utf-8", newline="") as f:
        w = csv.DictWriter(f, fieldnames=COLUMNS); w.writeheader(); w.writerows(rows)
    print("status:", dict(counts))
    print("source:", dict(collections.Counter(r["source_code"] for r in rows)))
    print("translation:", dict(collections.Counter(r["translation"] for r in rows)))

if __name__ == "__main__":
    main()
