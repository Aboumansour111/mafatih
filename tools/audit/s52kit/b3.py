"""s52 batch 3 — owner answers 2026-12-07 12:53: QUESTIONS_s51 Q1 = الف (dua_ayat_mulk → «ر.ک. نماز شب»), Q2 = الف (dua_eid_fitr → «ر.ک.» amal_140)."""
import sys; sys.path.insert(0,'/workspace/work/mafatih-audit/tools/audit/s50kit')
from k50 import *
L=load()
assert L['namaz_shab'][1]['title']=='نماز شب (تهجد)' and L['amal_140'][1]['title']=='اعمال شب عید فطر'
it=L['dua_ayat_mulk'][1]; backup('dua_ayat_mulk',it,'s52ref')
it['sections']=[note('ر.ک. «نماز شب (تهجد)» (در بخش ادعیه / روزانه).')]; it['status']='ارجاع — متن کامل در namaz_shab'; it.pop('note',None)
mset('dua_ayat_mulk',addnote='s52: owner answer to QUESTIONS_s51 Q1 = الف (2026-12-07 12:53): title did not fit the text (older print of ERF 387 «کیفیت نماز شب و پنج آیه آل عمران», 0.81 inside namaz_shab = ERF 386+387) → one «ر.ک. «نماز شب (تهجد)»» line; backup docs/audit/replaced/dua_ayat_mulk.s52ref.json')
it=L['dua_eid_fitr'][1]; backup('dua_eid_fitr',it,'s52ref')
it['sections']=[note('ر.ک. «اعمال شب عید فطر» (در بخش اعمال / شوال).')]; it['status']='ارجاع — متن کامل در amal_140'; it.pop('note',None)
mset('dua_eid_fitr',addnote='s52: owner answer to QUESTIONS_s51 Q2 = الف (2026-12-07 12:53): older print of ERF 148 (0.89 inside amal_140 = ERF 148 verbatim) → one «ر.ک. «اعمال شب عید فطر»» line; backup docs/audit/replaced/dua_eid_fitr.s52ref.json')
save(L)
