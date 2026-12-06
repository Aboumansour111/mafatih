import sys,json,re,urllib.request,html
ch,n=sys.argv[1],int(sys.argv[2])
u=f'https://t.me/{ch}/{n}?embed=1&mode=tme'
h=urllib.request.urlopen(urllib.request.Request(u,headers={'User-Agent':'Mozilla/5.0'}),timeout=30).read().decode()
m=re.search(r'<div class="tgme_widget_message_text[^"]*"[^>]*>(.*?)</div>\s*(?:<div class="tgme_widget_message_(?:footer|reply_markup)|<div class="message_media)',h,re.S) or re.search(r'<div class="tgme_widget_message_text[^"]*"[^>]*>(.*?)</div>',h,re.S)
t=m.group(1) if m else ''
links=re.findall(r'<a href="([^"]+)"[^>]*>(.*?)</a>',t)
t=re.sub(r'<br\s*/?>','\n',t); t=html.unescape(re.sub(r'<[^>]+>','',t))
dt=re.findall(r'datetime="([^"]*)"',h)
o={'ch':ch,'n':n,'date':dt[0] if dt else '','text':t,'links':[(html.unescape(a),html.unescape(re.sub('<[^>]+>','',b))) for a,b in links]}
json.dump(o,open(f'/tmp/tg_{ch}_{n}.json','w'),ensure_ascii=False,indent=1)
print(o['date'],len(t)); print(t[:int(sys.argv[3]) if len(sys.argv)>3 else 600]); print(o['links'][:10])
