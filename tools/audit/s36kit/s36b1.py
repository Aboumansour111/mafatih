from kit import *
import copy
L=load()
f,X=L['dua_ya_man_arju']; assert f=='amals'
json.dump(X,open(R+'/docs/audit/deleted/dua_ya_man_arju.json','w'),ensure_ascii=False,indent=2)
del L['dua_ya_man_arju']
A=L['amal_002'][1]
old='«دعای یا من ارجوه» (آیتم جداگانه در بخش اعمال ماهانه)'
assert A['note'].count(old)==1
A['note']=A['note'].replace(old,'«دعای «یا من أرجوه» (دعای هر روز ماه رجب)» (آیتم جداگانه در بخش اعمال / رجب)')
save(L)
mset('dua_ya_man_arju',status='deleted',owner='Hark s36',addnote='s36: owner «بله» 2026-12-06 09:10 (s32 Q2) — deleted; keeper tg_MAFATIH10313_1335. Lost by owner decision: «راوی گفت…» line and Ansarian translation (Ibn Tawus intro still in amal_002 act 8). Full JSON at docs/audit/deleted/dua_ya_man_arju.json')
mset('amal_002',owner='Hark s36',addnote='s36: act-8 pointer now → tg_MAFATIH10313_1335 «دعای «یا من أرجوه» (دعای هر روز ماه رجب)» (dua_ya_man_arju deleted by owner)')
mset('tg_MAFATIH10313_1335',owner='Hark s36',addnote='s36: dua_ya_man_arju deleted (owner yes); this is the only copy; amal_002 points here')
