from kit import *
import json
L=load()
OA='owner-approved 2026-12-06 10:32 (Q2 الف)'
new={}
for n in (431,432,433,434):
    t,x=erf_text(n);E=erf_sections(x)
    if n==431:
        h='و رسولت ای سرپرست مؤمنان.\n';assert E[2]['translation'].startswith(h)
        E[1]['translation']+=' و رسولت ای سرپرست مؤمنان.';E[2]['translation']=E[2]['translation'][len(h):]
    if n==434:
        p,rest=E[2]['translation'].split('\n',1)
        E[1]['translation']+=' '+p;E[2]['translation']=rest
    i=f'amal_erf{n}';new[i]=t
    L[i]=('amals',{'id':i,'title':t,'category':'amal','subcategory':'نمازهای مستحب','source':'عرفان / ترجمه انصاریان (مفاتیح الجنان)','source_url':f'https://erfan.ir/mafatih{n}/','erfan_id':str(n),'note':'','status':'کامل — ترجمه انصاریان از عرفان','sections':E})
X='amal_salat_kusuf';f,it=L[X]
json.dump({'file':f,'item':it},open(R+f'/docs/audit/deleted/{X}.json','w'),ensure_ascii=False,indent=2)
del L[X];save(L)
for i,t in new.items():
    n=i[8:]
    madd(['amals',i,t,'amal','ERF',f'https://erfan.ir/mafatih{n}/','100','fixed','present','Hark s41',f's40: new item, verbatim ERF {n}; split out of amal_salat_kusuf before its deletion (existed only there and in mulhaq_ar_rizq) — {OA}'])
mset(X,status='deleted',owner='Hark s41',addnote=f's40: deleted — content was old-print ERF 425–442 (حاجت prayers, no نماز آیات text; generic note not from source). Pieces with no standalone copy split out verbatim from ERF as amal_erf431/432/433/434; the rest already standalone: 425 namaz_hajat, 426 mulhaq_namaz_muhimmat, 427 mulhaq_namaz_usr, 428–429 mulhaq_namaz_rizq, 430 amal_erf430 (+431–434, 436), 435 mulhaq_namaz_hajat_jome, 436 mulhaq_b601, 437 mulhaq_b603, 438–440 mulhaq_c550, 441 mulhaq_c554, 442 mulhaq_c556/namaz_mahdi; no refs/ر.ک. to it — {OA}. JSON in deleted/')
print('ok',new)
