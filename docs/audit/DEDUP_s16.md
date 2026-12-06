# Duplicate removal — session s16 (Hark s16, owner rules of 2026-12-05)

Owner rules: delete X in favour of keeper K only if (1) same text/title, (2) normalized Arabic of X == K or K ⊇ X, (3) X has no
translation/intro/section K lacks (else merge verbatim or mark review), (4) keeper = ok/fixed with real source_url, fuller text,
better translation; protected items never deleted. Identical text under different unrelated titles = mislabeled → rebuild from
the correct source, not delete. Near-duplicates: delete only if differences are diacritics/spacing/ZWNJ/punctuation.
Protected (untouched): dua_kumayl, ziyarat_ashura, amal_ruz_jome, amal_shab_jome, dua_jome_mafatih, dua_jome,
dua_jome_ghadah_rida, dua_tasbih_jome, dua_tasbih_panjshanbe, ziyarat_wareth, ziyarat_warith_full, ziyarat_sajjad_baqir_sadiq,
ziyarat_sajjad_baqir_sadiq_seshanbe.

## Batch 1 — munajat fix (mislabeled-identical group, cluster 1 of DUPLICATES_s15)

The five items below all held the same 8007-char text (the miscellaneous munajat compilation of ERF 514 «ادعیه و مناجات‌های
الوسائل الی المسائل»: مناجات سفر، طلب روزی، استعاذه، توبه، حج، کشف ظلم، شکر، حوائج، احجبهٔ ائمه…), i.e. none of them had the
munajat its title names. Each was rebuilt verbatim (Arabic + Ansarian translation, whole page incl. heading and basmala) from
its own Munajat Khamsa Ashar page on erfan.ir; status fixed; old item saved in docs/audit/replaced/<id>.json.

| id | title | source | sections |
|---|---|---|---|
| dua_munajat_shakin | مناجات الشاکین | https://erfan.ir/mafatih67/ (المناجاة الثانية) | 5 |
| dua_munajat_raghibin | مناجات الراغبین | https://erfan.ir/mafatih70/ (المناجاة الخامسة) | 5 |
| munajat_mutawassilin | مناجات متوسلین | https://erfan.ir/mafatih75/ (المناجاة العاشرة) | 3 |
| dua_munajat_muftaqirin | مناجات المفتقرین | https://erfan.ir/mafatih76/ (المناجاة الحادية عشرة) | 6 |
| dua_munajat_mutasim | مناجات المعتصمین | https://erfan.ir/mafatih79/ (المناجاة الرابعة عشرة) | 4 |

Checks: erfspec skeleton coverage 1.000, chk.py --whole (nothing skipped at page head/tail), manifest 1960×11, diff only these rows.
Note for the owner: 13 of the 30 sections of the replaced 8007-char text (مناجات طلب حج، کشف ظلم (part 2)، طلب حوائج،
«دعای پرده نگهدار»، احجبهٔ امام صادق/کاظم/جواد، fragment «بیستم: از کتاب تعبیر الرؤیا…») exist in no other item; they are kept
only in docs/audit/replaced/*.json. They can be added back as a correctly titled item (ERF 514 and the following pages) on request.
Each rebuilt item now repeats an existing correctly sourced item (e.g. munajat_raghebin ERF 70, munajat_motavasselin ERF 75,
munajat_moftagherin ERF 76) — candidates for a later dedup decision.

## Batch 2 — identical groups, same section placement

Deleted X in favour of keeper K. For every row: normalized Arabic of X == K (diacritics/spacing/ZWNJ/punctuation/letter-form
normalization as dupstats.py, spaces ignored); every non-empty X section Arabic and Persian translation found verbatim
(normalized) in K; X item note (non-placeholder) present in K; X not protected; X and K in the same file/category/subcategory
(so no section of the app loses the entry); references searched in all JSON, lib/**/*.dart and native kt (none, except
amal_ramadan_mushtarak in lib/services/library_service.dart monthAmal → repointed to amal_082). Backups: docs/audit/deleted/<X>.json.

| deleted X | title | keeper K | title | source |
|---|---|---|---|---|
| dua_jawshan_kabir | جوشن کبیر | dua_joshane_kabir | دعای جوشن کبیر | https://erfan.ir/mafatih48/ |
| dua_jawshan_saghir | جوشن صغیر | dua_joshan_saghir | دعای جوشن صغیر | https://erfan.ir/mafatih49/ |
| ziyarat_ch_003 | زیارت سلمان محمدی (ره) | ziyarat_salman | زیارت سلمان فارسی | https://t.me/MAFATIH10313/966 |
| dua_ch_048 | دعای خلاصی از زندان (از حضرت زهرا س) | dua_ch_024 | دعا برای خلاصی از زندان منقول از حضرت زهرا سلام الله علیها | https://t.me/MAFATIH10313/2586 |
| tg_MahdiMedia5_44147 | صحیفه سجادیه – دعای ۵: دعا برای خود و اهل ولایتش | tg_MahdiMedia5_223 | دعای پنجم صحیفهٔ سجادیه: دعا برای خود و اهل ولایتش | https://t.me/MahdiMedia5/223 |
| amal_057 | اعمال مشترک ماه رمضان | amal_082 | اعمال و دعاهای مشترک روزهای رمضان | https://erfan.ir/mafatih120/ |
| amal_ramadan_mushtarak | اعمال مشترکه ماه رمضان | amal_082 | اعمال و دعاهای مشترک روزهای رمضان | https://erfan.ir/mafatih120/ |
| mulhaq_hirz_reza | حرز امام رضا (ع) | mulhaq_c662 | رقعة الجیب | https://erfan.ir/mafatih503/ |
| tg_MahdiMedia5_32787 | مناجات چهاردهم: مناجات المعتصمین | tg_MahdiMedia5_27835 | مناجات چهاردهم: مناجات المعتصمین | https://t.me/MahdiMedia5/27835 |
| tg_MahdiMedia5_42757 | زیارت حضرت رقیه (ع) | tg_MahdiMedia5_8441 | زیارت حضرت رقیه (ع) | https://t.me/MahdiMedia5/8441 |
| dua_ch_020 | دعای امام محمد جواد علیه السلام جهت برطرف شدن ظلم و ستم‏ | dua_ch_047 | دعای امام جواد (ع) برای رفع ظلم | https://t.me/MAFATIH10313/154 |
| dua_ch_046 | حرز پیامبر (ص) | dua_ch_019 | حرز پیامبر اکرم صل الله علیه و آله الائمه و المهدیین و سلم تسلیما | https://t.me/MAFATIH10313/130 |
| tg_MahdiMedia5_32819 | مناجات پانزدهم: مناجات الزاهدین | tg_MahdiMedia5_27871 | مناجات پانزدهم: مناجات زاهدین | https://t.me/MahdiMedia5/27871 |
| mulhaq_namaz_hajat | نماز حاجت (ملحقات) | mulhaq_b601 | ایضاً نماز حاجت به سندهای معتبر | https://erfan.ir/mafatih436/ |
| mulhaq_c676 | دعای حضرت رسول (صَلَّى اللّه عَلَيْهِ وَ آلِهِ وَسَلَّمَ) | mulhaq_c672 | دعای حضرت رسول (ص) برای امان از جن و انس | https://erfan.ir/mafatih510/ |
| mulhaq_c660 | حرز امام موسی کاظم (عَلَيهِ السَّلَامُ) | mulhaq_hirz_kazem | حرز امام موسی کاظم (ع) | https://erfan.ir/mafatih502/ |
| adab_wudu_mulhaq | آداب وضو (ملحقات) | adab_wudu | آداب وضو | https://erfan.ir/mafatih343/ |
| tg_MahdiMedia5_32731 | حرز امیرالمؤمنین (ع) برای وسعت روزی و دفع شر و آزار | tg_MahdiMedia5_303 | حرز امیرالمؤمنین (ع) برای گشایش روزی و دفع شر | https://t.me/MahdiMedia5/303 |
| adab_dukhul_masjid | آداب ورود به مسجد | adab_masjid | آداب مسجد رفتن | https://erfan.ir/mafatih344/ |
| amal_ramadan_wada | وداع ماه رمضان | amal_133 | دعای وداع رمضان | https://erfan.ir/mafatih143/ |
| mulhaq_dua_ghaybat | دعای زمان غیبت | mulhaq_dua_ghaybat2 | دعایی که در زمان غیبت باید خواند | https://erfan.ir/mafatih569/ |
| dua_sham | دعای شامگاه | tg_MAFATIH10313_24 | دعای شامگاه | https://t.me/MAFATIH10313/24 |
| tg_MahdiMedia5_40442 | سفارش امام احمد الحسن (ع) به نماز شب | tg_MahdiMedia5_88 | سفارش به نماز شب و گریه در آن | https://t.me/MahdiMedia5/88 |
| mulhaq_c658 | حرز امام جعفر صادق (عَلَيهِ السَّلَامُ) | mulhaq_hirz_sadiq | حرز امام جعفر صادق (ع) | https://erfan.ir/mafatih501/ |
| mulhaq_b591 | نماز هدیه معصومین (عَلَيهِمَا السَّلَامُ) | mulhaq_namaz_hadye | نماز هدیه معصومین (ع) | https://erfan.ir/mafatih412/ |
| mulhaq_c668 | حرز حضرت مولانا القائم (عَلَيهِ السَّلَامُ) | mulhaq_hirz_qaem | حرز حضرت قائم (عج) | https://erfan.ir/mafatih508/ |
| mulhaq_c666 | حرز امام حسن عسگری (عَلَيهِ السَّلَامُ) | mulhaq_hirz_askari | حرز امام حسن عسکری (ع) | https://erfan.ir/mafatih507/ |
| mulhaq_c656 | حرز حضرت فاطمه (عَلَيهَا السَّلَامُ) | mulhaq_hirz_fatima | حرز حضرت فاطمه (س) | https://erfan.ir/mafatih499/ |
| amal_037 | ذکر ماه شعبان | amal_035 | بهترین دعا و ذکر ماه شعبان | https://erfan.ir/mafatih811/ |
| mulhaq_aqiqa | آداب و دعای عقیقه | mulhaq_d646 | آداب عقیقه | https://erfan.ir/mafatih556/ |

## Batch 3 — other mislabeled-identical munajat groups (rebuilt, not deleted)

Same approach as batch 1. Each item below held another munajat's text (whole groups shared one text); each was rebuilt verbatim
from its own Munajat Khamsa Ashar page (heading + basmala + all Arabic/Ansarian translation), status fixed; old item in
docs/audit/replaced/<id>.json. Before replacing, every section of the old text was checked to still exist in another item
(secloss: 0 sections lost for all 16).

| id | title | wrong text it held | rebuilt from |
|---|---|---|---|
| munajat_khaifin | مناجات خائفین | «مناجات سفر» (ERF 517), shared by 6 items | https://erfan.ir/mafatih68/ |
| munajat_raghibin | مناجات راغبین | same | https://erfan.ir/mafatih70/ |
| munajat_arefin | مناجات عارفین | same | https://erfan.ir/mafatih77/ |
| munajat_muridin | مناجات مریدین | same | https://erfan.ir/mafatih73/ |
| munajat_mutasimin | مناجات معتصمین | same | https://erfan.ir/mafatih79/ |
| munajat_muftaqirin | مناجات مفتقرین | same | https://erfan.ir/mafatih76/ |
| dua_munajat_taibin | مناجات التائبین | «مناجات استخاره» (ERF 515), shared by 3 items | https://erfan.ir/mafatih66/ |
| munajat_taibin | مناجات تائبین | same | https://erfan.ir/mafatih66/ |
| munajat_zahidin | مناجات زاهدین | same | https://erfan.ir/mafatih80/ |
| munajat_muhibbin | مناجات محبین | «مناجات طلب روزی» (ERF 518), shared by 2 items | https://erfan.ir/mafatih74/ |
| munajat_mutiin | مناجات مطیعین | same | https://erfan.ir/mafatih72/ |
| munajat_motasemin | مناجات معتصمین (پناه‌جویان) | «مناجات متوسلین» (= munajat_motavasselin) | https://erfan.ir/mafatih79/ |
| munajat_shakin | مناجات شاکین (شکایت‌کنندگان) | «مناجات تائبین» (= munajat_taebin) | https://erfan.ir/mafatih67/ |
| dua_munajat_zahideen | مناجات الزاهدین (…) | «مناجات تائبین» (= munajat_taebin) | https://erfan.ir/mafatih80/ |
| munajat_shakirin | مناجات شاکرین | «مناجات شکر» of the ERF 514 compilation (= mulhaq_d626 «مناجات شکر خدا») | https://erfan.ir/mafatih71/ |
| munajat_shakerin | مناجات شاکرین (سپاس‌گزاران) | same | https://erfan.ir/mafatih71/ |

Several items with a «جای‌نگهدار — محتوا بعداً از مفاتیح تکمیل می‌شود» item note kept that note (not touched). After batches 1+3
each of the 15 Khamsa Ashar munajat exists 2–4 times (e.g. tayibin: dua_munajat_taibin, munajat_taibin, munajat_taebin; plus
tg_MahdiMedia5_* copies) — owner decision needed before deleting any (owner said not to delete the rebuilt five).

## Batch 4 — contained duplicates (X's whole Arabic inside K, same title, same placement)

Same checks as batch 2, except X's normalized Arabic is a verbatim substring of K's (K is the same post/page with a few more words,
e.g. a longer repost of the same Telegram text) instead of equal. No references found.

| deleted X | title | keeper K | title | source |
|---|---|---|---|---|
| dua_munajat_shabaniya | مناجات شعبانیه | munajat_shabaniyeh | مناجات شعبانیه | https://erfan.ir/mafatih101/ |
| tg_MahdiMedia5_500 | اعمال شب جمعه | tg_MahdiMedia5_38824 | اعمال شب جمعه | https://t.me/MahdiMedia5/38824 |
| tg_MahdiMedia5_4976 | فاطمه (ع) همان شب قدر است | tg_MahdiMedia5_14593 | فاطمه (ع) همان شب قدر است | https://t.me/MahdiMedia5/4976 |
| tg_MahdiMedia5_1146 | عوذه روز سه‌شنبه | tg_MahdiMedia5_34380 | عوذه روز سه‌شنبه | https://t.me/MahdiMedia5/34380 |
| tg_MahdiMedia5_1173 | عوذه روز چهارشنبه | tg_MahdiMedia5_34419 | عوذه روز چهارشنبه | https://t.me/MahdiMedia5/34419 |
| mulhaq_ruqya_hajat2 | رقعه حاجت | mulhaq_b499 | مطلب ششم: رقعه ای که برای حاجت می نویسند و در آب جاری یا چاه می اندازند | https://erfan.ir/mafatih337/ |
| tg_MahdiMedia5_7642 | دعای حضرت فاطمه (ع) در روز پنجشنبه | tg_MahdiMedia5_33913 | دعای حضرت فاطمه زهرا (ع) در روز پنجشنبه | https://t.me/MahdiMedia5/33913 |
| tg_MahdiMedia5_957 | دعای حضرت فاطمه زهرا (ع) در روز چهارشنبه | tg_MahdiMedia5_39654 | دعای حضرت فاطمه زهرا (ع) در روز چهارشنبه | https://t.me/MahdiMedia5/39654 |
| amal_ramadan_sahar | اعمال سحر رمضان | amal_073 | اعمال سحرهای ماه رمضان | https://erfan.ir/mafatih116/ |

## Batch 5 — one more verbatim rebuild + mislabeled-identical items marked review

- mulhaq_d628 «حجاب امام موسی بن جعفر» held the text of «حجاب امام جواد» (identical to mulhaq_d630, ERF 527) → rebuilt verbatim
  from https://erfan.ir/mafatih526/ «حجاب حضرت امام موسی بن جعفر (ع) (دعای پرده نگهدار)» (1 section, Arabic + Ansarian), fixed;
  old item in docs/audit/replaced/mulhaq_d628.json.
- Marked review (status only, content untouched): items whose whole normalized Arabic AND Persian are identical to another item
  whose title names a different text — the title does not match the content and no verbatim source for the titled text was
  located in s16 (owner: rebuild from the right source, or delete):

| id (now review) | its title | identical to | that item's title |
|---|---|---|---|
| dua_zahra_doshanbe | دعای حضرت زهرا (س) در روز دوشنبه | dua_doshanbe | دعای روز دوشنبه (ERF 13) |
| dua_zahra_seshanbe | دعای حضرت زهرا (س) در روز سه‌شنبه | dua_doshanbe | دعای روز دوشنبه (ERF 13) |
| dua_salawat_askari | صلوات خاص امام حسن عسکری (ع) | dua_salawat_sajjad_seshanbe | صلوات بر امام سجاد (ع) در روز سه‌شنبه |
| dua_salawat_fulk | صلوات کشتی نجات | dua_salawat_sajjad_seshanbe | صلوات بر امام سجاد (ع) در روز سه‌شنبه |
| amal_170 | صلوات روز عرفه | amal_arafah | اعمال روز عرفه (whole ERF 159) |
| amal_172 | دعای امام حسین(ع) در روز عرفه | amal_arafah | اعمال روز عرفه (whole ERF 159) |
| dua_ch_029 | دعای حضرت یوسف (ع) برای آزادی و رهایی از زندان | dua_ch_024 | دعا برای خلاصی از زندان منقول از حضرت زهرا (س) |
| amal_ch_277 | دعای استهلال ماه صفر | amal_088 | اعمال شب اول و رؤیت هلال رمضان (ERF 122) |
| amal_142 | دعای حاجت شب عید فطر | amal_143 / amal_144 (same text), ⊂ amal_shawal | — |
| amal_143 | نماز حاجت و آمرزش گناهان شب عید فطر | amal_142 / amal_144 | — |
| amal_144 | نماز شب عید فطر | amal_142 / amal_143 | — |
| amal_097 | غسل روز اول رمضان | amal_ramadan_shab1 / amal_099 | اعمال شب اول رمضان |
| amal_099 | نماز روز اول رمضان | amal_ramadan_shab1 / amal_097 | اعمال شب اول رمضان |
| amal_150 | نماز روز یکشنبه ذی‌القعده | amal_149 | اعمال ماه ذی‌القعده |
| dua_zikr_akhir_panjshanbe | ذکر آخر روز پنج‌شنبه | dua_shanbe | دعای روز شنبه (ERF 11) |

## Skipped — not deleted in s16, and why

