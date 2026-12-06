from kit import *
import copy
L=load()
t=tgtext('MAFATIH10313',545)
paras=[p.strip() for p in t.split('🔅')[1:]]
paras[-1]=paras[-1].split('◃◃')[0].strip()
assert len(paras)==6
p1,p2=paras[0],paras[1]
k=p2.index('أَشْهَدُ')
U=L['ziyarat_shuhada_uhud'][1]; backup('ziyarat_shuhada_uhud',copy.deepcopy(U))
S=U['sections']
S[1]['arabic']=p1+'\n'+p2[:k].strip()
S[2]['arabic']=p2[k:].strip()+'\n'+paras[2]
S[3]['arabic']=paras[3]+'\n'+paras[4]
S[4]['arabic']=paras[5]
U['note']='متن عربی کلمه‌به‌کلمه از پست تلگرام MAFATIH10313/545؛ ترجمه انصاریان (عرفان).'
U['telegram_link']='https://t.me/MAFATIH10313/545'
# verify: arabic words == post words
pw=ns(' '.join(paras)).split(); aw=arw(U); assert pw==aw,(len(pw),len(aw))
K=L['ziyarat_shuhada_karbala'][1]; backup('ziyarat_shuhada_karbala',copy.deepcopy(K))
s5=K['sections'][5]; j=s5['translation'].index('ذکرمساجد')
assert ns(s5['translation'][:j]).startswith(ns('و سوره'))
rest={'arabic':'','translation':s5['translation'][j:]}
ref={'arabic':'','translation':'زیارت شهدای احد: ر.ک. «زیارت شهدای احد» (آیتم جداگانه).'}
K['sections']=[ref,rest]+K['sections'][6:]
save(L)
mset('ziyarat_shuhada_uhud',status='fixed',owner='Hark s35',addnote='s35: tgconf with ziyarat_shuhada_karbala — post 545 Arabic differs from ERF 206 (ERF copy lacked «أشهد أن» and had typo «لرسوتله») → Telegram rule: Arabic = post 545 word-for-word, post has no translation so Ansarian translation kept; backup replaced/ziyarat_shuhada_uhud.s35.json')
mset('ziyarat_shuhada_karbala',status='review',owner='Hark s35',addnote='s35: Uhud ziyarat (ERF 206, same text as ziyarat_shuhada_uhud) removed with «ر.ک.»; backup replaced/ziyarat_shuhada_karbala.s35.json. REVIEW: title mislabel (Q5) — item holds no Karbala-martyrs text; it is ERF 207 (Medina mosques), 208 (farewell of the Prophet), 209 (Medina duties) — unique, no other item — plus ERF 210+ (mostly in ziyarat_fazilat_amir). Real «زیارت شهدای کربلا» text is inside ziyarat_wareth / ziyarat_hussein_mutlaqa / amal_171. Next: make ERF 207/208/209 standalone items verbatim, drop the 210 part where covered, then decide the Karbala title')
print('ok',len(K['sections']))
