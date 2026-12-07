import sys; sys.path.insert(0,'/workspace/work/mafatih-audit/tools/audit/s49kit')
from k49 import *
import csv,re
def ph(it): return (it.get('note') or '').startswith('جای‌نگهدار') or 'تکمیل جزئی' in (it.get('status') or '')
def murl(i):
    rows=list(csv.reader(open(M,newline='')));h=rows[0]
    for r in rows[1:]:
        if r[1]==i and r[h.index('status')]!='deleted': return r[h.index('source_url')]
def bg(s): w=ns(s).split(); return set(zip(w,w[1:]))
def itbg(it): return bg(' '.join((s.get('arabic') or '')+' '+(s.get('translation') or '') for s in it['sections']))
def cov(it,n):
    t,x=erf_text(n); W=bg(x); A=itbg(it); return len(A&W)/max(1,len(A)),len(A&W)/max(1,len(W)),t
def arnofa(it): return sum(1 for s in it['sections'] if (s.get('arabic') or '').strip() and not (s.get('translation') or '').strip())
LINK=re.compile(r'^\[?برای مشاهده.*کلیک کنید\]?$')
def fix_links(S):
    """in-page link label as the translation of an Arabic first line, followed by a note whose first line is that line's translation → move that line up, drop the label (UI text)."""
    out=[dict(s) for s in S]; n=0
    for k in range(len(out)-1):
        s,nx=out[k],out[k+1]
        if s['arabic'] and LINK.match(s['translation'].strip()) and not nx['arabic']:
            p=nx['translation'].split('\n',1); s['translation']=p[0]; nx['translation']=p[1] if len(p)>1 else ''; n+=1
    return [s for s in out if s['arabic'] or s['translation'].strip()],n
def chapter(pages,titles=True):
    out=[];info=[]
    for j,n in enumerate(pages):
        t,S=build(n); S,nl=fix_links(S); info.append((n,t,len(S),nl))
        if titles and j>0:
            if S and not S[0]['arabic']: S[0]=note(t+'\n'+S[0]['translation'])
            else: S=[note(t)]+S
        out+=S
    return out,info
def rebuild_chapter(L,i,pages,why,tag='s50',titles=True):
    S,info=chapter(pages,titles); f,it=L[i]; backup(i,it,tag); old=it['sections']; A=itbg(it)
    it['sections']=S; n0=pages[0] if len(pages)==1 else pages[1] if titles and len(build(pages[0])[1])==1 else pages[0]
    it['source_url']=f'https://erfan.ir/mafatih{n0}/'; it['erfan_id']=str(n0)
    it.pop('note',None); it['status']='کامل — ترجمه انصاریان از عرفان'; it.pop('ترجمه_ماشینی',None)
    B=itbg(it); keep=len(A&B)/max(1,len(A))
    pl=' + '.join(f'{n} «{t}»' for n,t,_,_ in info); nl=sum(x[3] for x in info)
    mset(i,source_url=it['source_url'],translation='present',addnote=f'{tag}: {OWN48}: {why} → rebuilt verbatim as the chapter of ERF pages {pl} in book order ({len(old)} → {len(S)} sections; each later page\'s title as heading line; {nl} in-page «کلیک کنید» link label(s) dropped with the line moved under its Arabic; {keep:.2f} of the old bigrams still present — the rest were old-print wording/headings); backup docs/audit/replaced/{i}.{tag}.json')
    return S,info,keep
