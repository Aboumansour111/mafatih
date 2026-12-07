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
