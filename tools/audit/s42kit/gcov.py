import os,sys,json
sys.path.insert(0,'.')
from common import *
ns={}; exec(open('/workspace/work/s42/s42g_seq.py').read().split('res={}')[0],ns); J=ns['J']; items=ns['items']
G={}
def add(k,t):
    t=J(tokens(t))
    for g in zip(t,t[1:],t[2:],t[3:]): G.setdefault(g,set()).add(k)
for f in os.listdir(CACHE+'/erfan'): add('erf'+f[:-4],open(CACHE+'/erfan/'+f).read())
for ch in ['MAFATIH10313','MahdiMedia5']:
    for k,v in json.load(open(CACHE+f'/telegram/{ch}.json')).items(): add(ch+'/'+k,v)
for f in os.listdir(CACHE+'/yamani'): t=open(CACHE+'/yamani/'+f).read(); add(t.split('\n')[0],t)
res={}
for iid in sys.argv[1:]:
    ar,fa=item_text(items[iid]); r=[]
    for txt in (ar,fa):
        a=J(tokens(txt)); cov=[0]*len(a); from collections import Counter; c=Counter()
        for k in range(len(a)-3):
            s=G.get(tuple(a[k:k+4]))
            if s:
                for j in range(k,k+4): cov[j]=1
                c.update(s)
        r.append((round(100*sum(cov)/len(a)) if a else None,len(a),[d for d,_ in c.most_common(6)]))
    res[iid]=r; print(iid,'AR',r[0],'FA',r[1][:2],r[1][2][:4])
json.dump(res,open('/workspace/work/s42/gcov.json','w'))
