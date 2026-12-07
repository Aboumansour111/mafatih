from k48 import *
import re
L=load(); rows=[]
cache={}
for i,(f,it) in L.items():
    m=re.search(r'erfan\.ir/mafatih(\d+)',it.get('source_url') or '')
    if not m: continue
    n=int(m.group(1))
    if n not in cache:
        try: t,x=erf_text(n); w=ns(x).split(); cache[n]=(t,set(zip(w,w[1:])))
        except Exception as e: cache[n]=('ERR',set())
    t,S=cache[n]
    if not S: continue
    a=ns(' '.join((s.get('arabic') or '')+' '+(s.get('translation') or '') for s in it['sections'])).split(); A=set(zip(a,a[1:]))
    ip=len(A&S)/max(1,len(A)); pi=len(A&S)/len(S)
    rows.append((round(ip,2),round(pi,2),i,n,it['title'],t,len(a),len(S)))
json.dump(rows,open('/workspace/work/s48_cov.json','w'),ensure_ascii=False)
for r in sorted(rows):
    if r[0]<0.9 or r[1]<0.9: print(*r,sep=' | ')
