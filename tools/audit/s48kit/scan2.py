from k48 import *
import csv,re,pickle
L=load(); rows=list(csv.reader(open(M,newline='')));h=rows[0]
MU={r[1]:r[h.index('source_url')] for r in rows[1:] if r[h.index('status')]!='deleted'}
for i,(f,it) in L.items():
    ph=(it.get('note') or '').startswith('جای‌نگهدار') or 'تکمیل جزئی' in (it.get('status') or '')
    m=re.search(r'erfan\.ir/mafatih(\d+)',MU.get(i,''))
    if not m: 
        if ph: print('NOERF',i,it['title'],MU.get(i))
        continue
    n=int(m.group(1)); t,x=erf_text(n); w=ns(x).split(); W=set(zip(w,w[1:]))
    a=ns(' '.join((s.get('arabic') or '')+' '+(s.get('translation') or '') for s in it['sections'])).split(); A=set(zip(a,a[1:]))
    ip=len(A&W)/max(1,len(A)); pi=len(A&W)/max(1,len(W))
    if ph or (ip<0.9 and pi>0.5):
        print(f'{ip:.2f} {pi:.2f} {i} | {it["title"]} | ERF {n} {t} | ph={ph} | item_link={it.get("source_url")}')
