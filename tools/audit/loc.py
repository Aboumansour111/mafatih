"""Show a cached doc around a phrase (diacritics-insensitive). Usage: W=300 python3 tools/audit/loc.py <erfan id|Chan/post|path> "<phrase>" [after] [before]"""
import sys, os, re, json
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..'))
src = open('tools/audit/addsec.py', encoding='utf-8').read()
exec(src[:src.index('sp = json.load')])
# usage: loc.py <erf id|path|TG chan/post> "<phrase>" [after_chars] [before_chars]
d, ph = sys.argv[1], sys.argv[2]
aft = int(sys.argv[3]) if len(sys.argv) > 3 else 1200
bef = int(sys.argv[4]) if len(sys.argv) > 4 else 150
if re.fullmatch(r'\d+', d): t = open('docs/audit/cache/erfan/%s.txt' % d, encoding='utf-8').read()
elif '/' in d and not d.startswith('docs'):
    ch, p = d.split('/'); t = json.load(open('docs/audit/cache/telegram/%s.json' % ch, encoding='utf-8'))[p]
else: t = open(d, encoding='utf-8').read()
S, I = skel(t); q = skel(ph)[0]
k = S.find(q); n = S.count(q)
print('found', n, 'times; len', len(t))
if k >= 0:
    i = I[k]
    for p in re.split(r'(?<=[.:؛!؟»])\s+(?=\S)', t[max(0, i - bef):i + aft]): print("|", p[:int(os.environ.get("W","300"))])
