from kit import *
import copy,sys
ti,t=erf_text(259)
a=t.index('سپس از دری که پایین پای علی بن الحسین'); b=t.index('آنگاه به سوی بالای سر امام حسین')
S=erf_sections(t[a:b])
L=load();K=L['ziyarat_shuhada_karbala'][1]
for s in S: print('AR:',s['arabic'][:60],'| FA:',s['translation'][:90])
if 'go' in sys.argv:
    backup('ziyarat_shuhada_karbala',copy.deepcopy(K),'s36b')
    K['sections']=S; K['source_url']='https://erfan.ir/mafatih259/'; K['erfan_id']='259'; K['note']='از «زیارت وارث» (مفاتیح، عرفان ۲۵۹): بند زیارت شهدا.'; K['status']='کامل — ترجمه انصاریان از عرفان'
    save(L)
