# بازبینی محتوای مفاتیح یمانی — برنامه و پیشرفت

> این فایل مرجع اصلی کار است. هر کس (آدم یا هوش مصنوعی) که کار را ادامه می‌دهد، اول این فایل را بخواند و در پایان کارش بخش «گزارش پیشرفت» و `manifest.csv` را به‌روز کند.

## هدف
برای هر محتوای اپ:
1. منبعش مشخص شود.
2. متن اپ با منبع مقایسه شود تا ناقص یا ناقص‌کپی نباشد.
3. موارد ناقص از منبع خودشان تکمیل شوند.
4. **هر محتوایی که در صحیفه مهدویه هست و در اپ نیست، با متن کاملش به اپ اضافه شود.**

## منابع (به ترتیب اولویت در صورت تعارض)
| کد | منبع | آدرس / فایل | توضیح |
|---|---|---|---|
| `Y13` | سایت یمانی | https://yamani13.com/doa/ | بعضی مطالب اختصاصی، بعضی مشترک. **دعای کمیل از این منبع ارجح است و جایگزین نسخه عرفان می‌شود.** |
| `ERF` | مفاتیح‌الجنان شیخ عباس قمی (عرفان، ترجمه انصاریان) | https://erfan.ir/mafatih{id}/ (مثلاً https://erfan.ir/mafatih590/) | منبع اصلی بیشتر دعاها، اعمال و زیارات. فیلد `erfan_id` در amals.json به همین آدرس اشاره دارد. |
| `TG1` | کانال تلگرام MahdiMedia5 | https://t.me/MahdiMedia5 (نسخه وب عمومی: https://t.me/s/MahdiMedia5) | |
| `TG2` | کانال تلگرام MAFATIH10313 | https://t.me/MAFATIH10313 (نسخه وب عمومی: https://t.me/s/MAFATIH10313) | |
| `SAH` | الصحیفة المهدویة (نسخه مارس ۲۰۲۶) | `docs/audit/sources/sahifa-mahdawiya-2026-03.pdf` (۵۴۹ صفحه) | |

## داده‌های اپ
- مرجع ویرایش: `native/app/src/main/assets/data/` (`duas.json` ۶۱۵ مورد، `amals.json` ۱۲۱۱ مورد، `ziyarat.json` ۱۱۷ مورد، `quran.json`).
- بعد از هر ویرایش، همان فایل در `lib/data/` (نسخه فلاتر) هم کپی شود تا یکسان بمانند.
- هر مورد: `id, title, category, subcategory, source, status, sections[]` و هر section: `arabic` و `translation`.

## قوانین فرمت (نباید شکسته شود)
- عربی و فارسی در فیلدهای جدا (`arabic` / `translation`) بمانند تا دکمه خاموش‌کردن ترجمه کار کند.
- متن تک‌زبانه **عربی** ← ترجمه فارسی با هوش مصنوعی ساخته شود و در manifest با `translation=AI` علامت بخورد.
- متن تک‌زبانه **فارسی** ← دست نمی‌خورد، عربی لازم نیست.
- `id` موارد عوض نشود (علاقه‌مندی‌ها و ادامه مطالعه به آن وابسته‌اند).
- متن از منبع کلمه‌به‌کلمه منتقل شود؛ خلاصه‌نویسی ممنوع.

## فایل‌ها
- `docs/audit/PROGRESS.md` — همین فایل.
- `docs/audit/manifest.csv` — یک سطر برای هر محتوا با ستون‌های:
  `file,id,title,category,source_code,source_url,match_percent,status,translation,owner,notes`
  - `status`: `pending` (بررسی‌نشده)، `ok` (کامل)، `incomplete` (ناقص)، `fixed` (تکمیل شد)، `no_source` (منبع پیدا نشد)، `review` (نیاز به بررسی دستی)
  - `owner`: نام کسی که آن دسته را برداشته (برای کار موازی).
- `tools/audit/` — اسکریپت‌های دانلود منابع و تطبیق خودکار (با کد، نه هوش مصنوعی، تا توکن مصرف نشود).

## مراحل
1. **زیرساخت:** ساخت manifest از روی JSONها + اسکریپت‌های دانلود منابع (عرفان، دو کانال تلگرام، yamani13، متن PDF).
2. **تطبیق خودکار:** نرمال‌سازی متن (حذف اعراب، یکسان‌سازی ی/ک، فاصله‌ها) و مقایسه با منابع؛ پرکردن `source_code`، `match_percent`، `status`.
3. **دعای کمیل:** جایگزینی با نسخه `Y13`.
4. **اصلاح دسته‌به‌دسته:** تکمیل موارد `incomplete` از منبع خودشان. ترتیب پیشنهادی: duas ← ziyarat ← amals.
5. **افزودن محتوای صحیفه مهدویه:** هر دعا/زیارت/عملی که در صحیفه مهدویه (`SAH`) هست ولی در اپ نیست، **با متن کامل** به اپ اضافه شود (با `source_code=SAH` و شماره صفحه PDF در `notes`). موارد مشترک با اپ هم با صحیفه تطبیق داده شوند.
6. **ترجمه:** موارد تک‌زبانه عربی.
7. **بیلد و تست:** push به شاخه، بیلد CI، بررسی روی گوشی.

## کار موازی
- قبل از شروع یک دسته، در manifest ستون `owner` آن دسته را پر کن و commit کن.
- هر دسته جدا commit شود (پیام: `audit: <file> <category> — <تعداد> fixed`).
- شاخه کار: `content-audit`.

