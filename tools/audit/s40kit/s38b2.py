from kit import *
import json
L=load()
new=[(375,'amal_erf375','نمازهای مستحب' if False else 'اعمال روزانه'),(376,'amal_erf376','نمازهای مستحب'),(377,'amal_erf377','اعمال روزانه'),(380,'amal_erf380','نمازهای مستحب')]
made=[]
for n,i,sub in new:
    assert i not in L
    t,x=erf_text(n); S=erf_sections(x)
    it={'id':i,'title':t,'category':'amal','subcategory':sub,'source':'عرفان / ترجمه انصاریان (مفاتیح الجنان)','source_url':f'https://erfan.ir/mafatih{n}/','erfan_id':str(n),'note':'','sections':S,'status':'کامل — ترجمه انصاریان از عرفان'}
    L[i]=('amals',it); made.append((i,t,n))
# nawafil_yawmiyya = old-print copy of ERF 374–386 chapter (فصل دوم/سوم/چهارم اعمال روزانه); every Arabic section now in a verbatim-ERF item
X='nawafil_yawmiyya'; f,it=L[X]
json.dump({'file':f,'item':it},open(R+f'/docs/audit/deleted/{X}.json','w'),ensure_ascii=False,indent=2)
del L[X]; save(L)
for i,t,n in made:
    madd(['amals',i,t,'amal','ERF',f'https://erfan.ir/mafatih{n}/','100','fixed','present','Hark s40',f's40: new item, verbatim ERF {n} (Arabic + Ansarian translation); page was only inside old-print nawafil_yawmiyya (Q5)'])
mset(X,status='deleted',owner='Hark s40',addnote='s38 Q5: «نوافل یومیه» was an old-print copy (ص 1505–1520) of the Mafatih daily-acts chapter ERF 374–386; every Arabic section is in a verbatim-ERF item (374 amal_ch_276, 375/376/377/380 new amal_erf375/376/377/380, 378 amal_tolue_ghorub, 379 amal_ch_286, 381–382 adab_nawm_mulhaq, 383 awdha_ihtilam, 384 mulhaq_b559, 385 mulhaq_b561, 386 amal_249; sec 1 = taqibat_mushtarak). Old-print variants (e.g. «(یلعب)», old translation wording, page markers) dropped. No code refs. JSON in deleted/')
for i,t,n in made: print(i,t,len(L[i][1]['sections']))
