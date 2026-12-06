from kit import *
import json
L=load()
P=[('tg_MahdiMedia5_808','dua_awza_shanbe'),('tg_MahdiMedia5_1084','tg_MahdiMedia5_292'),('tg_MahdiMedia5_659','tg_MahdiMedia5_391'),
('mulhaq_awdha_seshanbe','dua_awza_seshanbe'),('dua_awza_chaharshanbe','tg_MahdiMedia5_34419'),
('tg_MahdiMedia5_7568','dua_zahra_doshanbe'),('tg_MahdiMedia5_17458','dua_zahra_doshanbe'),('tg_MahdiMedia5_7404','dua_zahra_seshanbe'),('tg_MahdiMedia5_17146','dua_zahra_seshanbe'),
('tg_MahdiMedia5_1052','tg_MahdiMedia5_245'),('tg_MahdiMedia5_1253','tg_MahdiMedia5_245'),('tg_MahdiMedia5_1083','tg_MahdiMedia5_291'),('tg_MahdiMedia5_1275','tg_MahdiMedia5_291'),
('tg_MahdiMedia5_1145','tg_MahdiMedia5_392'),('tg_MahdiMedia5_1172','tg_MahdiMedia5_453'),('tg_MahdiMedia5_20040','tg_MahdiMedia5_453'),
('tg_MahdiMedia5_948','tg_MahdiMedia5_104'),('tg_MahdiMedia5_969','tg_MahdiMedia5_135'),('tg_MahdiMedia5_607','tg_MahdiMedia5_320'),
('tg_MahdiMedia5_1132','tg_MahdiMedia5_10328'),('tg_MahdiMedia5_1190','tg_MahdiMedia5_10388'),('tg_MahdiMedia5_825','tg_MahdiMedia5_43875'),
('tg_MahdiMedia5_13973','tg_MahdiMedia5_4232'),('tg_MahdiMedia5_1180','tg_MahdiMedia5_32797'),('tg_MahdiMedia5_13471','tg_MahdiMedia5_32489'),
('tg_MahdiMedia5_13369','tg_MAFATIH10313_1453'),('amal_240','dua_seshanbe'),('tg_MahdiMedia5_157','tg_MahdiMedia5_40307'),
('tg_MahdiMedia5_592','tg_MahdiMedia5_290'),('tg_MahdiMedia5_5867','tg_MahdiMedia5_352'),('tg_MahdiMedia5_629','tg_MahdiMedia5_353'),
('tg_MahdiMedia5_10178','tg_MahdiMedia5_452'),('tg_MahdiMedia5_1090','tg_MahdiMedia5_305'),('tg_MahdiMedia5_23670','tg_MahdiMedia5_4259'),
('tg_MahdiMedia5_136','tg_MahdiMedia5_1852'),('tg_MahdiMedia5_793','tg_MahdiMedia5_44244')]
dels={x for x,k in P}; assert not dels & {k for x,k in P}
for x,k in P:
    assert x in L and k in L,(x,k); assert x not in('dua_kumayl','ziyarat_ashura')
    f,it=L[x]
    json.dump({'file':f,'item':it},open(R+f'/docs/audit/deleted/{x}.json','w'),ensure_ascii=False,indent=2)
    del L[x]
    mset(x,status='deleted',owner='Hark s42',addnote=f's42c: duplicate of {k} — same text (Arabic ⊆ keeper; differs only in title/citation lines and translation wording); owner-approved 2026-12-06 «الف»; JSON in deleted/')
save(L); print(len(P),'deleted')
