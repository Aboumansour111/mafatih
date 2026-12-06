from kit import *
import copy
L=load();C=L['mulhaq_c644'][1];S=C['sections']
pairs=[('mulhaq_c646',7,'سوم:'),('mulhaq_c652',75,'نوزدهم:')]
for i,h,lab in pairs:
    X=L[i][1]['sections']; assert S[h]['translation'].strip()==lab,(S[h],lab)
    for k in range(3):
        a,b=S[h+1+k],X[k]
        assert ns(a.get('arabic',''))==ns(b.get('arabic','')) and ns(a['translation'])==ns(b['translation']),(i,k)
backup('mulhaq_c644',copy.deepcopy(C),'s36')
new=[]
skip={8,9,10,76,77,78}
for k,s in enumerate(S):
    if k in skip:
        if k==8: new.append({'arabic':'','translation':'ر.ک. «دعای (یا من اظهر الجمیل)» (آیتم جداگانه در همین بخش).'})
        if k==76: new.append({'arabic':'','translation':'ر.ک. «دعای الحاح» (آیتم جداگانه در همین بخش).'})
        continue
    new.append(s)
C['sections']=new
save(L)
mset('mulhaq_c644',owner='Hark s36',addnote='s36: owner answer to s31 Q1 = no (2026-12-06 09:24, chapter keeps its title): only «سوم» (= mulhaq_c646) and «نوزدهم» (= mulhaq_c652) moved out — lead-in, du\'a and closing line verified identical (Arabic and translation) and replaced by «ر.ک.» line; other 28 du\'as stay; backup replaced/mulhaq_c644.s36.json')
for i in ('mulhaq_c646','mulhaq_c652'): mset(i,owner='Hark s36',addnote='s36: now the only copy; removed from mulhaq_c644 (فصل دهم) with «ر.ک.»')
print(len(S),'->',len(new))
