تو روی پروژه اپ «مفاتیح یمانی» کار می‌کنی. ریپو: github.com/Aboumansour111/mafatih، شاخه کار: content-audit (اپ اندروید کاتلین در پوشه native/، نسخه فلاتر در lib/).

اول این فایل را کامل بخوان و طبق آن عمل کن:
docs/audit/PROGRESS.md
(هدف، پنج منبع با لینک، قوانین فرمت، مراحل، فایل manifest و گزارش پیشرفت آنجاست.)

خلاصه کار:
1. برای هر محتوای اپ (دعا، زیارت، اعمال در native/app/src/main/assets/data/*.json) منبعش را از بین این منابع پیدا کن: سایت yamani13.com/doa، مفاتیح‌الجنان سایت erfan.ir، کانال‌های تلگرام MahdiMedia5 و MAFATIH10313، و صحیفه مهدویه (PDF در docs/audit/sources/).
2. متن اپ را با منبع مقایسه کن و اگر ناقص است، کلمه‌به‌کلمه از همان منبع تکمیل کن.
3. دعای کمیل باید نسخه yamani13 باشد، نه عرفان.
4. هر چیزی که در صحیفه مهدویه هست و در اپ نیست، با متن کامل اضافه شود.
5. فرمت حفظ شود: عربی در فیلد arabic و فارسی در فیلد translation جدا باشد. متن تک‌زبانه عربی را خودت به فارسی ترجمه کن و در manifest با translation=AI علامت بزن. متن تک‌زبانه فارسی دست نخورد. id ها عوض نشوند.
6. بعد از هر ویرایش، همان فایل JSON را در lib/data/ هم به‌روز کن.

روش کار:
- از جایی ادامه بده که «قدم بعدی» در PROGRESS.md و ستون status در docs/audit/manifest.csv نشان می‌دهد. کاری که status آن ok یا fixed است را دوباره انجام نده.
- تا جای ممکن تطبیق را با اسکریپت‌های tools/audit/ انجام بده (کد، نه خواندن دستی متن) تا هزینه کم بماند؛ فقط موارد incomplete و review را خودت بررسی کن.
- قبل از شروع یک دسته، ستون owner آن دسته را در manifest پر کن.
- کار را دسته‌به‌دسته commit کن و بعد از هر commit، manifest و بخش «گزارش پیشرفت» و «قدم بعدی» در PROGRESS.md را به‌روز کن، طوری که اگر کار وسط راه قطع شد، نفر بعدی دقیقاً بداند کجا را ادامه دهد.
- هرگز متن را خلاصه یا بازنویسی نکن؛ فقط از منبع منتقل کن.
- در پایان، اگر تغییری در محتوا دادی، push به شاخه content-audit کافی است؛ بیلد را فقط وقتی بگیر که از تو خواسته شده.

نکات مهم از دور قبل:
- برای تکمیل خودکار از tools/audit/splice.py استفاده کن؛ اول dry run بگیر و بعد اعمال کن.
- این موارد را فقط دستی تکمیل کن: dua_nudba و dua_nadba_ziy (صفحه yamani13 دعای نور را هم دارد)، namaz_mahdi و ziyarat_qobur_momenin (عبارات عربی کوتاه داخل توضیح فارسی تکراری می‌شوند)، tg_MAFATIH10313_1471.
- بسیاری از موارد «ناقص» فقط ترجمه فارسی متفاوت، سرتیتر کانال یا فاصله‌گذاری متفاوت دارند؛ این‌ها را تغییر نده و ok بزن.
- اگر مطمئن نیستی انتهای متن منبع مال همین دعاست یا متن بعدی، چیزی اضافه نکن و review بزن.

هشدار جدی درباره PDF صحیفه مهدویه:
- لایه متنی این PDF خراب است و حروف را جابه‌جا می‌کند (مثلاً «املهدویه» به‌جای «المهدویه» و «امحد» به‌جای «احمد»). هرگز متن را مستقیم از pdftotext کپی نکن.
- متن را با OCR عربی (مثلاً tesseract با زبان ara) از تصویر صفحه بخوان و خروجی را با تصویر صفحه مقایسه کن.
- هیچ کلمه‌ای را حدسی تبدیل یا «اصلاح» نکن. هر کلمه‌ای که وارد اپ می‌شود باید یک کلمه درست و معنی‌دار عربی/فارسی باشد، دقیقاً مطابق متن چاپی صحیفه.
- اگر کلمه‌ای خوانا نبود یا مطمئن نبودی، آن مورد را وارد نکن و در manifest با review و شماره صفحه علامت بزن.

---

## پرامپت ادامه (پایان نشست ۶ — ۱۴۰۵/۰۹/۱۴)

وضعیت: از ۱۹۶۰ ردیف manifest (۱۷ آیتم sah_ جدید در نشست ۶)، ok ۱۷۴۰، fixed ۵۰، review ۹۸، no_source ۷۲. ردیف‌های ok و fixed را دوباره کار نکن. از docs/audit/PROGRESS.md و docs/audit/HANDOFF_PROMPT.md و ستون status/notes در docs/audit/manifest.csv پیروی کن (یادداشت‌های نشست ۵ با پیشوند s5: و نشست ۶ با s6:). فهرست مطالب صحیفه و حکم هر مدخل: docs/audit/sahifa_toc.csv (ستون verdict).

منابع: yamani13.com/doa، erfan.ir (صفحات ۱ تا ۱۰۰۹؛ کش در گیت نیست: اول pip install beautifulsoup4 lxml، بعد ERF_ALL=1 python3 tools/audit/fetch_sources.py erfan و سپس fetch_sources.py telegram، yamani، sahifa)، تلگرام MahdiMedia5 و MAFATIH10313، و PDF صحیفه مهدویه.

قوانین ثابت:
• متن ناقص فقط کلمه‌به‌کلمه از منبع کامل شود؛ هرگز خلاصه یا بازنویسی نکن. متنی که با «...» خلاصه شده باید کامل بازسازی شود.
• دعای کمیل باید نسخه yamani13 باشد. dua_kumayl و ziyarat_ashura دست نخورند.
• عربی در arabic، فارسی در translation. متن فقط عربی ترجمه فارسی AI بگیرد با translation=AI. متن فقط فارسی دست نخورد. id ها عوض نشوند.
• بعد از هر ویرایش JSON در native/app/src/main/assets/data، کپی به lib/data. قبل از هر دسته owner پر شود. هر دسته یک کامیت + به‌روزرسانی manifest و PROGRESS.md (با tools/audit/progress.py "<شرح>"). آخر کار push. build فقط اگر خواستم.
• اختلاف فقط در واژه‌های فارسی، عنوان‌ها یا فاصله = ok. GAP که متنش در آیتم هم‌منبع مجاور هست (مرز آیتم، و عنوان آیتم نشان می‌دهد زیربخش است) = ok با ذکر نام آیتم در notes. اگر آیتم کلی و آیتم مجاور کپی کامل‌تر آن است، ok نزن.
• اگر مطمئن نیستی دنبالهٔ منبع مال همین آیتم است، چیزی اضافه نکن و review بزن با دلیل در notes.
• صحیفه: لایه متنی PDF خراب است؛ هرگز از pdftotext کپی نکن (فقط شمارهٔ صفحه‌های فهرست از آن قابل‌اعتماد است). عربی را از تصویر صفحه (pdftoppm -f N -l N -r 200 -png؛ برای اعراب ریز -r 300 و برش) بخوان و با OCR در docs/audit/sahifa_ocr مقایسه کن؛ حدس نزن؛ مورد مشکوک review با شماره صفحه. آیتم جدید: source_code=SAH، شماره صفحه در notes، id با پیشوند sah_. اگر جای‌نگهدار خالی هم‌موضوع در اپ هست، به‌جای آیتم جدید همان را پر کن (مثل dua_hajar_aswad).

ابزارها (tools/audit):
• پوش با api_push.py: python3 tools/audit/api_push.py . Aboumansour111/mafatih content-audit سپس git fetch --depth 1 origin content-audit و git reset --soft FETCH_HEAD.
• erfspec.py <doc> "<عبارت شروع>" "<عبارت پایان>" --file F --id ID [--mode rebuild --replace all|a,b | --mode addsec --after N] [--intro] --note "..." --out spec.json — پوشش باید 1.000 باشد؛ بعد rebuild.py/addsec.py <spec> اول --dry. نشانهٔ end یکتا بده. (متن فقط‌فارسی: --intro لازم است.)
• best_source.py، doccov.py <id> <erfan id> [--fa] [--ctx]، loc.py، linecheck.py، sibling_check.py <file>، addsec.py، rebuild.py، fill.py (اول --dry)، match.py (فقط روی کپی)، sahifa_coverage.py، sahifa_toc.py (جدید: فهرست صحیفه ← sahifa_toc.csv؛ اجرا ستون verdict را پاک می‌کند، قبلش پشتیبان بگیر)، progress.py.
• کمکی‌های نشست ۶ (در /tmp بودند، اگر لازم شد دوباره بساز): بررسی سطربه‌سطر پست تلگرامِ خودِ آیتم از docs/audit/cache/telegram/<chan>.json (کلید = شمارهٔ پست؛ برای پست ریپلای که در کش فقط نقل‌قول دارد: https://t.me/<chan>/<n>?embed=1)؛ جستجوی عبارت نرمال‌شده در کل اپ؛ پوشش اجتماعِ آیتم‌های هم‌منبع روی یک صفحهٔ ERF.

قدم‌های بعدی به ترتیب:
1. صحیفه (گام ۵) — باقی‌ماندهٔ فهرست: ۱۶ مدخل sahifa_toc.csv با verdict «بررسی نشد (s6)» (اعمال روزانه ص ۹۱–۱۴۵، دعای افتتاح ص ۲۱۴–۲۱۹، قراءة سورة القدر ص ۲۲۵) را با تصویر صفحه بررسی کن (متن‌های اعراب‌دار با OCR پوشش کم نشان می‌دهند؛ با عبارت کلیدی در اپ جستجو کن). کاندیدهای no_source که احتمالاً از صحیفه‌اند (پوشش OCR): azkar_subh ص ۹۳–۹۵ (۶۸٪)، dua_hayat_qalb ص ۱۴۱–۱۴۳، mulhaq_b539 ص ۹۳–۹۵، dua_salat_nashiya ص ۱۲۵–۱۲۷؛ و dua_reza_li_mahdi (ص ۱۶۰–۱۶۴)، amal_qabl_al_nawm_sahifa، dua_azkar_rajab_sahifa، amal_qiraat_sur_khas (ص ۱۳۱)، dua_marifat_al_haqq (ص ۳۰۰) — با تصویر صفحه تطبیق و اگر کامل بود source=SAH و ok.
2. review باقی‌مانده (۹۸): عمدتاً ترکیبی یا عنوان نامرتبط؛ گروه صفحات چندآیتمی ERF 349 (تسبیح زهرا/تربت) و ERF 361 (تعقیبات صبح) و ERF 2 (amal_taqibat_moshtarak) و ERF 449 (mulhaq_c572) — محتوای زیادی از این صفحات در هیچ آیتمی نیست؛ برای هر آیتم فقط زیربخش خودش را بسنج. mulhaq_safe_burn_drown (ERF 493)، mulhaq_safe_morning (ERF 510)، mulhaq_c654 (ERF 497)، mulhaq_b525/b529/b533/b535/b537/b541، dua_la_hawla، amal_ch_337، mulhaq_dua_tamjid (ERF 680)، mulhaq_b553 (ERF 389).
3. no_source (۷۲): عمدتاً ترکیبی‌های ERF 579–600، 370–389، و آیتم‌های mulhaq_ar_* کانال الأعمال العبادية.
4. ترجمه (گام ۶): آیتم‌های sah_ نشست ۶ ترجمهٔ AI دارند؛ فقط بازبینی.

موارد منتظر تصمیم من (دست نزن مگر بگویم):
- dua_alam/dua_shifa_marad/mulhaq_c578/mulhaq_taawidh_head/dua_sahm/mulhaq_c638، dua_afzal_zikr، mulhaq_b555، dua_ch_036، amal_010، amal_salat_kusuf، adab_wudu
- amal_rajab_mushtarak/amal_shaban_mushtarak/amal_shaban_nisf/amal_eid_fitr/amal_between_tulu/adab_bayn_tuluayn
- mulhaq_awdha_yekshanbe، namaz_kazem، ziyarat_sajjad_baqir_sadiq(_seshanbe)، dua_hajat_sadiq، dua_hizb_bahr، dua_ism_azam_amir، dua_ch_025، ziyarat_rawda، ziyarat_askari، ziyarat_askari_panjshanbe، ziyarat_shuhada_karbala، ziyarat_askariyain، ziyarat_wada_aemma
- dua_yawm_thalith_shaban، amal_namaz_kazim، amal_ch_292، dua_zikr_wahid_qahhar، amal_ruz_jome/amal_shab_jome/dua_jome_mafatih/dua_jome/dua_jome_ghadah_rida، ziyarat_sayyid_muhammad، dua_tasbih_jome/dua_tasbih_panjshanbe، mulhaq_b577، ziyarat_wareth/ziyarat_warith_full
- نشست ۶: amal_162 (محتوای اعمال رجب با عنوان ذکر دههٔ اول ذی‌الحجه)، adab_libas (خلاصهٔ بی‌منبع)، mulhaq_d666 و mulhaq_b495 (جای‌نگهدار)، تکراری‌ها amal_122=amal_124 (کل ERF 135) و amal_027=amal_um_dawud (کل ERF 93)، sah_ziyarat_sajjad (متن صحیفه با «...» شروع می‌شود؛ منشور کامل ۲۱.۷.۲۰۲۵ پیدا نشد)، sah_ziyarat_kazim (اعراب شعر ص ۲۹۴: «عَبَرةٍ»، «الدُموعُ»، «للعَدوُّ» همان‌طور که چاپ شده)، sah_shahadat_zahra (ص ۲۷۴: «وأنا اليه» چاپی)، و بخش‌های نثری/پرسش‌وپاسخ/علاج‌های صحیفه (ص ۶۲–۸۷، ۱۶۹–۱۷۷، ۲۳۰–۲۳۲، ۲۵۴–۲۶۲، ۲۹۸–۳۶۹، ۴۱۵–۴۴۳) که در اپ نیستند — اضافه شوند یا نه.

نزدیک ۹۵٪ سهمیه روزانه متوقف شو، push کن و یک پرامپت ادامه مثل همین بده.

## پرامپت ادامه (پایان نشست ۷ — ۱۴۰۵/۰۹/۱۴)

وضعیت: head ریموت eec0697. ok ۱۷۶۷، fixed ۶۰، review ۶۹، no_source ۶۴. ردیف‌های ok و fixed را دوباره کار نکن. منابع، قوانین ثابت و ابزارها همان پرامپت نشست ۶ (بالا) است؛ یادداشت‌های نشست ۷ با پیشوند s7:.

قدم‌های بعدی به ترتیب:
1. پنج خلاصهٔ AI را با erfspec.py (کل صفحه، --mode rebuild --replace all --intro) و rebuild.py (اول --dry) بازسازی کن و source_code=ERF و url بگذار: mulhaq_dream_matlab←ERF 546، mulhaq_d650←562، amal_110←855، amal_176←887، mulhaq_d644←552.
2. no_source/review باقی‌مانده: بهترین صفحهٔ ERF را با shingle چهارکلمه‌ای روی کش عرفان پیدا کن؛ پوشش دوطرفه ≥۸۵٪ → بازه‌های گمشده را بررسی → ok یا بازسازی. کاندیدها: ziyarat_adab (ERF 190)، ziyarat_adab_safar (187)، dua_baad_fariza_ramadan (109)، azkar_baad_namaz (349)، mulhaq_c590 (465)، dua_saa_at_yawm و mulhaq_saat_day (392/401)، mulhaq_safe_thief، سپس ترکیبی‌های ERF 579–600 / 370–389، و mulhaq_ar_*.
3. ترجمه: فقط بازبینی آیتم‌های sah_.

موارد منتظر تصمیم من: همان فهرست پرامپت نشست ۶ به‌علاوهٔ amal_070، mulhaq_c674، mulhaq_b553، dua_salat_nashiya، amal_azkar_sahifa_daily، dua_tasbih_zahra/tasbihat_zahra، amal_ch_337/mulhaq_b535، dua_la_hawla/mulhaq_b537 (جزئیات در notes با پیشوند s7:).

## پرامپت ادامه (پایان نشست ۸ — ۱۴۰۵/۰۹/۱۴)

ممیزی محتوای اپ «مفاتیح یمانی» را ادامه بده. مخزن github.com/Aboumansour111/mafatih، شاخهٔ content-audit (head ریموت را با git fetch بگیر؛ پایان نشست ۸ = کامیت «audit s8 handoff»). وضعیت: ok ۱۷۶۹، fixed ۶۸، review ۶۶، no_source ۵۷ (۱۹۶۰ ردیف). ردیف‌های ok و fixed را دوباره کار نکن. منابع، قوانین ثابت و ابزارها همان پرامپت نشست ۶ (بالا) است؛ یادداشت‌ها با پیشوند s8: (نشست بعد s9:). build نکن، به main دست نزن، PR نساز. بعد از هر دسته push (api_push.py، بعد fetch + reset --soft) و ref ریموت را تأیید کن.

کمکی‌های نشست ۸ (در /tmp/s8؛ اگر پاک شد دوباره بساز): bs.py <ids> → سه صفحهٔ برتر ERF با پوشش دوطرفهٔ shingle چهارکلمه‌ای (ایندکس /tmp/s8/erf4.pkl)؛ un.py <id> <p1,p2> [minrun] → پوشش اجتماع صفحات روی آیتم + بازه‌های گمشده؛ rv.py <page> <ids> → پوشش صفحه با آیتم‌ها؛ arc.py <page> <ids> → تکه‌های عربی اعراب‌دار صفحه که در آیتم نیست؛ setm.py <id> <status|-> <erf|-> "<note>" → به‌روزرسانی ردیف manifest با owner.
روش: آیتم فارسی ویرایش قدیمی‌تر انصاریان که همهٔ عربی صفحه را دارد و فقط واژه‌های فارسی فرق دارد = ok. آیتمی که ترجمه‌اش کوتاه‌شده/غیرمنبع یا با «...» است = بازسازی کامل با erfspec.py + rebuild.py.

قدم‌های بعدی به ترتیب:
1. no_source/review باقی‌مانده که ترکیبی‌اند (پوشش اجتماع ~۸۰٪، شکاف‌ها اغلب واریانت فاصله «و ال»/«وآل»): taqibat_mushtarak (ERF 349–353)، dua_parishani و dua_zakhireh (ERF 578–600)، dua_baraat_al_dhimma / mulhaq_ar_taqib_asr / mulhaq_ar_taqib_sobh (ERF 361–372)، amal_236 / amal_233 (ERF 8–10)، ziyarat_kazem_reza_jawad_hadi (ERF 40/293)، namaz_askari (ERF 20/27/29)، khawas_hamd_tawhid (ERF 596–597). برای هر کدام نرمال‌سازی «و» جداشده را در un.py اضافه کن، بعد بازه‌های گمشده را بسنج.
2. آیتم‌های کوچک بی‌منبع (amal_029، amal_muharram، mulhaq_b497، adab_taam، mulhaq_dream_prophet، mulhaq_namaz_layl، nawafil_mulhaq، amal_awwal_shahr، amal_fatimiyya، dua_tasbih_doshanbe، namaz_ayat): پوشش ERF زیر ۲۵٪ — منبع دیگر (تلگرام/yamani13) را بگرد؛ اگر نبود no_source بماند.
3. ترجمه: فقط بازبینی آیتم‌های sah_.

موارد منتظر تصمیم من (دست نزن مگر بگویم):
- dua_alam/dua_shifa_marad/mulhaq_c578/mulhaq_taawidh_head/dua_sahm/mulhaq_c638، dua_afzal_zikr، mulhaq_b555، dua_ch_036، amal_010، amal_salat_kusuf، adab_wudu
- amal_rajab_mushtarak/amal_shaban_mushtarak/amal_shaban_nisf/amal_eid_fitr/amal_between_tulu/adab_bayn_tuluayn
- mulhaq_awdha_yekshanbe، namaz_kazem، ziyarat_sajjad_baqir_sadiq(_seshanbe)، dua_hajat_sadiq، dua_hizb_bahr، dua_ism_azam_amir، dua_ch_025، ziyarat_rawda، ziyarat_askari، ziyarat_askari_panjshanbe، ziyarat_shuhada_karbala، ziyarat_askariyain، ziyarat_wada_aemma
- dua_yawm_thalith_shaban، amal_namaz_kazim، amal_ch_292، dua_zikr_wahid_qahhar، amal_ruz_jome/amal_shab_jome/dua_jome_mafatih/dua_jome/dua_jome_ghadah_rida، ziyarat_sayyid_muhammad، dua_tasbih_jome/dua_tasbih_panjshanbe، mulhaq_b577، ziyarat_wareth/ziyarat_warith_full
- نشست ۶: amal_162، adab_libas، mulhaq_d666، mulhaq_b495، amal_122=amal_124، amal_027=amal_um_dawud، sah_ziyarat_sajjad، sah_ziyarat_kazim، sah_shahadat_zahra، بخش‌های نثری صحیفه (ص ۶۲–۸۷، ۱۶۹–۱۷۷، ۲۳۰–۲۳۲، ۲۵۴–۲۶۲، ۲۹۸–۳۶۹، ۴۱۵–۴۴۳)
- نشست ۷: amal_070، mulhaq_c674، mulhaq_b553، dua_salat_nashiya، amal_azkar_sahifa_daily، dua_tasbih_zahra/tasbihat_zahra، amal_ch_337/mulhaq_b535، dua_la_hawla/mulhaq_b537
- نشست ۸: ziyarat_adab_safar (کپی ناقص ویرایش قدیمی adab_safar_amal از ERF 187؛ ۵۸٪ صفحه را ندارد — بازسازی از ERF 187 که کپی دقیق می‌شود، یا حذف/ادغام)، mulhaq_safe_thief (خود ERF 542 آیه را با «... تا ...» خلاصه کرده؛ اپ آیات کامل ۱۷:۱۱۰–۱۱۱ را دارد با ترجمهٔ «...»دار — آیهٔ کامل بماند یا عین ERF 542)، mulhaq_saat_day (خرده‌متن AI و تکراری dua_saa_at_yawm که حالا ERF 401 کامل است — حذف یا کپی ERF 401)

سهمیه: بعد از هر دسته billing_status را چک کن؛ نزدیک سقف متوقف شو، push کن و یک پرامپت ادامه مثل همین بده.
