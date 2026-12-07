"""s52 batch 1 — metadata only (text unchanged): QUESTIONS_s50 Q1 = keep text (10 items), Q2 = الف (AI-label), QUESTIONS_s51 Q3 = الف (mulhaq_ar_kursi)."""
import sys; sys.path.insert(0,'/workspace/work/mafatih-audit/tools/audit/s50kit')
from k50 import *
import csv,json,re
OWN='owner answer 2026-12-07 12:53'
L=load()
Q1='dua_sayfi_saghir amal_namaz_fatima dua_dafe_tab dua_asharat salawat_zarrab munajat_zakerin ziyarat_hamza ziyarat_abdulazim ziyarat_salawat_hujaj dua_maqatel'.split()
ST1='کامل — عربی از کانال، ترجمه از عرفان'
for i in Q1:
    it=L[i][1]; old=it.get('status'); n=it.get('note') or ''; extra=''
    it['status']=ST1
    if n.startswith('جای‌نگهدار'): it.pop('note'); extra='; stale «جای‌نگهدار» note removed (part of the kept-text option)'
    mset(i,addnote=f's52: {OWN} to QUESTIONS_s50 Q1 = keep text as is (Telegram Arabic + erfan translation; Telegram rule): status «{old}» → «{ST1}»{extra}; text unchanged')
LAB='ترجمهٔ غیرمنبع (ماشینی)'
rows=list(csv.DictReader(open(M,newline='')))
Q2=[r['id'] for r in rows if r['translation']=='AI' and r['status']!='deleted' and r['source_code']!='ERF' and r['id'] not in Q1]
print('Q2',len(Q2))
def lab(i,why):
    it=L[i][1]; old=it.get('status') or ''
    base=re.sub(r'\s*—\s*ترجمه ماشینی$','',old)
    it['status']=(base+' — ' if base else '')+LAB
    mset(i,addnote=f's52: {OWN} to {why}: status «{old}» → «{it["status"]}» (Persian translation is from no allowed source); text unchanged')
for i in Q2: lab(i,'QUESTIONS_s50 Q2 = الف (label only)')
lab('mulhaq_ar_kursi','QUESTIONS_s51 Q3 = الف (treated like QUESTIONS_s50 Q2)')
mset('mulhaq_ar_kursi',source_code='TG',source_url='',addnote='s52: same answer: manifest source ERF 538 → «کانال» (TG; post headed «کانال الأعمال العبادية لمجموعة الدعوة المهدوية», no link)')
mset('dua_sayfi_saghir',addnote='s52: not given the Q2 AI label although listed AI: owner Q1 status applies; its sections\' Persian is ERF 50 (1.00 bigram cover, sec 0 intro 0.75); manifest translation column left AI pending owner (QUESTIONS_s52)')
save(L); print(len(Q2)+1,'labelled')
