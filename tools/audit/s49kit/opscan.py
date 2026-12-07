from k49 import *
import csv,pickle
C=pickle.load(open('/tmp/erfbg.pkl','rb'))
L=load(); rows=list(csv.reader(open(M,newline='')));h=rows[0]; NOTE={r[1]:r[10] for r in rows[1:]}
def bg(t): w=ns(t).split(); return set(zip(w,w[1:]))
for line in open(R+'/docs/audit/OLDPRINT_s48.txt'):
    p=line.split(' | '); i=p[0].split()[2]; n=int(p[2].split()[1])
    f,it=L[i]; S=C[n][1]
    bad=[]
    for k,s in enumerate(it['sections']):
        b=bg(s['arabic']+' '+s['translation'])
        if len(b)>=4 and len(b&S)/len(b)<0.5:
            r=max(((len(b&T)/len(b),m) for m,(t,T) in C.items()),default=(0,0))
            bad.append((k,len(b),round(len(b&S)/len(b),2),r[1],round(r[0],2),(s['translation'] or s['arabic'])[:40]))
    kw=[w for w in ['owner','ر.ک','removed','DECISION','split','trim','approved'] if w in NOTE[i]]
    print(p[0].split()[0],p[0].split()[1],i,n,len(it['sections']),'kw=',kw); [print('    ',b) for b in bad]
