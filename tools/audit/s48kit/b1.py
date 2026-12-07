from k48 import *
L=load()
# 1) mulhaq_ahkam_dafn ⊂ dafn_mayyit (same ERF 590)
delete(L,'mulhaq_ahkam_dafn','first 4 sections of ERF 590 «آداب دفن میت» (cut off at «سپس لَحَد را بچیند و بگوید:» with the du\'a missing) under a title not on the page («احکام دفن اموات»); dafn_mayyit = the whole ERF 590 (page_in_item 0.99) and contains it; same content → one copy (dafn_mayyit)')
# 2) tg_MahdiMedia5_37366 ⊂ tg_MahdiMedia5_1261
delete(L,'tg_MahdiMedia5_37366','repost of Sahifa du\'a 27 (لأهل الثغور) cut off after «وتفرق به عددهم» with «اللهم...» and with the list of nations shortened to «من أمم الشرك»; every other line word-for-word in tg_MahdiMedia5_1261 (full du\'a 27 with its source line); same content → one copy (1261)')
# 3) tg_MahdiMedia5_9648 ⊂ tg_MahdiMedia5_30025
delete(L,'tg_MahdiMedia5_9648','older post of the same 17 Rabi al-Awwal list; every section word-for-word in tg_MahdiMedia5_30025 (the later post adds the quote of Sayed Ahmad al-Hasan and «وتعظيم هذا اليوم»); same content → one copy (30025)')
# 4) ziyarat_hussein_nisf_rajab ← ERF 267
t,x=erf_text(267); S=erf_sections2(x); assert len(S)==9 and t.startswith('زیارت امام حسین')
f,it=L['ziyarat_hussein_nisf_rajab']; backup('ziyarat_hussein_nisf_rajab',it,'s48')
S.append(note('ر.ک. «زیارت امام حسین (ع) — نیمه شعبان» (آیتم جداگانه): «زیارت اول» که در متن بالا به آن اشاره شده، یعنی زیارت اول رجب و نیمهٔ رجب و نیمهٔ شعبان، در آنجا آمده است.'))
it['sections']=S; it['source_url']='https://erfan.ir/mafatih267/'; it['erfan_id']='267'; it.pop('note',None); it['status']='کامل — ترجمه انصاریان از عرفان'; it.pop('ترجمه_ماشینی',None)
mset('ziyarat_hussein_nisf_rajab',translation='present',addnote='s48: rebuilt verbatim from ERF 267 «زیارت امام حسین(ع) در نیمه رجب» (9 sections) + one «ر.ک.» line to ziyarat_hussein_nisf_shaban for «زیارت اول»; old copy was an older-print text with a broken tail (sec 9 cut mid-sentence, sec 10 a stray Persian line «1- سلام بر تو…» and «[صفحه 1065]»), whole-text bigram match 79%; placeholder note «جای‌نگهدار» removed; backup docs/audit/replaced/ziyarat_hussein_nisf_rajab.s48.json')
# 5) ziyarat_hussein_nisf_shaban ← ERF 268 + ERF 266
t8,x8=erf_text(268); S8=erf_sections2(x8); assert len(S8)==2
t6,x6=erf_text(266); S6=erf_sections2(x6); assert len(S6)==12
f,it=L['ziyarat_hussein_nisf_shaban']; backup('ziyarat_hussein_nisf_shaban',it,'s48')
it['sections']=S8+[note(t6)]+S6; it['source_url']='https://erfan.ir/mafatih268/'; it['erfan_id']='268'; it.pop('note',None); it['status']='کامل — ترجمه انصاریان از عرفان'; it.pop('ترجمه_ماشینی',None)
mset('ziyarat_hussein_nisf_shaban',source_url='https://erfan.ir/mafatih268/',translation='present',addnote='s48: rebuilt verbatim: ERF 268 «زیارت امام حسین(ع) در نیمه شعبان» (its own page: intro says the words are of two kinds, the «اوّل رجب» ziyarat and Kaf\'ami\'s) + heading = ERF 266 title + ERF 266 «زیارت امام حسین(ع) در اول و نیمه رجب و نیمه شعبان» (12 sections); old copy was ERF 266+267+269 in an older print under this title, with ERF 268 missing its intro and the nisf-rajab (= ziyarat_hussein_nisf_rajab) and qadr (= ziyarat_hussein_qadr) parts duplicated; placeholder note removed; backup docs/audit/replaced/ziyarat_hussein_nisf_shaban.s48.json')
save(L); print(len(L))
