from kit import *
import json
L=load();D=L['dua_ch_018'][1]
for i,(f,it) in L.items():
    for s in it['sections']:
        assert 'دعای یا من ارجوه' not in s['translation'] or i=='dua_ch_018', i
json.dump(D,open(R+'/docs/audit/deleted/dua_ch_018.json','w'),ensure_ascii=False,indent=2)
del L['dua_ch_018']; save(L)
mset('dua_ch_018',status='deleted',owner='Hark s37',addnote='s37 Q5: mislabelled «دعای یا من ارجوه»; content = ERF 493 «سوم» (= mulhaq_c646, spacing variants + one doubled «مولاه») + opening of «چهارم» (= mulhaq_c644 exact); orphan 0. Real «یا من أرجوه» = tg_MAFATIH10313_1335 (and mulhaq_c644 «هفدهم»). Deleted, JSON in deleted/')
