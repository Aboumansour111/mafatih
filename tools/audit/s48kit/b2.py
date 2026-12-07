from k48 import *
L=load()
P=[('ziyarat_hussein_qadr',269),('ziyarat_hussein_eid',270),('ziyarat_hussein_arafa',271),('ziyarat_fatima_bint_asad',203),('ziyarat_arbaeen',278),('ziyarat_abbas',263),('ziyarat_kazem_reza_jawad_hadi',37)]
for i,n in P:
    t,x=erf_text(n); S=erf_sections2(x)
    f,it=L[i]; backup(i,it,'s48')
    a=ns(' '.join((s.get('arabic') or '')+' '+(s.get('translation') or '') for s in it['sections'])).split(); A=set(zip(a,a[1:]))
    w=ns(x).split(); W=set(zip(w,w[1:])); old=round(len(A&W)/max(1,len(A)),2)
    extra=''
    if i=='ziyarat_arbaeen': extra='; old copy also repeated the ERF 278 intro hadith at the end (= ERF 966 «زیارت اربعین از نشانه‌های اهل ایمان», a sub-page of 278)'
    if i=='ziyarat_abbas': extra='; old copy had the farewell twice (old print + ERF 957 «زیارت وداع حضرت عباس(ع)», which is ERF 263 secs 11–12)'
    if i=='ziyarat_fatima_bint_asad': extra='; link ERF 33 (Sunday ziyarat of Fatima al-Zahra) was wrong'
    if i=='ziyarat_kazem_reza_jawad_hadi': extra='; link ERF 293 (fadilat of Imam Reza ziyarat) was wrong'
    it['sections']=S; it['source_url']=f'https://erfan.ir/mafatih{n}/'; it['erfan_id']=str(n)
    if (it.get('note') or '').startswith('جای‌نگهدار'): it.pop('note',None)
    it['status']='کامل — ترجمه انصاریان از عرفان'; it.pop('ترجمه_ماشینی',None)
    mset(i,source_url=f'https://erfan.ir/mafatih{n}/',translation='present',addnote=f's48: rebuilt verbatim from ERF {n} «{t}» ({len(S)} sections, Quran-bracket lines joined to their own Arabic/Persian line); old copy was an older print of the same page (spacing «وَ رَحْمَةُ», older Persian wording, heading lines from the book), whole-text bigram match {old}{extra}; item link set to ERF {n}; placeholder note removed; backup docs/audit/replaced/{i}.s48.json')
# link-only fixes (item link → the page that holds the text; manifest already had it)
def link(i,url,eid,why):
    f,it=L[i]; it['source_url']=url
    if eid: it['erfan_id']=eid
    mset(i,addnote='s48: item link '+why)
link('amal_076','https://yamani13.com/sahar/','115','ERF 118 «مختصرترین دعای سحر» (wrong page) → yamani13.com/sahar/ (its source, as in this manifest row); erfan_id 118 → 115 «دعای سحر» (= this text, bigram match 0.97)')
link('amal_namaz_hussein','https://erfan.ir/mafatih998/','998','ERF 604 → ERF 998 «دعای بعد از نماز امام حسین(علیه السلام)» (= this text, 0.88; 604 has none of it)')
link('namaz_hussein','https://erfan.ir/mafatih998/','998','ERF 604 → ERF 998 (= this text, 0.91; 604 has none of it)')
link('ziyarat_imam_reza','https://erfan.ir/mafatih294/','294','ERF 293 «فضیلت زیارت امام هشتم» → ERF 294 «کیفیت زیارت امام هشتم» (the ziyarat itself; as in this manifest row)')
save(L); print(len(L))
