from k49 import *
import json,sys,collections
APPLY=sys.argv[1:]==['apply']
L=load()
def bg(t): w=ns(t).split(); return set(zip(w,w[1:]))
PG={}
def page(n):
    if n not in PG:
        try: PG[n]=build(n)[1]
        except Exception: PG[n]=[]
    return PG[n]
cnt=collections.Counter(); fixes={}; lst=[]
for i,(f,it) in L.items():
    if i in('dua_kumayl','ziyarat_ashura'): continue
    m=re.search(r'erfan\.ir/mafatih(\d+)',it.get('source_url') or '')
    if not m: continue
    S=page(int(m.group(1)))
    for k,s in enumerate(it['sections']):
        A=bg(s['arabic']); T=bg(s['translation'])
        if len(A)<3: continue
        sc=[(len(A&bg(p['arabic']))/len(A),j) for j,p in enumerate(S) if p['arabic']]
        if not sc: continue
        r,j=max(sc)
        if r<0.85: continue
        PT=S[j]['translation']; PTb=bg(PT)
        if len(PTb)<3: continue
        ov=len(T&PTb)/max(1,len(PTb))
        if ov>=0.5: continue
        I=ns(s['translation'])
        side=None
        if not I: side='empty'
        elif j+1<len(S) and not S[j+1]['arabic'] and I in ns(S[j+1]['translation']): side='after'
        elif j>0 and not S[j-1]['arabic'] and I in ns(S[j-1]['translation']): side='before'
        cnt[side]+=1; lst.append((i,k,side,s['translation'][:70],PT[:70]))
        if side: fixes.setdefault(i,[]).append((k,side,PT))
print(cnt)
for x in lst[:60]: print(x)
json.dump(lst,open('/tmp/t2c.json','w'),ensure_ascii=False)
