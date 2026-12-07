from k50 import *
L=load()
S,info,keep=rebuild_chapter(L,'ziyarat_kazemain',[969,281,282,283,284,285,971,286,287,288,289,290,972,291,292],'older print of the Kazimayn chapter (per-section bigram match ≈0.80, misaligned Arabic/translation pairs e.g. old sec 14, book headings «فصل هشتم/بخش اول»; placeholder status); ERF 970 (salawat of Imam Jawad) not added separately because ERF 284 already holds it word for word')
save(L); print(len(S),keep)
