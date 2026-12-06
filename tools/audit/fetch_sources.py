"""Download and cache source texts as plain text under docs/audit/cache/ (gitignored).
Usage: python3 tools/audit/fetch_sources.py [erfan|telegram|yamani|sahifa|all] [--limit N]
Resumable: already cached files are skipped. Output layout:
  cache/erfan/<id>.txt          erfan.ir/mafatih<id>/ (section.js_MafatidText: arabic + Ansarian translation)
  cache/telegram/<chan>.json    {post_id: text} from https://t.me/s/<chan>?before=N
  cache/yamani/<slug>.txt       yamani13.com/<slug>/ article text (index: /doa/)
  cache/sahifa/pages.json       pdftotext of the Sahifa, one string per PDF page
"""
import os, re, sys, json, time, subprocess, concurrent.futures as cf
import urllib.request
from bs4 import BeautifulSoup
from common import CACHE, FILES, load_items, REPO

UA = {"User-Agent": "Mozilla/5.0 (mafatih content audit)"}
SAHIFA_PDF = os.environ.get("SAHIFA_PDF", os.path.join(REPO, "docs/audit/sources/sahifa-mahdawiya-2026-03.pdf"))

def get(url, tries=3):
    for k in range(tries):
        try:
            with urllib.request.urlopen(urllib.request.Request(url, headers=UA), timeout=30) as r:
                return r.read().decode("utf-8", "ignore")
        except Exception as e:
            if "429" in str(e): time.sleep(5 * (k + 1))
            else: time.sleep(1 + k)
    return None

def linked_urls():
    out = []
    for name in FILES:
        for it in load_items(name):
            for k in ("source_url", "telegram_link"):
                if it.get(k): out.append(it[k])
            if it.get("erfan_id"): out.append("https://erfan.ir/mafatih%s/" % it["erfan_id"])
    return out

def text_of(nodes):
    return "\n".join(n.get_text(" ", strip=True) for n in nodes)

# ---------- erfan ----------
ERF_CLS = re.compile(r"AboutText|TranslateText|paran")
def erfan(limit=None):
    d = os.path.join(CACHE, "erfan"); os.makedirs(d, exist_ok=True)
    ids = sorted({m.group(1) for u in linked_urls() for m in [re.search(r"erfan\.ir/mafatih(\d+)", u)] if m}, key=int)
    if os.environ.get("ERF_ALL"):  # whole book, not only linked pages (to find sources for no_source rows)
        ids = sorted(set(ids) | {str(i) for i in range(1, int(os.environ.get("ERF_MAX", "1100")) + 1)}, key=int)
    todo = [i for i in ids if not os.path.exists(os.path.join(d, i + ".txt"))][:limit]
    def one(i):
        h = get("https://erfan.ir/mafatih%s/" % i)
        if h is None: return 0
        s = BeautifulSoup(h, "lxml")
        nodes = s.select("section.js_MafatidText") or [n for n in s.find_all(class_=ERF_CLS) if not n.find_parent(class_=ERF_CLS)]
        with open(os.path.join(d, i + ".txt"), "w", encoding="utf-8") as f: f.write(text_of(nodes))
        return 1
    with cf.ThreadPoolExecutor(12) as ex: n = sum(ex.map(one, todo))
    print("erfan ids:", len(ids), "fetched now:", n, "remaining:", len(todo) - n)

# ---------- telegram ----------
def tg_page(chan, before=None):
    h = get("https://t.me/s/%s" % chan + ("?before=%d" % before if before else ""))
    if h is None: return None
    s = BeautifulSoup(h, "lxml"); posts = {}
    for m in s.select("div.tgme_widget_message[data-post]"):
        pid = int(m["data-post"].split("/")[-1])
        t = m.select_one(".tgme_widget_message_text")
        posts[pid] = t.get_text("\n", strip=True) if t else ""
    return posts

def telegram(limit=None, full=("MAFATIH10313",)):
    d = os.path.join(CACHE, "telegram"); os.makedirs(d, exist_ok=True)
    want = {}
    for u in linked_urls():
        m = re.search(r"t\.me/(?:s/)?([A-Za-z0-9_]+)/(\d+)", u)
        if m: want.setdefault(m.group(1), set()).add(int(m.group(2)))
    for chan in set(want) | set(full):
        p = os.path.join(d, chan + ".json")
        posts = {int(k): v for k, v in json.load(open(p, encoding="utf-8")).items()} if os.path.exists(p) else {}
        if chan in full:  # paginate the whole channel
            first = tg_page(chan) or {}
            posts.update(first)
            top = max(first) if first else 0
            befores = list(range(top - 15, 0, -15))
        else:  # only pages around referenced posts
            befores = sorted({x + 1 for x in want[chan]})
        befores = [b for b in befores if (b - 1) not in posts and not (chan in full and any((b - k) in posts for k in range(1, 16)))][:limit]
        with cf.ThreadPoolExecutor(6) as ex:
            for r in ex.map(lambda b: tg_page(chan, b), befores):
                if r: posts.update(r)
        json.dump(posts, open(p, "w", encoding="utf-8"), ensure_ascii=False)
        miss = len([x for x in want.get(chan, ()) if x not in posts])
        print("telegram", chan, "posts cached:", len(posts), "pages fetched now:", len(befores), "referenced missing:", miss)

# ---------- yamani13 ----------
def yamani(limit=None):
    d = os.path.join(CACHE, "yamani"); os.makedirs(d, exist_ok=True)
    idx = get("https://yamani13.com/doa/") or ""
    urls = set(re.findall(r'href="(https://yamani13\.com/[^"#?/]+/)"', idx))
    urls |= {re.sub(r"[?#].*$", "", u) for u in linked_urls() if "yamani13.com" in u}
    urls = {u if u.endswith("/") else u + "/" for u in urls}
    urls = {u for u in urls if not re.search(r"/(feed|wp-json|wp-content|wp-admin|comments)/", u)}
    slug = lambda u: u.rstrip("/").split("/")[-1] or "index"
    todo = [u for u in sorted(urls) if not os.path.exists(os.path.join(d, slug(u) + ".txt"))][:limit]
    def one(u):
        h = get(u)
        if h is None: return 0
        s = BeautifulSoup(h, "lxml")
        node = s.select_one(".entry-content") or s.select_one("main") or s.body
        for bad in node.select("script,style,nav,form"): bad.decompose()
        with open(os.path.join(d, slug(u) + ".txt"), "w", encoding="utf-8") as f: f.write(u + "\n" + node.get_text("\n", strip=True))
        return 1
    with cf.ThreadPoolExecutor(8) as ex: n = sum(ex.map(one, todo))
    print("yamani urls:", len(urls), "fetched now:", n)

# ---------- sahifa ----------
def sahifa(limit=None):
    d = os.path.join(CACHE, "sahifa"); os.makedirs(d, exist_ok=True)
    out = subprocess.run(["pdftotext", "-enc", "UTF-8", SAHIFA_PDF, "-"], capture_output=True).stdout.decode("utf-8", "ignore")
    pages = out.split("\f")
    json.dump(pages, open(os.path.join(d, "pages.json"), "w", encoding="utf-8"), ensure_ascii=False)
    print("sahifa pages:", len(pages), "chars:", len(out))

if __name__ == "__main__":
    what = sys.argv[1] if len(sys.argv) > 1 else "all"
    lim = int(sys.argv[sys.argv.index("--limit") + 1]) if "--limit" in sys.argv else None
    for fn in (erfan, telegram, yamani, sahifa):
        if what in ("all", fn.__name__): fn(lim)
