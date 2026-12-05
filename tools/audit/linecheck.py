"""Line-level check of review rows against their linked source document (code, not AI).
Usage: python3 tools/audit/linecheck.py <file> [--status review] [--ids a,b] [--apply] [--show]
For each row: take the source doc at source_url (Y13 page, TG post, ERF page) from the cache, split it into lines
(splice.segments), and look up every line (normalized, >=2 words) inside the whole normalized app item.
  span   = lines between the first and the last line found in the app
  missing_ar_in_span  Arabic lines inside the span the app lacks   -> real gaps, stays review
  missing_fa_in_span  Persian lines inside the span the app lacks  -> translation variants (ignored), unless the
                      item is fa_only (Persian-only item: then they are gaps)
  tail_ar             Arabic lines after the span (may be the next text on the page) -> stays review
With --apply, a row becomes ok when the span covers >=80% of the source's Arabic lines (or the item is fa_only and
the span covers >=80% of all lines), nothing is missing in the span, and no Arabic tail follows.
Otherwise status is unchanged and notes get a `linecheck:` summary. JSON is never touched."""
import os, re, sys, csv
sys.path.insert(0, os.path.dirname(__file__))
from common import *
import splice

PREFIX = re.compile(r"^\s*(?:میرزا حسین کاظم|پخش صوت|[◁◈□▶►]|\(?[0-9۰-۹١-٩]+\)?\s*[-.)]?)\s*")

def infound(line, app):
    line = PREFIX.sub("", PREFIX.sub("", line))
    t = splice.T(line)
    if len(t) > 1 and t[-1] == "و": t = t[:-1]  # line broken after a lone «و»
    q = " ".join(t)
    if (" " + q + " ") in app or (" و" + q + " ") in app: return True
    if len(q) >= 12 and q.replace(" ", "") in _nospace(app): return True  # spacing variants (بنورالله / بنور الله)
    if len(t) >= 8:  # long line: same text with small wording/numbering differences
        sh = shingles(t, 4); A = _app_sh(app)
        if len(sh & A) / len(sh) >= 0.8: return True
    if len(t) >= 5:  # one-word variants (e.g. a missing «و»): word 2-grams
        sh = shingles(t, 2); A = _app_sh2(app)
        return len(sh & A) / len(sh) >= 0.75
    return False

_S2 = {}
def _app_sh2(app):
    if app not in _S2: _S2.clear(); _S2[app] = shingles(app.split(), 2)
    return _S2[app]

def _unused():
    return False

_NS = {}
def _nospace(app):
    if app not in _NS: _NS.clear(); _NS[app] = app.replace(" ", "")
    return _NS[app]

_SH = {}
def _app_sh(app):
    if app not in _SH: _SH.clear(); _SH[app] = shingles(app.split(), 4)
    return _SH[app]

def own_links(it):
    """The item's own Telegram post (from its id tg_<channel>_<n> or its telegram_link field)."""
    out = []
    m = re.match(r"tg_(MahdiMedia5|MAFATIH10313)_(\d+)$", it["id"])
    if m: out.append("https://t.me/%s/%s" % m.groups())
    tl = (it.get("telegram_link") or "").strip()
    if tl:
        out.append(("https://" + tl.split("://")[-1]).replace("/s/", "/"))
    return out

def pick_doc(RAW, url, it):
    """Return (doc text, used_url): the manifest source, or the item's own post when that covers more of the item."""
    app = " " + " ".join(splice.T(" ".join((s.get("arabic") or "") + " " + (s.get("translation") or "") for s in it["sections"]))) + " "
    best = (None, None, -1)
    for u in [url, url.rstrip("/") + "/"] + own_links(it):
        d = RAW.get(u)
        if not d: continue
        ls = [l for l in splice.segments(d, "TG2" if "t.me" in u else "ERF") if len(splice.T(l)) >= 2]
        sc = sum(infound(l, app) for l in ls) / (len(ls) or 1)
        if sc > best[2] + 0.05: best = (d, u, sc)
    return best[0], best[1]

def main():
    a = sys.argv[1:]; fname = a[0]
    status = a[a.index("--status") + 1] if "--status" in a else "review"
    ids = set(a[a.index("--ids") + 1].split(",")) if "--ids" in a else None
    apply, show = "--apply" in a, "--show" in a
    rows = list(csv.DictReader(open(MANIFEST, encoding="utf-8")))
    RAW = splice.raw_docs()
    items = {it["id"]: it for it in load_items(fname)}
    stats = {}
    for r in rows:
        if r["file"] != fname or r["status"] != status or (ids and r["id"] not in ids): continue
        url = r["source_url"]
        if r["source_code"] == "TG1" or r["source_code"] == "TG2":
            url = url.replace("/s/", "/")
        it = items.get(r["id"])
        if not it: continue
        doc, own = pick_doc(RAW, url, it)
        if not doc: stats["no doc"] = stats.get("no doc", 0) + 1; continue
        app = " " + " ".join(splice.T(" ".join((s.get("arabic") or "") + " " + (s.get("translation") or "") for s in it["sections"]))) + " "
        lines = [l for l in splice.segments(doc, r["source_code"] if own == url or own == url.rstrip("/") + "/" else "TG2") if len(splice.T(l)) >= 2]
        found = [infound(l, app) for l in lines]
        isar = [splice.is_arabic(l) for l in lines]
        if not any(found):
            verdict = "nothing found"; ok = False
        else:
            f0 = found.index(True); f1 = len(found) - 1 - found[::-1].index(True)
            fa_only = r["translation"] == "fa_only"
            miss_ar = [lines[i] for i in range(f0, f1 + 1) if not found[i] and isar[i]]
            miss_fa = [lines[i] for i in range(f0, f1 + 1) if not found[i] and not isar[i]]
            tail_ar = [lines[i] for i in range(f1 + 1, len(lines)) if isar[i] and not found[i]]
            n_ar = sum(isar) or 1
            span_cov = (sum(1 for i in range(f0, f1 + 1) if isar[i]) / n_ar) if not fa_only else (f1 - f0 + 1) / len(lines)
            gaps = miss_ar + (miss_fa if fa_only else [])
            ok = not gaps and not tail_ar and span_cov >= 0.8
            verdict = ("[own post %s] " % own if own not in (url, url.rstrip("/") + "/") else "") + "missing %d ar / %d fa in span, arabic tail %d, span covers %d%% of source" % (
                len(miss_ar), len(miss_fa), len(tail_ar), round(100 * span_cov))
            if show and not ok:
                print("##", r["id"], verdict)
                for x in gaps[:8]: print("   GAP", x[:120])
                for x in tail_ar[:3]: print("   TAIL", x[:120])
        key = "ok" if ok else "review"
        stats[key] = stats.get(key, 0) + 1
        if apply:
            notes = [n for n in r["notes"].split("; ") if n and not n.startswith("linecheck:")]
            notes.append("linecheck: " + verdict + (" -> ok" if ok else ""))
            r["notes"] = "; ".join(notes); r["owner"] = r["owner"] or "Hark"
            if ok:
                r["status"] = "ok"
                if own not in (url, url.rstrip("/") + "/"):
                    r["source_url"] = own; r["source_code"] = "TG1" if "MahdiMedia5" in own else "TG2"
    if apply:
        with open(MANIFEST, "w", encoding="utf-8", newline="") as f:
            w = csv.DictWriter(f, fieldnames=COLUMNS); w.writeheader(); w.writerows(rows)
    print(fname, stats)

if __name__ == "__main__":
    main()
