import 'package:shared_preferences/shared_preferences.dart';

/// حالت‌های ظاهری صفحهٔ مطالعه
enum ReaderThemeMode { auto, light, sepia, night }

/// تنظیمات مشترک صفحهٔ مطالعهٔ دعا، زیارت و اعمال.
/// اندازهٔ فونت همچنان جداگانه در FontSizeService نگه داشته می‌شود.
class ReaderSettingsService {
  ReaderSettingsService._();

  static const String _themeKey = 'reader_theme';
  static const String _translationKey = 'reader_show_translation';
  static const String _lineHeightKey = 'reader_line_height';

  static const double defaultLineHeight = 2.2;
  static const List<double> lineHeights = [1.9, 2.2, 2.5];

  static Future<ReaderThemeMode> getTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final name = prefs.getString(_themeKey);
    return ReaderThemeMode.values.firstWhere(
      (m) => m.name == name,
      orElse: () => ReaderThemeMode.auto,
    );
  }

  static Future<void> setTheme(ReaderThemeMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeKey, mode.name);
  }

  static Future<bool> getShowTranslation() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_translationKey) ?? true;
  }

  static Future<void> setShowTranslation(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_translationKey, value);
  }

  static Future<double> getLineHeight() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getDouble(_lineHeightKey) ?? defaultLineHeight;
    return lineHeights.contains(value) ? value : defaultLineHeight;
  }

  static Future<void> setLineHeight(double value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_lineHeightKey, value);
  }
}
