from kit import *
import copy
L=load(); OA='owner-approved 2026-12-06 10:10 (Q3)'
mset('dua_afzal_zikr',status='ok',owner='Hark s42',addnote=f's39 Q3-1: decision A — keep as is — {OA}')
it=L['mulhaq_safe_thief'][1]; backup('mulhaq_safe_thief',copy.deepcopy(it),'s39')
a=open('/tmp/ans.txt').read().split('\n'); t={l.split('|')[1]:l.split('|')[2] for l in a if l.startswith('17|11')}
it['sections'][1]['translation']=t['110']+' '+t['111']
mset('mulhaq_safe_thief',status='ok',owner='Hark s42',addnote=f's39 Q3-3: decision A — full verses 17:110–111 kept; «...»-shortened translation completed with Ansarian Quran translation verbatim (tanzil.net fa.ansarian 17:110–111) — {OA}; backup replaced/mulhaq_safe_thief.s42.json')
it=L['amal_qiraat_sur_khas'][1]; backup('amal_qiraat_sur_khas',copy.deepcopy(it),'s39')
it['sections']=it['sections'][:1]
mset('amal_qiraat_sur_khas',status='fixed',owner='Hark s42',addnote=f's39 Q3-7: decision B — only the Sahifa sentence (sec 0) kept; partial Yasin/Waqia and AI-written list removed — {OA}; backup replaced/amal_qiraat_sur_khas.s42.json')
save(L);print('ok')
