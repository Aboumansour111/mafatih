import json,sys,copy
sys.path.insert(0,'.'); from kit import *
L=load()
t,x=erf_text(10)
lines=[l.strip() for l in x.split('\n') if l.strip()]
k=lines.index('پخش صوت')
intro='\n'.join(lines[:k])
assert intro.startswith('آگاه باش') and intro.endswith('بخواند:')
assert lines[-3:]==['و از جمله دعاهای ویژه این دو وقت،','«دعای عشرات»','است که خواهد آمد.']
close=' '.join(lines[-3:])+'\nر.ک. «'+L['dua_asharat'][1]['title']+'» (آیتم جداگانه).'
K='dua_tulu_ghurub'; B='mulhaq_bayn_ghurub_nawm'
backup(K,L[K][1],'s47')
secs=[{'arabic':'','translation':intro}]+copy.deepcopy(L[B][1]['sections'])+[{'arabic':'','translation':close}]
L[K][1]['sections']=secs; L[K][1]['source_url']='https://erfan.ir/mafatih10/'; L[K][1]['erfan_id']='10'
json.dump(L[B][1],open(R+f'/docs/audit/deleted/{B}.json','w'),ensure_ascii=False,indent=2)
del L[B]; save(L)
mset(K,addnote='s47: two copies of ERF 10 merged into this keeper (owner-chosen title): sections rebuilt verbatim from the current ERF 10 page = intro + the 14 sections of mulhaq_bayn_ghurub_nawm (which was 100% word-for-word ERF 10) + the page\'s closing line «و از جمله دعاهای ویژه این دو وقت، «دعای عشرات» است که خواهد آمد.» + «ر.ک.» to dua_asharat; fixes the old copy\'s misalignment (Arabic «الحمد لله الذي يفعل…» had the heading «پنجم…» as translation, the ten-fold tasbih had the closing line as translation, «[صفحه177]»); backup docs/audit/replaced/dua_tulu_ghurub.s47.json')
mset(B,status='deleted',addnote='s47: DELETED — same page (ERF 10) as dua_tulu_ghurub; its sections now form the keeper; its title «اعمال مابین غروب تا خواب» did not match the text (sunrise/sunset du\'as); backup docs/audit/deleted/mulhaq_bayn_ghurub_nawm.json')
print(len(L))
