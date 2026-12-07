# پرامپت ادامهٔ کار (بعد از s44)

تو روی ممیزی محتوای اپ مفاتیح کار می‌کنی. مخزن `Aboumansour111/mafatih`، فقط شاخهٔ `content-audit`. به `main` و `app-redesign` دست نزن. PR #4 باز می‌ماند و فقط با دستور صریح مالک ادغام می‌شود. بدون دستور صریح مالک APK نساز. دسترسی به GitHub فقط با API و PAT. قبل از commit: `git config core.quotePath false` و تغییرات فایل‌های تولیدی `flutter analyze` را برگردان. بعد از هر push، ref و parent را با API چک کن.

## قوانین ثابت
- `dua_kumayl` و `ziyarat_ashura` هرگز ویرایش یا حذف نشوند.
- حذف X فقط وقتی متنش با K یکی است (عربی نرمال‌شده یکسان یا X ⊂ K) و X ترجمه/مقدمه/یادداشت/بخشی ندارد که K ندارد؛ ارجاع‌ها به K منتقل؛ پشتیبان JSON در `docs/audit/deleted/`؛ یادداشت «owner-approved». **قبل از هر حذف از مالک بپرس.**
- اختلاف عربی بین تلگرام و عرفان/مصباح: عربی و ترجمه عیناً از تلگرام.
- دعایی که فقط داخل صفحهٔ بزرگ‌تر است، آیتم مستقل با عنوان خودش می‌شود و از آیتم بزرگ حذف؛ در صورت لزوم یادداشت «ر.ک. …».
- `lib/data/*.json` و `native/app/src/main/assets/data/*.json` باید یکسان بمانند؛ JSON با `ensure_ascii=False, indent=2` و خط آخر خالی.
- `docs/audit/manifest.csv` باید ۱۹۹۰ ردیف × ۱۱ ستون بماند، CRLF.
- هرگز «ممیزی کامل شد» نگو مگر همه چیز واقعاً بررسی شده باشد.
- بعد از هر دسته: commit با پیام روشن، push، تأیید parent، گزارش کوتاه فارسی با شمارش و گزینه‌های الف/ب/ج با ⭐.
- نزدیک ۹۰٪ مصرف روزانه، دستهٔ جدید شروع نکن و پرامپت ادامه بنویس.

## وضعیت فعلی
- آخرین commitها: d91377f (s43c نماز غنیه از تلگرام)، سپس s44 (این فایل).
- گزارش‌ها: `docs/audit/RECHECK_s43b.*`، `docs/audit/RECHECK_s44.md` و `RECHECK_s44.csv`.

## کارهای باقی‌مانده
1. **منتظر تأیید مالک:** حذف `amal_ch_275` (عنوان اشتباه «نافله نماز صبح»، متن کاملاً داخل `tg_MAFATIH10313_460` اعمال روز جمعه).
2. **منتظر نظر مالک:** `tg_MAFATIH10313_665` با عنوان «دعای دکتر علاء سالم» (متن «اللهم أكثر سواد الحق…») بماند یا حذف شود؟ پیش‌فرض: بماند.
3. **بازسازی `mulhaq_ar_kursi`:** ترجمه‌ها روی عربی اشتباه جابه‌جا شده‌اند (بخش‌های ۴، ۹، ۱۱، ۱۳، ۱۹، ۲۰ و …). از erfan.ir/mafatih732، 539، 541، 737 و t.me/MAFATIH10313/1545 و 495 درست کن.
4. **ترجمه‌های ماشینی:** ۳۱۰ بخش بدون منبع فارسی در کش (فهرست در RECHECK_s44.csv با class=ai_no_source). برای هر کدام در کانال MAFATIH10313، erfan.ir و yamani13.com دوباره جستجو کن؛ اگر ترجمهٔ منبع پیدا شد عیناً جایگزین کن (پشتیبان در `docs/audit/replaced/`، یادداشت در manifest). ۴۷ مورد ai_source_avail باقی‌مانده دستی بازبینی شوند؛ استخراج خودکار قابل اعتماد نبود.
5. فقط با دستور مالک: ساخت APK جدید و ادغام PR #4.


## Update s45 (2026-12-06)
Done: amal_ch_275 deleted; mulhaq_ar_kursi → «ر.ک.» khawas_surahs; dua_makarim & dua_meraj re-split with source translations. See RECHECK_s45.md. Head after s45: see git log.
Still open: tg_MAFATIH10313_665 keep/delete (default keep); remaining AI translations have no Persian source (search again only if a new source appears); APK build and PR #4 merge only on owner order.

