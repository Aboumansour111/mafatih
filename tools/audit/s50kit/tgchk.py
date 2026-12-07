from k50 import *
import pickle,collections,sys
C=pickle.load(open('/tmp/erfbg.pkl','rb'))
inv=collections.defaultdict(set)
for n,(t,S) in C.items():
    for g in S: inv[g].add(n)
L=load()
IB={i:itbg(it) for i,(f,it) in L.items()}
for i in sys.argv[1:]:
    it=L[i][1]; bad=[]; tot=0; ok=0
    for k,s in enumerate(it['sections']):
        b=bg(s.get('translation') or ''); 
        if len(b)<3: continue
        c=collections.Counter(n for g in b for n in inv[g] if len(inv[g])<40)
        r=max((len(b&C[n][1])/len(b) for n,_ in c.most_common(3)),default=0)
        tot+=len(b); ok+=r*len(b)
        if r<0.8: bad.append((k,round(r,2),(s.get('arabic') or '')[:30],(s.get('translation') or '')[:70].replace('\n',' ')))
    # other item covering same page
    print('=====',i,it['title'],'FA-from-ERF %.2f'%(ok/max(1,tot)),'sections',len(it['sections']),'| mt',it.get('ترجمه_ماشینی'))
    for x in bad: print('   ',x)
