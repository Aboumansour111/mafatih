import json,sys
sys.path.insert(0,'.'); from kit import *
L=load()
def delete(i,why):
    json.dump(L[i][1],open(R+f'/docs/audit/deleted/{i}.json','w'),ensure_ascii=False,indent=2)
    del L[i]; mset(i,status='deleted',addnote='s47: DELETED — '+why+'; backup docs/audit/deleted/'+i+'.json')
delete('khawas_yasin','same chapter as amal_225 «اعمال ماه های رومی (شمسی)» (both ERF 185): this copy is an older edition of the same Ansarian text in 4 merged sections (wording variants only, e.g. «تعلیم دهم/بیاموزم», «رعاف/خوندماغ»; diff ratio 0.82, no extra content), amal_225 = current ERF 185 word-for-word (bigram cover 100%); same content → one copy')
mset('amal_225',addnote='s47: duplicate older-edition copy khawas_yasin deleted; this is the only copy of the Nisan-water chapter')
save(L); print(len(L))
