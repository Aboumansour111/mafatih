from secmap import *
import itertools
for i in sys.argv[1:]:
    m=smap(i); seq=[(n,len(list(g))) for n,g in itertools.groupby(x[1] for x in m)]
    avg=sum(x[2]*x[3] for x in m)/max(1,sum(x[3] for x in m))
    print(i,L[i][1]['title'],len(m),'wavg=%.2f'%avg,seq)
