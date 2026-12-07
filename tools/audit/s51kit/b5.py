import sys; sys.path.insert(0,'/workspace/work/mafatih-audit/tools/audit/s50kit')
from k50 import *
L=load()
for i in 'mulhaq_aqiq mulhaq_c586 amal_jamadi1 mulhaq_c556 amal_073'.split():
    u=L[i][1]['source_url']; assert u.startswith('https://erfan.ir/mafatih')
    mset(i,source_url=u,addnote=f's51 title/link check: manifest source_url synced to the item\'s own link {u} (its text is ≥0.95 that ERF page; the old manifest page was a neighbouring one); text unchanged')
assert L['dua_musa'][1].get('telegram_link')=='t.me/MAFATIH10313/63'
mset('dua_musa',source_code='TG2',source_url='https://t.me/MAFATIH10313/63',addnote='s51: manifest source ERF 158 → TG2 t.me/MAFATIH10313/63 (since s46q the sections are that post\'s text; only 0.22 of it is on ERF 158); text unchanged')
