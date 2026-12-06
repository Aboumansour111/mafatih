import sys,os,re,json,csv,collections
sys.path.insert(0,'/workspace/work/mafatih-audit/tools/audit')
from common import *
C=CACHE
docs={}
for f in os.listdir(C+'/erfan'): docs['https://erfan.ir/mafatih%s/'%f[:-4]]=open(C+'/erfan/'+f).read()
for f in os.listdir(C+'/yamani'):
    u,_,b=open(C+'/yamani/'+f).read().partition('\n'); docs[u]=b
for ch in ['MAFATIH10313','MahdiMedia5']:
    for k,v in json.load(open(C+f'/telegram/{ch}.json')).items(): docs[f'https://t.me/{ch}/{k}']=v
sah=json.load(open(C+'/sahifa/pages.json'))
def sh(t,canon=False):
    tk=tokens(t)
    if canon: tk=[''.join(sorted(w)) for w in tk]
    return set(shingles(tk))
inv=collections.defaultdict(set); DS={}
for u,t in docs.items():
    s=sh(t); DS[u]=s
    for x in s: inv[x].add(u)
for i,t in enumerate(sah):
    u='docs/audit/sources/sahifa-mahdawiya-2026-03.pdf#page=%d'%(i+1); DS[u]=sh(t,True)
items={}
for name in FILES:
    for it in load_items(name): items[it['id']]=it
R=[x for x in csv.DictReader(open(REPO+'/docs/audit/manifest.csv',newline='')) if x['status']!='deleted' and not x['match_percent']]
out=[]
def norm(u):
    u=(u or '').strip()
    if u.startswith('t.me'): u='https://'+u
    u=re.sub(r'https://t\.me/s/','https://t.me/',u); u=re.sub(r'\?.*','',u)
    if 'erfan.ir/mafatih' in u: u=re.sub(r'(mafatih\d+).*',r'\1/',u)
    return u
for r in R:
    it=items.get(r['id'])
    if not it: out.append((r['id'],'MISSING')); continue
    cz=r['source_code']=='SAH'
    ar,fa=item_text(it); a=sh(ar,cz); basis='ar'
    if len(a)<8: a=sh(fa,cz); basis='fa'
    if not a: out.append((r['id'],r['source_code'],r['source_url'],0,0,'EMPTY','',0)); continue
    u=norm(r['source_url'] or it.get('source_url') or it.get('telegram_link'))
    s=DS.get(u,set())
    cont=len(a&s)/len(a) if s else 0; cov=len(a&s)/len(s) if s else 0
    # best other docs: greedy cover of app shingles
    cnt=collections.Counter(d for x in a for d in inv.get(x,()))
    if cz: cnt=collections.Counter({d:len(a&DS[d]) for d in DS if d.startswith('docs/')})
    best=cnt.most_common(4)
    rem=set(a); used=[]
    for d,_ in cnt.most_common(30):
        g=len(rem&DS[d])
        if g>=max(8,0.05*len(a)): used.append(d); rem-=DS[d]
    union=1-len(rem)/len(a)
    out.append((r['id'],r['source_code'],u,round(cont*100),round(cov*100),round(union*100),' '.join(used[:6]),len(a),basis))
json.dump(out,open('/workspace/work/s42/s42g_match.json','w'),ensure_ascii=False)
b=collections.Counter()
for o in out:
    if len(o)<6: b['missing']+=1; continue
    b['union>=95' if o[5]>=95 else 'union80-94' if o[5]>=80 else 'union50-79' if o[5]>=50 else 'union<50']+=1
print(b)
