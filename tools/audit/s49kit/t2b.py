from k49 import *
import json,sys
APPLY=sys.argv[1:]==['apply']
L=load(); res=json.load(open('/tmp/t2a.json'))
def cut(raw,target):
    T=ns(target)
    for c in range(len(raw)+1):
        if ns(raw[:c])==T and (c==len(raw) or not raw[c].isalnum()):
            # extend over trailing punctuation that belongs to the translation
            while c<len(raw) and raw[c] in '.،؛!؟»)]' : c+=1
            return c
    return None
moves={};bad=[]
for i,k,j in res['other']:
    it=L[i][1]; s=it['sections'][k]; n=int(re.search(r'mafatih(\d+)',it['source_url']).group(1)); S=build(n)[1]
    P=S[j]; c=cut(s['translation'],P['translation'])
    if c is None or c>=len(s['translation'].rstrip()): bad.append((i,k,'no cut')); continue
    rem=s['translation'][c:].strip(); R2=ns(rem)
    nxt=' '.join(ns(x['translation']) for x in S[j+1:j+3] if not x['arabic'])
    if not R2 or R2 not in nxt: bad.append((i,k,'rem not next note',rem[:80])); continue
    moves.setdefault(i,[]).append((k,s['translation'][:c].rstrip(),rem))
print('items',len(moves),'secs',sum(map(len,moves.values())),'bad',len(bad))
for b in bad: print('  BAD',b)
for i,v in list(moves.items())[:40]:
    for k,a,b in v: print('##',i,k,'| KEEP …',a[-50:].replace('\n',' / '),'| MOVE:',b[:90].replace('\n',' / '))
if APPLY:
    for i,v in moves.items():
        f,it=L[i]; backup(i,it,'s49t2')
        for k,a,b in sorted(v,reverse=True):
            it['sections'][k]['translation']=a; it['sections'].insert(k+1,{'arabic':'','translation':b})
        ks=', '.join(str(k) for k,_,_ in sorted(v))
        mset(i,addnote=f's49 task 2 (owner QUESTIONS_s47 Q2 = الف): instruction text that followed the real translation in section(s) {ks} moved into a new empty-Arabic section right after (as on its ERF page, where it is the next paragraph); text unchanged, only moved; backup docs/audit/replaced/{i}.s49t2.json')
    save(L)