## Update s46 (2026-12-07)
- Branch layout changed by owner: `main` is now the Kotlin app (was Flutter). Flutter app kept on `flutter-main` (= 2c54249). Muse's wrong Flutter commits kept only on `backup/main-before-revert-1d3a584`; never reapply. Push to `main` builds the Kotlin APK (build-kotlin.yml, pre-release kotlin-build-N). Keep working on `content-audit`; move it to `main` only on owner order.
- Done: dua_ayat_baad_fariza — 26 Quran-verse sections: AI Persian replaced verbatim by Ansarian Quran translation (api.alquran.cloud edition fa.ansarian, exact verse match). Secs 0, 10 (partial verse 7:158), 30 (39:6 text variant), 45 still AI. Commit 9e97b6a.
- Finding (owner decision): tg_MAFATIH10313_147 «دعای ایام‌البیض / دعای صحیفه جبرئیل» secs 7–25 AI. A full published Persian translation exists outside our approved sources (e.g. golzarenoor.com/a3mal-ayyam-al-bayz, setare.com «دعای صحیفه جبرئیل»), from Muhaj al-Da'awat. Options: الف replace from that translation verbatim; ب keep AI ⭐ until a source in erfan/yamani13/Telegram is found.
- Still open: tg_MAFATIH10313_665 keep/delete (default keep).
- Next: same Quran-API method for other items with full-verse sections whose translation is AI (search all items, not only RECHECK_s44 rows; only exact single-verse matches).

## Update s46b–d (2026-12-07, owner orders)
- tg_MAFATIH10313_665 «دعای دکتر علاء سالم» deleted (owner). tg_MAFATIH10313_147 secs 10,11,15,19,20,21: Muhaj translation verbatim (owner الف); other secs stay AI (Telegram Arabic differs from that recension).
- Same-title cleanup (owner rule: same content → keep one; different → keep main + give the other a proper title):
  - Deleted 10 reposts whose content is contained in the keeper (list + reasons in manifest notes; backups docs/audit/deleted/). Source-citation lines of deleted items appended to keepers where they had one.
  - Retitled 82+ items (docs/audit/RETITLE_s46.csv): label = source (کانال مفاتیح یمانی / الأعمال العبادیة / مفاتیح الجنان / ملحقات / صحیفه مهدویه / یمانی ۱۳), «روایت وسائل الشیعه» / «روایت اقبال الاعمال» when the text says so, «مختصر» for a short Mafatih copy. Main famous items (e.g. dua_ahd) keep their plain title.
  - Exact duplicate titles now: 0. Items: 1,426.
- main = content-audit = b14aff7 (Kotlin build runs on push to main).
- Possible next steps (ask owner): titles that differ only by a parenthesis (e.g. «دعای شفا» vs «دعای شفا (توصیه‌شده…)») were left as is; review label wording if the owner prefers different words.

