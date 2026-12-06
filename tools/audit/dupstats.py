"""Duplicate-content statistics over all items in the app data (read-only).
Usage: python3 tools/audit/dupstats.py [out_prefix]   (default docs/audit/DUPLICATES_s15)
Writes <prefix>.md (report) and <prefix>.csv (one row per item in a duplicate relation / cluster).
Normalization of Arabic: drop harakat/tanwin/shadda/sukun/superscript alef/Quranic marks/tatweel, ZWNJ/ZWJ/RLM/LRM/
bidi marks, all punctuation and brackets, Latin/digits; unify alef forms (أإآٱ→ا), ى/ی→ي, ک→ك, ۀ/ة→ه, ؤ→و, ئ→ي;
collapse whitespace. Items' 'arabic' fields are joined with a space (sections in order)."""
import json, re, sys, csv, unicodedata, collections, itertools, os
DATA = "native/app/src/main/assets/data"
OUT = sys.argv[1] if len(sys.argv) > 1 else "docs/audit/DUPLICATES_s15"
FILES = ["amals", "duas", "ziyarat"]
MARKS = re.compile(r"[\u0610-\u061A\u064B-\u065F\u0670\u06D6-\u06ED\u0640\u08D3-\u08FF]")
CTRL = re.compile(r"[\u200B-\u200F\u202A-\u202E\u2066-\u2069\uFEFF]")
TR = str.maketrans({"أ": "ا", "إ": "ا", "آ": "ا", "ٱ": "ا", "ى": "ي", "ی": "ي", "ک": "ك", "ۀ": "ه", "ة": "ه", "ؤ": "و", "ئ": "ي", "ء": ""})
def norm(s):
    s = MARKS.sub("", s or ""); s = CTRL.sub(" ", s); s = s.translate(TR)
    s = "".join(ch if ("\u0621" <= ch <= "\u064A" or ch in "پچژگ") else " " for ch in s)
    return " ".join(s.split())

items = []
for f in FILES:
    for x in json.load(open(os.path.join(DATA, f + ".json"), encoding="utf-8")):
        secs = x.get("sections", [])
        sa = [norm(s.get("arabic")) for s in secs]
        items.append(dict(file=f, id=x["id"], title=x.get("title", ""), secs=sa, raw_secs=secs,
                          ar=" ".join(a for a in sa if a),
                          fa_len=sum(len(" ".join((s.get("translation") or "").split())) for s in secs),
                          raw_ar_len=sum(len((s.get("arabic") or "").strip()) for s in secs)))
N = len(items)
for i, it in enumerate(items): it["i"] = i
withar = [it for it in items if it["ar"]]
TOT = sum(len(it["ar"]) for it in items)                       # normalized Arabic chars (no spaces collapsed further)
TOT_NS = sum(len(it["ar"].replace(" ", "")) for it in items)  # letters only
TOT_RAW = sum(it["raw_ar_len"] + it["fa_len"] for it in items)

# (a) exact full-Arabic duplicates
by = collections.defaultdict(list)
for it in withar: by[it["ar"]].append(it["i"])
exact = [v for v in by.values() if len(v) > 1]

# (b) near-duplicates via word 5-gram shingles
K = 5
def sh(s):
    w = s.split()
    return {" ".join(w[j:j + K]) for j in range(max(1, len(w) - K + 1))} if w else set()
S = {it["i"]: sh(it["ar"]) for it in withar}
inv = collections.defaultdict(list)
for i, ss in S.items():
    for g in ss: inv[g].append(i)
pair = collections.Counter()
for g, lst in inv.items():
    if len(lst) > 60: continue  # very common formulas (salawat, basmala…) do not seed candidate pairs
    for a, b in itertools.combinations(sorted(lst), 2): pair[(a, b)] += 1
near = []  # (a, b, dice, contA_in_B, contB_in_A, kind)
for (a, b), c in pair.items():
    A, B = S[a], S[b]
    inter = len(A & B)
    dice = 2 * inter / (len(A) + len(B)); ca = inter / len(A); cb = inter / len(B)
    if dice < 0.9 and max(ca, cb) < 0.8: continue
    ta, tb = items[a]["ar"], items[b]["ar"]
    if ta == tb: kind = "exact"
    elif len(ta) <= len(tb) and ta in tb: kind = "contained"
    elif len(tb) < len(ta) and tb in ta: kind = "contained"
    elif dice >= 0.9: kind = "near>=90%"
    elif max(ca, cb) >= 0.95: kind = "mostly-contained>=95%"
    else: continue
    if kind != "exact" and min(len(ta), len(tb)) < 40: continue  # ignore tiny items (a basmala inside a long text)
    near.append((a, b, dice, ca, cb, kind))
