from k50 import *
L=load()
def meta(i,why):
    it=L[i][1]; ch=[]
    if (it.get('note') or '').startswith('جای‌نگهدار'): it.pop('note'); ch.append('stale placeholder note removed')
    if 'تکمیل جزئی' in (it.get('status') or ''): it['status']='کامل — ترجمه انصاریان از عرفان'; ch.append('status «تکمیل جزئی» → «کامل — ترجمه انصاریان از عرفان»')
    if it.pop('ترجمه_ماشینی',None): ch.append('flag ترجمه_ماشینی removed')
    mset(i,addnote=f's50: {why} → metadata only: '+', '.join(ch)+'; text unchanged')
meta('namaz_shab','text = ERF 386 + 387 word for word (wdiff 0 differences)')
meta('amal_268','text verbatim ERF 19 with its linked du\'as written out (ERF 755, 765–769; per-section bigram match 0.99)')
meta('namaz_kazem','sub-item (owner rule) = ERF 282 + 283 + 284 verbatim with page titles as headings (page-in-item 0.98–0.99; ERF 999 only as 284 itself abbreviates it)')
it=L['ziyarat_hussein_mutlaqa'][1]; backup('ziyarat_hussein_mutlaqa',it,'s50')
t,S=build(252); assert len(S)==1 and not S[0]['arabic']
old=it['sections'][0]['translation']
it['sections'][0]=note('کیفیت زیارت امام حسین و حضرت عباس(ع)\n'+S[0]['translation'])
mset('ziyarat_hussein_mutlaqa',addnote=f's50: section 0 was an older print of the chapter intro (book heading «مقصد سوم…», «مطلقه/زارات» wording; 0.40 of ERF 252) → replaced by ERF 252 «{t}» verbatim with its page title as heading line; the rest = ERF 253–258 verbatim (page-in-item 0.97–1.00) with page titles as headings; backup docs/audit/replaced/ziyarat_hussein_mutlaqa.s50.json')
meta('ziyarat_hussein_mutlaqa','after the section 0 fix the item = ERF 252–258 verbatim')
save(L)
