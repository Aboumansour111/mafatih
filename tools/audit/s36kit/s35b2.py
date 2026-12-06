from kit import *
import copy
L=load()
K=L['taqibat_maghrib'][1]; backup('taqibat_maghrib',copy.deepcopy(K))
S=K['sections']
assert ns(S[9]['translation']).startswith(ns('و بین نماز مغرب و عشاء')) and len(S)==17
intro=S[9]['translation'].split('. در رکعت اول')[0]
assert 'دو رکعت است' in intro
K['sections']=S[:9]+[{'arabic':'','translation':intro+'. ر.ک. «نماز غفیله» (آیتم جداگانه).'}]
save(L)
mset('taqibat_maghrib',status='fixed',owner='Hark s35',addnote='s35: tgconf with namaz_ghufayla — Ghufayla Arabic here (ERF 5/746) differs from post MAFATIH10313/2622 («وَ آلِهِ» vs «وَ آلِ مُحَمَّدٍ» ×2) → Telegram rule + standalone-dua rule: Ghufayla sections removed (standalone namaz_ghufayla = post 2622 verbatim; ERF instructions/hadith also kept in amal_salat_ghafila and amal_230), intro sentence kept with «ر.ک.»; backup replaced/taqibat_maghrib.s35.json')
mset('namaz_ghufayla',owner='Hark s35',addnote='s35: checked = post 2622 word-for-word (keeper for taqibat_maghrib Ghufayla part)')
print(K['sections'][-1])
