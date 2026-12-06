from kit import *
import sys,re
L=load()
def nz(s): return ns(s).replace(' ','')
def ar(it): return nz(' '.join(s.get('arabic') or '' for s in it['sections']))
def fa_all(it): return nz(' '.join(s.get('translation') or '' for s in it['sections']))
def fa_sents(it):
    out=[]
    for s in it['sections']:
        for p in re.split(r'[.؛:\n!؟?«»()]+',s.get('translation') or ''):
            if len(nz(p))>=12: out.append(p.strip())
    return out
def ar_sents(it):
    out=[]
    for s in it['sections']:
        for p in re.split(r'[\n.:]+',s.get('arabic') or ''):
            if len(nz(p))>=12: out.append(p.strip())
    return out
def lacks(X,K):
    x,k=L[X][1],L[K][1]
    ka,kf=ar(k),fa_all(k)
    la=[p for p in ar_sents(x) if nz(p) not in ka]
    lf=[p for p in fa_sents(x) if nz(p) not in kf]
    return la,lf
def info(i):
    f,it=L[i]; return f"{i} [{f}/{it.get('subcategory')}] «{it['title']}» src={it.get('source_url') or it.get('telegram_link')} secs={len(it['sections'])} note={(it.get('note') or '')[:120]!r} flags={[k for k in it if k not in('id','title','category','subcategory','sections','source','source_url','telegram_link','status','note','type','erfan_id','content_type')]}"
if __name__=='__main__':
    for line in open(sys.argv[1]):
        if not line.strip() or line.startswith('#'): continue
        g=line.split()
        print('='*10,' '.join(g))
        for i in g: print('  ',info(i))
        A={i:ar(L[i][1]) for i in g}
        for i in g:
            for j in g:
                if i<j: print(f'   AR {i}=={j}:',A[i]==A[j], 'i⊆j' if A[i] in A[j] else '', 'j⊆i' if A[j] in A[i] else '')
        for i in g:
            for j in g:
                if i!=j:
                    la,lf=lacks(i,j)
                    if la or lf: print(f'   {i} has, {j} lacks: AR{len(la)} FA{len(lf)}', [p[:70] for p in la[:3]], [p[:70] for p in lf[:4]])
