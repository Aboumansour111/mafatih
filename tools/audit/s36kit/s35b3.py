from kit import *
import copy
L=load()
K=L['amal_031'][1]; backup('amal_031',copy.deepcopy(K))
S=K['sections']
assert S[8]['translation'].rstrip().endswith('این دعا را بخوانند:') and ns(S[9]['arabic']).startswith('یا من امر بالعفو')
t15=S[15]['translation']; j=t15.index('نویسنده گوید')
S[8]['translation']=S[8]['translation'].rstrip()+' ر.ک. «دعای روز مبعث (۲۷ رجب)» (آیتم جداگانه).'
K['sections']=S[:9]+[{'arabic':'','translation':t15[j:]}]+S[16:]
save(L)
mset('amal_031',owner='Hark s35',addnote='s35: tgconf with tg_MahdiMedia5_13189 — Mab\'ath-day dua «يا من أمر بالعفو…» Arabic on ERF 97 differs from post MahdiMedia5/13189 (e.g. post lacks «الذي أكرمتنا به أول أشهر الحرم…») → Telegram rule + standalone-dua rule: dua sections removed, «ر.ک.» to the post item; author note «نویسنده گوید…» and «هشتم…» kept; backup replaced/amal_031.s35.json')
mset('tg_MahdiMedia5_13189',owner='Hark s35',addnote='s35: checked = post 13189 word-for-word (keeper for the dua part of amal_031)')
print(len(K['sections']))
