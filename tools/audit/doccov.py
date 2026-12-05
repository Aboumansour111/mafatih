"""Compare one item with one cached doc: lists doc Arabic segments missing in the item (--) and app Arabic not in doc. Usage: python3 tools/audit/doccov.py <id> <erfan id | Chan/post | yamani slug> [--ctx]"""
import sys, os, json, re, csv
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..'))
from common import *
# usage: cov.py <id> <doc: erfan id | TG chan/post | Y13 slug | path> [--fa]
a = sys.argv[1:]
iid, d = a[0], a[1]
allit = {}
for f in FILES:
    for it in load_items(f): allit[it['id']] = it
it = allit[iid]
if re.fullmatch(r'\d+', d): doc = open('docs/audit/cache/erfan/%s.txt' % d, encoding='utf-8').read()
elif '/' in d and not d.startswith('docs'):
    ch, p = d.split('/'); doc = json.load(open('docs/audit/cache/telegram/%s.json' % ch, encoding='utf-8'))[p]
elif d.startswith('docs'): doc = open(d, encoding='utf-8').read()
else: doc = open('docs/audit/cache/yamani/%s.txt' % d, encoding='utf-8').read()
AR = re.compile(r'[\u064B-\u0652]')
def isar(s): return len(AR.findall(s)) > 3
def strip_lead(s):
    w = s.split()
    k = 0
    while k < len(w) - 1 and not AR.search(w[k]): k += 1
    return ' '.join(w[k:]) if k < 4 else s
def nz(s): return normalize(strip_lead(s)).replace(' ', '')
app = nz(' '.join((s.get('arabic') or '') + ' ' + (s.get('translation') or '') for s in it['sections']))
segs = [p.strip() for line in doc.split('\n') for p in re.split(r'(?<=[.:؛!؟»،,])\s+(?=\S)', line) if p.strip()]
miss = 0; tot = 0; first = last = None
for k, s in enumerate(segs):
    if not isar(s) and '--fa' not in a: continue
    n = nz(s)
    if len(n) < 8: continue
    tot += 1
    ok = n in app
    if ok:
        first = k if first is None else first; last = k
    else:
        miss += 1
    print(('   ' if ok else '-- ') + str(k), s[:110])
print('doc segs ar:', tot, 'missing:', miss, 'first/last found:', first, last, 'of', len(segs))
# reverse: app arabic sentences not in doc
dn = nz(doc); rm = 0
for s in it['sections']:
    for p in re.split(r'(?<=[.:؛!؟»،,])\s+(?=\S)', s.get('arabic') or ''):
        n = nz(p)
        if len(n) >= 8 and n not in dn: rm += 1; print('APP-NOT-IN-DOC', p[:100])
print('app arabic segs not in doc:', rm)
if '--ctx' in a:
    import unicodedata
    full = ' '.join((s.get('arabic') or '') + ' ' + (s.get('translation') or '') for s in it['sections'])
    for k, s in enumerate(segs):
        if not isar(s): continue
        n = nz(s)
        if len(n) < 8 or n in app: continue
        # previous found seg
        j = k - 1
        while j >= 0 and not (isar(segs[j]) and nz(segs[j]) in app and len(nz(segs[j])) >= 8): j -= 1
        print('\nMISS', k, s[:150])
        if j >= 0:
            w = normalize(strip_lead(segs[j])).split()[-3:]
            nf = normalize(full)
            p = nf.find(' '.join(w))
            print('  prev:', segs[j][-60:])
            print('  app after prev:', nf[p:p + 260] if p >= 0 else '?')
