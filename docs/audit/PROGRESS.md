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

### آمار وضعیت (به‌روز در ۱۴۰۵/۰۹/۱۴)
| status | duas | amals | ziyarat | جمع |
|---|---|---|---|---|
| ok | 545 | 1109 | 101 | 1755 |
| fixed | 24 | 45 | 14 | 83 |
| review | 29 | 36 | 12 | 77 |
| incomplete | 0 | 0 | 0 | 0 |
| no_source | 22 | 21 | 2 | 45 |
| pending | 0 | 0 | 0 | 0 |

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

**قدم بعدی:** s12 گام ۲: ۲۵ ردیف no_source خارج از فهرست تصمیم (از dua_azkar_rajab_sahifa به بعد)
- محدودیت‌های splice: فقط بین سطرهای منطبق درج می‌کند (انتهای گم‌شده و مقدمه بیش از ۳۰ کلمه را review می‌کند)؛ سطر فارسی را فقط وقتی درج می‌کند که بعد از عربیِ گم‌شده بیاید (وگرنه نسخه دیگر ترجمه است)؛ عربی بدون اعراب، سطرهای دارای عدد یا «:» و سطرهای فقط‌فارسی را اعمال نمی‌کند. کش منابع باید از قبل ساخته شده باشد (`fetch_sources.py`).
