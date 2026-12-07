from k48 import *
import glob,re,pickle,os
P='/tmp/erfbg.pkl'
if os.path.exists(P): C=pickle.load(open(P,'rb'))
else:
    C={}
    for p in glob.glob('/tmp/erf*.html'):
        n=int(re.search(r'erf(\d+)',p).group(1))
        try: t,x=erf_text(n)
        except Exception: continue
        w=ns(x).split(); C[n]=(t,set(zip(w,w[1:])))
    pickle.dump(C,open(P,'wb'))
L=load()
for i in sys.argv[1:]:
    it=L[i][1]; a=ns(' '.join((s.get('arabic') or '')+' '+(s.get('translation') or '') for s in it['sections'])).split(); A=set(zip(a,a[1:]))
    r=sorted(((len(A&S)/max(1,len(A)),len(A&S)/max(1,len(S)),n,t) for n,(t,S) in C.items()),reverse=True)[:4]
    print(i,'[',it['title'],']',it.get('source_url'),len(a)); [print('   %.2f %.2f %d %s'%x) for x in r]
