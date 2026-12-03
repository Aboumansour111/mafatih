import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../theme/app_tokens.dart';

class AppRoutes {
  /// انتقال نرم (محو + لغزش) هماهنگ با بقیه صفحات برنامه
  static Route<T> slide<T>(Widget page) {
    return PageRouteBuilder<T>(
      pageBuilder: (context, animation, secondaryAnimation) => page,

      transitionDuration: AppMotion.page,

      reverseTransitionDuration: const Duration(milliseconds: 260),

      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeSlideTransition(
          animation: animation,
          secondaryAnimation: secondaryAnimation,
          child: child,
        );
      },
    );
  }
}
