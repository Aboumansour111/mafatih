import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/app_tokens.dart';
import '../theme/arabic_text.dart';
import '../widgets/motion.dart';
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

  @override
  Widget build(BuildContext context) {
    final dark = Brand.isDark(context);
    final accent = Brand.accent(context);
    final gold = Brand.goldOf(context);
    final rounds = _target > 0 ? _count ~/ _target : 0;
    final remaining = _target > 0 ? _target - (_count % _target) : 0;

    return Scaffold(
      backgroundColor: Brand.background(context),
      appBar: const PremiumAppBar(
        title: 'ذکرشمار',
        subtitle: 'صلوات و اذکار را با شمارنده ثبت کنید',
        icon: Icons.fingerprint_rounded,
        actions: [ThemeGlassButton()],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
          0,
          22,
          0,
          28 + MediaQuery.paddingOf(context).bottom,
        ),
        child: Column(
          children: [
            // انتخاب ذکر
            const SectionLabel(title: 'انتخاب ذکر'),
            const SizedBox(height: 12),
            SizedBox(
              height: 44,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                reverse: true,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _presets.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final item = _presets[index];
                  final selected = item == _dhikr;
                  return PressableScale(
                    pressedScale: 0.94,
                    child: GestureDetector(
                      onTap: () async {
                        setState(() => _dhikr = item);
                        await _persist();
                      },
                      child: AnimatedContainer(
                        duration: AppMotion.medium,
                        curve: AppMotion.smooth,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(22),
                          gradient: selected
                              ? LinearGradient(
                                  begin: Alignment.topRight,
                                  end: Alignment.bottomLeft,
                                  colors: dark
                                      ? const [
                                          Color(0xff16705f),
                                          Color(0xff0c4a40),
                                        ]
                                      : const [Brand.tealBright, Brand.teal],
                                )
                              : null,
                          color: selected ? null : Brand.card(context),
                          border: Border.all(
                            color: selected
                                ? Brand.gold.withValues(alpha: 0.7)
                                : Brand.hairline(context),
                          ),
                        ),
                        child: Text(
                          item.length > 28
                              ? '${item.substring(0, 26)}…'
                              : item,
                          textDirection: TextDirection.rtl,
                          style: TextStyle(
                            fontSize: 12.5,
                            height: 1.4,
                            fontWeight: selected
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: selected
                                ? Colors.white
                                : Brand.text(context),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 20),

            // کارت ذکر فعلی
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SurfaceCard(
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 16),
                child: Column(
                  children: [
                    OrnamentDivider(
                      color: gold.withValues(alpha: 0.7),
                      width: 120,
                    ),
                    const SizedBox(height: 6),
                    AnimatedSize(
                      duration: AppMotion.medium,
                      curve: AppMotion.emphasized,
                      alignment: Alignment.topCenter,
                      child: SmoothSwitcher(
                        child: Text(
                          _dhikr,
                          key: ValueKey<String>(_dhikr),
                          textDirection: TextDirection.rtl,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: arabicFontOf(context),
                            fontSize: 22,
                            height: 2.0,
                            fontWeight: FontWeight.w700,
                            color: Brand.text(context),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 26),

            // کانتر دایره‌ای
            GestureDetector(
              onTap: _tap,
              child: AnimatedBuilder(
                animation: Listenable.merge([_pulse, _ripple]),
                builder: (context, child) {
                  return Transform.scale(
                    scale: _pulse.value,
                    child: SizedBox(
                      width: 280,
                      height: 280,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // موج لمس
                          if (_ripple.isAnimating)
                            Opacity(
                              opacity: (1 - _ripple.value) * 0.55,
                              child: Container(
                                width: 206 + 70 * _ripple.value,
                                height: 206 + 70 * _ripple.value,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: _completed ? Brand.gold : accent,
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
                      width: 262,
                      height: 262,
                      child: TweenAnimationBuilder<double>(
                        tween: Tween<double>(end: _ringValue),
                        duration: AppMotion.slow,
                        curve: AppMotion.emphasized,
                        builder: (context, value, _) {
                          return CustomPaint(
                            painter: _CounterRingPainter(
                              progress: value,
                              track: Brand.hairline(context).withValues(
                                alpha: dark ? 0.14 : 0.10,
                              ),
                              tick: gold.withValues(alpha: 0.35),
                              start: _completed ? Brand.goldLight : accent,
                              end: Brand.gold,
                            ),
                          );
                        },
                      ),
                    ),
                    AnimatedContainer(
                      duration: AppMotion.slow,
                      curve: AppMotion.smooth,
                      width: 200,
                      height: 200,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          begin: Alignment.topRight,
                          end: Alignment.bottomLeft,
                          colors: Brand.hero(context),
                        ),
                        border: Border.all(
                          color: _completed
                              ? Brand.goldLight
                              : Brand.gold.withValues(alpha: 0.55),
                          width: _completed ? 2.2 : 1.4,
                        ),
                        boxShadow: Brand.sh([
                          BoxShadow(
                            color: (_completed ? Brand.gold : Brand.tealDeep)
                                .withValues(alpha: _completed ? 0.45 : 0.35),
                            blurRadius: _completed ? 36 : 30,
                            offset: const Offset(0, 14),
                          ),
                        ]),
                      ),
                      child: ClipOval(
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            const Positioned.fill(
                              child: IslamicPattern(
                                opacity: 0.07,
                                tileSize: 38,
                              ),
                            ),
                            Positioned.fill(
                              child: Padding(
                                padding: const EdgeInsets.all(14),
                                child: CustomPaint(
                                  painter: RosettePainter(
                                    color: Brand.goldLight.withValues(
                                      alpha: 0.10,
                                    ),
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
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 58,
                                      fontWeight: FontWeight.w900,
                                      height: 1.25,
                                    ),
                                  ),
                                ),
                                Text(
                                  'هدف: ${faDigits(_target)}',
                                  textDirection: TextDirection.rtl,
                                  style: const TextStyle(
                                    color: Brand.goldLight,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                AnimatedSwitcher(
                                  duration: AppMotion.medium,
                                  child: Text(
                                    _completed
                                        ? 'تقبّل الله'
                                        : 'برای شمارش لمس کن',
                                    key: ValueKey<bool>(_completed),
                                    textDirection: TextDirection.rtl,
                                    style: TextStyle(
                                      color: _completed
                                          ? Brand.goldLight
                                          : Colors.white.withValues(
                                              alpha: 0.7,
                                            ),
                                      fontSize: 12,
                                      fontWeight: _completed
                                          ? FontWeight.w700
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
            const SizedBox(height: 18),

            // آمار کوتاه
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                textDirection: TextDirection.rtl,
                children: [
                  Expanded(
                    child: _StatTile(
                      label: 'دور کامل',
                      value: faDigits(rounds),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _StatTile(
                      label: 'باقی‌مانده',
                      value: faDigits(remaining),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 26),

            // اهداف
            const SectionLabel(title: 'هدف شمارش'),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: PillSelector<int>(
                value: _target,
                onChanged: (t) async {
                  setState(() => _target = t);
                  await _persist();
                },
                segments: [
                  for (final t in _targets)
                    PillSegment(value: t, label: faDigits(t)),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // دکمه‌ها
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                textDirection: TextDirection.rtl,
                children: [
                  Expanded(
                    flex: 3,
                    child: PressableScale(
                      child: Container(
                        height: 56,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          gradient: LinearGradient(
                            begin: Alignment.topRight,
                            end: Alignment.bottomLeft,
                            colors: dark
                                ? const [Color(0xff17786a), Color(0xff0c4a40)]
                                : const [Brand.tealBright, Brand.tealDeep],
                          ),
                          border: Border.all(
                            color: Brand.gold.withValues(alpha: 0.45),
                          ),
                          boxShadow: Brand.sh([
                            BoxShadow(
                              color: Brand.teal.withValues(alpha: 0.3),
                              blurRadius: 16,
                              offset: const Offset(0, 8),
                            ),
                          ]),
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(18),
                            onTap: _tap,
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              textDirection: TextDirection.rtl,
                              children: [
                                Icon(
                                  Icons.add_rounded,
                                  color: Colors.white,
                                  size: 22,
                                ),
                                SizedBox(width: 6),
                                Text(
                                  'شمارش',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: SizedBox(
                      height: 56,
                      child: OutlinedButton.icon(
                        onPressed: _count == 0 ? null : _reset,
                        icon: const Icon(Icons.refresh_rounded),
                        label: const Text('بازنشانی'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: accent,
                          backgroundColor: Brand.card(context),
                          side: BorderSide(color: Brand.hairline(context)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final String label;
  final String value;

  const _StatTile({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Brand.card(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Brand.hairline(context)),
      ),
      child: Row(
        textDirection: TextDirection.rtl,
        children: [
          OctagramMark(size: 10, color: Brand.goldOf(context)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              textDirection: TextDirection.rtl,
              style: TextStyle(
                color: Brand.textSoft(context),
                fontSize: 12.5,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: Brand.accent(context),
              fontSize: 17,
              fontWeight: FontWeight.w800,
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
