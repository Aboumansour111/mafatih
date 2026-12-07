import sys,difflib
sys.path.insert(0,'.'); from kit import *
L=load(); n=int(sys.argv[1]); t,x=erf_text(n); src=ns(x).split(); print(n,t,len(src))
S=set(zip(src,src[1:]))
for i in sys.argv[2:]:
    it=L[i][1]; a=ns(' '.join((s.get('arabic') or '')+' '+(s.get('translation') or '') for s in it['sections'])).split()
    A=set(zip(a,a[1:]))
    print(f'{i} [{it["title"]}] words={len(a)} item_in_page={len(A&S)/max(1,len(A)):.2f} page_in_item={len(A&S)/len(S):.2f}')
