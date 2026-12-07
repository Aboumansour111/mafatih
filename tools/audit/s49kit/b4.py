from k49 import *
L=load()
# amal_namaz_hussein: ERF 604 (method) + its in-page link «[برای مشاهده متن دعا کلیک کنید]» → ERF 998 (the du'a)
t1,S1=build(604); t2,S2=build(998)
assert S1[1]['translation']=='[برای مشاهده متن دعا کلیک کنید]'
tail=S1[2]['translation'].split('\n',1)[1]; assert tail.startswith('که دعای بلندی است')
f,it=L['amal_namaz_hussein']; backup('amal_namaz_hussein',it,'s49'); old=len(it['sections'])
it['sections']=[S1[0]]+S2+[note(tail)]; it['source_url']='https://erfan.ir/mafatih604/'; it['erfan_id']='604'
it.pop('note',None); it['status']='کامل — ترجمه انصاریان از عرفان'; it.pop('ترجمه_ماشینی',None)
mset('amal_namaz_hussein',source_url='https://erfan.ir/mafatih604/',translation='present',addnote=f's49: owner answer to QUESTIONS_s48 Q4 = الف (2026-12-07 11:44): older print with 5 non-verbatim «…» summary lines → rebuilt verbatim: ERF 604 «{t1}» (method) + the du\'a its in-page link opens, ERF 998 «{t2}» (whole), + the ERF 604 closing line «که دعای بلندی است [… بحارالانوار …]»; ERF 604\'s abbreviated «اللهم انت الذی…» / «بار خدایا!…» lines and the link label replaced by the full du\'a ({old} → {len(it["sections"])} sections); item link 998 → 604 (method page); backup docs/audit/replaced/amal_namaz_hussein.s49.json')
# mulhaq_namaz_hajat_jome
t,S=rebuild(L,'mulhaq_namaz_hajat_jome',435)
mset('mulhaq_namaz_hajat_jome',addnote='s49: the extra section «لا حول… / هیچ نیرو…» (s44 translation from ERF 879) is not on ERF 435 and is no longer in the item')
save(L)
# namaz_hussein (duas, «(مختصر)», placeholder): every section now inside amal_namaz_hussein (shortened older print, sec 4 Arabic/Persian misaligned)
L=load(); f,it=L['namaz_hussein']; backup('namaz_hussein',it,'s49ref')
it['sections']=[note('ر.ک. «نماز امام حسین (ع)» (در بخش اعمال؛ روش نماز و دعای کامل بعد از آن).')]; it['status']='ارجاع — متن کامل در amal_namaz_hussein'; it.pop('note',None); it.pop('ترجمه_ماشینی',None)
mset('namaz_hussein',addnote='s49: shortened older print (placeholder note; sec 4 Arabic/Persian misaligned), 100% inside amal_namaz_hussein after its s49 rebuild (ERF 604 + 998); owner rule «same content → one copy», done as in QUESTIONS_s48 Q1 = الف: now a single «ر.ک.» line; backup docs/audit/replaced/namaz_hussein.s49ref.json')
save(L)
