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

## پرامپت ادامه (پایان نشست ۱۰ — ۱۴۰۵/۰۹/۱۴)

روی اپ «مفاتیح یمانی» کار کن: ریپو github.com/Aboumansour111/mafatih شاخه content-audit (head ریموت را با git fetch بگیر؛ پایان نشست ۱۰ = کامیت «audit s10 handoff»).

وضعیت: از ۱۹۶۰ ردیف manifest، ok ۱۷۶۷، fixed ۷۴، review ۷۴، no_source ۴۵. ردیف‌های ok و fixed را دوباره کار نکن (مگر مورد قدم ۱ پایین). از docs/audit/PROGRESS.md و docs/audit/HANDOFF_PROMPT.md و ستون status/notes در docs/audit/manifest.csv پیروی کن (یادداشت‌ها: s5: تا s10:؛ این نشست s11:). فهرست صحیفه: docs/audit/sahifa_toc.csv.

منابع: yamani13.com/doa، erfan.ir (صفحات ۱ تا ۱۰۰۹؛ کش در گیت نیست: اول pip install beautifulsoup4 lxml، بعد ERF_ALL=1 python3 tools/audit/fetch_sources.py erfan (چند بار با timeout تا ۱۰۰۴ فایل) و سپس fetch_sources.py telegram --limit 70 (چند بار تا «referenced missing: 0»)، yamani، sahifa)، تلگرام MahdiMedia5 و MAFATIH10313، و PDF صحیفه مهدویه.

قوانین ثابت:
• متن ناقص فقط کلمه‌به‌کلمه از منبع کامل شود؛ هرگز خلاصه یا بازنویسی نکن. متنی که با «...» خلاصه شده باید کامل بازسازی شود.
• دعای کمیل باید نسخه yamani13 باشد. dua_kumayl و ziyarat_ashura دست نخورند.
• عربی در arabic، فارسی در translation. متن فقط عربی ترجمه فارسی AI بگیرد با translation=AI. متن فقط فارسی دست نخورد. id ها عوض نشوند.
• بعد از هر ویرایش JSON در native/app/src/main/assets/data، کپی به lib/data. قبل از هر دسته owner پر شود. هر دسته یک کامیت + به‌روزرسانی manifest و PROGRESS.md (با tools/audit/progress.py). بعد از هر دسته push و تأیید ref ریموت. build فقط اگر خواستم.
• اختلاف فقط در عنوان‌ها یا فاصله = ok. اگر ترجمهٔ فارسی بخشی از منبع را ندارد، کوتاه‌شده، غیرمنبع یا «...»دار است = ok نزن؛ با erfspec.py و rebuild.py (اول --dry) عین منبع بازسازی کن (نه ترجمهٔ ماشینی). GAP که متنش در آیتم هم‌منبع مجاور هست = ok با ذکر نام آیتم در notes. اگر آیتم کلی و آیتم مجاور کپی کامل‌تر آن است، ok نزن.
• خروجی erfspec را قبل از اعمال چک کن: مرز عربی/فارسی گاهی اشتباه است (مثلاً ««دُرّه» فرموده است:» در arabic یا «يا»/«لا» در انتهای translation، یا چند ذکر عربی کوتاه داخل یک translation)؛ دستی اصلاح کن. آیهٔ کوتاهی که وسط جملهٔ فارسی است (مثل «خواندن سوره ﴿قل هو الله احد﴾ را ترک نکند») در translation بماند.
• rebuild.py متنِ بین دو cut را بی‌صدا دور می‌ریزد؛ بعد از ویرایش دستی spec پیوستگی را بسنج (کمکی respec.py پایین).
• اگر مطمئن نیستی دنبالهٔ منبع مال همین آیتم است، چیزی اضافه نکن و review بزن با دلیل در notes.
• صحیفه: هرگز از pdftotext کپی نکن. عربی را از تصویر صفحه (pdftoppm -f N -l N -r 200 -png) بخوان و با OCR در docs/audit/sahifa_ocr مقایسه کن؛ مورد مشکوک review با شماره صفحه. آیتم جدید: source_code=SAH، id با پیشوند sah_.

ابزارها (tools/audit):
• پوش: python3 tools/audit/api_push.py . Aboumansour111/mafatih content-audit سپس git fetch --depth 1 origin content-audit و git reset --soft FETCH_HEAD و git ls-remote برای تأیید. (فایل‌های جدید مثل specها را قبل از کامیت git add کن.)
• erfspec.py <doc> "<شروع>" "<پایان>" --file F --id ID [--mode rebuild --replace all|a,b | --mode addsec --after N] [--intro] --note "..." --out spec.json (پوشش باید 1.000؛ نشانهٔ end یکتا)، rebuild.py، addsec.py (اول --dry)، best_source.py، doccov.py، loc.py، linecheck.py، sibling_check.py، fill.py، match.py (فقط روی کپی)، sahifa_toc.py (ستون verdict را پاک می‌کند)، progress.py. برای منبع تلگرامی: متن پست را در docs/audit/rebuild/src/ ذخیره کن و همان را doc بده (نمونه: dua_tasbih_doshanbe).
• کمکی‌های نشست ۱۰ (در /tmp/s10؛ اگر پاک شد دوباره بساز): cover.py <id> [--ar] → پوشش حریصانهٔ آیتم با همهٔ صفحات ERF/پست‌های تلگرام/Y13 (shingle چهارکلمه‌ای، نرمال‌سازی «و ال»/«وال»)؛ un.py <id> <p1,p2> [minrun] [--ar] → پوشش اجتماع + بازه‌های گمشدهٔ آیتم؛ rv.py <id> <pages> [--ar] → قطعه‌های صفحه که در آیتم نیست (Y/V=واریانت/N)؛ elsewhere.py <id> → درصد تکرار هر بخش در آیتم‌های دیگر؛ spec2txt.py → متن cutها، autofix.py → جابه‌جایی «يا» و گزارش مرز، edit.py merge:i/split:i، respec.py → ساخت دوبارهٔ نشانه‌ها و کنترل پیوستگی؛ setm.py <id> <status|-> <url|-> "<note>" و setm.py --owner ids.

