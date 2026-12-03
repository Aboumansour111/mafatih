import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';
import 'islamic_pattern.dart';
import 'motion.dart';
import 'theme_toggle_button.dart';

export 'islamic_pattern.dart';

/// پالت هویت بصری صفحات برنامه (غیر از صفحات مطالعه):
/// سبز فیروزه‌ای عمیق + طلایی گرم، با زمینه عاجی در حالت روشن
/// و جوهری-فیروزه‌ای در حالت تاریک.
class Brand {
  Brand._();

  static const Color teal = Color(0xff0b6457);
  static const Color tealBright = Color(0xff13806f);
  static const Color tealDeep = Color(0xff074a40);
  static const Color tealInk = Color(0xff042d27);
  static const Color mint = Color(0xff63c7b6);

  static const Color gold = Color(0xffc9a45c);
  static const Color goldLight = Color(0xffe9d29e);
  static const Color goldDeep = Color(0xff9e7b36);

  static const Color ivory = Color(0xfff7f3ea);
  static const Color ivoryDeep = Color(0xffefe8da);

  static const Color ink = Color(0xff061210);
  static const Color inkSoft = Color(0xff0a1a17);
  static const Color darkCard = Color(0xff0f211d);
  static const Color darkCardHigh = Color(0xff152b26);

  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  /// رنگ زمینه صفحه
  static Color background(BuildContext context) =>
      isDark(context) ? ink : ivory;

  /// رنگ کارت‌ها
  static Color card(BuildContext context) =>
      isDark(context) ? darkCard : Colors.white;

  /// خط باریک دور کارت‌ها
  static Color hairline(BuildContext context) => isDark(context)
      ? goldLight.withValues(alpha: 0.09)
      : const Color(0xff0b6457).withValues(alpha: 0.08);

  static Color text(BuildContext context) =>
      isDark(context) ? const Color(0xfff2f6f3) : const Color(0xff15241f);

  static Color textSoft(BuildContext context) =>
      isDark(context) ? const Color(0xffa9bfb8) : const Color(0xff5d6d68);

  static Color textMuted(BuildContext context) =>
      isDark(context) ? const Color(0xff718a83) : const Color(0xff8d9a96);

  /// رنگ اصلی آیکون‌ها و تأکیدها
  static Color accent(BuildContext context) => isDark(context) ? mint : teal;

  /// طلایی خوانا متناسب با حالت
  static Color goldOf(BuildContext context) =>
      isDark(context) ? goldLight : goldDeep;

  /// گرادیان هدرها
  static List<Color> hero(BuildContext context) => isDark(context)
      ? const [Color(0xff0e4c42), Color(0xff08332d), Color(0xff051f1b)]
      : const [Color(0xff128070), Color(0xff0b6457), Color(0xff06433a)];

  /// فقط برای رندر تصاویر آزمایشی (رندرگر تست سایه را بدون محوشدگی می‌کشد)
  static bool flatShadows = false;

  static List<BoxShadow>? sh(List<BoxShadow>? shadows) =>
      flatShadows ? null : shadows;

  static List<BoxShadow> cardShadow(BuildContext context, {double k = 1}) {
    if (flatShadows) return const [];
    if (isDark(context)) {
      return [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.35 * k),
          blurRadius: 22,
          offset: const Offset(0, 10),
        ),
      ];
    }
    return [
      BoxShadow(
        color: const Color(0xff0b4a40).withValues(alpha: 0.07 * k),
        blurRadius: 26,
        offset: const Offset(0, 12),
      ),
      BoxShadow(
        color: const Color(0xff0b4a40).withValues(alpha: 0.04 * k),
        blurRadius: 3,
        offset: const Offset(0, 1),
      ),
    ];
  }
}

/// ارقام فارسی
String faDigits(Object value) {
  const fa = ['۰', '۱', '۲', '۳', '۴', '۵', '۶', '۷', '۸', '۹'];
  return value.toString().replaceAllMapped(
    RegExp(r'[0-9]'),
    (m) => fa[int.parse(m.group(0)!)],
  );
}

