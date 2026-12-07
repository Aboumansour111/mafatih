import json,sys
sys.path.insert(0,'.'); from kit import *
L=load()
def delete(i,why):
    json.dump(L[i][1],open(R+f'/docs/audit/deleted/{i}.json','w'),ensure_ascii=False,indent=2)
    del L[i]; mset(i,status='deleted',addnote='s47: DELETED — '+why+'; backup docs/audit/deleted/'+i+'.json')
delete('mulhaq_b597','its title «ساعات استخاره» and link ERF 419 (= نماز استخاره ذات الرقاع, in app as mulhaq_namaz_istiqa) do not match its text; text = adab_istiqa (ERF 420) secs 0–3 word-for-word plus two non-source lines (a restated «أستخير الله برحمته 【۱۰۱ مرتبه】» and a one-line summary of the Jawahir istikhara); same content → one copy (adab_istiqa)')
delete('mulhaq_istiqa_tasbih','same text as mulhaq_b595 (ERF 421 «کیفیت استخاره با تسبیح منسوب به امام عصر(عج)», word-for-word; this copy only adds the heading line inside the text); same content → one copy')
f,it=L['mulhaq_b595']; backup('mulhaq_b595',it,'s47'); it['source_url']='https://erfan.ir/mafatih421/'; it['erfan_id']='421'
mset('mulhaq_b595',source_url='https://erfan.ir/mafatih421/',addnote='s47: link ERF 420 → 421 (its own page; text = ERF 421 exactly); now the only copy besides the heading in adab_istiqa (ERF 420 chapter, kept as sub-item)')
# title typo
f,it=L['mulhaq_c684']; old=it['title']; it['title']='مناجات استقاله (چشم‌پوشی)'
mset('mulhaq_c684',title=it['title'],addnote='s47: title typo «'+old+'» → «'+it['title']+'» (ERF 514 heading «دوم: مناجات استقاله(چشم پوشی)»)')
save(L); print(len(L))
