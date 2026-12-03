import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'app_tokens.dart';

/// سیستم طراحی برنامه: تم روشن و تاریک با رنگ‌های اصلی قبلی (سبز فیروزه‌ای و کرم)
/// به‌همراه یک طلایی گرم و ملایم برای تأکیدهای کوچک.
class AppTheme {
  AppTheme._();

  static ThemeData light(String fontFamily) {
    final base = ColorScheme.fromSeed(
      seedColor: AppColors.teal,
      brightness: Brightness.light,
    );

    final colorScheme = base.copyWith(
      tertiary: AppColors.goldDark,
      onTertiary: Colors.white,
      tertiaryContainer: const Color(0xfff6ecd6),
      onTertiaryContainer: const Color(0xff4a3a14),
      surface: Colors.white,
      surfaceContainerLowest: Colors.white,
      surfaceContainerLow: const Color(0xfffdfbf7),
      surfaceContainer: const Color(0xfff7f4ee),
      surfaceContainerHigh: const Color(0xfff2efe8),
      surfaceContainerHighest: const Color(0xffece9e1),
    );

    return _build(
      colorScheme: colorScheme,
      fontFamily: fontFamily,
      scaffold: AppColors.cream,
      appBarBackground: AppColors.teal,
      appBarForeground: Colors.white,
      textPrimary: const Color(0xff1b2a27),
      textSecondary: const Color(0xff5b6b67),
    );
  }

  static ThemeData dark(String fontFamily) {
    const colorScheme = ColorScheme.dark(
      primary: AppColors.tealLight,
      onPrimary: Colors.white,
      primaryContainer: Color(0xff0f3d36),
      onPrimaryContainer: Color(0xffb2dfd8),
      secondary: AppColors.tealMid,
      onSecondary: Colors.white,
      tertiary: AppColors.goldSoft,
      onTertiary: Color(0xff2b220c),
      surface: AppColors.darkSurface,
      onSurface: AppColors.darkTextPrimary,
      onSurfaceVariant: AppColors.darkTextSecondary,
      surfaceContainerLowest: Color(0xff08120f),
      surfaceContainerLow: AppColors.darkSurfaceLow,
      surfaceContainer: Color(0xff152723),
      surfaceContainerHigh: Color(0xff182b27),
      surfaceContainerHighest: AppColors.darkSurfaceHigh,
      outline: Color(0xff557069),
      outlineVariant: Color(0xff2a403b),
      error: Color(0xffff7676),
      onError: Colors.white,
    );

    final theme = _build(
      colorScheme: colorScheme,
      fontFamily: fontFamily,
      scaffold: AppColors.darkBackground,
      appBarBackground: AppColors.darkSurfaceLow,
      appBarForeground: AppColors.darkTextPrimary,
      textPrimary: AppColors.darkTextPrimary,
      textSecondary: AppColors.darkTextSecondary,
    );

    return theme.copyWith(
      iconTheme: const IconThemeData(color: Color(0xffb8d5ce)),
      filledButtonTheme: FilledButtonThemeData(
        style: theme.filledButtonTheme.style?.copyWith(
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) {
              return AppColors.darkSurfaceHigh;
            }
            return const Color(0xff1e8277);
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) {
              return AppColors.darkTextMuted;
            }
            return Colors.white;
          }),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.tealLight;
          }
          return const Color(0xff78918a);
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.tealMid.withValues(alpha: 0.45);
          }
          return const Color(0xff1e322e);
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.tealMid.withValues(alpha: 0.6);
          }
          return const Color(0xff557069);
        }),
      ),
    );
  }

  static ThemeData _build({
    required ColorScheme colorScheme,
    required String fontFamily,
    required Color scaffold,
    required Color appBarBackground,
    required Color appBarForeground,
    required Color textPrimary,
    required Color textSecondary,
  }) {
    final isDark = colorScheme.brightness == Brightness.dark;

    final baseTypography = isDark
        ? Typography.material2021().white
        : Typography.material2021().black;

    final textTheme = baseTypography.apply(
      fontFamily: fontFamily,
      bodyColor: textPrimary,
      displayColor: textPrimary,
    );

    final cardRadius = BorderRadius.circular(AppRadii.lg);

    return ThemeData(
      useMaterial3: true,
      brightness: colorScheme.brightness,
      colorScheme: colorScheme,
      fontFamily: fontFamily,
      textTheme: textTheme,
      scaffoldBackgroundColor: scaffold,
      canvasColor: scaffold,
      cardColor: colorScheme.surface,
      dividerColor: colorScheme.primary.withValues(alpha: isDark ? 0.28 : 0.2),
      splashFactory: InkSparkle.splashFactory,
      visualDensity: VisualDensity.standard,

      // ------------------------------------------------------------
      // انتقال صفحات: محو شدن + لغزش نرم
      // ------------------------------------------------------------
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeSlidePageTransitionsBuilder(),
          TargetPlatform.fuchsia: FadeSlidePageTransitionsBuilder(),
          TargetPlatform.linux: FadeSlidePageTransitionsBuilder(),
          TargetPlatform.windows: FadeSlidePageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
        },
      ),

      appBarTheme: AppBarTheme(
        centerTitle: true,
        backgroundColor: appBarBackground,
        foregroundColor: appBarForeground,
        elevation: 0,
        scrolledUnderElevation: isDark ? 0 : 2,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.black.withValues(alpha: 0.18),
        titleTextStyle: TextStyle(
          fontFamily: fontFamily,
          color: appBarForeground,
          fontSize: 19,
          fontWeight: FontWeight.w800,
        ),
        iconTheme: IconThemeData(color: appBarForeground),
        actionsIconTheme: IconThemeData(color: appBarForeground),
      ),

      cardTheme: CardThemeData(
        color: colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: cardRadius,
          side: BorderSide(
            color: colorScheme.primary.withValues(alpha: isDark ? 0.14 : 0.07),
          ),
        ),
      ),

      listTileTheme: ListTileThemeData(
        tileColor: isDark ? colorScheme.surface : null,
        textColor: textPrimary,
        iconColor: colorScheme.primary,
        subtitleTextStyle: TextStyle(
          fontFamily: fontFamily,
          color: textSecondary,
          fontSize: 12.5,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
        ),
      ),

      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 50),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.sm + 2),
          ),
          textStyle: TextStyle(
            fontFamily: fontFamily,
            fontWeight: FontWeight.w700,
            fontSize: 15,
          ),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 50),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          side: BorderSide(color: colorScheme.primary.withValues(alpha: 0.35)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.sm + 2),
          ),
          textStyle: TextStyle(
            fontFamily: fontFamily,
            fontWeight: FontWeight.w700,
            fontSize: 15,
          ),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.sm),
          ),
          textStyle: TextStyle(
            fontFamily: fontFamily,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),

      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.sm),
          ),
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? colorScheme.surface : Colors.white,
        hintStyle: TextStyle(
          fontFamily: fontFamily,
          color: isDark ? AppColors.darkTextMuted : const Color(0xff8a9894),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
          borderSide: BorderSide(
            color: colorScheme.primary.withValues(alpha: isDark ? 0.16 : 0.10),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
          borderSide: BorderSide(color: colorScheme.primary, width: 1.4),
        ),
      ),

      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.sm),
        ),
        labelStyle: TextStyle(fontFamily: fontFamily),
        showCheckmark: false,
      ),

      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: colorScheme.primary,
        circularTrackColor: colorScheme.primary.withValues(alpha: 0.10),
      ),

      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        backgroundColor: isDark
            ? const Color(0xff1a302b)
            : const Color(0xff12332e),
        contentTextStyle: TextStyle(
          fontFamily: fontFamily,
          color: isDark ? AppColors.darkTextPrimary : Colors.white,
          fontSize: 14,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.sm),
        ),
        insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      ),

      dialogTheme: DialogThemeData(
        backgroundColor: colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.xl - 2),
        ),
        titleTextStyle: TextStyle(
          fontFamily: fontFamily,
          color: textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
        contentTextStyle: TextStyle(
          fontFamily: fontFamily,
          color: textSecondary,
          fontSize: 16,
        ),
      ),

      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadii.xl),
          ),
        ),
      ),

      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: isDark ? AppColors.tealMid : colorScheme.primary,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
        ),
      ),

      tooltipTheme: TooltipThemeData(
        textStyle: TextStyle(
          fontFamily: fontFamily,
          color: Colors.white,
          fontSize: 12,
        ),
        decoration: BoxDecoration(
          color: const Color(0xff12332e).withValues(alpha: 0.95),
          borderRadius: BorderRadius.circular(AppRadii.xs),
        ),
      ),

      scrollbarTheme: ScrollbarThemeData(
        radius: const Radius.circular(8),
        thickness: WidgetStateProperty.all(4),
        thumbColor: WidgetStateProperty.all(
          colorScheme.primary.withValues(alpha: 0.35),
        ),
      ),
    );
  }
}