/// تاریخ شمسی امروز به‌صورت «پنج‌شنبه ۱۲ آذر ۱۴۰۵»
String persianDateLabel(DateTime d) {
  const gdm = [0, 31, 59, 90, 120, 151, 181, 212, 243, 273, 304, 334];
  final gy = d.year, gm = d.month, gd = d.day;
  final gy2 = gm > 2 ? gy + 1 : gy;
  var days = 355666 +
      365 * gy +
      ((gy2 + 3) ~/ 4) -
      ((gy2 + 99) ~/ 100) +
      ((gy2 + 399) ~/ 400) +
      gd +
      gdm[gm - 1];
  var jy = -1595 + 33 * (days ~/ 12053);
  days %= 12053;
  jy += 4 * (days ~/ 1461);
  days %= 1461;
  if (days > 365) {
    jy += (days - 1) ~/ 365;
    days = (days - 1) % 365;
  }
  int jm, jd;
  if (days < 186) {
    jm = 1 + days ~/ 31;
    jd = 1 + days % 31;
  } else {
    jm = 7 + (days - 186) ~/ 30;
    jd = 1 + (days - 186) % 30;
  }
  const months = [
    'فروردین',
    'اردیبهشت',
    'خرداد',
    'تیر',
    'مرداد',
    'شهریور',
    'مهر',
    'آبان',
    'آذر',
    'دی',
    'بهمن',
    'اسفند',
  ];
  const weekdays = [
    'دوشنبه',
    'سه‌شنبه',
    'چهارشنبه',
    'پنج‌شنبه',
    'جمعه',
    'شنبه',
    'یکشنبه',
  ];
  return '${weekdays[d.weekday - 1]} ${faDigits(jd)} ${months[jm - 1]} ${faDigits(jy)}';
}

// =============================================================
// زمینه صفحه
// =============================================================
class Backdrop extends StatelessWidget {
  final Widget child;

  const Backdrop({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final dark = Brand.isDark(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: dark
              ? const [Color(0xff071815), Brand.ink]
              : const [Color(0xfff4efe4), Brand.ivory],
        ),
      ),
      child: child,
    );
  }
}

// =============================================================
// پنل گرادیانی با نقش هندسی و ستاره بزرگ تزئینی
// =============================================================
class HeroPanel extends StatelessWidget {
  final Widget child;
  final BorderRadius borderRadius;
  final double ornamentSize;
  final Alignment ornamentAlignment;
  final bool showGoldEdge;

  const HeroPanel({
    super.key,
    required this.child,
    this.borderRadius = const BorderRadius.vertical(
      bottom: Radius.circular(32),
    ),
    this.ornamentSize = 220,
    this.ornamentAlignment = const Alignment(-1.25, -0.2),
    this.showGoldEdge = true,
  });

  @override
  Widget build(BuildContext context) {
    final dark = Brand.isDark(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: Brand.sh([
          BoxShadow(
            color: (dark ? Colors.black : Brand.tealDeep).withValues(
              alpha: dark ? 0.45 : 0.16,
            ),
            blurRadius: 36,
            offset: const Offset(0, 16),
          ),
        ]),
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: Brand.hero(context),
              stops: const [0, 0.5, 1],
            ),
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: ShaderMask(
                  blendMode: BlendMode.dstIn,
                  shaderCallback: (rect) => const LinearGradient(
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                    colors: [Colors.white, Color(0x55ffffff), Colors.transparent],
                    stops: [0, 0.5, 1],
                  ).createShader(rect),
                  child: const IslamicPattern(opacity: 0.075, tileSize: 46),
                ),
              ),
              // نور نرم گوشه
              Positioned(
                right: -80,
                top: -110,
                child: IgnorePointer(
                  child: Container(
                    width: 280,
                    height: 280,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          Colors.white.withValues(alpha: dark ? 0.08 : 0.14),
                          Colors.white.withValues(alpha: 0),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              // ستاره هشت‌پر بزرگ طلایی
              if (ornamentSize > 0)
                Positioned.fill(
                  child: IgnorePointer(
                    child: Align(
                      alignment: ornamentAlignment,
                      child: SizedBox.square(
                        dimension: ornamentSize,
                        child: CustomPaint(
                          painter: RosettePainter(
                            color: Brand.goldLight.withValues(alpha: 0.12),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              if (showGoldEdge)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Container(
                    height: 2,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Brand.gold.withValues(alpha: 0),
                          Brand.gold.withValues(alpha: 0.75),
                          Brand.gold.withValues(alpha: 0),
                        ],
                      ),
                    ),
                  ),
                ),
              child,
            ],
          ),
        ),
      ),
    );
  }
}

/// ستاره هشت‌پر خطی تودرتو (روزت) برای تزئین هدرها
class RosettePainter extends CustomPainter {
  final Color color;

  RosettePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..isAntiAlias = true;

