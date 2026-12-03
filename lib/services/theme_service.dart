import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/app_fonts.dart';

class ThemeService extends ChangeNotifier {
  static const String _themeKey = 'dark_mode';
  static const String _fontKey = 'app_font';
  static const String _arabicFontKey = 'arabic_font';

  bool _isDarkMode = false;

  String _fontFamily = AppFonts.defaultUi;

  String _arabicFont = AppFonts.defaultArabic;

  bool get isDarkMode => _isDarkMode;

  /// فونت رابط کاربری و متن‌های فارسی
  String get fontFamily => _fontFamily;

  /// انتخاب ذخیره‌شده برای متن عربی (ممکن است «ui» باشد)
  String get arabicFontChoice => _arabicFont;

  /// خانواده فونتی که واقعاً برای متن عربی دعا/قرآن استفاده می‌شود
  String get arabicFontFamily =>
      _arabicFont == AppFonts.sameAsUi ? _fontFamily : _arabicFont;

  ThemeService();

  Future<void> loadTheme() async {
    final prefs = await SharedPreferences.getInstance();

    _isDarkMode = prefs.getBool(_themeKey) ?? false;

    final savedFont = prefs.getString(_fontKey) ?? AppFonts.defaultUi;
    _fontFamily = AppFonts.isValidUi(savedFont)
        ? savedFont
        : AppFonts.defaultUi;

    final savedArabic =
        prefs.getString(_arabicFontKey) ?? AppFonts.defaultArabic;
    _arabicFont = AppFonts.isValidArabic(savedArabic)
        ? savedArabic
        : AppFonts.defaultArabic;

    notifyListeners();
  }

  Future<void> toggleTheme() async {
    _isDarkMode = !_isDarkMode;

    notifyListeners();

    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool(_themeKey, _isDarkMode);
  }

  Future<void> setFont(String fontFamily) async {
    _fontFamily = fontFamily;

    notifyListeners();

    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(_fontKey, fontFamily);
  }

  Future<void> setArabicFont(String fontFamily) async {
    _arabicFont = fontFamily;

    notifyListeners();

    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(_arabicFontKey, fontFamily);
  }
}
