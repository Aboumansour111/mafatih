import json,sys
sys.path.insert(0,'.'); from kit import *
L=load()
X='dua_azkar_ruzane'; backup(X,L[X][1],'s47'); s=L[X][1]['sections']
assert s[18]['translation']=='۱۰- هنگام صبح:' and s[19]['translation']=='۱۱- هنگام زوال (ظهر):' and s[20]['translation']=='۱۲- هنگام عصر:'
s[18]['translation']+='\nر.ک. «دعای صبحگاه» (آیتم جداگانه در همین بخش).'
s[19]['translation']+='\nر.ک. «دعای «یا من أرجوه» (دعای هر روز ماه رجب)» (آیتم جداگانه در بخش اعمال / رجب).\nسپس با دست راست ریش خود را بگیرد و انگشت اشاره دست راست خود را تکان بدهد و بگوید: (يا ذا الجلال والإكرام يا ذا النعماء والجود يا ذا المن والطول حرم شيبتي على النار).'
s[20]['translation']+='\nر.ک. «دعای شامگاه» (آیتم جداگانه در همین بخش).'
mset(X,addnote='s47: «ر.ک.» pointers placed under the three empty headings (۱۰ صبح / ۱۱ زوال / ۱۲ عصر) where the standalone du\'as were removed in s31; the post\'s instruction for ۱۱ «سپس با دست راست ریش خود را بگیرد … حرم شيبتي على النار)» restored verbatim from MAFATIH10313/104 (it is not in tg_MAFATIH10313_1335); backup docs/audit/replaced/dua_azkar_ruzane.s47.json')
D_='mulhaq_ch_azkar_daily'; f,it=L[D_]
json.dump(it,open(R+f'/docs/audit/deleted/{D_}.json','w'),ensure_ascii=False,indent=2)
del L[D_]; save(L)
mset(D_,status='deleted',addnote='s47: DELETED — same content as dua_azkar_ruzane (both = post MAFATIH10313/103–104; this copy was a partial, corrupted extraction: counts «(0 مرتبه)»، «(00 بار)»، «آيات (2-24)», items 10–14 missing); whole-text bigram containment in dua_azkar_ruzane 91%, the rest = the corrupted digits; owner rule same content → one copy; backup docs/audit/deleted/mulhaq_ch_azkar_daily.json')
print(len(L))
