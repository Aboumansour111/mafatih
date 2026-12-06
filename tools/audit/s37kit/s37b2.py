from kit import *
import copy
L=load();F=L['dua_faraj'][1];Z=L['ziyarat_ch_011'][1]
backup('dua_faraj',copy.deepcopy(F),'s37');backup('ziyarat_ch_011',copy.deepcopy(Z),'s37')
t8=Z['sections'][8]['translation'].replace('🖤 I مفاتیح یمانی I','').strip()
assert F['sections'][1]['translation'].startswith('╘')
F['sections'][1]['translation']=t8
F['note']='s37: ترجمهٔ فارسی (به‌جای خط تزئینی) از پست کانال مفاتیح یمانی که قبلاً درون «زیارت سید حسن حمامی (ره)» بود؛ متن عربی یکسان.'
ref='متن دعا: ر.ک. «'+F['title']+'» (آیتم جداگانه).'
Z['sections'][7]={'arabic':'🤩اَلسَّلامُ عَلَی الحُسَین🤩','translation':Z['sections'][7]['translation']+'\n'+ref}
del Z['sections'][8]
save(L)
mset('dua_faraj',owner='Hark s37',addnote='s37: decorative translation line replaced by channel Persian translation (from ziyarat_ch_011 sec 8); backup replaced/dua_faraj.s37.json')
mset('ziyarat_ch_011',owner='Hark s37',addnote='s37 standalone rule: two copies of dua al-faraj (sec 7–8, Arabic identical to dua_faraj except channel tags) → «ر.ک.»; recitation captions kept; backup replaced/ziyarat_ch_011.s37.json')
