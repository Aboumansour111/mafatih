import sys; sys.path.insert(0,'/workspace/work/mafatih-audit/tools/audit/s48kit')
from k48 import *
import re as _re
def fix_pairs(S):
    """Parser clean-up (text unchanged): (a) a translation that is only punctuation (stray «.» after ﴾) goes back onto its Arabic and the following empty-Arabic section becomes the translation;
    (b) a translation that is a parenthesised instruction «(…)» followed by an empty-Arabic section: the two are swapped (instruction becomes its own note right after)."""
    out=[dict(s) for s in S]; k=0
    while k<len(out)-1:
        s,n=out[k],out[k+1]
        if s['arabic'] and _re.fullmatch(r'[\s\.\،,:؛]+',s['translation'] or '') and not n['arabic']:
            s['arabic']=s['arabic']+s['translation'].strip(); s['translation']=n['translation']; del out[k+1]; continue
        if s['arabic'] and _re.fullmatch(r'\(.*\)',(s['translation'] or '').strip(),_re.S) and not n['arabic']:
            s['translation'],n['translation']=n['translation'],s['translation']; k+=2; continue
        k+=1
    return out
OWN48='owner answer to QUESTIONS_s48 Q4 = الف (2026-12-07 11:44)'
def build(n):
    t,x=erf_text(n); S=fix_pairs(erf_sections3(x)); return t,S
def check(S):
    w=[]
    for k,s in enumerate(S):
        if s['arabic'] and not s['translation'].strip(): w.append((k,'AR-no-FA'))
        if _re.fullmatch(r'[\s\.\،,:؛\(\)]*',s['translation'] or '') and s['translation']: w.append((k,'punct-FA'))
        if 'اینجا' in s['translation'] or 'کلیک' in s['translation']: w.append((k,'link:'+s['translation'][:60]))
    return w
def rebuild(L,i,n,why='older print of its own ERF page',tag='s49'):
    t,S=build(n); f,it=L[i]; backup(i,it,tag)
    old=len(it['sections']); it['sections']=S; it['source_url']=f'https://erfan.ir/mafatih{n}/'; it['erfan_id']=str(n)
    it.pop('note',None); it['status']='کامل — ترجمه انصاریان از عرفان'; it.pop('ترجمه_ماشینی',None)
    mset(i,source_url=f'https://erfan.ir/mafatih{n}/',translation='present',addnote=f'{tag}: {OWN48}: {why} → rebuilt verbatim from the whole ERF {n} «{t}» ({old} → {len(S)} sections; book headings / spacing variants of the old copy dropped; any earlier hand edits superseded by the source text); backup docs/audit/replaced/{i}.{tag}.json')
    return t,S
