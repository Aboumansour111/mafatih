# RECHECK s45 — owner decisions 1الف / 2الف / 3ب (2026-12-06)

## 1. amal_ch_275 — DELETED (owner-approved)
Mistitled «نافله نماز صبح»; all 9 sections contained in tg_MAFATIH10313_460 «اعمال روز جمعه» (only heading, tatweel, channel signature differ). No references. Backup `deleted/amal_ch_275.json`. Commit c15de37.

## 2. mulhaq_ar_kursi — «ر.ک.» (owner option الف)
sec2–45 («تکمیل از مفاتیح الجنان») was a misaligned copy of khawas_surahs sec0–33 (same old-print text; footnote translations had landed under the wrong Arabic). Replaced by one note «ر.ک. خواص بعضی سوره و آیات و غیره». Every piece checked contained in khawas_surahs or sibling items, except 4 footnote translations, which were moved verbatim into khawas_surahs after their Arabic (sec5, sec7, sec27, sec29). No new items needed: pages 544/548/550/555/732–738 are all inside khawas_surahs. sec0–1 (Telegram Ayat al-Kursi) unchanged. Backups `replaced/mulhaq_ar_kursi.s45.json`, `replaced/khawas_surahs.s45.json`. Commits 3457495 (backups only — data step had aborted), a8477a2 (data).

## 3. AI translations — re-split by source fragments (owner option ب)
- dua_makarim: sections 2–42 → 30 fragments of erfan.ir/farsi/sahifeh20/10011 (Ansarian). Arabic letter-identical to Telegram (only a space added after «.» where words were joined). Heading translation from erfan. sec0 (Ahmad al-Hasan quote) still AI — no source.
- dua_meraj: 33 → 37 sections per the item source erfan.ir/farsi/97298.html; Arabic letter-identical; translation from that page; top-level `translation` field rebuilt from sections; `ترجمه_ماشینی` flag removed.
- Backup `replaced/s45_resplit_makarim_meraj.json`. Commit d756c88.
- Remaining ai_source_avail candidates checked (adab_namaz 26, amal_rajab_ruz1 20, amal_268 49, amal_223 10, mulhaq_c644 30, amal_169 28, amal_145 5, amal_046 28, amal_196 38, amal_201 1): the app text already equals erfan or erfan has no translation for the line → no change.
- Remaining ai_no_source sections are (a) Telegram/Sahifa-Mahdawiya texts with no published Persian translation (e.g. dua_ch_049 «دعای قاف»: only Arabic found online, ahlolbait.com/content/11809), or (b) short inline Arabic quotes inside Persian prose that erfan does not translate. Left as is.
