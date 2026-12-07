from k50 import *
L=load(); done=[]
for i,(f,it) in L.items():
    if not ph(it): continue
    u=murl(i) or ''; m=re.search(r'erfan\.ir/mafatih(\d+)',u)
    if not m: continue
    n=int(m.group(1)); ip,pi,t=cov(it,n)
    if ip<0.99 or arnofa(it): continue
    ch=[]
    if (it.get('note') or '').startswith('جای‌نگهدار'): it.pop('note'); ch.append('stale placeholder note «جای‌نگهدار…» removed')
    if 'تکمیل جزئی' in (it.get('status') or ''): it['status']='کامل — ترجمه انصاریان از عرفان'; ch.append('status «تکمیل جزئی» → «کامل — ترجمه انصاریان از عرفان»')
    if it.pop('ترجمه_ماشینی',None): ch.append('flag ترجمه_ماشینی removed')
    if ch:
        mset(i,addnote=f's50: text already verbatim ERF {n} (bigram coverage item-in-page {ip:.2f}, page-in-item {pi:.2f}{", sub-part of the page" if pi<0.9 else ""}; every Arabic section has its ERF translation) → metadata only: '+', '.join(ch)+'; text unchanged')
        done.append((i,n,round(ip,2),round(pi,2)))
save(L); print(len(done)); [print(d) for d in done]
