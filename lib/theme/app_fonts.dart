/// فهرست فونت‌های همراه برنامه (همه به‌صورت فایل داخل برنامه و بدون نیاز به اینترنت).
class AppFontOption {
  final String name;
  final String family;
  final String description;

  const AppFontOption({
    required this.name,
    required this.family,
    required this.description,
  });
}

class AppFonts {
  AppFonts._();

  static const String defaultUi = 'Vazirmatn';

  /// فونت ویژه عنوان اصلی (فقط برای نام برنامه در هدر)
  static const String display = 'Lalezar';

  /// مقدار ویژه: متن عربی با همان فونت برنامه نمایش داده شود
  static const String sameAsUi = 'ui';

  static const String defaultArabic = 'NotoNaskhArabic';

  static const List<AppFontOption> uiFonts = [
    AppFontOption(
      name: 'وزیرمتن',
      family: 'Vazirmatn',
      description: 'مدرن و خوانا',
    ),
    AppFontOption(
      name: 'شبنم',
      family: 'Shabnam',
      description: 'نرم و دوستانه',
    ),
    AppFontOption(name: 'ساحل', family: 'Sahel', description: 'ساده و متعادل'),
    AppFontOption(
      name: 'صمیم',
      family: 'Samim',
      description: 'صمیمی و خوش‌خوان',
    ),
    AppFontOption(
      name: 'استعداد',
      family: 'Estedad',
      description: 'مدرن و رسمی',
    ),
    AppFontOption(
      name: 'نوتو کوفی',
      family: 'NotoKufiArabic',
      description: 'هندسی و امروزی',
    ),
  ];

  static const List<AppFontOption> arabicFonts = [
    AppFontOption(
      name: 'نوتو نسخ',
      family: 'NotoNaskhArabic',
      description: 'نسخ روان و خوانا',
    ),
    AppFontOption(
      name: 'امیری',
      family: 'Amiri',
      description: 'نسخ کلاسیک و سنتی',
    ),
    AppFontOption(
      name: 'شهرزاد',
      family: 'ScheherazadeNew',
      description: 'درشت با اعراب واضح',
    ),
    AppFontOption(
      name: 'همانند فونت برنامه',
      family: sameAsUi,
      description: 'استفاده از فونت انتخاب‌شده برنامه',
    ),
  ];

  static bool isValidUi(String family) =>
      uiFonts.any((f) => f.family == family);

  static bool isValidArabic(String family) =>
      arabicFonts.any((f) => f.family == family);
}
