import sys
from kit import *
L=load();X=sys.argv[1];rng=sys.argv[2] if len(sys.argv)>2 else None
it=L[X][1];secs=range(len(it['sections']))
if rng: a,b=map(int,rng.split('-'));secs=range(a,b+1)
idx={}
for i,(f,o) in L.items():
    if i==X: continue
    for s in o['sections']:
        for fld in ('arabic','translation'):
            for g in grams(s.get(fld) or '',6): idx.setdefault(g,set()).add(i)
for k in secs:
    s=it['sections'][k]
    for fld in ('arabic','translation'):
        G=grams(s.get(fld) or '',6)
        if not G: continue
        from collections import Counter
        c=Counter(j for g in G for j in idx.get(g,()))
        best=c.most_common(2)
        print(k,fld[:2],len(G),[(j,round(n/len(G),2)) for j,n in best])
