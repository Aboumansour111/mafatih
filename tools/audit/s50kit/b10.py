from k50 import *
L=load()
rebuild_chapter(L,'ziyarat_askariyain',[979,302,303],'linked to Telegram MahdiMedia5/2161 but only 0.31 of its Arabic is in that post: the item is an older print of ERF 979 + 302 + 303 (sections 8–14 a repeated copy of 1–6, ERF 303 cut off at «أَشْهَدُ یَا مَوْلایَ…», manifest translation=AI, ترجمه_ماشینی flag)')
mset('ziyarat_askariyain',source_code='ERF')
rebuild_chapter(L,'ziyarat_askari',[304,305],'linked to Telegram MAFATIH10313/1069 but only 0.18 of its Arabic is in that post: the item is an older print of ERF 304 + 305 (manifest translation=AI, ترجمه_ماشینی flag; 0.97 of its Persian already Ansarian)')
mset('ziyarat_askari',source_code='ERF')
for i in ['ziyarat_askariyain','ziyarat_askari']:
    it=L[i][1]; it['source']='عرفان / ترجمه انصاریان (مفاتیح الجنان)'; it.pop('telegram_link',None)
save(L)
