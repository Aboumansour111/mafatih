import sys,json,os
sys.path.insert(0,'.')
from common import *
ns={}; exec(open('/workspace/work/s42/s42g_seq.py').read().split('res={}')[0],ns); J=ns['J']
C=CACHE; D={}
for f in os.listdir(C+'/erfan'): D['erf'+f[:-4]]=open(C+'/erfan/'+f).read()
for f in os.listdir(C+'/yamani'): t=open(C+'/yamani/'+f).read(); D[t.split('\n')[0]]=t
for ch in ['MAFATIH10313','MahdiMedia5']:
    for k,v in json.load(open(C+f'/telegram/{ch}.json')).items(): D[ch+'/'+k]=v
N={k:' '.join(J(tokens(v))) for k,v in D.items()}
for q in sys.argv[1:]:
    qq=' '.join(J(tokens(q))); print('Q',q,[k for k,v in N.items() if qq in v][:8])
