from kit import *
import json
L=load()
N={'amal_014':('amal_019','s42: deleted — duplicate of amal_019: both = ERF 1011 «ثواب حج و عمره در ماه رجب» (coverage 0.94/0.97); this copy had the Persian intro + translation lumped into one field and a title («نمازی برابر با شصت حج…») not matching the content; keeper amal_019 is letter-identical to ERF 1011; same rule as s22 amal_018 (owner rule A); no refs/ر.ک. to it. JSON in deleted/'),
   'amal_159':('amal_163','s42: deleted — Q5 mislabeled: title «فضیلت و اعمال دهه اول ذی‌الحجه» but source ERF 157 = «اعمال روز اول ماه ذی الحجه»; all 6 sections are an abridged copy of amal_163 (same source, complete incl. tasbih lines and closing lines; orph 1.0); nothing unique; no refs/ر.ک. to it. JSON in deleted/')}
for X,(K,note) in N.items():
    f,it=L[X]
    json.dump({'file':f,'item':it},open(R+f'/docs/audit/deleted/{X}.json','w'),ensure_ascii=False,indent=2)
    del L[X]; mset(X,status='deleted',owner='Hark s42',addnote=note)
save(L);print('ok')
