from kit import *
L=load();A=L['ziyarat_amir_mutlaqa'][1];M=L['ziyarat_aminullah'][1]
assert A['sections'][77]['translation'].startswith('زیارت دوم') and A['sections'][88]['translation'].startswith('زیارت سوم')
A['sections'][77:88]=[{'arabic':'','translation':'زیارت دوم (امین‌الله): ر.ک. «'+M['title']+'» (آیتم جداگانه).'}]
save(L)
mset('ziyarat_amir_mutlaqa',addnote='s37: sec 77–87 (Amin-Allah, old-spelling copy; ziyarat_aminullah = ERF 218 exact, translation incl. closing note identical) → ر.ک. (backup = s37 file above)')
