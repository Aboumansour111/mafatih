import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../services/reader_settings_service.dart';

/// رنگ‌های صفحهٔ مطالعه برای هر حالت (روشن، کرم، شب)
class ReaderPalette {
  final bool isDark;
  final Color background;
  final Color ink;
  final Color translation;
  final Color muted;
  final Color gold;
  final Color primary;
  final Color noteBackground;
  final Color noteBorder;
  final Color noteText;
  final Color noteIcon;
  final List<Color> headerGradient;
  final Color sheet;

  /// کارت «برگهٔ کتاب» دور هر بخش؛ در حالت شب null است (متن روی زمینه).
  final Color? card;
  final Color? cardBorder;
  final Color? cardShadow;

  const ReaderPalette({
    required this.isDark,
    required this.background,
    required this.ink,
    required this.translation,
    required this.muted,
    required this.gold,
    required this.primary,
    required this.noteBackground,
    required this.noteBorder,
    required this.noteText,
    required this.noteIcon,
    required this.headerGradient,
    required this.sheet,
    this.card,
    this.cardBorder,
    this.cardShadow,
  });

  /// صفحهٔ یکپارچه و مینیمال (حالت‌های روشن و کرم)
  bool get continuous => !isDark;

  /// طلایی روی هدر سبز تیره؛ در حالت‌های روشن کمی روشن‌تر تا بدرخشد.
  Color get headerGold => isDark ? gold : const Color(0xffdcbc6a);

  static const Color brandTeal = Color(0xff00695c);

  static const ReaderPalette light = ReaderPalette(
    isDark: false,
    background: Color(0xfffcfbf8),
    ink: Color(0xff15211e),
    translation: Color(0xff4d5b57),
    muted: Color(0xff88928e),
    gold: Color(0xffa8842f),
    primary: Color(0xff0b6457),
    noteBackground: Color(0xffdcefe7),
    noteBorder: Color(0x990b6457),
    noteText: Color(0xff173d35),
    noteIcon: Color(0xff0b6457),
    headerGradient: [Color(0xff0f7364), Color(0xff073f38)],
    sheet: Color(0xffffffff),
  );

  static const ReaderPalette sepia = ReaderPalette(
    isDark: false,
    background: Color(0xfff8f2e6),
    ink: Color(0xff2a1f15),
    translation: Color(0xff665441),
    muted: Color(0xff978670),
    gold: Color(0xffa27b27),
    primary: Color(0xff0b6457),
    noteBackground: Color(0xfff3e3bd),
    noteBorder: Color(0x99a27b27),
    noteText: Color(0xff3d2f1a),
    noteIcon: Color(0xff8f6a1c),
    headerGradient: [Color(0xff0d6559), Color(0xff06352f)],
    sheet: Color(0xfffffaf1),
  );

  static const ReaderPalette night = ReaderPalette(
    isDark: true,
    background: Color(0xff0b1513),
    ink: Color(0xffeee4c8),
    translation: Color(0xffa9b9b3),
    muted: Color(0xff74877f),
    gold: Color(0xffd6b14e),
    primary: Color(0xff4db6ac),
    noteBackground: Color(0xff1d332b),
    noteBorder: Color(0x99d6b14e),
    noteText: Color(0xfff0e9d2),
    noteIcon: Color(0xffd6b14e),
    headerGradient: [Color(0xff10302a), Color(0xff07110f)],
    sheet: Color(0xff12211e),
  );

  static ReaderPalette resolve(ReaderThemeMode mode, Brightness appBrightness) {
    switch (mode) {
      case ReaderThemeMode.light:
        return light;
      case ReaderThemeMode.sepia:
        return sepia;
      case ReaderThemeMode.night:
        return night;
      case ReaderThemeMode.auto:
        return appBrightness == Brightness.dark ? night : sepia;
    }
  }
}

/// تبدیل ارقام لاتین به فارسی
String toPersianDigits(Object value) {
  const digits = ['۰', '۱', '۲', '۳', '۴', '۵', '۶', '۷', '۸', '۹'];
  return value.toString().replaceAllMapped(
    RegExp(r'[0-9]'),
    (m) => digits[int.parse(m[0]!)],
  );
}

/// ستارهٔ هشت‌پر کوچک (برای جداکننده‌ها)
class EightPointStar extends StatelessWidget {
  final double size;
  final Color color;
  final bool filled;

  const EightPointStar({
    super.key,
    required this.size,
    required this.color,
    this.filled = true,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _StarPainter(color, filled),
    );
  }
}

class _StarPainter extends CustomPainter {
  final Color color;
  final bool filled;

  _StarPainter(this.color, this.filled);

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    final paint = Paint()
      ..color = color
      ..style = filled ? PaintingStyle.fill : PaintingStyle.stroke
      ..strokeWidth = math.max(0.8, r * 0.09)
      ..isAntiAlias = true;
    // دو مربع چرخیده (خاتم)
    for (var k = 0; k < 2; k++) {
      final path = Path();
      for (var i = 0; i < 4; i++) {
        final a = (math.pi / 2) * i + (math.pi / 4) * k - math.pi / 4;
        final p = c + Offset(math.cos(a) * r, math.sin(a) * r);
        i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
      }
      path.close();
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _StarPainter old) =>
      old.color != color || old.filled != filled;
}

/// جداکنندهٔ میان بخش‌ها: نقطه — ستاره — نقطه
class SectionSeparator extends StatelessWidget {
  final Color color;

  const SectionSeparator({super.key, required this.color});

