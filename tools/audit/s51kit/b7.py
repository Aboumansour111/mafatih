import sys; sys.path.insert(0,'/workspace/work/mafatih-audit/tools/audit/s50kit')
from k50 import *
L=load(); it=L['amal_256'][1]; backup('amal_256',it,'s51ref')
it['sections']=[note('ر.ک. «تعقیب نماز عصر» (در بخش ادعیه / روزانه).')]
it['status']='ارجاع — متن کامل در taqibat_asr'
mset('amal_256',addnote='s51: identical to taqibat_asr after its s51 rebuild (both = whole ERF 4; dup.py mutual 0.97/0.98) and in another list → owner rule «same content → one copy», done as in QUESTIONS_s48 Q1 = الف and the s49 amal_230 precedent (amals-list copy → «ر.ک.» to taqibat_*): amal_256 becomes one «ر.ک.» line, taqibat_asr stays; backup docs/audit/replaced/amal_256.s51ref.json')
save(L)
