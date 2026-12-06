from kit import *
import copy
L=load();W=L['ziyarat_wareth'][1];M=L['ziyarat_hussein_mutlaqa'][1]
backup('ziyarat_wareth',copy.deepcopy(W),'s40');backup('ziyarat_hussein_mutlaqa',copy.deepcopy(M),'s40')
S=M['sections'];assert S[26]['translation'].startswith('زیارت وارث | زیارت‌نامه هفتم') and S[25]['arabic'] and len(S)==50
W['sections']=copy.deepcopy(S[26:]);W['source_url']='https://erfan.ir/mafatih259/';W['erfan_id']='259'
M['sections']=S[:26]+[{'arabic':'','translation':'زیارت وارث | زیارت‌نامه هفتم امام حسین(ع): ر.ک. «'+W['title']+'» (آیتم جداگانه).'}]
M['note']=''
save(L)
mset('ziyarat_wareth',source_url='https://erfan.ir/mafatih259/',match_percent='100',owner='Hark s41',addnote='s40: standalone-rule check vs ziyarat_hussein_mutlaqa secs 26–49: mutlaqa copy = ERF 259 verbatim (cg coverage ar 1.0/tr 0.995), ziyarat_wareth had old-print instruction translations (secs 0,1,3,9,18,20,25) and an extra «ربی» in the Arabic → wareth sections replaced by the ERF-verbatim block (incl. Qummi commentary; شهدا stays ر.ک.); source_url 260→259; backup replaced/ziyarat_wareth.s41.json')
mset('ziyarat_hussein_mutlaqa',owner='Hark s41',addnote='s40: standalone rule — secs 26–49 (ERF 259 زیارت وارث) moved to ziyarat_wareth, replaced by one ر.ک. line; stale item note «جای‌نگهدار — محتوا بعداً…» cleared (content is complete ERF 253–258); backup replaced/ziyarat_hussein_mutlaqa.s41.json')
print('ok',len(W['sections']),len(M['sections']))