nk = collections.Counter(k for *_, k in near)

# (c) duplicated sections (normalized section Arabic in 2+ distinct items)
MINSEC = 30
secmap = collections.defaultdict(set)
for it in items:
    for s in set(it["secs"]):
        if len(s) >= MINSEC: secmap[s].add(it["i"])
dupsecs = {s: v for s, v in secmap.items() if len(v) > 1}
sec_items = set(i for v in dupsecs.values() for i in v)
# redundant section chars: every copy beyond the first item carrying it (per item, each distinct section counted once)
sec_redundant = sum(len(s) * (len(v) - 1) for s, v in dupsecs.items())
sec_involved = sum(len(s) * len(v) for s, v in dupsecs.items())

# (d) shingle coverage: share of each item's Arabic letters lying in a word 8-gram that also occurs in another item
K8 = 8
g8 = collections.defaultdict(set)
words = {it["i"]: it["ar"].split() for it in withar}
for i, w in words.items():
    for j in range(len(w) - K8 + 1): g8[" ".join(w[j:j + K8])].add(i)
cov_chars = 0; red_chars = 0; per_item_cov = {}
first_owner = {}
for it in withar:  # file order = "first occurrence"
    w = words[it["i"]]; m = [0] * len(w); r = [0] * len(w)
    for j in range(len(w) - K8 + 1):
        g = " ".join(w[j:j + K8]); own = g8[g]
        if len(own) > 1:
            for q in range(j, j + K8): m[q] = 1
            fo = first_owner.setdefault(g, it["i"])
            if fo != it["i"]:
                for q in range(j, j + K8): r[q] = 1
    c = sum(len(x) for x, f in zip(w, m) if f); rr = sum(len(x) for x, f in zip(w, r) if f)
    cov_chars += c; red_chars += rr; per_item_cov[it["i"]] = (c, rr, sum(len(x) for x in w))

# clusters: union-find over exact + near/contained edges
par = list(range(N))
def fd(x):
    while par[x] != x: par[x] = par[par[x]]; x = par[x]
    return x
for a, b, dice, ca, cb, kind in near:
    if kind in ("exact", "near>=90%"): par[fd(a)] = fd(b)  # clusters = real duplicates; containment reported separately
for v in exact:
    for x in v[1:]: par[fd(x)] = fd(v[0])
cl = collections.defaultdict(list)
for i in range(N): cl[fd(i)].append(i)
clusters = [sorted(v, key=lambda i: -len(items[i]["ar"])) for v in cl.values() if len(v) > 1]
def credund(v):  # chars of all members except the largest
    return sum(len(items[i]["ar"]) for i in v[1:])
clusters.sort(key=lambda v: (-credund(v), -len(v)))
cl_items = sum(len(v) for v in clusters)
# containment: smaller item fully (verbatim) inside a larger one
cont = collections.defaultdict(set)  # container -> contained
contained_in = collections.defaultdict(set)
for a, b, dice, ca, cb, kind in near:
    if kind == "contained":
        s_, l_ = (a, b) if len(items[a]["ar"]) <= len(items[b]["ar"]) else (b, a)
        cont[l_].add(s_); contained_in[s_].add(l_)
redundant_items = set(contained_in)
for v in clusters: redundant_items |= set(v[1:])
red_item_chars = sum(len(items[i]["ar"]) for i in redundant_items)

# ---------- write CSV ----------
cid = {}
for k, v in enumerate(clusters, 1):
    for i in v: cid[i] = k
rel = collections.defaultdict(list)
for a, b, dice, ca, cb, kind in near:
    rel[a].append("%s:%s(%.0f%%)" % (kind, items[b]["id"], 100 * dice)); rel[b].append("%s:%s(%.0f%%)" % (kind, items[a]["id"], 100 * dice))
