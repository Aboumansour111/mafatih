import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';
import 'islamic_pattern.dart';

/// حالت خالی/خطا با طراحی نرم و یک آیکون در قاب هندسی.
class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? message;
  final bool isError;

  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.isError = false,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tone = isError ? cs.error : cs.primary;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: AppMotion.slow,
          curve: AppMotion.emphasized,
          builder: (context, t, child) {
            return Opacity(
              opacity: t,
              child: Transform.translate(
                offset: Offset(0, 18 * (1 - t)),
                child: child,
              ),
            );
          },
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 112,
                height: 112,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    OctagramMark(
                      size: 112,
                      color: tone.withValues(alpha: 0.07),
                    ),
                    OctagramMark(
                      size: 112,
                      color: tone.withValues(alpha: 0.22),
                      filled: false,
                    ),
                    Icon(icon, size: 40, color: tone.withValues(alpha: 0.75)),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Text(
                title,
                textDirection: TextDirection.rtl,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: cs.onSurface,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  height: 1.7,
                ),
              ),
              if (message != null && message!.trim().isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  message!,
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: cs.onSurfaceVariant,
                    fontSize: 13,
                    height: 1.8,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// نشانگر بارگذاری ملایم
class SoftLoader extends StatelessWidget {
  const SoftLoader({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Center(
      child: SizedBox(
        width: 34,
        height: 34,
        child: CircularProgressIndicator(
          strokeWidth: 3,
          strokeCap: StrokeCap.round,
          color: cs.primary,
          backgroundColor: cs.primary.withValues(alpha: 0.10),
        ),
      ),
    );
  }
}
