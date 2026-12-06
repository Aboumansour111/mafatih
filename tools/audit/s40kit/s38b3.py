from kit import *
import copy
L=load();it=L['mulhaq_c644'][1];S=it['sections']
assert S[28]['translation'].startswith('یعنی:') and not S[28].get('arabic') and 'عاریه‌داران' in S[27]['translation']
backup('mulhaq_c644',copy.deepcopy(it),'s38')
S[27]['translation']=S[28]['translation']; del S[28]
assert it['ترجمه_ماشینی'] is True
save(L)
mset('mulhaq_c644',owner='Hark s40',addnote='s40: flag checked vs ERF 493 — only two Arabic lines lack an Ansarian translation in ERF: «لاتجعلني من المعارين…» (ERF gives only the «یعنی:» gloss → the extra AI line removed, gloss now its translation, = ERF) and «آمین رب العالمین» (no ERF translation; AI line «آمین، ای پروردگار جهانیان» kept) → ترجمه_ماشینی: true stays correct (one AI line); backup replaced/mulhaq_c644.s40.json')
