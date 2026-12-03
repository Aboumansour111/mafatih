import 'package:flutter/material.dart';

/// پالت مخصوص صفحات مطالعه (دعا، زیارت، اعمال، قرآن) در حالت روشن.
///
/// فقط در حالت روشن اعمال می‌شود؛ در حالت تاریک تم اصلی برنامه
/// بدون هیچ تغییری استفاده می‌شود.
class ReadingTheme {
  ReadingTheme._();

  // رنگ‌های پایه
  static const Color teal = Color(0xff0f5c52); // سبز فیروزه‌ای عمیق
  static const Color tealLight = Color(0xff1f7a6c);
  static const Color gold = Color(0xffb08a3e); // طلایی ملایم
  static const Color goldSoft = Color(0xffd9bf86);
  static const Color parchment = Color(0xfff6f1e6); // پس‌زمینه کاغذی
  static const Color card = Color(0xfffffdf8);
  static const Color arabicPanel = Color(0xfffaf4e6);
  static const Color ink = Color(0xff1c2724); // رنگ متن عربی
  static const Color inkSoft = Color(0xff52605b); // رنگ ترجمه
  static const Color line = Color(0xffe7ddc8);

  static bool isLight(BuildContext context) =>
      Theme.of(context).brightness == Brightness.light;

  /// اگر برنامه در حالت روشن است، [child] را با پالت مطالعه می‌پوشاند.
  static Widget apply(BuildContext context, Widget child) {
    final base = Theme.of(context);
    if (base.brightness == Brightness.dark) return child;
    return Theme(data: _light(base), child: child);
  }

  static ThemeData _light(ThemeData base) {
    final scheme = base.colorScheme.copyWith(
      primary: teal,
      onPrimary: Colors.white,
      secondary: tealLight,
      onSecondary: Colors.white,
      tertiary: gold,
      onTertiary: Colors.white,
      surface: card,
      onSurface: ink,
      onSurfaceVariant: inkSoft,
      surfaceContainerHighest: const Color(0xfff1eadb),
      outline: const Color(0xffc9b892),
      outlineVariant: line,
    );

    return base.copyWith(
      colorScheme: scheme,
      scaffoldBackgroundColor: parchment,
      cardColor: card,
      dividerColor: line,
      appBarTheme: base.appBarTheme.copyWith(
        backgroundColor: teal,
        foregroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        actionsIconTheme: const IconThemeData(color: Colors.white),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return Colors.white;
          return const Color(0xff9a8f7a);
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return teal;
          return const Color(0xffe9e1d0);
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return teal;
          return const Color(0xffcfc3a8);
        }),
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: teal,
        contentTextStyle: TextStyle(color: Colors.white),
      ),
    );
  }
}
