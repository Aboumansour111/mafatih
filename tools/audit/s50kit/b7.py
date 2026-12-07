from k50 import *
L=load(); old=[dict(s) for s in L['ziyarat_amir_mutlaqa'][1]['sections']]
refs=old[75:78]; assert all(r['translation'].count('ر.ک.')==1 and not r['arabic'] for r in refs)
S,info,keep=rebuild_chapter(L,'ziyarat_amir_mutlaqa',[213,214,219,220,221,222,223,224,225],'older print of the Amir al-Mu\'minin general-ziyarat chapter (per-section bigram match ≈0.81, bracketed variant readings, book headings «مقصد اول/زیارت اول», machine-translation flag); its three «ر.ک.» lines for ERF 216, 217, 218 (separate items ziyarat_dua_baad_amir, ziyarat_sar_hussein_najaf, ziyarat_aminullah) kept in place after ERF 214; ERF 215 (Azariyya excerpt) not added separately because ERF 214 already holds it')
it=L['ziyarat_amir_mutlaqa'][1]; k=1+len(build(214)[1])
assert it['sections'][k]['translation'].startswith('زیارت سوم'), it['sections'][k]['translation'][:40]
it['sections']=it['sections'][:k]+refs+it['sections'][k:]
save(L); print(len(it['sections']),keep)
