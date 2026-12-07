import sys
sys.path.insert(0,'.'); from kit import *
L=load(); t,x=erf_text(35); secs=erf_sections(x)
assert len(secs)==3 and secs[0]['arabic']=='' and secs[1]['arabic'] and secs[2]['arabic']
f,it=L['ziyarat_hussein_doshanbe']; backup('ziyarat_hussein_doshanbe',it,'s47')
it['sections']=secs; it['source_url']='https://erfan.ir/mafatih35/'; it['erfan_id']='35'
it.pop('ترجمه_ماشینی',None); it['status']='کامل — ترجمه انصاریان از عرفان'
save(L)
mset('ziyarat_hussein_doshanbe',translation='present',addnote='s47: rebuilt verbatim from ERF 35 «زیارت روز دوشنبه امام حسین(ع)» (3 sections: the page\'s intro line «روز دوشنبه روز امام حسن (ع) و امام حسین (ع) است [در زیارت حضرت امام حسین (ع) می‌گویی]:» + the two Arabic/Persian pairs); the old copy had old-print Arabic spelling (ی/ک inside Arabic, «اللّه») and its own heading line, whole-text bigram match was 81%; Persian already = Ansarian (flag ترجمه_ماشینی removed); backup docs/audit/replaced/ziyarat_hussein_doshanbe.s47.json')
print('ok')
