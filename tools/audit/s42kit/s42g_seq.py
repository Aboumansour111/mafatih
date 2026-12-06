import sys,json,difflib,re
sys.path.insert(0,'.')
from common import *
o=json.load(open('/workspace/work/s42/s42g_match.json'))
items={it['id']:it for n in FILES for it in load_items(n)}
def src(u):
    m=re.search(r'erfan\.ir/mafatih(\d+)',u)
    if m: return open(CACHE+'/erfan/%s.txt'%m.group(1)).read()
    m=re.search(r't\.me/(\w+)/(\d+)',u)
    if m: return json.load(open(CACHE+'/telegram/%s.json'%m.group(1))).get(m.group(2),'')
    if 'yamani13' in u:
        import os
        for f in os.listdir(CACHE+'/yamani'):
            t=open(CACHE+'/yamani/'+f).read()
            if t.split('\n')[0].rstrip('/')==u.rstrip('/'): return t
    return ''
def J(t):
    o=[];k=0
    while k<len(t):
        if t[k]=='و' and k+1<len(t): o.append('و'+t[k+1]); k+=2
        else: o.append(t[k]); k+=1
    return o
res={}
for x in o:
    if len(x)<6: continue
    i=x[0]; it=items[i]; ar,fa=item_text(it); a=J(tokens(ar if x[-1]=='ar' else fa))
    us=[x[2]]+[u for u in x[6].split() if u!=x[2]]
    b=[]; 
    for u in us:
        if u: b+=J(tokens(src(u)))
    if not a or not b: res[i]=(0,0); continue
    sm=difflib.SequenceMatcher(None,a,b,autojunk=False)
    m=sum(bl.size for bl in sm.get_matching_blocks() if bl.size>=3)
    res[i]=(round(100*m/len(a)),len(a))

json.dump(res,open('/workspace/work/s42/s42g_seq.json','w'))
