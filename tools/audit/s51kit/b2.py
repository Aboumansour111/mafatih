import sys; sys.path.insert(0,'/workspace/work/mafatih-audit/tools/audit/s50kit')
from k50 import *
L=load(); i='taqibat_subh'; f,it=L[i]
t,S=build(8); S,_=fix_links(S)
x=S[24]['translation']; p=x.find('و این دعایى است که هر صبح'); assert p>0 and S[24]['arabic'].startswith('أَصْبَحْتُ')
lead=x[p:]; ptr=it['note']; assert ptr.startswith('ر.ک.')
S[24:25]=[note(ptr),note(lead)]
k=[j for j,s in enumerate(S) if s['translation'] in (',','،')][0]
assert S[k+1]['translation']=='.' and S[k+2]['translation'].startswith('به نام خدا')
S[k:k+3]=[{**S[k+2],'arabic':' '.join(s['arabic'].strip() for s in S[k:k+3])}]
assert not check(S), check(S)
old=it['sections']; A=itbg(it); backup(i,it,'s51'); it['sections']=S
B=itbg(it); print('old kept',round(len(A&B)/len(A),3), len(old),'->',len(S))
it['status']='کامل — ترجمه انصاریان از عرفان'; it.pop('ترجمه_ماشینی',None)
mset(i,translation='present',addnote=f's51 task2: older print of its own ERF 8 page (sections at 0.66–0.94; ~20 Arabic lines had no Persian, Ansarian translations now on ERF) → rebuilt verbatim from ERF 8 ({len(old)} → {len(S)} sections; ERF 9 «حکایت…» is already inside ERF 8). s30 owner standalone rule kept: the du\'a «أَصْبَحْتُ اللّٰهُمَّ مُعْتَصِماً…» (= dua_ch_017) not copied; its place holds the pointer «{ptr}» + the source lead-in «و این دعایى است که هر صبح و شام…»; the app-only heading «تعقیب نماز صبح به نقل از کتاب مصباح المجتهد» dropped; three Qur\'an-verse Arabic fragments with «،»/«.» as Persian joined into one section with their translation; backup replaced/taqibat_subh.s51.json')
save(L)
