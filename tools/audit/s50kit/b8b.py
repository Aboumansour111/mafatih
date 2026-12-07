from k50 import *
L=load(); f,it=L['namaz_mahdi']; backup('namaz_mahdi',it,'s50ref')
it['sections']=[note('ر.ک. «نماز امام زمان (عَلَيهِ السَّلَامُ) در شب جُمعه» (در بخش اعمال / ملحقات).')]
it['status']='ارجاع — متن کامل در mulhaq_c556'
mset('namaz_mahdi',addnote='s50: after its rebuild from ERF 442 identical to mulhaq_c556 (dup.py mutual 1.00/1.00) in another list → owner rule «same content → one copy», done as in QUESTIONS_s48 Q1 = الف: mulhaq_c556 (book-order ملحقات item) stays, namaz_mahdi becomes one «ر.ک.» line; backups docs/audit/replaced/namaz_mahdi.s50.json (old print) and namaz_mahdi.s50ref.json (rebuilt)')
save(L)
