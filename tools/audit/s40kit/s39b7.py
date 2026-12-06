from kit import *
import copy
L=load()
t,x=erf_text(430); S=erf_sections(x); p=S[0]['translation']
end=p.index('برآورده می‌شود.')+len('برآورده می‌شود.'); body=p[:end]
assert body.startswith('نماز حاجت به نقل از کتاب «مکارم»')
body=body.replace('نماز حاجت به نقل از کتاب «مکارم» ','به نقل از کتاب «مکارم»: ',1)
TITLE='نماز حاجت (به نقل از کتاب «مکارم»)'
new={'id':'amal_erf430','title':TITLE,'category':'amal','subcategory':'نمازهای مستحب','source':'عرفان / ترجمه انصاریان (مفاتیح الجنان)','source_url':'https://erfan.ir/mafatih430/','erfan_id':'430','note':'','status':'کامل — ترجمه انصاریان از عرفان','sections':[{'arabic':'','translation':body}]}
L['amal_erf430']=('amals',new)
K=L['amal_salat_kusuf'][1]; backup('amal_salat_kusuf',copy.deepcopy(K),'s39')
s20=K['sections'][20]['translation']; fn=s20[s20.index('\n1- '):]
K['sections'][20]={'arabic':'','translation':'نماز حاجت — ر.ک. «'+TITLE+'» (آیتم جداگانه).'+fn}
assert K['sections'][21]['translation'].endswith('\nنماز دیگر')
K['sections'][21]={'arabic':'','translation':'نماز دیگر'}
save(L)
OA='owner-approved 2026-12-06 10:10 (Q3-5)'
madd(['amals','amal_erf430',TITLE,'amal','ERF','https://erfan.ir/mafatih430/','100','fixed','present','Hark s40',f's40: new item, verbatim ERF 430 first prayer (Hashr + Hadid + 1000 «ایاک نعبد», from «مکارم») split out of amal_salat_kusuf secs 20–21 — {OA}'])
mset('amal_salat_kusuf',owner='Hark s40',addnote=f's39 Q3-5: unrelated hajat prayer (secs 20–21, = ERF 430 opening) split out as amal_erf430 → ر.ک. (orphan footnote lines 1-/2- kept) — {OA}; no Mafatih/ERF/Telegram source for «نماز آیات» exists (ERF has no such page; s10 searched TG fully) → status stays review, owner question; backup replaced/amal_salat_kusuf.s40.json')
print(body)
