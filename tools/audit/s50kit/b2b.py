from k50 import *
L=load(); f,it=L['azkar_baad_namaz']; backup('azkar_baad_namaz',it,'s50ref')
it['sections']=[note('ر.ک. «فضیلت آیَةُ الکُرسی بعد از هر نماز» (در بخش اعمال / ملحقات).')]
it['status']='ارجاع — متن کامل در mulhaq_b519'; it.pop('note',None); it.pop('ترجمه_ماشینی',None)
mset('azkar_baad_namaz',addnote='s50: identical to mulhaq_b519 (both = whole ERF 353 since the s49 rebuild; dup.py mutual 1.00/1.00) and in another list → owner rule «same content → one copy», done as in QUESTIONS_s48 Q1 = الف: the copy with the generic title becomes one «ر.ک.» line, mulhaq_b519 (ملحقات sequence, specific title) stays; backup docs/audit/replaced/azkar_baad_namaz.s50ref.json')
save(L)
