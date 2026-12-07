from k50 import *
import csv,pickle,collections
rows=list(csv.reader(open(M,newline='')));h=rows[0]
C=pickle.load(open('/tmp/erfbg.pkl','rb'))
inv=collections.defaultdict(set)
for n,(t,S) in C.items():
    for g in S: inv[g].add(n)
L=load(); done=[]
for r in rows[1:]:
    if r[h.index('status')]=='deleted' or r[h.index('translation')]!='AI' or r[4]!='ERF': continue
    i=r[1]; it=L[i][1]; A=itbg(it)
    c=collections.Counter(p for g in A for p in inv[g] if len(inv[g])<40)
    pages=[p for p,_ in c.most_common(6)]; U=set().union(*[C[p][1] for p in pages]) if pages else set()
    cov=len(A&U)/max(1,len(A))
    fa=bg(' '.join(s.get('translation') or '' for s in it['sections'])); fcov=len(fa&U)/max(1,len(fa))
    if cov>=0.97 and fcov>=0.97 and not arnofa(it):
        mset(i,translation='present',addnote=f's50: manifest translation «AI» was stale — {fcov:.2f} of the item\'s Persian bigrams (and {cov:.2f} of all) are on its ERF page(s) {sorted(pages[:3])} (Ansarian) → translation=present; text unchanged')
        if it.pop('ترجمه_ماشینی',None): pass
        done.append((i,round(cov,2),round(fcov,2)))
save(L); print(len(done)); [print(d) for d in done]
