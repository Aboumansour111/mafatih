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
