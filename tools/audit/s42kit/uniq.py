from kit import *
from cg import cgr
import sys
L=load();X=sys.argv[1]
U=set()
for i,(f,o) in L.items():
    if i!=X:
        for s in o['sections']: U|=cgr((s.get('arabic') or '')+' '+(s.get('translation') or ''))
A=L[X][1]
for k,s in enumerate(A['sections']):
    for fld in ('arabic','translation'):
        G=cgr(s.get(fld) or '')
        if G:
            c=len(G&U)/len(G)
            if c<0.9: print(k,fld[:2],len(G),round(c,2),(s.get(fld) or '')[:160].replace('\n',' '))
