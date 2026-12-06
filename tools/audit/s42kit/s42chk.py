from kit import *
from cg import cgr
L=load()
C=[['tg_MAFATIH10313_803','tg_MAFATIH10313_804'],['amal_199','tg_MAFATIH10313_2931'],['amal_054','amal_ch_312','tg_MAFATIH10313_276'],['mulhaq_b523','dua_qabl_nawm'],['amal_019','amal_014'],['amal_164','amal_159'],['amal_ch_297','tg_MAFATIH10313_538']]
def G(i):
    U=set()
    for s in L[i][1]['sections']: U|=cgr((s.get('arabic') or '')+' '+(s.get('translation') or ''))
    return U
for c in C:
    print('==',c)
    for i in c:
        if i not in L: print(' MISSING',i); continue
        f,o=L[i]; g=G(i)
        print(' ',i,f.split('/')[-2:] if '/' in f else f,'|',o.get('title'),'| secs',len(o['sections']),'| grams',len(g),'| src',(o.get('source_url') or '')[:60])
        for j in c:
            if j!=i and j in L:
                h=G(j); print('    covered by',j,round(len(g&h)/max(1,len(g)),3))
