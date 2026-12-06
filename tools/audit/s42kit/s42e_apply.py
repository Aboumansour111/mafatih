from kit import *
import json
L=load()
def bk(i,kind):
    f,I=L[i]; d='deleted' if kind=='del' else 'replaced'
    json.dump({'file':f,'item':I},open(R+f'/docs/audit/{d}/{i}'+('' if kind=='del' else '.s42e')+'.json','w'),ensure_ascii=False,indent=2)
O='owner 2026-12-06 13:32'
# 1 amal_136: du'a part -> ref to amal_137
bk('amal_136','rep'); I=L['amal_136'][1]
I['sections']=I['sections'][:2]+[{'arabic':'','translation':'چون در این روز بیشتر مردم قرآن را ختم می‌کنند، شایسته است پس از ختم قرآن دعای ختم قرآن خوانده شود (ر.ک. «دعای ختم قرآن»).'}]
mset('amal_136',status='fixed',owner='Hark s42',addnote=f's42e Q1 ({O} «الف»): du\'a of Quran completion (=amal_137) removed, «ر.ک. دعای ختم قرآن» added; old in replaced/amal_136.s42e.json')
J=L['amal_137'][1]; J['sections'][1]['translation']=J['sections'][1]['translation'].replace('هیچ نیرو توان','هیچ نیرو و توان')
mset('amal_137',status='fixed',owner='Hark s42',addnote='s42e: «نیرو و توان» per ERF; now the standalone item referenced from amal_136')
# 2 804: takbir text -> ref to 803
bk('tg_MAFATIH10313_804','rep'); I=L['tg_MAFATIH10313_804'][1]
I['sections'][1]={'arabic':'','translation':'متن تکبیر: ر.ک. «ذکر ایام عید قربان».'}
mset('tg_MAFATIH10313_804',status='fixed',owner='Hark s42',addnote=f's42e Q2 ({O} «الف»): takbir text (=tg_MAFATIH10313_803) replaced by «ر.ک.»; old in replaced/')
# 4,5,6 deletions
for x,k,why in [('dua_ch_044','namaz_jafar_tayyar','Q4: mistitled «دعای دکتر علاء سالم», text = نماز جعفر طیار'),
                ('dua_hirz_amir','hirz_ayn','Q5: content is the چشم‌زخم page (ERF 477) minus one line; the real حرز امیرالمؤمنین for وسعت رزق exists as tg_MahdiMedia5_5841/303/1091'),
                ('ph_دعای_تحصنت','dua_tahsin','Q6: same du\'a, Telegram copy kept; intro line moved to dua_tahsin')]:
    bk(x,'del'); del L[x]
    mset(x,status='deleted',owner='Hark s42',addnote=f's42e {why}; keeper {k}; owner-approved ({O}); JSON in deleted/')
T=L['dua_tahsin'][1]; T['sections']=[{'arabic':'','translation':'دعای توصیه شده امام مهدی (ع)'}]+T['sections']
mset('dua_tahsin',status='fixed',owner='Hark s42',addnote='s42e Q6: intro «دعای توصیه شده امام مهدی (ع)» added verbatim from ph_دعای_تحصنت (yamani13)')
save(L); print('ok')
