from kit import *
def cgr(s,n=12):
    t=ns(s).replace(' ','');return set(t[i:i+n] for i in range(max(0,len(t)-n+1)))
