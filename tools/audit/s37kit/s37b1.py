from kit import *
import json,subprocess,re,copy
L=load()
raw=subprocess.run(['python3','tg.py','MAFATIH10313','1002','20000'],capture_output=True,text=True).stdout
body=raw.split('🌺 ذکر تشهد پایانی 🌺',1)[1].split('🙌🏻 مفاتیح یمانی')[0]
ar,rest=body.split('❗️این ذکر برای تشهد کفایت می‌کند.')
fa=rest.split('➕ ترجمه:',1)[1]
fa='\n'.join(l.rstrip() for l in fa.strip().split('\n'))
ar=ar.strip()
d=L['dua_sabah'][1]
assert ns(ar)==ns(d['sections'][2]['arabic'])
new={'id':'tg_MAFATIH10313_1002','title':'ذکر تشهد پایانی','category':'amal','subcategory':'نمازهای مستحب',
 'source':'کانال مفاتیح‌الجنان یمانی (@MAFATIH10313)','source_url':'https://t.me/MAFATIH10313/1002','telegram_link':'t.me/MAFATIH10313/1002',
 'status':'افزوده‌شده از کانال تلگرام','note':'s37: متن عین پست ۱۰۰۲ کانال؛ قبلاً فقط به‌اشتباه درون «دعای صبحگاه» (dua_sabah) بود.',
 'sections':[{'arabic':ar,'translation':fa},{'arabic':'','translation':'❗️این ذکر برای تشهد کفایت می‌کند.'}]}
# insert after amal_ch_273 in amals
A=json.load(open(D+'amals.json')); idx=[x['id'] for x in A].index('amal_ch_273')
L2={}
for i,(f,it) in L.items():
    L2[i]=(f,it)
    if i=='amal_ch_273': L2[new['id']]=('amals',new)
L=L2
a=L['amal_ch_273'][1]; s12=a['sections'][12]['translation']; assert s12.count('📌 تشهد پایانی')==1
backup('amal_ch_273',copy.deepcopy(a),'s37')
a['sections'][12]['translation']=s12.replace('📌 تشهد پایانی','📌 تشهد پایانی: ر.ک. «ذکر تشهد پایانی» (آیتم جداگانه).')
json.dump(d,open(R+'/docs/audit/deleted/dua_sabah.json','w'),ensure_ascii=False,indent=2)
del L['dua_sabah']
save(L)
madd(['amals','tg_MAFATIH10313_1002','ذکر تشهد پایانی','amal','TG2','https://t.me/MAFATIH10313/1002','100','fixed','present','Hark s37','s37: new item verbatim from post 1002 (Arabic + channel translation); text was orphaned inside mislabelled dua_sabah (sections 2–4)'])
mset('amal_ch_273',owner='Hark s37',addnote='s37: «تشهد پایانی» line → ر.ک. tg_MAFATIH10313_1002 (backup replaced/amal_ch_273.s37.json)')
mset('dua_sabah',status='deleted',owner='Hark s37',addnote='s37 Q5: mislabelled compilation; real «دعای صبحگاه» = tg_MAFATIH10313_25 (same link /25). Content: 0–1 = dua_hijab_ali, 2–4 = post 1002 → new tg_MAFATIH10313_1002, 5–7 = dua_ahd, 9 = tg_MAFATIH10313_713, 10 ≈ mulhaq_darman_faramushi, 8 = series header only; deleted (JSON in deleted/)')
print('ok',len(fa))
