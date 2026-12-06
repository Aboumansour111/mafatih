from kit import *
import json,copy
L=load()
def nsp(s): return ns(s).replace(' ','')
def delete(X,K,note):
    f,it=L[X]
    json.dump({'file':f,'item':it},open(R+f'/docs/audit/deleted/{X}.json','w'),ensure_ascii=False,indent=2)
    del L[X]; mset(X,status='deleted',owner='Hark s42',addnote=note)
# 1. dua_ch_042: mislabelled fragment (Q5); real «دعای حضرت یونس» = tg_MAFATIH10313_138
assert L['tg_MAFATIH10313_138'][1]['title']=='دعای حضرت یونس علیه السلام'
delete('dua_ch_042','tg_MAFATIH10313_138','s38 Q5: mislabelled «دعای حضرت یونس» — content is a mid-dua fragment («و به‌حق نامت که به آن عیسی…»), sections 0–2 exactly inside amal_167 (6–7) and mulhaq_daf_tab_ch (19–20), orphan 0; real text = tg_MAFATIH10313_138. Deleted, JSON in deleted/')
# 2. amal_078 ⊆ amal_079 (abridged copy, paraphrased translation)
a=' '.join(arw(L['amal_078'][1]));b=' '.join(arw(L['amal_079'][1]));assert a in b
delete('amal_078','amal_079','s40: duplicate of amal_079 «مختصرترین دعای سحر» (ERF) — Arabic contiguous inside keeper (keeper has the full middle «يا عدتي في كربتي…»); X only had abridged non-source translations — owner-approved 2026-12-06. JSON in deleted/')
# 3. mulhaq_c634 = mulhaq_c672 (only «لا اله/لااله» spacing); translation abridged
assert nsp(' '.join(arw(L['mulhaq_c634'][1])))==nsp(' '.join(arw(L['mulhaq_c672'][1])))
delete('mulhaq_c634','mulhaq_c672','s40: duplicate of mulhaq_c672 (same du\'a, Arabic letter-identical except spacing «لااله»; X had abridged translation, keeper full Ansarian) — owner-approved 2026-12-06. JSON in deleted/')
# 4. standalone rule: c672 inside dua_ch_025 sec 6
C=L['dua_ch_025'][1]; K=L['mulhaq_c672'][1]
assert nsp(C['sections'][6]['arabic'])==nsp(K['sections'][0]['arabic'])
backup('dua_ch_025',copy.deepcopy(C),'s38')
C['sections'][6]={'arabic':'','translation':'ر.ک. «'+K['title']+'» (آیتم جداگانه).'}
mset('dua_ch_025',owner='Hark s42',addnote='s38 standalone rule: sec 6 (= mulhaq_c672, letter-identical) → ر.ک.; backup replaced/dua_ch_025.s42.json')
# 5. mulhaq_dua_khatna (= ERF 557 verbatim, checked) inside khawas_surahs 30–31 and mulhaq_ar_kursi 42–43
X=L['mulhaq_dua_khatna'][1]; xa=nsp(X['sections'][1]['arabic'])
for Kid,k in (('khawas_surahs',31),('mulhaq_ar_kursi',43)):
    Kt=L[Kid][1]; assert nsp(Kt['sections'][k]['arabic'])==xa
    backup(Kid,copy.deepcopy(Kt),'s38')
    tr=Kt['sections'][k-1]['translation']; i=tr.index('بیست وششم:'); j=tr.index('دعا این است:')+len('دعا این است:')
    Kt['sections'][k-1]['translation']=(tr[:i]+'بیست وششم: دعای ختنه — ر.ک. «'+X['title']+'» (آیتم جداگانه).'+tr[j:]).replace('دعای ختنه\nبیست وششم','بیست وششم')
    after=Kt['sections'][k]['translation']
    if ns(after)==ns(X['sections'][1]['translation']): del Kt['sections'][k]
    else: Kt['sections'][k]={'arabic':'','translation':after}
    mset(Kid,owner='Hark s42',addnote=f's38 standalone rule: «بیست وششم» دعای ختنه (sec {k-1} intro + sec {k}) → ر.ک. mulhaq_dua_khatna (= ERF 557, letter-identical); backup replaced/{Kid}.s42.json')
    print(Kid,repr(Kt['sections'][k-1]['translation'][-300:]))
# 6. dua_sahifeh_7 (= post 78) inside amal_ch_270 (post) — remove the 🌟 block, keep Saffat verses
A=L['amal_ch_270'][1]; s=A['sections'][1]; T=s['arabic']; i=T.index('🌟'); j=T.index('بِسْمِ',i+10) if 'بِسْمِ' in T[i+10:] else None
D=L['dua_sahifeh_7'][1]
blk=T[i:j]; assert ns(blk.replace('🌟',''))==ns(D['sections'][1]['arabic']), (ns(blk)[-80:],ns(D['sections'][1]['arabic'])[-80:])
backup('amal_ch_270',copy.deepcopy(A),'s38')
A['sections'][1:2]=[{'arabic':T[:i].rstrip(),'translation':''},
                    {'arabic':'','translation':'🌟 ر.ک. «'+D['title']+'» (آیتم جداگانه).'},
                    {'arabic':T[j:],'translation':s['translation']}]
mset('amal_ch_270',owner='Hark s42',addnote='s38 standalone rule: 🌟 Sahifa du\'a 7 block (= dua_sahifeh_7 / post 78, word-identical) → ر.ک.; verses before/after kept; backup replaced/amal_ch_270.s42.json')
save(L); print('ok')
