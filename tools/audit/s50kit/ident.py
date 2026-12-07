"""Exact identical-pair check without dup.py's <60 inverted-index cut: items whose whole-text bigram sets are equal (or ≥0.98 both ways among items sharing a 6-gram)."""
from k50 import *
import collections
L=load(); B={i:itbg(it) for i,(f,it) in L.items()}
G={i:grams(' '.join((s.get('arabic') or '')+' '+(s.get('translation') or '') for s in it['sections'])) for i,(f,it) in L.items()}
inv=collections.defaultdict(set)
for i,g in G.items():
    for x in g: inv[x].add(i)
seen=set()
for i in L:
    if len(B[i])<5: continue
    c=collections.Counter(j for x in G[i] for j in inv[x] if j!=i)
    for j,_ in c.most_common(8):
        if (j,i) in seen or len(B[j])<5: continue
        a=len(B[i]&B[j]); r1=a/len(B[i]); r2=a/len(B[j])
        if r1>=0.98 and r2>=0.98: seen.add((i,j)); print(round(r1,3),round(r2,3),i,L[i][0],'|',j,L[j][0])
