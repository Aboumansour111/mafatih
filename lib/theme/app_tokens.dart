import 'package:flutter/material.dart';

/// توکن‌های طراحی برنامه: رنگ، شعاع، فاصله، سایه و زمان‌بندی انیمیشن‌ها.
class AppColors {
  AppColors._();

  /// رنگ اصلی (سبز فیروزه‌ای) — همان رنگ قبلی برنامه
  static const Color teal = Color(0xff00695c);
  static const Color tealDeep = Color(0xff004d43);
  static const Color tealDarkest = Color(0xff003f38);
  static const Color tealLight = Color(0xff4db6ac);
  static const Color tealMid = Color(0xff26a69a);

  /// زمینه کرم روشن — همان رنگ قبلی
  static const Color cream = Color(0xfffaf6ef);
  static const Color creamDeep = Color(0xfff3ecdf);

  /// طلایی گرم و ملایم؛ فقط برای تأکیدهای کوچک
  static const Color gold = Color(0xffc9a45c);
  static const Color goldSoft = Color(0xffe3cc97);
  static const Color goldDark = Color(0xffa8843f);

  // حالت تاریک
  static const Color darkBackground = Color(0xff0a1614);
  static const Color darkSurface = Color(0xff12211e);
  static const Color darkSurfaceHigh = Color(0xff1a2e29);
  static const Color darkSurfaceLow = Color(0xff0e1c19);
  static const Color darkTextPrimary = Color(0xfff1f7f4);
  static const Color darkTextSecondary = Color(0xffc5d8d2);
  static const Color darkTextMuted = Color(0xff8aa39c);

  /// گرادیان اصلی هدرها
  static List<Color> heroGradient(Color primary, bool isDark) {
    return [
      (isDark
              ? Color.lerp(primary, const Color(0xff061814), 0.42)
              : Color.lerp(primary, Colors.white, 0.06)) ??
          primary,
      Color.lerp(
            primary,
            isDark ? const Color(0xff061814) : tealDarkest,
            isDark ? 0.78 : 0.58,
          ) ??
          primary,
    ];
  }

  /// طلایی متناسب با حالت روشن/تاریک
  static Color accent(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? goldSoft
        : goldDark;
  }
}

class AppRadii {
  AppRadii._();

  static const double xs = 10;
  static const double sm = 14;
  static const double md = 18;
  static const double lg = 22;
  static const double xl = 28;
  static const double xxl = 32;

  static BorderRadius get card => BorderRadius.circular(lg);
  static BorderRadius get hero => BorderRadius.circular(xl);
}

class AppSpacing {
  AppSpacing._();

  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 28;
}

class AppShadows {
  AppShadows._();

  /// سایه نرم و لایه‌ای برای کارت‌ها
  static List<BoxShadow> soft(BuildContext context, {double strength = 1}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = Theme.of(context).colorScheme.primary;

    if (isDark) {
      return [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.28 * strength),
          blurRadius: 18,
          offset: const Offset(0, 8),
        ),
      ];
    }

    return [
      BoxShadow(
        color: primary.withValues(alpha: 0.06 * strength),
        blurRadius: 24,
        offset: const Offset(0, 10),
      ),
      BoxShadow(
        color: Colors.black.withValues(alpha: 0.025 * strength),
        blurRadius: 4,
        offset: const Offset(0, 1),
      ),
    ];
  }

  static List<BoxShadow> glow(Color color, {double alpha = 0.28}) {
    return [
      BoxShadow(
        color: color.withValues(alpha: alpha),
        blurRadius: 26,
        offset: const Offset(0, 12),
      ),
    ];
  }
}

class AppMotion {
  AppMotion._();

  static const Duration fast = Duration(milliseconds: 160);
  static const Duration medium = Duration(milliseconds: 280);
  static const Duration slow = Duration(milliseconds: 420);
  static const Duration page = Duration(milliseconds: 340);

  static const Curve emphasized = Curves.easeOutCubic;
  static const Curve smooth = Curves.easeInOutCubic;
  static const Curve spring = Curves.easeOutBack;
}

/// دکوراسیون کارت نرم و کمی شیشه‌ای که در تمام برنامه استفاده می‌شود.
BoxDecoration softCardDecoration(
  BuildContext context, {
  double radius = AppRadii.lg,
  bool highlighted = false,
}) {
  final theme = Theme.of(context);
  final cs = theme.colorScheme;
  final isDark = theme.brightness == Brightness.dark;

  return BoxDecoration(
    borderRadius: BorderRadius.circular(radius),
    gradient: LinearGradient(
      begin: Alignment.topRight,
      end: Alignment.bottomLeft,
      colors: isDark
          ? [
              Color.lerp(AppColors.darkSurface, cs.primary, 0.05)!,
              AppColors.darkSurface,
            ]
          : [Colors.white, const Color(0xfffbfdfc)],
    ),
    border: Border.all(
      color: highlighted
          ? cs.primary.withValues(alpha: 0.45)
          : (isDark
                ? Colors.white.withValues(alpha: 0.06)
                : cs.primary.withValues(alpha: 0.07)),
      width: highlighted ? 1.4 : 1,
    ),
    boxShadow: AppShadows.soft(context),
  );
}
