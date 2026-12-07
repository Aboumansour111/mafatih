"""s58: owner order 15:56 — merge identical Telegram repost nights into one item per group."""
import json,csv,re,io
A='native/app/src/main/assets/data/amals.json'; B='lib/data/amals.json'; M='docs/audit/manifest.csv'
G=[('tg_MahdiMedia5_5022',['tg_MahdiMedia5_4880','tg_MahdiMedia5_4986'],'نماز شب‌های بیستم، بیست‌وسوم و بیست‌وچهارم ماه رمضان (الأعمال العبادیة)'),
   ('tg_MahdiMedia5_14571',['tg_MahdiMedia5_14540'],'نماز شب‌های بیست‌ویکم و بیست‌ودوم ماه رمضان (الأعمال العبادیة)')]
raw=open(A,encoding='utf-8').read(); L=json.loads(raw)
assert json.dumps(L,ensure_ascii=False,indent=2)+'\n'==raw
idx={x['id']:k for k,x in enumerate(L)}
def norm(it): return [(re.sub(r'\s+',' ',s.get('arabic') or '').strip(),re.sub(r'\s+',' ',s.get('translation') or '').strip()) for s in it['sections']]
dele=set(); notes={}
for keep,dels,title in G:
    K=L[idx[keep]]
    for d in dels:
        D=L[idx[d]]; assert norm(D)==norm(K) and D['sections']==K['sections'],d
        json.dump({'file':'amals','index':idx[d],'item':D},open(f'docs/audit/deleted/{d}.json','w',encoding='utf-8'),ensure_ascii=False,indent=1)
        dele.add(d); notes[d]=f's58: identical repost of {keep} (sections equal verbatim) — merged per owner order 2026-12-07 15:56 (one item per group, newest Telegram post kept, title «{title}»); full JSON saved at docs/audit/deleted/{d}.json'
    old=K['title']; K['title']=title
    notes[keep]=f's58: owner order 2026-12-07 15:56 — identical reposts {", ".join(dels)} merged into this item (newest Telegram post); retitled «{old}» → «{title}»; text unchanged'
L=[x for x in L if x['id'] not in dele]
out=json.dumps(L,ensure_ascii=False,indent=2)+'\n'
open(A,'w',encoding='utf-8').write(out); open(B,'w',encoding='utf-8').write(out)
rows=list(csv.reader(open(M,encoding='utf-8',newline=''))); h=rows[0]
ti,st,no,ow=h.index('title'),h.index('status'),h.index('notes'),h.index('owner')
hit=set()
for r in rows[1:]:
    if r[1] in notes and r[st]!='deleted':
        hit.add(r[1]); r[no]=(r[no]+'; ' if r[no] else '')+notes[r[1]]
        if r[1] in dele: r[st]='deleted'; r[ow]='Hark s58'
        else: r[ti]=next(t for k,_,t in G if k==r[1])
assert hit==set(notes),hit
s=io.StringIO(); csv.writer(s,lineterminator='\r\n').writerows(rows); open(M,'w',encoding='utf-8',newline='').write(s.getvalue())
print('items amals',len(L),'deleted',sorted(dele))
