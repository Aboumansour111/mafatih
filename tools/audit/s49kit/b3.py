from k49 import *
L=load()
B=[('dua_sabah_ali',40),('dua_joshan_saghir',49),('dua_majlis_hussein',248),('zekr_afzayesh_rizq_1',485),('dua_mujir',46),('dua_panjshanbe',16),('munajat_motavasselin',75),('mulhaq_taawidh_shaqiqa',456),('mulhaq_b587',409),('dua_rizq',529),('amal_dhu_hijja_mushtarak',890),('ziyarat_wada_aemma',251),('mulhaq_c616',478),('dua_joshane_kabir',48),('munajat_rajin',69),('dua_seshanbe',14),('munajat_raghebin',70),('taqibat_zuhr',3)]
for i,n in B:
    t,S=rebuild(L,i,n); print(i,n,len(S))
t,S=rebuild(L,'amal_201',656)
mset('amal_201',addnote='s49: the old extra section «اللّٰهُمَّ الْعَنْ آلَ أَبِی سُفْیانَ / خدایا، خاندان ابوسفیان را لعنت کن» (Arabic already quoted inside ERF 656; its Persian not from the source) is not in the rebuilt text')
t,S=rebuild(L,'dua_qabl_nawm',547)
mset('dua_qabl_nawm',addnote='s49: the tasbih «سبحان الله…» stays quoted inside the Persian as on ERF 547 (old copy had split it out with a non-source Persian translation)')
f,it=L['mulhaq_khawas_qadr_tawhid_kursi']; old=it['title']
t,S=rebuild(L,'mulhaq_khawas_qadr_tawhid_kursi',535,why='older print of ERF 535 + a one-line non-verbatim summary of the Tawhid hadith (verbatim text is in khawas_hamd_tawhid, ERF 731) and nothing on Ayat al-Kursi')
it['title']='خواص سوره قدر'
mset('mulhaq_khawas_qadr_tawhid_kursi',title=it['title'],addnote=f's49 task 3: title «{old}» → «{it["title"]}» (= ERF 535 heading; the item has nothing else)')
save(L)
# --- identical pairs created by the rebuilds: owner rule «same content → one copy», done the QUESTIONS_s48 Q1 way (other copy = one ر.ک. line)
L=load()
def toref(i,target,ttitle,where):
    f,it=L[i]; backup(i,it,'s49ref')
    it['sections']=[note(f'ر.ک. «{ttitle}»{where}.')]; it['status']=f'ارجاع — متن کامل در {target}'; it.pop('ترجمه_ماشینی',None)
    mset(i,addnote=f's49: identical to {target} (same ERF page, both verbatim after the s49 rebuild); owner rule «same content → one copy», done as in QUESTIONS_s48 Q1 = الف: now a single «ر.ک.» line (kept in its list); backup docs/audit/replaced/{i}.s49ref.json')
toref('mulhaq_khawas_qadr_tawhid_kursi','khawas_qadr','خواص سوره قدر','')
toref('mulhaq_c628','zekr_afzayesh_rizq_1','ذکر افزایش رزق و روزی',' (در بخش دعاها)')
toref('mulhaq_b501','ziyarat_niyabat','آداب زیارت به نیابت',' (در بخش زیارات)')
save(L)
