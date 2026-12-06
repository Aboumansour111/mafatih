from kit import *
import json
L=load();X='tg_MAFATIH10313_1572'
f,it=L[X]
json.dump({'file':f,'item':it},open(R+f'/docs/audit/deleted/{X}.json','w'),ensure_ascii=False,indent=2)
del L[X];save(L)
mset(X,status='deleted',owner='Hark s41',addnote='s41: Telegram repost merge rule — repost of post 2749 (2026-02-18; this post 1572 = 2025-03-02); 15 sections, normalized Arabic identical (only shadda/fatha order), translation differs only in numbering punctuation, commas and one phrase («تویی شنوای دانا»/«تو شنوا و دانایی», not in either raw post); nothing to merge; keeper tg_MAFATIH10313_2749; no refs. JSON in deleted/')
print('ok')
