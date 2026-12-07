import sys,re,json
sys.path.insert(0,'.'); from kit import *
L=load(); out=[]
PAT=re.compile(r'(📚|منبع|کتاب\s*«|روایت شده|نقل شده|فرموده|سپس|آنگاه|مرتبه|بار\)|بخواند|بگوید|بگو:|نماز|رکعت|پرسش\s*[۰-۹0-9])')
for i,(f,it) in L.items():
    if i in ('dua_kumayl','ziyarat_ashura'): continue
    for k,s in enumerate(it['sections']):
        a=s.get('arabic') or ''; t=s.get('translation') or ''
        if not a.strip() or not t.strip(): continue
        lines=[l for l in t.split('\n') if l.strip()]
        # flag translation lines that look like instructions/citations, or translation with no Arabic-meaning (citation only)
        bad=[l for l in lines if re.match(r'\s*(📚|📖|📘|📙|\(?منبع|\[منبع)',l) or re.search(r'(بخواند|بگوید|بخوان|بگو)[:：]\s*$',l) or re.match(r'\s*(سپس|آنگاه|پس از آن|و نیز|نویسنده گوید)',l)]
        if bad: out.append((i,k,it['title'],bad[0][:160],len(lines)))
print(len(out))
json.dump(out,open('t2cand.json','w'),ensure_ascii=False,indent=1)
import collections
c=collections.Counter(re.match(r'\s*(\S+)',b).group(1) for _,_,_,b,_ in out); print(c.most_common(12))
for x in out[:40]: print(x)
