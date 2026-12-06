from kit import *
import copy
L=load()
K=L['amal_044'][1]; backup('amal_044',copy.deepcopy(K))
S=K['sections']
assert S[0]['translation'].rstrip().endswith('این دعا را بخوان:') and ns(S[1]['arabic']).startswith('اللهم انی اسالک بحق المولود') and ns(S[5]['translation']).startswith('بعد از این دعا')
S[0]['translation']=S[0]['translation'].rstrip()+' ر.ک. «سوم شعبان: میلاد امام حسین (ع) و دعای این روز» (آیتم جداگانه).'
K['sections']=[S[0]]+S[5:]
save(L)
mset('amal_044',owner='Hark s35',addnote='s35: tgconf with tg_MahdiMedia5_35267 — dua «اللهم إني أسألك بحق المولود…» Arabic on ERF 104 differs from post MahdiMedia5/35267 («طلبة/طلبته», «ننتظر/ننظر», «مسيء») → Telegram rule + standalone-dua rule: dua sections removed, «ر.ک.» to the post item; Imam Husayn\'s dua and Ibn Ayyash note kept; backup replaced/amal_044.s35.json')
mset('tg_MahdiMedia5_35267',owner='Hark s35',addnote='s35: checked = post 35267 word-for-word (keeper for the dua part of amal_044)')
