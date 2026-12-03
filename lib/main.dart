import 'package:flutter/material.dart';

import 'screens/app_shell.dart';
import 'services/library_service.dart';
import 'services/theme_service.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // بارگذاری محتوا از همان لحظه شروع برنامه، در پس‌زمینه
  Library.load();
  runApp(const MafatihApp());
}

class MafatihApp extends StatefulWidget {
  const MafatihApp({super.key});

  @override
  State<MafatihApp> createState() => _MafatihAppState();
}

class _MafatihAppState extends State<MafatihApp> {
  late final ThemeService _themeService;

  @override
  void initState() {
    super.initState();

    _themeService = ThemeService();

    _themeService.addListener(_onThemeChanged);

    _themeService.loadTheme();
  }

  void _onThemeChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _themeService.removeListener(_onThemeChanged);
    _themeService.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ThemeScope(
      themeService: _themeService,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'مفاتیح یمانی',
        theme: AppTheme.light(_themeService.fontFamily),
        darkTheme: AppTheme.dark(_themeService.fontFamily),
        themeMode: _themeService.isDarkMode ? ThemeMode.dark : ThemeMode.light,
        // تغییر نرم و تدریجی بین تم روشن و تاریک
        themeAnimationDuration: const Duration(milliseconds: 450),
        themeAnimationCurve: Curves.easeInOutCubic,
        home: const AppShell(),
      ),
    );
  }
}

/// در دسترس قرار دادن ThemeService؛ با هر تغییر (تم، فونت برنامه، فونت عربی)
/// ویجت‌های وابسته دوباره ساخته می‌شوند.
class ThemeScope extends InheritedNotifier<ThemeService> {
  const ThemeScope({
    super.key,
    required ThemeService themeService,
    required super.child,
  }) : super(notifier: themeService);

  ThemeService get themeService => notifier!;

  static ThemeService of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<ThemeScope>();
    assert(scope != null, 'ThemeScope در بالای این Widget وجود ندارد.');
    return scope!.notifier!;
  }
}
