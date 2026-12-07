import sys; sys.path.insert(0,'/workspace/work/mafatih-audit/tools/audit/s50kit')
from k50 import *
L=load(); it=L['taqibat_asr'][1]; print(it.get('note')); assert not it.get('note')
t,S=rebuild(L,'taqibat_asr',4,why='older print of its own ERF 4 page (wording variants, a printed-page marker «صفحه177», app-only heading «تعقیب نماز عصر به نقل از کتاب مصباح المجتهد»)',tag='s51')
print(t,len(S),check(S)); save(L)
