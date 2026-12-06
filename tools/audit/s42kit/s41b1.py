from kit import *
import json
L=load()
def ar(i): return ''.join(ns(s['arabic']) for s in L[i][1]['sections'])
K=ar('amal_249')
OA='owner-approved 2026-12-06 10:45 (s40 Q1 الف)'
for X in ['amal_adeya_baad_salat_layl','amal_nawafil_salat_layl']:
    a=ar(X); print(X, len(a), a.replace(' ','') in K.replace(' ',''))
    f,it=L[X]
    json.dump({'file':f,'item':it},open(R+f'/docs/audit/deleted/{X}.json','w'),ensure_ascii=False,indent=2)
    del L[X]
    mset(X,status='deleted',owner='Hark s42',addnote=f's41: deleted — content = ERF 386 «فضیلت نماز شب», complete verbatim in amal_249 (kept unchanged, no note added); title did not match content; only loss = one short non-source note; no refs/ر.ک. to it — {OA}. JSON in deleted/')
save(L);print('ok')
