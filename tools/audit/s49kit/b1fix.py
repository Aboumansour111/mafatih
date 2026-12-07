from k49 import *
L=load()
for i in ['mulhaq_c650','mulhaq_d638']:
    f,it=L[i]; a=ns(' '.join(s['arabic']+' '+s['translation'] for s in it['sections']))
    it['sections']=fix_pairs(it['sections']); b=ns(' '.join(s['arabic']+' '+s['translation'] for s in it['sections']))
    assert sorted(a.split())==sorted(b.split()); show(i,90)
save(L)
