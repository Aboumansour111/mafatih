from k50 import *
L=load()
S,info,keep=rebuild_chapter(L,'ziyarat_imam_reza',[293,294,295,974,975,296,297,976,977,298,978,299,300,663,301],'older print of the Imam Rida chapter (per-section bigram match ≈0.82, stray sections from other pages, old instruction wording; partial status); app note «از کامل‌ترین و معروف‌ترین زیارات امام رضا (ع)» (not from a source) dropped')
save(L); print(len(S),keep)