    for (final f in [1.0, 0.78]) {
      for (var k = 0; k < 2; k++) {
        final path = Path();
        for (var i = 0; i < 4; i++) {
          final a = (math.pi / 2) * i + (math.pi / 4) * k;
          final pt = c + Offset(math.cos(a), math.sin(a)) * r * f;
          i == 0 ? path.moveTo(pt.dx, pt.dy) : path.lineTo(pt.dx, pt.dy);
        }
        path.close();
        canvas.drawPath(path, p);
      }
    }
    canvas.drawCircle(c, r * 0.5, p);
    canvas.drawCircle(c, r * 0.34, p);
    for (var i = 0; i < 16; i++) {
      final a = (math.pi / 8) * i;
      canvas.drawLine(
        c + Offset(math.cos(a), math.sin(a)) * r * 0.34,
        c + Offset(math.cos(a), math.sin(a)) * r * 0.5,
        p,
      );
    }
  }

  @override
  bool shouldRepaint(covariant RosettePainter old) => old.color != color;
}

// =============================================================
// دکمه شیشه‌ای روی هدر
// =============================================================
class GlassButton extends StatelessWidget {
  final IconData? icon;
  final Widget? child;
  final VoidCallback? onTap;
  final String? tooltip;
  final double size;

  const GlassButton({
    super.key,
    this.icon,
    this.child,
    this.onTap,
    this.tooltip,
    this.size = 44,
  });

  @override
  Widget build(BuildContext context) {
    Widget content = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(size * 0.34),
        border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
      ),
      child: child ??
          Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(size * 0.34),
              onTap: onTap,
              child: Icon(icon, color: Colors.white, size: 22),
            ),
          ),
    );
    if (tooltip != null) {
      content = Tooltip(message: tooltip!, child: content);
    }
    return PressableScale(pressedScale: 0.9, child: content);
  }
}

// =============================================================
// هدر صفحات داخلی
// =============================================================
class PremiumAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final String? subtitle;
  final IconData? icon;
  final VoidCallback? onBack;
  final bool showBack;
  final List<Widget> actions;
  final Widget? bottom;
  final double bottomHeight;

  const PremiumAppBar({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.onBack,
    this.showBack = true,
    this.actions = const [],
    this.bottom,
    this.bottomHeight = 0,
  });

  @override
  Size get preferredSize =>
      Size.fromHeight(60 + (subtitle != null ? 74 : 54) + bottomHeight);

  @override
  Widget build(BuildContext context) {
    final canPop = showBack && (onBack != null || Navigator.canPop(context));

    return HeroPanel(
      ornamentSize: 190,
      ornamentAlignment: const Alignment(-1.18, 0.9),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 48,
                child: Row(
                  textDirection: TextDirection.rtl,
                  children: [
                    if (canPop)
                      GlassButton(
                        icon: Icons.arrow_forward_rounded,
                        tooltip: 'بازگشت',
                        onTap: onBack ?? () => Navigator.of(context).maybePop(),
                      ),
                    const Spacer(),
                    for (var i = 0; i < actions.length; i++) ...[
                      if (i > 0) const SizedBox(width: 8),
                      actions[i],
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Row(
                textDirection: TextDirection.rtl,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  if (icon != null) ...[
                    Container(
                      width: 4,
                      height: subtitle != null ? 46 : 28,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(4),
                        gradient: const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Brand.goldLight, Brand.gold],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          textDirection: TextDirection.rtl,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            height: 1.4,
                          ),
                        ),
                        if (subtitle != null)
                          Text(
                            subtitle!,
                            textDirection: TextDirection.rtl,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.74),
                              fontSize: 13,
                              height: 1.7,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              if (bottom != null) ...[const Spacer(), bottom!],
            ],
          ),
        ),
      ),
    );
  }
}

