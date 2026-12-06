from kit import *
import copy
L=load()
t,x=erf_text(382); E=erf_sections(x)
TITLE=t
L['amal_erf382']=('amals',{'id':'amal_erf382','title':TITLE,'category':'amal','subcategory':'اعمال روزانه','source':'عرفان / ترجمه انصاریان (مفاتیح الجنان)','source_url':'https://erfan.ir/mafatih382/','erfan_id':'382','note':'','status':'کامل — ترجمه انصاریان از عرفان','sections':E})
A=L['adab_nawm_mulhaq'][1]; backup('adab_nawm_mulhaq',copy.deepcopy(A),'s39'); S=A['sections']
def rk(i): return {'arabic':'','translation':S[i]['translation']+' — ر.ک. «'+L_t[i]+'» (آیتم جداگانه).'}
L_t={7:TITLE,10:L['awdha_ihtilam'][1]['title'],13:L['mulhaq_b559'][1]['title'],18:L['mulhaq_b561'][1]['title']}
assert [S[i]['translation'] for i in (7,10,13,18)]==['دعای حفظ از عقرب و جانوران دیگر','دعای جلوگیری از جنب شدن و احتلام','دعای حفظ از خراب شدن خانه و دزد','آداب سرمه کشیدن']
A['sections']=S[:7]+[rk(7),rk(10),rk(13),rk(18)]+S[21:]
B=L['mulhaq_b559'][1]; t4,x4=erf_text(384); E4=erf_sections(x4); backup('mulhaq_b559',copy.deepcopy(B),'s39')
assert ns(B['sections'][1]['arabic'])[:20]==ns(E4[1]['arabic'])[:20]; B['sections'][1]['arabic']=E4[1]['arabic']
save(L)
madd(['amals','amal_erf382',TITLE,'amal','ERF','https://erfan.ir/mafatih382/','100','fixed','present','Hark s40','s39 standalone rule: new item, verbatim ERF 382 (was only inside adab_nawm_mulhaq secs 7–9)'])
mset('adab_nawm_mulhaq',status='fixed',owner='Hark s40',addnote='s39 standalone rule: secs 7–20 (ERF 382–385, letter-identical to the standalone items) → ر.ک. amal_erf382 (new), awdha_ihtilam, mulhaq_b559, mulhaq_b561; ERF 381 text (secs 0–6, 21) kept; backup replaced/adab_nawm_mulhaq.s40.json')
mset('mulhaq_b559',source_url='https://erfan.ir/mafatih384/',match_percent='100',owner='Hark s40',addnote='s40: checked vs ERF 384 — translation identical; Arabic of the verse 35:41 replaced with ERF spelling (only orthography/spacing differed); source_url 381→384; backup replaced/mulhaq_b559.s40.json')
mset('awdha_ihtilam',source_url='https://erfan.ir/mafatih383/',match_percent='100',owner='Hark s40',addnote='s40: checked vs ERF 383 — Arabic and translation word-identical; source_url 381→383')
mset('mulhaq_b561',source_url='https://erfan.ir/mafatih385/',match_percent='100',owner='Hark s40',addnote='s40: checked vs ERF 385 — Arabic and translation word-identical; source_url 381→385')
for s in A['sections'][6:]: print(s['translation'][:120])
