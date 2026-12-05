"""Update docs/audit/PROGRESS.md: append a report row, refresh the status table, replace «قدم بعدی».
Usage: python3 tools/audit/progress.py "<what was done>" ["<new next-step text>"]"""
import os, sys, csv, re
from collections import Counter
sys.path.insert(0, os.path.dirname(__file__))
from common import MANIFEST, AUDIT

P = os.path.join(AUDIT, "PROGRESS.md")
FA = str.maketrans("0123456789", "۰۱۲۳۴۵۶۷۸۹")

def jdate():
    import datetime
    g = datetime.date.today()
    # Gregorian -> Jalali
    gy, gm, gd = g.year, g.month, g.day
    g_d_m = [0, 31, 59, 90, 120, 151, 181, 212, 243, 273, 304, 334]
    gy2 = gy + 1 if gm > 2 else gy
    days = 355666 + (365 * gy) + ((gy2 + 3) // 4) - ((gy2 + 99) // 100) + ((gy2 + 399) // 400) + gd + g_d_m[gm - 1]
    jy = -1595 + (33 * (days // 12053)); days %= 12053
    jy += 4 * (days // 1461); days %= 1461
    if days > 365: jy += (days - 1) // 365; days = (days - 1) % 365
    jm = 1 + days // 31 if days < 186 else 7 + (days - 186) // 30
    jd = 1 + (days % 31 if days < 186 else (days - 186) % 30)
    return ("%04d/%02d/%02d" % (jy, jm, jd)).translate(FA)

def main():
    what = sys.argv[1]; nxt = sys.argv[2] if len(sys.argv) > 2 else None
    s = open(P, encoding="utf-8").read()
    row = "| %s | Hark | %s | انجام شد |\n" % (jdate(), what)
    i = s.index("\n### آمار وضعیت"); s = s[:i].rstrip("\n") + "\n" + row + s[i:]
    c = Counter((r["file"], r["status"]) for r in csv.DictReader(open(MANIFEST, encoding="utf-8")))
    tab = ["### آمار وضعیت (به‌روز در %s)" % jdate(), "| status | duas | amals | ziyarat | جمع |", "|---|---|---|---|---|"]
    for st in ("ok", "fixed", "review", "incomplete", "no_source", "pending", "deleted"):
        v = [c[(f, st)] for f in ("duas", "amals", "ziyarat")]
        tab.append("| %s | %d | %d | %d | %d |" % (st, *v, sum(v)))
    a = s.index("### آمار وضعیت"); b = s.index("منبع انتخاب‌شده")
    s = s[:a] + "\n".join(tab) + "\n\n" + s[b:]
    if nxt:
        a = s.index("**قدم بعدی:**"); b = s.index("\n", a)
        s = s[:a] + "**قدم بعدی:** " + nxt + s[b:]
    open(P, "w", encoding="utf-8").write(s)

if __name__ == "__main__":
    main()
