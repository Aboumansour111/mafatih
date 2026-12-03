import 'package:flutter/material.dart';

import '../services/library_service.dart';
import '../widgets/shell_kit.dart';
import '../widgets/ui_kit.dart';
import 'dhikr_counter_screen.dart';
import 'favorites_screen.dart';
import 'home_screen.dart';
import 'quran_screen.dart';
import 'search_screen.dart';

/// پوسته اصلی برنامه: پنج زبانه با نوار ناوبری شناور شیشه‌ای
class AppShell extends StatefulWidget {
  final int initialIndex;

  const AppShell({super.key, this.initialIndex = 0});

  static const int home = 0;
  static const int quran = 1;
  static const int search = 2;
  static const int favorites = 3;
  static const int dhikr = 4;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  late int _index = widget.initialIndex;
  late final Set<int> _visited = {widget.initialIndex};

  static const _items = [
    NavItem(Icons.home_outlined, Icons.home_rounded, 'خانه'),
    NavItem(Icons.menu_book_outlined, Icons.menu_book_rounded, 'قرآن'),
    NavItem(Icons.search_rounded, Icons.manage_search_rounded, 'جستجو'),
    NavItem(
      Icons.favorite_border_rounded,
      Icons.favorite_rounded,
      'علاقه‌مندی‌ها',
    ),
    NavItem(Icons.fingerprint_rounded, Icons.fingerprint_rounded, 'ذکرشمار'),
  ];

  void _goTo(int i) {
    if (i == _index) return;
    setState(() {
      _index = i;
      _visited.add(i);
    });
    AppEvents.bump();
  }

  Widget _tab(int i) {
    switch (i) {
      case AppShell.quran:
        return const QuranScreen();
      case AppShell.search:
        return const SearchScreen();
      case AppShell.favorites:
        return const FavoritesScreen();
      case AppShell.dhikr:
        return const DhikrCounterScreen();
      default:
        return const HomeScreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: PopScope(
        canPop: _index == AppShell.home,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _goTo(AppShell.home);
        },
        child: ShellScope(
          goTo: _goTo,
          index: _index,
          child: Scaffold(
            backgroundColor: Brand.background(context),
            extendBody: true,
            body: Stack(
              fit: StackFit.expand,
              children: [
                for (final i in _visited)
                  IgnorePointer(
                    key: ValueKey('tab$i'),
                    ignoring: i != _index,
                    child: AnimatedOpacity(
                      opacity: i == _index ? 1 : 0,
                      duration: const Duration(milliseconds: 240),
                      curve: Curves.easeOutCubic,
                      child: TickerMode(
                        enabled: i == _index,
                        child: ExcludeSemantics(
                          excluding: i != _index,
                          child: _tab(i),
                        ),
                      ),
                    ),
                  ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: FloatingNavBar(
                    items: _items,
                    index: _index,
                    onTap: _goTo,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
