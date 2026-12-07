from k50 import *
import pickle,sys,collections
C=pickle.load(open('/tmp/erfbg.pkl','rb'))
inv=collections.defaultdict(set)
for n,(t,S) in C.items():
    for g in S: inv[g].add(n)
L=load()
def smap(i):
    it=L[i][1]; out=[]
    for k,s in enumerate(it['sections']):
        b=bg((s.get('arabic') or '')+' '+(s.get('translation') or ''))
        c=collections.Counter(n for g in b for n in inv[g] if len(inv[g])<40)
        if not b: out.append((k,None,0,0)); continue
        best=max(((len(b&C[n][1])/len(b),n) for n,_ in c.most_common(5)),default=(0,None))
        out.append((k,best[1],round(best[0],2),len(b)))
    return out
if __name__=='__main__':
    for i in sys.argv[1:]:
        it=L[i][1]; print('=====',i,it['title'],len(it['sections']))
        for k,n,r,nb in smap(i):
            s=it['sections'][k]; print(f'  [{k}] ERF{n} {r} n={nb} | {(s.get("arabic") or "")[:40]} | {(s.get("translation") or "")[:70]}'.replace('\n',' '))
