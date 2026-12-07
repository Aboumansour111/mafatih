"""s52 batch 4 — manifest only (as s51 batch 4): source_url synced to the item's own erfan link where the item is ≥0.94 that page and the manifest page holds clearly less of it."""
import sys; sys.path.insert(0,'/workspace/work/mafatih-audit/tools/audit/s50kit')
from k50 import *
import re
L=load()
for i in 'amal_043 amal_104 mulhaq_c596 amal_079 mulhaq_b509'.split():
    it=L[i][1]; u=it['source_url']; n=int(re.search(r'mafatih(\d+)/?$',u).group(1)); mu=murl(i); m=int(re.search(r'mafatih(\d+)',mu).group(1))
    a=cov(it,n)[0]; b=cov(it,m)[0]; assert a>=0.94 and b<=0.7,(i,a,b)
    mset(i,source_url=u,addnote=f's52 link check: manifest source_url ERF {m} ({b:.2f} of the item there) → the item\'s own link {u} ({a:.2f}); text unchanged')
    print(i,m,'->',n,round(b,2),round(a,2))
