import sys,collections
sys.path.insert(0,'.'); from kit import *
L=load()
def bgs(t):
    w=ns(t).split(); return set(zip(w,w[1:]))
B={i:bgs(' '.join((s.get('arabic') or '')+' '+(s.get('translation') or '') for s in it['sections'])) for i,(f,it) in L.items()}
inv=collections.defaultdict(set)
for i,b in B.items():
    for g in b: inv[g].add(i)
for X in sys.argv[1:]:
    f,it=L[X]; print('#',X,it['title'],len(it['sections']))
    for k,s in enumerate(it['sections']):
        b=bgs((s.get('arabic') or '')+' '+(s.get('translation') or ''))
        if len(b)<6: continue
        c=collections.Counter()
        for g in b:
            for j in inv[g]:
                if j!=X: c[j]+=1
        hits=[(j,round(n/len(b),2)) for j,n in c.most_common(3) if n/len(b)>=0.6]
        if hits: print(f' [{k}] n={len(b)}',hits, '|',(s.get('translation') or s.get('arabic'))[:60].replace('\n',' '))
