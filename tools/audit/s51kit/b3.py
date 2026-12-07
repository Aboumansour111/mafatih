import sys,re; sys.path.insert(0,'/workspace/work/mafatih-audit/tools/audit/s50kit')
from k50 import *
L=load(); P=re.compile(r'(\S)\s+N\s*\(')
for i in 'dafn_mayyit amal_140 talqin_mayyit dua_li_mayyit mulhaq_dua_faraj_afat amal_salat_ghafila kafan_mayyit mulhaq_navishta_mayyit'.split():
    it=L[i][1]; ks=[]
    for k,s in enumerate(it['sections']):
        t=s.get('translation') or ''; u=P.sub(r'\1 (',t)
        if u!=t: s['translation']=u; ks.append(k)
    assert len(ks)==1,(i,ks)
    mset(i,addnote=f's51: stray scraper marker «N» before the parenthesised instruction in sec {ks[0]} removed (not on the ERF page); text otherwise unchanged')
save(L)
