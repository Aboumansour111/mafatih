import sys
sys.path.insert(0,'.'); from kit import *
L=load(); t,x=erf_text(798)
lines=[l.strip() for l in x.split('\n') if l.strip()]
assert lines[0].endswith('بگوید: «') and lines[1]=='لَاإِلٰهَ إِلّا اللّٰهُ' and lines[2].startswith('» خدای')
A=L['amal_002'][1]['sections']; assert A[24]['arabic']=='لَاإِلٰهَ إِلّا اللّٰهُ'
f,it=L['amal_009']; backup('amal_009',it,'s47')
it['sections']=[
 {'arabic':'','translation':lines[0][:-1].strip()},
 {'arabic':lines[1],'translation':A[24]['translation']},
 {'arabic':'','translation':lines[2][1:].strip()},
 {'arabic':'','translation':lines[3]+'«'+lines[4]+'»'+lines[5]},
]
it['source_url']='https://erfan.ir/mafatih798/'; it['erfan_id']='798'
save(L)
mset('amal_009',source_url='https://erfan.ir/mafatih798/',addnote='s47: was amal_002 (ERF 83) secs 25–64 copied unchanged (from the reward line of act 10 to the end of the chapter: acts 11–20 = other items) under this title, without the dhikr itself; rebuilt verbatim from its own page ERF 798 «ثواب لا اله الا الله در ماه رجب» (4 sections; the dhikr\'s Persian «معبودی جز خدا نیست» from ERF 83 since 798 has none); nothing lost — all removed text is in amal_002; backup docs/audit/replaced/amal_009.s47.json')
for s in it['sections']: print(s)
