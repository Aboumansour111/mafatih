from kit import *
import json,copy
L=load()
M=[('dua_awza_doshanbe','tg_MahdiMedia5_343'),('dua_awza_seshanbe','tg_MahdiMedia5_391'),('tg_MahdiMedia5_34419','tg_MahdiMedia5_106'),('tg_MahdiMedia5_985','tg_MahdiMedia5_158')]
H1='به روایت المصباح کفعمی'; H2='به روایت بحار الانوار (علامه مجلسی)'
for k,x in M:
    fk,K=L[k]; fx,X=L[x]
    json.dump({'file':fk,'item':K},open(R+f'/docs/audit/replaced/{k}.s42d.json','w'),ensure_ascii=False,indent=2)
    json.dump({'file':fx,'item':X},open(R+f'/docs/audit/deleted/{x}.json','w'),ensure_ascii=False,indent=2)
    ks=list(K['sections']); xs=list(X['sections'])
    if ns(ks[0].get('arabic','')).startswith('عوذه یوم'): ks=ks[1:]   # drop post title line
    if ns(xs[0].get('arabic','')).startswith('عوذه یوم'): xs=xs[1:]
    K['sections']=[{'arabic':'','translation':H1}]+ks+[{'arabic':'','translation':H2}]+xs
    src2=X.get('source_url') or ('https://'+X.get('telegram_link',''))
    K['note']=((K.get('note') or '')+' ' if K.get('note') else '')+f'دو روایت در یک آیتم: روایت دوم (بحار الانوار) از {src2}.'
    del L[x]
    mset(k,status='fixed',owner='Hark s42',addnote=f's42d: merged with {x} (owner 2026-12-06 «هر دو رو یکی کن، بالاش تگ ب روایت فلان»): section headers «{H1}» / «{H2}»; post title line dropped; old item in replaced/{k}.s42d.json')
    mset(x,status='deleted',owner='Hark s42',addnote=f's42d: merged verbatim into {k} under «{H2}» (owner-approved 2026-12-06); JSON in deleted/')
save(L); print('ok')