/// انتقال صفحه با محو شدن و لغزش ملایم عمودی/افقی (مناسب RTL)
class FadeSlidePageTransitionsBuilder extends PageTransitionsBuilder {
  const FadeSlidePageTransitionsBuilder();

  @override
  Duration get transitionDuration => AppMotion.page;

  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 260);

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return FadeSlideTransition(
      animation: animation,
      secondaryAnimation: secondaryAnimation,
      child: child,
    );
  }
}

class FadeSlideTransition extends StatelessWidget {
  final Animation<double> animation;
  final Animation<double> secondaryAnimation;
  final Widget child;

  const FadeSlideTransition({
    super.key,
    required this.animation,
    required this.secondaryAnimation,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final curved = CurvedAnimation(
      parent: animation,
      curve: AppMotion.emphasized,
      reverseCurve: Curves.easeInCubic,
    );

    final secondaryCurved = CurvedAnimation(
      parent: secondaryAnimation,
      curve: AppMotion.smooth,
    );

    // صفحه زیرین هنگام باز شدن صفحه جدید کمی کوچک و کم‌رنگ می‌شود
    return FadeTransition(
      opacity: Tween<double>(begin: 1, end: 0.82).animate(secondaryCurved),
      child: ScaleTransition(
        scale: Tween<double>(begin: 1, end: 0.97).animate(secondaryCurved),
        child: FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(-0.06, 0.012),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        ),
      ),
    );
  }
}
