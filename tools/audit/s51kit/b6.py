import sys; sys.path.insert(0,'/workspace/work/mafatih-audit/tools/audit/s50kit')
from k50 import *
L=load(); it=L['dua_eid_fitr'][1]; ks=[]
for k,s in enumerate(it['sections']):
    if s['arabic'].startswith('پخش صوت '): s['arabic']=s['arabic'][len('پخش صوت '):]; ks.append(k)
assert ks==[1,3],ks
mset('dua_eid_fitr',addnote='s51: erfan audio-player label «پخش صوت» removed from the start of the Arabic in sec 1 and 3 (page UI text, not book text); rest unchanged (older-print question → QUESTIONS_s51)')
save(L)
