# s42h — re-check of live rows with match < 90% (2026-12-06)
After the full erfan.ir/mafatih1..1100 crawl + full Telegram caches, every live row with match_percent < 90 was re-scored by
4-gram coverage of its Arabic (or Persian when Arabic < 8 words) against ALL cached sources (RECHECK_s42h.csv).
- 347 rows: 317 >=95% covered, 10 at 90–94%, 20 below 90%.
- So most "<90%" rows were "source page larger / text split over several pages/posts", not real text differences.
- Spot checks: dua_joshane_kabir (94), dua_mujir (89), ziyarat_askariyain (92): remaining gaps are spacing only
  (source writes «یاعزیزا», «یامصور»; hamza splits «ءَ ادخل»).
- Still to review individually: azkar_baad_namaz, dua_ch_041, dua_meraj_khawas, dua_shifa_sar, dua_salat_ghaniya, amal_121,
  mulhaq_c600/c608/aqiq/b545/c594/c596/b597/c642, amal_123, amal_182, mulhaq_namaz_istiqa,
  tg_MAFATIH10313_744/747/789/804/825/854/1223/1367/1951 (Persian-only, 68–93%), sah_ziyarat_kazim (Sahifa, check PDF visually).
manifest match_percent was NOT overwritten (it remains containment vs the row's own source_url).

## s42i — individual review of the 30 rows (2026-12-06)
- 28 rows: differences are spacing / ZWNJ / joined letters (e.g. «لاتکبر», «حم عسق» spelled out) / section layout only → text matches source.
- tg_MAFATIH10313_804: only the owner-approved «ر.ک.» note.
- sah_ziyarat_kazim: poem verified on Sahifa PDF p.294 → identical.
- OPEN (owner decision): tg_MAFATIH10313_747 says «دعای مربوط (که در پست قبلی کانال آمده)»; that du'a
  (سبحان ذی العز الشامخ المنیف…, Mafatih erf157 / TG MahdiMedia5/203) is not in the app.

## s43 — match_percent updated (owner-approved 2026-12-06, option ج)
- 317 rows whose RECHECK coverage is >=95% (Arabic 4-gram coverage; Persian when Arabic < 8 words) now carry that value in manifest match_percent, with a note «s43: match_percent old→new …».
- The 10 rows at 90–94% and 20 rows below 90% keep their old containment value (reviewed individually in s42i).
- Live rows by match_percent after s43: 100% = 1044, 90–99% = 364, <90% = 30 (all 30 reviewed in s42i).
