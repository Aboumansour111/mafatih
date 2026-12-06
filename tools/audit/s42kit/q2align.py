from kit import *
import re,json,sys
def page(n): return open(f'/tmp/b131_{n}.txt').read()
def body(n):
    t=page(n); t=t.split('\n',1)[1]  # drop page header
    return t
allt='\n'.join(f'@@P{n}\n'+body(n) for n in range(18,24))
def cut(a,b):
    i=allt.index(a)+len(a); j=allt.index(b,i); return allt[i:j]
def clean(s):
    s=re.sub(r'@@P\d+\n','',s)
    s=' '.join(l.strip() for l in s.split('\n') if l.strip())
    s=s.replace('ي','ی').replace('ك','ک')
    return re.sub(r'\s+',' ',s).strip()
SUR={'mulk':(cut('سورة الملك','فضيلت سوره نبأ'),2,32),
     'naba':(cut('سورة النّباء','فضيلت سوره اعلی'),35,74),
     'ala':(cut('سورة الأعلی','فضيلت سوره شمس'),77,96)}
FAZ={1:cut('فضيلت سوره ملك\n','سورة الملك'),34:cut('فضيلت سوره نبأ\n','سورة النّباء'),76:cut('فضيلت سوره اعلی\n','سورة الأعلی')}
BISM='به نام خدا که رحمتش بسیار و مهربانی اش همیشگی است'
def wset(s): return set(ns(s).split())
def align(text,targets):
    toks=text.split(' ')
    T=len(toks);N=len(targets)
    tw=[wset(x) for x in targets]
    def sc(i,j,v):
        seg=set(ns(' '.join(toks[i:j])).split())
        if not seg: return -9
        inter=len(seg&tw[v]); p=inter/len(seg); r=inter/max(1,len(tw[v]))
        f=2*p*r/(p+r) if inter else 0
        end=toks[j-1]
        bon=0.25 if re.search(r'[.،؛؟!:\]]$|\?$',end) or j==T else (-0.3)
        return f+bon
    NEG=-1e9
    best=[[NEG]*(T+1) for _ in range(N+1)];bk=[[0]*(T+1) for _ in range(N+1)]
    best[0][0]=0
    for v in range(N):
        for i in range(T):
            if best[v][i]==NEG: continue
            for j in range(i+1,min(T,i+90)+1):
                s=best[v][i]+sc(i,j,v)
                if s>best[v+1][j]: best[v+1][j]=s;bk[v+1][j]=i
    out=[];j=T
    for v in range(N,0,-1):
        i=bk[v][j]; out.append(' '.join(toks[i:j])); j=i
    return out[::-1]
if __name__=='__main__':
    it=load()['dua_jome_mafatih'][1];S=it['sections']
    res={}
    for k,(txt,a,b) in SUR.items():
        t=clean(txt); assert t.startswith(BISM),t[:80]
        targets=[S[x]['translation'] for x in range(a,b+1)]
        segs=align(t,targets)
        for x,sg in zip(range(a,b+1),segs): res[x]=sg
    for x in sorted(res): print(x,'|',S[x]['translation'][:70],'\n   =>',res[x][:160])
    json.dump({'res':res,'faz':{k:clean(v) for k,v in FAZ.items()}},open('/tmp/q2res.json','w'),ensure_ascii=False)
