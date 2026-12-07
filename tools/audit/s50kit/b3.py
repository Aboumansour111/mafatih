from k50 import *
import json
L=load()
rebuild(L,'ziyarat_adab_hussein',247,'older print of ERF 247 (bigram coverage 0.90/0.89: book headings, «صفحه 1046» page refs, older wording and spelling; stale placeholder note)',tag='s50')
rebuild(L,'ziyarat_rasul_baeed',198,'older print of ERF 198 (sections 1–10 repeat, in older print, text that also stands verbatim in section 11; 5364 vs 3612 words; machine-translation flag)',tag='s50')
rebuild(L,'ziyarat_idhn_dukhul',192,'older print of ERF 192 (0.95/0.94: book heading, «بگوید/بگو» and other hand-edited wording, the translation of «بسم الله و بالله…» replaced by the heading «اذن دخول دیگر»)',tag='s50')
t,S=rebuild(L,'amal_223',184,'older print of ERF 184 (0.96/0.97: «اینچنین است در زاد المعاد» and «ای صاحب شکوه و بزرگواری» not on the page; machine-translation flag)',tag='s50')
it=L['amal_223'][1]; S=it['sections']
assert ns(S[5]['arabic']).startswith(ns('يَا مُقَلِّبَ')) and S[5]['arabic'].endswith('...') and S[5]['translation']=='کذا فی زاد المعاد.' and not S[6]['arabic']
tg=json.load(open('/tmp/tg_MAFATIH10313_338.json'))['text']
ln=[l for l in tg.split('\n') if ns(l).startswith('یا مقلب')]; assert len(ln)==1; full=re.sub(r'\s+',' ',ln[0].replace('•••','')).strip()
p=S[6]['translation'].split('\n'); assert p[0].startswith('ای دگرگون') and p[1].startswith('چنانچه')
S[5]={'arabic':full,'translation':p[0]}; S[6]=note('\n'.join(['کذا فی زاد المعاد.']+p[1:]))
mset('amal_223',addnote='s50: same second tahvil dhikr as amal_224 → treated like owner answer QUESTIONS_s49 Q3 = ب (12:00): its Arabic written in full verbatim from Telegram MAFATIH10313/338 (ERF has it abbreviated «يَا مُحَوِّلَ...»), ERF translation kept, «کذا فی زاد المعاد.» moved into the following note (text unchanged)')
save(L)
