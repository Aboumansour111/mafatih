from kit import *
import copy
L=load(); it=L['ziyarat_wareth'][1]
t,x=erf_text(259); i=x.find('پایان سخن میرزا'); j=x.find('\n',i)
secs=erf_sections(x[j+1:])
for s in secs: s['translation']=s['translation'].replace('» .','».').replace('\n.','.')
assert 'پایان سخن میرزا حسین نوری' in it['sections'][-1]['translation']
backup('ziyarat_wareth',copy.deepcopy(it),'s39')
it['sections']+=secs
save(L)
mset('ziyarat_wareth',status='fixed',owner='Hark s40',addnote='s39 Q3-8: decision B — Qummi\'s commentary from ERF 259 after «پایان سخن میرزا حسین نوری» (این فقیر گوید… والله العاصم, incl. دعای غریق hadith) appended verbatim as 5 sections — owner-approved 2026-12-06 10:10 (Q3); backup replaced/ziyarat_wareth.s40.json')
print(secs[-1]['translation'][:600])
# does دعای غریق exist elsewhere?
for k,(f,o) in L.items():
    if k!='ziyarat_wareth' and any('مُقَلِّبَ الْقُلُوبِ ثَبِّتْ' in (s.get('arabic') or '') or 'مُقَلِّبَ القُلُوبِ ثَبِّتْ' in (s.get('arabic') or '') or 'دعای غریق' in o['title'] for s in o['sections']): print('ALSO',k,o['title'])
