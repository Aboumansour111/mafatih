import sys; sys.path.insert(0,'/workspace/work/mafatih-audit/tools/audit/s50kit')
from k50 import *
L=load()
def fixN(t): return t.replace(' N (','  (').replace('  (',' (').replace('. N(','. (')
for i,a,b in [('amal_122',9,11),('amal_123',1,3)]:
    it=L[i][1]; backup(i,it,'s51'); S=it['sections']
    assert ' N (' in S[a]['translation'] and S[b]['translation']=='و حجّت بن الحسن)'
    S[a]['translation']=fixN(S[a]['translation']); S[b]['translation']=''
it=L['amal_122'][1]; S=it['sections']
assert '. N(' in S[14]['translation'] and S[16]['arabic']=='امشب، امشب' and not S[16]['translation']
S[14]['translation']=fixN(S[14]['translation']); S[16]={**S[16],'arabic':'','translation':'امشب، امشب'}
for i in ('amal_122','amal_123'):
    L[i][1].pop('ترجمه_ماشینی',None)
mset('amal_122',translation='present',addnote='s51 task1: Persian = Ansarian ERF 135/866 verbatim except a stray «N» marker (sec 9, 14), an AI line «و حجّت بن الحسن)» under the Arabic «الحُجَّةِ بْنِ الحَسَنِ)» (sec 11; the source instruction «(و به جاى فلان بن فلان بگو: حجت بن الحسن)» already stands in sec 9) and Persian «امشب، امشب» stored in the arabic field (sec 16 → translation) → those removed/moved; translation AI → present; backup replaced/amal_122.s51.json')
mset('amal_123',translation='present',addnote='s51 task1: same fix as amal_122 (ERF 866): stray «N» in sec 1 and AI line «و حجّت بن الحسن)» in sec 3 removed; rest Ansarian verbatim; translation AI → present; backup replaced/amal_123.s51.json')
it=L['amal_145'][1]; backup('amal_145',it,'s51'); S=it['sections']
assert S[41]['translation'].startswith('و این روزت') and S[42]['translation'].startswith('امروزت')
S[41]['translation']=''
mset('amal_145',addnote='s51 task1: = ERF 150 verbatim except two AI glosses; sec 41 AI gloss removed (its source translation is sec 42 «امروزت را به بازی…», so the Persian stood twice); the AI gloss of the Qur\'an verse in sec 8 kept (ERF gives no translation; fixed rule) → translation stays AI; backup replaced/amal_145.s51.json')
mset('amal_146',addnote='s51 task1: = ERF 877 verbatim + AI gloss of the Qur\'an verse (sec 1; ERF gives none; fixed rule) → translation stays AI; no change')
save(L)
