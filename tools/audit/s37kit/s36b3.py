from kit import *
import copy,re
t=open('/tmp/erf5.txt').read()
t=t[:t.index('و بین نماز مغرب و عشاء، نماز')]
lines=[l.strip() for l in t.split('\n') if l.strip() and not l.startswith('پخش صوت')]
HARx=re.compile('[\u064B-\u0650\u0652]')
def isar(l):
    if l.startswith('«') and l.endswith('»'): return False
    return l in('﴾','﴿') or len(HARx.findall(l))>=3 and not re.search('[پچژگک]|ی',l.replace('ي',''))
# merge
blocks=[]
for l in lines:
    k='A' if isar(l) else 'P'
    if l.startswith('، اللّٰهُمَّ'): k='A'
    if blocks and blocks[-1][0]==k:
        prev=blocks[-1][1]; sep='\n' if (k=='P' and prev.endswith(('.',':')) and not l.startswith('«')) else ' '
        if l in('﴾',) or prev.endswith('﴿') or (prev.endswith('﴾') and l.startswith('،')): sep=''
        blocks[-1][1]=prev+sep+l
    else: blocks.append([k,l])
for b in blocks: print(b[0],b[1][:90].replace('\n',' / '))
secs=[];i=0
while i<len(blocks):
    k,x=blocks[i]
    if k=='A':
        tr=blocks[i+1][1] if i+1<len(blocks) else ''
        first,_,rest=tr.partition('\n')
        secs.append({'arabic':x,'translation':first})
        if rest: secs.append({'arabic':'','translation':rest})
        i+=2
    else: secs.append({'arabic':'','translation':x}); i+=1
L=load();T=L['taqibat_maghrib'][1];A=L['amal_232'][1]
assert ns(T['sections'][-1]['translation']).startswith('و بین نماز مغرب و عشا')
secs.append(T['sections'][-1])
print(len(secs))
for s in secs: print('AR:',s['arabic'][:60],'| FA:',s['translation'][:90].replace('\n',' / '))
import sys
if 'go' in sys.argv:
    backup('taqibat_maghrib',copy.deepcopy(T),'s36')
    T['sections']=secs; T['source_url']='https://erfan.ir/mafatih5/'
    json.dump(A,open(R+'/docs/audit/deleted/amal_232.json','w'),ensure_ascii=False,indent=2)
    del L['amal_232']; save(L)
    mset('taqibat_maghrib',status='fixed',source_url='https://erfan.ir/mafatih5/',owner='Hark s36',addnote='s36: rebuilt verbatim from ERF 5 (Arabic + Ansarian translation; old item had Persian words inside Arabic, missing translations and a non-ERF header line); Ghufayla part stays as «ر.ک.» line; exact-Arabic twin amal_232 deleted (garbled numbered translations, nothing unique); backup replaced/taqibat_maghrib.s36.json')
    mset('amal_232',status='deleted',owner='Hark s36',addnote='s36: exact Arabic duplicate of taqibat_maghrib (both ERF 5); translations garbled/misaligned, nothing unique → deleted, kept taqibat_maghrib (full ERF taqibat series in duas/روزانه); JSON at docs/audit/deleted/amal_232.json')
