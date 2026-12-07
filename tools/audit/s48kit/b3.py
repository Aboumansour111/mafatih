from k48 import *
L=load()
OWN='owner answer to QUESTIONS_s47 Q3 = الف (2026-12-07 11:22)'
def add(f,i,title,cat,sub,n,extra=None):
    t,x=erf_text(n); S=erf_sections3(x)
    it={'id':i,'title':title,'category':cat,'subcategory':sub,'source':'عرفان / ترجمه انصاریان (مفاتیح الجنان)','source_url':f'https://erfan.ir/mafatih{n}/','erfan_id':str(n),'status':'کامل — ترجمه انصاریان از عرفان','sections':S}
    if extra: extra(S)
    assert i not in L; L[i]=(f,it)
    madd([f,i,title,cat,'ERF',f'https://erfan.ir/mafatih{n}/','100','ok','present','Hark s48',f's48: new item, {OWN} — erfan p.{n} «{t}» imported verbatim ({len(S)} sections); was missing from the app'])
    return S
def fix321(S):
    k=[j for j,s in enumerate(S) if s['translation'].startswith('تا آخر [زیارت وداع ائمه را')][0]
    assert S[k+1]['translation'].startswith('اینجا بخوانید.] سلام بر شما')
    S[k]['translation']=S[k+1]['translation'][len('اینجا بخوانید.] '):]
    S[k+1]['translation']='تا آخر [زیارت وداع ائمه (ع)؛ در عرفان: صفحهٔ «زیارت وداع همه ائمه(ع)»، مفاتیح ۳۳۶].'
add('ziyarat','ziyarat_dua_baad_ziyarat_aemma','دعای بعد از زیارت امامان (ع)','ziyarat','ائمه',321,fix321)
add('ziyarat','ziyarat_dua_baad_namaz_jawad','دعای بعد از نماز زیارت امام جواد (ع)','ziyarat','ائمه',999)
add('amals','mulhaq_istiqa_quran','دعای استخاره به قرآن','other','استخاره',559)
mset('ziyarat_dua_baad_ziyarat_aemma',addnote='s48: ERF 321 has an in-page link «تا آخر [زیارت وداع ائمه را اینجا بخوانید.]» (→ ERF 336, not in the app): the Persian of the farewell opening was put under its Arabic and the link line written as «تا آخر [زیارت وداع ائمه (ع)؛ در عرفان: …۳۳۶]» (as in s46v)')
# adab_istiqa link list
f,it=L['adab_istiqa']; backup('adab_istiqa',it,'s48'); s=it['sections'][7]
old='ر.ک. «تفال به قرآن مجید و استخاره به آن»، «استخاره به تسبیح (سید رضی)» و «استخاره نمودن برای غیر» (آیتم‌های جداگانه).'
assert s['translation'].endswith(old)
s['translation']=s['translation'].replace(old,'ر.ک. «تفال به قرآن مجید و استخاره به آن»، «دعای استخاره به قرآن»، «استخاره به تسبیح (سید رضی)» و «استخاره نمودن برای غیر» (آیتم‌های جداگانه).')
mset('adab_istiqa',addnote='s48: «دعای استخاره به قرآن» added to the ر.ک. line (new item mulhaq_istiqa_quran, ERF 559); backup docs/audit/replaced/adab_istiqa.s48.json')
# complete ziyarat_fazilat_amir from ERF 210
t,x=erf_text(210); S=erf_sections3(x)
f,it=L['ziyarat_fazilat_amir']; backup('ziyarat_fazilat_amir',it,'s48')
it['sections']=S; it['source_url']='https://erfan.ir/mafatih210/'; it['erfan_id']='210'; it.pop('note',None); it['status']='کامل — ترجمه انصاریان از عرفان'; it.pop('ترجمه_ماشینی',None)
mset('ziyarat_fazilat_amir',source_url='https://erfan.ir/mafatih210/',translation='present',addnote=f's48: {OWN}: rebuilt verbatim from the whole ERF 210 «{t}» ({len(S)} sections; adds ~28 hadith lines that were missing; the Harun and «احمی من مجیر الجراد» stories are part of ERF 210 itself); old copy was an older print with book headings and the ERF 213 intro «مطلب دوم: کیفیت زیارت…» at the end (owner: 213 not added, so dropped); placeholder note removed; backup docs/audit/replaced/ziyarat_fazilat_amir.s48.json')
# complete mulhaq_b533 from ERF 361
t,x=erf_text(361); S=erf_sections3(x)
f,it=L['mulhaq_b533']; backup('mulhaq_b533',it,'s48')
it['sections']=S; it['status']='کامل — ترجمه انصاریان از عرفان'; it.pop('ترجمه_ماشینی',None)
mset('mulhaq_b533',translation='present',addnote=f's48: {OWN}: rebuilt as the whole ERF 361 «{t}» ({len(S)} sections, verbatim; adds the 16 missing lines incl. «چهارم: فضیلت سوره قدر و طریق تفریق هفتادوشش مرتبه…»; Arabic dhikr lines written with Persian ی counted as Arabic); its sub-pages stay as sub-items (same policy as owner Q4 = الف); backup docs/audit/replaced/mulhaq_b533.s48.json')
save(L); print(len(L))
