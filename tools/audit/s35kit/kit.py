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
