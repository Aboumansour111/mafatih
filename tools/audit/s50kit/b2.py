from k50 import *
import json
OWN='owner answer to QUESTIONS_s49'
TS='(2026-12-07 12:00)'
def rb(L,i,n,why,q,tag='s50'):
    t,S=build(n); f,it=L[i]; backup(i,it,tag); old=len(it['sections'])
    it['sections']=S; it['source_url']=f'https://erfan.ir/mafatih{n}/'; it['erfan_id']=str(n)
    it.pop('note',None); it['status']='کامل — ترجمه انصاریان از عرفان'; it.pop('ترجمه_ماشینی',None)
    mset(i,source_url=f'https://erfan.ir/mafatih{n}/',translation='present',addnote=f'{tag}: {q}: {why} → rebuilt verbatim from the whole ERF {n} «{t}» ({old} → {len(S)} sections); backup docs/audit/replaced/{i}.{tag}.json')
    return it,S
if __name__=='__main__':
    L=load()
    # Q1 = الف
    it,S=rb(L,'ziyarat_jamie_other',320,'older print of ERF 320 with a closing book paragraph not on that page',f'{OWN} Q1 = الف {TS}')
    it['sections']=S+[note('ر.ک. «زیارت امین‌الله».'),note('ر.ک. «زیارت رجبیه (الحمدلله الذی اشهدنا)» در اعمال ماه رجب.')]
    mset('ziyarat_jamie_other',addnote='s50: the book paragraph «زیارت چهارم: … امین اللّه … / زیارت پنجم: … در اعمال رجب» replaced by two «ر.ک.» lines → ziyarat_aminullah, amal_006 (owner Q1 = الف)')
    # Q2 = الف
    f,it=L['amal_230']; backup('amal_230',it,'s50ref'); oldn=len(it['sections']); oldt=it['title']
    ts={k:L[k][1]['title'] for k in ['taqibat_zuhr','taqibat_asr','taqibat_maghrib','taqibat_isha','taqibat_subh']}
    it['sections']=[note(f'ر.ک. «{v}» (در بخش ادعیه / روزانه).') for v in ts.values()]
    it['title']='تعقیبات نمازهای پنج‌گانه'; it['status']='ارجاع — متن کامل در taqibat_zuhr/asr/maghrib/isha/subh'; it.pop('note',None); it.pop('ترجمه_ماشینی',None)
    mset('amal_230',title=it['title'],addnote=f's50: {OWN} Q2 = الف {TS}: Telegram (MahdiMedia5) copy of the taqibat of all five prayers ({oldn} sections, one Arabic/translation block shifted), every text also verbatim in the five erfan taqibat_* items → now a guide item of five «ر.ک.» lines (taqibat_zuhr, taqibat_asr, taqibat_maghrib, taqibat_isha, taqibat_subh); title «{oldt}» → «{it["title"]}»; old note (ر.ک. «دعاهای زمان طلوع و غروب آفتاب») dropped with the text; backup docs/audit/replaced/amal_230.s50ref.json')
    # Q3 = ب
    it,S=rb(L,'amal_224',914,'mixed item (instructions from ERF 914, translations from no allowed source)',f'{OWN} Q3 = ب {TS}')
    assert ns(S[3]['arabic']).startswith(ns('يَا مُقَلِّبَ')) and S[3]['arabic'].endswith('...') and S[3]['translation']=='کذا فی زاد المعاد.' and not S[4]['arabic']
    tg=json.load(open('/tmp/tg_MAFATIH10313_338.json'))['text']
    ln=[l for l in tg.split('\n') if ns(l).startswith('یا مقلب')]; assert len(ln)==1; full=re.sub(r'\s+',' ',ln[0].replace('•••','')).strip()
    p=S[4]['translation'].split('\n'); assert p[0].startswith('ای دگرگون') and p[1].startswith('چنانچه')
    S[3]={'arabic':full,'translation':p[0]}
    S[4]=note('\n'.join(['کذا فی زاد المعاد.']+p[1:]))
    it['sections']=S
    mset('amal_224',addnote='s50: (Q3 = ب) Arabic of the second dhikr written in full verbatim from Telegram MAFATIH10313/338 (ERF 914 has «يَا مُقَلِّبَ … يَا مُحَوِّلَ...» abbreviated; spacing normalised); its ERF translation kept as on the page (abbreviated «ای برگرداننده...»); the page\'s «کذا فی زاد المعاد.» / «چنانچه در زادالمعاد آمده.» moved into the closing note so the translation sits under its Arabic (text unchanged); source copy docs/audit/sources/tg_MAFATIH10313_338.html')
    save(L)
    for i in ['ziyarat_jamie_other','amal_230','amal_224']: show(i,120)
