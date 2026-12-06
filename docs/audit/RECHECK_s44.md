# s44 — remaining handoff items (2026-12-06)

## Item: dua_ch_044 «دعای دکتر علاء سالم»
- Owner: no need to find text; stays deleted (already deleted in s42e, backup deleted/dua_ch_044.json).
- Note: a separate live item `tg_MAFATIH10313_665` has the same title with its own text (t.me/MAFATIH10313/665, «اللهم أكثر سواد الحق…»). Kept — no deletion without explicit owner approval. Question open to owner.

## Item: night-prayer duplicate groups — NOT duplicates (keep all)
- (tg_1472 شب ۱۱ شعبان, tg_1518 شب ۲۲ شعبان) Jaccard 0.64
- (tg_1475 شب ۱۲ شعبان, tg_1530 شب ۲۵ شعبان, tg_1549 شب ۲۹ شعبان) 0.63–0.73
- (tg_1522 شب ۲۳ شعبان, tg_1641 شب ۱۴ رمضان, tg_1669 شب ۱۹ رمضان) 0.64–0.75
- Different nights, different rak'a counts and narrators; overlap is only the shared surah text. Deletion rule not met.

## Item: no-delete checks
- amal_ch_281 / 289 / 295: different titles and content (Jaccard 0.36–0.40) → keep.
- amal_199 / tg_2931: different content (Erfan نحسی صفر vs TG daily dhikr), 0.52 → keep.
- **amal_ch_275 «نافله نماز صبح» vs tg_MAFATIH10313_460 «اعمال روز جمعه»**: amal_ch_275 is MISTITLED (its text is Friday a'mal) and is fully contained in tg_460 (only differences: «نزدیکتر»/«نزدیک‌تر» spacing and channel signature). Meets deletion rule → **deletion candidate, awaiting owner approval**. No references found outside its own record.

## Item: AI translations (ترجمه_ماشینی)
- 78 items flagged, 717 sections with both Arabic and translation (details: RECHECK_s44.csv).
- already_source 358: translation already appears verbatim (bigram containment ≥85%) in Erfan/TG/Yamani → no change.
- ai_source_avail 49: Arabic matched a source (≥95%). Hand-reviewed: most auto-extracted candidates were wrong (instructions, signatures, verse numbers, neighbouring text). Applied 2 clean replacements (adab_namaz#17 ← erfan.ir/mafatih20, mulhaq_namaz_hajat_jome#3 ← erfan.ir/mafatih879), backup replaced/s44_ai_translations.json. Several were already source-identical (amal_196#38, mulhaq_c644#30, amal_169#28, amal_268#49, adab_namaz#26).
- ai_no_source 310: no Persian source found in cache → left as is.
- **Finding: `mulhaq_ar_kursi` sections are misaligned** (translations shifted onto wrong Arabic, e.g. sec4, 9, 11, 13, 19, 20; status «ردفلگ — منبع غیرعرفان»). Needs manual restructuring from erfan.ir pages 732/539/541/737 + TG 1545/495. Not done.

## s44b — follow-up findings (no data change)
- `mulhaq_ar_kursi` sec2–45 («تکمیل از مفاتیح الجنان») is erfan.ir/mafatih534–558 + 731–738 scrambled. 22 of those pages already exist as separate items (mulhaq_khawas_musabbihat 534, mulhaq_khawas_qadr_tawhid_kursi 535, mulhaq_d640/mulhaq_khawas_tawhid_100 536, mulhaq_d636 537, mulhaq_safe_burn_drown 538, mulhaq_d638 539, mulhaq_safe_beasts 540, mulhaq_lost_find 541, mulhaq_safe_thief 542, mulhaq_fazilat_zalzala 543, mulhaq_d642 545, mulhaq_dream_matlab 546, dua_qabl_nawm 547, mulhaq_dua_motalea 549, mulhaq_tangi_nafas 551, mulhaq_d644 552, mulhaq_dua_bala 553, mulhaq_pesar_haml 554, mulhaq_d646 556, mulhaq_dua_khatna 557, mulhaq_d648 558, khawas_hamd_tawhid 731). Pages without own item: 544, 548, 550, 555, 732–738. Options for owner: (a) replace sec2–45 by «ر.ک.» notes + new items for the missing pages; (b) rebuild sec2–45 in place from erfan pages.
- AI translations with an online source (e.g. dua_makarim ← erfan.ir/farsi/sahifeh20/10011, 30 fragments): item sections (43, Arabic verbatim from TG) do not align with erfan's fragments, so translation-only replacement would need re-splitting sections. Owner decision needed.
