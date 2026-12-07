import sys
sys.path.insert(0,'.'); from kit import *
from kit import _isar
L=load()
B={}
for i,(f,it) in L.items():
    w=ns(' '.join((s.get('arabic') or '')+' '+(s.get('translation') or '') for s in it['sections'])).split(); B[i]=set(zip(w,w[1:]))
allb=set().union(*B.values())
for n in map(int,sys.argv[1:]):
    t,x=erf_text(n); w=ns(x).split(); S=set(zip(w,w[1:]))
    if not S: print(n,t,'EMPTY'); continue
    best=sorted(((len(S&b)/len(S),i) for i,b in B.items()),reverse=True)[:2]
    tot=len(S&allb)/len(S)
    lines=[l for l in x.split('\n') if l.strip() and not l.startswith('پخش صوت')]
    ar=sum(1 for l in lines if _isar(l))
    print(f'{n} | {t} | words={len(w)} arabic_lines={ar} | union_cov={tot:.2f} | best={[(round(c,2),i) for c,i in best]}')
    miss=[l for l in lines if len(ns(l).split())>4 and not set(zip(ns(l).split(),ns(l).split()[1:]))<=allb]
    print('   missing lines:',len(miss),'| e.g.',' / '.join(m[:70] for m in miss[:3]))
