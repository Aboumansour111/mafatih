from kit import *
import sys
L=load()
def find(S,C):
    sa=arw(L[S][1]); ca=L[C][1]['sections']
    if not sa: return None
    # find window of sections in C whose concatenated arabic words == sa (allow superset)
    best=None
    for i in range(len(ca)):
        acc=[]
        for j in range(i,len(ca)):
            acc+=ns(ca[j].get('arabic') or '').split()
            if acc==sa: return (i,j,'exact')
            if len(acc)>len(sa): break
    # fallback: ratio
    import difflib
    for i in range(len(ca)):
        acc=[]
        for j in range(i,len(ca)):
            acc+=ns(ca[j].get('arabic') or '').split()
            if len(acc)>=len(sa)*0.9:
                r=difflib.SequenceMatcher(None,acc,sa,autojunk=False).ratio()
                if r>0.9 and (best is None or r>best[2]): best=(i,j,round(r,3))
                break
    return best
for p in sys.argv[1:]:
    S,C=p.split(':')
    r=find(S,C); print(S,'in',C,'->',r, '| S secs',len(L[S][1]['sections']),'C secs',len(L[C][1]['sections']))
