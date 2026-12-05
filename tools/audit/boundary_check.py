import re,json,sys,unicodedata,collections
MAP=str.maketrans({"ي":"ی","ك":"ک","ى":"ی","ة":"ه","أ":"ا","إ":"ا","آ":"ا","ٱ":"ا","ؤ":"و","ئ":"ی","ٰ":""})
def sk(t): return "".join(c.translate(MAP) for c in t if c.isalpha() and not unicodedata.category(c).startswith("M"))
CIT=re.compile(r'(مفاتيح الجنان|الجواب المنير|بحار الأنوار|الموقع الرسمي|التيه أو الطريق|المصدر|اضغط على|تظهر لك|السيد أحمد الحسن|شرائع الإسلام|المصباح للكفعمي|الصحيفة الفاطمية|الصحِيفَةُ|الصحِيفة|@)')
import csv
SU={r['id']:r['source_url'] for r in csv.DictReader(open('docs/audit/manifest.csv',encoding='utf-8'))}
items={};S={}
for f in ['amals','duas','ziyarat']:
    for i in json.load(open(f'native/app/src/main/assets/data/{f}.json')):
        items[i['id']]=i; S[i['id']]=sk(" ".join(s['arabic']+" "+s['translation'] for s in i['sections']))
PRE=re.compile(r'^.*?پخش صوت(: [^ا-ي]*?)?|^\s*(?:میرزا حسین کاظم|محمد رضا طاهری|اباذر حلواجی|مهدی سماواتی)\s*')
res=[]
for f in ['amals','duas','ziyarat']:
    t=open(f'/tmp/lcs_{f}.txt').read()
    for b in re.split(r'\n(?=## )',t):
        m=re.match(r'## (\S+).*missing (\d+) ar / (\d+) fa in span, arabic tail (\d+), span covers (\d+)%',b)
        if not m: continue
        id_=m[1]; me=S[id_]
        lines=[('G',x) for x in re.findall(r'   GAP (.*)',b)]+[('T',x) for x in re.findall(r'   TAIL (.*)',b)]
        if not lines or int(m[5])<50: continue
        ok=True; where=collections.Counter(); unres=[]
        for kind,x in lines:
            x2=re.sub(r'پخش صوت','',x); x2=re.sub(r'(میرزا حسین کاظم|محمد رضا طاهری|اباذر حلواجی|مهدی سماواتی|مهدی سماواتی:)','',x2)
            q=sk(x2)
            if len(q)<6 or CIT.search(x) : continue
            if q in me: continue
            # truncated display (linecheck shows ~100 chars?) use first 40 chars of skeleton
            q=q[:60]
            if q in me: continue
            hits=[k for k,v in S.items() if k!=id_ and q in v and len(set([id_]))]
            # exclude near-duplicates of this item
            hits=[k for k in hits if not (len(me)>200 and me[:200] in S[k]) and SU.get(k)==SU.get(id_)]
            if hits: where[hits[0]]+=1
            else: ok=False; unres.append(x[:60])
        res.append((f,id_,ok,dict(where),unres[:2],m[2],m[4],m[5]))
json.dump(res,open('/tmp/bound.json','w'),ensure_ascii=False)
for r in res:
    if r[2]: print('OK ',r[0],r[1],r[3],'gap',r[5],'tail',r[6],r[7]+'%')
print(sum(1 for r in res if r[2]),'of',len(res))