## s46v–s46y (2026-12-07)
- s46v: amal_082 — erfan «[کلیک کنید]» links replaced by «ر.ک.» lines to amal_083/084/085/086 (only page with such links: erfan 120).
- s46w: salawat_zarrab trimmed to its own chapter (secs 0–7); Fasl-5 intro moved to ziyarat_rasul_shanbe; dua_ch_001 deleted (= salawat_zarrab); tg_MAFATIH10313_724 deleted (= _2113, retitled «روزهٔ اولین و آخرین پنجشنبهٔ ماه»).
- s46x: dua_ch_045 merged into dua_ya_man_iza; ziyarat_qobur_momenin deleted (⊂ ziyarat_ahl_qubur_adab, retitled «ثواب و آداب زیارت قبور مؤمنان»).
- s46y: ziyarat_anbia trimmed to unique parts (prophets' graves, Imamzadeh Hamza, Isa hadith).
- Policy kept: legitimate sub-items (namaz_kazem ⊂ ziyarat_kazemain, ziyarat_masjid_boratha, ziyarat_masumeh, ziyarat_abdulazim, khawas_* inside larger khawas, dua_tasbih_zahra ⊂ taqibat_mushtarak) stay as separate entries for findability.
- s46z: added (owner-approved) dua_munajat_manzum_amir (erf81), ziyarat_jamia_hame_aemma (334), ziyarat_amir_mabath (230), dua_asr_ghaybat (338), amal_wada_ramadan_sadiq (332). erf108 already = amal_056 (Persian-heavy, missed by Arabic-only scan), not re-added.
- Stats after s46z: 1403 items; 140 (10%) are >=90% contained in another item (mostly sub-items of compilations); 3 pairs near-identical both ways. List: /workspace/work/dupstats.json (recompute with whole-text bigrams, not Arabic-only).

## s47 (2026-12-07)
Batches on content-audit (each verified via API): c8e96e2, 6be8745, 6c6ef52, 6768e5c, 8d6c257, a0a36d5 (+ docs commit). Items 1401 → 1395.
- Titles (task 3): Monday du'a of Amir al-Mu'minin split out of ch_دعای_امام_علی_ع_در_روز_یکشنبه into new ch_دعای_امام_علی_ع_در_روز_دوشنبه (MahdiMedia5/883+884); placeholder «دعای شب (متن کانال…)» → «دعای شب سه‌شنبه (مصباح کفعمی)»; dua_ch_022 = MAFATIH10313/566 (citations restored, link → ر.ک. dua_doshanbe); c684 title typo.
- Task 1: dua_azkar_ruzane got in-place ر.ک. pointers + restored zawal instruction; mulhaq_ch_azkar_daily deleted (corrupted copy of same post 103); dua_tulu_ghurub rebuilt verbatim from ERF 10, mulhaq_bayn_ghurub_nawm (same page, wrong title) deleted; mulhaq_b597 (⊂ adab_istiqa, wrong title/link) and mulhaq_istiqa_tasbih (= mulhaq_b595 → ERF 421) deleted; adab_istiqa link list → ر.ک.; amal_009 rebuilt from its own page ERF 798 (was amal_002 secs 25–64); amal_shawal deleted (= acts 1–7 of amal_140); khawas_yasin deleted (older-edition copy of amal_225 / ERF 185); amal_021 deleted (night acts of amal_020 under a day-1 title; day-1 = amal_rajab_ruz1, which sits in subcategory «اعمال ماهانه», not «رجب»); ziyarat_hussein_doshanbe rebuilt from ERF 35.
- Checked, no change needed (item = its own ERF page; overlaps are legit sub-pages or standalone du'as moved out with ر.ک.): amal_002/034/046/065/073/122/178, mulhaq_c680 family, mulhaq_taawidh_sahr family.
- Not done (owner decision): see docs/audit/QUESTIONS_s47.md (Ramadan daily list vs single days; task-2 samples, candidates docs/audit/T2CAND_s47.json; task-4 erfan pages, docs/audit/ERFCOV_s47.txt; chapter+sub-items; mulhaq_c644 split).
- Dup stats (whole-text word bigrams, Arabic+Persian, tools/audit/s47kit/dup.py): 1395 items, 142 (10.2%) ≥90% contained in another item; identical pairs: tg_MahdiMedia5_14540/14571 and tg_MahdiMedia5_4880/4986/5022 (different nights, same ruling «ثمان ركعات…») — kept. List: docs/audit/DUPSTATS_s47.json.
- Helpers: tools/audit/s47kit (kit.py, dup.py, secwho.py = per-section who-contains, slice.py = items whose sections are exact copies of another item's, pagecov.py N ids = coverage vs ERF page, erfcov.py, t2scan.py, tgs.py = Telegram range search). Telegram MAFATIH10313 index cache: /workspace/work/s34/maf_idx.json (posts ≤3268).

## s48 (2026-12-07)
Batches on content-audit (each verified via API): 5114688, 6d29cf4, 44e41a2, 6b788ce (+ docs commit). Items 1395 → 1392 → 1395 (3 deleted, 3 added).
- Task 1 candidates (pagecov vs own ERF page): amal_035/048/052/123/147/180/182, mulhaq_b547/c576/c636/c654 = each exactly its own ERF sub-page → kept (legit sub-items). ziyarat_ale_yasin (yamani13 version) kept.
- Deleted: mulhaq_ahkam_dafn (first 4 secs of ERF 590 cut off, title not on page; dafn_mayyit = whole 590); tg_MahdiMedia5_37366 (cut repost of Sahifa du'a 27 = _1261); tg_MahdiMedia5_9648 (⊂ _30025, later post of same 17 Rabi I list).
- Rebuilt verbatim from own ERF page (old prints / mixed pages / placeholders): ziyarat_hussein_nisf_rajab ← 267 (+ر.ک.), ziyarat_hussein_nisf_shaban ← 268 + 266 (old copy mixed 266/267/269), ziyarat_hussein_qadr 269, _eid 270, _arafa 271, ziyarat_fatima_bint_asad 203, ziyarat_arbaeen 278, ziyarat_abbas 263, ziyarat_kazem_reza_jawad_hadi 37, ziyarat_munajat_kufa ← 239 (was a partial copy of munajat shabaniyeh under the Kufa title), istighfar_subh ← 313 and retitled «زیارت امام زمان (عج) بعد از نماز صبح».
- Item links fixed (manifest already right): amal_076 → yamani13.com/sahar (erfan_id 115), amal_namaz_hussein/namaz_hussein → ERF 998, ziyarat_imam_reza → 294.
- Owner answers to QUESTIONS_s47 (11:22): Q1 ج (no change), Q3 الف done (new ziyarat_dua_baad_ziyarat_aemma ERF 321, ziyarat_dua_baad_namaz_jawad 999, mulhaq_istiqa_quran 559; ziyarat_fazilat_amir ← whole 210; mulhaq_b533 ← whole 361), Q4 الف, Q5 الف recorded; Q2 still pending (do not act).
- Kit: tools/audit/s48kit/k48.py — erf_sections2 (Quran ﴿…﴾ lines joined to their own Arabic/Persian line), erf_sections3 (+ Arabic dhikr lines written with Persian ی counted as Arabic: harakat/letters > 0.45, not «quoted»), delete(); cov48.py (item vs its linked ERF page), scan2.py (items vs manifest ERF page; placeholders), best.py (best ERF page for an item; all pages 1–1049 cached in /tmp/erf*.html, re-fetch if /tmp is empty).
- Dup stats (dup.py): 1395 items, 147 (10.5%) ≥90% inside another; rise from 142 is because rebuilt sub-items now match their chapter exactly. Identical pairs: amal_171 = ziyarat_hussein_arafa (both ERF 271, owner question), tg_MahdiMedia5_4880/5022, 14540/14571 (kept). docs/audit/DUPSTATS_s48.json.
- Open: docs/audit/QUESTIONS_s48.md; old-print list docs/audit/OLDPRINT_s48.txt (44 items 70–90% match to their ERF page).
- s48 task 2 (owner Q2 = الف, 11:31): tools/audit/s48kit/t2.py moved trailing source lines and trailing instruction sentences out of the translation field into a new empty-Arabic section right after (80 items, 126 sections; text unchanged, verified). 247 ambiguous candidates skipped → docs/audit/T2SKIP_s48.json. Not yet done: completing missing real translations from erfan (e.g. amal_230 s11).

## s49 (2026-12-07)
Batches on content-audit (each verified via API): 56713c6, a9a57f4, 142271a, 5302768, ae36159, 313a599 (+ docs commit). Items 1395 → 1397 (+ziyarat_wada_hame_aemma ERF 336, +ziyarat_wada_askariyain ERF 981).
- Owner answers to QUESTIONS_s48 (11:44): all الف, done. Q1 amal_171 → one «ر.ک.» line to ziyarat_hussein_arafa; Q2 amal_rajab_ruz1 → subcategory «رجب»; Q3 new ziyarat_wada_hame_aemma (ERF 336) and the link line in ziyarat_dua_baad_ziyarat_aemma → «تا آخر [ر.ک. «زیارت وداع همه ائمه (ع)»].»; Q4 43 of the 44 OLDPRINT items rebuilt verbatim from their own ERF page (amal_namaz_hussein = ERF 604 + its linked du'a ERF 998; mulhaq_khawas_qadr_tawhid_kursi retitled «خواص سوره قدر»); ziyarat_jamie_other held back (QUESTIONS_s49 Q1); Q5 dua_ch_032 retitled «دعای پیامبر (ص) برای امور دشوار (و حرز حضرت فاطمه — ر.ک.)», link → ERF 708.
- Identical pairs created by the rebuilds handled the Q1 way (other copy = one «ر.ک.» line, backups replaced/*.s49ref.json): mulhaq_khawas_qadr_tawhid_kursi→khawas_qadr, mulhaq_c628→zekr_afzayesh_rizq_1, mulhaq_b501→ziyarat_niyabat, namaz_hussein→amal_namaz_hussein.
- Task 1: mulhaq_c650 ← ERF 496 (was cut + paraphrased), mulhaq_d638 ← ERF 539; ziyarat_sayyid_muhammad ← ERF 308 (Askariyyin farewell split out → ziyarat_wada_askariyain); azkar_masa ← ERF 29 up to the Samat line, retitled «اعمال عصر جمعه» (no real translations before). Links fixed: azkar_masa 29, dua_eid_fitr 148, namaz_mahdi 442, ziyarat_sayyid_muhammad 308, amal_066 yamani13.com/eftar. Checked and kept: khawas_surahs, khawas_hamd_tawhid (stale placeholder note removed), mulhaq_safe_thief (owner s39), amal_136 (owner s42e), mulhaq_b513, amal_laylat_nisf_month (sub-part), tg_MAFATIH10313_1452/1565 (Telegram text). Open: amal_230, amal_224 (QUESTIONS_s49 Q2, Q3).
- Task 2 (T2SKIP_s48): tools/audit/s49kit/t2b.py — in 15 erfan items (29 sections) instruction text glued after the real translation was moved into the next empty-Arabic section exactly where the ERF page splits it. t2a.py/t2c.py classify the rest: 172 of the 247 are non-erfan (Telegram / yamani13) items — no erfan translation to take; the remaining erfan ones are page-inherent (the page itself has no translation there) or parser-pairing differences → leave.
- Kit: tools/audit/s49kit/k49.py — fix_pairs() (stray «.» after ﴾ and «(…)» instructions), build(n), check(S), rebuild(L,i,n). b1–b6.py are the batch scripts.
- Dup stats (dup.py): 1397 items, 151 (10.8%) ≥90% inside another (mostly chapter sub-items; ر.ک. items are tiny so no longer count). Mutual identical: tg_MahdiMedia5_14540/14571 (kept). docs/audit/DUPSTATS_s49.json.
- Next: scan2.py still lists 81 lines (47 with placeholder note / partial status), e.g. ziyarat_kazemain, ziyarat_imam_reza, namaz_shab, ziyarat_amir_mutlaqa, ziyarat_masjid_sahla, ziyarat_askariyain (partial, machine translation), many NOERF Telegram items (fine). Placeholder notes «جای‌نگهدار» are still on many items.

## s50 (2026-12-07)
Batches on content-audit (each verified via API, ref + parent): 918fc5a, 716b3e5, da47d79, f89c7b6, 698e3db, 0a6e10c, 9592587, e3736dc, bde2a0f (+ docs commit). Items stay 1397. Kit: tools/audit/s50kit (k50.py: ph(), cov(), fix_links(), chapter(pages), rebuild_chapter(L,i,pages,why); secmap.py / seq.py = best ERF page per section; lost.py = old sections missing from a rebuild; ident.py = identical pairs WITHOUT dup.py's <60 inverted-index cut-off (dup.py misses some pairs); tgchk.py; cls.py = placeholder/partial list; b1–b11 = batch scripts).
- Owner answers to QUESTIONS_s49 (12:00), done: Q1 = الف ziyarat_jamie_other ← ERF 320 verbatim + two «ر.ک.» lines («زیارت امین‌الله», «زیارت رجبیه … در اعمال ماه رجب»). Q2 = الف amal_230 → five «ر.ک.» lines to taqibat_zuhr/asr/maghrib/isha/subh, retitled «تعقیبات نمازهای پنج‌گانه». Q3 = ب amal_224 ← ERF 914 with the second dhikr's Arabic in full from Telegram MAFATIH10313/338 (copy docs/audit/sources/tg_MAFATIH10313_338.html); the same treatment applied to amal_223 (ERF 184 holds the same abbreviated dhikr).
- Identical pairs → «ر.ک.» (QUESTIONS_s48 Q1 rule): azkar_baad_namaz → mulhaq_b519 (both ERF 353; pair existed since s49 but dup.py's cut-off hid it), namaz_mahdi → mulhaq_c556 (after namaz_mahdi's rebuild from ERF 442).
- Task 1: metadata only (already verbatim; stale «جای‌نگهدار» note / «تکمیل جزئی» status / ترجمه_ماشینی flag): 28 items in batch 1 + namaz_shab (= ERF 386+387), amal_268, namaz_kazem, amal_044, mulhaq_navishta_mayyit; 16 ERF items manifest translation AI → present. Rebuilt verbatim (Q4 = الف rule): ziyarat_adab_hussein 247, ziyarat_rasul_baeed 198, ziyarat_idhn_dukhul 192, amal_223 184, namaz_mahdi 442, dua_salawat_muhammad 200, dua_shifa_sar 455 (inline sura names rejoined). Chapters rebuilt in book order with page titles as heading lines: ziyarat_kazemain (969, 281–285, 971, 286–290, 972, 291, 292), ziyarat_imam_reza (293–295, 974, 975, 296, 297, 976, 977, 298, 978, 299, 300, 663, 301), ziyarat_amir_mutlaqa (213, 214, 219–225; its 3 «ر.ک.» lines kept), ziyarat_masjid_sahla (243–245), ziyarat_rasul_shanbe (730 + 31), ziyarat_askariyain (979, 302, 303), ziyarat_askari (304, 305; both were Telegram-linked but erfan old print → source ERF). ziyarat_hussein_mutlaqa section 0 ← ERF 252.
- Checked and left: mulhaq_c600, mulhaq_c596 (spacing only), mulhaq_d658, dua_ch_032 (s49 owner), khawas_surahs (QUESTIONS_s50 Q3), Telegram items (QUESTIONS_s50 Q1/Q2).
- Dup stats: dup.py 1397 items, 154 (11.0%) ≥90% inside another (chapter sub-items, e.g. namaz_kazem / ziyarat_masjid_boratha in ziyarat_kazemain, ziyarat_fazilat_reza in ziyarat_imam_reza); ident.py identical pairs: only Telegram nights with the same ruling (tg_MahdiMedia5_4880/4986/5022, 14540/14571; kept). docs/audit/DUPSTATS_s50.json.
- Open: scan2.py 41 lines; placeholder/partial 18 (16 Telegram-linked + dua_ch_032 + khawas_surahs). QUESTIONS_s50.md.

## s51 (2026-12-07)
Batches on content-audit (each verified via API, ref + parent): 0e21211, 16622f0, 19e1834, 2399f23, 9ea88a1 (+ docs commit). Items stay 1397. Kit: tools/audit/s51kit (b1–b7 batch scripts, titles.py = items whose title shares no word with their manifest ERF page title).
- Owner rule stated for s51 (Telegram rule): when Arabic differs between a Telegram post and erfan, the Telegram Arabic is kept verbatim; never replace it with erfan Arabic. NB QUESTIONS_s50 Q1 «الف» conflicts with it → flagged in QUESTIONS_s51 Q0.
- QUESTIONS_s50 (Q1–Q3) not acted on (owner answers pending).
- Task 1 (7 ERF items labelled AI): amal_122 / amal_123 — stray scraper «N» + AI line «و حجّت بن الحسن)» removed, Persian «امشب، امشب» moved from arabic to translation field → translation present. amal_145 — duplicate AI gloss in sec 41 removed (sec 42 is its Ansarian translation); the Qur'an-verse AI gloss (sec 8; ERF has none, fixed rule) kept → stays AI. amal_146 — = ERF 877 + verse AI gloss → stays AI, note only. amal_136, amal_171 untouched (earlier owner decisions). mulhaq_ar_kursi → QUESTIONS_s51 Q3 (channel post, AI Persian).
- Task 2: taqibat_subh ← ERF 8 verbatim (older print, ~20 Arabic lines without Persian); s30 owner standalone rule kept (dua_ch_017 du'a not copied; pointer + source lead-in kept). taqibat_asr ← ERF 4 verbatim (older print, «صفحه177»). Then amal_256 (= ERF 4) identical to taqibat_asr → «ر.ک.» (amal_230 precedent). Stray «N» marker removed in amal_140, dafn_mayyit, talqin_mayyit, dua_li_mayyit, kafan_mayyit, mulhaq_navishta_mayyit, mulhaq_dua_faraj_afat, amal_salat_ghafila. dua_eid_fitr: erfan audio label «پخش صوت» removed (2 secs); older-print question → QUESTIONS_s51 Q2. dua_ayat_mulk (title ≠ content, old print of ERF 387) → QUESTIONS_s51 Q1. taqibat_isha left (TG2 source, Telegram rule). cls.py: all 18 remaining are Telegram (QUESTIONS_s50 Q1/Q2) or owner-held (dua_ch_032, khawas_surahs).
- Task 3 (titles/links): manifest source_url synced to the item's own link for mulhaq_aqiq (573), mulhaq_c586 (463), amal_jamadi1 (660), mulhaq_c556 (442), amal_073 (114); dua_musa manifest ERF 158 → TG2 MAFATIH10313/63. Other titles.py hits are chapter sub-items with fitting titles. T2SKIP: nothing new that is clear (s49 classification stands).
- Dup stats: dup.py 1397 items, 154 (11.0%) ≥90% inside another (chapter sub-items); mutual/identical only the Telegram nights tg_MahdiMedia5_4880/4986/5022 and 14540/14571 (kept). docs/audit/DUPSTATS_s51.json.
- Open: QUESTIONS_s50 (Q1–Q3), QUESTIONS_s51 (Q0–Q3); scan2.py remaining lines are Telegram/NOERF items or owner-held.

## s52 (2026-12-07)
Batches on content-audit (each verified via API, ref + parent): 1d3121b, 46ab37f, 46f620d, 36fbe30 (+ docs commit). Items stay 1397. Kit: tools/audit/s52kit (b1–b4).
- Owner answers (12:53, all ⭐): QUESTIONS_s50 Q1 = keep text (Telegram Arabic + erfan translation): 10 items status → «کامل — عربی از کانال، ترجمه از عرفان», stale «جای‌نگهدار» notes of ziyarat_hamza / ziyarat_abdulazim / ziyarat_salawat_hujaj dropped (b1). Q2 = الف: 55 channel/SAH/Y13 items with manifest translation=AI get «ترجمهٔ غیرمنبع (ماشینی)» appended to their status (an old «— ترجمه ماشینی» suffix replaced); dua_sayfi_saghir (in both Q1 and the AI list) got the Q1 status only → QUESTIONS_s52 Q1 (b1). QUESTIONS_s51 Q3 = الف: mulhaq_ar_kursi same label, manifest source ERF 538 → TG, no url (b1). QUESTIONS_s50 Q3 = الف: khawas_surahs ← erfan chapter in book order 534,535,536,537,735,538–541,736,542,543,544,737,738,545,598,546–572,600,573–577 (page titles as heading lines; the six out-of-range pages are chapter pages at their book places, as 969/971/972 in ziyarat_kazemain, with no items of their own → QUESTIONS_s52 Q2); 67 → 121 sections; 11 punctuation-only «translations» between verses rejoined to the Arabic (b2, b2b). QUESTIONS_s51 Q1/Q2 = الف: dua_ayat_mulk → «ر.ک. «نماز شب (تهجد)»», dua_eid_fitr → «ر.ک. «اعمال شب عید فطر»» (backups replaced/*.s52ref.json) (b3). amal_223 (s50 extension) kept per owner. Decisions recorded at the end of QUESTIONS_s50.md / QUESTIONS_s51.md.
- Task 2: manifest source_url synced to the item's own erfan link (item ≥0.94 there, manifest page ≤0.65): amal_043 102→103, amal_104 126→127, mulhaq_c596 726→727, amal_079 116→118, mulhaq_b509 678→349 (b4). scan2.py / cls.py / titles.py: rest = chapters, sub-items, Telegram/Yamani items or owner-held. No scraper markers («N», «پخش صوت», «کلیک کنید») left in any item.
- Dup stats: dup.py 1397 items, 181 (13.0%) ≥90% inside another — the +27 since s51 are all the per-page khawas sub-items now contained in the rebuilt khawas_surahs (kept: sub-item rule). Mutual/identical: only Telegram nights tg_MahdiMedia5_4880/4986/5022 and 14540/14571 (kept). docs/audit/DUPSTATS_s52.json.
- Open: QUESTIONS_s52 (Q1 dua_sayfi_saghir AI flag, Q2 khawas six extra pages, Q3 dua_hijab_ali / ziyarat_anbia / dua_ahd_ziy labels).

## s53 (2026-12-07)
Batch on content-audit (verified via API, ref + parent a58fc39): 89bcbaa (+ docs commit). Items stay 1397. Kit: tools/audit/s53kit/b1.py.
- Owner answers (14:54, all ⭐) to QUESTIONS_s52: Q1 = الف: dua_sayfi_saghir manifest translation AI → present, item flag «ترجمه_ماشینی» removed. Q2 = الف: khawas_surahs keeps erfan 735–738, 598, 600 (no change). Q3 = الف: dua_hijab_ali, ziyarat_anbia status → «کامل — عربی از کانال، ترجمه از عرفان» (manifest translation present → no AI label); dua_ahd_ziy stale «جای‌نگهدار» note removed, status untouched. Text unchanged everywhere; backups docs/audit/replaced/*.s53meta.json. Decisions recorded at the end of QUESTIONS_s52.md.
- Task 2 not run (s52 just ran scan2/cls/titles; /tmp erfan cache was empty; small session by owner request). dup.py: 1397 items, 181 (13.0%) ≥90% inside another (unchanged); ident.py: only the Telegram-night pairs tg_MahdiMedia5_4880/4986/5022 and 14540/14571 (kept). docs/audit/DUPSTATS_s53.json.
- Open: no owner questions pending.

## s54 (2026-12-07)
Review only (owner 15:04): no item text, manifest row or data file changed; main untouched (= content-audit f480b00 before the docs commit). /tmp erfan cache re-fetched (1–1049), /tmp/erfbg.pkl rebuilt (needs `pip install beautifulsoup4 lxml` in a fresh sandbox).
- scan2.py 19 lines, cls.py 4, titles.py 57: all chapters / sub-items / Telegram or Yamani items / earlier owner decisions (amal_laylat_nisf_month sub-part, amal_146 = ERF 877, namaz_shab = ERF 386+387, tg_1452/1565 Telegram text, mulhaq_c600/d658, dua_ch_032, khawas_surahs). No scraper markers. lib/data = assets (cmp).
- New: tg_MAFATIH10313_893 manifest source ERF 680 (35%) but item is Telegram 893 → QUESTIONS_s54 Q1.
- dup.py: 1397 items, 181 (13.0%) ≥90% inside another (unchanged); ident.py: only Telegram-night pairs 4880/4986/5022 and 14540/14571 (kept). docs/audit/DUPSTATS_s54.json; raw outputs docs/audit/scan_s54/.
- Open: QUESTIONS_s54 Q1.


## s55 (2026-12-07)
- پاسخ صاحب کار به QUESTIONS_s54 پرسش ۱ = الف (15:11): manifest ردیف tg_MAFATIH10313_893 منبع ERF 680 → TG، source_url → https://t.me/MAFATIH10313/893؛ یادداشت s55 در notes؛ پشتیبان replaced/tg_MAFATIH10313_893.s55manifest.csv.
- JSON آیتم (هر دو کپی) از قبل source/source_url تلگرامی داشت → داده تغییر نکرد، cmp یکسان؛ فقط docs، main جلو نرفت (main همچنان f480b00، بدون APK تازه).
- پرسش باز: هیچ.

## s56 (2026-12-07)
- دستور صاحب کار 15:45 (دو مورد DUPSTATS_s54): بررسی شد، هیچ متن اشتباهی نبود؛ داده تغییر نکرد، main جلو نرفت (همچنان f480b00).
- tg_MAFATIH10313_2579 = عیناً پست 2579 (حدیث «چهار شب» که پست 800 / dua_daim_fadl هم با آن شروع می‌شود). فقط manifest source_url آن 800 است → QUESTIONS_s56 پرسش ۱.
- dua_ch_011 = عیناً پست 286 (= دعای عرفان ۱۰۷ / amal_055)؛ tg_MahdiMedia5_23646 اعمال شب اول رمضان با همان دعا؛ هر دو تلگرامی و درست → QUESTIONS_s56 پرسش ۲.
- پرسش باز: QUESTIONS_s56 (۱، ۲).

## s57 (2026-12-07)
- پاسخ صاحب کار به QUESTIONS_s56 (15:47): پرسش ۱ = الف → فقط manifest ردیف tg_MAFATIH10313_2579 source_url 800 → https://t.me/MAFATIH10313/2579 (پشتیبان replaced/tg_MAFATIH10313_2579.s57manifest.csv، یادداشت s57). JSON آیتم از قبل 2579 بود → داده تغییر نکرد، main جلو نرفت (همچنان f480b00، بدون APK تازه). پرسش ۲ = الف → dua_ch_011 / tg_MahdiMedia5_23646 بدون تغییر.
- پرسش باز: هیچ.

## s58 (2026-12-07)
- دستور صاحب کار 15:56: پست‌های تکراری کانال در یک آیتم برای هر گروه ادغام شدند (tools/audit/s58kit/b1.py). پیش از ادغام: ident.py ۱٫۰/۱٫۰ و بخش‌ها حرف‌به‌حرف برابر (حتی بدون نرمال‌سازی فاصله).
- گروه الف: tg_MahdiMedia5_5022 ماند (جدیدترین پست)، تیتر «نماز شب‌های بیستم، بیست‌وسوم و بیست‌وچهارم ماه رمضان (الأعمال العبادیة)»؛ tg_MahdiMedia5_4880 و 4986 حذف (پشتیبان docs/audit/deleted/).
- گروه ب: tg_MahdiMedia5_14571 ماند، تیتر «نماز شب‌های بیست‌ویکم و بیست‌ودوم ماه رمضان (الأعمال العبادیة)»؛ tg_MahdiMedia5_14540 حذف (پشتیبان).
- متن بدون تغییر. هیچ «ر.ک.»، فهرست دسته، categories.json یا کد Kotlin/Dart به شناسه‌های حذف‌شده اشاره نداشت (grep). manifest: سه ردیف deleted، دو ردیف تیتر تازه + یادداشت s58.
- آیتم‌ها: ۱۳۹۷ → ۱۳۹۴ (amals 906، duas 375، ziyarat 113). دیگر جفت عین هم (ident.py) نمانده؛ dup.py: ۱۳۹۴ آیتم، ۱۷۷ (۱۲٫۷٪) ≥۹۰٪ داخل آیتم دیگر، mutual 0 (docs/audit/DUPSTATS_s58.json).
- پرسش باز: هیچ.