with open(OUT + ".csv", "w", encoding="utf-8", newline="") as f:
    w = csv.writer(f)
    w.writerow(["cluster", "file", "id", "title", "arabic_norm_chars", "chars_in_text_shared_with_other_items", "redundant_chars_vs_first_occurrence", "dup_sections", "relations"])
    for i in sorted(set(cid) | set(sec_items), key=lambda i: (cid.get(i, 10 ** 6), -len(items[i]["ar"]))):
        it = items[i]; c, rr, tot = per_item_cov.get(i, (0, 0, 0))
        nds = sum(1 for s in set(it["secs"]) if s in dupsecs)
        w.writerow([cid.get(i, ""), it["file"], it["id"], it["title"], len(it["ar"]), c, rr, nds, " | ".join(rel.get(i, []))])

# ---------- write MD ----------
pct = lambda a, b: "%.1f%%" % (100.0 * a / b) if b else "0%"
L = []
L.append("# Duplicate-content statistics (s15, read-only)\n")
L.append("Generated by `tools/audit/dupstats.py` over the app data in `%s` (%s). No content was changed.\n" % (DATA, ", ".join(f + ".json" for f in FILES)))
L.append("Arabic normalization: diacritics/tanwin/shadda/superscript alef/Quranic marks/tatweel removed; ZWNJ/ZWJ/RLM/LRM/bidi marks, punctuation, brackets, digits and Latin removed; alef forms → ا, ى/ی → ي, ک → ك, ة/ۀ → ه, ؤ → و, ئ → ي, ء dropped; whitespace collapsed. An item's Arabic = all its sections' `arabic` joined.\n")
L.append("## Summary\n")
L.append("| measure | value |\n|---|---|")
L.append("| items (non-deleted) | %d (amals %d, duas %d, ziyarat %d) |" % (N, *[sum(1 for it in items if it["file"] == f) for f in FILES]))
L.append("| items with Arabic text | %d |" % len(withar))
L.append("| total normalized Arabic chars | %d (letters only %d); raw Arabic+Persian chars in the app: %d |" % (TOT, TOT_NS, TOT_RAW))
L.append("| (a) exact full-Arabic duplicate groups | %d groups, %d items (%d redundant copies) |" % (len(exact), sum(len(v) for v in exact), sum(len(v) - 1 for v in exact)))
L.append("| (b) near-duplicate pairs (Dice ≥ 90%% on word 5-grams, not exact) | %d |" % nk["near>=90%"])
L.append("| (b) pairs where one item's Arabic is fully contained in another's | %d |" % nk["contained"])
L.append("| (b) pairs ≥ 95%% contained (5-gram) but not verbatim substring | %d |" % nk["mostly-contained>=95%"])
L.append("| duplicate clusters (exact + near ≥ 90%%) | %d clusters, %d items |" % (len(clusters), cl_items))
L.append("| items whose whole Arabic is verbatim inside another item | %d items (in %d container items) |" % (len(contained_in), len(cont)))
L.append("| item-level redundant Arabic (all cluster members but the largest + all contained items) | %d items, %d chars = **%s** |" % (len(redundant_items), red_item_chars, pct(red_item_chars, TOT)))
L.append("| redundant chars in duplicate clusters (all members except the largest) | %d = %s of all Arabic |" % (sum(credund(v) for v in clusters), pct(sum(credund(v) for v in clusters), TOT)))
L.append("| (c) duplicated sections (normalized section Arabic ≥ %d chars in 2+ items) | %d distinct sections, in %d items |" % (MINSEC, len(dupsecs), len(sec_items)))
L.append("| (c) chars of duplicated sections, all copies / redundant copies | %d (%s) / %d (%s) |" % (sec_involved, pct(sec_involved, TOT), sec_redundant, pct(sec_redundant, TOT)))
L.append("| (d) Arabic chars lying in text shared with ≥1 other item (word 8-grams) | %d = **%s** |" % (cov_chars, pct(cov_chars, TOT)))
L.append("| (d) redundant Arabic chars (shared text beyond its first occurrence, file order amals→duas→ziyarat) | %d = **%s** |" % (red_chars, pct(red_chars, TOT)))
L.append("")
L.append("Reading (d): the first figure counts every copy (including the first) of any passage of ≥ 8 words that appears in two or more items; the second counts only the extra copies, i.e. how much Arabic could disappear if every repeated passage were kept once. Short formulas repeated everywhere (salawat, basmala, «لا حول ولا قوة…») count when ≥ 8 words, so (d) is an upper bound; the item-level redundant figure above is the stricter measure.\n")
L.append("## Top clusters (by redundant chars)\n")
L.append("Each cluster = items linked by exact or near (Dice ≥ 90%) relations; containment is listed in the next section, so a short du'a inside many large compilations does not chain unrelated items together. Members listed largest first; chars = normalized Arabic chars. Titles protected by the standing rules (dua_kumayl, ziyarat_ashura, title-duplicate group) are listed for information only.\n")
L.append("| # | items | redundant chars | members (file/id «title» chars) |\n|---|---|---|---|")
for k, v in enumerate(clusters[:25], 1):
    mem = "; ".join("%s/%s «%s» %d" % (items[i]["file"], items[i]["id"], items[i]["title"], len(items[i]["ar"])) for i in v[:12])
    if len(v) > 12: mem += "; … +%d more" % (len(v) - 12)
    L.append("| %d | %d | %d | %s |" % (k, len(v), credund(v), mem))
