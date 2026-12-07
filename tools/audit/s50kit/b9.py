from k50 import *
L=load()
rebuild_chapter(L,'ziyarat_rasul_shanbe',[730,31],'older print of the week-days chapter intro (ERF 730, 0.06–0.18 of the old heading/intro sections) + ERF 31 (0.55/0.82: book headings, «إِنَّا للّه…» inline in the instruction)')
it=L['ziyarat_rasul_shanbe'][1]; it['source_url']='https://erfan.ir/mafatih31/'; it['erfan_id']='31'
mset('ziyarat_rasul_shanbe',source_url='https://erfan.ir/mafatih31/',addnote='s50: item link = ERF 31 (the Saturday ziyarat; ERF 730 is the chapter intro it opens with, as in the old copy)')
for i,why in [('amal_044','text = ERF 104 verbatim up to its du\'a, which is a «ر.ک.» line to the separate item «سوم شعبان: میلاد امام حسین (ع) و دعای این روز» (earlier owner decision)'),('mulhaq_navishta_mayyit','text = ERF 580 (wdiff: only «لا اله/لااله» spacing and one bracketed instruction placed one line later)')]:
    it=L[i][1]; it['status']='کامل — ترجمه انصاریان از عرفان'
    mset(i,addnote=f's50: {why} → metadata only: status «تکمیل جزئی» → «کامل — ترجمه انصاریان از عرفان»; text unchanged')
save(L)
