from k48 import *
L=load()
# ziyarat_munajat_kufa: wrong text (partial old copy of munajat_shabaniyeh) under the Kufa-munajat title → rebuild from its own page ERF 239
t,x=erf_text(239); S=erf_sections3(x); assert len(S)==8
f,it=L['ziyarat_munajat_kufa']; backup('ziyarat_munajat_kufa',it,'s48')
it['sections']=S; it['source_url']='https://erfan.ir/mafatih239/'; it['erfan_id']='239'; it.pop('note',None); it['status']='کامل — ترجمه انصاریان از عرفان'; it.pop('ترجمه_ماشینی',None)
mset('ziyarat_munajat_kufa',source_url='https://erfan.ir/mafatih239/',translation='present',addnote=f's48: text did not match its title: it was the first two-thirds of Munajat Sha\'baniyya (ERF 101, older print; 90% inside munajat_shabaniyeh, which is the whole ERF 101) under «مناجات امیرالمؤمنین در مسجد کوفه»; rebuilt verbatim from its own page ERF 239 «{t}» (8 sections; same text also inside the chapter ziyarat_masjid_kufa, kept as a sub-item like namaz_kazem); placeholder note removed; backup docs/audit/replaced/ziyarat_munajat_kufa.s48.json')
# istighfar_subh: title «استغفار بعد از نماز صبح» but text = ERF 313 (ziyarat of the Imam of the Age after Fajr)
t,x=erf_text(313); S=erf_sections3(x); assert len(S)==4
f,it=L['istighfar_subh']; backup('istighfar_subh',it,'s48'); old=it['title']
it['title']='زیارت امام زمان (عج) بعد از نماز صبح'
it['sections']=S; it['source_url']='https://erfan.ir/mafatih313/'; it['erfan_id']='313'; it.pop('note',None); it['status']='کامل — ترجمه انصاریان از عرفان'; it.pop('ترجمه_ماشینی',None)
mset('istighfar_subh',title=it['title'],translation='present',addnote=f's48: title «{old}» did not match the text (no istighfar in it; it is the ziyarat of Sahib al-Zaman after the Fajr prayer, ERF 313) → «{it["title"]}» (ERF 313 heading «{t}»); text rebuilt verbatim from ERF 313 (old copy: older print with book heading «عمل دوم…», 75% bigram match); placeholder note removed; backup docs/audit/replaced/istighfar_subh.s48.json')
save(L); print(len(L))
