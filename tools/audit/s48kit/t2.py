from k48 import *
import re,sys
APPLY=len(sys.argv)>1 and sys.argv[1]=='apply'
L=load(); C=json.load(open(R+'/docs/audit/T2CAND_s47.json'))
SRC=re.compile(r'^\s*(📚|📖|📘|📙|📕|منبع\s*:|\(منبع|\[منبع)')
START=r'(?:سپس|آنگاه|پس از آن|و نیز|نویسنده گوید|مؤلف گوید|مؤلّف گوید)'
ORD=r'(?:اول|دوم|سوم|چهارم|پنجم|ششم|هفتم|هشتم|نهم|دهم|یازدهم|دوازدهم|سیزدهم|چهاردهم|پانزدهم)\s*:'
SPLIT=re.compile(r'(?<=[.!؟»])\s+(?=('+START+r'\s|'+ORD+'))')
moves={};amb=[]
for i,k,title,_,_ in C:
    if i in ('dua_kumayl','ziyarat_ashura') or i not in L: continue
    s=L[i][1]['sections'][k]; t=s['translation']; lines=t.split('\n')
    moved=[]
    while lines and (SRC.match(lines[-1]) or not lines[-1].strip()):
        moved.insert(0,lines.pop())
    if moved and lines and re.match(r'^\s*(الإمام|الامام|امام|السيد|سید)\s*(أ|ا)حمد\s*الحسن',lines[-1]) and len(lines[-1])<40: moved.insert(0,lines.pop())
    rest=[l for l in lines if l.strip()]
    if rest and any(SRC.match(l) for l in rest): amb.append((i,k,'source line in the middle',t[:120])); continue
    if len(rest)>=2 and re.match(r'\s*'+START,rest[-1]):
        moved.insert(0,lines.pop()); rest=rest[:-1]
    elif rest:
        m=None
        for m in SPLIT.finditer(rest[-1]): pass
        if m and m.start()>=15:
            head,tail=rest[-1][:m.start()].rstrip(),rest[-1][m.end():]
            lines[-1]=head; moved.insert(0,tail)
    moved=[l for l in moved if l.strip()]
    INS=re.compile(r'(:\s*$|بخوان|بخواند|بگو|بگوید|بجا آور|سجده کن|سجده کند|نماز|گوید:|'+ORD+')')
    if any(not SRC.match(l) and not INS.search(l) for l in moved): amb.append((i,k,'tail not clearly an instruction',t[:120])); continue
    remain='\n'.join(lines).strip()
    if not moved: amb.append((i,k,'no clear split',t[:120])); continue
    if not remain and not all(SRC.match(l) for l in moved): amb.append((i,k,'whole field is instruction (no real translation)',t[:120])); continue
    moves.setdefault(i,[]).append((k,remain,'\n'.join(moved)))
n=sum(len(v) for v in moves.values()); print('items',len(moves),'sections',n,'ambiguous',len(amb))
if not APPLY:
    import random; random.seed(1)
    for i in random.sample(sorted(moves),25):
        k,a,b=moves[i][0]; print('##',i,k,'| KEEP:',a[-90:].replace('\n',' / '),'| MOVE:',b[:110].replace('\n',' / '))
    json.dump(amb,open('/tmp/t2amb.json','w'),ensure_ascii=False,indent=1)
else:
    for i,v in moves.items():
        f,it=L[i]; backup(i,it,'s48t2')
        for k,a,b in sorted(v,reverse=True):
            it['sections'][k]['translation']=a
            it['sections'].insert(k+1,{'arabic':'','translation':b})
        ks=', '.join(str(k) for k,_,_ in sorted(v))
        mset(i,addnote=f's48 task 2 (owner Q2 = الف, 2026-12-07 11:31): source/instruction lines moved out of the translation field of section(s) {ks} into a new section with empty Arabic right after each (text unchanged, only moved); backup docs/audit/replaced/{i}.s48t2.json')
    save(L); json.dump(amb,open(R+'/docs/audit/T2SKIP_s48.json','w'),ensure_ascii=False,indent=1); print(len(L))
