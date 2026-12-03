import 'dart:math' as math;

import 'package:flutter/material.dart';

/// نقش هندسی اسلامی (ستاره هشت‌پر و شبکه ارتباطی) با شفافیت کم.
/// فقط با CustomPainter رسم می‌شود و هیچ تصویری لازم ندارد.
class IslamicPattern extends StatelessWidget {
  final Color color;
  final double opacity;
  final double tileSize;
  final double strokeWidth;

  const IslamicPattern({
    super.key,
    this.color = Colors.white,
    this.opacity = 0.08,
    this.tileSize = 46,
    this.strokeWidth = 1,
  });

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          painter: IslamicPatternPainter(
            color: color.withValues(alpha: opacity),
            tileSize: tileSize,
            strokeWidth: strokeWidth,
          ),
          size: Size.infinite,
        ),
      ),
    );
  }
}

class IslamicPatternPainter extends CustomPainter {
  final Color color;
  final double tileSize;
  final double strokeWidth;

  IslamicPatternPainter({
    required this.color,
    required this.tileSize,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..isAntiAlias = true;

    final r = tileSize * 0.36;
    final cols = (size.width / tileSize).ceil() + 1;
    final rows = (size.height / tileSize).ceil() + 1;

    for (var row = 0; row < rows; row++) {
      for (var col = 0; col < cols; col++) {
        final center = Offset(col * tileSize, row * tileSize);
        _drawStar(canvas, center, r, paint);
        _drawRosette(
          canvas,
          center + Offset(tileSize / 2, tileSize / 2),
          tileSize * 0.12,
          paint,
        );
      }
    }
  }

  /// ستاره هشت‌پر: دو مربع روی هم با زاویه ۴۵ درجه
  void _drawStar(Canvas canvas, Offset c, double r, Paint paint) {
    for (var k = 0; k < 2; k++) {
      final path = Path();
      for (var i = 0; i < 4; i++) {
        final a = (math.pi / 2) * i + (math.pi / 4) * k;
        final p = c + Offset(math.cos(a) * r, math.sin(a) * r);
        if (i == 0) {
          path.moveTo(p.dx, p.dy);
        } else {
          path.lineTo(p.dx, p.dy);
        }
      }
      path.close();
      canvas.drawPath(path, paint);
    }

    canvas.drawCircle(c, r * 0.34, paint);
  }

  /// لوزی کوچک بین ستاره‌ها
  void _drawRosette(Canvas canvas, Offset c, double r, Paint paint) {
    final path = Path()
      ..moveTo(c.dx, c.dy - r)
      ..lineTo(c.dx + r, c.dy)
      ..lineTo(c.dx, c.dy + r)
      ..lineTo(c.dx - r, c.dy)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant IslamicPatternPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.tileSize != tileSize ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}

/// تزئین کوچک: یک ستاره هشت‌پر تکی (برای کنار عنوان‌ها و جداکننده‌ها)
class OctagramMark extends StatelessWidget {
  final double size;
  final Color color;
  final bool filled;

  const OctagramMark({
    super.key,
    this.size = 14,
    required this.color,
    this.filled = true,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _OctagramPainter(color: color, filled: filled),
    );
  }
}

class _OctagramPainter extends CustomPainter {
  final Color color;
  final bool filled;

  _OctagramPainter({required this.color, required this.filled});

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final outer = size.shortestSide / 2;
    final inner = outer * 0.62;
    final path = Path();
    for (var i = 0; i < 16; i++) {
      final rad = i.isEven ? outer : inner;
      final a = (math.pi / 8) * i - math.pi / 2;
      final p = c + Offset(math.cos(a) * rad, math.sin(a) * rad);
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    path.close();
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = filled ? PaintingStyle.fill : PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..isAntiAlias = true,
    );
  }

  @override
  bool shouldRepaint(covariant _OctagramPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.filled != filled;
  }
}

/// جداکننده تزئینی: خط - ستاره - خط
class OrnamentDivider extends StatelessWidget {
  final Color color;
  final double width;

  const OrnamentDivider({super.key, required this.color, this.width = 120});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 1,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [color.withValues(alpha: 0), color],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: OctagramMark(size: 11, color: color),
          ),
          Expanded(
            child: Container(
              height: 1,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [color, color.withValues(alpha: 0)],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// نقش هندسی را روی یک هدر رنگی (با گوشه‌های گرد) می‌کشد.
class PatternOverlay extends StatelessWidget {
  final Widget child;
  final double radius;
  final double opacity;
  final Color color;

  const PatternOverlay({
    super.key,
    required this.child,
    this.radius = 28,
    this.opacity = 0.06,
    this.color = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        Positioned.fill(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(radius),
            child: ShaderMask(
              blendMode: BlendMode.dstIn,
              shaderCallback: (rect) {
                return const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Colors.white, Color(0x33ffffff), Colors.transparent],
                  stops: [0, 0.55, 1],
                ).createShader(rect);
              },
              child: IslamicPattern(
                color: color,
                opacity: opacity,
                tileSize: 42,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
