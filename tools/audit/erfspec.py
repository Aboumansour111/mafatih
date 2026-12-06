"""Draft a rebuild/addsec spec from a cached source doc: split the doc text between two phrases into alternating
Arabic (diacritized) / Persian runs and pair them into sections with [start,end] word markers.
Usage: python3 tools/audit/erfspec.py <doc path> "<start phrase>" "<end phrase>" --file F --id ID [--intro] [--out spec.json]
       [--mode rebuild|addsec] [--replace all|a,b] [--after N]
The spec is only a draft for rebuild.py/addsec.py (which do the verbatim cutting); the script checks that the cut sections
cover the whole range in order (skeleton comparison) and prints each section's head/tail for review."""
import os, sys, re, json
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
src = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "addsec.py"), encoding="utf-8").read()
exec(src[:src.index("sp = json.load")])  # skel(), cut()
a = sys.argv[1:]
doc, s_ph, e_ph = a[0], a[1], a[2]
opt = lambda k, d=None: a[a.index(k) + 1] if k in a else d
t = open(doc, encoding="utf-8").read()
S, I = skel(t)
ks = S.find(skel(s_ph)[0]); assert ks >= 0, "start phrase not found"
ke = S.find(skel(e_ph)[0], ks); assert ke >= 0, "end phrase not found"
i0, i1 = I[ks], I[ke + len(skel(e_ph)[0]) - 1] + 1
while i1 < len(t) and (unicodedata.category(t[i1]).startswith("M") or t[i1] in ".،؛:!؟»)﴾"): i1 += 1
seg = t[i0:i1]
HAR = re.compile(r"[\u064B-\u0650\u0652]")  # harakat without shadda (Persian words may carry shadda)
words = [(m.start() + i0, m.end() + i0, m.group()) for m in re.finditer(r"\S+", seg)]
def kind(w):
    if not re.search(r"[\u0600-\u06FF]", w): return None  # punctuation / brackets: neutral
    return "A" if len(HAR.findall(w)) >= 1 else "P"
ks_ = [kind(w[2]) for w in words]
for i in range(len(words) - 1):  # «پخش صوت» audio-player labels are dropped (run boundary)
    if words[i][2] == "پخش" and words[i + 1][2].startswith("صوت"):
        ks_[i] = ks_[i + 1] = "X"
        if words[i + 1][2].endswith(":"):  # «پخش صوت: <reciter name>» — drop the name too
            q = i + 2
            while q < len(words) and kind(words[q][2]) == "P": ks_[q] = "X"; q += 1
# neutral words take the previous kind
for i, k in enumerate(ks_):
    if k is None: ks_[i] = ks_[i - 1] if i and ks_[i - 1] != "X" else "P"
def runs(ks_):
    out = []
    for i, k in enumerate(ks_):
        if out and out[-1][0] == k: out[-1][2] = i
        else: out.append([k, i, i])
    return out
# smooth: short runs (<=2 words; <=4 for Arabic quoted inside Persian) absorbed by neighbours
def smooth(kk, lim):
    changed = True
    while changed:
        changed = False
        r = runs(ks_)
        for j in range(1, len(r) - 1):
            k, x, y = r[j]
            if k == kk and r[j - 1][0] == r[j + 1][0] != k and r[j - 1][0] != "X" and y - x + 1 <= lim:
                for q in range(x, y + 1): ks_[q] = r[j - 1][0]
                changed = True; break
smooth("P", 2)
smooth("A", 4)
changed = True
while changed:  # a short diacritized run between Persian and an audio label is part of a Persian heading
    changed = False; r = runs(ks_)
    for j in range(1, len(r) - 1):
        if r[j][0] == "A" and r[j - 1][0] == "P" and r[j + 1][0] == "X" and r[j][2] - r[j][1] < 4:
            for q in range(r[j][1], r[j][2] + 1): ks_[q] = "P"
            changed = True; break
smooth("A", 4)
r0 = runs(ks_); r = []
for j, x in enumerate(r0):  # a short heading at the end of a Persian run, right before an audio label, becomes its own run
    if x[0] == "P" and j + 1 < len(r0) and r0[j + 1][0] == "X":
        ends = [q for q in range(x[1], x[2]) if re.search(r"[.!؟:؛]$", words[q][2])]
        if ends and 1 <= x[2] - ends[-1] <= 12:
            r.append(["P", x[1], ends[-1]]); r.append(["P", ends[-1] + 1, x[2]]); continue
    if x[0] != "X": r.append(x)
def mk(x, y, n=6):
    ws = [w[2] for w in words[x:y + 1]]
    st = " ".join(ws[:n]); en = " ".join(ws[-n:])
    return [st, en]
secs = []
j = 0
if r and r[0][0] == "P":
    if "--intro" in a: secs.append({"arabic": "", "translation": mk(r[0][1], r[0][2])})
    j = 1
while j < len(r):
    k, x, y = r[j]
    if k == "A":
        sec = {"arabic": mk(x, y), "translation": ""}
        if j + 1 < len(r): sec["translation"] = mk(r[j + 1][1], r[j + 1][2]); j += 2
        else: j += 1
    else:
        sec = {"arabic": "", "translation": mk(x, y)}; j += 1
    secs.append(sec)
# verify cuts
cur = i0 if not ("--intro" in a) else i0
cur = i0
got = ""
for s in secs:
    for k in ("arabic", "translation"):
        if isinstance(s[k], list):
            txt, cur2 = cut(t, s[k], cur)
            # extend end marker until the cut ends where the run ends
            s["_len"] = s.get("_len", 0) + len(txt)
            got += txt + " "; cur = cur2
first = 0 if ("--intro" in a or not r or r[0][0] == "A") else 1
st0 = words[r[first][1]][0] if first < len(r) else i0

xs = [(w[0], w[1]) for w, k in zip(words, ks_) if k == "X" and w[0] >= st0]
body, pos = [], st0
for a0, b0 in xs: body.append(t[pos:a0]); pos = b0
body.append(t[pos:i1])
cov = len(skel(got)[0]) / max(1, len(skel("".join(body))[0]))
for s in secs: s.pop("_len", None)
mode = opt("--mode", "rebuild")
spec = {"file": opt("--file"), "id": opt("--id"), "doc": doc}
if mode == "rebuild":
    rp = opt("--replace", "all"); spec["replace"] = rp if rp == "all" else [int(x) for x in rp.split(",")]
else:
    spec["after"] = int(opt("--after", "-1"))
spec["note"] = opt("--note", "")
spec["sections"] = secs
print("sections:", len(secs), "skeleton coverage of range: %.3f" % cov, "(vs range minus «پخش صوت» labels; must be 1.000)")
out = opt("--out")
if out: json.dump(spec, open(out, "w", encoding="utf-8"), ensure_ascii=False, indent=0); print("spec ->", out)
