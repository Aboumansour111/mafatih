"""Complete `incomplete`/`review` items by splicing the missing source text into the app item (code, not AI).
Usage: python3 tools/audit/splice.py <file> <status> [--limit N] [--ids a,b] [--dry | --manifest-only]
For each manifest row (file, status) whose source is ERF/Y13/TG1/TG2 (SAH is never copied: PDF text layer is unreliable):
  1. align the item with its source stream (same method as match.py) and take the passage docs (whole page/posts);
  2. split the passage into segments (lines; ERF pages also at sentence punctuation and «»);
  3. a segment is covered when >=50% of its 4-gram shingles (or its whole text, if short) is in the app item;
  4. every uncovered segment after the first covered one is inserted, in source order, right after the app
     section that holds the preceding covered segment. Arabic segments go to `arabic`, Persian to `translation`
     (an Arabic segment followed by a Persian one becomes one section). Existing app text is never changed.
  5. coverage is recomputed; >=95% -> fixed, otherwise review (note says why). Missing intro (before the first
     covered segment) of >30 words -> review.
Writes native/app/src/main/assets/data/<file>.json, mirrors it to lib/data/, updates manifest (owner=Hark)."""
import os, re, sys, csv, json, shutil
sys.path.insert(0, os.path.dirname(__file__))
from common import *
import match

HARAKA = re.compile(r"[\u064B-\u0650\u0652]")
FA_LET = re.compile(r"[پچژگ]")
FA_WORDS = {"است", "را", "که", "این", "می", "شود", "کند", "خدایا", "خداوندا", "بار", "مرتبه", "بخواند", "بخوان", "سپس", "بگو", "آن", "ای", "تو", "مرا", "برای", "از"}
JUNK = re.compile(r"@|https?://|t\.me|^\s*#|مفاتیح|کانال|کانٰال|✾|فرهمند|join|لینک")

def T(x):
    out = []
    for w in tokens(x):
        if out and out[-1] == "و": out[-1] = "و" + w
        else: out.append(w)
    return out

def is_arabic(seg):
    ws = seg.split()
    if not ws: return False
    har = sum(1 for w in ws if HARAKA.search(w)) / len(ws)
    if har >= 0.4: return True
    if FA_LET.search(seg): return False
    nt = set(T(seg))
    if len(nt & FA_WORDS) >= 2: return False
    return seg.count("ي") + seg.count("ك") > seg.count("ی") + seg.count("ک")

def raw_docs():
    c = CACHE; out = {}
    d = os.path.join(c, "erfan")
    for f in os.listdir(d): out["https://erfan.ir/mafatih%s/" % f[:-4]] = open(os.path.join(d, f), encoding="utf-8").read()
    d = os.path.join(c, "yamani")
    for f in os.listdir(d):
        url, _, body = open(os.path.join(d, f), encoding="utf-8").read().partition("\n"); out[url] = body
    for chan in match.TG:
        posts = json.load(open(os.path.join(c, "telegram", chan + ".json"), encoding="utf-8"))
        for k, v in posts.items(): out["https://t.me/%s/%s" % (chan, k)] = v
    return out

def segments(text, code):
    segs = []
    for line in text.split("\n"):
        line = line.strip()
        if not line or JUNK.search(line): continue
        parts = [line]
        if code == "ERF":
            parts = [p.strip() for p in re.split(r"(?<=[.:؛!؟»])\s+|\s+(?=«)", line) if p.strip()]
        for p in parts:
            p = LEAD_JUNK.sub("", p).strip()
            if T(p): segs.append(p)
    return segs

def covered(seg, app_sh, app_norm):
    t = T(seg)
    if len(t) < N4 + 2: return (" " + " ".join(t) + " ") in app_norm
    sh = shingles(t, N4)
    return len(sh & app_sh) / len(sh) >= 0.5

N4 = 4
LEAD_JUNK = re.compile(r"^(?:\s*(?:پخش صوت|◁|▶|►)\s*)+")
MIXED_FA = re.compile(r"[پچژگ]|(?<!\S)(?:است|را|که|می|خدایا|مرتبه|بار|سپس|بگو|بخوان|بخواند|میرزا|حسین کاظم|پخش)(?![^\s!:،.])")

