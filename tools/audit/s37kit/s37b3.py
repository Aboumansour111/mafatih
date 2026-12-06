from kit import *
import copy
L=load();A=L['ziyarat_amir_mutlaqa'][1];B=L['ziyarat_dua_baad_amir'][1];H=L['ziyarat_sar_hussein_najaf'][1];M=L['ziyarat_aminullah'][1]
S6=erf_sections(erf_text(216)[1])
assert 'مصباح الزائر' in A['sections'][80]['translation'] and 'حنّانه' in A['sections'][85]['translation'] and 'امین' in A['sections'][87]['translation']
assert ns(A['sections'][75]['translation']).startswith('دعاهای بعد از زیارت')
backup('ziyarat_dua_baad_amir',copy.deepcopy(B),'s37');backup('ziyarat_amir_mutlaqa',copy.deepcopy(A),'s37')
B['sections']=S6; B['source_url']='https://erfan.ir/mafatih216/'; B['erfan_id']=216
B['note']='s37: عین عرفان ۲۱۶ («دعاهای بعد از زیارت و نماز در نجف اشرف») با ترجمهٔ انصاریان؛ بخش‌های زیارت سر امام حسین(ع) و زیارت امین‌الله که به‌اشتباه در انتهای آیتم بود حذف شد (آیتم‌های جداگانه دارند).'
A['sections'][75:87]=[{'arabic':'','translation':'دعاهای بعد از زیارت و نماز: ر.ک. «'+B['title']+'» (آیتم جداگانه).'},
                      {'arabic':'','translation':'زیارت سر امام حسین(ع) نزد قبر امیرالمؤمنین(ع): ر.ک. «'+H['title']+'» (آیتم جداگانه).'}]
save(L)
mset('ziyarat_dua_baad_amir',status='fixed',source_url='https://erfan.ir/mafatih216/',owner='Hark s37',addnote='s37: rebuilt verbatim ERF 216 (6 sections, Arabic + Ansarian; old copy had duplicated words «نعمایک نعماینا»/«کرامتک کرامتنا»); trailing head-ziyarat (= ziyarat_sar_hussein_najaf, spacing-only diff) and Amin-Allah opening (= ziyarat_aminullah) removed; backup replaced/ziyarat_dua_baad_amir.s37.json')
mset('ziyarat_amir_mutlaqa',owner='Hark s37',addnote='s37 standalone rule: sec 75–81 (ERF 216 duas) → ر.ک. ziyarat_dua_baad_amir; sec 82–86 (ERF 217 head ziyarat) → ر.ک. ziyarat_sar_hussein_najaf; backup replaced/ziyarat_amir_mutlaqa.s37.json')
print(len(A['sections']))
