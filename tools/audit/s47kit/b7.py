import json,sys
sys.path.insert(0,'.'); from kit import *
L=load()
i='mulhaq_x'
def delete(i,why):
    json.dump(L[i][1],open(R+f'/docs/audit/deleted/{i}.json','w'),ensure_ascii=False,indent=2)
    del L[i]; mset(i,status='deleted',addnote='s47: DELETED — '+why+'; backup docs/audit/deleted/'+i+'.json')
delete('amal_shawal','its 22 sections are acts 1–7 of the Eid al-Fitr night (ERF 148) copied from amal_140 «اعمال شب عید فطر» (same page, which has all 10 acts); the title «اعمال ماه شوال» did not match the text and nothing in it is missing from amal_140 (whole-text bigrams 100%); same content → one copy; the Shawwal list still has amal_140/141/145–148')
save(L); print(len(L))