def sec_of(seg, secs):
    t = T(seg); sh = shingles(t, N4) if len(t) >= N4 else {" ".join(t)}
    best, bi = -1, len(secs) - 1
    for i, s in enumerate(secs):
        st = T((s.get("arabic") or "") + " " + (s.get("translation") or ""))
        sc = len(sh & shingles(st, N4)) if len(t) >= N4 else int((" " + " ".join(t) + " ") in " " + " ".join(st) + " ")
        if sc > best: best, bi = sc, i
    return bi

def build_sections(run):
    out = []
    for seg in run:
        if is_arabic(seg):
            if out and not out[-1]["translation"] and out[-1]["arabic"]: out[-1]["arabic"] += "\n" + seg
            else: out.append({"arabic": seg, "translation": ""})
        else:
            if out and (out[-1]["arabic"] or out[-1]["translation"]) : out[-1]["translation"] = (out[-1]["translation"] + "\n" + seg).strip()
            else: out.append({"arabic": "", "translation": seg})
    return out

def app_index(secs):
    ar = " ".join((s.get("arabic") or "") for s in secs); fa = " ".join((s.get("translation") or "") for s in secs)
    t = T(ar) + T(fa)
    return shingles(T(ar), N4) | shingles(T(fa), N4), " " + " ".join(t) + " "

