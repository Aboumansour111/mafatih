import json,re,unicodedata,glob,os
R='/workspace/work/mafatih-audit'
D=R+'/native/app/src/main/assets/data/'
FILES=['amals','duas','ziyarat']
def load():
    out={}
    for f in FILES:
        for it in json.load(open(D+f+'.json')): out[it['id']]=(f,it)
    return out
HAR=re.compile('[\u064B-\u065F\u0670\u06D6-\u06ED\u0640\u200c\u200d\u200e\u200f\u00a0]')
def ns(s):
    s=HAR.sub('',s or '')
    s=s.replace('ي','ی').replace('ك','ک').replace('ة','ه').replace('أ','ا').replace('إ','ا').replace('آ','ا').replace('ٱ','ا').replace('ى','ی').replace('ؤ','و').replace('ئ','ی').replace('ء','')
    return re.sub(r'[^\w]+',' ',s).strip()
def grams(s,n=6):
    w=ns(s).split(); return set(tuple(w[i:i+n]) for i in range(max(0,len(w)-n+1)))
def show(i,w=200):
    f,it=load()[i]; print(i,f,it['title'],'|',it.get('source'),'|',it.get('telegram_link',''),'| note:',(it.get('note') or '')[:200])
    for k,s in enumerate(it['sections']):
        print(f'[{k}] AR:',(s.get('arabic') or '')[:w].replace('\n',' / ')); print(f'    FA:',(s.get('translation') or '')[:w].replace('\n',' / '))
import difflib
def arw(it,secs=None):
    ss=it['sections'] if secs is None else [it['sections'][k] for k in secs]
    return ' '.join(ns(s.get('arabic') or '') for s in ss).split()
def wdiff(a,b,ctx=2,mx=40):
    sm=difflib.SequenceMatcher(None,a,b,autojunk=False);n=0
    for op,i1,i2,j1,j2 in sm.get_opcodes():
        if op!='equal':
            n+=1
            if n<=mx: print(op,'|',' '.join(a[max(0,i1-ctx):i1]),'[',' '.join(a[i1:i2]),'=>',' '.join(b[j1:j2]),']',' '.join(a[i2:i2+ctx]))
    print('ndiff',n,'ratio',round(sm.ratio(),3),len(a),len(b))
def tgtext(ch,n): return json.load(open(f'/tmp/tg_{ch}_{n}.json'))['text']
import csv,io,shutil,subprocess
M=R+'/docs/audit/manifest.csv'
def save(L):
    by={f:[] for f in FILES}
    order={f:[it['id'] for it in json.load(open(D+f+'.json'))] for f in FILES}
    for f in FILES:
        arr=[L[i][1] for i in order[f] if i in L and L[i][0]==f]
        arr+= [it for i,(ff,it) in L.items() if ff==f and i not in order[f]]
        s=json.dumps(arr,ensure_ascii=False,indent=2)+"\n"
        open(D+f+'.json','w').write(s); open(R+'/lib/data/'+f+'.json','w').write(s)
def mset(i,**kw):
    with open(M,newline='') as fh: rows=list(csv.reader(fh))
    h=rows[0];hit=0
    for r in rows[1:]:
        if r[1]==i:
            hit=1
            for k,v in kw.items():
                if k=='addnote': r[h.index('notes')]=(r[h.index('notes')]+'; ' if r[h.index('notes')] else '')+v
                else: r[h.index(k)]=v
    assert hit,i
    with open(M,'w',newline='') as fh: csv.writer(fh,lineterminator='\r\n').writerows(rows)
def madd(row):
    with open(M,'a',newline='') as fh: csv.writer(fh,lineterminator='\r\n').writerow(row)
def backup(i,it,tag='s35'):
    p=R+f'/docs/audit/replaced/{i}.{tag}.json'
    json.dump(it,open(p,'w'),ensure_ascii=False,indent=2)

# s36: ERF page text -> sections (Arabic/Persian pairing)
def erf_text(n):
    import subprocess
    from bs4 import BeautifulSoup
    p=f'/tmp/erf{n}.html'
    if not os.path.exists(p): subprocess.run(['curl','-sL','-A','Mozilla/5.0',f'https://erfan.ir/mafatih{n}/','-o',p])
    s=BeautifulSoup(open(p).read(),'lxml')
    title=(s.find('h1') or s.title).get_text(strip=True)
    return title,"\n".join(x.get_text("\n",strip=True) for x in s.select("section.js_MafatidText"))
_HX=re.compile('[\u064B-\u0650\u0652]')
def _isar(l):
    if l.startswith('«') and l.endswith('»'): return False
    if l in('﴾','﴿'): return True
    return len(_HX.findall(l))>=3 and not re.search('[پچژگک]|ی',l)
def erf_sections(t):
    lines=[l.strip() for l in t.split('\n') if l.strip() and not l.startswith('پخش صوت')]
    blocks=[]
    for l in lines:
        k='A' if (_isar(l) or l.startswith('، اللّٰهُمَّ')) else 'P'
        if blocks and blocks[-1][0]==k: blocks[-1][1].append(l)
        else: blocks.append([k,[l]])
    def join(ls,k):
        out=ls[0]
        for l in ls[1:]:
            if k=='A': sep='' if (l=='﴾' or out.endswith('﴿') or (out.endswith('﴾') and l.startswith('،'))) else ' '
            else: sep='\n' if (out.endswith(('.',':','؛','!')) and not l.startswith('«')) else ' '
            out+=sep+l
        return out
    secs=[];i=0
    while i<len(blocks):
        k,ls=blocks[i]
        if k=='A':
            tl=blocks[i+1][1] if i+1<len(blocks) else []
            # translation = as many leading P lines as there were A lines (verse pairs), at least one
            na=max(1,len([l for l in ls if l not in('﴾','﴿')])) if any(' / ' in l or True for l in ls) else 1
            na=1 if not tl else min(na,len(tl)) if all(len(l)<120 for l in ls) and len(ls)>1 else 1
            secs.append({'arabic':join(ls,'A'),'translation':join(tl[:na],'P') if tl else ''})
            if tl[na:]: secs.append({'arabic':'','translation':join(tl[na:],'P')})
            i+=2
        else: secs.append({'arabic':'','translation':join(ls,'P')}); i+=1
    return secs
