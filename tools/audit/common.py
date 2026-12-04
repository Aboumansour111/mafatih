"""Shared helpers for the content audit (paths, normalization, shingles)."""
import os, re, json, unicodedata

REPO = os.environ.get("REPO_ROOT", os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..")))
DATA_ROOT = os.environ.get("DATA_ROOT", REPO)  # where native/ and lib/ live
DATA_DIR = os.path.join(DATA_ROOT, "native/app/src/main/assets/data")
AUDIT = os.path.join(REPO, "docs/audit")
CACHE = os.path.join(AUDIT, "cache")
MANIFEST = os.path.join(AUDIT, "manifest.csv")
FILES = ["duas", "amals", "ziyarat"]
COLUMNS = ["file", "id", "title", "category", "source_code", "source_url",
           "match_percent", "status", "translation", "owner", "notes"]

def load_items(name):
    with open(os.path.join(DATA_DIR, name + ".json"), encoding="utf-8") as f:
        return json.load(f)

_DIAC = re.compile(r"[\u0610-\u061A\u064B-\u065F\u0670\u06D6-\u06ED\u0640\u200c\u200d\u200e\u200f\u202a-\u202e\ufeff]")
_MAP = str.maketrans({"ي": "ی", "ى": "ی", "ئ": "ی", "ك": "ک", "ة": "ه", "ۀ": "ه",
                      "أ": "ا", "إ": "ا", "آ": "ا", "ٱ": "ا", "ؤ": "و", "ء": ""})
_NONWORD = re.compile(r"[^\w\s]|[\d_]")

def normalize(text):
    if not text:
        return ""
    t = unicodedata.normalize("NFKC", text)
    t = _DIAC.sub("", t).translate(_MAP)
    t = _NONWORD.sub(" ", t)
    t = re.sub(r"[A-Za-z]+", " ", t)
    return re.sub(r"\s+", " ", t).strip()

def tokens(text):
    return normalize(text).split()

def shingles(toks, n=4):
    if len(toks) < n:
        return {" ".join(toks)} if toks else set()
    return {" ".join(toks[i:i + n]) for i in range(len(toks) - n + 1)}

def item_text(it):
    ar = " ".join((s.get("arabic") or "") for s in it.get("sections", []))
    fa = " ".join((s.get("translation") or "") for s in it.get("sections", []))
    return ar, fa