// =============================================================
// عنوان بخش: ستاره طلایی + عنوان + خط محو
// =============================================================
class SectionLabel extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final EdgeInsetsGeometry padding;

  const SectionLabel({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
    this.padding = const EdgeInsets.symmetric(horizontal: 20),
  });

  @override
  Widget build(BuildContext context) {
    final gold = Brand.goldOf(context);
    return Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Row(
            textDirection: TextDirection.rtl,
            children: [
              OctagramMark(size: 13, color: gold),
              const SizedBox(width: 9),
              Text(
                title,
                textDirection: TextDirection.rtl,
                style: TextStyle(
                  color: Brand.text(context),
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  height: 1.4,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  height: 1,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.centerRight,
                      end: Alignment.centerLeft,
                      colors: [
                        gold.withValues(alpha: 0.45),
                        gold.withValues(alpha: 0),
                      ],
                    ),
                  ),
                ),
              ),
              if (trailing != null) ...[const SizedBox(width: 10), trailing!],
            ],
          ),
          if (subtitle != null)
            Padding(
              padding: const EdgeInsets.only(right: 22, top: 2),
              child: Text(
                subtitle!,
                textDirection: TextDirection.rtl,
                style: TextStyle(
                  color: Brand.textSoft(context),
                  fontSize: 12.5,
                  height: 1.6,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// =============================================================
// کارت سطحی
// =============================================================
class SurfaceCard extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final double radius;
  final bool highlighted;
  final Gradient? gradient;
  final double pressedScale;

  const SurfaceCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(16),
    this.radius = 22,
    this.highlighted = false,
    this.gradient,
    this.pressedScale = 0.975,
  });

  @override
  Widget build(BuildContext context) {
    final dark = Brand.isDark(context);
    final br = BorderRadius.circular(radius);
    final box = AnimatedContainer(
      duration: AppMotion.medium,
      curve: AppMotion.smooth,
      decoration: BoxDecoration(
        borderRadius: br,
        gradient: gradient ??
            LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: dark
                  ? const [Brand.darkCardHigh, Brand.darkCard]
                  : const [Colors.white, Color(0xfffdfcf9)],
            ),
        border: Border.all(
          color: highlighted
              ? Brand.goldOf(context).withValues(alpha: 0.75)
              : Brand.hairline(context),
          width: highlighted ? 1.4 : 1,
        ),
        boxShadow: Brand.cardShadow(context),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: br,
          onTap: onTap,
          splashColor: Brand.accent(context).withValues(alpha: 0.08),
          highlightColor: Brand.accent(context).withValues(alpha: 0.04),
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
    if (onTap == null) return box;
    return PressableScale(pressedScale: pressedScale, child: box);
  }
}

// =============================================================
// مدال آیکون
// =============================================================
class IconMedallion extends StatelessWidget {
  final IconData icon;
  final double size;
  final bool filled;

  const IconMedallion({
    super.key,
    required this.icon,
    this.size = 50,
    this.filled = true,
  });

  @override
  Widget build(BuildContext context) {
    final dark = Brand.isDark(context);
    final r = BorderRadius.circular(size * 0.32);
    if (!filled) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          borderRadius: r,
          color: Brand.accent(context).withValues(alpha: dark ? 0.12 : 0.08),
          border: Border.all(
            color: Brand.accent(context).withValues(alpha: dark ? 0.18 : 0.10),
          ),
        ),
        child: Icon(icon, color: Brand.accent(context), size: size * 0.48),
      );
    }
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: r,
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: dark
              ? const [Color(0xff16705f), Color(0xff0a3f36)]
              : const [Brand.tealBright, Brand.tealDeep],
        ),
        boxShadow: Brand.sh([
          BoxShadow(
            color: Brand.teal.withValues(alpha: dark ? 0.22 : 0.20),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ]),
      ),
      child: Container(
        margin: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(size * 0.32 - 3),
          border: Border.all(color: Brand.goldLight.withValues(alpha: 0.38)),
        ),
        child: Icon(icon, color: Colors.white, size: size * 0.46),
      ),
    );
  }
}

// =============================================================
// نشان ستاره هشت‌پر با عدد
// =============================================================
class StarBadge extends StatelessWidget {
  final String label;
  final double size;
  final double fontSize;

  const StarBadge({
    super.key,
    required this.label,
    this.size = 50,
    this.fontSize = 15,
  });

  @override
  Widget build(BuildContext context) {
    final dark = Brand.isDark(context);
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: _StarBadgePainter(
          fill: Brand.accent(context).withValues(alpha: dark ? 0.14 : 0.08),
          stroke: Brand.goldOf(context).withValues(alpha: dark ? 0.75 : 0.8),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: Brand.accent(context),
              fontSize: fontSize,
              fontWeight: FontWeight.w800,
              height: 1.1,
            ),
          ),
        ),
      ),
    );
  }
}

class _StarBadgePainter extends CustomPainter {
  final Color fill;
  final Color stroke;

  _StarBadgePainter({required this.fill, required this.stroke});