  @override
  Widget build(BuildContext context) {
    Widget dot() => Container(
      width: 3.5,
      height: 3.5,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.55),
        shape: BoxShape.circle,
      ),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 22),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          dot(),
          const SizedBox(width: 10),
          EightPointStar(size: 13, color: color),
          const SizedBox(width: 10),
          dot(),
        ],
      ),
    );
  }
}

/// خط نازک طلایی با لوزی کوچک در وسط (میان متن عربی و ترجمه)
class GoldHairline extends StatelessWidget {
  final Color color;
  final double width;

  const GoldHairline({super.key, required this.color, this.width = 140});

  @override
  Widget build(BuildContext context) {
    Widget line(bool reverse) => Expanded(
      child: Container(
        height: 0.8,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: reverse
                ? [color.withValues(alpha: 0.7), color.withValues(alpha: 0)]
                : [color.withValues(alpha: 0), color.withValues(alpha: 0.7)],
          ),
        ),
      ),
    );
    return Center(
      child: SizedBox(
        width: width,
        child: Row(
          children: [
            line(false),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 7),
              child: Transform.rotate(
                angle: math.pi / 4,
                child: Container(width: 5, height: 5, color: color),
              ),
            ),
            line(true),
          ],
        ),
      ),
    );
  }
}

/// شمارهٔ بخش در یک ستارهٔ هشت‌پر توخالی
class SectionNumberBadge extends StatelessWidget {
  final int number;
  final Color color;
  final String fontFamily;

  const SectionNumberBadge({
    super.key,
    required this.number,
    required this.color,
    required this.fontFamily,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 30,
      height: 30,
      child: Stack(
        alignment: Alignment.center,
        children: [
          EightPointStar(
            size: 28,
            color: color.withValues(alpha: 0.65),
            filled: false,
          ),
          Text(
            toPersianDigits(number),
            textDirection: TextDirection.rtl,
            style: TextStyle(
              fontFamily: fontFamily,
              fontSize: 10.5,
              height: 1,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

/// نقش گره (خطوط هندسی) و مدالیون مرکزی پشت عنوان هدر
class HeaderOrnamentPainter extends CustomPainter {
  final Color lineColor;
  final Color goldColor;
  final double medallionTop;
  final double medallionBottomInset;

  HeaderOrnamentPainter({
    required this.lineColor,
    required this.goldColor,
    this.medallionTop = 0,
    this.medallionBottomInset = 0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9
      ..isAntiAlias = true;

    // شبکهٔ گره: ستاره‌های هشت‌پر با اتصال
    const tile = 54.0;
    final r = tile * 0.34;
    for (var y = -tile / 2; y < size.height + tile; y += tile) {
      for (var x = -tile / 2; x < size.width + tile; x += tile) {
        final c = Offset(x, y);
        for (var k = 0; k < 2; k++) {
          final path = Path();
          for (var i = 0; i < 4; i++) {
            final a = (math.pi / 2) * i + (math.pi / 4) * k;
            final p = c + Offset(math.cos(a) * r, math.sin(a) * r);
            i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
          }
          path.close();
          canvas.drawPath(path, paint);
        }
        canvas.drawLine(c + Offset(r, 0), c + Offset(tile - r, 0), paint);
        canvas.drawLine(c + Offset(0, r), c + Offset(0, tile - r), paint);
      }
    }

    // مدالیون طلایی کم‌رنگ در مرکز
    final center = Offset(
      size.width / 2,
      (medallionTop + size.height - medallionBottomInset) / 2,
    );
    final gold = Paint()
      ..color = goldColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..isAntiAlias = true;
    for (final radius in [62.0, 76.0]) {
      final path = Path();
      for (var i = 0; i < 16; i++) {
        final rad = i.isEven ? radius : radius * 0.82;
        final a = (math.pi / 8) * i - math.pi / 2;
        final p = center + Offset(math.cos(a) * rad, math.sin(a) * rad);
        i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
      }
      path.close();
      canvas.drawPath(path, gold);
    }
    canvas.drawCircle(center, 48, gold);
  }

  @override
  bool shouldRepaint(covariant HeaderOrnamentPainter old) =>
      old.lineColor != lineColor ||
      old.goldColor != goldColor ||
      old.medallionTop != medallionTop ||
      old.medallionBottomInset != medallionBottomInset;
}

/// جداکنندهٔ مدرن صفحهٔ یکپارچه: خط مویی — شمارهٔ فراز — خط مویی
class ModernDivider extends StatelessWidget {
  final int? number;
  final Color line;
  final Color accent;
  final String fontFamily;
  final double topGap;

  const ModernDivider({
    super.key,
    required this.number,
    required this.line,
    required this.accent,
    required this.fontFamily,
    this.topGap = 30,
  });

  @override
  Widget build(BuildContext context) {
    Widget hair() => Expanded(child: Container(height: 1, color: line));
    return Padding(
      padding: EdgeInsets.only(top: topGap, bottom: 22),
      child: Row(
        children: [
          hair(),
          if (number != null)
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 12),
              constraints: const BoxConstraints(minWidth: 30),
              height: 26,
              padding: const EdgeInsets.symmetric(horizontal: 9),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Text(
                toPersianDigits(number!),
                textDirection: TextDirection.rtl,
                style: TextStyle(
                  fontFamily: fontFamily,
                  fontSize: 12,
                  height: 1,
                  fontWeight: FontWeight.w700,
                  color: accent,
                ),
              ),
            )
          else
            const SizedBox(width: 12),
          hair(),
        ],
      ),
    );
  }
}
