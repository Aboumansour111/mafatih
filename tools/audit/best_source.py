"""For each manifest row of a status: greedy best source docs from the WHOLE cache (not source_url) by Arabic segment hits; per doc: h=hits/doc Arabic segs, H=head missing, G=gap, T=tail. Usage: python3 tools/audit/best_source.py --status review [--file f] [--ids a,b]  (cache index in /tmp/docidx.pkl)"""
import sys, os, json, re, csv, glob, pickle
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..'))
from common import *
# usage: best.py [--status review] [--file f] [--ids a,b]  -> per item best doc by Arabic segment hits + GAP/TAIL/HEAD counts
a = sys.argv[1:]
status = a[a.index('--status') + 1] if '--status' in a else 'review'
fsel = a[a.index('--file') + 1] if '--file' in a else None
ids = set(a[a.index('--ids') + 1].split(',')) if '--ids' in a else None
AR = re.compile(r'[\u064B-\u0652]')
SPL = re.compile(r'(?<=[.:؛!؟»،,])\s+(?=\S)')
def isar(s): return len(AR.findall(s)) > 3
def strip_lead(s):
    w = s.split()
    k = 0
    while k < len(w) - 1 and not AR.search(w[k]): k += 1
    return ' '.join(w[k:]) if k < 4 else s
def nz(s): return normalize(strip_lead(s)).replace(' ', '')
def segs(text): return [p.strip() for line in text.split('\n') for p in SPL.split(line) if p.strip()]
PK = '/tmp/docidx.pkl'
if os.path.exists(PK): docs, idx = pickle.load(open(PK, 'rb'))
else:
    docs = {}
    for f in glob.glob('docs/audit/cache/erfan/*.txt'): docs['ERF:' + os.path.basename(f)[:-4]] = open(f, encoding='utf-8').read()
    for f in glob.glob('docs/audit/cache/yamani/*.txt'): docs['Y13:' + os.path.basename(f)[:-4]] = open(f, encoding='utf-8').read().partition('\n')[2]
    for ch in ('MAFATIH10313', 'MahdiMedia5'):
        for k, v in json.load(open('docs/audit/cache/telegram/%s.json' % ch, encoding='utf-8')).items(): docs['TG:%s/%s' % (ch, k)] = v
    idx = {}
    for k, v in docs.items():
        for s in segs(v):
            if isar(s):
                n = nz(s)
                if len(n) >= 12: idx.setdefault(n, set()).add(k)
    pickle.dump((docs, idx), open(PK, 'wb'))
rows = list(csv.DictReader(open(MANIFEST, encoding='utf-8')))
allit = {}
for f in FILES:
    for it in load_items(f): allit[it['id']] = it
for r in rows:
    if r['status'] != status or (fsel and r['file'] != fsel) or (ids and r['id'] not in ids): continue
    it = allit.get(r['id'])
    if not it: continue
    app = nz(' '.join((s.get('arabic') or '') + ' ' + (s.get('translation') or '') for s in it['sections']))
    mine = [nz(p) for s in it['sections'] for p in SPL.split(s.get('arabic') or '') if isar(p)]
    mine = [m for m in mine if len(m) >= 12]
    cnt = {}
    for m in mine:
        for d in idx.get(m, ()): cnt[d] = cnt.get(d, 0) + 1
    if not cnt:
        print('NOHIT', r['id'], it['title'][:40], '| arsegs', len(mine)); continue
    left = set(mine); out = []
    for _ in range(8):
        cnt = {}
        for m in left:
            for d in idx.get(m, ()): cnt[d] = cnt.get(d, 0) + 1
        if not cnt: break
        d, h = max(cnt.items(), key=lambda x: (x[1], x[0].startswith('ERF')))
        if h < 2 and out: break
        ss = [nz(s) for s in segs(docs[d]) if isar(s)]
        ss = [s for s in ss if len(s) >= 12]
        f = [s in app for s in ss]
        i0 = f.index(True); i1 = len(f) - 1 - f[::-1].index(True)
        out.append('%s[h%d/%d H%d G%d T%d]' % (d, h, len(ss), i0, f[i0:i1 + 1].count(False), len(f) - 1 - i1))
        left -= set(ss)
    print('%-28s %-30s app%3d unc%3d %s' % (r['id'], it['title'][:30], len(mine), len(left), ' '.join(out)))
