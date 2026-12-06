from kit import *
import sys
L=load()
def cg(s): t=ns(s).replace(' ','');return set(t[i:i+12] for i in range(len(t)-11))
IT={i:cg(' '.join((z.get('arabic') or '')+' '+(z.get('translation') or '') for z in o['sections'])) for i,(f,o) in L.items()}
a,b=map(int,sys.argv[1].split('-'));focus=sys.argv[2].split(',')
for n in range(a,b+1):
    t,x=erf_text(n);G=cg(x)
    if not G: print(n,'EMPTY');continue
    r=sorted(((len(G&H)/len(G),i) for i,H in IT.items()),reverse=True)
    top=[(i,round(c,2)) for c,i in r[:3] if c>0.2]
    fc=[(i,round(len(G&IT[i])/len(G),2)) for i in focus]
    print(n,t[:45],'| top',top,'| focus',fc)
