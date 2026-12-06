import sys; sys.path.insert(0,"/workspace/work/mafatih-audit/tools/audit")
import os,fetch_sources as f, concurrent.futures as cf
from bs4 import BeautifulSoup
from common import CACHE
def one(i):
    p=f'{CACHE}/erfan/{i}.txt'
    if os.path.exists(p): return 0
    try: h=f.get('https://erfan.ir/mafatih%s/'%i)
    except Exception: return 0
    if not h: return 0
    s=BeautifulSoup(h,'lxml'); nodes=s.select('section.js_MafatidText') or [n for n in s.find_all(class_=f.ERF_CLS) if not n.find_parent(class_=f.ERF_CLS)]
    t=f.text_of(nodes)
    if t.strip(): open(p,'w').write(t); return 1
    return 0
with cf.ThreadPoolExecutor(16) as ex: print(sum(ex.map(one,range(1,1100))))
print(len(os.listdir(CACHE+'/erfan')))