L.append("\n## Largest containers (items holding other items' whole Arabic verbatim)\n")
L.append("| container (file/id «title» chars) | # contained | contained items (chars) |\n|---|---|---|")
for c_, v in sorted(cont.items(), key=lambda kv: -sum(len(items[i]["ar"]) for i in kv[1]))[:25]:
    vv = sorted(v, key=lambda i: -len(items[i]["ar"]))
    L.append("| %s/%s «%s» %d | %d | %s |" % (items[c_]["file"], items[c_]["id"], items[c_]["title"], len(items[c_]["ar"]), len(v), "; ".join("%s «%s» %d" % (items[i]["id"], items[i]["title"], len(items[i]["ar"])) for i in vv[:10]) + (" …" if len(v) > 10 else "")))
L.append("\n## (a) Exact full-Arabic duplicate groups\n")
for v in sorted(exact, key=lambda v: -len(items[v[0]]["ar"]) * (len(v) - 1)):
    L.append("- %d chars × %d: %s" % (len(items[v[0]]["ar"]), len(v), ", ".join("%s/%s «%s»" % (items[i]["file"], items[i]["id"], items[i]["title"]) for i in v)))
L.append("\n## (b) Near-duplicate and containment pairs (largest first)\n")
L.append("| kind | smaller/first | larger/second | dice | contained A→B / B→A |\n|---|---|---|---|---|")
for a, b, dice, ca, cb, kind in sorted([n for n in near if n[5] != "exact"], key=lambda n: -min(len(items[n[0]]["ar"]), len(items[n[1]]["ar"])))[:150]:
    if len(items[a]["ar"]) > len(items[b]["ar"]): a, b, ca, cb = b, a, cb, ca
    L.append("| %s | %s/%s «%s» (%d) | %s/%s «%s» (%d) | %.0f%% | %.0f%% / %.0f%% |" % (kind, items[a]["file"], items[a]["id"], items[a]["title"], len(items[a]["ar"]), items[b]["file"], items[b]["id"], items[b]["title"], len(items[b]["ar"]), 100 * dice, 100 * ca, 100 * cb))
if len(near) - nk["exact"] > 150: L.append("\n(… %d more pairs in the CSV relations column)" % (len(near) - nk["exact"] - 150))
L.append("\n## (c) Most-repeated / largest duplicated sections (top 40 by chars × extra copies)\n")
L.append("| chars | items | head of section | items |\n|---|---|---|---|")
for s, v in sorted(dupsecs.items(), key=lambda kv: -len(kv[0]) * (len(kv[1]) - 1))[:40]:
    ids = ", ".join(items[i]["id"] for i in sorted(v)[:10]) + (" …" if len(v) > 10 else "")
    L.append("| %d | %d | %s… | %s |" % (len(s), len(v), s[:60], ids))
L.append("\nFull per-item data: `%s.csv` (cluster number, chars, shared/redundant chars, number of duplicated sections, relations).\n" % os.path.basename(OUT))
open(OUT + ".md", "w", encoding="utf-8").write("\n".join(L) + "\n")
print("\n".join(L[:30]))
