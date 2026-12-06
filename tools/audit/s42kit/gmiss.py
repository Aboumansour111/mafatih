import sys
exec(open('/workspace/work/s42/gcov.py').read().split('\nres={}')[0])
for iid in sys.argv[2:]:
    ar,fa=item_text(items[iid]); a=J(tokens(ar if sys.argv[1]=='ar' else fa)); cov=[0]*len(a)
    for k in range(len(a)-3):
        if tuple(a[k:k+4]) in G:
            for j in range(k,k+4): cov[j]=1
    seg=[];cur=[]
    for w,c in zip(a,cov):
        if not c: cur.append(w)
        elif cur: seg.append(cur); cur=[]
    if cur: seg.append(cur)
    print('==',iid)
    for s in sorted(seg,key=len,reverse=True)[:8]: print(len(s),' '.join(s)[:220])
