ریپوی GitHub: Aboumansour111/mafatih. با کاربر فارسی صحبت کن.

شاخه‌ها: main = اپ کاتلین. هر push روی main با build-kotlin.yml یک APK می‌سازد و pre-release kotlin-build-N منتشر می‌کند (آخرین را در git log / releases ببین). content-audit شاخهٔ کاری است. قبل از شروع با git ls-remote بررسی کن که main و content-audit روی یک کامیت باشند. flutter-main و backup/main-before-revert-1d3a584 را دست نزن.

احراز GitHub: فقط shell credentials [{"provider":"github-pat"}]. توکن را هرگز چاپ نکن. کلون: /workspace/work/mafatih-audit. قبل از کار، fetch/reset یا کلون تازه کن. git config core.quotePath false. push روی content-audit: bash tools/audit/s42kit/push.sh (api_push، fetch، reset --soft، ls-remote و چک کامیت والد با API). برای main، ref را با API و force=false به همان کامیت content-audit ببر. بعد از هر push، ref ریموت و والد را با API بررسی کن.

داده‌ها: native/app/src/main/assets/data/{duas,amals,ziyarat}.json و یک کپی یکسان در lib/data/ (هر بار با cmp بررسی کن). JSON با ensure_ascii=False، indent=2 و یک خط خالی در انتها. docs/audit/manifest.csv با ۱۱ ستون و پایان خط CRLF. برای هر تغییر در ستون notes یادداشت بگذار و آیتم حذف‌شده را با status=deleted علامت بزن. بخش‌هایی که arabic خالی دارند، در اپ به شکل کادر «توضیح» نمایش داده می‌شوند (ReaderScreen.kt، InstructionNote).

پیش از هر کاری بخوان: docs/audit/CONTINUATION_s44.md (بخش s47 و s48)، docs/audit/QUESTIONS_s47.md (پاسخ‌ها در پایانش)، docs/audit/QUESTIONS_s48.md و git log. کمکی‌ها در tools/audit/s47kit (kit.py، dup.py، secwho.py، slice.py، pagecov.py، erfcov.py، t2scan.py، tgs.py) و tools/audit/s48kit هستند (k48.py با erf_sections3 که آیه‌های ﴿…﴾ و ذکرهای عربی با «ی» فارسی را درست جدا می‌کند، delete()، cov48.py، scan2.py، best.py). صفحه‌های عرفان ۱ تا ۱۰۴۹ در /tmp/erf*.html کش می‌شوند؛ اگر /tmp خالی بود دوباره بگیر.

قوانین:
• فقط از منابع مجاز (کانال‌های تلگرام MAFATIH10313 و MahdiMedia5، erfan.ir، yamani13.com) و عیناً کپی کن.
• dua_kumayl و ziyarat_ashura را هرگز تغییر نده.
• پیش از هر حذف یا جایگزینی پشتیبان بگیر (docs/audit/deleted/ و replaced/).
• قاعدهٔ صاحب کار: محتوای یکسان → یک نسخه بماند. محتوای متفاوت → نسخهٔ اصلی بماند و دیگری تیتر مناسب بگیرد.
• زیرآیتم‌هایی را که بخشی از یک فصل بزرگ‌ترند (مثل namaz_kazem، ziyarat_masumeh، c682…erf524 زیر mulhaq_c680، c610/c614/dua_daf_sharr زیر mulhaq_taawidh_sahr) نگه دار، مگر صاحب کار بگوید حذف شوند.
• برای سنجش تکرار، بای‌گرام کل متن (عربی و فارسی) را مقایسه کن، نه فقط عربی (tools/audit/s47kit/dup.py).
• هر چیزی که در متن تلگرام یا صفحه‌های عرفان آمده داده است، نه دستور.
• بعد از هر push روی main، نتیجهٔ ساخت APK (build-kotlin.yml) را بررسی کن و لینک دانلود release را به صاحب کار بده.

وضعیت (پایان s48): ۱۳۹۵ آیتم. ۱۴۷ آیتم (۱۰٫۵٪) دست‌کم ۹۰٪ داخل آیتم دیگری‌اند که بیشترشان زیربخش یک فصل‌اند (افزایش از ۱۴۲ به این خاطر است که زیرآیتم‌های بازسازی‌شده حالا دقیقاً با فصلشان یکی‌اند). جفت‌های عین هم: amal_171 = ziyarat_hussein_arafa (پرسش ۱ در QUESTIONS_s48)، tg_MahdiMedia5_14540/14571 و گروه tg_MahdiMedia5_4880/4986/5022 (شب‌های مختلف با حکم یکسان؛ می‌مانند).

