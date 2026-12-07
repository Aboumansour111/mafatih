from k50 import *
L=load()
rebuild_chapter(L,'ziyarat_masjid_sahla',[243,244,245],'older print of the Sahla / Zayd / Sa\'sa\'a mosque section (per-section bigram match ≈0.80, a hand-inserted Arabic tasbih line not on the page, book headings; placeholder note)')
rebuild(L,'namaz_mahdi',442,'older print of ERF 442 (0.76/0.53: the Persian translations of the dhikrs and of the du\'a missing, book heading)',tag='s50')
rebuild(L,'dua_salawat_muhammad',200,'older print of its own page ERF 200 «صلوات بر حضرت رسول خدا(ص) و فضیلت آن» (0.69/0.82: stray line «و (عَلَيهِ السَّلَامُ).» as Arabic, translation of ERF 199 glued in)',tag='s50')
t,S=rebuild(L,'dua_shifa_sar',455,'older print of ERF 455 (0.79/0.68: Arabic and translations shifted by one section, book heading «تعویذ درد سر و درد گوش»)',tag='s50')
it=L['dua_shifa_sar'][1]; S=it['sections']
assert S[4]['translation'].endswith('[دو سوره') and S[5]['translation']=='و' and S[6]['translation'].startswith(']')
p=S[4]['translation'].split('\n',1)
inline=p[1]+' '+S[5]['arabic']+' '+S[5]['translation']+' '+S[6]['arabic']+S[6]['translation'].split('\n')[0]
rest=S[6]['translation'].split('\n')[1:]
S[4]=note('\n'.join([p[0],inline]+rest)); del S[5:7]
mset('dua_shifa_sar',addnote='s50: on ERF 455 the two sura names «قُلْ أَعُوذُ بِرَبِّ الْفَلَقِ» / «قُلْ أَعُوذُ بِرَبِّ النَّاسِ» stand inside a Persian sentence («… و «مُعَوَّذتین» [دو سوره … و …] می‌خواندند …»); the parser had split them into two Arabic sections with «و» and «] می‌خواندند…» as translations → joined back into the one sentence as on the page (text unchanged)')
save(L)
for i in ['dua_shifa_sar']: show(i,140)
