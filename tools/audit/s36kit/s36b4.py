from kit import *
import copy
L=load();K=L['ziyarat_shuhada_karbala'][1]
new={207:'ziyarat_masajid_madina',208:'ziyarat_wada_rasul',209:'ziyarat_vazife_madina'}
made=[]
for n,i in new.items():
    assert i not in L
    ti,t=erf_text(n); S=erf_sections(t)
    it={'id':i,'title':ti,'category':'ziyarat','subcategory':'اهل‌بیت','source':'عرفان / ترجمه انصاریان (مفاتیح الجنان)','source_url':f'https://erfan.ir/mafatih{n}/','erfan_id':str(n),'note':'','sections':S,'status':'کامل — ترجمه انصاریان از عرفان'}
    L[i]=('ziyarat',it); made.append((i,ti,n))
# coverage check: every Arabic word of old sections 1-17 is in the new items
old=[w for s in K['sections'][1:18] for w in ns(s.get('arabic','')).split()]
newa=set(w for i,_,_ in made for s in L[i][1]['sections'] for w in ns(s['arabic']).split())
miss=[w for w in old if w not in newa]; print('missing ar words',miss[:30])
backup('ziyarat_shuhada_karbala',copy.deepcopy(K),'s36')
K['sections']=[K['sections'][0]]+[{'arabic':'','translation':f'ر.ک. «{ti}» (آیتم جداگانه در همین بخش).'} for i,ti,n in made]+[{'arabic':'','translation':'فضیلت و زیارت حضرت امیرالمؤمنین(علیه‌السلام): ر.ک. «'+L['ziyarat_fazilat_amir'][1]['title']+'» و «'+L['ziyarat_amir_mutlaqa'][1]['title']+'» (آیتم‌های جداگانه).'}]
save(L)
for i,ti,n in made:
    madd(['ziyarat',i,ti,'ziyarat','ERF',f'https://erfan.ir/mafatih{n}/','100','fixed','present','Hark s36',f's36: new item, verbatim ERF {n} (Arabic + Ansarian translation); content moved out of mislabelled ziyarat_shuhada_karbala (Q5)'])
mset('ziyarat_shuhada_karbala',owner='Hark s36',addnote='s36: ERF 207/208/209 content → new verbatim items ziyarat_masajid_madina / ziyarat_wada_rasul / ziyarat_vazife_madina; ERF 210+ part (sections 18–61) dropped — covered by ziyarat_fazilat_amir / ziyarat_amir_mutlaqa (orph.py: ≥0.86 per section; rest = garbled numbered translations / page markers); item now only «ر.ک.» lines; still REVIEW: no Karbala-martyrs text, real text inside ziyarat_wareth etc. (no standalone ERF page) — owner to decide delete vs standalone; backup replaced/ziyarat_shuhada_karbala.s36.json')
for i,ti,n in made: print(i,ti,len(L[i][1]['sections']))
