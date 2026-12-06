import sys,json,os,difflib,collections
sys.path.insert(0,'.')
from common import *
ns={}; exec(open('/workspace/work/s42/s42g_seq.py').read().split('res={}')[0],ns)
J=ns['J']; items=ns['items']; o={x[0]:x for x in ns['o']}
C=CACHE; D={}
for f in os.listdir(C+'/erfan'): D['https://erfan.ir/mafatih%s/'%f[:-4]]=open(C+'/erfan/'+f).read()
for f in os.listdir(C+'/yamani'): t=open(C+'/yamani/'+f).read(); D[t.split('\n')[0]]=t
for ch in ['MAFATIH10313','MahdiMedia5']:
    for k,v in json.load(open(C+f'/telegram/{ch}.json')).items(): D[f'https://t.me/{ch}/{k}']=v
T={k:J(tokens(v)) for k,v in D.items()}
inv=collections.defaultdict(set)
for k,t in T.items():
    for g in zip(t,t[1:],t[2:],t[3:],t[4:]): inv[g].add(k)
seq=json.load(open('/workspace/work/s42/s42g_seq.json'))
out={}
for i,(p,L) in seq.items():
    if p>=95 or i not in items: continue
    x=o[i]; ar,fa=item_text(items[i]); a=J(tokens(ar if x[-1]=='ar' else fa))
    if len(a)<5: out[i]=(p,L,[]); continue
    us=[u for u in dict.fromkeys([x[2]]+x[6].split()) if u in T]
    cov=[0]*len(a)
    def mark(u):
        sm=difflib.SequenceMatcher(None,a,T[u],autojunk=False)
        for bl in sm.get_matching_blocks():
            if bl.size>=3:
                for k in range(bl.a,bl.a+bl.size): cov[k]=1
    for u in us: mark(u)
    for it in range(6):
        cnt=collections.Counter()
        for k in range(len(a)-4):
            if not all(cov[k:k+5]):
                for d in inv.get(tuple(a[k:k+5]),()): 
                    if d not in us: cnt[d]+=1
        if not cnt: break
        d,c=cnt.most_common(1)[0]
        if c<2: break
        us.append(d); mark(d)
    out[i]=(round(100*sum(cov)/len(a)),len(a),us)
    print(i,p,'->',out[i][0],L,us)
json.dump(out,open('/workspace/work/s42/s42g_aug.json','w'),ensure_ascii=False)
