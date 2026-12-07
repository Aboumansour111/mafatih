from k50 import *
import sys
L=load()
def full(secs): return ns(' '.join((s.get('arabic') or '')+' '+(s.get('translation') or '') for s in secs)).split()
for a in sys.argv[1:]:
    i,n=a.split(':'); it=L[i][1]; t,S=build(int(n))
    print('=====',i,it['title'],'| ERF',n,t,len(it['sections']),'->',len(S),check(S))
    wdiff(full(it['sections']),full(S),ctx=3,mx=25)
