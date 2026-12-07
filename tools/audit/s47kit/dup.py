import sys,json,collections
sys.path.insert(0,'.'); from kit import *
L=load()
def bg(it):
    w=ns(' '.join((s.get('arabic') or '')+' '+(s.get('translation') or '') for s in it['sections'])).split()
    return set(zip(w,w[1:]))
B={i:bg(it) for i,(f,it) in L.items()}
inv=collections.defaultdict(set)
for i,b in B.items():
    for g in b: inv[g].add(i)
cont={};both=[]
for i,b in B.items():
    if len(b)<5: continue
    c=collections.Counter()
    for g in b:
        if len(inv[g])<60:
            for j in inv[g]:
                if j!=i: c[j]+=1
    best=None
    for j,n in c.most_common(5):
        r=len(b&B[j])/len(b)
        if best is None or r>best[1]: best=(j,r)
    if best and best[1]>=0.9:
        cont[i]=best
for i,(j,r) in cont.items():
    if j in cont and cont[j][0]==i and i<j: both.append((i,j,round(r,3),round(cont[j][1],3)))
print('items',len(L),'contained>=90%',len(cont),f'{100*len(cont)/len(L):.1f}%','mutual',len(both))
json.dump({'cont':cont,'both':both},open('dupstats.json','w'),ensure_ascii=False,indent=1)
for x in both: print(x)
