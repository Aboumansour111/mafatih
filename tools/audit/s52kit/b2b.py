"""s52 batch 2b — parser clean-up in the rebuilt khawas_surahs (text unchanged): a translation that is only the punctuation printed between two verses («،» / «.») goes back onto the end of its Arabic (as k49.fix_pairs (a) does; no other item has such a section)."""
import sys,re; sys.path.insert(0,'/workspace/work/mafatih-audit/tools/audit/s50kit')
from k50 import *
L=load(); S=L['khawas_surahs'][1]['sections']; ks=[]
for k,s in enumerate(S):
    if s['arabic'] and s['translation'] and re.fullmatch(r'[\s\.\،,:؛]+',s['translation']):
        s['arabic']=s['arabic']+s['translation'].strip(); s['translation']=''; ks.append(k)
print(ks); assert len(ks)==11
mset('khawas_surahs',addnote=f's52: parser clean-up, text unchanged: punctuation-only «translation» between consecutive verses moved back onto the end of the verse\'s Arabic in secs {",".join(map(str,ks))} (the Persian of those verse groups follows the last verse, as on erfan)')
save(L)