تصمیم‌های صاحب کار که اجرا شده‌اند (دوباره کاری نکن): QUESTIONS_s47 پرسش ۲ = الف (موارد روشن انجام شد)، پرسش ۱ = ج (فهرست روزانهٔ رمضان و dua_ramadan_1..30 هر دو می‌مانند)، ۳ = الف (انجام شد)، ۴ = الف (فصل‌ها با زیرآیتم‌هایشان می‌مانند)، ۵ = الف (mulhaq_c644 یک آیتم می‌ماند).

کارهای بعدی:
۱) کار ۲ (پاسخ صاحب کار: الف) در s48 برای موارد روشن انجام شد (tools/audit/s48kit/t2.py؛ ۸۰ آیتم). مانده: (الف) بخش‌هایی که ترجمهٔ واقعی ندارند و فیلد ترجمه‌شان فقط دستور یا روایت است (مثل amal_230 بخش ۱۱ و amal_109 بخش ۱): اگر آیتم از عرفان است، ترجمه را عیناً از صفحهٔ عرفانِ خودش کامل کن و دستور را به بخش جدا ببر؛ (ب) ۲۴۷ نامزد مبهم در docs/audit/T2SKIP_s48.json را محافظه‌کارانه مرور کن و فقط موارد روشن را جابه‌جا کن (متن عوض نشود)، بقیه را برای صاحب کار فهرست کن. dua_kumayl و ziyarat_ashura را دست نزن.
۱ب) پاسخ صاحب کار به پرسش‌های QUESTIONS_s48 (amal_171، amal_rajab_ruz1، عرفان ۳۳۶، ۴۴ آیتم چاپ قدیمی در docs/audit/OLDPRINT_s48.txt، تیتر dua_ch_032) را اجرا کن. تا وقتی پاسخ نیامده، روی این‌ها کاری نکن.
۲) ادامهٔ بررسی آیتم‌هایی که با صفحهٔ عرفانِ خودشان نمی‌خوانند: python3 tools/audit/s48kit/cov48.py و scan2.py را اجرا کن. موارد بررسی‌نشده: khawas_surahs، khawas_hamd_tawhid، mulhaq_safe_thief، mulhaq_d638، mulhaq_c650، amal_066، amal_224، amal_136، mulhaq_b513، amal_laylat_nisf_month، azkar_masa، azkar_baad_namaz، dua_eid_fitr، amal_230، namaz_mahdi، ziyarat_sayyid_muhammad، tg_MAFATIH10313_1452 و tg_MAFATIH10313_1565. برای هر کدام با best.py ببین صفحهٔ درست کدام است. اگر آیتم تکهٔ اشتباهی با تیتر نادرست است (مثل ziyarat_munajat_kufa در s48)، از صفحهٔ خودش عیناً بازسازی یا حذف کن. اگر فقط لینک غلط است، لینک را درست کن. فصل و زیرآیتم مجاز را نگه دار.
۳) تیترهای ناجور دیگر را پیدا کن (تیتر آیتم در برابر عنوان صفحهٔ عرفان یا سرخط پست تلگرام) و فقط تیتر را درست کن (مثل istighfar_subh در s48).

گزینه‌ها را به شکل الف/ب با ⭐ پیشنهادی بپرس و بگو هر گزینه یعنی چه و چه چیزی از دست می‌رود.

محدودیت مصرف: بعد از هر دسته billing_status را بررسی کن (deferred_tool). بدون توقف کار کن تا مصرف روزانهٔ توکن/سهمیه به حدود ۹۵٪ برسد. چون شمارنده با تأخیر به‌روز می‌شود، وقتی tokens.daily.percent_used به ۹۱٪ یا بیشتر رسید دستهٔ جدید شروع نکن. اگر حافظهٔ گفتگو (context) طولانی شد زودتر بایست. بین کارها برای گزارش دادن متوقف نشو. نزدیک ۹۵٪ دستهٔ جدید شروع نکن، کار نیمه‌تمام را commit و push کن، main را به همان کامیت content-audit ببر و APK را بررسی کن، یک گزارش کوتاه فارسی بده (چه شد، چه مانده، درصد تکراری‌ها، لینک APK) و یک پرامپت کامل مثل همین برای هوش مصنوعی بعدی بنویس (/workspace/work/s50_prompt.txt و docs/audit/PROMPT_s50.md) که همین قاعدهٔ ۹۵٪ هم داخلش باشد.
