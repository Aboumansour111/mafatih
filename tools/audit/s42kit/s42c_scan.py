from kit import *
L=load()
G={i:grams(' '.join((s.get('arabic') or '') for s in it['sections'])) for i,(f,it) in L.items()}
ids=[i for i in G if len(G[i])>=20]
idx={}
for i in ids:
    for g in G[i]: idx.setdefault(g,set()).add(i)
pairs=set()
for i in ids:
    cnt={}
    for g in G[i]:
        for j in idx[g]:
            if j!=i: cnt[j]=cnt.get(j,0)+1
    for j,c in cnt.items():
        a=c/len(G[i]); 
        if a>=0.9:
            b=len(G[i]&G[j])/len(G[j])
            if b>=0.9: pairs.add(tuple(sorted((i,j))))
for i,j in sorted(pairs):
    a=len(G[i]&G[j]);print(f"{i}|{L[i][0]}|{L[i][1]['title']}  <>  {j}|{L[j][0]}|{L[j][1]['title']}  {a/len(G[i]):.2f}/{a/len(G[j]):.2f}")