  Path _star(Offset c, double r) {
    final path = Path();
    for (var i = 0; i < 16; i++) {
      final rad = i.isEven ? r : r * 0.8;
      final a = (math.pi / 8) * i - math.pi / 2;
      final p = c + Offset(math.cos(a), math.sin(a)) * rad;
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    return path..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2 - 1;
    final path = _star(c, r);
    canvas.drawPath(path, Paint()..color = fill);
    canvas.drawPath(
      path,
      Paint()
        ..color = stroke
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3
        ..strokeJoin = StrokeJoin.round
        ..isAntiAlias = true,
    );
    canvas.drawPath(
      _star(c, r * 0.8),
      Paint()
        ..color = stroke.withValues(alpha: stroke.a * 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8
        ..isAntiAlias = true,
    );
  }

  @override
  bool shouldRepaint(covariant _StarBadgePainter old) =>
      old.fill != fill || old.stroke != stroke;
}

// =============================================================
// حباب فلش
// =============================================================
class ChevronBubble extends StatelessWidget {
  final double size;

  const ChevronBubble({super.key, this.size = 32});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Brand.accent(context).withValues(alpha: 0.08),
      ),
      child: Icon(
        Icons.chevron_left_rounded,
        size: size * 0.66,
        color: Brand.accent(context),
      ),
    );
  }
}

// =============================================================
// انتخابگر کپسولی (Segmented)
// =============================================================
class PillSegment<T> {
  final T value;
  final String label;
  final IconData? icon;

  const PillSegment({required this.value, required this.label, this.icon});
}

class PillSelector<T> extends StatelessWidget {
  final List<PillSegment<T>> segments;
  final T value;
  final ValueChanged<T> onChanged;
  final double height;

  const PillSelector({
    super.key,
    required this.segments,
    required this.value,
    required this.onChanged,
    this.height = 48,
  });

  @override
  Widget build(BuildContext context) {
    final dark = Brand.isDark(context);
    final index = segments.indexWhere((s) => s.value == value);
    return Container(
      height: height,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: dark
            ? Colors.white.withValues(alpha: 0.05)
            : Brand.teal.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(height / 2),
        border: Border.all(color: Brand.hairline(context)),
      ),
      child: LayoutBuilder(
        builder: (context, c) {
          final w = c.maxWidth / segments.length;
          return Stack(
            children: [
              AnimatedPositioned(
                duration: AppMotion.medium,
                curve: AppMotion.emphasized,
                // راست‌به‌چپ: اولین گزینه سمت راست
                right: w * (index < 0 ? 0 : index),
                top: 0,
                bottom: 0,
                width: w,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(height / 2),
                    gradient: LinearGradient(
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                      colors: dark
                          ? const [Color(0xff16705f), Color(0xff0c4a40)]
                          : const [Brand.tealBright, Brand.teal],
                    ),
                    boxShadow: Brand.sh([
                      BoxShadow(
                        color: Brand.teal.withValues(alpha: 0.25),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ]),
                  ),
                ),
              ),
              Row(
                textDirection: TextDirection.rtl,
                children: [
                  for (final s in segments)
                    Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => onChanged(s.value),
                        child: Center(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            textDirection: TextDirection.rtl,
                            children: [
                              if (s.icon != null) ...[
                                Icon(
                                  s.icon,
                                  size: 17,
                                  color: s.value == value
                                      ? Colors.white
                                      : Brand.textSoft(context),
                                ),
                                const SizedBox(width: 6),
                              ],
                              Flexible(
                                child: AnimatedDefaultTextStyle(
                                  duration: AppMotion.fast,
                                  style: TextStyle(
                                    fontFamily: DefaultTextStyle.of(
                                      context,
                                    ).style.fontFamily,
                                    color: s.value == value
                                        ? Colors.white
                                        : Brand.textSoft(context),
                                    fontSize: 13,
                                    fontWeight: s.value == value
                                        ? FontWeight.w800
                                        : FontWeight.w600,
                                  ),
                                  child: Text(
                                    s.label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    textDirection: TextDirection.rtl,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

/// کپسول کوچک برچسب (مثلاً نوع محتوا)
class TagPill extends StatelessWidget {
  final String label;
  final Color? color;

  const TagPill({super.key, required this.label, this.color});

  @override
  Widget build(BuildContext context) {
    final c = color ?? Brand.goldOf(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.withValues(alpha: 0.22)),
      ),
      child: Text(
        label,
        textDirection: TextDirection.rtl,
        style: TextStyle(
          color: c,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          height: 1.6,
        ),
      ),
    );
  }
}

/// دکمه تغییر حالت روشن/تاریک روی هدر
class ThemeGlassButton extends StatelessWidget {
  const ThemeGlassButton({super.key});

  @override
  Widget build(BuildContext context) {
    return const GlassButton(
      child: Center(child: ThemeToggleButton(iconColor: Colors.white)),
    );
  }
}