قدم‌های بعدی به ترتیب:
1. ۲۲ ردیف ok که نشانهٔ صفحهٔ چاپ قدیم «ص: ۱۴xx–۱۸xx» دارند (همان الگوی آیتم‌های ترکیبیِ پیوسته که در نشست ۱۰ پیدا شد): dua_goshayesh_zanashuyi، dua_hirz_amir، khawas_kursi، dua_ru_yat_al_mahdi، dua_qadha_hajat_40، dua_istikhara_sahifa33، dua_hijab_ali، dua_dafe_tab، dua_rizq، dua_ch_035، dua_ch_033، dua_sahifeh_7، dua_zikr_safar، dua_awza_jome، dua_awza_shanbe، namaz_shab، tg_MahdiMedia5_24064، ziyarat_amir، ziyarat_anbia (و dua_ism_azam_amir، dua_ch_025، ziyarat_shuhada_karbala که در فهرست تصمیم‌اند — دست نزن). برای هر کدام: بخش خودِ عنوان را با cover.py/rv.py پیدا کن؛ اگر ادامهٔ پیوستهٔ نامرتبط دارد → review با پیشنهاد برش؛ اگر ترجمهٔ فارسی بخشی از منبع را ندارد → عین منبع بازسازی.
2. review باقی‌ماندهٔ خارج از فهرست تصمیم (۲۲): dua_azkar_baad_fajr، dua_ch_045، dua_meraj_khawas، dua_qunut، dua_sahifa_39، dua_ch_030، dua_meraj، dua_shenakht_raah، dua_ayat_kursi، tg_MAFATIH10313_713، mulhaq_adhkar_sobh_sham، amal_ch_311، mulhaq_ar_taqib_zuhr، amal_ch_340، amal_262، amal_ch_329، amal_ch_325، amal_ch_291، amal_012، ziyarat_masjid_kufa، ziyarat_hussein_mutlaqa، ziyarat_hussein_doshanbe.
3. no_source باقی‌ماندهٔ خارج از فهرست تصمیم (۲۵): dua_azkar_rajab_sahifa، azkar_subh، dua_fakk_al_sihr، dua_marifat_al_haqq، dua_reza_li_mahdi، dua_zahra_panjshanbe، dua_zahra_arbia، ch_دعای_شب_پنجشنبه، ch_دعای_شب_دوشنبه، dua_laylat_al_qadr، ch_دعای_شب_متن_کانال_بدون_عنوان_مشخص، dua_meraj_shan، dua_falq_kursi_hasad، mulhaq_ar_adhkar_nawm، amal_qabl_al_nawm_sahifa، amal_231، mulhaq_ar_taqib_maghrib، mulhaq_ar_dua_baad_layl، amal_243، dua_hayat_qalb، mulhaq_b599، mulhaq_ch_khawas_meraj2، amal_qiraat_sur_khas، mulhaq_ar_kayfiyat_layl، ziyarat_masjid_saasa — با cover.py (کش تلگرام MahdiMedia5 فقط ~۷۳۰۰ پست اطراف لینک‌هاست؛ برای پست‌های دیگر https://t.me/s/MahdiMedia5?before=N).

موارد منتظر تصمیم من (دست نزن مگر بگویم):
• dua_alam/dua_shifa_marad/mulhaq_c578/mulhaq_taawidh_head/dua_sahm/mulhaq_c638، dua_afzal_zikr، mulhaq_b555، dua_ch_036، amal_010 (منبع: ERF 799)، amal_salat_kusuf، adab_wudu (منبع: ERF 343)
• amal_rajab_mushtarak/amal_shaban_mushtarak/amal_shaban_nisf/amal_eid_fitr/amal_between_tulu/adab_bayn_tuluayn
• mulhaq_awdha_yekshanbe، namaz_kazem، ziyarat_sajjad_baqir_sadiq(_seshanbe)، dua_hajat_sadiq، dua_hizb_bahr، dua_ism_azam_amir، dua_ch_025، ziyarat_rawda، ziyarat_askari، ziyarat_askari_panjshanbe، ziyarat_shuhada_karbala، ziyarat_askariyain، ziyarat_wada_aemma
• dua_yawm_thalith_shaban، amal_namaz_kazim، amal_ch_292، dua_zikr_wahid_qahhar، amal_ruz_jome/amal_shab_jome/dua_jome_mafatih/dua_jome/dua_jome_ghadah_rida، ziyarat_sayyid_muhammad، dua_tasbih_jome/dua_tasbih_panjshanbe، mulhaq_b577، ziyarat_wareth/ziyarat_warith_full
• amal_162، adab_libas، mulhaq_d666، mulhaq_b495، amal_122=amal_124، amal_027=amal_um_dawud، sah_ziyarat_sajjad، sah_ziyarat_kazim، sah_shahadat_zahra، بخش‌های نثری/پرسش‌وپاسخ صحیفه (ص ۶۲–۸۷، ۹۱–۹۴، ۱۱۳–۱۴۵، ۱۶۹–۱۷۷، ۲۲۵–۲۳۲، ۲۵۴–۲۶۲، ۲۹۸–۳۶۹، ۴۱۵–۴۴۳)، آیهٔ اعراف پایان ص ۱۱۲
• amal_070، mulhaq_c674، mulhaq_b553، dua_salat_nashiya، amal_azkar_sahifa_daily، dua_tasbih_zahra/tasbihat_zahra، amal_ch_337/mulhaq_b535، dua_la_hawla/mulhaq_b537 (نشست ۱۰: dua_la_hawla ترجمهٔ فارسی عبارات عربی ERF 361 بخش ۷ را ندارد — اگر اجازه دهی عین منبع بازسازی شود)
• ziyarat_adab_safar (کپی ناقص adab_safar_amal از ERF 187: بازسازی یا حذف/ادغام)، mulhaq_safe_thief (آیهٔ کامل بماند یا عین ERF 542)، mulhaq_saat_day (حذف یا کپی ERF 401)
• جدید نشست ۱۰ — آیتم‌های ترکیبی با عنوان نامرتبط (بخش‌ها تکهٔ پیوستهٔ ویرایش قدیمی مفاتیح، ۹۶–۹۹٪ تکراریِ آیتم‌های دیگر): dua_parishani و dua_zakhireh (متن واقعی عنوان = پست MAFATIH10313/110 و /66 که فقط در فیلد سطح‌آیتم «arabic» است و نمایش داده نمی‌شود — جایگزینی بخش‌ها با پست عین متن؟)، dua_baraat_al_dhimma (برش به ERF 361 بخش ۹ «دعای ادای قرض»؟)، mulhaq_ar_taqib_asr و mulhaq_ar_taqib_sobh (حذف ضمیمهٔ «تکمیل از مفاتیح» و نگه‌داشتن پست کانال؟)، amal_233 (برش به دعای رزق ERF 7؟)، ziyarat_kazem_reza_jawad_hadi (برش به ERF 37؟)، namaz_askari (برش به ERF 612؟)، amal_236 (اکنون عین ERF 8 + 10 = تکراری taqibat_subh و dua_tulu_ghurub — نگه‌داشتن یا حذف)
• جدید نشست ۱۰ — خلاصه/جای‌نگهدار که متن عینی‌اش در آیتم دیگر هست: amal_029 (← amal_030/amal_031)، mulhaq_dream_prophet (← mulhaq_d642)، mulhaq_namaz_layl و nawafil_mulhaq (← mulhaq_b563)، mulhaq_b497 (← dua_aliya_mazamin): بازسازی تکراری یا حذف
• جدید نشست ۱۰ — متن عربیِ ساختهٔ AI بدون منبع (با وضعیت نادرست «کلمه به کلمه از عرفان»): amal_muharram، adab_taam، amal_awwal_shahr، amal_fatimiyya، namaz_ayat: حذف یا جایگزینی با منبع واقعی

نزدیک ۹۵٪ سهمیه روزانه متوقف شو، push کن و یک پرامپت ادامه مثل همین بده.


## پرامپت ادامه (پایان نشست ۱۲ — ۱۴۰۵/۰۹/۱۴)

روی اپ «مفاتیح یمانی» کار کن: ریپو github.com/Aboumansour111/mafatih شاخه content-audit (آخرین کامیت 0e38568).

وضعیت: از ۱۹۶۰ ردیف manifest، ok ۱۷۶۷، fixed ۷۴، review ۷۴، no_source ۴۵. ردیف‌های ok و fixed را دوباره کار نکن (مگر مورد قدم ۱ پایین). از docs/audit/PROGRESS.md و docs/audit/HANDOFF_PROMPT.md و ستون status/notes در docs/audit/manifest.csv پیروی کن (یادداشت‌ها: s5: تا s10:؛ این نشست s11:). فهرست صحیفه: docs/audit/sahifa_toc.csv.

منابع: yamani13.com/doa، erfan.ir (صفحات ۱ تا ۱۰۰۹؛ کش در گیت نیست: اول pip install beautifulsoup4 lxml، بعد ERF_ALL=1 python3 tools/audit/fetch_sources.py erfan (چند بار با timeout تا ۱۰۰۴ فایل) و سپس fetch_sources.py telegram --limit 70 (چند بار تا «referenced missing: 0»)، yamani، sahifa)، تلگرام MahdiMedia5 و MAFATIH10313، و PDF صحیفه مهدویه.

قوانین ثابت:
• متن ناقص فقط کلمه‌به‌کلمه از منبع کامل شود؛ هرگز خلاصه یا بازنویسی نکن. متنی که با «...» خلاصه شده باید کامل بازسازی شود.
• دعای کمیل باید نسخه yamani13 باشد. dua_kumayl و ziyarat_ashura دست نخورند.
• عربی در arabic، فارسی در translation. متن فقط عربی ترجمه فارسی AI بگیرد با translation=AI. متن فقط فارسی دست نخورد. id ها عوض نشوند.
• بعد از هر ویرایش JSON در native/app/src/main/assets/data، کپی به lib/data. قبل از هر دسته owner پر شود. هر دسته یک کامیت + به‌روزرسانی manifest و PROGRESS.md (با tools/audit/progress.py). بعد از هر دسته push و تأیید ref ریموت. build فقط اگر خواستم.
• اختلاف فقط در عنوان‌ها یا فاصله = ok. اگر ترجمهٔ فارسی بخشی از منبع را ندارد، کوتاه‌شده، غیرمنبع یا «...»دار است = ok نزن؛ با erfspec.py و rebuild.py (اول --dry) عین منبع بازسازی کن (نه ترجمهٔ ماشینی). GAP که متنش در آیتم هم‌منبع مجاور هست = ok با ذکر نام آیتم در notes. اگر آیتم کلی و آیتم مجاور کپی کامل‌تر آن است، ok نزن.
• خروجی erfspec را قبل از اعمال چک کن: مرز عربی/فارسی گاهی اشتباه است (مثلاً ««دُرّه» فرموده است:» در arabic یا «يا»/«لا» در انتهای translation، یا چند ذکر عربی کوتاه داخل یک translation)؛ دستی اصلاح کن. آیهٔ کوتاهی که وسط جملهٔ فارسی است (مثل «خواندن سوره ﴿قل هو الله احد﴾ را ترک نکند») در translation بماند.
• rebuild.py متنِ بین دو cut را بی‌صدا دور می‌ریزد؛ بعد از ویرایش دستی spec پیوستگی را بسنج (کمکی respec.py پایین).
• اگر مطمئن نیستی دنبالهٔ منبع مال همین آیتم است، چیزی اضافه نکن و review بزن با دلیل در notes.
• صحیفه: هرگز از pdftotext کپی نکن. عربی را از تصویر صفحه (pdftoppm -f N -l N -r 200 -png) بخوان و با OCR در docs/audit/sahifa_ocr مقایسه کن؛ مورد مشکوک review با شماره صفحه. آیتم جدید: source_code=SAH، id با پیشوند sah_.

ابزارها (tools/audit):
• پوش: python3 tools/audit/api_push.py . Aboumansour111/mafatih content-audit سپس git fetch --depth 1 origin content-audit و git reset --soft FETCH_HEAD و git ls-remote برای تأیید. (فایل‌های جدید مثل specها را قبل از کامیت git add کن.)
• erfspec.py <doc> "<شروع>" "<پایان>" --file F --id ID [--mode rebuild --replace all|a,b | --mode addsec --after N] [--intro] --note "..." --out spec.json (پوشش باید 1.000؛ نشانهٔ end یکتا)، rebuild.py، addsec.py (اول --dry)، best_source.py، doccov.py، loc.py، linecheck.py، sibling_check.py، fill.py، match.py (فقط روی کپی)، sahifa_toc.py (ستون verdict را پاک می‌کند)، progress.py. برای منبع تلگرامی: متن پست را در docs/audit/rebuild/src/ ذخیره کن و همان را doc بده (نمونه: dua_tasbih_doshanbe).
• کمکی‌های نشست ۱۰ (نسخهٔ پایدار در /workspace/work/s10_helpers؛ مسیر ریپو داخلشان /workspace/work/mafatih-audit است): cover.py <id> [--ar] → پوشش حریصانهٔ آیتم با همهٔ صفحات ERF/پست‌های تلگرام/Y13 (shingle چهارکلمه‌ای، نرمال‌سازی «و ال»/«وال»)؛ un.py <id> <p1,p2> [minrun] [--ar] → پوشش اجتماع + بازه‌های گمشدهٔ آیتم؛ rv.py <id> <pages> [--ar] → قطعه‌های صفحه که در آیتم نیست (Y/V=واریانت/N)؛ elsewhere.py <id> → درصد تکرار هر بخش در آیتم‌های دیگر؛ spec2txt.py → متن cutها، autofix.py → جابه‌جایی «يا» و گزارش مرز، edit.py merge:i/split:i، respec.py → ساخت دوبارهٔ نشانه‌ها و کنترل پیوستگی؛ setm.py <id> <status|-> <url|-> "<note>" و setm.py --owner ids.

قدم‌های بعدی به ترتیب:
1. ۲۲ ردیف ok که نشانهٔ صفحهٔ چاپ قدیم «ص: ۱۴xx–۱۸xx» دارند (همان الگوی آیتم‌های ترکیبیِ پیوسته که در نشست ۱۰ پیدا شد): dua_goshayesh_zanashuyi، dua_hirz_amir، khawas_kursi، dua_ru_yat_al_mahdi، dua_qadha_hajat_40، dua_istikhara_sahifa33، dua_hijab_ali، dua_dafe_tab، dua_rizq، dua_ch_035، dua_ch_033، dua_sahifeh_7، dua_zikr_safar، dua_awza_jome، dua_awza_shanbe، namaz_shab، tg_MahdiMedia5_24064، ziyarat_amir، ziyarat_anbia (و dua_ism_azam_amir، dua_ch_025، ziyarat_shuhada_karbala که در فهرست تصمیم‌اند — دست نزن). برای هر کدام: بخش خودِ عنوان را با cover.py/rv.py پیدا کن؛ اگر ادامهٔ پیوستهٔ نامرتبط دارد → review با پیشنهاد برش؛ اگر ترجمهٔ فارسی بخشی از منبع را ندارد → عین منبع بازسازی.
2. review باقی‌ماندهٔ خارج از فهرست تصمیم (۲۲): dua_azkar_baad_fajr، dua_ch_045، dua_meraj_khawas، dua_qunut، dua_sahifa_39، dua_ch_030، dua_meraj، dua_shenakht_raah، dua_ayat_kursi، tg_MAFATIH10313_713، mulhaq_adhkar_sobh_sham، amal_ch_311، mulhaq_ar_taqib_zuhr، amal_ch_340، amal_262، amal_ch_329، amal_ch_325، amal_ch_291، amal_012، ziyarat_masjid_kufa، ziyarat_hussein_mutlaqa، ziyarat_hussein_doshanbe.
3. no_source باقی‌ماندهٔ خارج از فهرست تصمیم (۲۵): dua_azkar_rajab_sahifa، azkar_subh، dua_fakk_al_sihr، dua_marifat_al_haqq، dua_reza_li_mahdi، dua_zahra_panjshanbe، dua_zahra_arbia، ch_دعای_شب_پنجشنبه، ch_دعای_شب_دوشنبه، dua_laylat_al_qadr، ch_دعای_شب_متن_کانال_بدون_عنوان_مشخص، dua_meraj_shan، dua_falq_kursi_hasad، mulhaq_ar_adhkar_nawm، amal_qabl_al_nawm_sahifa، amal_231، mulhaq_ar_taqib_maghrib، mulhaq_ar_dua_baad_layl، amal_243، dua_hayat_qalb، mulhaq_b599، mulhaq_ch_khawas_meraj2، amal_qiraat_sur_khas، mulhaq_ar_kayfiyat_layl، ziyarat_masjid_saasa — با cover.py (کش تلگرام MahdiMedia5 فقط ~۷۳۰۰ پست اطراف لینک‌هاست؛ برای پست‌های دیگر https://t.me/s/MahdiMedia5?before=N).

موارد منتظر تصمیم من (دست نزن مگر بگویم):
• dua_alam/dua_shifa_marad/mulhaq_c578/mulhaq_taawidh_head/dua_sahm/mulhaq_c638، dua_afzal_zikr، mulhaq_b555، dua_ch_036، amal_010 (منبع: ERF 799)، amal_salat_kusuf، adab_wudu (منبع: ERF 343)
• amal_rajab_mushtarak/amal_shaban_mushtarak/amal_shaban_nisf/amal_eid_fitr/amal_between_tulu/adab_bayn_tuluayn
• mulhaq_awdha_yekshanbe، namaz_kazem، ziyarat_sajjad_baqir_sadiq(_seshanbe)، dua_hajat_sadiq، dua_hizb_bahr، dua_ism_azam_amir، dua_ch_025، ziyarat_rawda، ziyarat_askari، ziyarat_askari_panjshanbe، ziyarat_shuhada_karbala، ziyarat_askariyain، ziyarat_wada_aemma
• dua_yawm_thalith_shaban، amal_namaz_kazim، amal_ch_292، dua_zikr_wahid_qahhar، amal_ruz_jome/amal_shab_jome/dua_jome_mafatih/dua_jome/dua_jome_ghadah_rida، ziyarat_sayyid_muhammad، dua_tasbih_jome/dua_tasbih_panjshanbe، mulhaq_b577، ziyarat_wareth/ziyarat_warith_full
• amal_162، adab_libas، mulhaq_d666، mulhaq_b495، amal_122=amal_124، amal_027=amal_um_dawud، sah_ziyarat_sajjad، sah_ziyarat_kazim، sah_shahadat_zahra، بخش‌های نثری/پرسش‌وپاسخ صحیفه (ص ۶۲–۸۷، ۹۱–۹۴، ۱۱۳–۱۴۵، ۱۶۹–۱۷۷، ۲۲۵–۲۳۲، ۲۵۴–۲۶۲، ۲۹۸–۳۶۹، ۴۱۵–۴۴۳)، آیهٔ اعراف پایان ص ۱۱۲
• amal_070، mulhaq_c674، mulhaq_b553، dua_salat_nashiya، amal_azkar_sahifa_daily، dua_tasbih_zahra/tasbihat_zahra، amal_ch_337/mulhaq_b535، dua_la_hawla/mulhaq_b537 (نشست ۱۰: dua_la_hawla ترجمهٔ فارسی عبارات عربی ERF 361 بخش ۷ را ندارد — اگر اجازه دهی عین منبع بازسازی شود)
• ziyarat_adab_safar (کپی ناقص adab_safar_amal از ERF 187: بازسازی یا حذف/ادغام)، mulhaq_safe_thief (آیهٔ کامل بماند یا عین ERF 542)، mulhaq_saat_day (حذف یا کپی ERF 401)
• جدید نشست ۱۰ — آیتم‌های ترکیبی با عنوان نامرتبط (بخش‌ها تکهٔ پیوستهٔ ویرایش قدیمی مفاتیح، ۹۶–۹۹٪ تکراریِ آیتم‌های دیگر): dua_parishani و dua_zakhireh (متن واقعی عنوان = پست MAFATIH10313/110 و /66 که فقط در فیلد سطح‌آیتم «arabic» است و نمایش داده نمی‌شود — جایگزینی بخش‌ها با پست عین متن؟)، dua_baraat_al_dhimma (برش به ERF 361 بخش ۹ «دعای ادای قرض»؟)، mulhaq_ar_taqib_asr و mulhaq_ar_taqib_sobh (حذف ضمیمهٔ «تکمیل از مفاتیح» و نگه‌داشتن پست کانال؟)، amal_233 (برش به دعای رزق ERF 7؟)، ziyarat_kazem_reza_jawad_hadi (برش به ERF 37؟)، namaz_askari (برش به ERF 612؟)، amal_236 (اکنون عین ERF 8 + 10 = تکراری taqibat_subh و dua_tulu_ghurub — نگه‌داشتن یا حذف)
• جدید نشست ۱۰ — خلاصه/جای‌نگهدار که متن عینی‌اش در آیتم دیگر هست: amal_029 (← amal_030/amal_031)، mulhaq_dream_prophet (← mulhaq_d642)، mulhaq_namaz_layl و nawafil_mulhaq (← mulhaq_b563)، mulhaq_b497 (← dua_aliya_mazamin): بازسازی تکراری یا حذف
• جدید نشست ۱۰ — متن عربیِ ساختهٔ AI بدون منبع (با وضعیت نادرست «کلمه به کلمه از عرفان»): amal_muharram، adab_taam، amal_awwal_shahr، amal_fatimiyya، namaz_ayat: حذف یا جایگزینی با منبع واقعی

نزدیک ۹۵٪ سهمیه روزانه متوقف شو، push کن و یک پرامپت ادامه مثل همین بده.

==== به‌روزرسانی نشست s12 (سابق؛ s13 پایین مقدم است) ====
آخرین کامیت content-audit: e8046ce. وضعیت تقریبی: ok ۱۷۵۵، fixed ۸۲، review ۷۸، no_source ۴۵ (با progress.py تأیید کن). یادداشت‌ها s5: تا s11:؛ این نشست s12:.
فایل‌های محلی کامیت‌نشده: docs/audit/rebuild/src/erf_253-259.txt (قابل استفاده) و docs/audit/rebuild/ziyarat_hussein_mutlaqa.json (خراب؛ دوباره بساز).
کمکی‌های تازه در /workspace/work/s11h (اگر نیست از s10_helpers استفاده/بازسازی کن): secmap.py و dup.py (نقشهٔ بخش‌ها و درصد تکرار)، snap.py (snapshot پست در docs/audit/rebuild/src)، chunk.py، secfix.py، tgfmt.py، setcol.py، flag.py، erf_titles.tsv.

قدم‌های s12 (جایگزین قدم‌های بالا):
۱. ziyarat_hussein_mutlaqa: بازسازی از ERF 253–259 با snapshot موجود؛ اصلاح مرزها: «« هٰذا» را از انتهای فارسی بخش‌های ۴۲ و ۴۳ به ابتدای عربی بعدی ببر؛ بخش ۴۲ را در فارسی ۴۱ و بخش ۲۶ را در فارسی ۲۵ ادغام کن؛ «أَشْهَدُ أَنَّكُمْ حُجَجُ اللّٰهِ.» را از فارسی بخش ۱۴ جدا کن. سپس ziyarat_hussein_doshanbe را بررسی کن.
۲. قدم ۳ بالا: ۲۵ ردیف no_source خارج از فهرست تصمیم.
۳. اگر وقت ماند: ردیف‌های review دیگری که در فهرست تصمیم نیستند (با grep در manifest).

موارد منتظر تصمیم جدید (دست نزن): ۱۸ ترکیبی گام ۱ نشست ۱۱ (dua_goshayesh_zanashuyi، dua_hijab_ali، dua_dafe_tab، dua_rizq، dua_ch_035، dua_ch_033، dua_sahifeh_7، dua_zikr_safar، dua_awza_jome، dua_awza_shanbe، dua_ru_yat_al_mahdi، khawas_kursi، namaz_shab، dua_hirz_amir، dua_qadha_hajat_40، dua_istikhara_sahifa33، ziyarat_amir، ziyarat_anbia)؛ dua_qunut، amal_262، dua_ch_030، dua_ayat_kursi، amal_ch_311، mulhaq_ar_taqib_zuhr؛ مقدمهٔ بی‌منبع dua_meraj؛ تکراری amal_ch_340=dua_dafe_mas. همچنین تکراری‌های عنوانی اپ (مثل سه عوذهٔ شنبه) فعلاً دست نخورند.

==== به‌روزرسانی برای نشست s13 (این بخش بر همهٔ بالا مقدم است) ====
آخرین کامیت content-audit: c69ace2 (به‌علاوهٔ یک کامیت بعدی که فقط این پرامپت را به docs/audit/HANDOFF_PROMPT.md افزود؛ tip واقعی را با git ls-remote بگیر). وضعیت (progress.py): ok ۱۷۵۷، fixed ۸۶، review ۹۰، no_source ۲۷ (از ۱۹۶۰). یادداشت‌ها s5: تا s12:؛ این نشست s13:.
کمکی‌ها: /workspace/work/s12h (همان s11h؛ setm.py با پیشوند s12 — برای s13 کپی کن و s12→s13 جایگزین کن). برای آیتم‌های چندصفحه‌ای: snapshot با [url] بین صفحه‌ها، erfspec روی کل بازه با --intro، spec2txt → edit.py/دستی → جداکردن خط [https://erfan.ir/...] به بخش جدا → respec.py (skipped فقط «پخش صوت» و نشانی باشد) → rebuild.py --dry. نکته: ترتیب حرکات عربی (شده/فتحه) در متن عرفان متفاوت است؛ برای split عبارت کوتاه بده.

انجام‌شده در s12:
• batch1: ziyarat_hussein_mutlaqa عین ERF 253–259 بازسازی شد (۴۹ بخش، fixed، ترجمه present)؛ ziyarat_hussein_doshanbe ← review (پیشنهاد برش به بخش ۰–۲ = ERF 35).
• batch2: ۱۰ no_source ← review (همه ترکیبی/عنوان نامرتبط؛ منبع واقعی عنوان در notes): dua_azkar_rajab_sahifa، azkar_subh، dua_fakk_al_sihr، dua_marifat_al_haqq، dua_laylat_al_qadr، dua_falq_kursi_hasad، amal_qabl_al_nawm_sahifa، dua_reza_li_mahdi، dua_zahra_panjshanbe، dua_zahra_arbia.
• batch3: ok — ch_دعای_شب_پنجشنبه (MahdiMedia5/1192–1193)، ch_دعای_شب_دوشنبه (1105–1106)، ch_دعای_شب_متن_کانال_بدون_عنوان_مشخص (1134–1135)؛ fixed عین MAFATIH10313/129 — dua_meraj_shan، mulhaq_ch_khawas_meraj2، و (اتفاقی) mulhaq_khawas_meraj. نکته: کش تلگرام برای پست‌های reply گاهی پیش‌نمایش پست مرجع را ذخیره کرده (مثل 129)؛ متن را از https://t.me/s/CH?before=N+1 بگیر و در docs/audit/rebuild/src ذخیره کن.
• batch4: review (پست کانال کامل + ضمیمهٔ «تکمیل از مفاتیح» تکراری) — mulhaq_ar_taqib_maghrib (MahdiMedia5/76)، mulhaq_ar_dua_baad_layl (271)، mulhaq_ar_kayfiyat_layl (17451 + 10).

قدم‌های s13:
۱. no_source باقی‌ماندهٔ خارج از فهرست تصمیم (۷): mulhaq_ar_adhkar_nawm (۸۳٪ تکراری dua_parishani/dua_zakhireh/khawas_surahs)، amal_231، amal_243 (۳۴٪ تکراری amal_ruz_jome…)، dua_hayat_qalb، mulhaq_b599، amal_qiraat_sur_khas، ziyarat_masjid_saasa (۷۵٪ تکراری ziyarat_adab_hussein) — با cover.py/secmap.py/dup.py.
۲. اگر وقت ماند: ردیف‌های review دیگری که در فهرست تصمیم نیستند (با grep در manifest؛ همهٔ review های s12 در فهرست تصمیم پایین‌اند).

موارد منتظر تصمیم جدید از s12 (دست نزن):
• ziyarat_hussein_doshanbe: برش به بخش ۰–۲ (ERF 35؛ خودش هم تکراری ziyarat_hasan_hussein_doshanbe) یا نگه‌داشتن.
• dua_azkar_rajab_sahifa: ادامهٔ فصل رجب مفاتیح (ERF 82–97، ۶۹٪ تکراری amal_002/amal_um_dawud) — حذف، تغییر عنوان، یا معرفی منبع واقعی (شاید amal_rajab_yamani).
• azkar_subh: خلاصهٔ ERF 361 (تعقیبات مختص صبح ۱–۴) که عین متن در mulhaq_b533 هست — بازسازی تکراری یا حذف.
• dua_fakk_al_sihr: «سَحَر» رمضان (ERF 117/838/114) با «سِحر» اشتباه شده؛ متن واقعی = tg_MAFATIH10313_112 — حذف/جایگزینی/تغییر عنوان.
• dua_marifat_al_haqq، dua_laylat_al_qadr، amal_qabl_al_nawm_sahifa: مقدمهٔ چاپ قدیم انصاریان + سوره یس/الرحمن، بی‌ربط به عنوان، بی‌منبع در کش‌ها — حذف یا تغییر عنوان.
• dua_falq_kursi_hasad: سوره یس؛ متن واقعی MahdiMedia5/2370 = آیتم mulhaq_ar_kursi_hasad — حذف یا جایگزینی.
• dua_reza_li_mahdi: ادامهٔ ERF 25/27/20/1006 (۹۹.۹٪ تکراری)؛ متن واقعی ERF 315 «دعا برای امام زمان» که در اپ نیست — جایگزینی عین ERF 315 (پیشنهادی).
• dua_zahra_panjshanbe / dua_zahra_arbia: هر دو ERF 349 (تکراری)؛ متن واقعی MahdiMedia5/729 (+ترجمه MAFATIH10313/1575) و 957 که آیتم‌های tg جدا دارند — حذف یا جایگزینی.
• ch_دعای_شب_متن_کانال_بدون_عنوان_مشخص: فقط عنوان — به «دعای شب سه‌شنبه (مصباح کفعمی)» تغییر کند؟ (منبع: «دعاء ليلة الثلاثاء»؛ دعای دیگر شب سه‌شنبه = tg_MahdiMedia5_369).
• mulhaq_ar_taqib_maghrib، mulhaq_ar_dua_baad_layl، mulhaq_ar_kayfiyat_layl: حذف ضمیمهٔ «تکمیل از مفاتیح» (ERF 349 / ERF 386–389) و نگه‌داشتن پست کانال (همان گروه mulhaq_ar_taqib_asr/sobh/zuhr).

## پرامپت ادامه (پایان نشست ۱۳ — ۱۴۰۵/۰۹/۱۴)

روی اپ «مفاتیح یمانی» کار کن: ریپو github.com/Aboumansour111/mafatih شاخه content-audit (آخرین کامیت 0e38568).

وضعیت: از ۱۹۶۰ ردیف manifest، ok ۱۷۶۷، fixed ۷۴، review ۷۴، no_source ۴۵. ردیف‌های ok و fixed را دوباره کار نکن (مگر مورد قدم ۱ پایین). از docs/audit/PROGRESS.md و docs/audit/HANDOFF_PROMPT.md و ستون status/notes در docs/audit/manifest.csv پیروی کن (یادداشت‌ها: s5: تا s10:؛ این نشست s11:). فهرست صحیفه: docs/audit/sahifa_toc.csv.

منابع: yamani13.com/doa، erfan.ir (صفحات ۱ تا ۱۰۰۹؛ کش در گیت نیست: اول pip install beautifulsoup4 lxml، بعد ERF_ALL=1 python3 tools/audit/fetch_sources.py erfan (چند بار با timeout تا ۱۰۰۴ فایل) و سپس fetch_sources.py telegram --limit 70 (چند بار تا «referenced missing: 0»)، yamani، sahifa)، تلگرام MahdiMedia5 و MAFATIH10313، و PDF صحیفه مهدویه.

قوانین ثابت:
• متن ناقص فقط کلمه‌به‌کلمه از منبع کامل شود؛ هرگز خلاصه یا بازنویسی نکن. متنی که با «...» خلاصه شده باید کامل بازسازی شود.
• دعای کمیل باید نسخه yamani13 باشد. dua_kumayl و ziyarat_ashura دست نخورند.
• عربی در arabic، فارسی در translation. متن فقط عربی ترجمه فارسی AI بگیرد با translation=AI. متن فقط فارسی دست نخورد. id ها عوض نشوند.
• بعد از هر ویرایش JSON در native/app/src/main/assets/data، کپی به lib/data. قبل از هر دسته owner پر شود. هر دسته یک کامیت + به‌روزرسانی manifest و PROGRESS.md (با tools/audit/progress.py). بعد از هر دسته push و تأیید ref ریموت. build فقط اگر خواستم.
• اختلاف فقط در عنوان‌ها یا فاصله = ok. اگر ترجمهٔ فارسی بخشی از منبع را ندارد، کوتاه‌شده، غیرمنبع یا «...»دار است = ok نزن؛ با erfspec.py و rebuild.py (اول --dry) عین منبع بازسازی کن (نه ترجمهٔ ماشینی). GAP که متنش در آیتم هم‌منبع مجاور هست = ok با ذکر نام آیتم در notes. اگر آیتم کلی و آیتم مجاور کپی کامل‌تر آن است، ok نزن.
• خروجی erfspec را قبل از اعمال چک کن: مرز عربی/فارسی گاهی اشتباه است (مثلاً ««دُرّه» فرموده است:» در arabic یا «يا»/«لا» در انتهای translation، یا چند ذکر عربی کوتاه داخل یک translation)؛ دستی اصلاح کن. آیهٔ کوتاهی که وسط جملهٔ فارسی است (مثل «خواندن سوره ﴿قل هو الله احد﴾ را ترک نکند») در translation بماند.
• rebuild.py متنِ بین دو cut را بی‌صدا دور می‌ریزد؛ بعد از ویرایش دستی spec پیوستگی را بسنج (کمکی respec.py پایین).
• اگر مطمئن نیستی دنبالهٔ منبع مال همین آیتم است، چیزی اضافه نکن و review بزن با دلیل در notes.
• صحیفه: هرگز از pdftotext کپی نکن. عربی را از تصویر صفحه (pdftoppm -f N -l N -r 200 -png) بخوان و با OCR در docs/audit/sahifa_ocr مقایسه کن؛ مورد مشکوک review با شماره صفحه. آیتم جدید: source_code=SAH، id با پیشوند sah_.

ابزارها (tools/audit):
• پوش: python3 tools/audit/api_push.py . Aboumansour111/mafatih content-audit سپس git fetch --depth 1 origin content-audit و git reset --soft FETCH_HEAD و git ls-remote برای تأیید. (فایل‌های جدید مثل specها را قبل از کامیت git add کن.)
• erfspec.py <doc> "<شروع>" "<پایان>" --file F --id ID [--mode rebuild --replace all|a,b | --mode addsec --after N] [--intro] --note "..." --out spec.json (پوشش باید 1.000؛ نشانهٔ end یکتا)، rebuild.py، addsec.py (اول --dry)، best_source.py، doccov.py، loc.py، linecheck.py، sibling_check.py، fill.py، match.py (فقط روی کپی)، sahifa_toc.py (ستون verdict را پاک می‌کند)، progress.py. برای منبع تلگرامی: متن پست را در docs/audit/rebuild/src/ ذخیره کن و همان را doc بده (نمونه: dua_tasbih_doshanbe).
• کمکی‌های نشست ۱۰ (نسخهٔ پایدار در /workspace/work/s10_helpers؛ مسیر ریپو داخلشان /workspace/work/mafatih-audit است): cover.py <id> [--ar] → پوشش حریصانهٔ آیتم با همهٔ صفحات ERF/پست‌های تلگرام/Y13 (shingle چهارکلمه‌ای، نرمال‌سازی «و ال»/«وال»)؛ un.py <id> <p1,p2> [minrun] [--ar] → پوشش اجتماع + بازه‌های گمشدهٔ آیتم؛ rv.py <id> <pages> [--ar] → قطعه‌های صفحه که در آیتم نیست (Y/V=واریانت/N)؛ elsewhere.py <id> → درصد تکرار هر بخش در آیتم‌های دیگر؛ spec2txt.py → متن cutها، autofix.py → جابه‌جایی «يا» و گزارش مرز، edit.py merge:i/split:i، respec.py → ساخت دوبارهٔ نشانه‌ها و کنترل پیوستگی؛ setm.py <id> <status|-> <url|-> "<note>" و setm.py --owner ids.

قدم‌های بعدی به ترتیب:
1. ۲۲ ردیف ok که نشانهٔ صفحهٔ چاپ قدیم «ص: ۱۴xx–۱۸xx» دارند (همان الگوی آیتم‌های ترکیبیِ پیوسته که در نشست ۱۰ پیدا شد): dua_goshayesh_zanashuyi، dua_hirz_amir، khawas_kursi، dua_ru_yat_al_mahdi، dua_qadha_hajat_40، dua_istikhara_sahifa33، dua_hijab_ali، dua_dafe_tab، dua_rizq، dua_ch_035، dua_ch_033، dua_sahifeh_7، dua_zikr_safar، dua_awza_jome، dua_awza_shanbe، namaz_shab، tg_MahdiMedia5_24064، ziyarat_amir، ziyarat_anbia (و dua_ism_azam_amir، dua_ch_025، ziyarat_shuhada_karbala که در فهرست تصمیم‌اند — دست نزن). برای هر کدام: بخش خودِ عنوان را با cover.py/rv.py پیدا کن؛ اگر ادامهٔ پیوستهٔ نامرتبط دارد → review با پیشنهاد برش؛ اگر ترجمهٔ فارسی بخشی از منبع را ندارد → عین منبع بازسازی.
2. review باقی‌ماندهٔ خارج از فهرست تصمیم (۲۲): dua_azkar_baad_fajr، dua_ch_045، dua_meraj_khawas، dua_qunut، dua_sahifa_39، dua_ch_030، dua_meraj، dua_shenakht_raah، dua_ayat_kursi، tg_MAFATIH10313_713، mulhaq_adhkar_sobh_sham، amal_ch_311، mulhaq_ar_taqib_zuhr، amal_ch_340، amal_262، amal_ch_329، amal_ch_325، amal_ch_291، amal_012، ziyarat_masjid_kufa، ziyarat_hussein_mutlaqa، ziyarat_hussein_doshanbe.
3. no_source باقی‌ماندهٔ خارج از فهرست تصمیم (۲۵): dua_azkar_rajab_sahifa، azkar_subh، dua_fakk_al_sihr، dua_marifat_al_haqq، dua_reza_li_mahdi، dua_zahra_panjshanbe، dua_zahra_arbia، ch_دعای_شب_پنجشنبه، ch_دعای_شب_دوشنبه، dua_laylat_al_qadr، ch_دعای_شب_متن_کانال_بدون_عنوان_مشخص، dua_meraj_shan، dua_falq_kursi_hasad، mulhaq_ar_adhkar_nawm، amal_qabl_al_nawm_sahifa، amal_231، mulhaq_ar_taqib_maghrib، mulhaq_ar_dua_baad_layl، amal_243، dua_hayat_qalb، mulhaq_b599، mulhaq_ch_khawas_meraj2، amal_qiraat_sur_khas، mulhaq_ar_kayfiyat_layl، ziyarat_masjid_saasa — با cover.py (کش تلگرام MahdiMedia5 فقط ~۷۳۰۰ پست اطراف لینک‌هاست؛ برای پست‌های دیگر https://t.me/s/MahdiMedia5?before=N).

موارد منتظر تصمیم من (دست نزن مگر بگویم):
• dua_alam/dua_shifa_marad/mulhaq_c578/mulhaq_taawidh_head/dua_sahm/mulhaq_c638، dua_afzal_zikr، mulhaq_b555، dua_ch_036، amal_010 (منبع: ERF 799)، amal_salat_kusuf، adab_wudu (منبع: ERF 343)
• amal_rajab_mushtarak/amal_shaban_mushtarak/amal_shaban_nisf/amal_eid_fitr/amal_between_tulu/adab_bayn_tuluayn
• mulhaq_awdha_yekshanbe، namaz_kazem، ziyarat_sajjad_baqir_sadiq(_seshanbe)، dua_hajat_sadiq، dua_hizb_bahr، dua_ism_azam_amir، dua_ch_025، ziyarat_rawda، ziyarat_askari، ziyarat_askari_panjshanbe، ziyarat_shuhada_karbala، ziyarat_askariyain، ziyarat_wada_aemma
• dua_yawm_thalith_shaban، amal_namaz_kazim، amal_ch_292، dua_zikr_wahid_qahhar، amal_ruz_jome/amal_shab_jome/dua_jome_mafatih/dua_jome/dua_jome_ghadah_rida، ziyarat_sayyid_muhammad، dua_tasbih_jome/dua_tasbih_panjshanbe، mulhaq_b577، ziyarat_wareth/ziyarat_warith_full
• amal_162، adab_libas، mulhaq_d666، mulhaq_b495، amal_122=amal_124، amal_027=amal_um_dawud، sah_ziyarat_sajjad، sah_ziyarat_kazim، sah_shahadat_zahra، بخش‌های نثری/پرسش‌وپاسخ صحیفه (ص ۶۲–۸۷، ۹۱–۹۴، ۱۱۳–۱۴۵، ۱۶۹–۱۷۷، ۲۲۵–۲۳۲، ۲۵۴–۲۶۲، ۲۹۸–۳۶۹، ۴۱۵–۴۴۳)، آیهٔ اعراف پایان ص ۱۱۲
• amal_070، mulhaq_c674، mulhaq_b553، dua_salat_nashiya، amal_azkar_sahifa_daily، dua_tasbih_zahra/tasbihat_zahra، amal_ch_337/mulhaq_b535، dua_la_hawla/mulhaq_b537 (نشست ۱۰: dua_la_hawla ترجمهٔ فارسی عبارات عربی ERF 361 بخش ۷ را ندارد — اگر اجازه دهی عین منبع بازسازی شود)
• ziyarat_adab_safar (کپی ناقص adab_safar_amal از ERF 187: بازسازی یا حذف/ادغام)، mulhaq_safe_thief (آیهٔ کامل بماند یا عین ERF 542)، mulhaq_saat_day (حذف یا کپی ERF 401)
• جدید نشست ۱۰ — آیتم‌های ترکیبی با عنوان نامرتبط (بخش‌ها تکهٔ پیوستهٔ ویرایش قدیمی مفاتیح، ۹۶–۹۹٪ تکراریِ آیتم‌های دیگر): dua_parishani و dua_zakhireh (متن واقعی عنوان = پست MAFATIH10313/110 و /66 که فقط در فیلد سطح‌آیتم «arabic» است و نمایش داده نمی‌شود — جایگزینی بخش‌ها با پست عین متن؟)، dua_baraat_al_dhimma (برش به ERF 361 بخش ۹ «دعای ادای قرض»؟)، mulhaq_ar_taqib_asr و mulhaq_ar_taqib_sobh (حذف ضمیمهٔ «تکمیل از مفاتیح» و نگه‌داشتن پست کانال؟)، amal_233 (برش به دعای رزق ERF 7؟)، ziyarat_kazem_reza_jawad_hadi (برش به ERF 37؟)، namaz_askari (برش به ERF 612؟)، amal_236 (اکنون عین ERF 8 + 10 = تکراری taqibat_subh و dua_tulu_ghurub — نگه‌داشتن یا حذف)
• جدید نشست ۱۰ — خلاصه/جای‌نگهدار که متن عینی‌اش در آیتم دیگر هست: amal_029 (← amal_030/amal_031)، mulhaq_dream_prophet (← mulhaq_d642)، mulhaq_namaz_layl و nawafil_mulhaq (← mulhaq_b563)، mulhaq_b497 (← dua_aliya_mazamin): بازسازی تکراری یا حذف
• جدید نشست ۱۰ — متن عربیِ ساختهٔ AI بدون منبع (با وضعیت نادرست «کلمه به کلمه از عرفان»): amal_muharram، adab_taam، amal_awwal_shahr، amal_fatimiyya، namaz_ayat: حذف یا جایگزینی با منبع واقعی

نزدیک ۹۵٪ سهمیه روزانه متوقف شو، push کن و یک پرامپت ادامه مثل همین بده.

==== به‌روزرسانی نشست s12 (سابق؛ s13 پایین مقدم است) ====
آخرین کامیت content-audit: e8046ce. وضعیت تقریبی: ok ۱۷۵۵، fixed ۸۲، review ۷۸، no_source ۴۵ (با progress.py تأیید کن). یادداشت‌ها s5: تا s11:؛ این نشست s12:.
فایل‌های محلی کامیت‌نشده: docs/audit/rebuild/src/erf_253-259.txt (قابل استفاده) و docs/audit/rebuild/ziyarat_hussein_mutlaqa.json (خراب؛ دوباره بساز).
کمکی‌های تازه در /workspace/work/s11h (اگر نیست از s10_helpers استفاده/بازسازی کن): secmap.py و dup.py (نقشهٔ بخش‌ها و درصد تکرار)، snap.py (snapshot پست در docs/audit/rebuild/src)، chunk.py، secfix.py، tgfmt.py، setcol.py، flag.py، erf_titles.tsv.

قدم‌های s12 (جایگزین قدم‌های بالا):
۱. ziyarat_hussein_mutlaqa: بازسازی از ERF 253–259 با snapshot موجود؛ اصلاح مرزها: «« هٰذا» را از انتهای فارسی بخش‌های ۴۲ و ۴۳ به ابتدای عربی بعدی ببر؛ بخش ۴۲ را در فارسی ۴۱ و بخش ۲۶ را در فارسی ۲۵ ادغام کن؛ «أَشْهَدُ أَنَّكُمْ حُجَجُ اللّٰهِ.» را از فارسی بخش ۱۴ جدا کن. سپس ziyarat_hussein_doshanbe را بررسی کن.
۲. قدم ۳ بالا: ۲۵ ردیف no_source خارج از فهرست تصمیم.
۳. اگر وقت ماند: ردیف‌های review دیگری که در فهرست تصمیم نیستند (با grep در manifest).

موارد منتظر تصمیم جدید (دست نزن): ۱۸ ترکیبی گام ۱ نشست ۱۱ (dua_goshayesh_zanashuyi، dua_hijab_ali، dua_dafe_tab، dua_rizq، dua_ch_035، dua_ch_033، dua_sahifeh_7، dua_zikr_safar، dua_awza_jome، dua_awza_shanbe، dua_ru_yat_al_mahdi، khawas_kursi، namaz_shab، dua_hirz_amir، dua_qadha_hajat_40، dua_istikhara_sahifa33، ziyarat_amir، ziyarat_anbia)؛ dua_qunut، amal_262، dua_ch_030، dua_ayat_kursi، amal_ch_311، mulhaq_ar_taqib_zuhr؛ مقدمهٔ بی‌منبع dua_meraj؛ تکراری amal_ch_340=dua_dafe_mas. همچنین تکراری‌های عنوانی اپ (مثل سه عوذهٔ شنبه) فعلاً دست نخورند.

==== به‌روزرسانی نشست s13 (سابق؛ s14 پایین مقدم است) ====
آخرین کامیت content-audit: c69ace2 (به‌علاوهٔ یک کامیت بعدی که فقط این پرامپت را به docs/audit/HANDOFF_PROMPT.md افزود؛ tip واقعی را با git ls-remote بگیر). وضعیت (progress.py): ok ۱۷۵۷، fixed ۸۶، review ۹۰، no_source ۲۷ (از ۱۹۶۰). یادداشت‌ها s5: تا s12:؛ این نشست s13:.
کمکی‌ها: /workspace/work/s12h (همان s11h؛ setm.py با پیشوند s12 — برای s13 کپی کن و s12→s13 جایگزین کن). برای آیتم‌های چندصفحه‌ای: snapshot با [url] بین صفحه‌ها، erfspec روی کل بازه با --intro، spec2txt → edit.py/دستی → جداکردن خط [https://erfan.ir/...] به بخش جدا → respec.py (skipped فقط «پخش صوت» و نشانی باشد) → rebuild.py --dry. نکته: ترتیب حرکات عربی (شده/فتحه) در متن عرفان متفاوت است؛ برای split عبارت کوتاه بده.

انجام‌شده در s12:
• batch1: ziyarat_hussein_mutlaqa عین ERF 253–259 بازسازی شد (۴۹ بخش، fixed، ترجمه present)؛ ziyarat_hussein_doshanbe ← review (پیشنهاد برش به بخش ۰–۲ = ERF 35).
• batch2: ۱۰ no_source ← review (همه ترکیبی/عنوان نامرتبط؛ منبع واقعی عنوان در notes): dua_azkar_rajab_sahifa، azkar_subh، dua_fakk_al_sihr، dua_marifat_al_haqq، dua_laylat_al_qadr، dua_falq_kursi_hasad، amal_qabl_al_nawm_sahifa، dua_reza_li_mahdi، dua_zahra_panjshanbe، dua_zahra_arbia.
• batch3: ok — ch_دعای_شب_پنجشنبه (MahdiMedia5/1192–1193)، ch_دعای_شب_دوشنبه (1105–1106)، ch_دعای_شب_متن_کانال_بدون_عنوان_مشخص (1134–1135)؛ fixed عین MAFATIH10313/129 — dua_meraj_shan، mulhaq_ch_khawas_meraj2، و (اتفاقی) mulhaq_khawas_meraj. نکته: کش تلگرام برای پست‌های reply گاهی پیش‌نمایش پست مرجع را ذخیره کرده (مثل 129)؛ متن را از https://t.me/s/CH?before=N+1 بگیر و در docs/audit/rebuild/src ذخیره کن.
• batch4: review (پست کانال کامل + ضمیمهٔ «تکمیل از مفاتیح» تکراری) — mulhaq_ar_taqib_maghrib (MahdiMedia5/76)، mulhaq_ar_dua_baad_layl (271)، mulhaq_ar_kayfiyat_layl (17451 + 10).

قدم‌های s13:
۱. no_source باقی‌ماندهٔ خارج از فهرست تصمیم (۷): mulhaq_ar_adhkar_nawm (۸۳٪ تکراری dua_parishani/dua_zakhireh/khawas_surahs)، amal_231، amal_243 (۳۴٪ تکراری amal_ruz_jome…)، dua_hayat_qalb، mulhaq_b599، amal_qiraat_sur_khas، ziyarat_masjid_saasa (۷۵٪ تکراری ziyarat_adab_hussein) — با cover.py/secmap.py/dup.py.
۲. اگر وقت ماند: ردیف‌های review دیگری که در فهرست تصمیم نیستند (با grep در manifest؛ همهٔ review های s12 در فهرست تصمیم پایین‌اند).

موارد منتظر تصمیم جدید از s12 (دست نزن):
• ziyarat_hussein_doshanbe: برش به بخش ۰–۲ (ERF 35؛ خودش هم تکراری ziyarat_hasan_hussein_doshanbe) یا نگه‌داشتن.
• dua_azkar_rajab_sahifa: ادامهٔ فصل رجب مفاتیح (ERF 82–97، ۶۹٪ تکراری amal_002/amal_um_dawud) — حذف، تغییر عنوان، یا معرفی منبع واقعی (شاید amal_rajab_yamani).
• azkar_subh: خلاصهٔ ERF 361 (تعقیبات مختص صبح ۱–۴) که عین متن در mulhaq_b533 هست — بازسازی تکراری یا حذف.
• dua_fakk_al_sihr: «سَحَر» رمضان (ERF 117/838/114) با «سِحر» اشتباه شده؛ متن واقعی = tg_MAFATIH10313_112 — حذف/جایگزینی/تغییر عنوان.
• dua_marifat_al_haqq، dua_laylat_al_qadr، amal_qabl_al_nawm_sahifa: مقدمهٔ چاپ قدیم انصاریان + سوره یس/الرحمن، بی‌ربط به عنوان، بی‌منبع در کش‌ها — حذف یا تغییر عنوان.
• dua_falq_kursi_hasad: سوره یس؛ متن واقعی MahdiMedia5/2370 = آیتم mulhaq_ar_kursi_hasad — حذف یا جایگزینی.
• dua_reza_li_mahdi: ادامهٔ ERF 25/27/20/1006 (۹۹.۹٪ تکراری)؛ متن واقعی ERF 315 «دعا برای امام زمان» که در اپ نیست — جایگزینی عین ERF 315 (پیشنهادی).
• dua_zahra_panjshanbe / dua_zahra_arbia: هر دو ERF 349 (تکراری)؛ متن واقعی MahdiMedia5/729 (+ترجمه MAFATIH10313/1575) و 957 که آیتم‌های tg جدا دارند — حذف یا جایگزینی.
• ch_دعای_شب_متن_کانال_بدون_عنوان_مشخص: فقط عنوان — به «دعای شب سه‌شنبه (مصباح کفعمی)» تغییر کند؟ (منبع: «دعاء ليلة الثلاثاء»؛ دعای دیگر شب سه‌شنبه = tg_MahdiMedia5_369).
• mulhaq_ar_taqib_maghrib، mulhaq_ar_dua_baad_layl، mulhaq_ar_kayfiyat_layl: حذف ضمیمهٔ «تکمیل از مفاتیح» (ERF 349 / ERF 386–389) و نگه‌داشتن پست کانال (همان گروه mulhaq_ar_taqib_asr/sobh/zuhr).

==== به‌روزرسانی برای نشست s14 (این بخش بر همهٔ بالا مقدم است) ====
آخرین کامیت content-audit: 688102b (به‌علاوهٔ یک کامیت بعدی که فقط این پرامپت را به docs/audit/HANDOFF_PROMPT.md افزود؛ tip واقعی را با git ls-remote بگیر). وضعیت (progress.py / manifest): ok ۱۷۵۷، fixed ۸۷، review ۹۶، no_source ۲۰ (از ۱۹۶۰). یادداشت‌ها s5: تا s13:؛ این نشست s14:.
کمکی‌ها: /workspace/work/s13h (همان s12h؛ setm.py با پیشوند s13 — برای s14 کپی کن و s13→s14 جایگزین کن؛ setcol.py <id> <col> <val> برای source_code/source_url). push: bash s14h/push.sh (api_push + fetch + reset --soft + ls-remote).

انجام‌شده در s13 (batch1، کامیت 688102b):
• dua_hayat_qalb ← fixed: عین ERF 531 «دعا برای زنده شدن دل» (از «مجتنی») بازسازی شد (۳ بخش؛ spec: docs/audit/rebuild/dua_hayat_qalb.json؛ source ERF https://erfan.ir/mafatih531/).
• شش ردیف ← review (دلیل و پیشنهاد در notes): mulhaq_ar_adhkar_nawm، ziyarat_masjid_saasa، amal_243 (فقط آثار اسکرپ «ontent_paragraph>» و «<DIV» حذف شد)، amal_231، mulhaq_b599، amal_qiraat_sur_khas.
• اکنون هر ۲۰ no_source و هر ۹۶ review در فهرست تصمیم‌اند (grep در s13 هیچ review خارج از فهرست پیدا نکرد).

قدم‌های s14:
۱. review های خارج از فهرست تصمیم: دوباره با grep در manifest (status=review) در برابر فهرست‌های تصمیم زیر بسنج؛ در پایان s13 تعداد = ۰ (ziyarat_sajjad_baqir_sadiq_seshanbe در فهرست است). اگر موردی پیدا شد طبق قوانین ثابت بررسی کن.
۲. اگر چیزی نماند: فقط تصمیم‌هایی را که من اعلام می‌کنم اجرا کن (هر تصمیم یک دسته: owner، ویرایش JSON، کپی lib/data، manifest+PROGRESS با progress.py، کامیت، push، ls-remote). هرگز تکراری‌ها را حذف یا ادغام نکن مگر صریحاً بگویم.

موارد منتظر تصمیم جدید از s13 (دست نزن):
• mulhaq_ar_adhkar_nawm: پست MahdiMedia5/40648 «قراءة الأذكار قبل النوم و فوائدها» (بخش ۰–۳ + عربی بخش ۴، کامل) + ضمیمهٔ «تکمیل از مفاتیح» ERF 570–581 (بخش ۴ فارسی و ۵–۳۲؛ ۸۳٪ تکراری) — حذف ضمیمه و نگه‌داشتن پست (همان گروه mulhaq_ar_taqib_asr/sobh/zuhr/maghrib) یا نگه‌داشتن.
• ziyarat_masjid_saasa: بخش ۰–۱ = ERF 245 (چاپ قدیم)، بخش ۲–۹ = ادامهٔ زیارت امام حسین (ERF 936/246/247؛ ۷۵٪ تکراری ziyarat_adab_hussein) — برش به ۰–۱ و بازسازی عین ERF 245 (پیشنهادی) یا نگه‌داشتن.
• amal_243 «دعای روز جمعه»: محتوا صفحات قرآن عرفان (جمعه ۹–۱۱ + فضیلت و متن ملک/نبأ/اعلی، با پیوند خراب در بخش ۱) — حذف یا جایگزینی با دعای روز جمعهٔ واقعی.
• amal_231 «تعقیب نماز عصر»: خلاصهٔ AI؛ متن واقعی ERF 4 = taqibat_asr و amal_256 — بازسازی تکراری عین ERF 4 یا حذف.
• mulhaq_b599 «دو نماز دیگر»: جای‌نگهدار AI («بعداً افزوده می‌شود»)؛ ERF 419 لینک‌شده ربطی ندارد و دو نماز در کش‌ها قابل تشخیص نیست — حذف یا معرفی دو نماز برای بازسازی عینی.
• amal_qiraat_sur_khas: بخش ۰ = توصیهٔ صحیفه ص ۱۲۵ PDF («رابعاً: قراءة سورة يس والواقعة بعد صلاة العشاء…»؛ نه ص ۱۳۰–۱۳۱)، بخش ۱–۴ فقط آیات آغازین یس/واقعه با ترجمهٔ آزاد، بخش ۵–۸ فهرست عربیِ ساختهٔ AI + آیت‌الکرسی — نگه‌داشتن بخش ۰ (عربی از تصویر صفحه) + متن کامل دو سوره، یا برش به بخش ۰ / حذف.

==== به‌روزرسانی برای نشست s15 (این بخش بر همهٔ بالا مقدم است) ====
آخرین کامیت content-audit پیش از این بخش: 1bacb53 (به‌علاوهٔ کامیتی که فقط همین پرامپت و docs/audit/s15_remaining_decisions.tsv را افزود؛ tip واقعی را با git ls-remote بگیر). هرگز به main پوش نکن.
وضعیت (progress.py / manifest، از ۱۹۶۰ ردیف): ok ۱۷۶۲، fixed ۱۰۶، review ۵۴، no_source ۹، deleted ۲۹. یادداشت‌ها s5: تا s14:؛ این نشست s15:.
وضعیت جدید «deleted»: آیتم از JSON حذف شده و JSON کاملش (file، index، item) در docs/audit/deleted/<id>.json برای برگرداندن ذخیره است. progress.py حالا ردیف deleted را هم می‌شمارد.
کمکی‌ها: /workspace/work/s14h (کپی s13h؛ setm.py با پیشوند s14 — برای s15 کپی کن و s14→s15 جایگزین کن). push: bash s14h/push.sh (با credentials github-pat). تازه‌ها: s14h/delC.py <ids,…> [--dry] (حذف با پشتیبان + بررسی ارجاع در JSONها و کد dart/kt)، s14h/trimB.py (نمونهٔ برش)، s14h/tgA.py (نمونهٔ ساخت بخش‌ها از پست تلگرام: بدنهٔ پست بعد از سطر «سیداحمدالحسن…» تا «🙌🏻»، هشتگ/امضا حذف). هشدار: در زنجیرهٔ shell از && استفاده کن نه ؛ — در s14 یک assert شکست خورد و manifest بدون تغییر داده کامیت شد (اصلاح و amend شد). erfspec وقتی end-phrase تکراری است (مثل «…الزَّوالِ» سه‌باره) پوشش 0.998 می‌دهد و rebuild بی‌صدا متن را می‌اندازد — همیشه spec2txt.py + respec.py را اجرا کن (skipped باید خالی باشد).

انجام‌شده در s14 (همه با دستور صریح مالک):
• batch C (کامیت a6f57b4): ۲۹ آیتم حذف شد: dua_fakk_al_sihr، dua_falq_kursi_hasad، dua_zahra_panjshanbe، dua_zahra_arbia، ziyarat_amir، amal_ch_311، amal_ch_340، amal_236، azkar_subh، amal_029، amal_231، mulhaq_dream_prophet، mulhaq_namaz_layl، nawafil_mulhaq، mulhaq_b497، mulhaq_b495، mulhaq_d666، mulhaq_saat_day، dua_salat_nashiya، amal_azkar_sahifa_daily، ziyarat_adab_safar، amal_muharram، adab_taam، amal_awwal_shahr، amal_fatimiyya، namaz_ayat، adab_libas، mulhaq_b599، dua_ayat_kursi. تنها ارجاع بیرونی: 'amal_muharram' در lib/services/library_service.dart (monthAmal، فهرست ۱۲ماهه) به '' تبدیل شد تا ترتیب ماه‌ها نشکند (کارت ماه محرم در خانه پنهان می‌شود؛ جایگزین احتمالی amal_187 «محرم؛ ماه حزن اهل بیت» — تصمیم مالک).
• batch B (کامیت 1a28423): برش عین متن — namaz_askari (۰–۲)، ziyarat_kazem_reza_jawad_hadi (۰–۲؛ عربی کوتاه بخش ۲ به بخش ۱ چسبید)، ziyarat_hussein_doshanbe (۰–۲)، dua_rizq (۰–۱)، ziyarat_sayyid_muhammad (۰–۲)، ziyarat_anbia (دنبالهٔ ERF 994 حذف؛ فارسی حدیث عیسی عین ERF 331). بازسازی عین منبع: dua_baraat_al_dhimma ← ERF 361 بخش ۹، dua_la_hawla ← ERF 361 بخش ۷، amal_233 ← ERF 7 (عنوان بخش ۰ ماند)، ziyarat_masjid_saasa ← ERF 245. ضمیمهٔ «تکمیل از مفاتیح» حذف و فقط پست کانال ماند (→ ok): mulhaq_ar_taqib_asr/sobh/zuhr/maghrib، mulhaq_ar_dua_baad_layl، mulhaq_ar_kayfiyat_layl، mulhaq_ar_adhkar_nawm (فارسی بخش ۴ = ترجمهٔ AI). مقدمهٔ بی‌منبع dua_meraj حذف شد. باقی‌مانده: mulhaq_ar_taqib_zuhr بخش ۱–۲ عربیِ بی‌ترجمه دارد (ترجمهٔ AI لازم).
• batch A بخش ۱ (کامیت 5739a9f): عین عرفان — dua_reza_li_mahdi ← ERF 315، khawas_kursi ← ERF 596، dua_qunut ← ERF 347، amal_262 ← ERF 484، namaz_shab ← ERF 386–387 (snapshot docs/audit/rebuild/src/erf_386-387.txt).
• batch A بخش ۲–۳ (کامیت‌های de064dc، 1bacb53): عین پست — dua_parishani ← MAFATIH10313/110، dua_goshayesh_zanashuyi ← 121 (ترجمهٔ آیهٔ سخره = AI)، dua_dafe_tab ← 123، dua_hijab_ali ← 106، dua_sahifeh_7 ← 78 (عربی) + ترجمهٔ فارسی سطح‌آیتم موجود.

قدم‌های s15:
۱. باقی batch A (تأییدشده؛ عین منبع، عربی→arabic، فارسی→translation، عربیِ تنها ترجمهٔ AI با translation=AI و پرچم ترجمه_ماشینی): dua_zakhireh ← MAFATIH10313/66 (فقط عربی، ~۳۶۰۰ نویسه → ترجمهٔ AI کامل لازم)، dua_ch_035 ← MAFATIH10313/1521، dua_ch_030 ← 178، dua_ch_033 ← 176، dua_zikr_safar ← 3007، dua_awza_jome ← MahdiMedia5/190 (عربی) + MAFATIH10313/1529 (ترجمه)، dua_awza_shanbe ← MahdiMedia5/244 + MAFATIH10313/1506، dua_ru_yat_al_mahdi ← MahdiMedia5/1452. snapshot پست در docs/audit/rebuild/src/ با s14h/snap.py. هشدار کش: پست reply ممکن است پیش‌نمایش پست مرجع را ذخیره کرده باشد — تطابق متن پست با عنوان را بسنج؛ اگر نه، از https://t.me/s/CH?before=N+1 بگیر.
۲. بعد فقط تصمیم‌های جدید مالک. دست نزن: گروه‌های D و E، تکراری‌های عنوانی (amal_ruz_jome/amal_shab_jome/dua_jome*/dua_tasbih_jome/panjshanbe/ziyarat_wareth/warith_full/ziyarat_sajjad_baqir_sadiq(_seshanbe))، dua_kumayl، ziyarat_ashura.

موارد منتظر تصمیم مالک (فهرست کامل با متن DECISION هر ردیف: docs/audit/s15_remaining_decisions.tsv؛ برچسب D?/E? در آن پیشنهادی است و باید با فهرست مالک تطبیق شود):
• گروه D — آیتم‌های با عنوان نادرست و بی‌منبع (مثل dua_azkar_rajab_sahifa، dua_marifat_al_haqq، dua_laylat_al_qadr، amal_qabl_al_nawm_sahifa، amal_243، amal_qiraat_sur_khas …): پیشنهاد — اگر مالک منبع واقعی بدهد عین آن بازسازی شود، وگرنه حذف (با پشتیبان در docs/audit/deleted).
• گروه E — نیازمند داوری کارشناس (آداب/نمازها/صحیفه/تکراری‌های نیمه‌همپوشان، مثل adab_wudu، amal_010، amal_salat_kusuf، mulhaq_safe_thief، sah_*…): پیشنهاد هر ردیف در DECISION همان ردیف manifest است.
هیچ‌کدام از D/E بدون تصمیم صریح مالک اجرا نشود.
