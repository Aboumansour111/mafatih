import 'package:flutter/material.dart';

import '../main.dart';

class ThemeToggleButton extends StatelessWidget {
  final Color? iconColor;

  const ThemeToggleButton({super.key, this.iconColor});

  @override
  Widget build(BuildContext context) {
    final themeService = ThemeScope.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return IconButton(
      tooltip: isDark ? 'حالت روشن' : 'حالت تاریک',
      onPressed: () async {
        await themeService.toggleTheme();
      },
      icon: AnimatedSwitcher(
        duration: const Duration(milliseconds: 420),
        transitionBuilder: (child, animation) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutBack,
          );
          return RotationTransition(
            turns: Tween<double>(begin: 0.6, end: 1.0).animate(curved),
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.5, end: 1.0).animate(curved),
              child: FadeTransition(opacity: animation, child: child),
            ),
          );
        },
        child: Icon(
          isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
          key: ValueKey(isDark),
          size: 25,
          color: iconColor,
        ),
      ),
    );
  }
}
