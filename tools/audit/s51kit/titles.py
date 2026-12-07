import sys,re,csv; sys.path.insert(0,'/workspace/work/mafatih-audit/tools/audit/s50kit')
from k50 import *
import pickle; C=pickle.load(open('/tmp/erfbg.pkl','rb'))
L=load()
rows={r[1]:r for r in csv.reader(open(M))}
STOP=set('و در از به با که ع س ص عج اعمال دعای دعا زیارت نماز روز شب ماه the'.split())
def tw(s): return set(w for w in ns(s).split() if w not in STOP and len(w)>1)
out=[]
for i,(f,it) in L.items():
    r=rows.get(i)
    if not r or r[7]=='deleted' or r[4]!='ERF': continue
    m=re.search(r'mafatih(\d+)',r[5] or '')
    if not m or int(m.group(1)) not in C: continue
    n=int(m.group(1)); et=C[n][0]; a,b=tw(it['title']),tw(et)
    if not a or not (a&b):
        A=itbg(it); cv=round(len(A&C[n][1])/max(1,len(A)),2)
        out.append((cv,i,it['title'],n,et))
for x in sorted(out): print(*x,sep=' | ')
print(len(out))
