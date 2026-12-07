import sys,json
sys.path.insert(0,'/workspace/work/mafatih-audit/tools/audit/s47kit')
from kit import *
def _kind(l):
    import kit
    return 'A' if (kit._isar(l) or l.startswith('، اللّٰهُمَّ')) else 'P'
def erf_sections2(t):
    """erf_sections with Quran-bracket lines ﴿ … ﴾ merged into the neighbouring line(s) of the same kind (Arabic verse → Arabic, Persian verse translation → Persian)."""
    ls=[l.strip() for l in t.split('\n') if l.strip() and not l.startswith('پخش صوت')]
    out=[];i=0
    while i<len(ls):
        if ls[i]=='﴿' and i+2<len(ls) and ls[i+2]=='﴾':
            k=_kind(ls[i+1]); u='﴿'+ls[i+1]+'﴾'; i+=3
            if out and _kind(out[-1])==k and out[-1] not in('﴿','﴾'): out[-1]=out[-1]+' '+u
            else: out.append(u)
            if i<len(ls) and ls[i] not in('﴿','﴾') and _kind(ls[i])==k:
                nx=ls[i]; out[-1]+=('' if nx.startswith(('،',',','.')) else ' ')+nx; i+=1
        else: out.append(ls[i]); i+=1
    return erf_sections('\n'.join(out))
def delete(L,i,why,tag='s48'):
    json.dump(L[i][1],open(R+f'/docs/audit/deleted/{i}.json','w'),ensure_ascii=False,indent=2)
    del L[i]; mset(i,status='deleted',addnote=f'{tag}: DELETED — '+why+'; backup docs/audit/deleted/'+i+'.json')
def note(t): return {'arabic':'','translation':t}
import kit as _kit
_orig_isar=_kit._isar
def _isar2(l):
    if _orig_isar(l): return True
    if l.startswith('«'): return False
    letters=len(re.findall('[\u0621-\u064A\u06CC\u06A9]',l)); h=len(re.findall('[\u064B-\u0652]',l))
    return letters>0 and h/letters>0.45
def erf_sections3(t):
    """erf_sections2 + standalone Arabic lines written with Persian ی/ک (high harakat density) counted as Arabic."""
    _kit._isar=_isar2
    try: return erf_sections2(t)
    finally: _kit._isar=_orig_isar
