from kit import *
import copy
L=load();K=L['amal_073'][1];X=L['amal_080'][1]
S=K['sections'];assert len(S)==19
kt=ns(S[17]['translation']+' '+S[18]['translation']);xt=ns(' '.join(s['translation'] for s in X['sections'][1:]))
assert arw(K,[17,18])==arw(X) and kt==xt, (kt[:80],xt[:80])
backup('amal_073',copy.deepcopy(K))
S[16]['translation']=S[16]['translation'].rstrip()+' ر.ک. «تسبیحات سحر» (آیتم جداگانه).'
K['sections']=S[:17]
save(L)
mset('amal_073',owner='Hark s35',addnote='s35: standalone-dua rule — tasbihat (sections 17–18) = amal_080 «تسبیحات سحر» word-for-word (Arabic and translation) → removed, «هشتم» line ends «ر.ک.»; backup replaced/amal_073.s35.json')
