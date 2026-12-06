from kit import *
import json
X='namaz_kazem';T='زیارت مخصوص امام موسی کاظم و امام جواد (ع)'
d=json.load(open(D+'duas.json'));z=json.load(open(D+'ziyarat.json'))
k=[j for j,o in enumerate(d) if o['id']==X][0];it=d.pop(k)
backup(X,dict(it),'s40')
it['title']=T;it['category']='ziyarat';it['subcategory']='ائمه'
p=[j for j,o in enumerate(z) if o['id']=='ziyarat_kazemain'][0]
z.insert(p+1,it)
for f,arr in (('duas',d),('ziyarat',z)):
    s=json.dumps(arr,ensure_ascii=False,indent=2)+"\n"
    open(D+f+'.json','w').write(s);open(R+'/lib/data/'+f+'.json','w').write(s)
mset(X,file='ziyarat',title=T,category='ziyarat',owner='Hark s41',addnote='s40: renamed «نماز امام کاظم (ع)» → «'+T+'» and moved duas.json → ziyarat.json (category ziyarat / subcategory ائمه, after ziyarat_kazemain); id unchanged; no id refs in dart/kt; loaders (Ziyarat.fromJson, Data.kt parseZiyarat) read the same keys — owner-approved 2026-12-06 10:32 (Q3 الف); backup replaced/namaz_kazem.s41.json')
print('ok')
