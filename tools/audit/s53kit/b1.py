"""s53 batch 1 — metadata only (text unchanged): owner answers 2026-12-07 14:54 to QUESTIONS_s52 Q1/Q2/Q3 = الف."""
import sys; sys.path.insert(0,'/workspace/work/mafatih-audit/tools/audit/s50kit')
from k50 import *
import json
OWN='owner answer 2026-12-07 14:54'
L=load()
B=R+'/docs/audit/replaced/'
for i in ['dua_sayfi_saghir','dua_hijab_ali','ziyarat_anbia','dua_ahd_ziy']:
    json.dump(L[i][1],open(B+i+'.s53meta.json','w'),ensure_ascii=False,indent=2)
# Q1
it=L['dua_sayfi_saghir'][1]; assert it.pop('ترجمه_ماشینی') is True
mset('dua_sayfi_saghir',translation='present',addnote=f's53: {OWN} to QUESTIONS_s52 Q1 = الف: manifest translation AI → present and item flag «ترجمه_ماشینی» removed (Persian is ERF 50); text unchanged; backup docs/audit/replaced/dua_sayfi_saghir.s53meta.json')
# Q3
ST='کامل — عربی از کانال، ترجمه از عرفان'
for i in ['dua_hijab_ali','ziyarat_anbia']:
    it=L[i][1]; old=it.get('status'); it['status']=ST
    mset(i,addnote=f's53: {OWN} to QUESTIONS_s52 Q3 = الف (as QUESTIONS_s50 Q1): status «{old}» → «{ST}»; manifest translation=present, so no AI label; text unchanged; backup docs/audit/replaced/{i}.s53meta.json')
it=L['dua_ahd_ziy'][1]; old=it.pop('note'); assert old.startswith('جای‌نگهدار')
mset('dua_ahd_ziy',addnote=f's53: {OWN} to QUESTIONS_s52 Q3 = الف: stale note «{old}» removed; status left as is; text unchanged; backup docs/audit/replaced/dua_ahd_ziy.s53meta.json')
save(L); print('ok')
