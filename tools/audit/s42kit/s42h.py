import sys,csv,json
exec(open('/workspace/work/s42/gcov.py').read().split('\nres={}')[0])
R=[x for x in csv.DictReader(open(REPO+'/docs/audit/manifest.csv',newline='')) if x['status']!='deleted' and x['match_percent'] and float(x['match_percent'])<90]
out=[]
for x in R:
    if x['id'] not in items: continue
    ar,fa=item_text(items[x['id']]); r=[]
    for txt in (ar,fa):
        a=J(tokens(txt)); cov=[0]*len(a); c={}
        for k in range(len(a)-3):
            s=G.get(tuple(a[k:k+4]))
            if s:
                for j in range(k,k+4): cov[j]=1
                for d in s: c[d]=c.get(d,0)+1
        top=sorted(c,key=c.get,reverse=True)[:4]
        r+=[round(100*sum(cov)/len(a)) if a else '',len(a),' '.join(top)]
    out.append([x['id'],x['source_code'],x['match_percent']]+r)
w=csv.writer(open(REPO+'/docs/audit/RECHECK_s42h.csv','w',newline=''),lineterminator='\r\n')
w.writerow(['id','source_code','old_match','ar_cov','ar_words','ar_top_sources','fa_cov','fa_words','fa_top_sources']); w.writerows(out)
import collections
b=collections.Counter()
for o in out:
    v=o[3] if o[4] and o[4]>=8 else o[6]
    b['>=95' if v!='' and v>=95 else '90-94' if v!='' and v>=90 else '<90']+=1
print(len(out),b)
