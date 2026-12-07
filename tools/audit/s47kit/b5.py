import sys
sys.path.insert(0,'.'); from kit import *
L=load(); f,it=L['adab_istiqa']; backup('adab_istiqa',it,'s47')
s=it['sections'][7]
assert s['translation']=='تفأل به قرآن مجید و استخاره به آن\nدعای استخاره به قرآن\nاستخاره به تسبیح منقول از سید رضی\nاستخاره نمودن برای غیر'
s['translation']+='\nر.ک. «'+L['mulhaq_d648'][1]['title']+'»، «'+L['mulhaq_istiqa_radi'][1]['title']+'» و «'+L['mulhaq_istiqa_ghayr'][1]['title']+'» (آیتم‌های جداگانه).'
save(L)
mset('adab_istiqa',addnote='s47: the last section is ERF 420\'s list of links («[لینک‌های زیر]») → «ر.ک.» line added to the three linked pages present in the app (mulhaq_d648, mulhaq_istiqa_radi, mulhaq_istiqa_ghayr); «دعای استخاره به قرآن» (ERF 559) has no item in the app (owner question); duplicate sub-copies mulhaq_b597 and mulhaq_istiqa_tasbih deleted; backup docs/audit/replaced/adab_istiqa.s47.json')
print(it['sections'][7]['translation'])
