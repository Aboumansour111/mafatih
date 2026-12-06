from kit import *
import copy
L=load()
T=L['tg_MahdiMedia5_35716'][1]; G=L['tg_MahdiMedia5_3758'][1]; E=L['amal_049'][1]
for i,o in [('tg_MahdiMedia5_35716',T),('tg_MahdiMedia5_3758',G),('amal_049',E)]: backup(i,copy.deepcopy(o))
TS=T['sections']
a16=TS[16]['arabic']; q=a16.index(':"')
intro_ar=a16[:q+1].strip(); dua16=a16[q+2:].strip()
f16=TS[16]['translation']; qf=f16.index('«'); intro_fa=f16[:qf].strip()
part1=dua16+' '+TS[17]['arabic'].strip()+' '+TS[18]['arabic'].strip()
a20=TS[20]['arabic'].strip(); assert a20.endswith('".'); a20=a20[:-2].rstrip()+'.' if False else a20[:-2].rstrip()
part2=TS[19]['arabic'].strip()+' '+a20
# amal_049 <- post 35716 dua Arabic, Ansarian translation kept
assert ns(E['sections'][1]['arabic']).startswith('اللهم بحق لیلتنا') and ns(E['sections'][2]['arabic']).startswith('اللهم فصل علی خاتمهم')
E['sections'][1]['arabic']=part1; E['sections'][2]['arabic']=part2
E['telegram_link']='https://t.me/MahdiMedia5/35716'
E['note']=((E.get('note') or '')+' متن عربی دعا کلمه‌به‌کلمه از پست تلگرام MahdiMedia5/35716؛ ترجمه انصاریان (عرفان).').strip()
P=ns(tgtext('MahdiMedia5',35716)).split(); w=arw(E,[1,2]); s=' '.join(P); assert ' '.join(w) in s, 'not contiguous in post'
ref=' ر.ک. «زیارت امام زمان در شب نیمه شعبان» (آیتم جداگانه).'
TS[16]={'arabic':intro_ar,'translation':intro_fa+ref}
T['sections']=TS[:17]
GS=G['sections']; assert ns(GS[9]['arabic']).startswith('ان یدعو') and ns(GS[15]['arabic'])==ns('مفاتيح الجنان') and ns(GS[10]['arabic']).startswith('اللهم بحق لیلتنا')
GS[9]['translation']=GS[9]['translation'].rstrip()+ref
G['sections']=GS[:10]+[GS[15]]
save(L)
mset('amal_049',status='fixed',owner='Hark s35',addnote='s35: tgconf with tg_MahdiMedia5_3758/35716 — ERF 105 Arabic differs from the channel posts (posts lack «هذه» after «ليلتنا», other readings) → Telegram rule: Arabic = newest post MahdiMedia5/35716 (2026-02-02) word-for-word; posts are Arabic-only so Ansarian translation kept; backup replaced/amal_049.s35.json')
mset('tg_MahdiMedia5_35716',owner='Hark s35',addnote='s35: standalone-dua rule — Mahdi-ziyarah dua (sections 16 tail–20) removed, intro «أن يدعو…» kept with «ر.ک.» to amal_049 (now = this post\'s dua text); backup replaced/tg_MahdiMedia5_35716.s35.json. Not a repost of tg_MahdiMedia5_3758: different intro/list texts (both kept)')
mset('tg_MahdiMedia5_3758',owner='Hark s35',addnote='s35: standalone-dua rule — Mahdi-ziyarah dua (sections 10–14) removed, intro kept with «ر.ک.» to amal_049; this 2023 post\'s dua lacked «عن» in «المستور عن عوالمهم» (only reading difference vs 35716); backup replaced/tg_MahdiMedia5_3758.s35.json')
print('ok')
