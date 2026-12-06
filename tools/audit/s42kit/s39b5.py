from kit import *
import copy,json
L=load(); it=L['sah_ziyarat_kazim'][1]; backup('sah_ziyarat_kazim',copy.deepcopy(it),'s39')
s=it['sections'][6]; a=s['arabic']
for o,n in (('عَبَرةٍ','عَبْرةٍ'),('الدُموعُ','الدُّموعُ'),('للعَدوُّ','للعَدوِّ'),('تَعَزّياً','تَعَزِّياً')):
    assert a.count(o)==1,o; a=a.replace(o,n)
s['arabic']=a
assert 'عَبَرةٍ' not in json.dumps(it,ensure_ascii=False)
save(L)
mset('sah_ziyarat_kazim',status='fixed',owner='Hark s42',addnote='s39 Q3-9: decision B — poem harakat corrected (printed misvocalisation): عَبَرةٍ→عَبْرةٍ، الدُموعُ→الدُّموعُ، للعَدوُّ→للعَدوِّ، تَعَزّياً→تَعَزِّياً (masdar tafa\'\'ul, accusative) — owner-approved 2026-12-06 10:10 (Q3); backup replaced/sah_ziyarat_kazim.s42.json')
print(a)
