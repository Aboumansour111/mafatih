import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/app_fonts.dart';
import '../theme/app_tokens.dart';
import '../theme/arabic_text.dart';
import '../widgets/motion.dart';
import '../widgets/shell_kit.dart';
import '../widgets/ui_kit.dart';

class DhikrCounterScreen extends StatefulWidget {
  const DhikrCounterScreen({super.key});

  @override
  State<DhikrCounterScreen> createState() => _DhikrCounterScreenState();
}

class _DhikrCounterScreenState extends State<DhikrCounterScreen>
    with TickerProviderStateMixin {
  static const _prefsCountKey = 'dhikr_count';
  static const _prefsDhikrKey = 'dhikr_text';
  static const _prefsTargetKey = 'dhikr_target';

  static const List<String> _presets = [
    'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ وَلَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ الْعَلِيِّ الْعَظِيمِ اللَّهُمَّ صَلِّ عَلَىٰ مُحَمَّدٍ وَآلِ مُحَمَّدٍ الْأَئِمَّةِ وَالْمَهْدِيِّينَ وَسَلِّمْ تَسْلِيمًا',
    'اللَّهُمَّ صَلِّ عَلَىٰ مُحَمَّدٍ وَآلِ مُحَمَّدٍ',
    'سُبْحَانَ اللَّهِ',
    'الْحَمْدُ لِلَّهِ',
    'اللَّهُ أَكْبَرُ',
    'أَسْتَغْفِرُ اللَّهَ',
    'لَا إِلٰهَ إِلَّا اللَّهُ',
    'يَا عَلِيُّ',
    'حَسْبُنَا اللَّهُ وَنِعْمَ الْوَكِيلُ',
  ];

  static const List<int> _targets = [100, 40, 313, 1000];

  int _count = 0;
  int _target = 100;
  String _dhikr = _presets.first;
  late final AnimationController _pulse;
  late final AnimationController _ripple;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
      lowerBound: 0.9,
      upperBound: 1.1,
      value: 1.0,
    );
    _ripple = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );
    _load();
  }

  @override
  void dispose() {
    _pulse.dispose();
    _ripple.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _count = prefs.getInt(_prefsCountKey) ?? 0;
      _target = prefs.getInt(_prefsTargetKey) ?? 100;
      _dhikr = prefs.getString(_prefsDhikrKey) ?? _presets.first;
    });
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_prefsCountKey, _count);
    await prefs.setInt(_prefsTargetKey, _target);
    await prefs.setString(_prefsDhikrKey, _dhikr);
  }

  Future<void> _tap() async {
    HapticFeedback.lightImpact();
    setState(() => _count += 1);
    // فشردگی کوتاه و بازگشت فنری نرم + موج حلقه‌ای
    _pulse.value = 0.95;
    _pulse.animateTo(1.0, curve: Curves.elasticOut);
    _ripple.forward(from: 0);
    await _persist();
    if (_target > 0 && _count > 0 && _count % _target == 0) {
      HapticFeedback.mediumImpact();
    }
  }

  Future<void> _reset() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('بازنشانی شمارنده', textDirection: TextDirection.rtl),
        content: const Text(
          'شمارش فعلی پاک شود؟',
          textDirection: TextDirection.rtl,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('خیر'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('بله'),
          ),
        ],
      ),
    );
    if (ok == true) {
      setState(() => _count = 0);
      await _persist();
    }
  }

  bool get _completed => _target > 0 && _count > 0 && _count % _target == 0;

  double get _ringValue {
    if (_count == 0) return 0;
    return _progress == 0 ? 1 : _progress;
  }

  double get _progress {
    if (_target <= 0) return 0;
    return (_count % _target) / _target;
  }

  Future<void> _pickDhikr() async {
    final picked = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: _DhikrSheet(presets: _presets, current: _dhikr),
      ),
    );
    if (picked != null && picked != _dhikr) {
      HapticFeedback.selectionClick();
      setState(() => _dhikr = picked);
      await _persist();
    }
  }

  @override
  Widget build(BuildContext context) {
    final dark = Brand.isDark(context);
    final rounds = _target > 0 ? _count ~/ _target : 0;
    final remaining = _target > 0 ? _target - (_count % _target) : 0;
    final mq = MediaQuery.of(context);
    final canPop = Navigator.of(context).canPop();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Scaffold(
          backgroundColor: Brand.ink,
          body: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: dark
                    ? const [Color(0xff0c2f29), Color(0xff071a17), Color(0xff040e0c)]
                    : const [Color(0xff11806f), Color(0xff0a5a4f), Color(0xff053a33)],
              ),
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                const Positioned.fill(
                  child: IslamicPattern(opacity: 0.05, tileSize: 44),
                ),
                // هاله نور پشت حلقه
                Positioned(
                  top: mq.size.height * 0.18,
                  left: -mq.size.width * 0.2,
                  right: -mq.size.width * 0.2,
                  height: mq.size.width * 1.2,
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            Brand.goldLight.withValues(alpha: dark ? 0.10 : 0.14),
                            Brand.goldLight.withValues(alpha: 0),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                LayoutBuilder(
                  builder: (context, c) {
                    final ring = math.min(
                      c.maxWidth * 0.80,
                      math.max(220.0, c.maxHeight * 0.40),
                    );
                    return SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: EdgeInsets.only(
                        top: mq.padding.top + 8,
                        bottom: bottomSpace(context),
                      ),
                      child: Column(
                        children: [
                          _header(canPop),
                          const SizedBox(height: 6),
                          _dhikrCard(),
                          const SizedBox(height: 10),
                          _counter(ring),
                          const SizedBox(height: 14),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 18),
                            child: Row(
                              children: [
                                _GlassStat(
                                  label: 'دور کامل',
                                  value: faDigits(rounds),
                                ),
                                const SizedBox(width: 10),
                                _GlassStat(
                                  label: 'باقی‌مانده',
                                  value: faDigits(remaining),
                                ),
                                const SizedBox(width: 10),
                                _GlassStat(
                                  label: 'مجموع',
                                  value: faDigits(_count),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 18),
                            child: _TargetSelector(
                              targets: _targets,
                              value: _target,
                              onChanged: (t) async {
                                HapticFeedback.selectionClick();
                                setState(() => _target = t);
                                await _persist();
                              },
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _header(bool canPop) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Row(
        children: [
          if (canPop) ...[
            GlassButton(
              tooltip: 'بازگشت',
              icon: Icons.arrow_back_rounded,
              onTap: () => Navigator.of(context).maybePop(),
              size: 44,
            ),
            const SizedBox(width: 12),
          ],
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'تسبیح دیجیتال',
                  style: TextStyle(
                    color: Brand.goldLight,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  'ذکرشمار',
                  style: TextStyle(
                    fontFamily: AppFonts.display,
                    color: Colors.white,
                    fontSize: 32,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          GlassButton(
            tooltip: 'بازنشانی',
            icon: Icons.restart_alt_rounded,
            onTap: _reset,
            size: 44,
          ),
          const SizedBox(width: 8),
          const ThemeGlassButton(),
        ],
      ),
    );
  }

  Widget _dhikrCard() {
    final long = _dhikr.length > 60;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: PressableScale(
        pressedScale: 0.98,
        child: GestureDetector(
          onTap: _pickDhikr,
          child: Container(
            padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              color: Colors.white.withValues(alpha: 0.08),
              border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: AnimatedSize(
                    duration: AppMotion.medium,
                    curve: AppMotion.emphasized,
                    alignment: Alignment.topCenter,
                    child: SmoothSwitcher(
                      child: Text(
                        _dhikr,
                        key: ValueKey<String>(_dhikr),
                        textAlign: TextAlign.center,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: arabicFontOf(context),
                          fontSize: long ? 16.5 : 22,
                          height: 1.9,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Brand.goldLight.withValues(alpha: 0.16),
                  ),
                  child: const Icon(
                    Icons.swap_vert_rounded,
                    size: 19,
                    color: Brand.goldLight,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _counter(double size) {
    final inner = size * 0.70;
    return Semantics(
      button: true,
      label: 'شمارش',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _tap,
        child: AnimatedBuilder(
          animation: Listenable.merge([_pulse, _ripple]),
          builder: (context, child) {
            return Transform.scale(
              scale: _pulse.value,
              child: SizedBox(
                width: size + 20,
                height: size + 20,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    if (_ripple.isAnimating)
                      Opacity(
                        opacity: (1 - _ripple.value) * 0.6,
                        child: Container(
                          width: inner + (size - inner + 30) * _ripple.value,
                          height: inner + (size - inner + 30) * _ripple.value,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Brand.goldLight,
                              width: 2,
                            ),
                          ),
                        ),
                      ),
                    child!,
                  ],
                ),
              ),
            );
          },
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: size,
                height: size,
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(end: _ringValue),
                  duration: AppMotion.slow,
                  curve: AppMotion.emphasized,
                  builder: (context, value, _) {
                    return CustomPaint(
                      painter: _CounterRingPainter(
                        progress: value,
                        track: Colors.white.withValues(alpha: 0.12),
                        tick: Brand.goldLight.withValues(alpha: 0.35),
                        start: Brand.goldLight,
                        end: const Color(0xfff5e3b5),
                      ),
                    );
                  },
                ),
              ),
              AnimatedContainer(
                duration: AppMotion.slow,
                curve: AppMotion.smooth,
                width: inner,
                height: inner,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    center: const Alignment(0.3, -0.4),
                    radius: 1.0,
                    colors: [
                      Colors.white.withValues(alpha: 0.20),
                      Colors.white.withValues(alpha: 0.05),
                    ],
                  ),
                  border: Border.all(
                    color: _completed
                        ? Brand.goldLight
                        : Colors.white.withValues(alpha: 0.25),
                    width: _completed ? 2.4 : 1.2,
                  ),
                  boxShadow: Brand.sh([
                    BoxShadow(
                      color: (_completed ? Brand.gold : Colors.black)
                          .withValues(alpha: _completed ? 0.45 : 0.25),
                      blurRadius: 40,
                      offset: const Offset(0, 18),
                    ),
                  ]),
                ),
                child: ClipOval(
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Positioned.fill(
                        child: Padding(
                          padding: EdgeInsets.all(inner * 0.08),
                          child: CustomPaint(
                            painter: RosettePainter(
                              color: Brand.goldLight.withValues(alpha: 0.10),
                            ),
                          ),
                        ),
                      ),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          AnimatedSwitcher(
                            duration:
                                AppMotion.fast +
                                const Duration(milliseconds: 60),
                            switchInCurve: AppMotion.emphasized,
                            switchOutCurve: Curves.easeIn,
                            transitionBuilder: (child, animation) {
                              final isIncoming =
                                  child.key == ValueKey<int>(_count);
                              final offset = Tween<Offset>(
                                begin: isIncoming
                                    ? const Offset(0, 0.45)
                                    : const Offset(0, -0.45),
                                end: Offset.zero,
                              ).animate(animation);
                              return ClipRect(
                                child: SlideTransition(
                                  position: offset,
                                  child: FadeTransition(
                                    opacity: animation,
                                    child: child,
                                  ),
                                ),
                              );
                            },
                            child: Text(
                              faDigits(_count),
                              key: ValueKey<int>(_count),
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: inner * 0.30,
                                fontWeight: FontWeight.w900,
                                height: 1.25,
                              ),
                            ),
                          ),
                          Text(
                            'از ${faDigits(_target)}',
                            style: const TextStyle(
                              color: Brand.goldLight,
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          AnimatedSwitcher(
                            duration: AppMotion.medium,
                            child: Text(
                              _completed ? 'تقبّل الله' : 'برای شمارش لمس کن',
                              key: ValueKey<bool>(_completed),
                              style: TextStyle(
                                color: _completed
                                    ? Brand.goldLight
                                    : Colors.white.withValues(alpha: 0.65),
                                fontSize: 12,
                                fontWeight: _completed
                                    ? FontWeight.w800
                                    : FontWeight.w400,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GlassStat extends StatelessWidget {
  final String label;
  final String value;
  const _GlassStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        height: 66,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: Colors.white.withValues(alpha: 0.08),
          border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w900,
                height: 1.3,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.65),
                fontSize: 11.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TargetSelector extends StatelessWidget {
  final List<int> targets;
  final int value;
  final ValueChanged<int> onChanged;

  const _TargetSelector({
    required this.targets,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final index = targets.indexOf(value);
    return Container(
      height: 52,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        color: Colors.black.withValues(alpha: 0.18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
      ),
      child: LayoutBuilder(
        builder: (context, c) {
          final w = (c.maxWidth - 0) / (targets.length + 1);
          return Stack(
            children: [
              if (index >= 0)
                AnimatedPositionedDirectional(
                  duration: const Duration(milliseconds: 360),
                  curve: Curves.easeOutCubic,
                  start: w * (index + 1),
                  top: 0,
                  bottom: 0,
                  width: w,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(22),
                      gradient: const LinearGradient(
                        colors: [Brand.goldLight, Brand.gold],
                      ),
                    ),
                  ),
                ),
              Row(
                children: [
                  SizedBox(
                    width: w,
                    child: Center(
                      child: Text(
                        'هدف',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.7),
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  for (final t in targets)
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => onChanged(t),
                      child: SizedBox(
                        width: w,
                        child: Center(
                          child: Text(
                            faDigits(t),
                            style: TextStyle(
                              color: t == value ? Brand.tealInk : Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                            ),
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

class _DhikrSheet extends StatelessWidget {
  final List<String> presets;
  final String current;
  const _DhikrSheet({required this.presets, required this.current});

  @override
  Widget build(BuildContext context) {
    final dark = Brand.isDark(context);
    return Container(
      margin: const EdgeInsets.fromLTRB(10, 0, 10, 10),
      padding: EdgeInsets.fromLTRB(
        16,
        10,
        16,
        16 + MediaQuery.paddingOf(context).bottom,
      ),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.8,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        color: dark ? Brand.darkCard : Brand.ivory,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 44,
              height: 5,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(3),
                color: Brand.textMuted(context).withValues(alpha: 0.4),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'انتخاب ذکر',
            style: TextStyle(
              color: Brand.text(context),
              fontWeight: FontWeight.w900,
              fontSize: 19,
            ),
          ),
          const SizedBox(height: 12),
          Flexible(
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: presets.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, i) {
                final p = presets[i];
                final sel = p == current;
                return Material(
                  color: sel
                      ? Brand.accent(context).withValues(alpha: 0.12)
                      : Brand.card(context),
                  borderRadius: BorderRadius.circular(18),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () => Navigator.pop(context, p),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              p,
                              style: TextStyle(
                                fontFamily: arabicFontOf(context),
                                color: Brand.text(context),
                                fontSize: 17,
                                height: 1.8,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          if (sel)
                            Icon(
                              Icons.check_circle_rounded,
                              color: Brand.accent(context),
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// حلقه پیشرفت با گرادیان و نشانه‌های ریز دور آن
class _CounterRingPainter extends CustomPainter {
  final double progress;
  final Color track;
  final Color tick;
  final Color start;
  final Color end;

  _CounterRingPainter({
    required this.progress,
    required this.track,
    required this.tick,
    required this.start,
    required this.end,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2 - 14;
    const stroke = 10.0;

    // نشانه‌ها
    final tp = Paint()
      ..color = tick
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 60; i++) {
      final a = (math.pi * 2 / 60) * i;
      final o = r + stroke / 2 + 5;
      final l = i % 5 == 0 ? 6.0 : 3.0;
      canvas.drawLine(
        c + Offset(math.cos(a), math.sin(a)) * o,
        c + Offset(math.cos(a), math.sin(a)) * (o + l),
        tp,
      );
    }

    // مسیر
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..color = track
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke,
    );

    if (progress <= 0) return;
    final rect = Rect.fromCircle(center: c, radius: r);
    final sweep = math.pi * 2 * progress.clamp(0.0, 1.0);
    canvas.drawArc(
      rect,
      -math.pi / 2,
      sweep,
      false,
      Paint()
        ..shader = SweepGradient(
          startAngle: 0,
          endAngle: math.pi * 2,
          colors: [start, end, start],
          transform: const GradientRotation(-math.pi / 2),
        ).createShader(rect)
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = stroke,
    );
  }

  @override
  bool shouldRepaint(covariant _CounterRingPainter old) =>
      old.progress != progress ||
      old.track != track ||
      old.start != start ||
      old.end != end ||
      old.tick != tick;
}
