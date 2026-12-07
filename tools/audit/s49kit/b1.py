import sys; sys.path.insert(0,'../s48kit')
from k48 import *
L=load()
OWN='owner answer to QUESTIONS_s48 (2026-12-07 11:44)'
# Q1 = الف: amal_171 -> one ر.ک. line to ziyarat_hussein_arafa
f,it=L['amal_171']; backup('amal_171',it,'s49')
it['sections']=[note('ر.ک. «زیارت امام حسین (ع) — روز عرفه» (در بخش زیارات).')]; it.pop('ترجمه_ماشینی',None); it['status']='ارجاع — متن کامل در ziyarat_hussein_arafa'
mset('amal_171',addnote=f's49: {OWN} Q1 = الف: was identical to ziyarat_hussein_arafa (both whole ERF 271); now a single «ر.ک.» line to it (kept in the Dhu al-Hijja list); backup docs/audit/replaced/amal_171.s49.json')
# Q2 = الف
f,it=L['amal_rajab_ruz1']; it['subcategory']='رجب'
mset('amal_rajab_ruz1',addnote=f's49: {OWN} Q2 = الف: subcategory «اعمال ماهانه» → «رجب» (text unchanged)')
# Q3 = الف: new item ERF 336 + ر.ک. in the 321 item
n=336; t,x=erf_text(n); S=erf_sections3(x); assert len(S)==6
i='ziyarat_wada_hame_aemma'; assert i not in L
L[i]=('ziyarat',{'id':i,'title':'زیارت وداع همه ائمه (ع)','category':'ziyarat','subcategory':'ائمه','source':'عرفان / ترجمه انصاریان (مفاتیح الجنان)','source_url':f'https://erfan.ir/mafatih{n}/','erfan_id':str(n),'status':'کامل — ترجمه انصاریان از عرفان','sections':S})
madd(['ziyarat',i,'زیارت وداع همه ائمه (ع)','ziyarat','ERF',f'https://erfan.ir/mafatih{n}/','100','ok','present','Hark s49',f's49: new item, {OWN} Q3 = الف — erfan p.{n} «{t}» imported verbatim ({len(S)} sections); was missing from the app'])
f,it=L['ziyarat_dua_baad_ziyarat_aemma']; backup('ziyarat_dua_baad_ziyarat_aemma',it,'s49')
s=it['sections'][7]; assert '۳۳۶' in s['translation']
s['translation']='تا آخر [ر.ک. «زیارت وداع همه ائمه (ع)»].'
mset('ziyarat_dua_baad_ziyarat_aemma',addnote=f's49: {OWN} Q3 = الف: in-page link line now «تا آخر [ر.ک. «زیارت وداع همه ائمه (ع)»].» (new item ziyarat_wada_hame_aemma, ERF 336); backup docs/audit/replaced/ziyarat_dua_baad_ziyarat_aemma.s49.json')
# Q5 = الف
f,it=L['dua_ch_032']; old=it['title']; it['title']='دعای پیامبر (ص) برای امور دشوار (و حرز حضرت فاطمه — ر.ک.)'
mset('dua_ch_032',title=it['title'],addnote=f's49: {OWN} Q5 = الف: title «{old}» → «{it["title"]}» (text = ERF 708 du\'a of the Prophet for hard matters; Hirz Fatima only as ر.ک. to mulhaq_hirz_fatima); text unchanged')
# Task 1: mulhaq_c650 = shortened/paraphrased copy of ERF 496 → verbatim
t,x=erf_text(496); S=erf_sections3(x)
f,it=L['mulhaq_c650']; backup('mulhaq_c650',it,'s49')
it['sections']=S; it['source_url']='https://erfan.ir/mafatih496/'; it['erfan_id']='496'; it.pop('note',None); it['status']='کامل — ترجمه انصاریان از عرفان'; it.pop('ترجمه_ماشینی',None)
mset('mulhaq_c650',source_url='https://erfan.ir/mafatih496/',translation='present',addnote=f's49 task 1: Arabic cut after «فوق کل نور» and Persian a shortened paraphrase with «...» (not verbatim); rebuilt verbatim from its own page ERF 496 «{t}» ({len(S)} sections; same du\'a is item 14 of ERF 493 «سی دعای کوتاه»); backup docs/audit/replaced/mulhaq_c650.s49.json')
# mulhaq_d638: Persian not ERF's and intro missing → verbatim ERF 539
t,x=erf_text(539); S=erf_sections3(x)
f,it=L['mulhaq_d638']; backup('mulhaq_d638',it,'s49')
it['sections']=S; it['erfan_id']='539'; it.pop('ترجمه_ماشینی',None)
mset('mulhaq_d638',addnote=f's49 task 1: Persian was not the ERF translation and the instruction was a 【…】 tag; rebuilt verbatim from its own page ERF 539 «{t}» ({len(S)} sections); backup docs/audit/replaced/mulhaq_d638.s49.json')
# link fixes (item source_url missing/wrong; manifest already right)
for i,u in [('azkar_masa','https://erfan.ir/mafatih29/'),('dua_eid_fitr','https://erfan.ir/mafatih148/'),('namaz_mahdi','https://erfan.ir/mafatih442/'),('ziyarat_sayyid_muhammad','https://erfan.ir/mafatih308/'),('amal_066','https://yamani13.com/eftar/')]:
    f,it=L[i]; old=it.get('source_url'); it['source_url']=u
    if 'erfan' in u: it['erfan_id']=re.search(r'(\d+)',u).group(1)
    mset(i,addnote=f's49 task 1: item link {old} → {u} (= manifest source; text unchanged)')
# khawas_hamd_tawhid: stale placeholder note (item was rebuilt in s10)
f,it=L['khawas_hamd_tawhid']; assert it.get('note','').startswith('جای‌نگهدار'); it.pop('note')
mset('khawas_hamd_tawhid',addnote='s49: stale placeholder note «جای‌نگهدار…» removed from the item (text was rebuilt verbatim in s10; unchanged)')
save(L); print(len(L))
