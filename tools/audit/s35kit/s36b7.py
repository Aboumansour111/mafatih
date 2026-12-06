from kit import *
import copy
L=load();z=L['ziyarat_shuhada_karbala'][1]['sections'];W=L['ziyarat_wareth'][1];H=L['ziyarat_hussein_mutlaqa'][1]
ref={'arabic':'','translation':'زیارت شهدا: ر.ک. «زیارت شهدای کربلا» (آیتم جداگانه).'}
assert ns(W['sections'][25]['translation'])==ns(z[1]['translation']) and 'شهدا متوجه' in W['sections'][24]['translation']
backup('ziyarat_wareth',copy.deepcopy(W),'s36'); W['sections'][24:26]=[dict(ref)]
s41=H['sections'][41]['translation']; ins='سپس از دری که پایین پای علی بن الحسین'
assert s41.count(ins)==1
h42=H['sections'][42]; tr=h42['translation']; zt=z[1]['translation']
assert tr.startswith(zt.strip()) and ns(h42['arabic'])==ns(z[1]['arabic'])
rest=tr[len(zt.strip()):].strip()
backup('ziyarat_hussein_mutlaqa',copy.deepcopy(H),'s36')
H['sections'][41]['translation']=s41[:s41.index(ins)].rstrip()
H['sections'][42:43]=[dict(ref)]+([{'arabic':'','translation':rest}] if rest else [])
save(L)
mset('ziyarat_shuhada_karbala',status='fixed',source_url='https://erfan.ir/mafatih259/',owner='Hark s36',addnote='s36b: owner (2026-12-06 09:37) chose «در بیار بذار توش»: item rebuilt as the real Karbala-martyrs ziyarat, verbatim ERF 259 (instruction + Arabic + Ansarian translation); removed from ziyarat_wareth (sec 24–25, Arabic spacing-only diff, translation identical) and ziyarat_hussein_mutlaqa (sec 42 exact + instruction tail of sec 41) with «ر.ک.» lines; old pointer lines dropped (ERF 207/208/209 are own items); backup replaced/ziyarat_shuhada_karbala.s36b.json')
mset('ziyarat_wareth',owner='Hark s36',addnote='s36: martyrs ziyarat moved to ziyarat_shuhada_karbala (ر.ک.); backup replaced/ziyarat_wareth.s36.json')
mset('ziyarat_hussein_mutlaqa',owner='Hark s36',addnote='s36: martyrs ziyarat moved to ziyarat_shuhada_karbala (ر.ک.); backup replaced/ziyarat_hussein_mutlaqa.s36.json')
print(H['sections'][41]['translation'][-80:]); print(H['sections'][42:44])
