import sys,json
sys.path.insert(0,'/workspace/work/mafatih-audit/tools/audit/s47kit')
from kit import *
def erf_sections2(t):
    """erf_sections with Quran-bracket lines ﴿ … ﴾ merged into the surrounding line (Arabic and Persian)."""
    ls=[l.strip() for l in t.split('\n') if l.strip() and not l.startswith('پخش صوت')]
    out=[];i=0
    while i<len(ls):
        if ls[i]=='﴿' and i+2<len(ls) and ls[i+2]=='﴾' and out:
            m=out[-1]+' ﴿'+ls[i+1]+'﴾'
            if i+3<len(ls) and ls[i+3] not in('﴿','﴾'):
                nx=ls[i+3]; m+=('' if nx.startswith(('،',',','.')) else ' ')+nx; i+=4
            else: i+=3
            out[-1]=m
        else: out.append(ls[i]); i+=1
    return erf_sections('\n'.join(out))
def delete(L,i,why,tag='s48'):
    json.dump(L[i][1],open(R+f'/docs/audit/deleted/{i}.json','w'),ensure_ascii=False,indent=2)
    del L[i]; mset(i,status='deleted',addnote=f'{tag}: DELETED — '+why+'; backup docs/audit/deleted/'+i+'.json')
def note(t): return {'arabic':'','translation':t}