### A. Content-safe duplicates in a DIFFERENT section (file/category/subcategory)
X ⊆ K on Arabic, translation and notes, title names the same text — but X and K sit in different app sections (e.g. an amal under
«رجب» vs the same amal under «اعمال ماهانه», or a dua under duas vs under a month's amals). Deleting X would remove the entry from
its section (CategoryScreen groups by subcategory), so s16 left them for the owner. Each line: X → proposed keeper K.
amal_077 → dua_abu_hamza (Ramadan amals vs duas/مشهور); dua_arafeh_hussain → dua_arafa_hussein; dua_nadba_ziy (ziyarat) → dua_nudba;
amal_027 → amal_um_dawud; ziyarat_dua_baad_aemma → dua_aliya_mazamin; ziyarat_ch_010 → ziyarat_hasan_doshanbe;
mulhaq_hadith_kisa → hadith_kisa; dua_shanbe_amir, dua_shanbe_mafatih → dua_shanbe; dua_seshanbe_amir → dua_seshanbe;
dua_yekshanbe_amir → dua_yekshanbe; ziyarat_ch_013 → ziyarat_rasul; dua_ch_001 → mulhaq_salawat_zarrab; amal_031 → amal_rajab_mabath;
ziyarat_ch_005 → ziyarat_ch_004; dua_ya_man_tuhallu → dua_amn_uqad_makarih; dua_sahar_ramadan_yamani → amal_076;
amal_020 → amal_rajab_shab1; dua_hifz_2 → dua_hifz_1; mulhaq_c630 → dua_rizq_mulhaq; namaz_fatima → amal_namaz_fatima;
namaz_baqir/namaz_sajjad/namaz_hasan/namaz_sadiq → amal_namaz_baqir/_sajjad/_hasan/_sadiq; amal_rajab_nisf → amal_026;
mulhaq_ruqya_hajat_water → ruqya_hajat; tg_MAFATIH10313_1463 → dua_tasbih_doshanbe; tg_MahdiMedia5_4231 → tg_MahdiMedia5_36366;
amal_007 → dua_ya_man_arju; namaz_salman_rajab → amal_022; ph_دعای_یا_علی_و_یا_عظیم → amal_060;
amal_dhu_qada → amal_149 (amal_dhu_qada is the monthAmal Dhu'l-Qa'da card — repoint first); mulhaq_dua_wada_ramadan → amal_133;
dua_allahumma_adkhil_ala_ahl_alqubur → amal_061; amal_eid_adha → amal_174; dua_ch_031 → dua_asef; dua_ch_038 → tg_MAFATIH10313_637;
dua_takhir_ajal → mulhaq_b531; dua_iftar, dua_iftar_yamani → amal_066; ghusl_jome → amal_ghusl_jome; dua_mutalaa → mulhaq_dua_motalea;
amal_017 → amal_rajab_laylat_raghaib.
Munajat Khamsa Ashar copies (all verbatim ERF 66–80 now, but in different subcategories مناسبتی/مشهور/مناجات): munajat_raghibin &
dua_munajat_raghibin → munajat_raghebin; munajat_muftaqirin & dua_munajat_muftaqirin → munajat_moftagherin; munajat_mutasimin &
munajat_motasemin → dua_munajat_mutasim; munajat_zahidin & dua_munajat_zahideen → munajat_zahedin; munajat_muridin → munajat_moridin;
munajat_taibin & dua_munajat_taibin → munajat_taebin; munajat_muhibbin → munajat_mohebbin; munajat_mutiin → munajat_motieen;
munajat_shakirin → munajat_shakerin; munajat_shakin → dua_munajat_shakin; munajat_mutawassilin → munajat_motavasselin
(owner said not to delete the five batch-1 items; the others are rule-compliant except for placement). munajat_khaifin vs
munajat_khaefin and munajat_arefin vs tg_MahdiMedia5_682 differ (heading/translation) → keep.

### B. Same Arabic but X has content K lacks (translation / intro / item note) — not deletable without merging
dua_abu_hamza vs amal_077 (note); munajat_shabaniyya (note) vs munajat_shabaniyeh; dua_mujir/dua_mubin vs amal_ch_326 (different
intro + translation of the opening; dua_mubin title also differs); tg_MahdiMedia5_2648 vs tg_MahdiMedia5_12891 (Zainab ziyarat,
different translations); dua_awza_panjshanbe vs mulhaq_awdha_panjshanbe (heading «دعای روز پنجشنبه»); amal_237 vs dua_shanbe
(different translation); dua_meraj vs tg_MAFATIH10313_127 (sections/translation differ); tg_MAFATIH10313_1551 vs dua_panjshanbe,
tg_MAFATIH10313_1499 vs amal_238, tg_MAFATIH10313_1335 vs dua_ya_man_arju, tg_MAFATIH10313_2931/dua_zikr_safar vs amal_safar,
mulhaq_c664 vs mulhaq_c662, dua_hifz_1 vs azkar_hifz_yamani, mulhaq_c634 vs amal_100 (translations/notes differ);
Sahifa/munajat Telegram reposts tg_MahdiMedia5_* (clusters 13, 16, 21, 22, 24 of DUPLICATES_s15) — different translations/headers.

### C. Near-duplicates with a real word difference
Ghadir: ziyarat_ch_001 / dua_yawm_al_ghadeer differ by one word («وهب لنا من لدنك» — dua_yawm_al_ghadeer lacks «من») and
dua_yawm_al_ghadeer has its own item note; tg_MAFATIH10313_714 has a different (numbered) translation. Also dua_hadith_kisa_yamani vs
hadith_kisa (8 chars differ). Listed for the owner.

### D. Mislabeled-identical groups not fixed (no verbatim source pinned this session)
Weekday items: dua_tasbih_shanbe / dua_tasbih_yekshanbe / dua_tasbih_seshanbe, dua_awza_seshanbe / dua_awza_doshanbe /
dua_awza_panjshanbe / mulhaq_awdha_panjshanbe / mulhaq_awdha_shanbe / mulhaq_awdha_yekshanbe hold the text of the ERF 11–16
«دعای روز …» pages (same as dua_shanbe / dua_yekshanbe / dua_doshanbe / dua_seshanbe / dua_panjshanbe); whether Mafatih has a
separate «تسبیح»/«عوذه» text for each day was not established — needs a source check before rebuild/delete.
Others: mulhaq_d668 «اسناد حدیث کساء» = mulhaq_d670 «حدیث کساء و آثار شگفت»; dua_ch_009 «سجده شکر» = dua_ch_002; mulhaq_c550 «نماز
استغاثه» ≈ mulhaq_c552 «نماز استغاثه دیگر» (same Arabic, Persian slightly differs); mulhaq_hirz_shuroor = mulhaq_ch_hirz_jin =
awdha_general; mulhaq_c610 = mulhaq_c612 «آیه سخره»; mulhaq_b557 «عوذه عقرب» = mulhaq_c618 «عوذات عقرب و مار»; mulhaq_ahd_mayyit =
mulhaq_wasaya; amal_122 = amal_124; amal_089 = amal_088; ziyarat_fatima = ziyarat_fatima_yekshanbe (ERF 33); ziyarat_sahib_zaman =
ziyarat_mahdi_jome (ERF 39); zekr_afzayesh_rizq_2 = dua_ayat_rizq; dua_tulu_ghurub = dua_azkar_qabl_ghurub; amal_049 =
amal_shaban_mawlid; amal_199 ⊂ amal_safar; mulhaq_namaz_dayn = dua_qadha_hajat_40; mulhaq_dua_royat_janaza = mulhaq_d662;
mulhaq_d660 = adab_ihtidar; dua_arafeh «تکمله…» = dua_arafa_hussein; the namaz-shab group (amal_189, amal_269, amal_ch_297,
mulhaq_b563, amal_249 = mulhaq_ar_dua_hazin, 109 chars); 15 items marked review in batch 5 (above).
Already review from earlier sessions (untouched): dua_shifa_marad = dua_sahm = mulhaq_taawidh_head; mulhaq_b555 = mulhaq_three_sleep.

### E. Protected (never touched)
dua_kumayl, ziyarat_ashura, the Friday group (amal_ruz_jome, amal_shab_jome, dua_jome_mafatih, dua_jome, dua_jome_ghadah_rida —
identical 3416-char text), dua_tasbih_jome, dua_tasbih_panjshanbe, ziyarat_wareth = ziyarat_warith_full,
ziyarat_sajjad_baqir_sadiq = ziyarat_sajjad_baqir_sadiq_seshanbe.

### F. Contained sub-parts (not duplicates)
~300 items whose Arabic lies inside a larger compilation with a different title (e.g. amal_015 ⊂ amal_002, mulhaq_c682–c688 ⊂
mulhaq_c680, amal_147 ⊂ amal_145): a part with its own title is not the same text → kept.

### Other observations
- batch 1: 13 sections of the old 8007-char text are now only in docs/audit/replaced/*.json (their sources are ERF 521, 522, 524,
  525 «حجاب امام صادق», 528 «تعبیر الرؤیا»; mulhaq_d622 «مناجات طلب حج» and mulhaq_d624 «مناجات کشف ظلم» exist but d624 matches
  only 33% of ERF 514 — probably incomplete vs ERF 522). Owner may want items for ERF 524/525/528 added.
- After s16 the duplicate statistics are in docs/audit/DUPLICATES_s16.md/.csv.

## s16b cross-section

Owner decision 2026-12-05 21:41 (explicit): «بخش‌های مختلف باشن هم مهم نیست؛ تو بخشی که بهش بیشتر مرتبطه قرار می‌گیره، اون یکی پاک شه اگه کاملاً یکی هستند».
Same-section restriction lifted. Delete X only if normalized Arabic identical (or X ⊆ K) AND X has no translation/intro/note/section K lacks.
Keeper = copy in the section the text most belongs to, unless only one direction loses nothing (then that direction decides). Backups in docs/audit/deleted/<id>.json;
manifest status deleted, note «s16b: duplicate of <keeper> (cross-section) — owner-approved 2026-12-05». Checks per pair: AReq (normalized Arabic equal) = True for all,
lacks(X,K) empty, X not protected, references searched in lib/**/*.dart, native kt and all JSON.

### s16b batch A — 44 deletions (DEDUP_s16 §A non-munajat pairs)

| deleted X | keeper K | section reasoning |
|---|---|---|
| amal_077 | dua_abu_hamza | named du'a belongs in duas/مشهور; keeper also has item note |
| dua_arafeh_hussain | dua_arafa_hussein | duas/مشهور is the canonical home of the Arafa du'a; keeper has item note |
| dua_nadba_ziy | dua_nudba | a du'a, belongs in duas/مشهور not ziyarat/ائمه |
| amal_027 | amal_um_dawud | keeper (amals/اعمال ماهانه) has an item note X lacks, so only X can go |
| ziyarat_dua_baad_aemma | dua_aliya_mazamin | keeper (duas/مشهور) has a translation section X lacks |
| ziyarat_hasan_doshanbe | ziyarat_ch_010 | Imam Hasan ziyarat belongs in ziyarat/ائمه rather than مناسبتی |
| mulhaq_hadith_kisa | hadith_kisa | Hadith al-Kisa main entry in duas; keeper has item note |
| dua_shanbe_amir | dua_shanbe | day-of-week du'a belongs in duas/روزانه; keeper has item note |
| dua_shanbe_mafatih | dua_shanbe | day-of-week du'a belongs in duas/روزانه; keeper has item note |
| dua_seshanbe_amir | dua_seshanbe | day-of-week du'a belongs in duas/روزانه; keeper has item note |
| dua_yekshanbe_amir | dua_yekshanbe | day-of-week du'a belongs in duas/روزانه; keeper has item note |
| ziyarat_ch_013 | ziyarat_rasul | Prophet's ziyarat in ziyarat/ائمه with sibling ma'sum ziyarat; keeper has item note |
| mulhaq_salawat_zarrab | dua_ch_001 | a salawat/du'a belongs in duas rather than the generic ملحقات appendix |
| amal_rajab_mabath | amal_031 | Mab'ath (27 Rajab) belongs in amals/رجب rather than the generic اعمال ماهانه list |
| ziyarat_ch_004 | ziyarat_ch_005 | Lady Narjis is not an Imam: ziyarat/اهل‌بیت fits better than ائمه |
| dua_ya_man_tuhallu | dua_amn_uqad_makarih | keeper (duas/مشهور) has an intro section and item note X lacks |
| dua_sahar_ramadan_yamani | amal_076 | Ramadan sahar du'a belongs in amals/رمضان rather than duas/متفرقه |
| amal_rajab_shab1 | amal_020 | first night of Rajab belongs in amals/رجب rather than اعمال ماهانه |
| dua_hifz_2 | dua_hifz_1 | keeper (duas/حاجات) has item-level Arabic+translation X lacks; X has empty subcategory |
| mulhaq_c630 | dua_rizq_mulhaq | du'a for rizq/debt belongs in other/حاجات rather than ملحقات |
| namaz_fatima | amal_namaz_fatima | a namaz belongs in amals/نمازهای مستحب rather than duas/روزانه |
| namaz_baqir | amal_namaz_baqir | a namaz belongs in amals/نمازهای مستحب rather than duas/روزانه |
| namaz_sajjad | amal_namaz_sajjad | a namaz belongs in amals/نمازهای مستحب rather than duas/روزانه |
| namaz_hasan | amal_namaz_hasan | a namaz belongs in amals/نمازهای مستحب rather than duas/روزانه |
| namaz_sadiq | amal_namaz_sadiq | a namaz belongs in amals/نمازهای مستحب rather than duas/روزانه |
| amal_rajab_nisf | amal_026 | mid-Rajab amal belongs in amals/رجب; keeper has intro sections X lacks |
| mulhaq_ruqya_hajat_water | ruqya_hajat | a ruq'a for hajat belongs in other/حاجات rather than ملحقات |
| tg_MAFATIH10313_1463 | dua_tasbih_doshanbe | weekday tasbih belongs in duas/اذکار with all other dua_tasbih_* items; keeper status fixed |
| tg_MahdiMedia5_4231 | tg_MahdiMedia5_36366 | du'a on entering Ramadan belongs in amals/رمضان rather than duas/مناسبتی |
| amal_007 | dua_ya_man_arju | keeper (amals/اعمال ماهانه) has an item note X lacks, so only X can go |
| namaz_salman_rajab | amal_022 | Salman's Rajab prayer belongs in amals/رجب rather than اعمال ماهانه |
| ph_دعای_یا_علی_و_یا_عظیم | amal_060 | X has no category/subcategory; keeper in amals/رمضان has intro section |
| amal_dhu_qada | amal_149 | Dhu'l-Qa'da amals belong in amals/ذی‌القعده; monthAmal card repointed to keeper |
| mulhaq_dua_wada_ramadan | amal_133 | Ramadan farewell du'a belongs in amals/رمضان rather than ملحقات |
| dua_allahumma_adkhil_ala_ahl_alqubur | amal_061 | keeper (amals/رمضان, after-prayer du'a) has intro section X lacks |
| amal_eid_adha | amal_174 | Eid al-Adha belongs in amals/ذی‌الحجه; keeper has intro sections X lacks |
| dua_ch_031 | dua_asef | keeper (duas/مشهور) has item-level Arabic+translation X lacks |
| dua_ch_038 | tg_MAFATIH10313_637 | keeper in duas/مناجات with fuller title |
| dua_takhir_ajal | mulhaq_b531 | keeper (ملحقات) has an extra instruction section X lacks, so only X can go |
| dua_iftar | amal_066 | iftar du'a in amals/رمضان (both in Ramadan sections); dua_iftar_yamani folds into the same keeper |
| dua_iftar_yamani | amal_066 | keeper (amals/رمضان) has intro section X lacks |
| ghusl_jome | amal_ghusl_jome | Friday ghusl belongs in amals/جمعه و ایام هفته (X sat alone in اعمال هفتگی) |
| dua_mutalaa | mulhaq_dua_motalea | X has empty subcategory; keeper in ملحقات |
| amal_rajab_laylat_raghaib | amal_017 | Laylat al-Raghaib (first Thursday night of Rajab) belongs in amals/رجب rather than اعمال ماهانه |

Reference repointed: lib/services/library_service.dart monthAmal Dhu'l-Qa'da card amal_dhu_qada → amal_149. No other references to any deleted id (JSON/dart/kt).
Flipped vs the §A proposal (keeper chosen by section, both directions content-safe): ziyarat_hasan_doshanbe→ziyarat_ch_010, mulhaq_salawat_zarrab→dua_ch_001,
amal_rajab_mabath→amal_031, ziyarat_ch_004→ziyarat_ch_005, amal_rajab_shab1→amal_020, amal_rajab_laylat_raghaib→amal_017.
Section preference overridden by content (keeper holds a note/section X lacks): amal_027→amal_um_dawud and amal_007→dua_ya_man_arju (Rajab text kept in اعمال ماهانه),
ziyarat_dua_baad_aemma→dua_aliya_mazamin (kept in duas), dua_takhir_ajal→mulhaq_b531 (kept in ملحقات).

### s16b batch B — 13 deletions (Munajat Khamsa Ashar cross-section copies, all verbatim ERF 66–80)

| deleted X | keeper K | section reasoning |
|---|---|---|
| munajat_raghibin | munajat_raghebin | keeper has the source heading line (e.g. «مناجات پنجم: …») X lacks, so only X can go; Khamsa Ashar copy; X sat in مناسبتی |
| munajat_muftaqirin | munajat_moftagherin | keeper has the source heading line (e.g. «مناجات پنجم: …») X lacks, so only X can go; Khamsa Ashar copy; X sat in مناسبتی |
| munajat_mutasimin | dua_munajat_mutasim | keeper is the copy in duas/مناجات (Khamsa Ashar belongs with the munajat); X sat in مناسبتی |
| munajat_motasemin | dua_munajat_mutasim | keeper is the copy in duas/مناجات (Khamsa Ashar belongs with the munajat); X sat in مشهور |
| munajat_zahidin | munajat_zahedin | keeper has the source heading line (e.g. «مناجات پنجم: …») X lacks, so only X can go; Khamsa Ashar copy; X sat in مناسبتی |
| dua_munajat_zahideen | munajat_zahedin | keeper has the source heading line (e.g. «مناجات پنجم: …») X lacks, so only X can go; Khamsa Ashar copy; X sat in مناجات |
| munajat_muridin | munajat_moridin | keeper has the source heading line (e.g. «مناجات پنجم: …») X lacks, so only X can go; Khamsa Ashar copy; X sat in مناسبتی |
| munajat_taibin | munajat_taebin | keeper has the source heading line (e.g. «مناجات پنجم: …») X lacks, so only X can go; Khamsa Ashar copy; X sat in مناسبتی |
| dua_munajat_taibin | munajat_taebin | keeper has the source heading line (e.g. «مناجات پنجم: …») X lacks, so only X can go; Khamsa Ashar copy; X sat in مناجات |
| munajat_muhibbin | munajat_mohebbin | keeper has the source heading line (e.g. «مناجات پنجم: …») X lacks, so only X can go; Khamsa Ashar copy; X sat in مناسبتی |
| munajat_mutiin | munajat_motieen | keeper has the source heading line (e.g. «مناجات پنجم: …») X lacks, so only X can go; Khamsa Ashar copy; X sat in مناسبتی |
| munajat_shakirin | munajat_shakerin | famous Khamsa Ashar munajat kept in duas/مشهور with its siblings rather than مناسبتی (both content-equal) |
| munajat_shakin | dua_munajat_shakin | keeper is the copy in duas/مناجات; X sat in مشهور |

No references to any of these ids. Skipped: dua_munajat_raghibin→munajat_raghebin, dua_munajat_muftaqirin→munajat_moftagherin,
munajat_mutawassilin→munajat_motavasselin — content-safe, but these are three of the five batch-1 items the owner earlier said not to delete (not explicitly revoked) → owner to confirm.
Note: keeper munajat_raghebin has an empty subcategory (shows under a blank group); its siblings are in مشهور — owner may want subcategory set (not changed here).

### s16b Ghadir near-duplicates — not deleted (left for owner)
- dua_yawm_al_ghadeer (duas/روزانه) vs ziyarat_ch_001 (ziyarat/ائمه), both fixed from ERF 226: Arabic differs by «وهب لنا [من] لدنك» (dua_yawm_al_ghadeer lacks «من»)
  AND dua_yawm_al_ghadeer has its own item note («روز ۱۸ ذی‌الحجه؛ عیدالله الأکبر.») and a differently punctuated/written Arabic section 24 → not "all else identical", so
  under the owner rule it is not treated as an incomplete copy. Owner options: (a) fix dua_yawm_al_ghadeer's missing «من» verbatim from ERF 226 and keep both
  (one per section), or (b) delete dua_yawm_al_ghadeer after moving its one-line note into ziyarat_ch_001.
- tg_MAFATIH10313_714: two further word differences (lacks «عادل», «لا يطفى») and a different (numbered) Persian translation → keep.

### s16b remaining cross-section pairs
Only the three batch-1 X items above (dua_munajat_raghibin, dua_munajat_muftaqirin, munajat_mutawassilin) remain from §A; all are content-safe deletions
pending the owner's confirmation that the earlier "do not delete the five batch-1 items" instruction no longer applies.

### s16b statistics (docs/audit/DUPLICATES_s16b.md/.csv)
1814 items (s16: 1871). Exact identical-Arabic groups 112 groups / 283 items / 171 redundant copies (s16: 148/368/220). Near-duplicate pairs 132 (s16: 136).
Item-level redundant Arabic 24.5% (s16: 27.7%). Shared text (8-gram) 54.8%, redundant 36.9% (s16: 57.9% / 38.9%).

## s16c (owner-approved 2026-12-05 21:50: «اره عین منبع باشه»)

### s16c batch 1 — three batch-1 munajat copies deleted
| deleted | keeper | reason / checks |
|---|---|---|
| dua_munajat_raghibin | munajat_raghebin | normalized Arabic identical (945 chars), no translation/intro/note X lacks; keeper holds the source heading «مناجات پنجم: راز و نیاز دلدادگان» (ERF 70) X lacks, so only this direction is content-safe; X erfan_id/source_url copied into keeper JSON |
| dua_munajat_muftaqirin | munajat_moftagherin | identical (937), keeper holds heading «مناجات یازدهم: راز و نیاز نیازمندان» (ERF 76); erfan_id/source_url copied |
| munajat_mutawassilin | munajat_motavasselin | identical (544), keeper holds heading «مناجات دهم: راز و نیاز توسل جویان» (ERF 75); X note was only a stale placeholder («جای‌نگهدار — محتوا بعداً از مفاتیح تکمیل می‌شود»); erfan_id/source_url copied |
No references to these ids (JSON, lib/**/*.dart, native kt). Backups in docs/audit/deleted/. munajat_raghebin's empty subcategory left unchanged (not approved).

### s16c batch 2 — Ghadir: dua_yawm_al_ghadeer made verbatim with ERF 226 (owner «اره عین منبع باشه»)
Source: https://erfan.ir/mafatih226/ (raw HTML checked). Item kept (status fixed). Changes (all else already matched the source; و-spacing differences left as is):
- section 24 Arabic: «وَ هَبْ لَنَا لَدُنْكَ» → «وَ هَبْ لَنَا مِنْ لَدُنْكَ» (added «مِنْ»).
- section 10 Arabic: removed the non-source parenthetical «(عادلٌ)» after «عانِدٌ».
- section 18 Arabic: removed the non-source parenthetical «(لا يُطْفَیٰ)» after «لا يُطْفَأُ».
- sections 1–2 (Persian intro): replaced with erfan's intro verbatim (old text was another printing: «امیر المؤمنان»/«امیرالمؤمنین»، «به این نحو»/«به این شیوه و روش»، «نمایی»/«کنی»، «کردند»/«کرد», print page refs «[صفحه 863]»، «ص: 893»).
Heading section 0 left (heading only). Previous item: docs/audit/replaced/dua_yawm_al_ghadeer.json.
Not changed (outside this decision): ziyarat_ch_001 still carries the two parentheticals «(عادلٌ)», «(لا يُطْفَیٰ)» absent from ERF 226.

### s16c batch 3 — further same-title identical/contained duplicates (owner rules 2026-12-05)
| deleted | keeper | reason / checks |
|---|---|---|
| salawat_shaban | dua_salawat_shabaniya | cross-section; same title «صلوات شعبانیه», normalized Arabic identical (894), nothing X-only (symmetric); keeper in duas/صلوات (named salawat) rather than generic amals/اعمال ماهانه; both src yamani13 shabaniye |
| mulhaq_awdha_panjshanbe | dua_awza_panjshanbe | cross-section; same title «عوذه روز پنجشنبه», Arabic identical (645), X lacks nothing; keeper duas/حفظ also holds the heading line X lacks (only safe direction). Both still carry the ERF 16 «دعای روز پنجشنبه» text (mislabel, §D) — not fixed here |
| dua_zikr_safar | tg_MAFATIH10313_2931 | cross-section; same title «ذکر روزانه ماه صفر», Arabic identical (204), X lacks nothing; keeper in the Safar month subcategory (amals/صفر, ERF 173) and holds «منبع: مفاتیح الجنان» line X lacks |
| amal_namaz_ali | namaz_amir | cross-section; same title «نماز امیرالمؤمنین (ع)», X Arabic (138) and its intro/translation fully contained in keeper (ERF 23, 1381); only safe direction is X→K, so the fuller copy is keeper even though X sat in نمازهای مستحب |
| mulhaq_raf_faramoshi | dua_darman_faramoshi | cross-section; «دعای رفع فراموشی» = «درمان فراموشی» (same ERF 574 text), Arabic identical (130), X lacks nothing; keeper duas/حاجات holds an extra source line X lacks |
| azkar_nawm | dua_qabl_nawm | same section duas; «اذکار خواب» = «اذکار قبل از خواب» (same ERF 547 text), Arabic identical (40), X lacks nothing (its note was only a stale placeholder); keeper duas/اذکار holds an extra source passage |
No references (JSON, lib/**/*.dart, native kt) beyond the items themselves. Backups in docs/audit/deleted/.
Skipped in this pass (listed for owner):
- dua_ch_009 «سجده شکر» ⊆ mulhaq_sajda_shokr_reza (same title) — keeper candidate carries unrelated Telegram Nowruz-amal sections (🙌🏻 مفاتیح یمانی…) → not a clean keeper; dua_ch_009 is also identical to dua_ch_002 (different title, mislabel §D).
- mulhaq_b557 «عوذه عقرب» = mulhaq_c618 «عوذات عقرب و مار»; mulhaq_hirz_shuroor = mulhaq_ch_hirz_jin; dua_tulu_ghurub = dua_azkar_qabl_ghurub; amal_ch_280 = amal_dhu_hijja_mushtarak; mulhaq_d668 «اسناد حدیث کساء» = mulhaq_d670 — titles name different things → mislabel rule (no delete).
- Weekday tasbih/awza/zahra groups, amal_142/143/144, amal_097/099/amal_ramadan_shab1, amal_122/124, amal_170/172, amal_149/150, amal_189/269 — identical text under different titles → mislabel rule; most already review.
- Contained sub-parts (amal_051 ⊂ amal_046, amal_040 ⊂ amal_034, khawas_ayat ⊂ khawas_surahs, ziyarat_hussein_nisf_rajab ⊂ ziyarat_hussein_nisf_shaban, …) — different titled parts → §F, kept.

### s16c batch 4 — mislabeled weekday tasbih rebuilt verbatim (§D)
dua_tasbih_shanbe / dua_tasbih_yekshanbe / dua_tasbih_seshanbe held the ERF 11/12/14 «دعای روز …» text (present in dua_shanbe/dua_yekshanbe/dua_seshanbe; secloss = 0 sections lost).
Rebuilt verbatim from the same source pair used for dua_tasbih_doshanbe (s10): Arabic from the MahdiMedia5 posts «تسبيح يوم …» (المصباح للكفعمي), Persian from the MAFATIH10313 «ترجمه تسبیح روز …» posts:
| id | Arabic | Persian |
|---|---|---|
| dua_tasbih_shanbe | https://t.me/MahdiMedia5/245 | https://t.me/MAFATIH10313/1509 |
| dua_tasbih_yekshanbe | https://t.me/MahdiMedia5/291 | https://t.me/MAFATIH10313/1481 |
| dua_tasbih_seshanbe | https://t.me/MahdiMedia5/392 | https://t.me/MAFATIH10313/1437 |
Only channel headers/footers/emoji removed; source brackets (e.g. «[اسْتَسْلَمَ‏]») kept. Old items in docs/audit/replaced/. Status fixed. (Saturday Arabic also matches ahlolbait.com/content/8452 «تسبیح روز شنبه (مصباح المتهجد)» apart from minor variants.)
Same channels also hold the «عوذة/عوذه» texts (MahdiMedia5/244 Saturday; MAFATIH10313 1506 Sat, 1476 Sun, 1434 Tue, 1592 Thu, 1529 Fri) → next batch for the awza items.

### s16c batch 5 — mislabeled weekday «عوذه» items rebuilt verbatim (§D)
Each held the ERF «دعای روز …» text (identical to dua_<day>/amal_238; nothing lost — checked with secloss + ERF 11). Rebuilt from the source pair used for dua_awza_shanbe: Persian = MAFATIH10313 «ترجمه عوذه روز …», Arabic = the MahdiMedia5 post that translation links to (المصباح للكفعمي; the older undiacritized MahdiMedia5 343/391/158 posts are a different, Bihar-al-Anwar wording and were NOT used):
| id | Arabic | Persian |
|---|---|---|
| dua_awza_doshanbe | https://t.me/MahdiMedia5/10967 | https://t.me/MAFATIH10313/1460 |
| dua_awza_seshanbe | https://t.me/MahdiMedia5/11000 | https://t.me/MAFATIH10313/1434 |
| dua_awza_panjshanbe | https://t.me/MahdiMedia5/10838 | https://t.me/MAFATIH10313/1592 |
| mulhaq_awdha_shanbe | https://t.me/MahdiMedia5/10905 | https://t.me/MAFATIH10313/1506 |
| mulhaq_awdha_yekshanbe | https://t.me/MahdiMedia5/10936 | https://t.me/MAFATIH10313/1476 |
Batch-4 check: the tasbih translations link to MahdiMedia5 10040/9379/9905, whose normalized Arabic is identical to the 245/291/392 posts used.
Skipped: dua_awza_chaharshanbe (= dua_chaharshanbe text; Arabic exists at MahdiMedia5/443 but no MAFATIH10313 Persian found in posts 1220–1698) → still mislabeled; mulhaq_awdha_jome (⊂ amal_242/tg_MAFATIH10313_1547), mulhaq_awdha_doshanbe (902 chars, not identical to dua_doshanbe), mulhaq_awdha_chaharshanbe (holds ERF 448 weekday-namaz text) → need a closer look.

### s16c batch 6 — same-title duplicates exposed by batches 4–5
| deleted | keeper | reason / checks |
|---|---|---|
| dua_tasbih_shanbe | tg_MahdiMedia5_245 | same section duas/اذکار, same title; after the batch-4 rebuild the Arabic+Persian are fully contained in keeper (same MahdiMedia5/245 Arabic, same MAFATIH10313/1509 translation); keeper also has the post heading and «المصباح للكفعمي» source line X lacks |
| dua_tasbih_yekshanbe | tg_MahdiMedia5_291 | same section duas/اذکار, same title; after batch-4 rebuild fully contained in keeper (MahdiMedia5/291 + MAFATIH10313/1481); keeper has heading + source line |
| dua_tasbih_seshanbe | tg_MahdiMedia5_392 | same section duas/اذکار, same title; after batch-4 rebuild fully contained in keeper (MahdiMedia5/392 + MAFATIH10313/1437); keeper has heading |
| dua_awza_panjshanbe | tg_MahdiMedia5_1200 | same section duas/حفظ, same title; after batch-5 rebuild Arabic identical and translation contained in keeper; keeper has «منبع: المصباح کفعمی» line |
| mulhaq_awdha_shanbe | dua_awza_shanbe | cross-section, same title, fully identical after batch-5 rebuild (symmetric); keeper in duas/حفظ with the other weekday عوذه items rather than amals/ملحقات |
| mulhaq_awdha_yekshanbe | tg_MahdiMedia5_292 | same file amals, same title («عوذه/عوذهٔ روز یکشنبه»); after batch-5 rebuild fully contained in keeper (MahdiMedia5/292≡10936 + MAFATIH10313/1476); keeper in حرز و حفاظت (more related than ملحقات) and has heading |
Not deletable (X has a translation line K lacks): dua_awza_doshanbe vs tg_MahdiMedia5_1116/5859; dua_awza_seshanbe vs tg_MahdiMedia5_34380. The deleted copies (holding the verbatim rebuilt text) are saved in docs/audit/deleted/.

## s16d — protected title-duplicate group unlocked (owner, 2026-12-05 22:14: «ببین تو منبع به چه اسمی هستش همونو بزن بقیه حذف بشن»)

### Batch A1 — Friday group, زیارت وارث, Tuesday ziyarat
Shared text of amal_ruz_jome / amal_shab_jome / dua_jome_mafatih / dua_jome / dua_jome_ghadah_rida (102 identical sections) = the Mafatih **Quran section**: «فضیلت سوره ملک / سورة الملک / فضیلت سوره نبأ / سورة النبأ / فضیلت سوره اعلی / سورة الأعلی» (Ansarian Mafatih, https://erfan.ir/book/book/131/18 … /21; book pages ص 20/24/26), preceded by a stray tail of سورة الجمعة (آیات 9–11). None of the five titles names this text.
| item | action | source |
|---|---|---|
| dua_jome_mafatih | KEPT for the Quran-section text: title «سوره‌های ملک، نبأ و اعلی (با فضیلت)», moved duas/اذکار → duas/قرآن; source order restored (3 headings that sat one block early moved back; Mulk 28–30 and Naba 29–40 moved back into their surahs), scrape junk removed («ص: 20/24/26», «سوره … / پرهیزکار», «<DIV»), stray Jumu'a 9–11 tail dropped (old item in replaced/). Status review: Persian Quran translation still to be compared verbatim with erfan.ir/quran (fa_ansarian). | erfan.ir/book/book/131/18 |
| amal_ruz_jome | REBUILT verbatim from its own chapter ERF 20, title = source title «اعمال و دعاهای روز جمعه»; erfspec + manual end-markers for the long salawat (secs 37–38) + quoted Persian fragments folded back into the narrative; skeleton diff vs ERF 20 = only the reciter labels («پخش صوت: …»). Status fixed. | https://erfan.ir/mafatih20/ |
| dua_jome | REBUILT with the verbatim ERF 17 «دعای روز جمعه» text (sections of tg_MAFATIH10313_1547, ok vs ERF 17); note kept. Status fixed. | https://erfan.ir/mafatih17/ |
| dua_jome_ghadah_rida | REBUILT with its own dua «اللّٰهُمَّ صَلِّ عَلىٰ مُحَمَّدٍ وَآلِهِ وَهَبْ لِىَ الْغَداةَ رِضَاكَ…» (intro + dua) verbatim from ERF 19 (= amal_268 secs 58–59); the Sayyid Ahmad al-Hassan note kept. Status fixed. | https://erfan.ir/mafatih19/ |
| amal_shab_jome | DELETED → amal_268 (ERF 19 «اعمال و دعاهای شب جمعه», ok, verbatim). Its text is kept in dua_jome_mafatih; it had only a placeholder note. amal_268 retitled to the source title. | ERF 19 |
| tg_MAFATIH10313_1547 | DELETED → dua_jome (same title, same ERF 17 text; both duas/روزانه; keeper also has the note). | ERF 17 |
| ziyarat_warith_full | DELETED → ziyarat_wareth (31 identical sections; keeper has the source title «زیارت وارث» ERF 259 and a note; both ziyarat/مشهور). Keeper stays review (Qummi commentary question unchanged). | ERF 259 |
| ziyarat_sajjad_baqir_sadiq | DELETED → ziyarat_sajjad_baqir_sadiq_seshanbe (29 identical sections; keeper in ziyarat/هفتگی, referenced by Data.kt). | — |
| tg_MAFATIH10313_1452 | title set to source title «زیارت روز سه‌شنبه امام سجاد، امام باقر و امام صادق (ع)» (ERF 36, ok). | ERF 36 |
Left for later: ziyarat_sajjad_baqir_sadiq_seshanbe still holds a compilation of weekday-ziyarat/Kufa/Ghadir fragments (3 lines found in no other item: Persian of «إلهي أترانى…» sec 17, «بار خدایا از آنچه در گذشته…», Arabic «السلام عليك يا مولاي يا أمير المؤمنين يا أمين الله…» sec 28); the proper ERF 36 text is tg_MAFATIH10313_1452 — rebuild verbatim from ERF 36 and delete one only after those fragments are placed. dua_tasbih_jome / dua_tasbih_panjshanbe: daily-calendar scrapes (Ramadan day duas, Zarrab notes, dates) holding a tasbih translation that differs from tg_MahdiMedia5_189/159 (29/33 lines found nowhere else) → rebuild verbatim from the Telegram pair (MahdiMedia5 Arabic + MAFATIH10313 «ترجمه تسبیح روز …» post) before any dedup.

### Batch B1 — same-title groups, fully identical/contained (nothing lost)
Scan: 191 normalized-title groups (478 items) after A1. Only 8 pairs satisfy X ⊆ K with nothing lost; 7 deleted:
| deleted | keeper | reason |
|---|---|---|
| amal_216 | amal_jamadi1 | same title «اعمال ماه جمادی‌الاول», identical Persian-only text; X sat under the wrong month (ربیع‌الثانی); no جمادی subcategory, keeper in اعمال ماهانه |
| tg_MAFATIH10313_999 | amal_ch_291 | same title & section (نمازهای مستحب), contained |
| mulhaq_ch_khawas_meraj2 | dua_meraj_shan | cross-section, identical; keeper with the dua (duas/مشهور) |
| tg_MAFATIH10313_1617 | tg_MAFATIH10313_324 | «نماز شب نهم ماه رمضان», same section, contained |
| tg_MAFATIH10313_1625 | tg_MAFATIH10313_343 | «نماز شب یازدهم ماه رمضان», same section, contained |
| tg_MahdiMedia5_4914 | tg_MahdiMedia5_14540 | «نماز شب بیست‌ویکم ماه رمضان», same section, contained |
| tg_MahdiMedia5_4949 | tg_MahdiMedia5_14571 | «نماز شب بیست‌ودوم ماه رمضان», same section, contained |
Held: dua_ch_009 ⊆ mulhaq_sajda_shokr_reza (keeper has unrelated «اعمال روز نوروز» sections). Remaining 186 groups listed by class in docs/audit/SAMETITLE_s16d.md (33 same Arabic/different translation-notes, 50 containment with extra content, 103 different Arabic) — each needs a source check.

## s20

### B-1 batch 1 (same-title groups, owner rule B 2026-12-05)
- amal_ch_325 → tg_MAFATIH10313_240 («ذکر مستحب بعد از هر نماز شکسته واجب»): Arabic identical; keeper's intro + citation set verbatim to t.me/MAFATIH10313/240 (copied from X); keeper's dhikr translation is not in the post → flagged ترجمه_ماشینی; keeper already in تعقیبات نماز. Nothing lost.
- namaz_reza → amal_namaz_reza_prayer: both ERF 609; X was verbatim (cov2 only audio label), keeper lacked «دعاى آن حضرت:» and punctuation → keeper got X's sections verbatim; keeper in نمازهای مستحب. Nothing lost.
- namaz_askari → amal_namaz_askari_prayer: both ERF 612; keeper verbatim (cov2 only audio label); X had typos and lacked the «جمال الاسبوع» line; only X-extra = title line. Keeper in نمازهای مستحب.
- Checked, NOT deleted: amal_239 vs dua_doshanbe (dua_doshanbe = ERF 13 verbatim, 2 tiny diffs; amal_239 carries an extra Persian line «1- به تو دل میبندم و به تو پناه می آورم…» (likely translation of the Monday awdha) and a non-ERF translation → rebuild/locate its Telegram source first). dua_mujir (ERF 46, 12 small diffs) vs amal_ch_326 (different, non-source translation, 184 diff chunks) → candidate: fix dua_mujir verbatim, delete amal_ch_326 (owner rule B) — pending.
- Telegram repost pairs in B-1 (Shaban/Ramadan nights, شوال, مناجات شاکرین/عارفین, دعای چهارشنبه 8455/955 …): both are source posts with slightly different text → left (owner decision needed).

### s20 A-rest batch 2 (Telegram-source tasbih rebuilds)
- dua_tasbih_jome rebuilt verbatim: Arabic t.me/MahdiMedia5/189 (identical to the post linked from the translation, MahdiMedia5/10007), Persian t.me/MAFATIH10313/1534 «ترجمه تسبیح روز جمعه» (fixed; old calendar-scrape content backed up in docs/audit/replaced/dua_tasbih_jome.json).
- dua_tasbih_panjshanbe rebuilt verbatim: Arabic MahdiMedia5/159 (= linked MahdiMedia5/9972), Persian MAFATIH10313/1583 (fixed; backup replaced/).
- Deleted tg_MahdiMedia5_189 → dua_tasbih_jome, tg_MahdiMedia5_159 → dua_tasbih_panjshanbe (same Arabic; only extra = heading line = title).
- Kept (different translation, not deletable without owner): tg_MahdiMedia5_1227, tg_MahdiMedia5_9317 (تسبیح روز جمعه).
- Translation-post map found (MAFATIH10313 → linked MahdiMedia5 Arabic): tasbih سه‌شنبه 1437→9905, دوشنبه 1463→1297, یکشنبه 1481→9379, شنبه 1509→10040, جمعه 1534→10007, پنجشنبه 1583→9972; عوذه سه‌شنبه 1434→11000, دوشنبه 1460→10967, یکشنبه 1477→10936, شنبه 1506→10905, جمعه 1529→10871, پنجشنبه 1592→10838 (t.me/s data-post numbers +1; verify with tg.py). No عوذه چهارشنبه/تسبیح چهارشنبه translation found in 1395–1778.

### s20 batch 3 (عوذه روز جمعه)
- dua_awza_jome rebuilt verbatim: Arabic t.me/MahdiMedia5/10871 (linked from the translation post), Persian t.me/MAFATIH10313/1529 «ترجمه عوذه روز جمعه» (fixed; backup replaced/dua_awza_jome.json).
- Deleted tg_MahdiMedia5_190 → dua_awza_jome (identical Arabic; only extra = heading).
- Kept: tg_MahdiMedia5_1228 (different translation + Arabic variant «وَ وَ اللَّبْسِ»). mulhaq_awdha_jome (title عوذه, content = ERF 17 dua text; 1 Arabic line «وَحْدَكَ لَا شَرِيكَ لَكَ وَ لَا عَدِيلَ…» found in no other item) → next: check that line against ERF 17/dua_jome, then rebuild as awdha (= dua_awza_jome) and delete.

## s21

### s21 batch 1 (mislabelled «عوذه» copies of ERF pages)
- dua_doshanbe set verbatim to ERF 13 «دعای روز دوشنبه» (it lacked «وَ» before «آخِرَهُ»; letter-level compare with cached ERF 13 now differs only by the heading line = title) → fixed; old item docs/audit/replaced/dua_doshanbe.json.
- mulhaq_awdha_doshanbe → dua_doshanbe: X titled «عوذه روز دوشنبه» but its content was ERF 13 (the Monday dua) word for word; after the fix above the keeper holds exactly the same sections (lacks 0, no refs). The real Monday عوذه stays as dua_awza_doshanbe. Cross-section (amals/ملحقات → duas/روزانه, named dua → duas).
- mulhaq_awdha_chaharshanbe → mulhaq_c566: X titled «عوذه روز چهارشنبه» but content = ERF 448 «نمازهای ایام هفته» (whole page); sections byte-identical to mulhaq_c566, which carries the source title; same section amals/ملحقات; lacks 0, no refs (precedent: amal_shab_jome → amal_268, s16d).
- Checked, not changed: mulhaq_sajda_shokr_reza ⊇ dua_ch_009 (both t.me/MAFATIH10313/177; dua_ch_009 is the post verbatim) but the keeper-candidate also carries a Telegram «اعمال روز نوروز» text (10 lines) found in no other item (amal_223 is the different ERF 184 text) → owner decision. dua_mubin («دعای مبین», placeholder note) holds the ERF 46 دعای مجیر text identical to dua_mujir → owner decision (rebuild as a real «دعای مبین» if one exists, or delete).

### s21 batch 2 (same-title ERF pairs, letter-level compare with cached ERF pages)
- amal_namaz_hadi: added the missing source label «دعاى آن حضرت:» (ERF 611) → now letter-identical to ERF 611 (fixed). namaz_hadi → amal_namaz_hadi: X's only non-source text = heading «نماز حضرت هادی (ع)» (= title) and a garbled split «دعای آن حضرت:یَا»; X lacked the «جمال الاسبوع» citation; X note was the placeholder «جای‌نگهدار». Keeper in نمازهای مستحب (cf. s20 namaz_reza/namaz_askari).
- dua_yekshanbe set verbatim to ERF 12 (removed a duplicated «بِسْمِ اللّه» not in the source; only the heading line = title differs) → fixed. amal_238 → dua_yekshanbe: X = ERF 12 verbatim, identical to keeper (lacks 0); cross-section amals/اذکار و محافظت → duas/روزانه with the weekday duas.
- munajat_khaefin → munajat_khaifin (ERF 68 verbatim): X's only non-source text = heading «مناجات سوم: راز و نیاز ترسیدگان» and the typo «مناجات» for «مناجاة» in the Arabic heading. Keeper moved مناسبتی → مشهور beside the other مناجات خمس عشر items (munajat_taebin, munajat_rajin …).
- Checked, NOT deleted (owner decision): namaz_jawad vs amal_namaz_jawad (keeper = ERF 610 exact; X has heading + one extra word «أحبّائها» not in ERF 610 → variant reading would be lost). namaz_rasul vs amal_namaz_rasul (keeper = ERF 22 exact; X has a different Persian wording in places — «غافلی»/«فارغ شوی» — plus an extra closing sentence «و نیز از جمله آن نمازها نماز امیرالمؤمنین (ع) است» not in ERF 22). namaz_hussein/amal_namaz_hussein both carry a long dua not on ERF 604 (source unknown). namaz_jafar_tayyar/tg_MahdiMedia5_483 ≠ ERF 27.

### s21 batch 3 (verbatim fixes against cached ERF pages; no deletions)
- munajat_shabaniyeh, munajat_shabaniyya: sections set verbatim to ERF 101 (= amal_041, letter-identical). Removed non-source scrape errors: heading «مناجات ائمه … و مناجات شعبانیه هشتم», doubled words («فقلت ففعلت», «لم یدننی لم یدن», «لم تولنی لم تولنی»), «المعیب» (not in ERF 101) and one misplaced Arabic/Persian run (its Persian sentence «معبودم اگر محرومم کنی…» is in ERF 101 at its own place). Backups docs/audit/replaced/. Now three items carry identical ERF 101 text (amal_041 amals/شعبان, munajat_shabaniyeh duas/مشهور with note «…سید احمد الحسن (ع) نیز به خواندن آن توصیه کرده‌اند», munajat_shabaniyya duas/مناسبتی with note «مناجات معروف امامان در ماه شعبان») — notes differ, so no deletion without the owner.
- mulhaq_namaz_laylat_dafn rebuilt verbatim from the whole ERF 413 page (had «آل محمّد» for «خاندان محمّد» and stopped before «و به جاى فلان…», the second prayer's dua, its virtue and the Kaf'ami note). amal_ch_283 (same title, Telegram text, 0.23 of ERF 413) untouched.
- amal_tolue_ghorub: last section was the Persian instruction «مى‌خوانى تا «اَلْعَلِیُّ الْعَظِیمُ».» in the arabic field plus a non-source gloss → translation-only, now letter-identical to ERF 378.

### s21 batch 4
- amal_249: order fixed to ERF 386 (the Arabic «وعَلَيْكَ بِصَلاةِ الليْلِ …» stood before the whole intro; now intro up to «تا این‌که گفت:» → Arabic + «بر تو باد به نماز شب…»); text unchanged, letter-identical to ERF 386 (fixed). Open: its title «کیفیت نماز شب» names ERF 387, but the content is ERF 386 «فضیلت نماز شب»; namaz_shab (duas/روزانه) already holds ERF 386+387 (line-level lacks 0, Arabic not strictly contained due to spelling) → candidate: retitle to the source title or delete in favour of namaz_shab (next session / owner).
- Found (owner decision): dua_jome (s16d «verbatim ERF 17») has the Persian of Telegram post MAFATIH10313/1547, not the Ansarian translation of ERF 17; mulhaq_awdha_jome holds ERF 17 Arabic + Ansarian translation letter-identical. Proposed: set dua_jome verbatim to ERF 17 (from mulhaq_awdha_jome; the 1547 translation stays in docs/audit/deleted/tg_MAFATIH10313_1547.json) and then delete mulhaq_awdha_jome (nothing lost).

## s22 (owner approved all 9 open questions of s21 — «همه ش اوکیه», 2026-12-05 23:03)

### s22 batch 1 (owner Q1, Q2, Q6)
- dua_jome set verbatim to ERF 17 (Arabic + Ansarian translation, copied from mulhaq_awdha_jome which was letter-identical to cached ERF 17) → fixed; old item (Telegram 1547 translation) docs/audit/replaced/dua_jome.s22.json. Deleted mulhaq_awdha_jome → dua_jome (lacks 0, X⊆K, no refs).
- dua_mujir set verbatim to ERF 46: intro replaced by the source wording, non-source tail «(عَالِی) أَجِرْنَا مِنَ النَّارِ یَا مُجِیرُ» removed from sec 7 → letter diff vs ERF 46 = heading line only (fixed; backup replaced/dua_mujir.json). Deleted amal_ch_326 → dua_mujir (second non-source translation lost, owner Q2) and dua_mubin → dua_mujir (title «دعای مبین», content = old dua_mujir copy, placeholder note). Refs (home_screen.dart, HomeScreen.kt) already point to dua_mujir.
- Deleted namaz_jawad → amal_namaz_jawad (ERF 610) and namaz_rasul → amal_namaz_rasul (ERF 22); X's non-source variant words/sentences dropped per owner Q6; full JSON in docs/audit/deleted/.

### s22 batch 2 (owner Q3, Q8, Q9)
- Deleted amal_041 → munajat_shabaniyeh and munajat_shabaniyya → munajat_shabaniyeh (all three letter-identical ERF 101; lost only munajat_shabaniyya's note «مناجات معروف امامان در ماه شعبان» and the amals/شعبان + duas/مناسبتی placements; owner Q3). No code refs.
- amal_249 retitled to the source title «فضیلت نماز شب» (ERF 386), kept (owner Q8, option A).
- ziyarat_ch_001 set verbatim to ERF 226 (sections from dua_yawm_al_ghadeer; non-source «(عادلٌ)», «(لا يُطْفَیٰ)» and scrape slips gone). In both ziyarat_ch_001 and dua_yawm_al_ghadeer the misplaced «إِنَّ» was moved back before «اللّٰهَ اشْتَرىٰ» and the missing author's note «نویسنده گوید… غنیمت خواهند شمرد.» (end of the 2nd ziyarat) added as last section → letter diff vs ERF 226 = heading line + the page's 3rd ziyarat (not part of these items). The two items are now identical under different titles (زیارت غدیریه / دعای روز غدیر) → owner question in s23 prompt.
- munajat_raghebin subcategory '' → «مشهور».
- mulhaq_d624 «مناجات کشف ظلم» completed verbatim from the whole ERF 522 page (was shortened with «...»).
- New items (amals/ملحقات, verbatim whole page, letter-identical): mulhaq_erf524 «مناجات طلب حوائج» (ERF 524; note: the same text is also inside mulhaq_c680 «الوسائل الی المسائل», like its siblings 515–523), mulhaq_erf525 «حجاب حضرت امام جعفر صادق(ع) (دعای پرده نگهبان)» (ERF 525), mulhaq_erf528 «دعا برای رفع سختی‌ها و گرفتاری‌ها» (ERF 528 — source title; the page quotes «تعبیر الرؤیا» of Kulayni). Manifest rows added (now 1963 data rows).

### s22 batch 3 (owner Q4)
- New item tg_MAFATIH10313_1680 «اعمال روز نوروز» (amals/ماه‌های قمری و رومی, after amal_224), verbatim from t.me/MAFATIH10313/1680 (newer republish of 327; blank lines and channel footer dropped). The Arabic sajda dua has no Persian translation in the source (none added).
- Deleted mulhaq_sajda_shokr_reza → dua_ch_009 (post 177 verbatim): its Reza sajda text ⊆ keeper, its doubled «اعمال روز نوروز» text now lives in the new item; lacks vs keeper+new item = 0; no refs.

### s22 batch 4 (owner Q7, weekday عوذه/تسبیح variants)
- tg_MahdiMedia5_1200 (Thursday عوذه keeper) made verbatim: duplicated Persian «به نام خداوند بخشنده مهربان» removed → Arabic 10838 (=1200) + Persian MAFATIH10313/1592 (fixed; backup replaced/).
- Deleted (Arabic identical, or differing only by heading/source label/one doubled «وَ»; only their other Persian translation is lost, full JSON in deleted/): tg_MahdiMedia5_1116, tg_MahdiMedia5_5859 → dua_awza_doshanbe; tg_MahdiMedia5_34380 → dua_awza_seshanbe; tg_MahdiMedia5_44059 → tg_MahdiMedia5_1200; tg_MahdiMedia5_1227, tg_MahdiMedia5_9317 → dua_tasbih_jome; tg_MahdiMedia5_1228 → dua_awza_jome.
- HELD (not deleted although listed in Q7): tg_MahdiMedia5_985 and tg_MahdiMedia5_158 («عوذه روز پنجشنبه», amals/حرز و حفاظت) carry a longer Arabic recension not in the keeper (985: «وَأُعِيذُ نَفْسِي بِقُدْرَةِ اللهِ وَعِزَّةِ اللهِ…» + sources «بحار الأنوار»; 158: «أُعِيذُ نَفْسِي وَوَالِدَيَّ وَوَلَدِي وَجَمِيعَ مَا رَزَقَنِي رَبِّي…» + «يُرِيدُ اللهُ أَنْ يُخَفِّفَ عَنْكُمْ وَخُلِقَ الْإِنْسَانُ ضَعِيفاً»), so deleting them would lose Arabic text → new owner question.

### s22 batch 5 (owner Q5 — Telegram republish pairs: keep the newer post, delete the older)
Selection (tools: /workspace/work/s22/rep.py, rep3.py): same channel, same title, older post number < newer; every long Arabic section of the older is contained in the newer; every line of the older that the newer lacks is either a source/footnote/heading line or an edited-wording version matched ≥0.85 in the newer. 50 deletions (full JSON in docs/audit/deleted/). Lost content is limited to: source lines («روایت‌شده از امیرالمؤمنین علی (ع) در کتاب وسائل الشیعه», «از رسول الله (ص) در کتاب اقبال», «منبع: بحار الانوار…», «الجواب المنیر…»), Arabic headings («صلاة الليلة … من شهر رمضان»), and the older wording where the channel re-edited the Persian (notably tg_MahdiMedia5_13597, _3341, _265, _1384, _567 and the Sha'ban-night surah translations). Not included (different text, not a republish, or extra Arabic): 789/1951 احیای شب عرفه, 170/1845, 715/20204, 531/1747, the «روایت دوم» night prayers, 1109/7121/44243 دعای حزین, 7026/26442/40541 عرفه, 519/20687/40706 روز جمعه, 3758, 4974, MahdiMedia5 tasbih/awdha recensions (391/659, 292/1084, 245/1052/1253 …).
- tg_MahdiMedia5_9805 → tg_MahdiMedia5_33647 «پیوند با امام (صله امام)» (min line match 1.00)
- tg_MAFATIH10313_311 → tg_MAFATIH10313_1599 «نماز شب ششم ماه رمضان» (min line match 1.00)
- tg_MAFATIH10313_314 → tg_MAFATIH10313_1607 «نماز شب هفتم ماه رمضان» (min line match 1.00)
- tg_MAFATIH10313_319 → tg_MAFATIH10313_1610 «نماز شب هشتم ماه رمضان» (min line match 1.00)
- tg_MAFATIH10313_333 → tg_MAFATIH10313_1622 «نماز شب دهم ماه رمضان» (min line match 1.00)
- tg_MAFATIH10313_348 → tg_MAFATIH10313_1631 «نماز شب دوازدهم ماه رمضان» (min line match 1.00)
- tg_MAFATIH10313_441 → tg_MAFATIH10313_1650 «نماز شب پانزدهم ماه رمضان» (min line match 1.00)
- tg_MAFATIH10313_447 → tg_MAFATIH10313_1658 «نماز شب شانزدهم ماه رمضان» (min line match 1.00)
- tg_MAFATIH10313_457 → tg_MAFATIH10313_1666 «نماز شب هجدهم ماه رمضان» (min line match 1.00)
- tg_MAFATIH10313_462 → tg_MAFATIH10313_1669 «نماز شب نوزدهم ماه رمضان» (min line match 1.00)
- tg_MAFATIH10313_470 → tg_MAFATIH10313_1674 «نماز شب بیستم ماه رمضان» (min line match 1.00)
- tg_MAFATIH10313_483 → tg_MAFATIH10313_1692 «نماز شب بیست‌ودوم ماه رمضان» (min line match 1.00)
- tg_MAFATIH10313_491 → tg_MAFATIH10313_1698 «نماز شب بیست‌وسوم ماه رمضان» (min line match 1.00)
- tg_MAFATIH10313_504 → tg_MAFATIH10313_1714 «نماز شب بیست‌وپنجم ماه رمضان» (min line match 1.00)
- tg_MahdiMedia5_1042 → tg_MahdiMedia5_1454 «سفارش سید احمد الحسن (ع) به نماز شب» (min line match 1.00)
- tg_MahdiMedia5_1059 → tg_MahdiMedia5_32698 «حرز پیامبر (ص)» (min line match 1.00)
- tg_MahdiMedia5_472 → tg_MahdiMedia5_28093 «مناجات ششم: مناجات شاکرین» (min line match 1.00)
- tg_MahdiMedia5_9062 → tg_MahdiMedia5_29260 «سلام بر رسول خدا (ص) در سالروز رحلت» (min line match 1.00)
- tg_MAFATIH10313_357 → tg_MAFATIH10313_1641 «نماز شب چهاردهم ماه رمضان» (min line match 0.97)
- tg_MahdiMedia5_506 → tg_MahdiMedia5_20982 «کمترین مقدار نماز شب» (min line match 0.96)
- tg_MahdiMedia5_4743 → tg_MahdiMedia5_14395 «نماز شب شانزدهم ماه رمضان» (min line match 0.95)
- tg_MahdiMedia5_4814 → tg_MahdiMedia5_14453 «نماز شب هجدهم ماه رمضان» (min line match 0.95)
- tg_MahdiMedia5_1489 → tg_MahdiMedia5_2614 «تعیین نیمه شب» (min line match 0.95)
- tg_MahdiMedia5_759 → tg_MahdiMedia5_27835 «مناجات چهاردهم: مناجات المعتصمین» (min line match 0.95)
- tg_MahdiMedia5_7280 → tg_MahdiMedia5_40907 «اعمال عید غدیر» (min line match 0.94)
- tg_MahdiMedia5_682 → tg_MahdiMedia5_27727 «مناجات دوازدهم: مناجات العارفین» (min line match 0.94)
- tg_MAFATIH10313_270 → tg_MAFATIH10313_1522 «نماز شب بیست‌وسوم ماه شعبان» (min line match 0.93)
- tg_MahdiMedia5_4401 → tg_MahdiMedia5_14111 «نماز شب ششم ماه رمضان» (min line match 0.93)
- tg_MahdiMedia5_4676 → tg_MahdiMedia5_14337 «نماز شب چهاردهم ماه رمضان» (min line match 0.93)
- tg_MahdiMedia5_4780 → tg_MahdiMedia5_14423 «نماز شب هفدهم ماه رمضان» (min line match 0.93)
- tg_MAFATIH10313_258 → tg_MAFATIH10313_1478 «نماز شب سیزدهم ماه شعبان» (min line match 0.92)
- tg_MahdiMedia5_4538 → tg_MahdiMedia5_14220 «نماز شب دهم ماه رمضان» (min line match 0.92)
- tg_MahdiMedia5_1384 → tg_MahdiMedia5_7120 «دعا برای چهل مؤمن» (min line match 0.92)
- tg_MahdiMedia5_191 → tg_MahdiMedia5_30091 «آیات برای افزایش روزی» (min line match 0.90)
- tg_MAFATIH10313_263 → tg_MAFATIH10313_1504 «نماز شب هجدهم ماه شعبان» (min line match 0.90)
- tg_MahdiMedia5_606 → tg_MahdiMedia5_1103 «نماز شب دوشنبه» (min line match 0.89)
- tg_MahdiMedia5_567 → tg_MahdiMedia5_4758 «فضیلت خواندن آیة‌الکرسی» (min line match 0.89)
- tg_MahdiMedia5_13597 → tg_MahdiMedia5_35716 «اعمال شب نیمه شعبان» (min line match 0.89)
- tg_MAFATIH10313_272 → tg_MAFATIH10313_1530 «نماز شب بیست‌وپنجم ماه شعبان» (min line match 0.88)
- tg_MAFATIH10313_282 → tg_MAFATIH10313_1549 «نماز شب بیست‌ونهم ماه شعبان» (min line match 0.88)
- tg_MahdiMedia5_4469 → tg_MahdiMedia5_14164 «نماز شب هشتم ماه رمضان» (min line match 0.88)
- tg_MahdiMedia5_3341 → tg_MahdiMedia5_13263 «اعمال ماه شعبان» (min line match 0.88)
- tg_MAFATIH10313_273 → tg_MAFATIH10313_1535 «نماز شب بیست‌وششم ماه شعبان» (min line match 0.87)
- tg_MahdiMedia5_4572 → tg_MahdiMedia5_14249 «نماز شب یازدهم ماه رمضان» (min line match 0.87)
- tg_MAFATIH10313_265 → tg_MAFATIH10313_1510 «نماز شب بیستم ماه شعبان» (min line match 0.86)
- tg_MAFATIH10313_269 → tg_MAFATIH10313_1518 «نماز شب بیست‌ودوم ماه شعبان» (min line match 0.86)
- tg_MAFATIH10313_271 → tg_MAFATIH10313_1527 «نماز شب بیست‌وچهارم ماه شعبان» (min line match 0.86)
- tg_MahdiMedia5_4642 → tg_MahdiMedia5_14308 «نماز شب سیزدهم ماه رمضان» (min line match 0.86)
- tg_MahdiMedia5_265 → tg_MahdiMedia5_10699 «نمازهای شب یکشنبه» (min line match 0.85)
- tg_MahdiMedia5_14490 → tg_MahdiMedia5_37117 «دعای روز نوزدهم ماه رمضان» (min line match 0.85)

### s22 batch 6 (owner Q5, named pairs)
- amal_ch_300 → tg_MAFATIH10313_239 (same post 239 «روزه‌های مستحبی»; keeper has the full list, X lacked two fasts); keeper moved maaref/احکام و پرسش‌ها → amal/اعمال مناسبتی.
- tg_MahdiMedia5_6007 → tg_MahdiMedia5_11051 (republish «ذکر صلوات»; same Arabic, edited Persian).
- NOT done (same post, not a republish; the verbatim copy is the amal_ch_* item but the duas copy holds extra text → owner question): amal_ch_295/dua_parishani (post 110), amal_ch_281/dua_raf_shayatin (108; duas copy = 52% of post), amal_ch_289/dua_goshayesh_zanashuyi (121), amal_ch_306/dua_hijab_shayatin/tg_MAFATIH10313_114 (114), tg_MAFATIH10313_120/dua_hijab_koffar (120). 789/1951 احیای شب عرفه kept: different texts (channel message vs Zad al-Ma'ad quote).

### s22 batch 7 (same-title ERF groups, step 2)
- dua_tasbih_zahra: Persian set verbatim to ERF 350 (first half had older non-source wording) → letter diff = heading line only (fixed; backup replaced/). mulhaq_b513 (same title, practical dhikr card with counts «【۳۴ مرتبه】») kept — different text/structure.
- Checked, unchanged: dua_rizq_mulhaq = first of the five ERF 485 duas without the page's intro sentence «و آن پنج دعاست…» (in_src 1.000) — dua_rizq (2 secs) is a different/shortened text (in_src 0.40) → s23: decide whether dua_rizq_mulhaq should carry the whole ERF 485 page. mulhaq_istiqa_radi = ERF 560 verbatim; mulhaq_istiqa_tasbih ⊂ ERF 420 (one method of the page). mulhaq_c650 / tg_MahdiMedia5_13471 / tg_MahdiMedia5_32489 (دعای سریع‌الاجابه) vs ERF 496: all partial (0.42–0.91 in source); 13471/32489 are a MahdiMedia5 republish pair with edited wording (worst line 0.68) → not deleted. amal_um_dawud contains ERF 93 fully (plus much more); tg_MAFATIH10313_1367 is a short Telegram text (0.87 in ERF 93).

### s22 batch 8 (step 3: survey of all ok items with erfan_id vs cached ERF pages)
- Cached all 374 missing ERF pages (parallel fetchE). Survey (/workspace/work/s22/survey.py → survey.json): 468 ok items with an ERF page: 272 letter-identical, 21 with ≤3 diff ops, 35 = a part of a page (in_src ≥0.98, cov <0.9), 91 with in_src <0.9 (other source/translation).
- Fixed verbatim: adab_ihtidar («و» before «نزد محتضر», ERF 581), amal_018 + amal_019 («[بگذر که]», ERF 1011), dua_ada_dayn + mulhaq_dayn2 («هرگاه», «از تو», ERF 533).
- Then deleted (identical whole-page copies): mulhaq_dayn2 → dua_ada_dayn (ERF 533; keeper amals/حاجات), amal_018 → amal_019 (ERF 1011 «ثواب حج عمره در ماه رجب»).
- Left: amal_069 (دعای افتتاح) follows the owner-chosen yamani13 version (lacks the ERF intro line) — untouched. Remaining ≤3-op items differ by AI-added Persian glosses or reordered instruction lines (amal_171, amal_268, adab_namaz, mulhaq_taawidh_sahr, amal_180, talqin_mayyit, dafn_mayyit, mulhaq_c632, mulhaq_navishta_mayyit, amal_030, amal_namaz_kamele_jome, mulhaq_c600) → s23.
- dua_raf_shayatin → amal_ch_281 (same post 108; X = 52% of the post, fully inside the verbatim keeper; lacks 0).
- docs/audit/ERFSURVEY_s22.tsv: per-item letter diff of the ok items vs their cached ERF page (sorted by number of diff ops; NB: survey taken before batch 8 edits).
- dupstats docs/audit/DUPLICATES_s22: 92 exact groups (221 items, 129 extra copies); 116 near pairs; item-level redundant Arabic 21.5% (s21: 23.1%); shared 8-gram text 53.1% (s21: 54.2%).

## s23 (2026-12-05)
Owner rule 2026-12-05 23:34 (standing): «اگه اصل نسخه فرق داشت، اصل و ترجمه از تلگرام بیان؛ ولی اگه فقط ترجمه فرق داره، اولویتش مهم نیست از هر کدوم اوردی».

### Batch 1 — Thursday عوذه (owner 23:32: «عوذه پنجشنبه نسخه تلگرام قرار بگیره»)
- Source posts compared: t.me/MahdiMedia5/1200 (= 10838, Kafʿami text, Persian in t.me/MAFATIH10313/1592), t.me/MahdiMedia5/985 (same Kafʿami Arabic + extra paragraph «وَأعِيذُ نَفْسِي بِقُدْرَةِ الله…حَسْبُنَا الله وَ نِعْمَ الْوَكِيلُ», sources المصباح للكفعمي + بحار الانوار; no Persian in the post), t.me/MahdiMedia5/158 (different, undiacritized recension «أعيذ نفسي ووالدي وولدي…» with extra Qur'anic clauses; no Persian). No MAFATIH10313 post links to 985 or 158 (all ~2380 posts scanned).
- Keeper: tg_MahdiMedia5_985 — Arabic already word-for-word = post 985 (only the trailing «وَ» of sec 2 moved to sec 3, text unchanged); Persian secs 0–3 = MAFATIH10313/1592 verbatim (was an unsourced translation; old item in replaced/tg_MahdiMedia5_985.json); sec 4 (Bihar paragraph) keeps its earlier translation (no Telegram translation exists). Moved amals/other/حرز و حفاظت → duas/حفظ (with the other weekday عوذه items, at 1200's old position). Status fixed.
- Deleted: tg_MahdiMedia5_1200 → tg_MahdiMedia5_985 (Arabic ⊂ keeper, Persian merged; only lack = label «منبع: المصباح کفعمی», keeper has «منابع: المصباح کفعمی؛ بحار الانوار…»). No references in JSON/dart/kt.
- Kept: tg_MahdiMedia5_158 — different recension with unique passages not in post 985 (owner asked to keep both in that case).

### Batch 2 — ERF-survey leftovers + Arafa cluster
- ERFSURVEY ≤3-op items checked with xextra (amal_171, amal_268, adab_namaz, mulhaq_taawidh_sahr, amal_180, talqin_mayyit, dafn_mayyit, mulhaq_c632, mulhaq_navishta_mayyit, amal_030, amal_namaz_kamele_jome, mulhaq_c600, munajat_motavasselin, munajat_moftagherin): the only differences are AI glosses of inline Arabic phrases (allowed: Arabic without a source translation), a short label one fragment away, or the Persian header line → no change, manifest note only.
- dua_arafeh «تکمله دعای امام حسین (ع) در روز عرفه» and dua_arafa_hussein «دعای عرفه امام حسین (ع)» were identical copies of the night-of-Arafa du'a «اللّهمّ يا شاهد كلّ نجوى» (ERF 158; amal_167 is verbatim ERF 158), i.e. mislabeled. dua_ch_027 «دعای رسول الله(ص) در روز عرفه» actually held Imam Husayn's Arafa du'a (old-print mix of ERF 159 intro + ERF 160, partly AI translation).
  - dua_arafa_hussein rebuilt verbatim from ERF 160 (page title = item title; 61 sections, letter-identical incl. the Ibn Tawus addition). fixed.
  - dua_arafeh deleted → tg_MAFATIH10313_88 (the Telegram تکمله, Telegram-first). dua_ch_027 deleted → tg_MAFATIH10313_798 (the Telegram «دعای رسول الله (ص) در روز عرفه»). Lost only old-print variants (spelled-out «طاها/ياسين/كاف ها يا عين صاد…», some Persian wording) — backups in deleted/ and replaced/.
  - Note: the Telegram تکمله posts differ: MahdiMedia5/7038 = ERF 160 letters; MAFATIH10313/88 has ~17 variant readings (kept as its own item).

### Batch 3 — mislabeled ضراب copies + Telegram reposts
- dua_salawat_askari, dua_salawat_sajjad_seshanbe, dua_salawat_fulk → salawat_zarrab: all three held the same صلوات ابوالحسن ضراب (t.me/MAFATIH10313/75–76) under unrelated titles; Arabic ⊂ keeper, lacks 0 (nothing lost). Real Askari salawat = tg_MahdiMedia5_164 / 10206; no source text found for «صلوات بر امام سجاد در روز سه‌شنبه» or «صلوات کشتی نجات».
- Sahifa du'a 4 reposts: tg_MahdiMedia5_171, 5360, 2187 → tg_MahdiMedia5_27418 (newest; same Arabic apart from channel promo/source-label words; only AI/Persian translations differ — owner rule 23:34: translation-only differences don't matter).
- Zaynab ziyarat «المفجعة للقلوب»: tg_MahdiMedia5_2648 → tg_MahdiMedia5_12891 (identical Arabic; only translation differs).

### Batch 4 — exact-Arabic pairs whose only difference is the Persian translation (owner rule 23:34)
Check per pair: same normalized Arabic body; X has no instruction/intro/note line (Persian outside an Arabic section's translation) missing from K; refs 0. Deleted X → K:
tg_MahdiMedia5_715→tg_MahdiMedia5_20204, tg_MahdiMedia5_955→tg_MahdiMedia5_8455, tg_MahdiMedia5_268→tg_MahdiMedia5_33647, tg_MahdiMedia5_277→tg_MahdiMedia5_8361, tg_MahdiMedia5_1417→tg_MahdiMedia5_20113 (مناجات شاکین), tg_MahdiMedia5_1541→tg_MahdiMedia5_20081 (مناجات شاکرین), tg_MahdiMedia5_2349→tg_MahdiMedia5_22198, tg_MahdiMedia5_7121→tg_MahdiMedia5_1109 (دعای حزین), tg_MAFATIH10313_66→dua_zakhireh, tg_MAFATIH10313_1551→dua_panjshanbe, tg_MAFATIH10313_1499→dua_yekshanbe (keepers carry the ERF/Ansarian translation; the posts' Persian is lost — allowed by the rule; backups in deleted/), dua_ch_035→tg_MAFATIH10313_1521, dua_ch_030→tg_MAFATIH10313_178, tg_MAFATIH10313_127→dua_meraj, tg_MAFATIH10313_176→dua_ch_033.
Skipped (instruction/intro lines differ both ways, or titles mark a different narration): tg_MAFATIH10313_259/1482, 264/1507, 531/1747, 616/1852, amal_195/tg_MAFATIH10313_893, tg_MAFATIH10313_984/tg_MahdiMedia5_1109 (header line), tg_MahdiMedia5_894/10328 and 968/10388 («روایت دوم» titles, same Arabic and source post).

### Batch 5 — identical same-thing pairs (lacks 0, no instruction/note loss)
- dua_ch_002 → dua_ch_009 (post MAFATIH10313/177 is titled «دعای امام رضا (ع) در سجده شکر»; source title wins).
- dua_qamus_sayfi (post 59) → dua_qamus (repost 124, newer).
- dua_tazayeghat_yamani → dua_ya_man_iza (duas/مشهور; referenced by dua_corrections.json).
- mulhaq_c552 → mulhaq_c550 (both = whole ERF 438 «نماز استغاثه»).
- mulhaq_b557 → mulhaq_c618 (both = whole ERF 480 «دعا و وردهای دفع عقرب و مار»).
- ziyarat_fatima → ziyarat_fatima_yekshanbe (both = ERF 33 «زیارت روز یک‌شنبه حضرت زهرا (س)»; general Fatima ziyarat stays as tg_MAFATIH10313_2390).
Left for owner/source work: azkar_hifz_yamani/dua_hifz_1 (post MahdiMedia5/19620 «دعاء للحفظ» from the Prophet — both titles differ from the source), dua_ch_024/dua_ch_029 (their source_url MAFATIH10313/2586 is a Baqir ziyarat — wrong link), mulhaq_d668/d670 (post 57 «حدیث کساء»), mulhaq_b555 (owner: keep as is), page-split sub-items of one ERF page (amal_122/124, amal_shaban_mawlid/amal_049, amal_rajab_ruz1/amal_022, amal_220/222, mulhaq_wasaya/ahd_mayyit, mulhaq_d662/dua_royat_janaza, adab_ihtidar/mulhaq_d660, adab_dukhul_manzil/mulhaq_c624, amal_dhu_hijja_mushtarak/amal_ch_280, amal_226/225, ruqya_hajat/mulhaq_b499, salawat_mukhtasar/dua_salawat_wali_amr: the sub-item holds the whole page; fix = trim each to its own part verbatim, or delete into the whole-page item).

### s23 wrap-up
- dupstats docs/audit/DUPLICATES_s23: 71 exact groups (176 items, 105 extra copies; s22 92/129); 105 near pairs (s22 116); item-level redundant Arabic 19.4% (s22 21.5%); shared 8-gram text 51.4% (s22 53.1%).
- Earlier "Telegram Arabic replaced by ERF" check (owner 23:33–23:34): 0 confirmed cases across replaced/ (24 items with changed Arabic) and deleted/ (Telegram items deleted for a non-Telegram keeper); details in HANDOFF_PROMPT_s24.txt.
- Telegram↔ERF same-text conflicts with differing Arabic: tools in /workspace/work/s23/tgconf.py (182 overlapping pairs, ~20 high-overlap) → s24 step 1.
- Batch 6: Sahifa reposts tg_MahdiMedia5_223, 13366, 2221 → tg_MahdiMedia5_27561 (du'a 5) and tg_MahdiMedia5_573, 2488 → tg_MahdiMedia5_27777 (du'a 12): same Arabic body (only promo/«كتاب»/basmala/heading «دعائه/دعاؤه»), no instruction loss, translation-only differences.

## s24

Owner rule (2026-12-05 23:34): if the Arabic differs between the Telegram post and Mafatih/ERF → Arabic and translation from Telegram; if only the translation differs → either is fine.

### s24 batch 1 — Khams-Ashar munajats (Telegram-first Arabic)
Keepers keep their place/ids; Arabic replaced word-for-word by the newest Telegram repost (re-split on the keeper's section boundaries, letters-identical to the post body); translation kept = Ansarian/ERF (posts have no translation). Channel epigraph «لا تفوتك أدعية الصحيفة السجادية…» / attribution «الإمام أحمد الحسن(ع) التيه أو الطريق الى الله ص٤٨» not copied (banner present in 60+ items). Backups docs/audit/replaced/<id>.s24.json.
- munajat_arefin (ERF 77) ← t.me/MahdiMedia5/27727 (real difference: المصافاة→المصافات). Deleted (same Arabic body, only own translation + banner): tg_MahdiMedia5_27727, 2518, 1742, 9462.
- munajat_shakerin (ERF 71) ← 28093 (ERF «وجب عليّ» vs Telegram «وجب»). Deleted: tg_MahdiMedia5_28093, 2144, 20081.
- dua_munajat_mutasim (ERF 79) ← 27835 (اللاجين→اللاجيين). Deleted: tg_MahdiMedia5_27835, 2597.
- dua_munajat_shakin (ERF 67) ← 20113 (تسرها→يسرها, مشيئتك). Deleted: tg_MahdiMedia5_20113, 9154.
- Check per deletion: Arabic core (from first «إلهي/اللهم» to «الراحمين») letter-identical to keeper; refs 0.

### s24 batch 2 — Telegram-first on 3 same-text conflicts
- mulhaq_d624 «مناجات کشف ظلم» (ERF 522): Arabic ← t.me/MAFATIH10313/154 verbatim (ERF «أخمد/جبال/الغمّاء/حيوة» vs post «أحمد/حبال/الغناء/حياة», «فابتر (فابتزّ)»); post heading «دعای امام محمد جواد علیه السلام جهت برطرف شدن ظلم و ستم» added as section 0; Ansarian translation kept (post has none). Deleted dua_ch_047 (TG copy of post 154 with no translation, only the channel tag) → mulhaq_d624.
- amal_093 (ERF 122) deleted → tg_MahdiMedia5_36366 (= post 36366/4231; Arabic «اللهم إن هذا شهر رمضان» vs ERF «إنه قد دخل»; X lacked only its Ansarian translation). refs 0.
- dua_sahifeh_7: Arabic verbatim t.me/MAFATIH10313/78 (incl. «[سُنَّتِكَ]», bracketed ending); ERF 61 intro (حضرت هادی / کفعمی) merged verbatim as section 0. Deleted dua_al_khawf (ERF 61 copy, «فصلّ»/spacing variants; lacked only its translation) → dua_sahifeh_7. tg_MAFATIH10313_87 (post 87, different recension) kept.
- Checked, unchanged (ERF item is a larger page of which the Telegram text is a part → not replaced, per s24 step 1): dua_ch_012 ⊂ amal_156 (ERF 879, spacing only), dua_ch_004 vs amal_003 (ERF 83 page holds several Rajab du'as).

### s24 batch 3 — ERF 500 حرز امام زین العابدین (4 copies → 1)
- Keeper mulhaq_hirz_shuroor (amals/ملحقات, next to the other Imams' حرز), title → source title «حرز امام زین العابدین حضرت سجاد(ع)» (owner decision A).
- Deleted: awdha_general «عوذه‌های عمومی» and mulhaq_ch_hirz_jin «حرز حفظ از شر جنیان» (identical copies, lacks 0); hirz_shorur (same text + same Ansarian translation; Arabic differs only in hamza seat/spacing «اخسئوا/اخسؤا», «و الشياطين»; its title/link came from t.me/MAFATIH10313/5, a Persian star-of-David post that does not hold this text). refs 0.
- Telegram check: t.me/MahdiMedia5/62 «أحراز» is a multi-hirz post with a longer recension of the Sajjad hirz (extra verses «وعنت الوجوه…»); it is not in the app as its own item → not imported (would need owner approval to add).
- Checked, no action (ERF item = larger page or orthography only): tg_MAFATIH10313_1680 ⊂ amal_223 (ERF 184), tg_MAFATIH10313_2072 vs amal_096 (ERF 125 page), tg_MahdiMedia5_17078 vs ziyarat_fatima_yekshanbe (ERF 33; أسألك/أسئلك hamza spelling; post adds a second recension).

### s24 batch 4 — نماز امیرالمؤمنین (ع)
- namaz_amir (ERF 23, duas/روزانه): Arabic differs from Telegram (post «أيا ربّاه», extra «يا متحنّن», «بك», «خلقي/خلفي», closing «ثمّ قال (ع)…») → prayer/narration/du'a = t.me/MahdiMedia5/202 (word-identical, checked against the post), Arabic + translation of tg_MahdiMedia5_202; ERF-only tail kept verbatim (author's note «نویسنده گوید…» + Friday salawat «اللّٰهُمَّ صَلِّ عَلَى النَّبِيِّ الْعَرَبِيِّ وَآلِهِ» with its hadith). Deleted tg_MahdiMedia5_202 → namaz_amir (lacks 0, refs 0).
- Checked, no action: dua_sayfi_saghir vs dua_ism_azam_amir (different du'as sharing a passage).

### s24 batch 5 — Safar cluster (ERF 173)
- amal_safar (اعمال ماهانه) deleted → amal_199 (subcategory «صفر»; identical ERF 173 copy, lacks 0); keeper title → source title «نحسی ماه صفر و راه رفع آن»; lib/services/library_service.dart monthAmal Safar card → amal_199.
- tg_MahdiMedia5_17840 deleted → tg_MahdiMedia5_42598 (newer repost, same Arabic, only translation differs); keeper source_url corrected to /42598.
- amal_ch_296 deleted → tg_MAFATIH10313_2931 (same post text; X had no translation, only the slogan «السلام علی الحسین» and channel tag).
- Kept: amal_199 (ERF page: Persian intro + Ibn Tawus line) and tg_MahdiMedia5_42598 (Arabic intro + zikr) and tg_MAFATIH10313_2931 (Persian channel post) — zikr Arabic identical, no Arabic conflict; different presentations.

### s24 batch 6 — un-split ERF page copies (step 2; owner decision A)
Keeper per ERF page = the copy holding the whole page; titles set to the ERF source title where the keeper had a sub-title. All deletions: X ⊆ K in Arabic, lacks 0 (or only a re-split line / the page title), refs 0.
- ERF 135 «اعمال شب بیست و سوم ماه رمضان»: amal_124 → amal_122 (retitled). amal_123 (cut sub-part «دعای سلامتی امام زمان») kept.
- ERF 105: amal_shaban_mawlid → amal_049 (identical ziyarat sub-part, keeper in «شعبان»); amal_047 → amal_048.
- ERF 89: amal_022 → amal_rajab_ruz1. ERF 183: amal_222 → amal_220 (letter-identical Arabic).
- ERF 578 «اهمیت و آداب وصیت کردن»: mulhaq_ahd_mayyit → mulhaq_wasaya (retitled). ERF 586: mulhaq_dua_royat_janaza → mulhaq_d662.
- ERF 581: mulhaq_d660 → adab_ihtidar. ERF 483 «دعاهای وقت بیرون آمدن از منزل»: mulhaq_c624 → adab_dukhul_manzil (retitled).
- ERF 890: amal_ch_280 → amal_dhu_hijja_mushtarak (monthAmal card; title kept). ERF 185 «اعمال ماه های رومی (شمسی)»: amal_226, amal_229 → amal_225 (retitled).
- ERF 337: mulhaq_b499 → ruqya_hajat (retitled «نامه‌ای که برای حاجت می نویسند و در آب جاری یا چاه می اندازند»).
- ERF 676: salawat_mukhtasar «صلوات‌های موجز» (mislabeled; held ERF 676 letters) → dua_salawat_wali_amr. Telegram MahdiMedia5/195 vs ERF 676: only «و» spacing + heading → no Telegram conflict.
- Left for s25: ERF 159 Arafa group (amal_169 page vs amal_arafah/amal_170/amal_172 — each side has paragraphs the other lacks).
(Correction: batch 6 = 14 deletions, not 15 as in its commit message.)

### s24 batch 7 — Ramadan daily du'as page, Shawwal / Dhu-l-Qa'da / Ramadan-hilal page copies
- amal_139 rebuilt word-for-word from the whole ERF 147 «دعاهای مختصر هر یک از روزهای ماه رمضان» (intro, 30 daily du'as + Ansarian translation, author's closing note; «روز …:» labels as own sections; split checked letter-identical to the cached page) — it held only day 1 + a non-source note. Title = source title.
- Deleted day-1 copies (mislabeled, contained in amal_139, lacks 0): amal_097 «غسل روز اول رمضان», amal_099 «نماز روز اول رمضان» (real texts in amal_096 = ERF 125), amal_ramadan_shab1 «اعمال شب اول رمضان» (real text = ERF 122, amal_088).
- ERF 148 «اعمال شب عید فطر»: amal_142, amal_143, amal_144 → amal_shawal (monthAmal card). ERF 648: amal_150 → amal_149 (monthAmal card). ERF 122: amal_089 → amal_088. All lacks 0, refs 0.
- Left: amal_ch_277 «دعای استهلال ماه صفر» and amal_ch_271 «اعمال ذی‌القعده و ذی‌الحجه (توصیه یمانی)» hold ERF 122 / ERF 648 text under titles of other (channel) texts → mislabeled; need their MAFATIH10313 posts (not deleted).

### s24 batch 8 — whole-page copies found by /workspace/work/s24/pagedup.py (X ⊆ K, ≥60% of K, lacks 0, refs 0)
- ERF 159: amal_172 «دعای امام حسین(ع) در روز عرفه» (mislabeled; real du'a = dua_arafa_hussein / ERF 160) and amal_170 «صلوات روز عرفه» → amal_arafah.
- ERF 162: amal_ghadir (partial page copy) → amal_178 «فضیلت و اعمال روز عید غدیر». (Not the owner's open Ghadiriyya question.)
- ERF 10: dua_azkar_qabl_ghurub → dua_tulu_ghurub (retitled «دعاهای زمان طلوع و غروب آفتاب»).
- ERF 482: mulhaq_three_sleep → mulhaq_b555 (retitled «دعاهای زمان خوابیدن و بیدار شدن»).
- ERF 485: dua_rizq_mulhaq (partial) → mulhaq_c628.
- ERF 490: dua_sahm, mulhaq_taawidh_head → dua_shifa_marad (retitled «دعاهای برطرف شدن دردها و بیماری ها») — closes the s15 open items.
- ERF 510: amal_100 → mulhaq_c672 (retitled «دعای رسول خدا، حضرت محمد(ص) برای امان از جن و انس»).
- ERF 831: amal_075, amal_ch_282 → amal_ramadan_iftar.
- Left (identity questions, not deleted): ERF 11 dua_zikr_akhir_panjshanbe = dua_shanbe text; ERF 13 dua_zahra_doshanbe/seshanbe = Monday du'a text; ERF 386 night-prayer group (amal_249 owner-kept; amal_189 «نماز شب اول محرم», amal_269 «نماز شب دوشنبه», amal_ch_297, mulhaq_b563, mulhaq_ar_dua_hazin hold the same page text under titles of other real texts); ERF 361 mulhaq_b537/dua_la_hawla; ERF 413 namaz_mayyit; ERF 545 khawas_ayat/khawas_surahs (source_url probably wrong); ERF 678 mulhaq_c626 ⊂ mulhaq_b509; ERF 180 amal_jamadi2 ⊂ amal_217 (keeper would be outside the month).

### s24 batch 9 — identical same-thing pairs (/workspace/work/s24/eqscan.py)
- mulhaq_d668 → mulhaq_d670 (t.me/MAFATIH10313/57; keeper title → source heading «متن حدیث شریف کساء یمانی»).
- mulhaq_c612 «آیه سخره» → mulhaq_c610 «برای دفع شیطان و جادوگران و جنیان».
- azkar_hifz_yamani → dua_hifz_1 (t.me/MahdiMedia5/19620; keeper title → «دعاء للحفظ»).
- dua_arbia_amir → dua_chaharshanbe (Wednesday du'a, post 1701).
- Left (identity unclear / needs source): dua_awza_chaharshanbe (Wednesday عوذه title, holds the Wednesday du'a), dua_zahra_doshanbe/seshanbe (ERF 13 text), dua_zikr_akhir_panjshanbe (ERF 11 text), dua_ch_024/dua_ch_029 (identical text under «خلاصی از زندان… حضرت زهرا» vs «دعای حضرت یوسف»; source_url MAFATIH10313/2586 wrong), dua_ayat_rizq/zekr_afzayesh_rizq_2 (identical yamani13 doaimammahdi extract), ERF 386 night-prayer group, amal_ch_271/amal_ch_277 (channel titles over ERF 648/122 text).

### s24 batch 10 — ERF 569 «اللهم عرفني نفسك»
- mulhaq_dua_ghaybat2 rebuilt in source order = ERF 569 (letters equal to the cached page); title → «دعای «اللهم عرفنی نفسک» برای زمان غیبت». Deleted dua_ghaybat (empty subcategory, non-verbatim translation, non-source note).
- Checked, left: ziyarat_rasul (= ziyarat_rasul_shanbe text, ERF 31, but generic title of the general Prophet ziyarat → needs its own ERF page), ziyarat_sahib_zaman (placeholder note; = ziyarat_mahdi_jome text, post 194), dua_tahsin/dua_tahsin_ahmad, amal_233/tg_MAFATIH10313_1025, amal_224/tg_MAFATIH10313_338 (each side has lines the other lacks), ziyarat_sajjad_baqir_sadiq_seshanbe (6 lines found in no other item incl. Ghadir/Kufa fragments → not deleted).

### s24 batch 11 — Sahifa reposts (MahdiMedia5)
- tg_MahdiMedia5_1385 → tg_MahdiMedia5_28674 (du'a 32; keeper source_url corrected to /28674); tg_MahdiMedia5_744 and tg_MahdiMedia5_2714 → tg_MahdiMedia5_27965 (du'a 17). Arabic body letter-identical once the channel banner «لا تفوتك…», basmala and the «الإمام أحمد الحسن(ع) (كتاب) التيه…» attribution are removed; X differs only in its translation.

### s24 wrap-up
- dupstats docs/audit/DUPLICATES_s24 (before batch 11): 50 exact groups (121 items, 71 extra copies; s23 71/105); 85 near pairs (s23 105); item-level redundant Arabic 17.1% (s23 19.4%); shared 8-gram text 49.8% (s23 51.4%).

## s25 (2026-12-06)

### s25 batch 1 — owner answers Q1/Q3/Q4/Q6 (2026-12-06 00:23)
- Q1: dua_yawm_al_ghadeer → ziyarat_ch_001 (word-for-word identical, ERF 226; only the short note «روز ۱۸ ذی‌الحجه؛ عیدالله الأکبر» lost, accepted). tg_MAFATIH10313_714 NOT deleted: it carries the Telegram post's own Persian intro, per-paragraph Persian headings and its own translation (58 lines absent from ziyarat_ch_001) → reported to owner.
- Q3: dua_parishani → amal_ch_295 (post 110), dua_goshayesh_zanashuyi → amal_ch_289 (post 121), dua_hijab_shayatin and tg_MAFATIH10313_114 → amal_ch_306 (post 114), dua_hijab_koffar → tg_MAFATIH10313_120 (post 120). Extras (machine verse translations, star-of-David commentary, one dhikr translation, «مؤلف گوید…»+Ibrahim verse) dropped as accepted.
- Q4: tg_MAFATIH10313_789 and tg_MAFATIH10313_1951 both stay (no change).
- Q6: ziyarat_sajjad_baqir_sadiq_seshanbe → tg_MAFATIH10313_1452 (ERF 36); weekday references in lib/services/library_service.dart and native Data.kt repointed to ziyarat:tg_MAFATIH10313_1452.
- Kit fix: refs() now also matches the «file:id» form ('ziyarat:…'); a full scan found no dangling «file:id» references from earlier sessions.

### s25 batch 2 — Q5 mislabeled titles whose real text is already an item
Searched the full MAFATIH10313 channel (posts 1–3268 indexed from t.me/s pages) by title words. For these titles the real text is already a verbatim Telegram/ERF item, so the mislabeled copy was removed (its wrong copied content exists in other items — orphan check 0):
- amal_189 «نماز شب اول محرم» → tg_MAFATIH10313_871 (post 871 «اعمال شب اول محرم», اقبال).
- amal_269 «نماز شب دوشنبه» → tg_MahdiMedia5_1103 (post 1103 «صلاة ليلة الاثنين»).
- mulhaq_ar_dua_hazin «دعای حزین پس از نماز شب» → tg_MAFATIH10313_984 (post 984; also tg_MahdiMedia5_1109).
- amal_ch_277 «دعای استهلال ماه صفر» → tg_MAFATIH10313_942 (post 942, اقبال).
- dua_ch_024 «دعا برای خلاصی از زندان (حضرت زهرا)» → tg_MAFATIH10313_158; dua_ch_029 «دعای حضرت یوسف…» → tg_MAFATIH10313_159.
- mulhaq_b563 «فصل چهارم: برخاستن از خواب و نماز شب» → amal_249 (chapter's first page = ERF 386, word-for-word copy).

### s25 batch 3 — Q5 rebuilds from the real Telegram source (status fixed; old items in docs/audit/replaced/)
- amal_ch_297 «نماز شب شانزدهم ماه مبارک شعبان … بلد الامین» = t.me/MAFATIH10313/261 verbatim (Ayat al-Kursi untranslated, as in the post).
- amal_ch_271 «اعمال ذی‌القعده و ذی‌الحجه (توصیه یمانی)» = t.me/MAFATIH10313/192 verbatim (15 acts, dated ۲۳ شوال ۱۴۲۴; Persian instructions / Arabic recitations split into sections; letter check: item ⊂ post, only the channel tag outside).
- dua_zahra_doshanbe = Arabic MahdiMedia5/12406 + translation MAFATIH10313/1468; dua_zahra_seshanbe = MahdiMedia5/12425 + MAFATIH10313/1448 (الصحيفة الفاطمية).
- dua_zikr_akhir_panjshanbe = first paragraph of t.me/MAFATIH10313/458 (Arabic letter-identical to Mafatih) + Ansarian translation (from amal_268).
- dua_awza_chaharshanbe = MahdiMedia5/10807 «عوذة يوم الأربعاء» (المصباح للكفعمي); no MAFATIH10313 translation post exists → AI translation, flag ترجمه_ماشینی, manifest translation=AI.

### s25 batch 4 — Q5 ziyarat titles rebuilt from ERF (status fixed)
- ziyarat_rasul «زیارت رسول خدا (ص)» = ERF 195 «کیفیت زیارت حضرت رسول خدا(ص) در مدینه», whole page, letters equal (old content = Saturday ziyarat ERF 31, kept in ziyarat_rasul_shanbe; non-source note removed). Note: ziyarat_fazilat_madina is a multi-page compilation (ERF 194+195+196+197) and now overlaps ziyarat_rasul — split it page-by-page in a later session (no deletion without check).
- ziyarat_sahib_zaman «زیارات حضرت صاحب‌الامر (عج)» = ERF 310 «زیارت های امام زمان، حضرت مهدی(ع)», whole page (40 sections; reciters' «پخش صوت» labels dropped), letters equal (old content = Friday ziyarat, kept in ziyarat_mahdi_jome; placeholder note removed). ziyarat_adab_sardab (65% of ERF 310) and ziyarat_ale_yasin now overlap it — compare in a later session.

### s25 batch 5 — page-copy duplicates (pagedup, step 3)
- mulhaq_c626 (= ERF 678 «دعاهای کوتاه بعد از نماز», under heading «فصل چهارم») → mulhaq_b509 (ERF 677+678, contains it completely).
- mulhaq_b537 → dua_la_hawla (same ERF 361 passage «هفتم: فضیلت بسمله و حوقله»; keeper has the intro + translation) — keeper title → «فضیلت (بسم اللّه الرحمن الرحیم و لاحول ولا قوة الا باللّه)».
- amal_jamadi2 → amal_217 (ERF 180; X ⊂ K, nothing lost); library_service.dart monthAmal → amal_217.
- Left: namaz_mayyit / mulhaq_namaz_parents (42-letter fragments labelled ERF 413 — source_url likely wrong), khawas_ayat / khawas_surahs (ERF 545, source_url doubtful).

### s25 wrap-up
- dupstats docs/audit/DUPLICATES_s25 (after batch 5): 44 exact groups (99 items, 55 extra copies; s24 50/71); 81 near pairs (s24 85); item-level redundant Arabic 15.3% (s24 17.1%); shared 8-gram text 49.0% (s24 49.8%).
- Not deleted: dua_ayat_rizq / zekr_afzayesh_rizq_2 (identical, but both titles name other texts — both hold the Imam-Zaman du'a «اللهم ارزقنا توفیق الطاعة» → Q5 policy in s26); namaz_mayyit / mulhaq_namaz_parents (different titles, 42-letter fragments).
- Handoff: docs/audit/HANDOFF_PROMPT_s26.txt.

## s26 (2026-12-06)

### s26 batch 1 — owner answers Q1/Q2 (2026-12-06 00:48, «غدیریه تلگرام قرار بگیره اون یکی حذف شه، بقیه اوکیه»)
- Q1: keeper of the Ghadiriya = tg_MAFATIH10313_714 (channel series «#زیارت_غدیریه» days 1–19: posts 701, 709, 714, 725, 728, 733, 737, 742, 745, 751, 752, 754, 757+758, 762+763, 771, 778, 782+783, 787, 797; the series list came from t.me/s search for the hashtag — maf_idx.json lacks several of these posts). All 19 Persian headings, Arabic and translations compared letter-by-letter with the posts: identical. Section 0 intro replaced with the channel's verbatim intro (post footer; audio-file and group-link lines dropped). Kept the Uhud passage in day 13 although post 757's Arabic omits it, because the channel's own translation (post 758) translates it (reported to owner). 714 moved to ziyarat_ch_001's place (ziyarat/ائمه). Deleted ziyarat_ch_001 (no references in JSON/dart/kt; old logs only). Lost as the owner decided (in docs/audit/deleted/ziyarat_ch_001.json): ERF 226 intro (روایت امام رضا، «چند زیارت است»، آداب اذن دخول), Ansarian translation, closing «نویسنده گوید…» note.
- Q2: ziyarat_fazilat_madina = ERF 194 whole page verbatim (title = source title «فضیلت زیارت حضرت رسول خدا(ص) و حضرت فاطمه زهرا(ع) و ائمه بقیع(ع)»). Removed parts: ERF 195 (verbatim and complete in ziyarat_rasul) and the truncated start of ERF 196 (every line in ziyarat_rawda). Orphan check: the only pieces not elsewhere were older-edition wordings of the same ERF 194/195 sentences.
- Tool fix: ediff.py stripped everything after «پخش صوت:» to the end of the line — cached ERF pages are often one line, so pages with a reciter label were compared on a stub. Now strips only the label (same regex as split.py). ERFSURVEY_s22 numbers for such pages may be wrong.

### s26 batch 2 — Q5 policy: mislabeled copies whose real text is already an item (orphan check done)
- zekr_afzayesh_rizq_2 «ذکر جهت افزایش رزق و روزی» → real text = MAFATIH10313/118 (its own telegram_link) = item tg_MAFATIH10313_118. X held the Imam-Zaman du'a «اللهم ارزقنا توفیق الطاعة» (Y13), all lines in dua_maqatel → deleted (content keeper dua_maqatel).
- dua_ayat_rizq «آیات طلب روزی (طلاق ۲–۳)» → real text = Talaq 2–3 = items tg_MahdiMedia5_1207 / 987 / 30091 / tg_MAFATIH10313_118. Same wrong content → deleted (content keeper dua_maqatel). Side effect: subcategory duas/«رزق» had only this item and is now empty (the real rizq items are in «حاجات»).
- amal_ch_285 «نافله نماز عشاء (وتیره)» → real text = amal_salat_watira / tg_MAFATIH10313_1025. X held MAFATIH10313/458 «اعمال شب جمعه» = tg_MAFATIH10313_458 (all post lines; only split differently) plus a machine translation of one dhikr (also in amal_taqibat_moshtarak) → deleted (content keeper tg_MAFATIH10313_458).
- No references in JSON/dart/kt for any of the three.

### s26 batch 3 — Q5 policy: ERF 413 fragments under other titles
- namaz_mayyit «نماز میت و آداب اموات» and namaz_mayyit_full «نماز میت (کامل)»: both held only a fragment of ERF 413 (لیلة الدفن prayer; whole page = mulhaq_namaz_laylat_dafn). Real text of the title = ERF 585 «حنوط و نماز میت» = item mulhaq_hanut_namaz → both deleted (orphan 0; namaz_mayyit_full's only extra was the non-source «فلان ابن فلان», ERF 413 has «قبر فلان»). No references.
- mulhaq_namaz_parents «نماز برای والدین و اولاد و اموات»: held the same ERF 413 fragment; real text = ERF 415 «نماز فرزند برای پدر و مادر» (Baqiyat; no item had it) → rebuilt whole page verbatim (letters equal), title = source title, status fixed.
- ERF titles 400–430 and 588–640 listed while searching (e.g. 414 «خیرات برای اموات», 412 «نماز هدیه معصومین(ع)», 416 «نماز گرسنه», 426–430 نمازهای حاجت).

### s26 wrap-up
- dupstats docs/audit/DUPLICATES_s26 (after batch 3): 42 exact groups (95 items, 53 extra copies; s25 44/55); 79 near pairs (s25 81); item-level redundant Arabic 14.4% (s25 15.3%); shared 8-gram text 48.0% (s25 49.0%).
- Open owner question: keep the Uhud passage in tg_MAFATIH10313_714 day 13 (absent from post 757's Arabic, translated in post 758)?
- Handoff: docs/audit/HANDOFF_PROMPT_s27.txt.

## s27 (2026-12-06)

Owner answer 2026-12-06 06:08 («بله») to s26 Q1: in tg_MAFATIH10313_714 (Ghadiriya, day 13) the passage «و يوم أحد ﴿إذ يصعدون…﴾ … ونصر بك الخاذلين» STAYS (absent from the Arabic of post 757 but translated by the channel itself in post 758; also in Mafatih). No text change; recorded in manifest.

### Batch 1
- khawas_ayat → khawas_surahs: both are the same composite of Mafatih chapter 6 «باب ششم: خواص بعضی سوره و آیات وغیره» (ERF property pages ~530–600). khawas_ayat = the keeper's first 55 of 67 sections (only the last section is cut short), X⊆K, lacks 0, no refs. Keeper title → source heading «خواص بعضی سوره و آیات و غیره». (The title «خواص بعضی از آیات سوره بقره / آیت‌الکرسی / سوره اخلاص» = ERF 595/596/597 are small separate pages, not these items.)

### Batch 2
- ziyarat_rawda (placeholder note «جای‌نگهدار», 17 sections) rebuilt = whole ERF 196 «اعمال روضه منوره رسول خدا(ص)» verbatim (7 sections, letters equal; title = source title; fixed). ERF 196's content is the ziyarat of Fatima at the Rawda; ERF 197 «زیارت حضرت فاطمه زهراء(س)» is the same text minus the opening sentence (2 letters differ) → no separate item needed. Removed: old sections 11–16 = «زیارت حضرت رسول از راه دور» (ERF 198; every line already in ziyarat_rasul_baeed, src_cov 1.000) and a scraped HTML tooltip fragment. Backup docs/audit/replaced/ziyarat_rawda.json.

### Batch 3
- ziyarat_adab_sardab «آداب سرداب مطهر» (placeholder, AI translation, 31 sections) = ERF 309 preface + 72% of ERF 310. Real text of the title = ERF 309 «تاریخچه‌ی سرداب مطهر امام زمان(ع)» (no other item had it) → rebuilt verbatim (fixed; title = source title; AI flag removed). The ERF 310 part: every Arabic letter is in ziyarat_sahib_zaman (= ERF 310 verbatim); lost only the AI translation, a Persian chunk misplaced in arabic, and older-edition wording of ERF 310's Persian instructions. Backup docs/audit/replaced/ziyarat_adab_sardab.json.
- ziyarat_ale_yasin kept: not identical to ziyarat_sahib_zaman (own translation lines, note, Arabic «والباطل ما سخطتموه»; refs in home_screen.dart / HomeScreen.kt).

### Batch 4
- Hadith al-Kisa (three items, all citing MAFATIH10313/57, none verbatim): keeper dua_hadith_kisa_yamani (closest to the post; duas/متفرقه). Owner Telegram rule (Arabic differs → Telegram): Arabic of every section from «عن فاطمة…» to the end = posts 57+58 verbatim (letters equal; header, «ادامه حدیث», «صفحه قبل», footer stripped), re-split on the keeper's boundaries (align.py). Removed the non-post bismillah section and the Persian word «مادرجان» that sat in arabic. Intro narrative (sections 0–1 with Ahzab 33) and Persian translation kept (the posts have no translation). Title = post heading «متن حدیث شریف کساء یمانی»; hadith_kisa's note copied. Deleted hadith_kisa (reordered «اللهم إن هؤلاء…» to the end; own translation) and mulhaq_d670 (amals/ملحقات; yamani13 wording; own translation) — only alternative Persian translations lost (rule: translation-only → either is fine). Backups deleted/, replaced/dua_hadith_kisa_yamani.json.
- ziyarat_ch_010 «زیارت‌نامهٔ امام حسن مجتبی» → ziyarat_hasan_hussein_doshanbe (ERF 34): X = K's start + K's end with the whole Imam Husayn middle missing (broken copy), lacks 0, no refs.

### Batch 5
- Du'a Hazin: tg_MAFATIH10313_984 Arabic already = post 984 verbatim; its Persian (5 paragraphs) replaced by the channel's own translation linked from the post («🔗 ترجمه» → telegra.ph «ترجمه دعای حزین»), verbatim (fixed). tg_MahdiMedia5_1109 (identical Arabic, also citing post 984; only its own non-channel translation + «منبع: مصباح المتهجد») deleted → 984.

### Batch 6 (MahdiMedia5 reposts; owner repost policy s22 Q5: older deleted, newer kept)
- tg_MahdiMedia5_604 and tg_MahdiMedia5_2528 → tg_MahdiMedia5_27814 (Sahifa 13): Arabic identical apart from header/citation, channel promo and a bismillah absent from the newer post; translations differ only in wording.
- tg_MahdiMedia5_992 → tg_MahdiMedia5_8477 (Imam Ali's Thursday du'a, newer post 9058–9059): X differs by typos/omission («الغزة»/«الغرة», missing «والحساب», «إذا»/«إذ»), the line «الصحيفة العلوية», and its own translation wording.
- Pending owner: amal_184 «دعای مباهله» vs amal_183 (= ERF 165 verbatim) — see s28 question.

### ERFSURVEY_s27 (re-measured with fixed reciter-label handling; before batch 7)
- docs/audit/ERFSURVEY_s27.tsv: 424 ok items with erfan_id (all pages cached): 286 letter-exact, 96 with 1–3 diff ops (s23 review: mostly AI translation of inline Arabic / label placement), 42 with >3 ops (s22: 54). Of the 42: 33 cover <90% of their page (mostly legitimate partial items of a long page, e.g. ziyarat_ale_yasin ⊂ ERF 310, mulhaq_b513 ⊂ ERF 350), 21 have <90% of their own text in the page (wrong erfan_id or mixed content: amal_121, amal_076, amal_117, amal_namaz_hussein, ziyarat_ch_009, amal_031, mulhaq_d634 …) → s28 work list.
- Label fix: «پخش صوت: <name>» is removed with up to 5 undiacritized name words, stopping before the next diacritized word (the s26 ediff regex still ate the first letter of e.g. «يَا»).

### Batch 7 (ERFSURVEY follow-ups, Q5 policy)
- amal_059 → amal_062: same du'a (yamani13.com/hajebeyt); K = page verbatim (letters equal); X had «في عامي هذا وفي كل عام» moved to the end and lines reordered.
- mulhaq_c648 «دعای امام حسین (ع) در روز عاشورا» → amal_196: real text of the title = «اللّهم أنت متعالي المكان…» (Imam Husayn's last du'a on Ashura) already in amal_044 (ERF 97). X held ERF 169 «شومی روز عاشورا», all in amal_196 (= ERF 903) except a non-ERF one-line Persian rendering of «اللهم العن قتلة الحسين».
- amal_197 «اعمال ساعات آخر روز عاشورا» → amal_196: real text = ERF 172, already inside amal_196 (src_cov 1.000); X held the same ERF 169 copy.

### s27 wrap-up
- dupstats docs/audit/DUPLICATES_s27 (after batch 7): 40 exact groups (91 items, 51 extra copies; s26 42/53); 71 near pairs (s26 79); item-level redundant Arabic 13.4% (s26 14.4%); shared 8-gram text 46.7% (s26 48.0%).
- Manifest: ok 1419, fixed 147, review 13, deleted 385 (1579 live).
- Open owner question: delete amal_184 «دعای مباهله» (partial copy of ERF 165; only extra = «فَاسْتَجِبْ لِى كَما» that ERF drops once) in favour of amal_183 (= ERF 165 verbatim)?
- Handoff: docs/audit/HANDOFF_PROMPT_s28.txt.

## s28 (2026-12-06)

Mubahala question (amal_184 vs amal_183) still unanswered → not acted on.

### Batch 1 (ERF 159)
- amal_169 «فضیلت و اعمال روز عرفه» (amals/ذی‌الحجه): the three «[دعای بالا تا آخر/پایان دعا]» markers moved from separate translation-only sections to the end of the preceding Arabic, as on the page (Arabic… [marker] translation). ediff vs ERF 159: src_cov 1.000; only remaining extras are two AI renderings of inline Arabic («ستایش ویژهٔ خداست», «خدایا، تویی خدا…»; allowed). amal_arafah's app note moved here (fixed; backup replaced/amal_169.json).
- amal_arafah «اعمال روز عرفه (۹ ذی‌الحجه)» (generic «اعمال ماهانه») → amal_169: second copy of the same page lacking the page opening; Arabic ⊆ K (modulo the moved markers); the two «lacking» Persian lines (Mu'awiya b. Wahb / Ibn Tawus) are in K letter-for-letter, only line breaks differ; no refs.

### Batch 2 (DUPLICATES_s27 clusters)
- Salam of Sayyid Ahmad al-Hasan on Imam Husayn (4 copies, all citing MAFATIH10313/899): keeper tg_MahdiMedia5_17267 (ziyarat/ائمه; Arabic = post 899 = MahdiMedia5 17267 verbatim). Added the post's Arabic heading «سلام الإمام أحمد الحسن على جده الذبيح…» as section 0 and post 899's citation as note («از خطبهٔ محرم … ۵ محرم الحرام ۱۴۳۲»). Deleted tg_MahdiMedia5_8361 (identical older repost), ziyarat_salam_ahmad_alhasan_husayn (yamani13 copy missing «سلام المفجوع الحزين الواله المستكين»), ph_سلام_سید_احمد_الحسن_ع_بر_امام_حسین_ع (yamani13 scrape). Lost only alternative translation wording.
- Sahifa 14: tg_MahdiMedia5_635 and 2569 → tg_MahdiMedia5_27850; Sahifa 6: tg_MahdiMedia5_260 → 2260 (repost policy; Arabic differs only by bismillah / channel promo / citation position).
- Q5 policy: mulhaq_ar_aqib_shaf «عقیب نماز شفع» and mulhaq_ar_witr «دعا در وتر» were the same 40-section composite (a MahdiMedia5 post + an appended «تکمیل از مفاتیح الجنان: فصل چهارم» chapter, with Arabic in the translation field). Rebuilt each = the real text of its title: aqib_shaf = MahdiMedia5/45559 first part «عقيب صلاة الشفع» («إلهي تعرض لك في هذا الليل…»); witr = MahdiMedia5/45841 «فقه الرضا (ع): الدعاء في الوتر…» (citation «📚الجواب المنير عبر الأثير-ج٣.» as note). Letters equal to the posts; AI Persian translation (ترجمه_ماشینی; the posts have none). Appended chapter removed: every Arabic line is in amal_249 / amal_nawafil_salat_layl / mulhaq_b565 / mulhaq_adhkar_sobh_sham etc.; lost only older-edition numbered Persian lines «1- …». Backups replaced/.

### Batch 3 (ERFSURVEY_s27 in_src<0.9)
- ziyarat_ch_009 «زیارت امام علی (ع) و حضرت زهرا (س) در روز یکشنبه» (manifest ERF 32 but built from MAFATIH10313/1494): owner Telegram rule — its Arabic was ERF-style text (differs from the post: «أسألك»/«أسئلك», no headings) → Arabic verbatim MahdiMedia5/7548 (the post 1494 links to it, «🔗 متن زیارت») + Persian verbatim MAFATIH10313/1494, 6 sections incl. the three headings (fixed; source_code TG2). ziyarat_amir_yekshanbe / ziyarat_fatima_yekshanbe (ERF 32/33, Ansarian) stay — different source versions.
- amal_031 (ERF 97 «اعمال روز مبعث»), amal_217 (ERF 180), amal_ch_286 (ERF 379): every line was on the page but in shuffled order (translations detached/duplicated) → rebuilt = whole page verbatim (letters equal, ediff nops 0).
- ERF 485: mulhaq_c628 got the page's missing «و آن «پنج» دعاست: اول:» (now letters-equal); mulhaq_d634 «دعا رزق و غیره» (same page, jumbled with repeated translation blocks; every line in K) deleted → mulhaq_c628.
- Not changed: amal_121 / amal_117 / amal_076 / amal_062 / amal_066 are yamani13 items (manifest Y13) whose stale erfan_id made them show up; the small-page items with src_cov 1.0 and in_src 0.6–0.9 (mulhaq_taawidh_ear, amal_146, mulhaq_khawas_qadr_tawhid_kursi, amal_201, amal_064, …) only add AI translations of inline Qur'an/Arabic (allowed).
- split.py: reciter label now removed with the survey27 regex (the old one ate «يا م» in ERF 97) and fixsplit() moves trailing Arabic tokens («يا», «﴿», «بِسْمِ») from a translation to the next Arabic section.

### Batch 4 (ERFSURVEY small pages)
- Whole ERF page verbatim (every old line was on the page; items were incomplete and/or out of page order; titles match the pages): mulhaq_namaz_muhimmat (426), ruqya_hajat (337), amal_154 (153; Ibn Tawus's Arabic quote in arabic, its Persian in translation), mulhaq_namaz_gorosne (416), amal_206 (176), amal_016 (805), amal_164 (891; intro before the du'a as on the page). All ediff nops 0.
- amal_003 «دعاهای هر روز ماه رجب» = ERF 83 span from the start through the 4th du'a «اللهم يا ذا المنن السابغة…» and the author's note («…مسجد صعصعه هم خوانده می‌شود.»), stopping before «پنجم:». The old item lacked the end of that du'a («وأحيني ما أحييتني موفوراً … كثيراً»), repeated the intro and had two paraphrased Persian lines.
- mulhaq_bayn_tulu_ghurub: removed the non-source editorial line «جزئیات هر بخش در صفحات جداگانه عرفان آمده است.» (now = ERF 699).
- Backups replaced/.

### Batch 5 (owner answer 2026-12-06 06:42 — Mubahala split, no overlap)
- amal_183 «فضیلت و اعمال روز مباهله» (amals/ذی‌الحجه): the du'a text (16 sections) removed; keeps only the fazilat/acts of ERF 165 verbatim (opening through «چهارم: خواندن دعای مباهله … آن دعا این است:», then «پنجم…» and the closing paragraph). Pointer as note in the app's existing convention: «ر.ک. «دعای مباهله» (آیتم جداگانه در همین بخش)».
- amal_184 «دعای مباهله» (amals/ذی‌الحجه): complete du'a word for word from ERF 165 with amal_183's ERF/Ansarian translation (sections moved from amal_183), opened by ERF 897's intro sentence («دعای مباهله شبیه به دعای سحر ماه رمضان است…»).
- «فَاسْتَجِبْ لِى» decision: KEPT. ERF 897 «دعای مباهله» (erfan.ir's own standalone page of this du'a, Ansarian) has «…كَما أَمَرْتَنِى فَاسْتَجِبْ لِى كَما وَعَدْتَنِى» (the old amal_184 was letter-equal to ERF 897); ERF 165 drops it once («كما أمرتني وعدتني») while every other paragraph of the du'a has it. No Telegram post carries the du'a text: MahdiMedia5 «يوم المباهلة» posts (7447, 16893, 16913, 26947, 41139, 41155) give only the incipit «…موجود في مفاتيح الجنان»; MAFATIH10313/854 lists the acts only. Noted in the item note and manifest.
- Translation: ERF 165 wording kept per owner (differs from ERF 897 only «به همه عزتت» vs «به همه توانمندی‌ات» in one paragraph).
- amal_mubahila «اعمال روز مباهله (۲۴ ذی‌الحجه)» (generic «اعمال ماهانه»; = ERF 165 opening through the first du'a section) deleted → amal_183: after the split every line is in amal_183 or amal_184; no refs.
- Rule going forward (owner): when a du'a exists only inside a larger page, give it its own standalone item with its own title and remove it from the larger item, so both are independent.

### s28 wrap-up
- dupstats docs/audit/DUPLICATES_s28 (after batch 5): 40 exact groups (91 items, 51 extra copies; s27 40/51 — s28's deletions were not in exact-identical groups); 61 near pairs (s27 71); item-level redundant Arabic 12.3% (s27 13.4%); shared 8-gram text 45.8% (s27 46.7%).
- Manifest: ok 1393, fixed 164, review 13, deleted 394 (1570 live).
- Open owner question: four MAFATIH10313 repost pairs with identical Arabic but different translation/instruction wording (259/1482, 264/1507, 531/1747, 616/1852) — delete the older posts?
- Handoff: docs/audit/HANDOFF_PROMPT_s29.txt (carries the owner's 95% budget stop rule and the new standalone-du'a rule).

## s29 (2026-12-06, owner «Hark s29», notes «s29: …»)

### s29 batch 1 — MahdiMedia5 Sahifa repost groups (owner repost policy s22 Q5: older deleted, newer kept)
32 deletions, keeper = highest post number of each group (same text, Arabic identical except the post header/citation line «كتاب»/channel promo «لا تفوتك أدعية الصحيفة…», a bismillah, trivial spelling «دعاؤه/الدعاء»; X's translation a different wording = translation-only per owner rule 2026-12-05 23:34; no notes; no refs):
- Sahifa 2: tg_MahdiMedia5_75, 2116 → 29091; 3: 125 → 2155; 8: 362, 2340 → 27632; 9: 406, 2377 → 27671; 10: 460, 2414 → 27707; 11: 497, 2449 → 27741; 15: 675, 2606 → 27886; 18: 822, 2746 → 28000; 19: 854, 2849 → 28036; 21: 1069 → 28221; 23: 1130 → 28333; 24: 1160 → 28370; 25: 1188 → 28407; 26: 1214 → 28448; 28: 1287 → 28523; 29: 1305 → 28560; 30: 1321 → 28597; 34: 1405 → 42399; 35: 1426 → 28714; 36: 1533 → 45503; 38: 1446 → 28752; 41: 1515 → 28826; 53: 1548 → 29018; 54: 1594 → 29054.
- Skipped: Sahifa 6 (tg_MahdiMedia5_2260 vs 27596) and 16 (707 vs 27927) — the newer item holds only the first part of the post pair; the rest of the du'a is in the next post (27597 «القسم الثاني», 27928) and only in the older item → keeper must first be completed from those posts (batch 2).
- Sahifa 39 (dua_sahifa_39 vs tg_MahdiMedia5_28788) is not a repost pair — left for a separate check.

### s29 batch 2 — Sahifa 6 and 16 keepers completed, older reposts deleted
- tg_MahdiMedia5_27596 (Sahifa 6) held only post 27596; appended sections 12–22 of the du'a with Arabic verbatim from MahdiMedia5/27597 («القسم الثاني», header/footer stripped; letters equal), split on tg_MahdiMedia5_2260's boundaries with 2260's Persian translation (fixed; backup replaced/). Then tg_MahdiMedia5_2260 → 27596.
- tg_MahdiMedia5_27927 (Sahifa 16) likewise completed from MahdiMedia5/27928 (sections from «سبحانك ما أعجب…» to «…على كل شيء قدير»), translation from tg_MahdiMedia5_707 (fixed). Then tg_MahdiMedia5_707 → 27927.
- Lost (translation-only, owner rule 23:34): the older posts' own Persian wording of the first part, and 2260's header line «الدعاء السادس: دعائه(ع) عند الصباح والمساء» (K has its own header).

### s29 batch 3 — other MahdiMedia5 repost pairs (DUPLICATES_s28 clusters; owner repost policy s22 Q5)
17 deletions (older → newer; Arabic identical except post headings/occasion lines, citations, spelling; X's translation a different wording = translation-only; no refs):
- tg_MahdiMedia5_25353 → 38916 (40-day acts), 4974 → 14591 (Laylat al-Qadr acts), 16298 → 26480 (du'a of the first ten of Dhu al-Hijja; one word «العشر»/«الشهر», newer kept), 22596 → 35017 (Mab'ath night), 2226 → 12510 (Rajab night prayers), 1560 and 2548 → 9411 (Du'a al-Yamani), 8190 → 13369 (ziyarat Imam al-Sajjad; occasion heading only), 13759 → 35165 (first of Sha'ban), 8441 → 13677 (ziyarat Lady Ruqayya; occasion heading only), 48 and 737 → 35227 (best dhikr), 2145 → 12512 (Rajab virtues), 18 → 5278 (yawning during dhikr; closing salutation only), 2191 → 12514 (Rajab istighfar), 968 → 10388 (Thursday-night prayer), 894 → 10328 (Tuesday-night prayer; X's «(روایت دوم)» titles were not in the posts).
- Kept (not content-safe): tg_MahdiMedia5_26442 vs 40541 (Arafa-day acts: the older post has four footnote citations «كتاب الطهارة – شرائع الإسلام…», «كتاب الصيام… ص٥٨», «أحكام الصيام… د. علاء السالم», «العبادات… ج٢ ص١٣٥» the newer lacks); tg_MahdiMedia5_116 vs 1179 (older heading «…في يوم الأربعاء» ties the salawat to Wednesday, newer lacks it); tg_MahdiMedia5_1724 vs 20055 (older has the caption «حافظوا على صلاة الليل – الإمام أحمد الحسن (ع)», different section).

### s29 batch 4 — exact-Arabic pairs from DUPLICATES_s28 (keeper = the copy verbatim to its source)
- amal_213 «اعمال روز هفدهم ربیع‌الاول» = whole ERF 178 verbatim (all-Persian page, split into its numbered paragraphs; fixed). Deleted amal_214 (identical partial copy) and amal_mawlid_nabi (partial copy) → amal_213.
- mulhaq_c664 «حرز امام رضا (ع) و حکایت عجایب آن» = whole ERF 503 verbatim (fixed). Deleted mulhaq_c662 «رقعة الجیب» (partial copy) → mulhaq_c664.
- amal_ramadan_iftar → amal_065 (= ERF 831 verbatim; X 37% of it + one non-source line). amal_175 «تکبیرهای عید قربان» → amal_174 (= ERF 161; X a reworded summary). mulhaq_tafaul_quran, mulhaq_dua_istiqa_quran → mulhaq_d648 (= ERF 558; X reworded translation/intro). dua_qadha_hajat_40 → mulhaq_namaz_dayn (both = ERF 424 letter-for-letter; X's app note appended). amal_um_dawood → amal_026 (= ERF 809; X lacks the opening line; X's app note appended). tasbihat_zahra → dua_tasbih_zahra (= ERF 350; X older wording; note appended).
- amal_241 → dua_chaharshanbe (MahdiMedia5/1701) and amal_237 → dua_shanbe (ERF 11): Arabic identical, translation-only difference (owner rule 23:34); keepers in duas/روزانه with refs.
- Not done (need more work / owner): dua_laylat_mabit «دعای امیرالمؤمنین (ع) شب مَبیت» = ERF 568 content (Abu al-Darda's du'a, = mulhaq_safe_morning) — title names a different text; Q5 policy: real text not yet located. amal_040/dua_salawat_shabaniya (instruction line vs header line; also inside amal_034 — standalone-du'a rule). adab_istiqa/mulhaq_b593 (different parts of ERF 419/420). munajat_taebin/ph_مناجات_خمس_عشر, amal_ch_273/ch_مستحبات_نمازهای_یومیه, amal_rajab_yamani/amal_ch_336, dua_dafe_tab/ph_دعای_نور (different intros) — next sessions.

### s29 batch 5 — uncategorized placeholders and one Sahifa repost
- ch_مستحبات_نمازهای_یومیه → amal_ch_273 (both MAFATIH10313/1001; keeper got back the post's heading «📌 تشهد پایانی» and now has every post line; X's extra = a non-post translation of the closing du'a).
- ph_مناجات_خمس_عشر → munajat_taebin (placeholder without category holding only the first munajat; Arabic letters identical; translation-only).
- ph_دعای_نور → dua_dafe_tab (placeholder; Arabic identical; intro = keeper's intro with «(عليها السلام)»).
- dua_sahifa_39 (MahdiMedia5/1482) → tg_MahdiMedia5_28788 (newer repost; header/promo/bismillah only; translation-only).
- Checked, not done: dua_qamus vs tg_MAFATIH10313_124 (both cite post 124; neither item's Arabic is the post verbatim — dua_qamus has ERF wording + bismillah, tg_124 joins lines differently: rebuild tg_124 from the post and then decide); tg_MahdiMedia5_44243 vs tg_MAFATIH10313_984 (44243 keeps the Arabic heading «دعاء الحزين… بعد صلاة الليل» and citation «مصباح المتهجد» that 984 lacks); tg_MahdiMedia5_37683 vs tg_MAFATIH10313_2813 (Arabic intro/citation «مصباح الكفعمي» vs Persian; different channels); amal_ch_336 vs amal_rajab_yamani (different source texts: MAFATIH10313 #توصیه list vs yamani13 Rajab page).

### s29 batch 6 — owner standalone-du'a rule (2026-12-06 06:42), first set
Method (/workspace/work/s29/sdsplit.py): the container K keeps the act's lead-in sentence; the du'a's sections (its Arabic sections + the Persian-only lines between them) are removed only when the standalone item X's Arabic is letter-for-letter the removed Arabic; K gets the pointer note «ر.ک. «عنوان X» (آیتم جداگانه در …)» (app convention, as amal_183 in s28). Backups in replaced/.
- amal_046 «فضیلت و اعمال شب نیمه شعبان» (ERF 105 whole): sections 35–44 (du'a «يَا مَنْ إِلَيْهِ مَلْجَأُ الْعِبادِ…» + prostration dhikrs) removed → amal_051 «بهترین دعا برای شب نیمه شعبان».
- amal_178 «فضیلت و اعمال روز عید غدیر»: the two tahniya texts (42–44) removed → amal_181 «دعای روز عید غدیر هنگام ملاقات» (MAFATIH10313/844).
- dua_jome_ghadah_rida completed from ERF 19 (the du'a continues «…وَأَهْلِى،» into «إِلٰهِى طُمُوحُ الْآمالِ…» and «يَا مَنْ فَتَقَ الْعُقُولَ…» up to the next act; 2 sections appended verbatim); then removed from amal_268 «اعمال و دعاهای شب جمعه» (59–61).
- amal_taqibat_moshtarak: «اللّٰهُمَّ أَنْتَ السَّلَامُ…» + salams (31–32) removed → amal_baad_tasbih_zahra (one translation line differs: translation-only).
- amal_073 «اعمال سحرهای ماه رمضان»: shortest sahar du'a (15–16) removed → amal_079 «مختصرترین دعای سحر».
- Candidates listed in /workspace/work/s29/sd.json (81 containment pairs); not yet done: amal_168 (X itself holds three Friday-night du'as — fix X first), ERF 129 cluster (amal_114 / amal_laylat_qadr / amal_115), amal_002 Rajab compilation (amal_003/004/005/015/dua_ya_man_arju/tg_1335), namaz_wahshat (contains the weekday du'as — likely mislabeled content), and the rest.

### s29 batch 7
- dua_afzayesh_rizq «دعای افزایش رزق مادی و معنوی» (duas/حاجات) = MAFATIH10313/116 word for word (owner Telegram rule; heading, recommendation, both Arabic paragraphs with the prostration line, the post's Persian; fixed). amal_ch_278 (same post, Arabic paragraph sitting in the translation field) deleted → dua_afzayesh_rizq. amal_ch_284 (MAFATIH10313/2177, another post with a different heading/recommendation by Sayed Wathiq) kept.
- amal_242 «دعای روز پنجشنبه» (amals/اذکار و محافظت) = Thursday du'a + Friday du'a copies with a numbered alternative translation → deleted → dua_panjshanbe (Q5 policy; Arabic all in dua_panjshanbe/dua_jome; translation-only loss).
- Found, not done: namaz_wahshat «نماز وحشت» (ERF 13 url) holds weekday du'as + «فصل چهارم: فضیلت و اعمال شب و روز جمعه» text that no other item has (16 Persian lines) — real «نماز وحشت» = mulhaq_namaz_laylat_dafn (ERF 413); needs a proper item for the Friday-virtues text first (Q5). mulhaq_b577 «دعای ساعت ششم» (review) holds hours 3–6; hours 3 and 6 have no standalone items (hours 4/5 do: mulhaq_b573/b575).

### s29 batch 8 — standalone-du'a rule, second set (same method as batch 6)
- mulhaq_adhkar_sobh_sham (ERF 389): sections 18–20 removed → mulhaq_b567 «دعا برای ایمنی از شر درندگان…» (2 translation lines differ: translation-only).
- taqibat_mushtarak (ERF 349): «دعای طول عمر» (30) → mulhaq_b531 and «دعای مکنون» (21–22) → mulhaq_b527 removed (translation-only differences).
- amal_230 «تعقیب نماز ظهر» (ERF 3): sections 50–55 removed → dua_tulu_ghurub «دعاهای زمان طلوع و غروب آفتاب» (= ERF 10, the du'a's own page; K's numbered «1-/2-» translation lines lost: translation-only).
- adab_namaz «آداب نماز» (ERF 345): takbir du'as (10–14) → mulhaq_b507 «دعای تکبیرات»; qunut words (24–26 after the first removal) → dua_qunut «دعاهای قنوت» (ERF 347).
- Skipped (different sources/contexts): amal_ch_306 in dua_taqib_sobh_ahmad (posts 114 vs 1019; K has its own instruction «و نیز این دعا را بخوان:»), dua_ch_017 (post 1016) in taqibat_subh (ERF 8), amal_tolue_ghorub in nawafil_yawmiyya (the next K section starts mid-sentence «ادامه می دهی تا العلیّ العظیم.» — boundary unclear).

### s29 wrap-up
- dupstats docs/audit/DUPLICATES_s29 (after batch 8): 27 exact groups (64 items, 37 extra copies; s28 40/51); 10 near pairs (s28 61); item-level redundant Arabic 8.4% (s28 12.3%); shared 8-gram text 41.6% (s28 45.8%).
- Manifest: ok 1316, fixed 172, review 13, deleted 463 (1501 live).
- Open owner questions: (1, from s28) four MAFATIH10313 repost pairs 259/1482, 264/1507, 531/1747, 616/1852; (2, new) three MahdiMedia5 repost pairs where the older post has a small extra: 26442/40541 (four footnote citations), 116/1179 (heading «في يوم الأربعاء»), 1724/20055 (caption «حافظوا على صلاة الليل»).
- Handoff: docs/audit/HANDOFF_PROMPT_s30.txt (carries the 95% budget rule and the standalone-du'a rule).

## s30 (2026-12-06; owner «Hark s30», notes «s30: …»)

### s30 batch 1 — hours of the day (ERF 392–404) and «نماز وحشت» (owner Q5 policy + standalone-du'a rule)
- dua_saa_at_yawm «ادعیه ساعات روز» (اعمال روزانه) was titled with the 12-hour chapter (ERF 392) but carried only the hour-9 du'a (ERF 401). Now: the chapter's intro paragraph verbatim from ERF 392 + note «ر.ک. «دعای ساعت اول» تا «دعای ساعت دوازدهم» (آیتم‌های جداگانه در بخش ملحقات)». (fixed)
- mulhaq_b577 «دعای ساعت ششم» carried the tail of hour 2 and hours 3–6 → now verbatim ERF 398 (hour 6 only). mulhaq_b573 «دعای ساعت چهارم» verbatim ERF 396 («[بالا آمدن روز]» restored, non-source header dropped).
- New verbatim items (amals/ملحقات, whole ERF page, letter-identical): mulhaq_erf394 «دعای ساعت دوم», mulhaq_erf395 «دعای ساعت سوم», mulhaq_erf399 «هفتم», mulhaq_erf400 «هشتم», mulhaq_erf401 «نهم» (the du'a formerly in dua_saa_at_yawm), mulhaq_erf402 «دهم», mulhaq_erf404 «دوازدهم». The hour block in amals.json is now in hour order 1–12 (b571, erf394, erf395, b573, b575, b577, erf399, erf400, erf401, erf402, b579, erf404).
- namaz_wahshat «نماز وحشت» (duas/روزانه): mislabeled — the six weekday du'as (each a standalone item; Arabic identical except one extra basmala) + «فصل چهارم: فضیلت و اعمال شب و روز جمعه» in an older Persian wording. New item amal_erf18 «فضیلت شب و روز جمعه» (amals/جمعه و ایام هفته) = verbatim ERF 18; Friday-night acts = amal_268 (ERF 19). Deleted → mulhaq_namaz_laylat_dafn (the real «نماز لیلة الدفن», ERF 413). Lost: only the older Persian wording (translation-only); no refs.

### s30 batch 2
- ERF 129 «اعمال مشترک شب‌های قدر»: three copies (amal_109 with the source title, amal_114 «احیای شب قدر», amal_laylat_qadr «اعمال شب‌های قدر», all amals/رمضان, all abridged/paraphrased in places). amal_109 = the whole page verbatim except the 8th act's du'a + translation + Kaf'ami sentence, which are the standalone amal_115 (= ERF 860, letter-identical) — standalone-du'a rule; lead-in «هشتم: این دعا را بخواند:» kept; note «در سه شب ۱۹، ۲۱ و ۲۳ رمضان انجام می‌شود.» (from amal_laylat_qadr) + «ر.ک. «دعای امام سجاد(ع) در شب قدر» (آیتم جداگانه در همین بخش)» (replacing the old pointer «ر.ک. دعای شب قدر در بخش ادعیه», which named no existing item). Deleted amal_114 and amal_laylat_qadr → amal_109 (their only non-matching lines are shortened Persian wordings of the same source lines).
- dua_laylat_mabit «دعای امیرالمؤمنین (ع) شب مَبیت — هر صبح و شام» (Q5): carried the Abu al-Darda' du'a (ERF 568 = mulhaq_safe_morning; orphan 0). Real text = MahdiMedia5 «دُعاء أمير المؤمنين (ع) ليلة المبيت، في كلّ صباح ومساء» («اَصْبَحْتُ اَللّـهُمَّ مُعْتَصِماً بِذِمامِكَ…», الصحيفة العلوية; reposted daily, e.g. posts 38075–38889) = standalone dua_ch_017 (MAFATIH10313/1016, same Arabic). Deleted → dua_ch_017.

### s30 batch 3
- ERF 482: mulhaq_c622 lacked the page's opening sentence (intro + «اول: … سه مرتبه بگوید:») → restored verbatim; now letter-identical to the whole page; title = ERF title «دعاهای زمان خوابیدن و بیدار شدن». Deleted mulhaq_b555 (same title, = the first three du'as of the page; every line in c622).
- ERF 490: deleted dua_shifa_marad (amals/حاجات; the first two du'as of the page, fully inside, lacks 0) → mulhaq_c638 (ملحقات; the whole page verbatim), which takes the ERF page title «دعاهای برطرف شدن دردها و بیماری ها».
- ERF 449: deleted mulhaq_c574 «ایضا دعاهای عافیت از علل و اسقام» → mulhaq_c572 (Arabic and header inside; two Persian lines only in another wording — translation-only).
- Checked, not changed: mulhaq_dua_tamjid «دعای تمجید حق تعالی» is the first half of ERF 680 (a chapter page «دعاهای روایت شده برای هر روز که اختصاص به ساعت خاصی ندارد») holding ERF 405 (= dua_tamjid), 406 (= mulhaq_b581), 407 (= mulhaq_b583) and 16 Persian/2 Arabic dhikr lines found nowhere else → needs a planned split (s31).

### s30 batch 4 — standalone-du'a rule
- amal_034 «اعمال مشترک ماه شعبان» (ERF 99): Salawat Sha'baniyya (sections 23–26) removed — standalone dua_salawat_shabaniya (yamani13.com/shabaniye, Arabic letter-identical); lead-in «در هر روز شعبان در وقت زوال … بخواند:» kept + «ر.ک. «صلوات شعبانیه» (آیتم جداگانه در بخش ادعیه / صلوات)». Deleted amal_040 «صلوات هر روز ماه شعبان» → dua_salawat_shabaniya (same Arabic + translation; its only extra line is that lead-in, which stays in amal_034).
- taqibat_subh «تعقیب نماز صبح» (ERF 8): the du'a «أَصْبَحْتُ اللّٰهُمَّ مُعْتَصِماً بِذِمَامِكَ…» (section 12) removed — standalone dua_ch_017 (MAFATIH10313/1016; letter-identical Arabic); «ر.ک. «دعای امام‌علی(ع) در صبح و عصر» (آیتم جداگانه در بخش ادعیه / مناسبتی)». Lost: the Ansarian translation of that du'a (dua_ch_017 has the channel's translation; translation-only).

### s30 wrap-up
- dupstats docs/audit/DUPLICATES_s30 (after batch 4): 26 exact groups (62 items, 36 redundant; s29 27/37); 10 near-duplicate pairs (s29 10); item-level redundant Arabic 8.2% (s29 8.4%); shared 8-gram text 41.1% (s29 41.6%). Top cluster now amal_034 ⊃ near-copy of munajat_shabaniyeh (next standalone-du'a step).
- Manifest: 1972 data rows × 11: ok 1308, fixed 183, review 10, deleted 471 (1501 live). Handoff: docs/audit/HANDOFF_PROMPT_s31.txt.

## s31

### s31 batch 1 — standalone-du'a rule
- amal_034 «اعمال مشترک ماه شعبان» (ERF 99): Munajat Sha'baniyya (sections 25–40: the Arabic du'a + its translation + the closing remark «این رازونیاز از مناجات‌های جلیل‌القدر…») removed — standalone munajat_shabaniyeh (ERF 101 verbatim). The ERF 99 copy's Arabic ⊂ ERF 101 (ERF 99 lacks the word «مملول»); only Persian difference «سپاس می‌گذارم» vs «می‌گزارم» (spelling). Heading «هشتم (مناجات شعبانیه):» and the Ibn Khalawayh lead-in kept + «ر.ک. «مناجات شعبانیه» (آیتم جداگانه در بخش ادعیه / مشهور)».
- mulhaq_dua_tamjid → whole ERF 680 «دعاهای روایت شده برای هر روز که اختصاص به ساعت خاصی ندارد» (title from source) minus the six parts that are standalone items and verbatim to their own ERF pages (ediff 1.000): dua_tamjid (405), mulhaq_b581 (406), mulhaq_b583 (407), mulhaq_b585 (408), mulhaq_b587 (409), mulhaq_b589 (410); pointer note «ر.ک. …». The second half of ERF 680 (after the Yusha' letter) was missing from the app and is now added verbatim (fazilat of «لا حول…»/tasbihat arba'a, tahlil «أشهد أن لا إله إلا الله وحده…» with its Kulayni fazilat, «لا إله إلا الله حقا حقا…», the 360 tasbih story, «الحمد لله رب العالمين كثيرا…», «اللهم إني أسألك بنور وجهك…», «بسم الله حسبي الله…», «حسبي الله ربي الله…», «سبحان الدائم القائم…»). Every section checked letter-for-letter inside ERF 680. Dropped with 406: the ERF 680 wording of b581's lead-in (b581 has the same sentence with bracketed «[ابن بابویه]… [امام صادق]»). Old item: docs/audit/replaced/mulhaq_dua_tamjid.json.

### s31 batch 2 — owner answer 2026-12-06 07:28 (Telegram reposts: merge into the newer)
Owner: «Telegram versions have priority; anything from erfan that conflicts goes. Both members of each pair are Telegram posts → MERGE: keep the newer post's item, add the older post's extra material verbatim (footnotes, heading, explanatory lines; for differing translations keep the newer translation unless the older covers text the newer lacks), then delete the older item. Nothing from the posts should be lost.» All keepers' Arabic checked letter-for-letter inside their posts (no erfan-only Arabic found).
- tg_MAFATIH10313_259 → 1482 «نماز شب چهاردهم ماه شعبان»: post 259's source line «(روایت‌شده از رسول الله (ص) در کتاب بلد الامین)» added to 1482 (post 1482 cites اقبال الاعمال). Rest = same Arabic, translation wording only.
- tg_MAFATIH10313_264 → 1507 «نماز شب نوزدهم ماه شعبان»: nothing to add (post 264's «روایت‌شده از رسول الله (ص) در کتاب الاقبال» = 1507's line; the old item's «(آیات ۲۶ و ۲۷ سورهٔ آل‌عمران)» is not in post 264 — it only numbers the verses).
- tg_MAFATIH10313_531 → 1747 «اعمال شب یکم شوال»: nothing to add (531's «خواندن این دعا پس از ۴ نماز» = 1747's «خواندن تکبیر پس از ۴ نماز», same line reworded by the channel; all instructions present).
- tg_MAFATIH10313_616 → 1852 «آیاتی از سورهٔ شعراء»: nothing to add (post 616 text = post 1852 text; the old item's «(از اول ذی‌القعده به مدت چهل روز)» is not in post 616).
- tg_MahdiMedia5_26442 and tg_MahdiMedia5_7026 (post 7036, third repost, older orthography, no footnotes) → 40541 «اعمال روز عرفه»: numbering «1-…6-», markers (٤)/(٦) and the six source footnotes added verbatim from 26442; 40541's translation kept. Open: post 40541 is «القسم الأول»; part 2 (post 40542: du'a «اللهم من تعبأ…» [= standalone tg_MAFATIH10313_839], Imam Husayn's Arafa du'a supplement, Sahifa du'a 47, sources [7]–[8]) is not in the app → s32.
- tg_MahdiMedia5_116 → 1179 «صلوات بر امام کاظم، رضا، جواد و هادی»: 116's heading «الصلاة على الأئمة الكاظم والرضاوالجواد والهادي (ع)في يوم الأربعاء» / «… در روز چهارشنبه» added as section 1.
- tg_MahdiMedia5_1724 → 20055 «پاداش نماز شب»: 1724's opening «حافظوا على صلاة الليل» / «الإمام أحمد الحسن عليه السلام» (with translations) added at the top.

### s31 batch 3
- ERF 420 «معنی استخاره و کیفیت آن»: adab_istiqa (amals/استخاره) = whole page verbatim (letter-identical; title from source; the missing «استخاره صاحب جواهر» paragraph, the closing «ما در باب ششم …» and the page's link list added); deleted mulhaq_b593 (ملحقات; same title, = the page's opening, fully inside, lacks 0 apart from line breaks).
- deleted dua_tahsin_ahmad → dua_tahsin (same Tahsin text + instruction, MAFATIH10313/12; X's only extra, the intro line about the handwritten image in post 15, moved verbatim into the keeper's note).
- Checked, kept (different texts that share a short zikr; each has instruction/fazilat lines the other lacks; Arabic letters identical so no Telegram-priority change): amal_195 (ERF 168 «اعمال شب عاشورا») / tg_MAFATIH10313_893 (channel list); amal_224 (Mafatih «دعای لحظه تحویل سال», «… گناهان پنجاه‌ساله آمرزیده شود») / tg_MAFATIH10313_338 (channel post with count 360 and khawas); amal_233 (Misbah ta'qib + «مؤلف گوید…») / tg_MAFATIH10313_1025 (watira + du'a).

### s31 batch 4 — Rajab common acts (standalone-du'a rule)
- amal_002 «اعمال مشترک ماه رجب» (ERF 83): the du'a texts removed and pointed to their standalone items (headings «اوّل:…هشتم:» and every lead-in/commentary kept; Arabic of each removed section verified inside the item): du'a 1 → amal_004; du'as 2–4 (with Ibn Tawus remark) → amal_003; Nahiya du'as 5–6 → amal_005; act 7 Ziyarat Rajabiyya → amal_006 (= ERF 85; it reads «غير غير» where ERF 83 has one «غير»); act 8 «يا من أرجوه» → dua_ya_man_arju. Acts 9–20 (short istighfar/tahlil dhikrs with their fazilat) stay in amal_002.
- dua_ya_man_arju: the ERF 86 line «راوی گفت: حضرت مَحاسن … و پس از این گفت:» between the two parts was missing → added; now letter-identical to ERF 86.
- amal_003 «دعاهای هر روز ماه رجب»: du'a 1 removed (amal_004); the «دوّم: …» lead-in that shared its section kept.
- deleted amal_015 «دعای آمرزش گناهان در ماه رجب» → amal_002: mislabeled fragment (tail of ERF 83 from the end of act 7 to act 15), lacks 0; ERF 83 has no du'a of that name.
- Open (s32): tg_MAFATIH10313_1335 «دعای «یا من أرجوه»» is the Telegram text of the same du'a with different Arabic orthography and its own translation → Telegram rule: if the Arabic really differs, dua_ya_man_arju should take the Telegram Arabic+translation (or be deleted in favour of 1335 after merging the Ibn Tawus intro) — compare letter-by-letter first. ERF 84 «دعای هر روز ماه رجب» is a different selection (lacks ERF 83's du'a 3 and 6) — amal_003 kept as ERF 83's order.

### s31 batch 5 — standalone-du'a rule
- dua_azkar_ruzane «اذکار و اعمال عبادی روزانه» (channel list post MAFATIH10313/103, machine translation): morning du'a (item 10) → tg_MAFATIH10313_25 «دعای صبحگاه», «يا من أرجوه» (item 11, with its mid-instruction) → tg_MAFATIH10313_1335, afternoon/evening du'a (item 12) → tg_MAFATIH10313_24 «دعای شامگاه»; the numbered headings «۱۰- هنگام صبح:» etc. kept + «ر.ک.». Lost: only the container's AI translation of those du'as and its wording of the beard instruction (1335 has the channel's own wording and translation).
- nawafil_yawmiyya: the sunrise/sunset du'as section (32–39) → amal_tolue_ghorub (ERF 378 verbatim; every line verified inside it).

### s31 wrap-up
- dupstats docs/audit/DUPLICATES_s31 (after batch 5): 20 exact groups (50 items, 30 redundant; s30 26/36); 7 near-duplicate pairs (s30 10); item-level redundant Arabic 7.1% (s30 8.2%); shared 8-gram text 40.1% (s30 41.1%).
- Manifest: 1972 data rows × 11: ok 1289, fixed 191, review 10, deleted 482 (1490 live). Handoff: docs/audit/HANDOFF_PROMPT_s32.txt (adds the owner's 07:28 Telegram-repost merge rule).

## s32

### s32 batch 1 — Arafa part 2; «يا من أرجوه»
- tg_MahdiMedia5_40541 «اعمال روز عرفه (نهم ذی‌الحجه)» is «القسم الأول»; post MahdiMedia5/40542 «القسم الثاني» was not in the app → appended verbatim: heading; act «- الدعاء : (٦)» with «ر.ک.» to tg_MAFATIH10313_839 «دعای «اللهم من تعبّأ و تهیّأ»» (standalone-du'a rule; the 40542 Arabic of the du'a is letter-for-letter inside 839, which only adds bracketed variant readings); the Husayn-on-Arafa line (ر.ک. dua_arafa_hussein / tg_MahdiMedia5_7038) and «دعاء(٤٧) للإمام السجاد ع يوم عرفة.(٨)» verbatim with machine translation (flag ترجمه_ماشینی); sources [7]–[8] verbatim. No standalone Sahifa-47 item exists in the app (not created).
- tg_MAFATIH10313_1335 vs dua_ya_man_arju: Arabic letter-identical (only diacritics/spacing and the «﷽» glyph differ) → Telegram rule's «Arabic differs» case does not apply; each holds unique lines (1335: channel translation and wording of the beard instruction; dua_ya_man_arju: ERF 86 Ibn Tawus intro, «راوی گفت…», Ansarian translation) → both kept; owner question in the s33 handoff.

### s32 batch 2 — sajda-shukr chapter (ERF 368–371); Friday-night du'as
- ERF 368 «سجده شکر» = intro + ERF 369 (Kazim's prostration) + ERF 370 «دعاهای سجده شکر» + ERF 371 «دعا برای برادران مؤمن در سجده» (letter-check: 368's tail == page 370, which itself ends with 371; 368 additionally translates four inline dhikrs that 370 leaves untranslated).
- mulhaq_b549 «دعاهای سجده شکر» = the ERF 370 text verbatim in 368's fuller wording, minus the closing 371 part → «ر.ک.» mulhaq_b551 (ERF 371, already letter-identical). Old item had Persian inside arabic, two duplicated old-edition lines and AI glosses (flag dropped).
- amal_235 «سجده شکر پس از نماز و هنگام نعمت» (broken old-edition copy of all of 368, source left as the MahdiMedia5 channel) = ERF 368 verbatim up to «دعاهای سجده شکر» + «ر.ک.» b549/b551; source → ERF 368.
- nawafil_yawmiyya: sections 0–21 (old-edition copy of the sajda chapter starting mid-sentence) removed + «ر.ک.»; the remaining sections are the old-edition «فصل دوم/سوم/چهارم» of the daily-acts chapter (still mislabeled «نوافل یومیه» — open for s33).
- deleted sajda_shukr → mulhaq_b549 (old-edition copy of 370+371; Arabic differs only by Persian instructions inside it and «رئوف/رؤوف»; lost only old-edition Persian wording and the note «پس از نمازها مستحب است.»).
- deleted amal_168 «دعای آمرزش در شب‌های جمعه و شب عرفه» → amal_268 (whole-page copy of ERF 768 «دعاهای شب جمعه» = amal_268 act 6; the title names «اللهم من تعبّأ…», standalone tg_MAFATIH10313_839 — owner Q5 policy).
- amal_268 act 6: du'as 1–2 → tg_MahdiMedia5_9294 (post holds both; du'a 2's ERF Arabic has «بعملي»/«بذنوبي» not in the post → Telegram rule), du'a 3 → tg_MAFATIH10313_839 (ERF letters all inside it); lead-ins kept + «ر.ک.». Lost: Ansarian translations of the three du'as (translation-only).

### s32 batch 3 — Ramadan after-prayer du'as (ERF 109 / 830, post MAFATIH10313/1333)
- amal_060 «… یا علی یا عظیم» (shifted/mismatched scrape) = ERF 109 lead-in + du'a verbatim; amal_061 «… اللهم ادخل علی اهل القبور السرور» (shifted scrape) = whole ERF 830 verbatim. Both letter-identical to the Arabic of post 1333.
- dua_baad_fariza_ramadan (ERF 109 slice): the three du'as removed (hajj → amal_062 yamani13 «دعای حج بیتک الحرام», ERF letters inside it; «یا علی…» → amal_060; «اهل القبور…» → amal_061); lead-ins kept + «ر.ک.». Lost: the Ansarian translation of the hajj du'a (amal_062 keeps yamani13's).
- amal_ch_279 (post 1333 itself: the three du'as, Arabic only; hajj du'a with «[فِی طَاعَتِکَ]», which amal_062 lacks) left unchanged — open for s33.

### s32 batch 4 — dua_maqatel (old-edition copy of the Mafatih chapter «du'as 8–15»)
- dua_maqatel «دعا مقاتل» held, under that title, an old-edition copy of du'as 8–15 of the Mafatih chapter (Maqatil, Jibril, Sari' al-ijaba, «یا من تحل», Faraj, «توفیق الطاعة», Hujjat, Istighatha) plus the start of Munajat al-Ta'ibin. Now = the Maqatil du'a only, «دعای مقاتل»: Arabic verbatim from its own post MAFATIH10313/68 (Telegram rule — the post reads «أَدْعُكَ [أَدْعُوكَ]» where ERF 58 has «أَدْعُوكَ»), ERF 58 intro + Ansarian translation (the post has no translation).
- deleted mulhaq_ch_khatm_muqatil «ختم دعای مقاتل» (ERF 58 verbatim, ملحقات) → dua_maqatel (same du'a; everything but the Telegram Arabic variant is identical).
- New standalone items (duas/مشهور, right after dua_maqatel), each = whole ERF page verbatim (letter-check vs page: only the «پخش صوت» labels differ): dua_erf59 «دعایی که جبرئیل به پیامبر(ص) آموخت», dua_erf60 «دعای سریع الاجابه», dua_erf64 «دعای «الهی بحق من ناجاک» حضرت حجت (عج)», dua_erf65 «دعای سلام الله الکامل التام (استغاثه به امام زمان (ع))» (one Persian fragment that split put in arabic moved back into the translation).
- Already standalone (Arabic letters of the removed sections verified inside): ERF 61 → dua_sahifeh_7, ERF 62 → ph_عظم_البلا, ERF 63 → ph_دعای_امام_مهدی_ع, Munajat → munajat_taebin. Lost: old-edition Persian wording of those parts, and two old-edition Arabic words in the Istighatha («مُعْلِن», «الْمُرْتَضَى») that ERF 65 does not have.

### s32 batch 5 — Qamus, Hazin (Telegram rule / repost merge)
- deleted dua_qamus → tg_MAFATIH10313_124 «دعای قاموس (سیفی صغیر)»: both pointed at post MAFATIH10313/124; dua_qamus held the yamani13 text whose Arabic differs from the post (basmala, «الطيبين الطاهرين») with another translation → Telegram rule. tg_MAFATIH10313_124 holds all 38 post lines verbatim; moved duas/حفظ → duas/مشهور (dua_qamus's position). Lost: yamani13 translation, the two Arabic additions, heading «دعای سیفی صغیر معروف به دعای قاموس».
- deleted tg_MahdiMedia5_44243 «دعای حزین (… پس از نماز شب)» → tg_MAFATIH10313_984: body Arabic letter-identical; its Arabic heading «دعاء الحزين وهو دعاء الإمام زين العابدين عليه السلام بعد صلاة الليل» merged verbatim into 984 section 0 (whose Persian is that heading's translation); lost only its non-post Persian translation.

### s32 wrap-up
- dupstats docs/audit/DUPLICATES_s32 (after batch 5): 20 exact groups (50 items, 30 redundant; s31 20/30); 5 near-duplicate pairs (s31 7); item-level redundant Arabic 6.8% (s31 7.1%); shared 8-gram text 39.5% (s31 40.1%).
- Manifest: 1976 data rows × 11: ok 1280, fixed 199, review 10, deleted 487 (1489 live; 4 new rows dua_erf59/60/64/65). Handoff: docs/audit/HANDOFF_PROMPT_s33.txt. Owner question c644 (s31) still unanswered — not acted on; new question: 1335 vs dua_ya_man_arju.

## s33

### batch 1 — Ramadan after-prayer du'as (post MAFATIH10313/1333)
- amal_062 «دعای حج بیتک الحرام» (fixed): Telegram rule — post 1333 has «أَنْ تُطِیلَ عُمُرِی [فِی طَاعَتِکَ]» where the yamani13/old copy had «عمري(عمري)» (the only non-spelling difference; «الآخرة» ligature is spelling). Arabic now verbatim from the post, split over the 9 existing translation lines (post has no translation → existing translation kept); the duplicate yamani13 Arabic block (section 1, «همراه با ترجمه») removed; intro line kept. Backup docs/audit/replaced/amal_062.s33.json.
- amal_ch_279 «دعاهای پس از نماز در ماه رمضان» (fixed): standalone-du'a rule — its three du'as removed: hajj → amal_062 (now verbatim post), «یا علی یا عظیم» → amal_060 and «اهل القبور» → amal_061 (Arabic letter-for-letter equal to the post). Post heading, the three 🎁 headings and footer kept; note «ر.ک.». Nothing lost. Backup docs/audit/replaced/amal_ch_279.s33.json.
- Reviewed, kept: amal_rajab_yamani / amal_ch_336 (both yamani13.com/rajab) — different presentations of the Rajab adhkar, each with lines the other lacks (amal_ch_336: per-day counts «… بار در روز»; amal_rajab_yamani: the verses' Arabic and the fasting/istighfar lines) → not a duplicate under the owner rules.

### batch 2 — after-night-prayer du'a (Telegram repost merge)
- deleted mulhaq_ar_dua_baad_layl «دعا بعد از نماز شب و فجر» (post MahdiMedia5/271, Arabic channel, undiacritized) → tg_MAFATIH10313_342 «دعای امام احمد الحسن (ع) برای آمرزش گناهان» (post 342, diacritized + Persian): normalized Arabic identical; per the owner's repost-merge rule its Arabic heading «دعاء بعد صلاة الليل وبعد صلاة الفجر:» and citation «📚الجواب المنير عبر الأثير -ج٤.» were added verbatim to the keeper (both checked in the raw post). Keeper stays in duas/روزانه. Nothing lost.
- Reviewed, kept: dua_ch_022 «دعا برای بخشش حق الناس» — same du'a Arabic as 342 but carries its own commentary lines (متشابهات excerpts, صلهٔ امام, دعای امام سجاد در روز دوشنبه) the keeper lacks → owner rule 3: not deleted.
- Left for s34 (need dates/diff work): dua_sahifeh_7 / tg_MAFATIH10313_87 (Arabic «ف/و» and «نكسن» differ; different translations; dua_sahifeh_7 has Kaf'ami/Imam Hadi intro) and tg_MahdiMedia5_37683 / tg_MAFATIH10313_2813 (سهم اللیل; different headings, «بجای کذا» wording, different translations).

### batch 3 — «سهم اللیل» / «تیر شب» (Telegram repost merge, two channels)
- deleted tg_MAFATIH10313_2813 «دعای «تیر شب» برای حاجات دشوار» (post 2813, 27 Feb 2026, message of Sayyid Wathiq Husayni) → tg_MahdiMedia5_37683 «دعای سهم اللیل» (post 37683, 21 Mar 2026, newer): raw-post Arabic bodies string-identical (1499 chars). Merged verbatim into the keeper: the older post's Persian intro, its Persian translation of the body (keeper re-split on its paragraphs; the newer post has no translation, so the keeper's earlier non-post translation of body sections 3–5 was replaced), the line «(به‌جای کذا و کذا، حاجتت را طلب می‌کنی).» (moved from X's Arabic field to the translation field) and «(سید واثق حسینی: از شما درخواست دعا دارم.)». Newer post's heading, «وتطلب حاجتك.» and «المصدر: مصباح الكفعمي.» kept. Backups: docs/audit/deleted/tg_MAFATIH10313_2813.json, docs/audit/replaced/tg_MahdiMedia5_37683.s33.json.

### s33 wrap-up
- dupstats docs/audit/DUPLICATES_s33 (after batch 3): 19 exact groups (47 items, 28 redundant; s32 20/30); 4 near-duplicate pairs (s32 5); item-level redundant Arabic 6.7% (s32 6.8%); shared 8-gram text 39.3% (s32 39.5%).
- Manifest: 1976 data rows × 11: ok 1275, fixed 202, review 10, deleted 489 (1487 live). Handoff: docs/audit/HANDOFF_PROMPT_s34.txt. Owner questions (c644; 1335 vs dua_ya_man_arju) still unanswered — not acted on; no new question.

## s34

### batch 1 — «یا من تحل» (dua_sahifeh_7 / tg_MAFATIH10313_87): reviewed, both kept
Raw posts MAFATIH10313/78 (2021-12-19 16:05 Tehran; standalone post, Arabic only, «#توصیه سیداحمدالحسن ع») and /87 (16:21; item 8 of the numbered daily-acts list of posts 85–86, with its own Persian translation; its trailing line «9-قرائت دعای امام حسین…» belongs to tg_MAFATIH10313_88). dua_sahifeh_7 Arabic = post 78 letter for letter (keeps ERF 61 intro + existing translation, since the post has none); tg_MAFATIH10313_87 = post 87 letter for letter. The posts differ in the Arabic itself («فهِيَ/وَ هِيَ», «سُنَنِكَ [سُنَّتِكَ]/سُنَّتِكَ», «الصِّعَابُ/الصِّعَابَ», bracketed/unbracketed ending), in translation and in context → not a repost; Telegram rule already satisfied for both. No text change; manifest notes only.

### batch 2 — حرز حضرت فاطمه (tgconf dua_ch_032 / tg_MAFATIH10313_131)
ERF 499 (dua_ch_032 section 3) reads «بِرَحْمَتِكَ أَسْتَغِيثُ»; the channel post MAFATIH10313/131 (2021-12-20 12:50 Tehran) reads «بِرَحْمَتِكَ اسْتَغْنَيْتُ» — an Arabic difference, so the Telegram rule makes the post text authoritative; the post is already its own item tg_MAFATIH10313_131 (letter-identical, with translation). Standalone-du'a rule: section 3 removed from dua_ch_032 and its heading «دوم: حرز حضرت فاطمه (عَلَيهَا السَّلَامُ):» now ends «ر.ک. «حرز حضرت فاطمه علیها السلام» (tg_MAFATIH10313_131)». Intro and first du'a unchanged. Backup with the ERF reading and Ansarian translation: docs/audit/replaced/dua_ch_032.s34.json.

### s34 wrap-up
- dupstats docs/audit/DUPLICATES_s34: 19 exact groups (47 items, 28 redundant); 4 near-duplicate pairs; item-level redundant Arabic 6.7%; shared 8-gram text 39.3% (unchanged from s33).
- Manifest: 1976 data rows × 11: ok 1275, fixed 202, review 10, deleted 489 (1487 live). Handoff: docs/audit/HANDOFF_PROMPT_s35.txt. Owner questions (c644; 1335 vs dua_ya_man_arju) still unanswered — not acted on; no new question. Short session (daily budget 85% at start).

## s35

### batch 1 — tgconf ziyarat_shuhada_uhud / ziyarat_shuhada_karbala
- Post MAFATIH10313/545 (2024-04-13) «زیارت شهدای احد» vs ERF 206 copy: ERF-derived Arabic lacked «أَشْهَدُ أَنَّ» and had typo «لرسوتله» → Telegram rule: ziyarat_shuhada_uhud Arabic = post 545 word-for-word (6 paragraphs on the 4 existing translation sections); post has no translation → Ansarian kept. Status fixed.
- ziyarat_shuhada_karbala: its first sections were the same Uhud ziyarat (ERF 206) → removed with «ر.ک.». Item set to review: mislabel — no Karbala-martyrs text; holds ERF 207/208/209 (unique, no other item) + ERF 210+ (mostly in ziyarat_fazilat_amir). Real Karbala-martyrs text sits inside ziyarat_wareth / ziyarat_hussein_mutlaqa / amal_171.

### batch 2 — tgconf namaz_ghufayla / taqibat_maghrib
- Post MAFATIH10313/2622 (2025-12-31) = namaz_ghufayla word-for-word. taqibat_maghrib's Ghufayla (ERF) differs in Arabic («وَ آلِهِ» vs post «وَ آلِ مُحَمَّدٍ», twice) → Telegram rule + standalone-dua rule: Ghufayla sections removed from taqibat_maghrib, intro sentence kept + «ر.ک. «نماز غفیله»». ERF instructions/hadith remain in amal_salat_ghafila and amal_230 (nothing lost). Not touched: amal_230/amal_232 (long mixed taqibat items that also hold Ghufayla) — candidates for the standalone-dua rule.

### batch 3 — tgconf tg_MahdiMedia5_13189 / amal_031
- Post MahdiMedia5/13189 (2024-02-08) = tg item word-for-word. ERF 97 copy inside amal_031 differs in Arabic (post lacks «الَّذِى أَكْرَمْتَنا بِهِ أَوَّلُ أَشْهُرِ الْحُرُمِ…», other readings) → Telegram rule + standalone-dua rule (as s34 batch 2): dua sections removed from amal_031, intro «هفتم…» ends «ر.ک. «دعای روز مبعث (۲۷ رجب)»»; «نویسنده گوید…» and «هشتم…» kept. Backup with ERF Arabic + Ansarian translation: replaced/amal_031.s35.json.

### batch 4 — tgconf tg_MahdiMedia5_35267 / amal_044
- Post MahdiMedia5/35267 (2026-01-22) = tg item word-for-word. ERF 104 copy of «اللّٰهُمَّ إِنِّى أَسْأَلُكَ بِحَقِّ الْمَوْلُودِ…» in amal_044 differs in Arabic («طَلِبَةٍ/طَلِبَته», «نَنْتَظِرُ/نَنْظُرُ», «مُسِيءٍ») → Telegram rule + standalone-dua rule: dua sections removed, intro ends with «ر.ک.»; Imam Husayn's Ashura dua and Ibn Ayyash note stay. Backup replaced/amal_044.s35.json.

### batch 5 — tgconf tg_MahdiMedia5_3758 / tg_MahdiMedia5_35716 / amal_049
- amal_049 «زیارت امام زمان در شب نیمه شعبان» (ERF 105) vs the dua inside two channel posts: posts lack «هٰذِهِ» after «لَيْلَتِنا» and differ in other readings → Telegram rule: amal_049 Arabic = newest post MahdiMedia5/35716 (2026-02-02) word-for-word; posts are Arabic-only → Ansarian translation kept. Status fixed.
- Standalone-dua rule: the dua removed from tg_MahdiMedia5_35716 (sections 16 tail–20) and tg_MahdiMedia5_3758 (10–14); intros «أن يدعو بهذا الدعاء…» kept with «ر.ک.». 3758 (2023-03-07) and 35716 are not reposts (different intro/list texts) → both kept. 3758's only dua reading difference: no «عَنْ» in «الْمَسْتُورِ عَنْ عَوالِمِهِمْ». Backups replaced/*.s35.json.

### batch 6 — DUPLICATES_s34 cluster amal_073 / amal_080
- amal_073 «اعمال سحرهای ماه رمضان» sections 17–18 = amal_080 «تسبیحات سحر» (ERF 119) word-for-word in Arabic and translation → standalone-dua rule: removed from amal_073, «هشتم: این تسبیحات…» ends «ر.ک. «تسبیحات سحر»». Backup replaced/amal_073.s35.json.

### s35 wrap-up
- All listed tgconf pairs closed. dupstats DUPLICATES_s35: 19 exact groups (28 redundant), 4 near pairs, item-level redundant Arabic 6.6%, shared 8-gram text 38.9%. New exact pair: amal_232 / taqibat_maghrib (both ERF 5) → s36 step 2. Kit copied to tools/audit/s35kit. Handoff: docs/audit/HANDOFF_PROMPT_s36.txt.

## s38

### batch 1 — remaining standalone-dua list (orph.py)
- Deleted dua_ch_042 «دعای حضرت یونس» (Q5 mislabel: mid-dua fragment, exact inside amal_167 6–7 and mulhaq_daf_tab_ch 19–20; real text = tg_MAFATIH10313_138).
- Deleted amal_078 «دعای سحر دیگر» → amal_079 (Arabic contiguous inside keeper; only abridged non-source translation).
- Deleted mulhaq_c634 → mulhaq_c672 (letter-identical except «لااله» spacing; abridged translation).
- dua_ch_025 sec 6 (= mulhaq_c672) → ر.ک.
- mulhaq_dua_khatna (= ERF 557 verbatim): «بیست وششم» removed from khawas_surahs (30–31) and mulhaq_ar_kursi (42–43) → ر.ک. (misaligned heading «تفال به قرآن…» in mulhaq_ar_kursi kept).
- amal_ch_270 (post, «اعمال قبل از خواب»): 🌟 Sahifa-7 block (= dua_sahifeh_7, word-identical) → ر.ک.; verses before/after kept.
- amal_005 vs amal_003: no overlap (orph 0) → dropped from list.

### batch 2 — nawafil_yawmiyya (Q5)
- nawafil_yawmiyya «نوافل یومیه» = old-print copy (ص 1505–1520) of ERF 374–386. New verbatim-ERF items (amals/amal): amal_erf375 «دعای «اللهم رب هذه الدعوة التامه» برای بعد از نماز ظهر» (اعمال روزانه), amal_erf376 «آداب و تعقیبات و نافله نماز عصر» (نمازهای مستحب), amal_erf377 «دعای خروج از مسجد» (اعمال روزانه), amal_erf380 «آداب و تعقیبات نماز عشا» (نمازهای مستحب). Other pages already standalone (374 amal_ch_276, 378 amal_tolue_ghorub, 379 amal_ch_286, 381–382 adab_nawm_mulhaq, 383 awdha_ihtilam, 384 mulhaq_b559, 385 mulhaq_b561, 386 amal_249; sec 1 = taqibat_mushtarak). nawafil_yawmiyya deleted (char-12-gram coverage of every Arabic section ≥0.59–1.0; gaps = old-print variants only). No code refs.

### batch 3 — mulhaq_c644 «ترجمه_ماشینی» flag vs ERF 493
- Only two Arabic lines have no Ansarian translation in ERF 493. «اللهم لاتجعلني من المعارين…»: ERF gives only the «یعنی:» gloss → the non-source AI line was removed and the gloss is now its translation (= ERF). «آمِینَ رَبَّ الْعالَمِینَ»: no ERF translation → AI line kept per rule → flag stays true (correct).

### s38 checked and kept (no change)
- amal_ch_295 / amal_ch_281 / amal_ch_289: three different posts (different instructions), only the shared آیه سخره Arabic → not duplicates.
- tg_MAFATIH10313_1522/1641/1669 and 1475/1530/1549: different night prayers (different rak'at/reward), same surah text → kept.
- amal_rajab_yamani / amal_ch_336: as s33 (two different presentations, each with unique lines).
- dua_sahifeh_7 / tg_MAFATIH10313_87: posts 78 (Arabic only, 2021-12-19 16:05) and 87 (16:21, channel translation); Arabic differs in «فهي/وهي», «سننك [سنتك]»; dua_sahifeh_7 also has ERF intro + Ansarian → owner question.
- dua_jome_mafatih: verse translations differ from erfan book 131/18–21 (older Ansarian edition) → owner question; status review.

### s38 wrap-up
- dupstats DUPLICATES_s38: 1485 live items; 18 exact groups (27 redundant); 4 near pairs; item-level redundant Arabic 193 items = 6.0% (s37: 196 = 6.1%); shared 8-gram text 38.0% (s37: 38.2%). Kit: tools/audit/s38kit.
