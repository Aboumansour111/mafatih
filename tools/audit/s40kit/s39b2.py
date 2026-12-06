from kit import *
import json,copy,re
from q2align import SUR,BISM,clean,align,FAZ
L=load(); it=L['dua_jome_mafatih'][1]; S=it['sections']
res={}
for k,(txt,a,b) in SUR.items():
    t=clean(txt); assert t.startswith(BISM); rest=t[len(BISM):].strip()
    if k=='naba':
        segs=align(rest,[S[x]['translation'] for x in range(a,b+1)]); segs[0]=BISM+' / '+segs[0]
        for x,s in zip(range(a,b+1),segs): res[x]=s
    else:
        res[a]=BISM
        segs=align(rest,[S[x]['translation'] for x in range(a+1,b+1)])
        for x,s in zip(range(a+1,b+1),segs): res[x]=s
def regroup(idx,starts):
    whole=' '.join(res[x] for x in idx); pos=[0]+[whole.index(m) for m in starts]+[len(whole)]
    assert pos==sorted(pos),(idx,starts)
    for x,i,j in zip(idx,pos,pos[1:]): res[x]=whole[i:j].strip()
regroup([21,22],['آیا این کسیت'])
regroup([44,45],['و روز را'])
regroup([62,63],['و [ما]'])
regroup([65,66,67,68],['باغ هایی [سرسبز','و دخترانی','و جام هایی'])
regroup([87,88],['و کسی که از همه'])
regroup([95,96],['[در] کتاب'])
for x in sorted(res): print(x,'=>',res[x][:110])
# sanity: concatenation equals source
for k,(txt,a,b) in SUR.items():
    j=' '.join(res[x] for x in range(a,b+1)).replace(' / ',' ')
    assert re.sub(r'\s+','',j)==re.sub(r'\s+','',clean(txt)),k
backup('dua_jome_mafatih',copy.deepcopy(it),'s39')
for x,s in res.items(): S[x]['translation']=s
it.pop('ترجمه_ماشینی',None)
save(L)
mset('dua_jome_mafatih',status='fixed',owner='Hark s40',addnote='s39 Q2: verse translations of Mulk/Naba/A\'la replaced word-for-word with the cited book pages erfan.ir/book/book/131/18–23 (ترجمه مفاتيح الجنان، انصاریان، ص 18–23; prose split per verse, concatenation = source text; only ي/ك→ی/ک, original typos kept); fazilat sections unchanged (same text); ترجمه_ماشینی flag removed — owner-approved 2026-12-06 10:10 (Q2); backup replaced/dua_jome_mafatih.s40.json')
print('ok')
