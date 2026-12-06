from kit import *
import copy,re
L=load()
N=L['tg_MahdiMedia5_7088'][1];A=L['tg_MahdiMedia5_1009'][1];B=L['tg_MahdiMedia5_2383'][1]
# quote identical in all three
q=ns(N['sections'][1]['arabic'])
assert ns(A['sections'][0]['arabic']).endswith(q) and ns(re.sub(r'\(1\)$','',B['sections'][1]['arabic'].strip()))==q
backup('tg_MahdiMedia5_7088',copy.deepcopy(N),'s36')
r3=copy.deepcopy(B['sections'][3]); r3['arabic']=re.sub(r'\.\(2\)$','.',r3['arabic'].strip())
b5=copy.deepcopy(B['sections'][5]); b5['arabic']=re.sub(r'^2\.','',b5['arabic']); b5['translation']=re.sub(r'^۲\.\s*','',b5['translation'])
N['sections']+= [copy.deepcopy(A['sections'][1]), copy.deepcopy(B['sections'][2]), r3, copy.deepcopy(A['sections'][2]), b5]
N['note']='بازنشرهای قدیمی‌تر t.me/MahdiMedia5/1009 (۱۴۰۱/۰۹/۲۵) و t.me/MahdiMedia5/2383 (۱۴۰۱/۱۱/۱۰) با اضافه‌هایشان در این آیتم ادغام شدند.'
for X in (A,B): json.dump(X,open(R+f"/docs/audit/deleted/{X['id']}.json",'w'),ensure_ascii=False,indent=2)
del L['tg_MahdiMedia5_1009']; del L['tg_MahdiMedia5_2383']
save(L)
mset('tg_MahdiMedia5_7088',status='fixed',owner='Hark s36',addnote='s36: Telegram-repost merge rule — posts 1009 (2022-12-16) and 2383 (2023-01-30) = same quote + additions; newest 7088 (2023-06-30) keeps; additions merged verbatim (Prophet hadith + Amali source from 1009; dua-for-Qaim line, al-Rida hadith, Bihar source from 2383; footnote numbers dropped); backup replaced/tg_MahdiMedia5_7088.s36.json')
for i in ('tg_MahdiMedia5_1009','tg_MahdiMedia5_2383'): mset(i,status='deleted',owner='Hark s36',addnote='s36: older repost of 7088 → additions merged into tg_MahdiMedia5_7088, deleted (repost merge rule); JSON at docs/audit/deleted/')
# dua_hifz_1 out of dua_ch_025
C=L['dua_ch_025'][1];H=L['dua_hifz_1'][1]['sections'];S=C['sections']
assert ns(S[7]['translation']) in ns(H[0]['translation']) and ns(S[9]['translation'])==ns(H[1]['translation']) and ns(S[9]['arabic'])==ns(H[1]['arabic'])
backup('dua_ch_025',copy.deepcopy(C),'s36')
S[7]={'arabic':'','translation':'سیزدهم: ر.ک. «دعاء للحفظ» (آیتم جداگانه).'}
del S[9]
save(L)
mset('dua_ch_025',owner='Hark s36',addnote='s36: standalone-du\'a rule — «سیزدهم» (lead-in + du\'a) = dua_hifz_1 word-for-word → removed, «ر.ک.» line; backup replaced/dua_ch_025.s36.json')
mset('dua_hifz_1',owner='Hark s36',addnote='s36: now the only copy (removed from dua_ch_025)')
