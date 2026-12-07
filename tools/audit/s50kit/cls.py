from k50 import *
L=load()
for i,(f,it) in L.items():
    if not ph(it): continue
    u=murl(i) or ''; m=re.search(r'erfan\.ir/mafatih(\d+)',u)
    mt=it.get('ترجمه_ماشینی'); a=arnofa(it)
    if m:
        ip,pi,t=cov(it,int(m.group(1)))
        print(f'{ip:.2f} {pi:.2f} ERF{m.group(1)} {i} nofa={a} mt={bool(mt)} {it.get("source")}')
    else: print(f'NOERF {i} nofa={a} mt={bool(mt)} {it.get("source")} {u}')
