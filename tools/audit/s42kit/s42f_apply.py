from kit import *
import json
L=load()
O='owner 2026-12-06 13:38'
T={'tg_MahdiMedia5_5841':'حرز امیرالمؤمنین (ع) برای وسعت رزق و دفع شر و آزار (متن بدون اعراب)',
   'tg_MahdiMedia5_303':'حرز امیرالمؤمنین (ع) برای گشایش روزی و دفع شر (به نقل بحار الانوار)',
   'tg_MahdiMedia5_1091':'حرز امیرالمؤمنین علی بن ابی‌طالب (ع) (با اعراب، به نقل بحار الانوار و مهج الدعوات)'}
for i,t in T.items():
    old=L[i][1]['title']; L[i][1]['title']=t
    mset(i,status='fixed',owner='Hark s42',addnote=f's42f Q8 ({O} «جدا جدا با تیترهای متفاوت»): same Arabic as the other two حرز امیرالمؤمنین copies; kept separate, title «{old}» → «{t}»')
# Q9: merge 538 into 5466
k,x='tg_MahdiMedia5_5466','tg_MAFATIH10313_538'
K=L[k][1]; X=L[x][1]
ka=[ns(s['arabic']) for s in K['sections'] if s.get('arabic')]
xa=[ns(s['arabic']) for s in X['sections'] if s.get('arabic')]
print('kursi same:', any(xa[0][:200] in a or a[:200] in xa[0] for a in ka), len(xa[0]), [len(a) for a in ka])
json.dump({'file':L[k][0],'item':K},open(R+f'/docs/audit/replaced/{k}.s42f.json','w'),ensure_ascii=False,indent=2)
json.dump({'file':L[x][0],'item':X},open(R+f'/docs/audit/deleted/{x}.json','w'),ensure_ascii=False,indent=2)
K['sections'].append({'arabic':'','translation':'(پاسخ‌های روشنگرانه جلد ۴ - پرسش ۳۱۵)'})
del L[x]
mset(k,status='fixed',owner='Hark s42',addnote=f's42f Q9: same Q&A as {x}; its citation «پاسخ‌های روشنگرانه جلد ۴ - پرسش ۳۱۵» appended verbatim; old in replaced/')
mset(x,status='deleted',owner='Hark s42',addnote=f's42f Q9: same Q&A (7× آیة‌الکرسی, 40 nights) as {k} (Arabic original + Persian); citation folded into keeper; owner-approved ({O} «الف»); JSON in deleted/')
save(L); print('ok')
