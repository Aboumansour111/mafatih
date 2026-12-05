"""Sahifa table of contents (PDF p.537–548) vs the app. (code, not AI)
Usage: python3 tools/audit/sahifa_toc.py  -> docs/audit/sahifa_toc.csv
Parses TOC entries (title + start page, from the PDF text layer; titles there are letter-scrambled, reading aid only),
gives each entry the page range up to the next entry, and measures how much of that range's text is in the app:
cov_ocr = % of OCR word 2-grams found in app, cov_tl = same on text layer with sorted-letter words; best_id = app item
sharing most 2-grams. Book page N = PDF page N (the TOC numbers match PDF pages). Low coverage = candidate; always
confirm from the page image. Column verdict is filled by hand."""
import os, re, sys, csv, json, subprocess
sys.path.insert(0, os.path.dirname(__file__))
from common import *
from sahifa_coverage import canon_toks, HEADER, OCR

def grams(t, n=2): return {" ".join(t[i:i+n]) for i in range(len(t)-n+1)}
PDF = os.path.join(AUDIT, "sources", "sahifa-mahdawiya-2026-03.pdf")

def main():
    txt = subprocess.run(["pdftotext", "-f", "537", "-l", "548", "-layout", PDF, "-"], capture_output=True, text=True).stdout
    ents = []
    for l in txt.split("\n"):
        l = re.sub(r"[\u202a-\u202e\u200e\u200f\uf000-\uf8ff]", "", l)
        m = re.match(r"\s*(.*?)\s+(\d+)\s*\.{3,}\s*$", l)
        if m and m.group(1).strip(): ents.append([m.group(1).strip(), int(m.group(2))])
    TL = json.load(open(os.path.join(CACHE, "sahifa", "pages.json"), encoding="utf-8"))
    idx, cidx = {}, set()
    for f in FILES:
        for it in load_items(f):
            ar, fa = item_text(it)
            for g in grams(tokens(ar)) | grams(tokens(fa)): idx.setdefault(g, set()).add(it["id"])
            cidx |= grams(canon_toks(ar)) | grams(canon_toks(fa))
    out = []
    for i, (t, p) in enumerate(ents):
        q = max(p, ents[i+1][1] - 1) if i + 1 < len(ents) else min(p + 1, 535)
        q = min(q, p + 15)
        otoks, ctoks = [], []
        for pg in range(p, q + 1):
            fn = os.path.join(OCR, "p%03d.txt" % pg)
            if os.path.exists(fn):
                ls = [x for x in open(fn, encoding="utf-8").read().split("\n") if x.strip() and not HEADER.search(x)]
                otoks += tokens(" ".join(ls))
            if pg - 1 < len(TL): ctoks += canon_toks(TL[pg - 1])
        G, CG = grams(otoks), grams(ctoks)
        hit = [g for g in G if g in idx]; cnt = {}
        for g in hit:
            for k in idx[g]: cnt[k] = cnt.get(k, 0) + 1
        best = sorted(cnt, key=cnt.get, reverse=True)[:2]
        out.append([i + 1, t, p, q, len(otoks), round(100*len(hit)/len(G)) if G else "", round(100*len(CG & cidx)/len(CG)) if CG else "",
                    " ".join("%s:%d" % (b, cnt[b]) for b in best), ""])
    with open(os.path.join(AUDIT, "sahifa_toc.csv"), "w", encoding="utf-8", newline="") as f:
        w = csv.writer(f); w.writerow(["n", "title_textlayer", "page", "to_page", "words", "cov_ocr", "cov_tl", "best_ids", "verdict"]); w.writerows(out)
    print(len(out), "entries")

if __name__ == "__main__":
    main()
