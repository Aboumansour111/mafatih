from kit import *
import json
L=load();X='mulhaq_b553'
f,it=L[X]
json.dump({'file':f,'item':it},open(R+f'/docs/audit/deleted/{X}.json','w'),ensure_ascii=False,indent=2)
del L[X];save(L)
OA='owner-approved 2026-12-06 10:32 (Q1 الف)'
mset(X,status='deleted',owner='Hark s42',addnote=f's40: deleted — every piece complete elsewhere: secs 0,1,3–6 = ERF 389 in mulhaq_adhkar_sobh_sham (Arabic identical; secs 0/3 translation wording differs only; sec 0 translation = amal_rajab_ruz1), sec 2 = mulhaq_bayn_ghurub_nawm (Arabic+translation identical); real «فصل سوم» = standalone items ERF 378–385; no refs/ر.ک. to it — {OA}. JSON in deleted/')
print('ok')
