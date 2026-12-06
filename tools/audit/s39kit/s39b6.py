from kit import *
import copy,sys
L=load(); it=L['namaz_kazem'][1]
secs=[]
for n in (282,283,284):
    t,x=erf_text(n); secs.append({'arabic':'','translation':t}); secs+=erf_sections(x)
for s_ in secs:
    if s_['translation'].startswith('[برای مشاهده متن دعا کلیک کنید]'): pass
for k_ in range(len(secs)):
    if secs[k_]['translation']=='[برای مشاهده متن دعا کلیک کنید]':
        nxt=secs[k_+1]['translation']; a,b=nxt.split('\n',1); secs[k_]['translation']=a; secs[k_+1]['translation']=b
for k,s in enumerate(secs): print(k,'A:',s['arabic'][:50],'| P:',s['translation'][:70].replace('\n',' / '))
if '--apply' in sys.argv:
    backup('namaz_kazem',copy.deepcopy(it),'s39')
    it['sections']=secs; it['source']='عرفان / ترجمه انصاریان (مفاتیح الجنان)'; it['source_url']='https://erfan.ir/mafatih282/'; it['erfan_id']='282'
    it['note']='عین مفاتیح (ERF 282–284): زیارت مخصوص امام موسی کاظم، صلوات بر امام کاظم، زیارت مخصوص امام جواد.'
    it.pop('ترجمه_ماشینی',None)
    save(L)
    mset('namaz_kazem',status='fixed',translation='present',owner='Hark s39',addnote='s39 Q3-2: decision B — rebuilt verbatim from ERF 282 (زیارت مخصوص امام موسی کاظم) + 283 (صلوات بر امام کاظم) + 284 (زیارت مخصوص امام جواد), Arabic + Ansarian translation, page titles as headings; scraped tooltip junk and old-edition translation removed; old intro secs 1–4 are in ziyarat_kazemain (orph 0.78–1.0); title kept (id/title unchanged) — owner-approved 2026-12-06 10:10 (Q3); backup replaced/namaz_kazem.s39.json')
    print('applied')
