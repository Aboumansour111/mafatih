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
