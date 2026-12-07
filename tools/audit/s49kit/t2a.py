from k49 import *
import json,sys,collections
L=load(); d=json.load(open(R+'/docs/audit/T2SKIP_s48.json'))
def bg(t): w=ns(t).split(); return set(zip(w,w[1:]))
PG={}
def page(n):
    if n not in PG: PG[n]=build(n)[1]
    return PG[n]
res=collections.defaultdict(list)
for i,k0,why,t0 in d:
    if i in('dua_kumayl','ziyarat_ashura') or i not in L: continue
    f,it=L[i]; ks=[k for k,x in enumerate(it['sections']) if x['arabic'].strip() and x['translation'][:120]==t0]
    if len(ks)!=1: res['gone/changed'].append((i,k0)); continue
    k=ks[0]; s=it['sections'][k]; m=re.search(r'erfan\.ir/mafatih(\d+)',it.get('source_url') or '')
    if not m: res['not-erfan'].append((i,k)); continue
    S=page(int(m.group(1))); A=bg(s['arabic'])
    if len(A)<2: res['short-ar'].append((i,k)); continue
    sc=[(len(A&bg(p['arabic']))/len(A),j) for j,p in enumerate(S) if p['arabic']]
    if not sc: res['no-ar-on-page'].append((i,k)); continue
    r,j=max(sc)
    if r<0.8: res['ar-not-matched'].append((i,k,round(r,2))); continue
    p=S[j]; I=ns(s['translation']); PT=ns(p['translation'])
    if I and I in PT and len(PT)>len(I)+15: res['page-trans-contains-instr'].append((i,k,j))
    elif I==PT: res['page-same'].append((i,k,j))
    elif j+1<len(S) and not S[j+1]['arabic'] and I and I in ns(S[j+1]['translation']): res['instr-after-ok'].append((i,k,j))
    elif j>0 and not S[j-1]['arabic'] and I and I in ns(S[j-1]['translation']): res['instr-before-ok'].append((i,k,j))
    else: res['other'].append((i,k,j))
for kk,v in res.items(): print(kk,len(v),v[:6])
json.dump(res,open('/tmp/t2a.json','w'),ensure_ascii=False)
