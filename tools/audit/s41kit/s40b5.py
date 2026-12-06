from kit import *
import copy
L=load();A=L['mulhaq_ar_rizq'][1];backup('mulhaq_ar_rizq',copy.deepcopy(A),'s40')
S=A['sections'];s0=S[0];head='📚الفقيه ج1 ص 306.'
assert s0['translation'].startswith(head+'\n—— تکمیل از مفاتیح الجنان')
ids=['mulhaq_namaz_rizq','amal_erf430','amal_erf431','amal_erf432','amal_erf433','amal_erf434','mulhaq_namaz_hajat_jome','mulhaq_b601','mulhaq_b603','mulhaq_c550','mulhaq_c554','mulhaq_c556']
t='، '.join('«'+L[i][1]['title']+'»' for i in ids)
A['sections']=[{'arabic':s0['arabic'],'translation':head},{'arabic':'','translation':'تکمیل از مفاتیح الجنان (نماز زیاد شدن روزی و نمازهای حاجت): ر.ک. '+t+' (آیتم‌های جداگانه).'}]
save(L)
mset('mulhaq_ar_rizq',owner='Hark s41',addnote='s40: standalone rule — secs 0(tail)–40 were an old-print «تکمیل از مفاتیح» of ERF 428–442 (char coverage vs ERF ≥0.75–0.89 = translation-wording/footnote differences only; Arabic same); every page already standalone verbatim (428–429 mulhaq_namaz_rizq, 430–434 amal_erf430–434, 435 mulhaq_namaz_hajat_jome, 436 mulhaq_b601, 437 mulhaq_b603, 438–440 mulhaq_c550, 441 mulhaq_c554, 442 mulhaq_c556) → replaced by one ر.ک. line; channel post (الفقيه ج1 ص306) kept untouched; backup replaced/mulhaq_ar_rizq.s41.json')
print(A['sections'][1]['translation'])
