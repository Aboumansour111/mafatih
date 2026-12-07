import sys,collections
sys.path.insert(0,'.'); from kit import *
L=load()
idx=collections.defaultdict(set)
for i,(f,it) in L.items():
    for s in it['sections']:
        k=(ns(s.get('arabic')),ns(s.get('translation')))
        if len(k[0])+len(k[1])>40: idx[k].add(i)
for i,(f,it) in L.items():
    S=[(ns(s.get('arabic')),ns(s.get('translation'))) for s in it['sections']]
    S=[k for k in S if len(k[0])+len(k[1])>40]
    if len(S)<2: continue
    c=collections.Counter(j for k in S for j in idx[k] if j!=i)
    for j,n in c.most_common(2):
        if n>=2 and n>=0.5*len(S): print(f'{i} [{L[i][1]["title"]}] {n}/{len(S)} exact secs in {j} [{L[j][1]["title"]}]')