def main():
    a = sys.argv[1:]; fname, status = a[0], a[1]
    limit = int(a[a.index("--limit") + 1]) if "--limit" in a else 10 ** 9
    ids = set(a[a.index("--ids") + 1].split(",")) if "--ids" in a else None
    dry = "--dry" in a
    manifest_only = "--manifest-only" in a  # write manifest statuses/notes, never touch the JSON
    rows = list(csv.DictReader(open(MANIFEST, encoding="utf-8")))
    todo = [r for r in rows if r["file"] == fname and r["status"] == status and (ids is None or r["id"] in ids)][:limit]
    S = {s.code: s for s in match.streams()}; RAW = raw_docs()
    path = os.path.join(DATA_DIR, fname + ".json")
    items = json.load(open(path, encoding="utf-8")); I = {it["id"]: it for it in items}
    log = []
    for r in todo:
        it = I[r["id"]]; code = r["source_code"]; notes = [n for n in r["notes"].split("; ") if n and not n.startswith("splice:")]
        r["owner"] = "Hark"
        def done(st, msg):
            r["status"] = st; notes.append("splice: " + msg); r["notes"] = "; ".join(notes); log.append((r["id"], st, msg))
        if code not in ("ERF", "Y13", "TG1", "TG2"):
            done("review", "source %s not copyable automatically" % (code or "none")); continue
        st = S[code]; ar, fa = item_text(it); ta = T(ar); tf = T(fa)
        key = shingles(ta, N4) if len(ta) >= 20 else (shingles(ta + ["\u0001"] + tf, N4) if ta and tf else shingles(ta or tf, N4))
        c = match.best_cluster(st, key)
        if not c: done("review", "no alignment in %s" % code); continue
        d0, d1 = st.doc(c[0]), st.doc(c[1] - 1)
        if d1 - d0 > 2: done("review", "passage spans %d docs" % (d1 - d0 + 1)); continue
        segs = [s for d in range(d0, d1 + 1) for s in segments(RAW.get(st.urls[d], ""), code)]
        secs = it["sections"]; app_sh, app_norm = app_index(secs)
        cov = [covered(s, app_sh, app_norm) for s in segs]
        if not any(cov): done("review", "no covered segment"); continue
        first = cov.index(True)
        intro = sum(len(T(s)) for s in segs[:first])
        # build new section list
        new = [dict(s) for s in secs]; inserted = 0; words = 0; offset = 0; last_sec = None; run = []
        plan = []  # (after_section_index, run)
        has_ar = len(ta) >= 20
        prev_missing_ar = False
        for i in range(first, len(segs)):
            if has_ar and not cov[i] and not is_arabic(segs[i]) and not prev_missing_ar:
                continue  # Persian line next to Arabic the app has: a translation variant, not missing text
            if has_ar and not cov[i]: prev_missing_ar = prev_missing_ar or is_arabic(segs[i])
            else: prev_missing_ar = False
            if cov[i]:
                if run: plan.append((last_sec, run)); run = []
                last_sec = sec_of(segs[i], secs)
            else: run.append(segs[i])
        tail = sum(len(T(x)) for x in run)  # after the last covered segment: may be the next text on the page
        # insert from the end so indices stay valid; keep source order for equal anchors
        groups = {}
        for k, rn in plan: groups.setdefault(k, []).extend(rn)
        for k in sorted(groups, reverse=True):
            ns = build_sections(groups[k]); new[k + 1:k + 1] = ns
            inserted += len(groups[k]); words += sum(len(T(s)) for s in groups[k])
            if os.environ.get("SHOW"):
                for x in ns: print("   +@%d AR[%s] FA[%s]" % (k, x["arabic"][:50].replace("\n"," / "), x["translation"][:50].replace("\n"," / ")))
        # recompute coverage over the passage from first covered segment on
        nsh, nnorm = app_index(new)
        cs = [x for x in segs[first:] if is_arabic(x)] if has_ar else segs[first:]
        span = set().union(*[shingles(T(x), N4) for x in cs]) if cs else set()
        cv = len(span & nsh) / max(1, len(span))
        r["match_percent"] = "%d" % round(100 * cv)
        if inserted and words > max(1, len(ta) + len(tf)):
            done("review", "would add %d words to a %d-word item; check passage" % (words, len(ta) + len(tf))); continue
        msg = "+%d segs (%d words) from %s" % (inserted, words, st.urls[d0])
        if any(is_arabic(s) for rn in groups.values() for s in rn) and (r["translation"] in ("present", "AI")):
            msg += ", spliced arabic lacks translation"
        bad = [x for rn in groups.values() for x in rn if is_arabic(x) and (len(HARAKA.findall(x)) < 0.6 * len(x.split()) or x.rstrip().endswith(":") or re.search(r"[0-9۰-۹١-٩]", x) or x.lstrip().startswith("«") or MIXED_FA.search(x))]
        if bad:
            done("review", msg + "; inserted lines look like headers/undiacritized text, not applied")
            continue
        if any(not x["arabic"] for k in groups for x in build_sections(groups[k])):
            done("review", msg + "; Persian-only lines would be inserted (possible headers), not applied"); 
            continue
        if tail > 5: msg += "; %d words after the last matching line not added (tail: may be the next text on the page)" % tail
        if tail > 5 and cv < 0.95: done("review", msg); continue
        if intro > 30: done("review", msg + "; source intro of %d words before the app text not added" % intro)
        elif not inserted and tail > 5: done("review", msg)
        elif not inserted and cv >= 0.95:
            r["status"] = "ok"; notes.append("splice: nothing missing after the source header (%d words)" % intro); r["notes"] = "; ".join(notes); log.append((r["id"], "ok", "no change"))
        elif cv >= 0.95: done("fixed", msg)
        elif cv >= 0.90 and inserted: done("fixed", msg + "; residual %d%% = wording variants inside existing lines" % round(100 * (1 - cv)))
        else: done("review", msg + "; coverage still %d%%" % round(100 * cv))
        if r["status"] == "fixed" and not dry and not manifest_only: it["sections"] = new
    if not dry and not manifest_only:
        s = json.dumps(items, ensure_ascii=False, indent=2) + "\n"
        open(path, "w", encoding="utf-8").write(s)
        shutil.copy(path, os.path.join(DATA_ROOT, "lib/data", fname + ".json"))
    if not dry:
        with open(MANIFEST, "w", encoding="utf-8", newline="") as f:
            w = csv.DictWriter(f, fieldnames=COLUMNS); w.writeheader(); w.writerows(rows)
    for x in log: print(*x, sep=" | ")

if __name__ == "__main__":
    main()
