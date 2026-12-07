import sys,json,re,urllib.request,html,concurrent.futures as cf
sys.path.insert(0,'.'); from kit import ns
ch=sys.argv[1]; a,b=int(sys.argv[2]),int(sys.argv[3]); key=ns(sys.argv[4])
def get(n):
    try:
        h=urllib.request.urlopen(urllib.request.Request(f'https://t.me/{ch}/{n}?embed=1&mode=tme',headers={'User-Agent':'Mozilla/5.0'}),timeout=30).read().decode()
    except Exception as e: return n,''
    m=re.search(r'<div class="tgme_widget_message_text[^"]*"[^>]*>(.*?)</div>',h,re.S)
    t=m.group(1) if m else ''
    t=re.sub(r'<br\s*/?>','\n',t); t=html.unescape(re.sub(r'<[^>]+>','',t))
    return n,t
with cf.ThreadPoolExecutor(16) as ex:
    for n,t in ex.map(get,range(a,b)):
        if key in ns(t): print(n, t[:200].replace('\n',' / '))