## گزارش پیشرفت
| تاریخ | چه کسی | چه کاری | وضعیت |
|---|---|---|---|
| ۱۴۰۵/۰۹/۱۴ | Hark | ساخت این برنامه، شاخه `content-audit`، افزودن PDF صحیفه، افزودن قانون تکمیل از صحیفه | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | مرحله ۱ و ۲: اسکریپت‌های `tools/audit/` (build_manifest، fetch_sources، match)، ساخت و تطبیق خودکار `manifest.csv` برای ۱۹۴۳ مورد؛ دعای کمیل بررسی شد (از قبل نسخه Y13 بود، ۹۶٪ تطبیق) ← `fixed` | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | مرحله ۴ (دور اول، خودکار): اسکریپت `tools/audit/splice.py` (تکه‌های گم‌شده منبع را بین سطرهای منطبق درج می‌کند؛ متن موجود اپ دست نمی‌خورد). duas incomplete (۷۵): ۱ fixed (`zekr_dafe_vasvas`)، ۲۴ ok (فقط سرتیتر/تفاوت ترجمه یا فاصله «و»)، ۵۰ review. duas review (۱۰۴): ۱۵ ok، ۸۹ review. ziyarat incomplete (۱۰): ۲ ok، ۸ review. ziyarat review (۱۸): ۵ ok، ۱۳ review. دلیل هر review در notes با پیشوند `splice:` | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark (دور ۲) | مرحله ۴، amals incomplete (۳۵۲) با splice: ۸۱ ok (چیزی گم نشده)، ۲۷۱ review، ۰ fixed. ۶ مورد که splice «fixed» می‌داد دستی بررسی و رد شد (درج تکراری یا جای غلط؛ مثلاً دعاهای وضو در آداب بیت‌الخلاء). در splice.py: حذف «پخش صوت»/«◁» از ابتدای سطر منبع، رد درج سطرهای «…» (نام سوره داخل توضیح) و سطرهای عربیِ دارای کلمه فارسی، گزینه `--manifest-only`، و رفع باگی که در حالت review هم JSON را تغییر می‌داد. JSON دست نخورد. | انجام شد |
| ۱۴۰۵/۰۹/۱۳ | Hark | مرحله ۴، اسکریپت جدید `tools/audit/linecheck.py` (تطبیق سطربه‌سطر review با سند منبع؛ سطر عربیِ گم‌شده داخل بازه = شکاف واقعی، سطر فارسی = نسخه دیگر ترجمه). ۸۴ ردیف review ← ok (duas ۱۸ از جمله `dua_nudba` و `dua_nadba_ziy` که دعای نور را هم داشتند و چیزی کم نداشتند، ziyarat ۵، amals ۶۲). خلاصه هر ردیف در notes با پیشوند `linecheck:`. ابزار `progress.py` برای به‌روزرسانی این فایل. | انجام شد |
| ۱۴۰۵/۰۹/۱۳ | Hark | دور ۲ ادامه: linecheck با تقسیم جمله‌ای برای ERF و تطبیق شینگلی سطرهای بلند (۸۰٪) ← ۷۰ review دیگر ok. دستی: `amal_namaz_mahdi` (پاراگراف طرز خواندن نماز از ERF mafatih26 اضافه شد ← fixed)، `namaz_mahdi` ← ok، `tg_MAFATIH10313_118` ← ok، `ziyarat_qobur_momenin` ← review با فهرست دقیق کمبودها در notes. ابزار `fill.py` (درج سطرهای عربیِ گم‌شده داخل بازه، با کنترل‌های ایمنی) ساخته شد؛ روی duas هیچ مورد امنی پیدا نکرد. OCR عربی صحیفه شروع شد (`tools/audit/ocr_sahifa.sh` ← `docs/audit/sahifa_ocr/`). | انجام شد |
| ۱۴۰۵/۰۹/۱۳ | Hark | linecheck: تطبیق بدون فاصله (بنورالله/بنور الله) ← ۲۵ review دیگر ok. fill.py روی amals/ziyarat: ۱۰ کاندید بررسی و همه رد شد (نسخه دیگر یا سطر تکراری) — تکمیل خودکار به سقف رسیده و بقیه review نیاز به قضاوت انسانی دارند. `tg_MAFATIH10313_1471` بررسی شد (ok). `tools/audit/api_push.py` برای push از راه API. | انجام شد |
| ۱۴۰۵/۰۹/۱۳ | Hark | مرحله ۵ آماده‌سازی: OCR عربی هر ۵۵۰ صفحه صحیفه (`tools/audit/ocr_sahifa.sh`، tesseract `ara` با psm 4) در `docs/audit/sahifa_ocr/pNNN.txt`. اسکریپت `tools/audit/sahifa_coverage.py` ← `docs/audit/sahifa_coverage.csv`: برای هر صفحه درصد پوشش در اپ (از OCR و از لایه متنی با حروف مرتب‌شده) و نزدیک‌ترین آیتم اپ. | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | linecheck: (۱) حذف پیشوندهای شماره/«میرزا حسین کاظم»/«پخش صوت» و تطبیق دوکلمه‌ای (۷۵٪) برای اختلاف یک‌کلمه‌ای، (۲) بررسی پست تلگرام خودِ آیتم (از id یا telegram_link) وقتی manifest به پست اشتباه لینک داده؛ اگر کامل بود source_url اصلاح و ok. نتیجه: review ← ok حدود ۱۳۰ مورد، no_source ← ok ۷۴ مورد. دستی: ۱۱ دعای روزهای رمضان ok (صفحه Y13 همه ۳۰ روز را دارد)، `dua_zikr_safar` ok، یادداشت دلیل review برای `dua_hasadat`، `dua_tasbih_zahra`، `tasbihat_zahra`، `dua_taqib_sobh_ahmad`. | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | دانلود کل صفحات مفاتیح عرفان (ERF_ALL=1، ۱ تا ۱۱۰۰) و اجرای دوباره match: برای ۱۰۶ ردیف no_source منبع ERF پیدا شد (review)، و linecheck از این‌ها و review های قبلی ۴۹ مورد را ok کرد. دستی ok: namaz_mayyit، mulhaq_namaz_parents، mulhaq_c596 (اختلاف نسخه)، amal_namaz_jafar (فقط ترجمه‌های میان‌خطی)، چهار پست تلگرام که فقط خط «اضغط...» نداشتند. وضعیت: ok 1425، review 367، no_source 148، fixed 3. | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | دستی زیارات: ziyarat_askariyain ok؛ برای ziyarat_amir_mutlaqa، ziyarat_masjid_boratha، tg_MAFATIH10313_714 یادداشت دقیق خطوط ناقص در notes (review). قدم بعدی: (۱) review های دارای GAP عربی ۱ تا ۳ خط در amals با linecheck --show و درج دستی، (۲) ziyarat_qobur_momenin و ziyarat_amir_mutlaqa و tg_MAFATIH10313_714 بازسازی دستی، (۳) ۱۴۸ no_source باقی‌مانده، (۴) صحیفه (گام ۵)، (۵) ترجمه AI (گام ۶). | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | تکمیل دستی (fixed، متن عینِ عرفان): `mulhaq_c628` دعای پنجم رزق (ابوبصیر/«اللهم انی اسالک حسن المعیشة...») + یادداشت نویسنده؛ `ziyarat_amir_mutlaqa` دستور «پس ضریح را ببوس...» + «یا مولای الیک وفودی...» + ترجمه، و حذف تکهٔ یتیم انتهای بخش ۴۹ که دنبالهٔ همین دعا بود؛ `tg_MAFATIH10313_714` فراز عربی «و یوم احد...» در بخش ۲۲. ابزار جدید `tools/audit/addsec.py` (برش عینی بین دو نشانه با تطبیق بدون اعراب؛ spec ها در `docs/audit/addsec/`). | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | تکمیل دستی (fixed): `mulhaq_b557` و `mulhaq_c618` (عوذه عقرب، ERF 480): دنباله آیه «سلام علی نوح...»، روایت نوح و عقرب، حدیث نمک؛ و برای c618 دستور ابتدایی ستاره سُهی. `tg_MAFATIH10313_714` بعد از درج فراز احد به review برگشت چون دنبالهٔ لعن در ERF مشکوک است. addsec.py: گرفتن ﴿ ﴾ و « » در لبه‌ها. | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | تکمیل دستی (fixed، عین عرفان 329): `ziyarat_qobur_momenin` — جملهٔ بریدهٔ بخش ۰ («ممکن است برای خواننده باشد... نقل می‌شود») و کل دنبالهٔ صفحه از «سید ابن طاووس فرموده است... یازده مرتبه» تا «...به آن نیازمندم» (روایت راوندی، دعای «اللهم انی اسالک بحق محمد... ان لا تعذب هذا المیت»، روایات جامع الاخبار) در ۵ بخش جدید. | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | review با ۱ تا ۳ GAP عربی و بدون TAIL (۲۱ ردیف) دستی بررسی شد: ۱۶ ok (GAP فقط سرتیتر، اختلاف املایی/نسخه، یا متعلق به آیتم مجاور)، ۳ fixed (`dua_mujir`، `dua_mubin`، `amal_ch_326`: «يَسَابِقُ» ← «يَا سَابِقُ» طبق ERF 46)، ۲ review با یادداشت (`mulhaq_ar_taqib_zuhr`، `dua_afzal_zikr`). | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | review با ۱ تا ۳ GAP و ۱ تا ۲ TAIL: ۴ fixed با addsec (عین عرفان): `amal_arafah`، `amal_172`، `amal_170` (پایان صفحه ERF 159: دو دعای پایان روز عرفه + یادداشت دعای عشرات)، `amal_025` (روایت شیخ از داود بن سرحان در ERF 92)؛ ۶ ok (مرز با آیتم مجاور یا نسخه موازی عربی)؛ یادداشت review برای mulhaq_b555، amal_010، amal_salat_kusuf. گروه dua_alam/dua_shifa_marad/mulhaq_c578/mulhaq_taawidh_head/dua_sahm/mulhaq_c638 و amal_ch_338 هنوز باز. | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | no_source (۱۴۸): جستجوی شینگلی فقط-عربی در کل کش (عرفان ۱۰۰۴ صفحه، تلگرام MahdiMedia5 ۷۳۱۲ پست و MAFATIH10313 ۳۰۶۳ پست، یمانی ۴۹) ← برای ۴۰ ردیف (عمدتاً پست‌های کانال، دعاهای شب‌ها و صحیفه فاطمیه) عربی ۹۵–۱۰۰٪ در یک پست پیدا شد؛ linecheck بدون GAP عربی و فقط تیتر/فوتر/ارجاع کتاب ← ok (پست خودِ آیتم ترجیح داده شد). یادداشت گروه dua_alam (۶ آیتم با بخش‌های یکسان). | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | review ۴+ GAP: `namaz_amir` fixed (دعای کامل «یا من عفا عن السیئات...» عین ERF 23 جایگزین بخش بریده)، `amal_073` و `amal_079` ok (GAP = متن دعای ابوحمزه که آیتم جدا دارد)، یادداشت `dua_ch_036` (جوشن کبیر بریده با عنوان نامرتبط). | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | `amal_044` (سوم شعبان) fixed: متن با «...» خلاصه شده بود؛ کل آیتم عین ERF 104 بازسازی شد با ابزار جدید `tools/audit/rebuild.py` (spec در `docs/audit/rebuild/`). ۷ review دیگر ok (GAP متعلق به آیتم مجاور)؛ یادداشت ziyarat_adab_sardab. | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | review/no_source پست‌های تلگرام: ۱۴ ok (تنها TAIL خط ارجاع/فوتر)، ۹ ok (پست خودِ آیتم کامل؛ «مفاتيح الجنان»)، و بررسی همه آیتم‌های tg_ در برابر پست خودشان ← ۲۲ ok (۰ GAP، بدون TAIL، پوشش ≥۵۰٪). | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | جمع‌بندی این نشست: ۱۰ fixed جدید (ziyarat_qobur_momenin، amal_arafah/172/170، amal_025، amal_044، namaz_amir، dua_mujir/dua_mubin/amal_ch_326) و حدود ۱۲۰ ok؛ پوشش ok+fixed از ۷۴٪ به ۸۰٪. | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | ziyarat_adab_sardab: بخش بریدهٔ ۱۹ با ادامهٔ زیارت عین ERF 310 تکمیل شد (۴ بخش)، هنوز review برای بخش ورود به سرداب. ابزار `tools/audit/boundary_check.py` (بعد از linecheck --show در /tmp/lcs_*.txt): اگر همه GAP/TAIL عربی در آیتم هم‌منبع (همان source_url) باشند ← کاندید ok؛ ۲۵ ردیف پس از بررسی ok شد (مثلاً amal_133 وداع رمضان: GAP ها اعمال ۳ و ۴ شب آخرند که در amal_132 هست). | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | ابزار `tools/audit/sibling_check.py`: سطرهای عربی منبعِ مشترک که آیتم ندارد (سر، وسط، انتها) اگر همه در آیتم هم‌منبع باشند ← کاندید مرز آیتم. پس از قضاوت بر اساس عنوان، ۳۹ review ← ok. موارد مشکوک به «کپی ناقصِ آیتم کلی» (amal_rajab_mushtarak، amal_shaban_mushtarak، amal_shaban_nisf، amal_eid_fitr) با یادداشت در review ماندند. | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | `mulhaq_c622` fixed (دعاهای ۶ و ۷ خواب/بیداری + پایان دعای ۵، عین ERF 482؛ در هیچ آیتمی نبودند). ۶ review ok (تنها سطر بی‌جفت، تیتر پست یا نام سوره بود). sibling_check.py گزینه --near اضافه شد (ردیف‌هایی با ۱–۲ سطر بی‌جفت). | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | fixed (پایان‌های بریده، عین عرفان با addsec): `mulhaq_b503` (ERF 340: باقیات صالحات، «لا اله الا الله وحده...»، دعای اذان صبح)، `mulhaq_b601` و `mulhaq_namaz_hajat` (ERF 436: دعای سجده «اللهم ان یونس بن متی...»)، `dua_tamjid` (ERF 405: ادامه تمجید از «خالق الجنة والنار» تا «والکبریاء رداؤک»). | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | جمع‌بندی نشست دوم: fixed جدید ziyarat_adab_sardab (جزئی)، mulhaq_c622، mulhaq_b503، mulhaq_b601، mulhaq_namaz_hajat، dua_tamjid؛ حدود ۷۰ review ← ok با boundary_check/sibling_check و بررسی دستی. | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | ziyarat_adab_sardab fixed (گام ۲): بخش ورود به سرداب عین ERF 310 با addsec (۸ بخش: «آنگاه نزد سرداب غیبت...»، «الله اکبر... هدانا لهذا»، «السلام علی ولی الله...»، «اللهم صل علیه وعلی خدامه...»، «اللهم طال الانتظار...»، «...اصحاب الحق»، «آنگاه وارد صفه شو» + «اللهم عبدک الزائر...»). پایان آیتم = پایان همین زیارت؛ زیارات بعدی صفحه («السلام علی الحق الجدید...») جدا هستند و اضافه نشدند. | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | review (گام ۱، دور ۳): کش کامل دوباره ساخته شد (عرفان ۱۰۰۴، تلگرام ۳۰۵۶+۷۳۱۲، یمانی ۴۹). ابزار کمکی تطبیق با «بهترین سند» (به‌جای لینک manifest): بسیاری review ها به صفحه اشتباه لینک بودند (مثلاً دعای یکشنبه ERF 12 نه 11). fixed: amal_238 (دعای یکشنبه، rebuild از ERF 12)، mulhaq_b509 (پایان ERF 678)، ziyarat_hasan_doshanbe/ziyarat_ch_010/ziyarat_hasan_hussein_doshanbe (زیارت جمعه بریده با «<A title» ← عین ERF 39). حدود ۴۵ review ← ok (منبع درست در source_url). یافته: ۲۶ آیتم دارای تکهٔ HTML «<A title=» (نشانهٔ بریدگی متن در منبع اپ) — فهرست در گزارش نهایی. | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | پاک‌سازی تکه‌های HTML «<A title=» در آیتم‌های review/no_source: mulhaq_ar_adhkar_nawm و amal_262 (ترجمهٔ بریده ← ترجمهٔ کامل ERF 581/386)، dua_zahra_arbia/panjshanbe و ziyarat_masjid_saasa (حذف پیشوند/بخش یتیم)، dua_fakk_al_sihr (ادامهٔ دعای رمضان عین ERF 838)، dua_zakhireh (پایان دعای نماز میت زن عین ERF 585). dua_hajat_sadiq و namaz_kazem و ziyarat_sajjad_baqir_sadiq(_seshanbe) و dua_ch_030 و dua_qunut یادداشت شدند. | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | no_source (گام ۳): با تطبیق «بهترین سند» ۳۴ ردیف ok (مناجات‌های خمسه‌عشر ERF 73-76/515-518، namaz_jawad، namaz_rasul، dua_yastashir، khawas_*، ziyarat_kazemain، ziyarat_muslim_aqil و ...)؛ dua_samat fixed (درج «وبارکت لیعقوب اسرائیلک فی امة موسی علیهما السلام» عین ERF 43). گام ۶ (ترجمه/فرمت): ترجمهٔ AI برای amal_rajab_yamani (شش آیه) و ph_اذان_مهدیین (بازچینی عبارات عربی اذان/اقامه که در فیلد ترجمه بود)؛ انتقال متن فارسی/فوتر از فیلد arabic به translation در ۲۰ آیتم؛ dua_asharat بخش ۱۲. | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | مرحله ۱ (review، دور ۴) با best_source + doccov: ۱۵ ok (mulhaq_b579، mulhaq_c568، adab_istiqa، mulhaq_b593، mulhaq_b597، mulhaq_istiqa_jawahir، mulhaq_b595، mulhaq_istiqa_tasbih، mulhaq_d646، mulhaq_b521، tg_MAFATIH10313_132، tg_MAFATIH10313_227، amal_182، mulhaq_b551، mulhaq_b569)؛ mulhaq_aqiqa fixed (جملهٔ پایانی صاحب جواهر عین ERF 556 با addsec). یادداشت ziyarat_wareth/ziyarat_warith_full (ادامهٔ شرح محدث قمی). | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | نشست ۵، review: ابزار جدید tools/audit/erfspec.py (پیش‌نویس spec برای rebuild/addsec با جداکردن خودکار عربی/فارسی سند و کنترل پوشش کامل). fixed: dua_mashlul (متن خلاصه/جابه‌جا و بخش‌های غیرمنبعی ← کل دعا عین ERF 44 با rebuild)، dua_yawm_al_ghadeer و ziyarat_ch_001 (زیارت غدیریه بریده ← ادامه تا «...ولا هم یحزنون» عین ERF 226)، tg_MAFATIH10313_714 (روز ۱، ۲ و ۱۹ سری غدیریه کانال از پست‌های 701، 709، 797 با addsec). | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | review: fixed ziyarat_adab_hussein (آداب ۱۳ تا ۲۰ عین ERF 247 با addsec؛ فقط ۱۳ و ۲۰ در آیتم‌های دیگر بود) و ziyarat_rasul_baeed (ادامهٔ زیارت از دور از «اللهم صل علیه وعلی اهل بیته...» تا وداع، عین ERF 198 با rebuild). یادداشت: dua_yawm_thalith_shaban (عنوان با محتوا نمی‌خواند — تصمیم مالک)، mulhaq_b577. | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | review: fixed taqibat_subh (یادداشت مؤلف و دعای «لا حول... توکلت علی الحی...» پایان ERF 8)، sajda_shukr (پایان فصل سجده شکر ERF 370)، mulhaq_c624 و adab_dukhul_manzil (دعاهای ۴ تا ۸ بیرون رفتن از منزل، ERF 483) — همه با addsec. ok: azkar_masa (مرز با salawat_zarrab)، amal_232، amal_235. یادداشت: amal_namaz_kazim و amal_ch_292 (عنوان با محتوا نمی‌خواند). | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | review: fixed nawafil_yawmiyya (حذف «<P» و افزودن «وعلیک بصلاة اللیل...» عین ERF 386)؛ پاک‌سازی تکهٔ HTML در dua_qunut (بخش یتیم حذف شد)؛ یادداشت dua_zikr_wahid_qahhar (ترکیبی با عنوان نامرتبط). erfspec.py: برچسب «پخش صوت» از بخش‌ها حذف می‌شود. | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | no_source (گام ۲): best_source روی ۷۴ ردیف؛ ziyarat_salawat_hujaj fixed (ادامهٔ صلوات بر حجج از امام حسن و حسین تا ولی امر، عین ERF 322 با rebuild). erfspec.py: حذف «پخش صوت: نام قاری» و جدا کردن سرتیتر پیش از آن. یادداشت: ۵ آیتم جمعه (amal_ruz_jome، amal_shab_jome، dua_jome_mafatih، dua_jome، dua_jome_ghadah_rida) محتوای یکسان و نامرتبط دارند (سوره جمعه/ملک)؛ ziyarat_sayyid_muhammad ترکیبی بریده. | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | گام ۶ (فرمت): فقط ۲ آیتم بخش «عربیِ بی‌ترجمه» داشتند که در واقع فارسی بودند: mulhaq_c582 و amal_138 (سرتیترهای «شب اول:»...) ← انتقال از فیلد arabic به translation بدون تغییر متن. یادداشت no_source: dua_tasbih_jome/dua_tasbih_panjshanbe (تجمیع پست‌های تقویم روزانه). | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | نشست ۶، صحیفه گام ۵: ۷ آیتم جدید در ziyarat.json (translation=AI، عربی از تصویر صفحه): sah_ziyarat_ansar (ص ۲۸۷–۲۸۹؛ تصمیم: یک آیتم مانند صحیفه، بخش دوم همان سلام محرم که در ziyarat_salam_ahmad_alhasan_husayn هست)، sah_ziyarat_shuhada (۲۸۹–۲۹۲)، sah_ziyarat_sajjad (۲۹۲–۲۹۳، review: متن صحیفه با «...» شروع می‌شود و منشور کامل پیدا نشد)، sah_ziyarat_kazim (۲۹۳–۲۹۴، review: اعراب مشکوک شعر ص ۲۹۴)، sah_ziyarat_kazim_ukhra (۲۹۵)، sah_shahadat_rida (۲۹۵–۲۹۶، متن کامل منشور از پانوشت ۲ به‌جای گزیدهٔ «...»)، sah_ziyarat_rida (۲۹۶–۲۹۷). | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | صحیفه گام ۵، مقایسهٔ فهرست مطالب (ص ۵۳۷–۵۴۸) با اپ: ابزار جدید tools/audit/sahifa_toc.py ← docs/audit/sahifa_toc.csv (۲۱۶ مدخل، بازهٔ صفحه، پوشش OCR/لایه متنی، نزدیک‌ترین آیتم، ستون verdict). ۸ آیتم جدید (عربی از تصویر صفحه، translation=AI): ziyarat.json — sah_shahadat_nabi (ص ۲۷۲)، sah_ziyarat_amir_shahada (۲۷۲–۲۷۳)، sah_shahadat_zahra (۲۷۴–۲۷۵، review)، sah_wiladat_hasan (۲۷۶)، sah_salam_hussein_ahmad (۲۷۶–۲۷۷)؛ duas.json — sah_dua_ramadan_ahmad (۲۰۴)، sah_dua_sal_miladi و sah_dua_wahhabiya (۴۰۷). بخش‌های نثر/پرسش‌وپاسخ و علاج‌ها (ص ۶۲–۸۷، ۲۹۸–۳۶۹، ۴۱۵–۴۴۳) در اپ نیستند ← تصمیم مالک. | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | صحیفه: ۳ آیتم جدید دیگر در duas.json (عربی از تصویر، translation=AI): sah_salawat_wiladat_hasan (ص ۲۲۰)، sah_dua_akhir_ramadan (ص ۲۲۱–۲۲۲، دو دعا)، sah_dua_hajar_aswad (ص ۲۵۲–۲۵۳). ستون verdict در sahifa_toc.csv برای بیشتر مدخل‌ها پر شد (۱۶ مدخل بخش اعمال روزانه ص ۹۱–۱۴۵ و افتتاح/سوره قدر هنوز «بررسی نشد»). | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | review: dua_hajar_aswad (جای‌نگهدار «محتوا یافت نشد») fixed با متن «دعاء عند موافاة الحجر الاسود» صحیفه ص ۲۵۲–۲۵۳ (آیتم موقت sah_dua_hajar_aswad حذف شد تا تکراری نباشد)؛ amal_058 fixed (خلاصهٔ نمازهای شب ۱ تا ۸ ← کل ERF 146 عین متن با rebuild)؛ tg_MAFATIH10313_19 و tg_MAFATIH10313_2113 ok (پست خودشان کامل)؛ یادداشت تصمیم مالک برای adab_libas (خلاصهٔ بی‌منبع)، mulhaq_d666 و mulhaq_b495 (جای‌نگهدار). | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | review/no_source پست‌های کانال (بررسی سطربه‌سطر با پست خودِ آیتم): ۱۴ ok (tg_MAFATIH10313_120، 161، 744، 747، 825، 854، 1367، 1479، 1698، 1951، 2035، 2872، 3085، 256 — فقط تیتر/هشتگ/فوتر جا افتاده)؛ tg_MAFATIH10313_36 fixed (سری پست‌های ۳۶–۴۵: سه پست جاافتاده ۳۷، ۳۸، ۴۳ عین کانال اضافه شد، ترجمهٔ عربی AI). | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | review ERF 135 (شب ۲۳ رمضان): amal_122 و amal_124 fixed (هر دو کپی کل صفحه بودند بدون مقدمه و پایان: مقدمهٔ «این شب از دو شب قدر گذشته برتر است...» + «اوّل:» و پایان صفحه — روایت ابوبصیر دربارهٔ صد رکعت، روایات دههٔ آخر، یادداشت مجلسی — عین ERF 135 اضافه شد؛ تکراری بودن این دو آیتم ← تصمیم مالک)؛ amal_123 ok (زیربخش «چهارم»). | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | review: amal_027 و amal_um_dawud fixed (کل دعای ام داود خلاصه شده بود به یک سطر «سپس صلوات بر جبرئیل و ...» ← کل ERF 93 عین متن با rebuild، ۲۵ بخش؛ دو آیتم اکنون یکسان‌اند ← تصمیم مالک)؛ mulhaq_bismillah_door ok؛ یادداشت amal_162 (محتوای اعمال رجب با عنوان ذی‌الحجه — تصمیم مالک). | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | review ERF 449 (دعاهای شفا، صفحهٔ چندزیربخشی): mulhaq_c574 fixed (سطر عربی «اللّٰهُمَّ أَنْتَ لَها وَ لِكُلِّ عَظِيمَةٍ فَفَرِّجْها عَنِّي» + ترجمه، عین ERF 449)، mulhaq_c576 ok (زیربخش کامل). | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | جمع‌بندی نشست ۶: ۱۷ آیتم جدید/پرشده از صحیفه (۱۶ آیتم sah_ + dua_hajar_aswad)، sahifa_toc.csv، و review: amal_058، amal_122، amal_124، amal_027، amal_um_dawud، mulhaq_c574، tg_MAFATIH10313_36 fixed؛ حدود ۲۰ ok. پرامپت ادامه در HANDOFF_PROMPT.md. | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s7 batch1: Sahifa step5 — 16 remaining TOC entries (p91–145, 214–219, 225) verified by page image; Sahifa no_source candidates checked (not Sahifa); dua_salat_nashiya → review (summary duplicate) | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s7 batch2: review ERF 349/361 groups — dua_tasbih_zahra/tasbihat_zahra tail added; mulhaq_b533, mulhaq_b539 rebuilt verbatim (ERF 361); b525/b529/b535/b537/b541/amal_ch_337/dua_la_hawla ok (own subsection complete) | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s7 batch3: amal_taqibat_moshtarak completed (ERF 2 tail), mulhaq_safe_morning rebuilt (ERF 568); mulhaq_c572/safe_burn_drown(ERF 538)/c654(ERF 498) ok | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s7 batch4: mulhaq_dua_tamjid completed (Yusha' letter dua, ERF 680 segs 153–159); mulhaq_b553 analysed (composite, owner decision) | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s7 batch5: review — real ERF pages found (653, 584, 353, 464, 408, 699, 406, 396) → ok; amal_108 ok; hirz_safar tail added (ERF 189) | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s7 batch6: sources found by Persian shingle search — amal_138 (ERF 146), mulhaq_awdha_chaharshanbe/mulhaq_c566 (ERF 448), amal_namaz_hadi (ERF 611), mulhaq_c582, adab_wudu_mulhaq ok; namaz_hajat rebuilt verbatim (ERF 425) | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s7 batch7: mulhaq_hirz_sajjad rebuilt verbatim (ERF 57); sources found amal_141 (ERF 874), mulhaq_b587 (ERF 409); amal_070/mulhaq_c674 content found but title mismatch → review | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s8 batch1: rebuilt 5 AI summaries verbatim from ERF (mulhaq_dream_matlab 546, mulhaq_d650 562, amal_110 855, amal_176 887, mulhaq_d644 552); s7 handoff prompt appended | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s8 batch2: ok ziyarat_adab (ERF 190), azkar_baad_namaz (ERF 353); rebuilt dua_baad_fariza_ramadan (ERF 109), mulhaq_c590 (465), dua_saa_at_yawm (401); review ziyarat_adab_safar, mulhaq_safe_thief, mulhaq_saat_day (decisions) | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s8 handoff: continuation prompt appended (ok1769/fixed68/review66/no_source57) | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s9: ziyarat_adab rebuilt from ERF 190 at user's request | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s10 batch1 (گام ۱): بازبینی okهای «ویرایش قدیمی/فقط فارسی فرق دارد» — mulhaq_b593 خلاصهٔ بازنویسی‌شده بود ← عین ERF 420 بازسازی (fixed)؛ dua_la_hawla (ترجمهٔ فارسی عبارات عربی را ندارد) در فهرست تصمیم مالک است، دست نخورد؛ بقیهٔ ردیف‌های «wording/edition» (dua_qadha_hajat_40، mulhaq_adhkar_waswasa، ziyarat_muslim_aqil، mulhaq_b573، mulhaq_c596، namaz_mayyit، ziyarat_hussein_eid، ziyarat_masjid_boratha) بررسی: ترجمهٔ فارسی جاافتاده ندارند ← ok ماند | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s10 batch2 (گام ۲، بخش ۱): taqibat_mushtarak (no_source) ← کل ERF 349 عین منبع بازسازی (fixed؛ متن ویرایش قدیمی با «ص: 14xx»، تکهٔ HTML و بدون ترجمهٔ عبارات عربی بود)؛ amal_236 ← ERF 8 + ERF 10 عین منبع (fixed؛ تکراری taqibat_subh/dua_tulu_ghurub — تصمیم مالک)؛ شش آیتم ترکیبی با عنوان نامرتبط ← review با یادداشت (dua_parishani، dua_zakhireh، dua_baraat_al_dhimma، mulhaq_ar_taqib_asr، mulhaq_ar_taqib_sobh، amal_233): بخش‌ها تکهٔ پیوستهٔ ویرایش قدیمی مفاتیح‌اند که ۹۶–۹۹٪ در آیتم‌های دیگر هست؛ متن واقعی عنوان در فیلد سطح‌آیتم «arabic» (پست تلگرام) — تصمیم مالک | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s10 batch3 (گام ۲، بخش ۲): khawas_hamd_tawhid ← عین شش صفحهٔ کوتاه ERF 731/596/536/732/597/733 بازسازی (fixed؛ ترجمهٔ «اللهم اکشف عنی البلاء» نبود)؛ ziyarat_kazem_reza_jawad_hadi (بخش خودش = ERF 37 کامل) و namaz_askari (بخش خودش = ERF 612 کامل) ← review: بقیهٔ بخش‌ها ادامهٔ پیوستهٔ متن ویرایش قدیمی و متعلق به آیتم‌های دیگر — تصمیم مالک (برش به بخش خودش) | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s10 batch4 (گام ۳): dua_tasbih_doshanbe منبع پیدا شد ← عربی عین MahdiMedia5/344 (المصباح للکفعمی، با واریانت‌های [..]) و فارسی عین ترجمهٔ کانال MAFATIH10313/1463 (fixed)؛ ۱۰ آیتم دیگر منبع ندارند و no_source ماندند با یادداشت دقیق: amal_029، mulhaq_dream_prophet، mulhaq_namaz_layl، nawafil_mulhaq، mulhaq_b497 (خلاصه/جای‌نگهدار؛ متن عینی در آیتم دیگر هست) و amal_muharram، adab_taam، amal_awwal_shahr، amal_fatimiyya، namaz_ayat (متن عربی ساختهٔ AI، وضعیت «کلمه به کلمه» نادرست) — تصمیم مالک | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s10 batch5 (گام ۴): ترجمهٔ AI هر ۱۷ آیتم sah_ و dua_hajar_aswad سطربه‌سطر با عربی بازبینی شد: کامل و وفادار، بدون خلاصه؛ تنها ابهام: sah_ziyarat_kazim «حتی نعت موتک بالفرج» (معلوم/مجهول) — یادداشت در notes، تغییری داده نشد | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s10 handoff: پرامپت ادامه در HANDOFF_PROMPT.md (ok1767/fixed74/review74/no_source45) | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s11 batch1 (گام ۱): ۱۹ ردیف ok با نشانهٔ «ص: ۱۴xx–۱۸xx» بررسی شد — ۱۸ مورد ترکیبیِ پیوستهٔ ویرایش قدیمی با عنوان نامرتبط/کلی ← review با پیشنهاد برش و منبع واقعی عنوان (پست‌های پیداشده: MAFATIH10313/121، 106، 123، 70، 1521، 176، 78، 3007، 1529، 1506؛ MahdiMedia5/1452، 190، 244؛ ERF 596، 529، 386–387)؛ ziyarat_amir/ziyarat_anbia تکراری کلی ← review؛ tg_MahdiMedia5_24064 «ص» ارجاع کتاب است ← ok ماند | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s11 batch2 (گام ۲، بخش ۱): بازسازی عین منبع — dua_ch_045 (Y13 tazayeghat؛ بخش ۳ غیرمنبع حذف)، dua_sahifa_39 (پنج بند جاافتاده، MahdiMedia5/1482 + ترجمهٔ AI)، dua_meraj (پایان دعا و «من شر الاعداء» از پست 127)، tg_MAFATIH10313_713 جوشن صغیر (فراز ۱، ۱۳، ۲۰ از پست‌های 716/769/788)؛ ok: dua_azkar_baad_fajr، dua_meraj_khawas، dua_shenakht_raah (فارسیِ داخل arabic به translation منتقل شد)؛ review با منبع واقعی عنوان: dua_qunut (ERF 347)، amal_262 (ERF 484)، dua_ch_030 (MAFATIH10313/178)، dua_ayat_kursi (خلاصهٔ AI) | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s11 batch3 (گام ۲، بخش ۲): بازسازی عین منبع — mulhaq_adhkar_sobh_sham (خلاصهٔ «...»دار ← کل ERF 389)، ziyarat_masjid_kufa (فقط ۹٪ ابتدای ERF 232 بود و ترجمهٔ چند فراز را نداشت ← کل ERF 232، ۵۴ بخش)، amal_012 (منبع واقعی ERF 801، ترتیب منبع)، amal_ch_291 (چهار سطر و یک عنوان جاافتاده از پست 999)؛ ok با اصلاح قالب: amal_ch_340 (= پست 122، تکراری dua_dafe_mas)، amal_ch_329 (پست 117)، amal_ch_325 (پست 240)؛ review: amal_ch_311 (اطلاعیهٔ چلهٔ ۱۴۰۳؛ متن واقعی در tg_MAFATIH10313_170)، mulhaq_ar_taqib_zuhr (منبع کانال MahdiMedia5/67 پیدا شد + ضمیمهٔ تکمیل از مفاتیح) | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s12 batch1 (گام ۱): ziyarat_hussein_mutlaqa عین منبع از ERF 253–259 بازسازی شد (۴۹ بخش؛ هفت زیارت‌نامه با مقدمه‌ها، زیارت وارث و توضیح پایانی مؤلف؛ اصلاح مرزها: «هٰذا» به عربی، ادغام نقل‌قول‌های عربی بخش ۲۶ و ۴۲ در فارسی، جداکردن «أَشْهَدُ أَنَّكُمْ حُجَجُ اللّٰهِ.»؛ نشانی صفحه‌ها حذف) ← fixed؛ ziyarat_hussein_doshanbe ← review (فقط بخش ۰–۲ = ERF 35؛ بقیه ادامهٔ پیوستهٔ ERF 36–39 و 253–255، ۹۸.۶٪ تکراری — پیشنهاد برش) | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s12 batch2 (گام ۲، بخش ۱): ۱۰ ردیف no_source بررسی شد — همه ترکیبی/عنوان نامرتبط ← review با منبع واقعی عنوان و پیشنهاد: dua_azkar_rajab_sahifa (ادامهٔ فصل رجب ERF 82–97)، azkar_subh (خلاصهٔ ERF 361؛ متن عینی در mulhaq_b533)، dua_fakk_al_sihr (سَحَر رمضان ERF 117/838/114؛ متن واقعی = tg_MAFATIH10313_112)، dua_marifat_al_haqq/dua_laylat_al_qadr/amal_qabl_al_nawm_sahifa (مقدمهٔ چاپ قدیم + سوره یس/الرحمن)، dua_falq_kursi_hasad (سوره یس؛ متن واقعی MahdiMedia5/2370 = mulhaq_ar_kursi_hasad)، dua_reza_li_mahdi (ادامهٔ ERF 25/27/20؛ متن واقعی ERF 315 که در اپ نیست)، dua_zahra_panjshanbe/dua_zahra_arbia (ERF 349؛ متن واقعی MahdiMedia5/729 و 957 که آیتم tg جدا دارند) | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s12 batch3 (گام ۲، بخش ۲): منبع پیدا شد ← ok: ch_دعای_شب_پنجشنبه (MahdiMedia5/1192–1193)، ch_دعای_شب_دوشنبه (1105–1106)، ch_دعای_شب_متن_کانال_بدون_عنوان_مشخص (1134–1135 «دعاء ليلة الثلاثاء»؛ پیشنهاد اصلاح عنوان)؛ fixed عین پست MAFATIH10313/129 (متن پست در کش نبود؛ snapshot در rebuild/src): dua_meraj_shan (نسخهٔ کوتاه‌شده ← متن کامل)، mulhaq_ch_khawas_meraj2 و mulhaq_khawas_meraj (سه عبارت جاافتاده) | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s12 batch4 (گام ۲، بخش ۳): mulhaq_ar_taqib_maghrib (پست MahdiMedia5/76)، mulhaq_ar_dua_baad_layl (پست 271)، mulhaq_ar_kayfiyat_layl (پست‌های 17451 و 10) ← review: بخش کانال کامل است ولی ضمیمهٔ «تکمیل از مفاتیح» (ERF 349 یا ERF 386–389، ۹۶–۹۹٪ تکراری) دارد — همان گروه تصمیم mulhaq_ar_taqib_asr/sobh/zuhr | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s12 پایان: پرامپت ادامهٔ s13 به HANDOFF_PROMPT.md افزوده شد | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s13 batch1: ۷ no_source آخر خارج از فهرست تصمیم — dua_hayat_qalb عین ERF 531 بازسازی (fixed)؛ review: mulhaq_ar_adhkar_nawm (پست MahdiMedia5/40648 + ضمیمهٔ ERF 570–581)، ziyarat_masjid_saasa (ERF 245 + ادامهٔ زیارت امام حسین)، amal_243 (صفحات قرآن عرفان؛ فقط حذف آثار اسکرپ)، amal_231 و mulhaq_b599 (جای‌نگهدار AI)، amal_qiraat_sur_khas (ترکیبی؛ صحیفه ص ۱۲۵) | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s14 batch C: حذف ۲۹ آیتم به دستور صریح مالک (JSON کامل در docs/audit/deleted/<id>.json؛ status=deleted) | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s14 batch B: برش آیتم‌های ترکیبی به بخش خودشان (namaz_askari، ziyarat_kazem_reza_jawad_hadi، ziyarat_hussein_doshanbe، dua_rizq، ziyarat_sayyid_muhammad، ziyarat_anbia)، بازسازی عین منبع (dua_baraat_al_dhimma و dua_la_hawla ← ERF 361، amal_233 ← ERF 7، ziyarat_masjid_saasa ← ERF 245)، حذف ضمیمهٔ «تکمیل از مفاتیح» در ۷ آیتم mulhaq_ar_*، حذف مقدمهٔ بی‌منبع dua_meraj | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s14 batch A (بخش ۱، منابع عرفان): جایگزینی بخش‌ها با متن واقعی عنوان، عین منبع — dua_reza_li_mahdi ← ERF 315، khawas_kursi ← ERF 596، dua_qunut ← ERF 347، amal_262 ← ERF 484، namaz_shab ← ERF 386–387 | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s14 batch A (بخش ۲، تلگرام): dua_parishani ← MAFATIH10313/110، dua_goshayesh_zanashuyi ← 121، dua_dafe_tab ← 123 (عین پست؛ ترجمهٔ آیهٔ سخره AI) | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s14 batch A (بخش ۳): dua_hijab_ali ← MAFATIH10313/106، dua_sahifeh_7 ← 78 (عربی) + ترجمهٔ موجود | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s15 batch A (بخش ۴، تلگرام): جایگزینی بخش‌ها با متن واقعی عنوان، عین پست — dua_zakhireh ← MAFATIH10313/66 (ترجمهٔ AI)، dua_ch_035 ← 1521 (+ترجمهٔ پیوندی Varesin13/10175)، dua_ch_030 ← 178 (دعا: ترجمهٔ AI)، dua_ch_033 ← 176 (ترجمهٔ AI)، dua_zikr_safar ← 3007، dua_awza_jome ← MahdiMedia5/190 + MAFATIH10313/1529، dua_awza_shanbe ← MahdiMedia5/244 + MAFATIH10313/1506، dua_ru_yat_al_mahdi ← MahdiMedia5/1452 (ترجمهٔ AI) | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s15 گروه ۱ (تأیید مالک ۱۴۰۵/۰۹/۱۴): حذف ۱۵ آیتم با عنوان نادرست و بی‌منبع با پشتیبان در docs/audit/deleted (dua_marifat_al_haqq، dua_laylat_al_qadr، amal_qabl_al_nawm_sahifa، amal_243، dua_azkar_rajab_sahifa، amal_162، amal_070، mulhaq_c674، dua_hizb_bahr، dua_hajat_sadiq، dua_ch_036، dua_yawm_thalith_shaban، dua_zikr_wahid_qahhar، amal_namaz_kazim، amal_ch_292)؛ هیچ ارجاع کدی نداشتند | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s15 گروه ۳ (تأیید مالک ۱۴۰۵/۰۹/۱۴): حذف ۶ تکراری ناقص با پشتیبان — amal_eid_fitr (کامل: amal_145)، amal_rajab_mushtarak (amal_002/amal_008)، amal_shaban_mushtarak (amal_034)، amal_shaban_nisf (amal_051)، amal_between_tulu و adab_bayn_tuluayn (mulhaq_b503)؛ ارجاع monthAmal در library_service.dart به amal_002 و amal_034 تغییر کرد | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s15 گروه ۵ (تأیید مالک ۱۴۰۵/۰۹/۱۴): sah_ziyarat_sajjad و sah_shahadat_zahra بدون تغییر متن → ok؛ ۱۰ ردیف (dua_afzal_zikr، sah_ziyarat_kazim، amal_qiraat_sur_khas، mulhaq_safe_thief، namaz_kazem، mulhaq_b555، mulhaq_b577، mulhaq_b553، amal_010، amal_salat_kusuf) به دستور مالک فعلاً همان‌طور ماندند (review) | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s15 گروه ۲ (تأیید مالک ۱۴۰۵/۰۹/۱۴): بازسازی عین منبع — dua_hirz_amir ← ERF 477 (۸ بخش؛ دنبالهٔ نامرتبط چاپ قدیم حذف)، dua_qadha_hajat_40 ← ERF 424 (۵ بخش)، dua_istikhara_sahifa33 ← صحیفه سجادیه دعای ۳۳ کامل از erfan.ir/farsi/sahifeh33/10011 (عربی + ترجمه انصاریان، ۷ بخش)، mulhaq_awdha_yekshanbe ← تکمیل از ERF 12؛ adab_wudu اعمال نشد (ERF 341 = آداب بیت‌الخلا، نه وضو؛ متن وضو = ERF 343 که کامل در آیتم هست) → review با دلیل | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s15 گروه ۴ (تأیید مالک ۱۴۰۵/۰۹/۱۴): mulhaq_c638 (فصل هشتم) ← کل ERF 490 عین منبع (۱۳ بخش، fixed)؛ dua_alam، dua_shifa_marad، mulhaq_c578، mulhaq_taawidh_head، dua_sahm اعمال نشد → review: ERF 490 فقط ۵ زیربخش دارد و هیچ‌کدام با عنوان‌ها نمی‌خواند؛ منبع واقعی عنوان‌ها صفحات باب سوم ملحقات است (ERF 449، 455، 458، 451/452، 453) — در notes | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s15 گروه ۴ (تکمیل): یادداشت review پنج آیتم dua_alam، dua_shifa_marad، mulhaq_c578، mulhaq_taawidh_head، dua_sahm با منبع پیشنهادی (ERF 449/455/458/451–453) ثبت شد و دو ردیف manifest که در کامیت قبل به هم چسبیده بود (ziyarat_amir_mutlaqa/ziyarat_arbaeen) ترمیم شد | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s15 (اختیاری، طبق یادداشت s14): mulhaq_ar_taqib_zuhr — ترجمهٔ فارسی AI برای دو بخش فقط‌عربی (translation=AI، پرچم ترجمه_ماشینی)؛ سرتیتر «تعقيب صلاة العصر» بدون تغییر به بخش جدا منتقل شد | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s15: پرامپت ادامه docs/audit/HANDOFF_PROMPT_s16.txt | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s15 (owner-delegated 2026-12-05): adab_wudu re-cut verbatim from ERF 343 (23 sections) → fixed; same content as adab_wudu_mulhaq | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s15 (owner-delegated 2026-12-05): illness items — dua_alam ← ERF 449 opening sub-section, mulhaq_c578 ← ERF 458 (verbatim, fixed); mulhaq_taawidh_head (ERF 455 already = dua_shifa_sar), dua_shifa_marad, dua_sahm stay review (no clear unique source) | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s15: duplicate-content statistics (read-only) → docs/audit/DUPLICATES_s15.md/.csv (tools/audit/dupstats.py): 170 exact groups (429 items), 145 near ≥90% pairs, 360 items fully contained in another; item-level redundant Arabic 31.1%, shared-passage coverage 60.0% (redundant 40.7%) | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s16 batch 1: munajat fix — dua_munajat_shakin/raghibin/muftaqirin/mutasim, munajat_mutawassilin rebuilt verbatim from ERF 67/70/76/79/75 (were 5 copies of the ERF 514 compilation); see DEDUP_s16.md | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s16 batch 2: 30 identical duplicates deleted (same placement, keeper holds all Arabic/translation/notes; backups in docs/audit/deleted; monthAmal Ramadan → amal_082); see DEDUP_s16.md | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s16 batch 3: 16 more mislabeled munajat items rebuilt verbatim from their own ERF 66–80 pages (were copies of ERF 514/515/517/518 texts or of another munajat); see DEDUP_s16.md | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s16 batch 4: 9 contained duplicates deleted (same title/placement, keeper holds all content); see DEDUP_s16.md | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s16 batch 5: mulhaq_d628 rebuilt verbatim from ERF 526 (held ERF 527 text); 15 mislabeled-identical items marked review; see DEDUP_s16.md | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s16 end: handoff prompt for s17 (docs/audit/HANDOFF_PROMPT_s17.txt) | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s16b batch A: ۴۴ حذف تکراری یکسان بین‌بخشی (تصمیم مالک ۲۰۲۶-۱۲-۰۵ ۲۱:۴۱)؛ monthAmal ذی‌القعده → amal_149؛ جزئیات DEDUP_s16.md «s16b cross-section» | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s16b batch B: ۱۳ حذف کپی بین‌بخشی مناجات خمس عشر (عین ERF 66–80)؛ ۳ مورد batch-1 برای تأیید مالک نگه داشته شد | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s16b: غدیریه بررسی شد (حذف نشد: یادداشت و تفاوت متن)؛ آمار DUPLICATES_s16b: عربی زائد سطح آیتم ۲۴٫۵٪، ۱۱۲ گروه یکسان | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s16c دستهٔ ۱: حذف ۳ کپی مناجات batch-1 (dua_munajat_raghibin→munajat_raghebin، dua_munajat_muftaqirin→munajat_moftagherin، munajat_mutawassilin→munajat_motavasselin) با تأیید مالک | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s16c دستهٔ ۲: dua_yawm_al_ghadeer عین ERF 226 (افزودن «مِنْ» در «وَ هَبْ لَنَا مِنْ لَدُنْكَ»، حذف «(عادلٌ)» و «(لا يُطْفَیٰ)» غیرمنبع، مقدمهٔ فارسی عین عرفان) با تأیید مالک | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s16c دستهٔ ۳: حذف ۶ تکراری هم‌عنوان کاملاً یکسان/مشمول (salawat_shaban، mulhaq_awdha_panjshanbe، dua_zikr_safar، amal_namaz_ali، mulhaq_raf_faramoshi، azkar_nawm) | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s16c دستهٔ ۴: بازسازی عین منبع تسبیح شنبه/یکشنبه/سه‌شنبه (عربی MahdiMedia5 245/291/392، ترجمه MAFATIH10313 1509/1481/1437) | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s16c دستهٔ ۵: بازسازی عین منبع ۵ عوذهٔ برچسب‌اشتباه (dua_awza_doshanbe/seshanbe/panjshanbe، mulhaq_awdha_shanbe/yekshanbe) از MahdiMedia5 + MAFATIH10313 | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s16c دستهٔ ۶: حذف ۶ تکراری هم‌عنوان پس از بازسازی (تسبیح شنبه/یکشنبه/سه‌شنبه → tg_MahdiMedia5_245/291/392، dua_awza_panjshanbe → tg_MahdiMedia5_1200، mulhaq_awdha_shanbe → dua_awza_shanbe، mulhaq_awdha_yekshanbe → tg_MahdiMedia5_292) | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s16c: آمار DUPLICATES_s16c (عربی زائد ۲۴٫۳٪) + HANDOFF_PROMPT_s19 | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s16d A1: protected Friday group resolved (Quran-section text kept in dua_jome_mafatih; amal_ruz_jome=ERF 20, dua_jome=ERF 17, dua_jome_ghadah_rida=ERF 19 verbatim); deleted amal_shab_jome, tg_MAFATIH10313_1547, ziyarat_warith_full, ziyarat_sajjad_baqir_sadiq | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s16d B1: 7 same-title duplicates deleted (identical/contained, nothing lost); remaining same-title groups listed in SAMETITLE_s16d.md | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s16d: DUPLICATES_s16d stats (item-level redundant Arabic 23.2%), handoff prompt s20 | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s20 B-1 batch1: 3 same-title deletions (amal_ch_325, namaz_reza, namaz_askari) + 2 keepers made verbatim | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s20 batch2: dua_tasbih_jome/panjshanbe rebuilt verbatim from Telegram (189+1534, 159+1583); 2 duplicate tg items deleted | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s20 batch3: dua_awza_jome verbatim (MahdiMedia5/10871 + MAFATIH10313/1529); tg_MahdiMedia5_190 deleted | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s21 دسته ۱: dua_doshanbe عین ERF 13 (fixed)؛ حذف mulhaq_awdha_doshanbe→dua_doshanbe و mulhaq_awdha_chaharshanbe→mulhaq_c566 (عنوان عوذه، محتوا صفحهٔ ERF) | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s21 دسته ۲: amal_namaz_hadi و dua_yekshanbe عین ERF 611/12 (fixed)؛ حذف namaz_hadi→amal_namaz_hadi، amal_238→dua_yekshanbe، munajat_khaefin→munajat_khaifin (به مشهور) | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s21 دسته ۳: munajat_shabaniyeh/shabaniyya عین ERF 101، mulhaq_namaz_laylat_dafn عین کل ERF 413، amal_tolue_ghorub عین ERF 378 (fixed؛ بدون حذف) | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s21 دسته ۴: amal_249 ترتیب عین ERF 386 (fixed)؛ یافته: ترجمهٔ dua_jome از پست 1547 است نه انصاریان ERF 17 (تصمیم مالک) | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s21: dupstats DUPLICATES_s21 + پرامپت s22 | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s22 دسته ۱ (تأیید مالک Q1/Q2/Q6): dua_jome و dua_mujir عین ERF 17/46؛ حذف mulhaq_awdha_jome، amal_ch_326، dua_mubin، namaz_jawad، namaz_rasul | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s22 دسته ۲ (تأیید مالک Q3/Q8/Q9): مناجات شعبانیه فقط munajat_shabaniyeh؛ amal_249 عنوان منبع؛ ziyarat_ch_001 و dua_yawm_al_ghadeer عین ERF 226؛ mulhaq_d624 کامل از ERF 522؛ آیتم‌های تازهٔ ERF 524/525/528؛ munajat_raghebin به مشهور | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s22 دسته ۳ (تأیید مالک Q4): آیتم تازهٔ tg_MAFATIH10313_1680 «اعمال روز نوروز» عین پست 1680؛ حذف mulhaq_sajda_shokr_reza به نفع dua_ch_009 | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s22 دسته ۴ (تأیید مالک Q7): tg_MahdiMedia5_1200 عین 10838+1592؛ حذف ۷ نسخهٔ عوذه/تسبیح با ترجمهٔ دیگر؛ 985 و 158 به‌خاطر عربی اضافه نگه داشته شدند | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s22 دسته ۵ (تأیید مالک Q5): ۵۰ جفت بازنشر تلگرام — نسخهٔ جدیدتر ماند، قدیمی حذف (پشتیبان deleted/) | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s22 دسته ۶ (Q5 جفت‌های نام‌برده): حذف amal_ch_300 (keeper tg_MAFATIH10313_239 به اعمال مناسبتی) و tg_MahdiMedia5_6007 | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s22 دسته ۷: dua_tasbih_zahra عین ERF 350 | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s22 دسته ۸: کش همهٔ صفحه‌های ERF؛ ۵ اصلاح کلمه‌ای عین منبع (ERF 581/1011/533)؛ حذف mulhaq_dayn2 و amal_018 (نسخهٔ یکسان کل صفحه) | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s22: حذف dua_raf_shayatin (پست 108)، ERFSURVEY_s22.tsv، dupstats DUPLICATES_s22، پرامپت s23 | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s23 دستهٔ ۱: عوذهٔ پنجشنبه = tg_MahdiMedia5_985 (عربی عین پست 985 با بند بحار، فارسی 1592) به duas/حفظ؛ حذف tg_MahdiMedia5_1200؛ 158 (نسخهٔ متفاوت) ماند | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s23 دستهٔ ۲: بررسی ۱۴ آیتم ERFSURVEY (بدون تغییر)؛ dua_arafa_hussein عین ERF 160؛ حذف dua_arafeh→tg_MAFATIH10313_88 و dua_ch_027→tg_MAFATIH10313_798 (برچسب اشتباه) | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s23 دستهٔ ۳: حذف ۳ کپی برچسب‌اشتباه صلوات ضراب→salawat_zarrab؛ بازنشرهای دعای چهارم صحیفه (171/5360/2187→27418) و زیارت زینب (2648→12891) | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s23 دستهٔ ۴: ۱۵ حذف جفت‌های عربی یکسان که فقط ترجمه‌شان فرق دارد (قانون مالک ۲۳:۳۴) | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s23 دستهٔ ۵: ۶ حذف جفت‌های یکسان هم‌موضوع (dua_ch_002، dua_qamus_sayfi، dua_tazayeghat_yamani، mulhaq_c552، mulhaq_b557، ziyarat_fatima) | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s23 پایان: dupstats DUPLICATES_s23 (۷۱ گروه یکسان، زائد ۱۹٫۴٪)، پرامپت s24 با قانون تلگرام‌اول | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s23 دستهٔ ۶: بازنشرهای صحیفه ۵ و ۱۲ (۵ حذف) | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s24 دستهٔ ۱: قانون تلگرام‌اول روی ۴ مناجات خمس عشر (عارفین، شاکرین، معتصمین، شاکین): عربی عین آخرین بازنشر MahdiMedia5، ترجمه انصاریان؛ ۱۱ کپی تلگرامی حذف | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s24 دستهٔ ۲: قانون تلگرام‌اول: mulhaq_d624 عربی پست 154 (حذف dua_ch_047)، amal_093→tg_MahdiMedia5_36366، dua_sahifeh_7 عین پست 78 + مقدمهٔ ERF 61 (حذف dua_al_khawf) | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s24 دستهٔ ۳: چهار کپی ERF 500 (حرز امام سجاد) → mulhaq_hirz_shuroor با عنوان منبع؛ حذف awdha_general، mulhaq_ch_hirz_jin، hirz_shorur | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s24 دستهٔ ۴: namaz_amir عین پست MahdiMedia5/202 (+ دنبالهٔ مفاتیح)؛ حذف tg_MahdiMedia5_202 | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s24 دستهٔ ۵: خوشهٔ صفر — حذف amal_safar (→amal_199، monthAmal)، tg_MahdiMedia5_17840 (→42598)، amal_ch_296 (→tg_MAFATIH10313_2931) | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s24 دستهٔ ۶: برش‌نخورده‌های صفحهٔ ERF — ۱۵ حذف کپی کل صفحه به نفع نگه‌دارنده با عنوان منبع (135، 105، 89، 183، 578، 586، 581، 483، 890، 185، 337، 676) | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s24 دستهٔ ۷: amal_139 عین کل ERF 147 (۳۰ دعا)؛ حذف ۸ کپی (097، 099، ramadan_shab1، 142، 143، 144، 150، 089) | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s24 دستهٔ ۸: ۱۱ کپی کل صفحهٔ ERF حذف (159، 162، 10، 482، 485، 490، 510، 831) و عنوان منبع برای نگه‌دارنده‌ها | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s24 دستهٔ ۹: ۴ جفت یکسان (کساء، آیه سخره، دعاء للحفظ، دعای چهارشنبه) | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s24 دستهٔ ۱۰: mulhaq_dua_ghaybat2 عین ERF 569؛ حذف dua_ghaybat | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s24 دستهٔ ۱۱: بازنشرهای صحیفه ۳۲ و ۱۷ (حذف 1385، 744، 2714) + dupstats DUPLICATES_s24 | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s24 پایان: پرامپت handoff s25 | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s25 batch1: owner Q1/Q3/Q6 deletions (Ghadir dup, 5 Telegram-post duas copies, Tuesday ziyarat mixture → 1452) | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s25 batch2: Q5 — 7 mislabeled items removed; real texts already verbatim items (871, 1103, 984, 942, 158, 159, amal_249) | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s25 batch3: Q5 — 6 mislabeled items rebuilt verbatim from their real Telegram posts | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s25 batch4: Q5 — ziyarat_rasul = ERF 195, ziyarat_sahib_zaman = ERF 310 verbatim | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s25 batch5: pagedup — 3 page-copy duplicates removed (c626, b537, amal_jamadi2) | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s25 wrap-up: dupstats DUPLICATES_s25 + handoff s26 | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s26 batch 1: owner Q1 (Ghadiriya: keep tg_MAFATIH10313_714 verbatim from the channel series, delete ziyarat_ch_001) and Q2 (ziyarat_fazilat_madina = ERF 194 only) | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s26 batch 2: Q5 mislabels — zekr_afzayesh_rizq_2, dua_ayat_rizq, amal_ch_285 deleted (real texts already items) | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s26 batch 3: ERF 413 fragments — namaz_mayyit, namaz_mayyit_full deleted (real text mulhaq_hanut_namaz); mulhaq_namaz_parents = ERF 415 | انجام شد |
| ۱۴۰۵/۰۹/۱۴ | Hark | s26 wrap-up: dupstats DUPLICATES_s26; handoff prompt s27 | انجام شد |
| ۱۴۰۵/۰۹/۱۵ | Hark | s27 batch1: owner decision (714 day-13 passage stays) recorded; khawas_ayat deleted -> khawas_surahs (same chapter-6 composite, lacks 0); keeper takes source title | انجام شد |
| ۱۴۰۵/۰۹/۱۵ | Hark | s27 batch2: ziyarat_rawda = ERF 196 verbatim (ERF 198 part already in ziyarat_rasul_baeed) | انجام شد |
| ۱۴۰۵/۰۹/۱۵ | Hark | s27 batch3: ziyarat_adab_sardab = ERF 309 verbatim (ERF 310 part in ziyarat_sahib_zaman); ale_yasin kept | انجام شد |
| ۱۴۰۵/۰۹/۱۵ | Hark | s27 batch4: Hadith al-Kisa = MAFATIH10313/57+58 Arabic in dua_hadith_kisa_yamani (hadith_kisa, mulhaq_d670 deleted); ziyarat_ch_010 deleted (broken copy of ERF 34) | انجام شد |
| ۱۴۰۵/۰۹/۱۵ | Hark | s27 batch5: Du'a Hazin 984 = post + channel telegra.ph translation; tg_MahdiMedia5_1109 deleted | انجام شد |
| ۱۴۰۵/۰۹/۱۵ | Hark | s27 batch6: MahdiMedia5 reposts 604, 2528 -> 27814; 992 -> 8477 | انجام شد |
| ۱۴۰۵/۰۹/۱۵ | Hark | s27 batch7: ERFSURVEY_s27 (fixed label regex): 286 exact / 96 ≤3 ops / 42 >3 ops; amal_059, mulhaq_c648, amal_197 deleted (Q5) | انجام شد |
| ۱۴۰۵/۰۹/۱۵ | Hark | s27 wrap-up: dupstats DUPLICATES_s27 (40/91/51 exact, 71 near, 13.4%, 46.7%); handoff s28 | انجام شد |
| ۱۴۰۵/۰۹/۱۵ | Hark | s28 batch1: ERF 159 — amal_169 marker order verbatim, amal_arafah deleted -> amal_169 | انجام شد |
| ۱۴۰۵/۰۹/۱۵ | Hark | s28 batch2: Salam cluster, Sahifa 14/6 reposts, aqib_shaf/witr rebuilt (Q5) | انجام شد |
| ۱۴۰۵/۰۹/۱۵ | Hark | s28 batch3: ziyarat_ch_009 = Telegram posts; amal_031/217/ch_286 = whole ERF page; mulhaq_d634 -> c628 | انجام شد |
| ۱۴۰۵/۰۹/۱۵ | Hark | s28 batch4: 8 ERFSURVEY items = ERF page verbatim; bayn_tulu_ghurub non-source line removed | انجام شد |
| ۱۴۰۵/۰۹/۱۵ | Hark | s28 batch5: Mubahala split per owner — amal_183 acts only, amal_184 full du'a, amal_mubahila deleted | انجام شد |
| ۱۴۰۵/۰۹/۱۵ | Hark | s28 wrap-up: dupstats DUPLICATES_s28; handoff s29 | انجام شد |
| ۱۴۰۵/۰۹/۱۵ | Hark | s29 batch1: 32 MahdiMedia5 Sahifa repost deletions (older post deleted, newer kept) | انجام شد |
| ۱۴۰۵/۰۹/۱۵ | Hark | s29 batch2: Sahifa 6/16 keepers completed from continuation posts 27597/27928; older reposts 2260/707 deleted | انجام شد |
| ۱۴۰۵/۰۹/۱۵ | Hark | s29 batch3: 17 MahdiMedia5 repost deletions (DUPLICATES_s28 clusters) | انجام شد |
| ۱۴۰۵/۰۹/۱۵ | Hark | s29 batch4: ERF 178/503 whole page; 12 exact-Arabic duplicates deleted (keeper = ERF-verbatim) | انجام شد |
| ۱۴۰۵/۰۹/۱۵ | Hark | s29 batch5: 3 uncategorized placeholder copies + Sahifa 39 repost deleted; amal_ch_273 heading restored | انجام شد |
| ۱۴۰۵/۰۹/۱۵ | Hark | s29 batch6: standalone-du'a rule — 5 du'as removed from their containers (amal_046/178/268/taqibat_moshtarak/073), dua_jome_ghadah_rida completed | انجام شد |
| ۱۴۰۵/۰۹/۱۵ | Hark | s29 batch7: dua_afzayesh_rizq = MAFATIH10313/116 verbatim; amal_ch_278 and mislabeled amal_242 deleted | انجام شد |
| ۱۴۰۵/۰۹/۱۵ | Hark | s29 batch8: standalone-du'a rule — 6 du'as removed from adhkar_sobh_sham/taqibat_mushtarak/amal_230/adab_namaz | انجام شد |
| ۱۴۰۵/۰۹/۱۵ | Hark | s29 wrap-up: dupstats DUPLICATES_s29; handoff prompt s30 | انجام شد |
| ۱۴۰۵/۰۹/۱۵ | Hark | s30 دستهٔ ۱: ساعات روز (ERF 392–404، ۷ آیتم تازه، b577/b573/dua_saa_at_yawm عین منبع)؛ آیتم تازهٔ amal_erf18 «فضیلت شب و روز جمعه»؛ حذف namaz_wahshat (برچسب اشتباه) | انجام شد |
| ۱۴۰۵/۰۹/۱۵ | Hark | s30 دستهٔ ۲: ERF 129 (amal_109 عین منبع منهای دعا؛ حذف amal_114 و amal_laylat_qadr)؛ حذف dua_laylat_mabit (برچسب اشتباه؛ متن واقعی dua_ch_017) | انجام شد |
| ۱۴۰۵/۰۹/۱۵ | Hark | s30 دستهٔ ۳: mulhaq_c622 عین ERF 482 (حذف b555)؛ حذف dua_shifa_marad→c638 (ERF 490)؛ حذف c574→c572 (ERF 449) | انجام شد |
| ۱۴۰۵/۰۹/۱۵ | Hark | s30 دستهٔ ۴ (قانون دعای مستقل): صلوات شعبانیه از amal_034 و دعای «أصبحت اللهم معتصما» از taqibat_subh برداشته شد (ر.ک.)؛ حذف amal_040 | انجام شد |
| ۱۴۰۵/۰۹/۱۵ | Hark | s30: dupstats DUPLICATES_s30 + پرامپت handoff s31 | انجام شد |
| ۱۴۰۵/۰۹/۱۵ | Hark | s31 batch 1: standalone-du'a rule — munajat sha'baniyya out of amal_034; mulhaq_dua_tamjid = ERF 680 minus standalone 405–410 (second half added verbatim) | انجام شد |
| ۱۴۰۵/۰۹/۱۵ | Hark | s31 batch 2: owner 07:28 — Telegram repost pairs merged into the newer post (259/1482, 264/1507, 531/1747, 616/1852, 26442+7026/40541, 116/1179, 1724/20055) | انجام شد |
| ۱۴۰۵/۰۹/۱۵ | Hark | s31 batch 3: adab_istiqa = whole ERF 420 (b593 deleted); dua_tahsin_ahmad -> dua_tahsin | انجام شد |
| ۱۴۰۵/۰۹/۱۵ | Hark | s31 batch 4: Rajab — amal_002 du'as out to standalone items (004/003/005/006/dua_ya_man_arju); dua_ya_man_arju = ERF 86; amal_015 deleted | انجام شد |
| ۱۴۰۵/۰۹/۱۵ | Hark | s31 batch 5: standalone-du'a rule — dua_azkar_ruzane (tg_24/25/1335), nawafil_yawmiyya (amal_tolue_ghorub) | انجام شد |
| ۱۴۰۵/۰۹/۱۵ | Hark | s31: dupstats DUPLICATES_s31; handoff prompt s32 | انجام شد |
| ۱۴۰۵/۰۹/۱۵ | Hark | s32 batch1: Arafa part 2 (post 40542) appended to tg_MahdiMedia5_40541; 1335/dua_ya_man_arju checked (Arabic letter-identical, both kept) | انجام شد |
| ۱۴۰۵/۰۹/۱۵ | Hark | s32 batch2: sajda-shukr chapter ERF 368–371 (b549/b551/amal_235 verbatim, sajda_shukr deleted, nawafil cut); amal_168 deleted, amal_268 Friday du'as → standalone TG items | انجام شد |
| ۱۴۰۵/۰۹/۱۵ | Hark | s32 batch3: Ramadan after-prayer du'as amal_060/061 verbatim ERF 109/830; dua_baad_fariza_ramadan → ر.ک. | انجام شد |
| ۱۴۰۵/۰۹/۱۵ | Hark | s32 batch4: dua_maqatel = Maqatil only (post 68 Arabic + ERF 58); 4 new standalone ERF du'as (59/60/64/65); mulhaq_ch_khatm_muqatil deleted | انجام شد |
| ۱۴۰۵/۰۹/۱۵ | Hark | s32 batch5: dua_qamus→tg_MAFATIH10313_124 (Telegram rule), tg_MahdiMedia5_44243→tg_MAFATIH10313_984 (merge) | انجام شد |
| ۱۴۰۵/۰۹/۱۵ | Hark | s32 wrap-up: dupstats DUPLICATES_s32; handoff prompt s33 | انجام شد |
| ۱۴۰۵/۰۹/۱۵ | Hark | s33 batch1: amal_062 Arabic from post MAFATIH10313/1333 (Telegram rule, [في طاعتك]); amal_ch_279 du'as removed (standalone rule, ر.ک. amal_060/061/062) | انجام شد |
| ۱۴۰۵/۰۹/۱۵ | Hark | s33 batch2: mulhaq_ar_dua_baad_layl merged into tg_MAFATIH10313_342 (repost merge) and deleted | انجام شد |
| ۱۴۰۵/۰۹/۱۵ | Hark | s33 batch3: Sahm al-Layl repost merge (tg_MAFATIH10313_2813 -> tg_MahdiMedia5_37683) | انجام شد |
| ۱۴۰۵/۰۹/۱۵ | Hark | s33: dupstats DUPLICATES_s33; handoff prompt s34 | انجام شد |
| ۱۴۰۵/۰۹/۱۵ | Hark | s35 دستهٔ ۱: tgconf شهدای احد/کربلا — عربی ziyarat_shuhada_uhud عین پست 545؛ تکرار احد از ziyarat_shuhada_karbala برداشته شد (review: برچسب‌اشتباه) | انجام شد |
| ۱۴۰۵/۰۹/۱۵ | Hark | s35 دستهٔ ۲: tgconf غفیله — بخش غفیلهٔ taqibat_maghrib برداشته شد (ر.ک. namaz_ghufayla = پست 2622) | انجام شد |
| ۱۴۰۵/۰۹/۱۵ | Hark | s35 دستهٔ ۳: tgconf دعای روز مبعث — دعا از amal_031 برداشته شد (ر.ک. tg_MahdiMedia5_13189) | انجام شد |
| ۱۴۰۵/۰۹/۱۵ | Hark | s35 دستهٔ ۴: tgconf دعای سوم شعبان — دعا از amal_044 برداشته شد (ر.ک. tg_MahdiMedia5_35267) | انجام شد |
| ۱۴۰۵/۰۹/۱۵ | Hark | s35 دستهٔ ۵: tgconf نیمه شعبان — عربی amal_049 عین پست 35716؛ دعا از دو آیتم تلگرامی برداشته شد (ر.ک.) | انجام شد |
| ۱۴۰۵/۰۹/۱۵ | Hark | s35 دستهٔ ۶: تسبیحات سحر از amal_073 برداشته شد (ر.ک. amal_080) | انجام شد |
| ۱۴۰۵/۰۹/۱۵ | Hark | s35 پایان: dupstats DUPLICATES_s35؛ پرامپت s36 | انجام شد |
| ۱۴۰۵/۰۹/۱۵ | Hark | s38 دستهٔ ۱: باقی قانون دعای مستقل (dua_ch_042، amal_078، mulhaq_c634 حذف؛ ر.ک. در dua_ch_025، khawas_surahs، mulhaq_ar_kursi، amal_ch_270) | انجام شد |
| ۱۴۰۵/۰۹/۱۵ | Hark | s38 دستهٔ ۲: nawafil_yawmiyya (چاپ قدیم ERF 374–386) حذف؛ ۴ آیتم تازهٔ عین ERF 375/376/377/380 | انجام شد |
| ۱۴۰۵/۰۹/۱۵ | Hark | s38 دستهٔ ۳: پرچم ترجمه_ماشینی mulhaq_c644 با ERF 493 چک شد (یک سطر AI غیرلازم حذف؛ پرچم درست است) | انجام شد |
| ۱۴۰۵/۰۹/۱۵ | Hark | s38 پایان: DUPLICATES_s38 (۶٫۰٪)، HANDOFF_PROMPT_s39، s38kit | انجام شد |
| ۱۴۰۵/۰۹/۱۵ | Hark | s39 b1: Q1 dua_sahifeh_7 merged into tg_MAFATIH10313_87 (owner-approved) | انجام شد |
| ۱۴۰۵/۰۹/۱۵ | Hark | s39 b2: Q2 dua_jome_mafatih verse translations = erfan book 131 p.18–23 word-for-word (fixed) | انجام شد |
| ۱۴۰۵/۰۹/۱۵ | Hark | s39 b3: Q3-1/3/7 dua_afzal_zikr ok, mulhaq_safe_thief ok (translation completed, tanzil Ansarian), amal_qiraat_sur_khas sec0 only | انجام شد |
| ۱۴۰۵/۰۹/۱۵ | Hark | s39 b4: Q3-8 ziyarat_wareth + Qummi commentary ERF 259 | انجام شد |
| ۱۴۰۵/۰۹/۱۵ | Hark | s39 b5: Q3-9 sah_ziyarat_kazim poem harakat fixed | انجام شد |
| ۱۴۰۵/۰۹/۱۵ | Hark | s39 b6: Q3-2 namaz_kazem rebuilt verbatim ERF 282–284 | انجام شد |
| ۱۴۰۵/۰۹/۱۵ | Hark | s39 b7: Q3-5 hajat prayer split from amal_salat_kusuf → new amal_erf430 (ERF 430) | انجام شد |
| ۱۴۰۵/۰۹/۱۵ | Hark | s39 b8: Q3-4 amal_010 source = ERF 799 (verbatim) | انجام شد |
| ۱۴۰۵/۰۹/۱۵ | Hark | s39 b9: ERF 382 → amal_erf382; adab_nawm_mulhaq 382–385 → ر.ک.; b559/awdha/b561 verified vs ERF 384/383/385 | انجام شد |
| ۱۴۰۵/۰۹/۱۵ | Hark | s39 end: DUPLICATES_s39, HANDOFF_PROMPT_s40, s39kit | انجام شد |
| ۱۴۰۵/۰۹/۱۵ | Hark | s40 Q1: mulhaq_b553 deleted (owner-approved الف) | انجام شد |
| ۱۴۰۵/۰۹/۱۵ | Hark | s40 Q2: amal_salat_kusuf deleted; new amal_erf431–434 verbatim ERF (owner-approved الف) | انجام شد |
| ۱۴۰۵/۰۹/۱۵ | Hark | s40 Q3: namaz_kazem renamed + moved to ziyarat/ائمه (owner-approved الف) | انجام شد |
| ۱۴۰۵/۰۹/۱۵ | Hark | s40: ziyarat_wareth = ERF 259 verbatim (from mutlaqa block); mutlaqa 26–49 → ر.ک. | انجام شد |
| ۱۴۰۵/۰۹/۱۵ | Hark | s40: mulhaq_ar_rizq old-print ERF 428–442 block → ر.ک. (standalone rule) | انجام شد |
| ۱۴۰۵/۰۹/۱۵ | Hark | s40: repost merge tg_MahdiMedia5_20055 → 38146 | انجام شد |
| ۱۴۰۵/۰۹/۱۵ | Hark | s40 end: DUPLICATES_s40, HANDOFF_PROMPT_s41, s40kit | انجام شد |

### آمار وضعیت (به‌روز در ۱۴۰۵/۰۹/۱۵)
| status | duas | amals | ziyarat | جمع |
|---|---|---|---|---|
| ok | 331 | 849 | 80 | 1260 |
| fixed | 73 | 124 | 30 | 227 |
| review | 0 | 0 | 0 | 0 |
| incomplete | 0 | 0 | 0 | 0 |
| no_source | 0 | 0 | 0 | 0 |
| pending | 0 | 0 | 0 | 0 |
| deleted | 220 | 260 | 23 | 503 |

منبع انتخاب‌شده: ERF ۶۴۹، TG1 ۴۳۹، TG2 ۳۸۴، Y13 ۱۰۱، SAH ۲۵، بدون منبع ۳۴۵. ستون translation: present ۱۵۸۲، AI ۱۰۱ (فیلد `ترجمه_ماشینی`)، fa_only ۲۶۰، needed (تک‌زبانه عربی) ۰.

### نحوه اجرای اسکریپت‌ها
```
pip install beautifulsoup4 lxml          # pdftotext (poppler) هم لازم است
cd tools/audit
python3 build_manifest.py                # manifest را از JSONها می‌سازد/به‌روز می‌کند (owner/notes حفظ می‌شود)
python3 fetch_sources.py all             # کش منابع؛ قابل ادامه است؛ برای اجرای کوتاه: --limit N
python3 match.py                         # تطبیق؛ ردیف‌های fixed و ردیف‌هایی که notes آن‌ها شامل manual است دست نمی‌خورند
```
- کش منابع (حدود ۲۰ مگابایت) در `docs/audit/cache/` است و **gitignore شده** (commit نمی‌شود؛ هر کس با `fetch_sources.py` دوباره می‌سازد). تلگرام: MAFATIH10313 کامل صفحه‌به‌صفحه با `?before=`، و MahdiMedia5 فقط صفحه‌های اطراف پست‌های لینک‌شده در اپ (کانال حدود ۴۸ هزار پست دارد).
- روش تطبیق: نرمال‌سازی (حذف اعراب/تطویل/نیم‌فاصله، ی/ک، أإآ→ا، ة→ه)، شینگل ۴کلمه‌ای، پیدا کردن متراکم‌ترین خوشه در هر منبع. `match_percent` = درصدی از متن منبعِ هم‌تراز که در اپ هست (ok ≥۹۵، incomplete ۵۰–۹۵، review کمتر از ۵۰ یا تطبیق ضعیف). اگر منبع لینک‌شده نزدیک به بهترین باشد ترجیح دارد؛ در notes «not the linked source» یعنی منبع دیگری بهتر بود.
- محدودیت‌ها: لایه متن PDF صحیفه حروف داخل لیگاتورها را جابه‌جا می‌کند (املهدویه، امحد)؛ برای SAH کلمات با حروف مرتب‌شده مقایسه می‌شوند (فقط برای تطبیق، نه برای کپی متن — برای انتقال متن از صحیفه باید متن را از نسخه دیگر یا OCR گرفت). اگر اپ فقط انتهای یک متن را نداشته باشد و منبع صفحه‌ای مشترک بین چند مورد باشد، ممکن است ok گزارش شود. ردیف‌های review و no_source بررسی دستی لازم دارند.

**قدم بعدی:** s41: owner Q (amal_adeya/nawafil vs amal_249), repost merge 1572/2749, final cluster check
- محدودیت‌های splice: فقط بین سطرهای منطبق درج می‌کند (انتهای گم‌شده و مقدمه بیش از ۳۰ کلمه را review می‌کند)؛ سطر فارسی را فقط وقتی درج می‌کند که بعد از عربیِ گم‌شده بیاید (وگرنه نسخه دیگر ترجمه است)؛ عربی بدون اعراب، سطرهای دارای عدد یا «:» و سطرهای فقط‌فارسی را اعمال نمی‌کند. کش منابع باید از قبل ساخته شده باشد (`fetch_sources.py`).
