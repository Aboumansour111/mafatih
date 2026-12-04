"""Build docs/audit/manifest.csv from the app JSON files (status=pending).
Keeps owner/notes of rows that already exist. Usage: python3 tools/audit/build_manifest.py"""
import csv, os
from common import load_items, FILES, COLUMNS, MANIFEST

def main():
    old = {}
    if os.path.exists(MANIFEST):
        with open(MANIFEST, encoding="utf-8") as f:
            for r in csv.DictReader(f):
                old[(r["file"], r["id"])] = r
    rows = []
    for name in FILES:
        for it in load_items(name):
            key = (name, it["id"])
            r = old.get(key) or {c: "" for c in COLUMNS}
            r.update(file=name, id=it["id"], title=it.get("title", ""), category=it.get("category", ""))
            r.setdefault("status", "")
            if not r["status"]:
                r["status"] = "pending"
            rows.append({c: r.get(c, "") for c in COLUMNS})
    with open(MANIFEST, "w", encoding="utf-8", newline="") as f:
        w = csv.DictWriter(f, fieldnames=COLUMNS); w.writeheader(); w.writerows(rows)
    print("manifest rows:", len(rows))

if __name__ == "__main__":
    main()
