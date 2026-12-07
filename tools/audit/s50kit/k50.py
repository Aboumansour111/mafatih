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
