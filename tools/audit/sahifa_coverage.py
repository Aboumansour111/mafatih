"""Which Sahifa pages have content the app lacks? (code, not AI)
Usage: python3 tools/audit/sahifa_coverage.py   -> docs/audit/sahifa_coverage.csv
Reads the OCR pages (docs/audit/sahifa_ocr/pNNN.txt, from ocr_sahifa.sh), drops the running header line, and for each
page measures how many of its word 3-grams (normalized) occur anywhere in the app (duas+amals+ziyarat).
Columns: page (PDF page), words, coverage (% of 3-grams found in the app), best_id (app item sharing most 3-grams),
best_hits, first_line (OCR, reading aid only). coverage_textlayer = same measure on the PDF text layer with each
word's letters sorted (robust to the scrambled ligatures; usually the better signal for fully-voweled text).
Pages with low coverage and many words are candidates for step 5 (add from Sahifa). OCR is noisy, so coverage is a
lower bound: ~60%+ usually means the text is in the app. NEVER copy OCR text into the app; read the page image."""
import os, re, sys, csv, glob
sys.path.insert(0, os.path.dirname(__file__))
from common import *

OCR = os.path.join(AUDIT, "sahifa_ocr")
HEADER = re.compile(r"الصحيفة المهدوية|جامع للأعمال")

def grams(toks, n=3):
    return {" ".join(toks[i:i + n]) for i in range(len(toks) - n + 1)}

def canon_toks(text):
    return ["".join(sorted(w)) for w in tokens(text)]

def main():
    # text layer of the PDF (letters inside ligatures are scrambled, so compare words with sorted letters)
    TL = json.load(open(os.path.join(CACHE, "sahifa", "pages.json"), encoding="utf-8"))
    cidx = set()
    for f in FILES:
        for it in load_items(f):
            ar, fa = item_text(it)
            cidx |= grams(canon_toks(ar)) | grams(canon_toks(fa))
    idx = {}  # 3-gram -> set of item keys
    for f in FILES:
        for it in load_items(f):
            ar, fa = item_text(it)
            for g in grams(tokens(ar)) | grams(tokens(fa)):
                idx.setdefault(g, set()).add(it["id"])
    out = []
    for p in sorted(glob.glob(os.path.join(OCR, "p*.txt"))):
        lines = [l.strip() for l in open(p, encoding="utf-8").read().split("\n") if l.strip()]
        lines = [l for l in lines if not HEADER.search(l)]
        toks = tokens(" ".join(lines))
        G = grams(toks)
        if not G:
            out.append([int(os.path.basename(p)[1:4]), len(toks), "", "", "", "", ""]); continue
        hit = [g for g in G if g in idx]
        cnt = {}
        for g in hit:
            for k in idx[g]: cnt[k] = cnt.get(k, 0) + 1
        best = max(cnt, key=cnt.get) if cnt else ""
        pg = int(os.path.basename(p)[1:4])
        CG = grams(canon_toks(TL[pg - 1])) if pg - 1 < len(TL) else set()
        tl = round(100 * len(CG & cidx) / len(CG)) if CG else ""
        out.append([pg, len(toks), round(100 * len(hit) / len(G)), tl, best, cnt.get(best, 0),
                    (lines[0] if lines else "")[:80]])
    with open(os.path.join(AUDIT, "sahifa_coverage.csv"), "w", encoding="utf-8", newline="") as f:
        w = csv.writer(f); w.writerow(["page", "words", "coverage", "coverage_textlayer", "best_id", "best_hits", "first_line"]); w.writerows(out)
    low = [r for r in out if r[3] != "" and r[1] >= 40 and max(r[2] or 0, r[3]) < 30]
    print("pages:", len(out), "low-coverage pages (>=40 words, both measures <30%):", len(low))

if __name__ == "__main__":
    main()
