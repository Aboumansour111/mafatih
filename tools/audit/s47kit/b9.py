import json,sys
sys.path.insert(0,'.'); from kit import *
L=load()
def delete(i,why):
    json.dump(L[i][1],open(R+f'/docs/audit/deleted/{i}.json','w'),ensure_ascii=False,indent=2)
    del L[i]; mset(i,status='deleted',addnote='s47: DELETED — '+why+'; backup docs/audit/deleted/'+i+'.json')
delete('amal_021','title «اعمال روز اول ماه رجب» but text = the NIGHT acts 1–5 of the first night of Rajab, copied from amal_020 «اعمال شب اول ماه رجب» (same ERF 88 page; whole-text bigrams 100% inside amal_020); the real day-1 page ERF 89 is amal_rajab_ruz1 «اعمال روز اول رجب» (99%); same content → one copy')
save(L); print(len(L))
