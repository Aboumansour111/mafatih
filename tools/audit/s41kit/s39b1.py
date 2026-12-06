from kit import *
import json,copy
L=load()
X='dua_sahifeh_7';K='tg_MAFATIH10313_87'
f,it=L[X]; Kt=L[K][1]
json.dump({'file':f,'item':it},open(R+f'/docs/audit/deleted/{X}.json','w'),ensure_ascii=False,indent=2)
backup(K,copy.deepcopy(Kt),'s39')
intro=it['sections'][0]; assert not intro['arabic']
Kt['sections'].insert(0,{'arabic':'','translation':intro['translation']})
A=L['amal_ch_270'][1]; backup('amal_ch_270',copy.deepcopy(A),'s39')
n=0
for s in A['sections']:
    if 'دعای هفتم صحیفه سجادیه' in s['translation']:
        s['translation']=s['translation'].replace('«دعای هفتم صحیفه سجادیه»','«'+Kt['title']+'»'); n+=1
assert n==1
del L[X]
OA='owner-approved 2026-12-06 10:10 (Q1)'
mset(X,status='deleted',owner='Hark s41',addnote=f's40: merged into {K} (same du\'a «یا من تحل», Arabic differs only فهي/وهي, سننك[سنتك]/سنتك); intro (حضرت هادی/کفعمی) copied word-for-word into keeper; Ansarian translation dropped — {OA}. JSON in deleted/')
mset(K,status='fixed',owner='Hark s41',addnote=f's40: intro section from dua_sahifeh_7 prepended verbatim (Q1 merge) — {OA}; backup replaced/{K}.s41.json')
mset('amal_ch_270',owner='Hark s41',addnote=f's40: ر.ک. repointed dua_sahifeh_7 → {K} (Q1) — {OA}')
save(L);print('ok')
