import json,copy,sys
sys.path.insert(0,'.'); from kit import *
L=load()
def bk(i): backup(i,L[i][1],'s47')
# 1) split Monday dua out of Sunday Ali item
S='ch_دعای_امام_علی_ع_در_روز_یکشنبه'; N='ch_دعای_امام_علی_ع_در_روز_دوشنبه'
assert N not in L
bk(S); f,it=L[S]
mon=copy.deepcopy(it['sections'][2:]); it['sections']=it['sections'][:2]
h_ar='...دعاء يوم الأثنين لأمير المؤمنين(ع)\n\n'; h_fa='...دعای امیرالمؤمنین (ع) در روز دوشنبه\n\n'
assert mon[0]['arabic'].startswith(h_ar) and mon[0]['translation'].startswith(h_fa)
mon[0]['arabic']=mon[0]['arabic'][len(h_ar):]; mon[0]['translation']=mon[0]['translation'][len(h_fa):]
new={k:v for k,v in it.items() if k!='sections'}
new.update(id=N,title='دعای امام علی (ع) در روز دوشنبه',source_url='https://t.me/s/MahdiMedia5/883')
new['sections']=mon
# insert right after Sunday in duas order
arr=json.load(open(D+'duas.json')); k=[x['id'] for x in arr].index(S)
arr[k]=it; arr.insert(k+1,new)
s=json.dumps(arr,ensure_ascii=False,indent=2)+"\n"
open(D+'duas.json','w').write(s); open(R+'/lib/data/duas.json','w').write(s)
mset(S,source_url='https://t.me/MahdiMedia5/8933',addnote='s47: title/content mismatch fixed — secs 2–3 were the Monday du\'a of Amir al-Mu\'minin (TG MahdiMedia5/883+884, word-for-word) and moved unchanged to new item '+N+'; Sunday text = MahdiMedia5/8933 (diff: header/footer only); backup docs/audit/replaced/'+S+'.s47.json')
madd(['duas',N,new['title'],'','TG1','https://t.me/MahdiMedia5/883','100','ok','AI','Hark s47','s47: split from '+S+' (its former secs 2–3, text unchanged except the in-text heading line «...دعاء يوم الأثنين لأمير المؤمنين(ع)» / «...دعای امیرالمؤمنین (ع) در روز دوشنبه» now the title); Arabic = MahdiMedia5/883+884 word-for-word (diff: post headers/footers only); translation AI as before'])
L=load()
# 2) placeholder title
P='ch_دعای_شب_متن_کانال_بدون_عنوان_مشخص'; bk(P)
f,it=L[P]; old=it['title']; it['title']='دعای شب سه‌شنبه (مصباح کفعمی)'; save(L)
mset(P,title=it['title'],addnote='s47: placeholder title «'+old+'» → «'+it['title']+'» (source posts MahdiMedia5/1134+1135 are headed «دعاء ليلة الثلاثاء», cite المصباح للكفعمي; tg_MahdiMedia5_369 «دعای شب سه‌شنبه» is a different text)')
# 3) dua_ch_022 = MAFATIH10313/566
C='dua_ch_022'; L=load(); bk(C); f,it=L[C]; s=it['sections']
assert s[0]['translation'].endswith('📚 متشابهات - جلد') and '📚 متشابهات - جلد\n🌺 دعای امام احمد' in s[1]['translation']
s[0]['translation']+=' ۴ - پرسش ۱۵۰'
s[1]['translation']=s[1]['translation'].replace('🌺 دعای امام سجاد⁽ع⁾ در روز دوشنبه\n','🌺 دعای امام سجاد⁽ع⁾ در روز دوشنبه\nر.ک. «دعای روز دوشنبه» (آیتم جداگانه).\n\n').replace('📚 متشابهات - جلد\n','📚 متشابهات - جلد ۴ - پرسش ۱۵۰\n\n')
it['telegram_link']='t.me/MAFATIH10313/566'; it['source_url']='https://t.me/MAFATIH10313/566'
save(L)
mset(C,source_url='https://t.me/MAFATIH10313/566',addnote='s47: source is post MAFATIH10313/566 (not 342); truncated citations restored verbatim «📚 متشابهات - جلد ۴ - پرسش ۱۵۰» (×2); the post line «🌺 دعای امام سجاد⁽ع⁾ در روز دوشنبه» is a link (t.me/MahdiMedia5/7566) to the Monday du\'a → «ر.ک. «دعای روز دوشنبه» (آیتم جداگانه).» added (= dua_doshanbe); title kept (matches the post); backup docs/audit/replaced/dua_ch_022.s47.json')
print('ok')
