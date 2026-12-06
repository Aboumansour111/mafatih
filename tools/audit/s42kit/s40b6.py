from kit import *
import json,copy
L=load();X='tg_MahdiMedia5_20055';K='tg_MahdiMedia5_38146'
f,it=L[X];Kt=L[K][1]
json.dump({'file':f,'item':it},open(R+f'/docs/audit/deleted/{X}.json','w'),ensure_ascii=False,indent=2)
backup(K,copy.deepcopy(Kt),'s40')
assert it['sections'][0]['arabic']=='حافظوا على صلاة الليل' and it['sections'][1]['arabic'].startswith('الإمام أحمد الحسن')
assert [ns(s['arabic']) for s in it['sections'][2:]]==[ns(s['arabic']) for s in Kt['sections'][1:]]
Kt['sections']=copy.deepcopy(it['sections'][:2])+Kt['sections']
del L[X];save(L)
R_='Telegram repost-merge rule (owner 2026-12-06 07:28)'
mset(X,status='deleted',owner='Hark s42',addnote=f's40: {R_} — posts 20055 (2024-10-30) and 38146 (2026-04-01) have the same text; extras (post 1724 opening «حافظوا على صلاة الليل» / «الإمام أحمد الحسن عليه السلام» + translations) copied verbatim into newer {K}; hadith Arabic identical, translation wording only → keeper\'s kept. JSON in deleted/')
mset(K,status='fixed',owner='Hark s42',addnote=f's40: {R_} — merged extras of {X} (2 opening sections) verbatim; backup replaced/{K}.s42.json')
print('ok')
