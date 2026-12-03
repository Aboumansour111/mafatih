import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/app_tokens.dart';
import '../theme/arabic_text.dart';
import '../widgets/islamic_pattern.dart';
import '../widgets/motion.dart';
import '../widgets/theme_toggle_button.dart';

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
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final primary = cs.primary;

    return Scaffold(
      appBar: AppBar(
        title: const Text('ذکرشمار'),
        centerTitle: true,
        actions: const [ThemeToggleButton(), SizedBox(width: 8)],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          child: Column(
            children: [
              // انتخاب ذکر
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  'انتخاب ذکر',
                  textDirection: TextDirection.rtl,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: cs.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 44,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  reverse: true,
                  itemCount: _presets.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final item = _presets[index];
                    final selected = item == _dhikr;
                    return ChoiceChip(
                      label: Text(
                        item.length > 28 ? '${item.substring(0, 26)}…' : item,
                        textDirection: TextDirection.rtl,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: selected
                              ? FontWeight.w800
                              : FontWeight.w600,
                          color: selected ? primary : cs.onSurface,
                        ),
                      ),
                      selected: selected,
                      onSelected: (_) async {
                        setState(() => _dhikr = item);
                        await _persist();
                      },
                      selectedColor: primary.withValues(alpha: 0.16),
                      backgroundColor: cs.surfaceContainerHighest.withValues(
                        alpha: isDark ? 0.4 : 0.7,
                      ),
                      side: BorderSide(
                        color: selected
                            ? primary.withValues(alpha: 0.45)
                            : cs.outline.withValues(alpha: 0.15),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 22),

              // کارت ذکر فعلی
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppRadii.xl - 4),
                  gradient: LinearGradient(
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                    colors: [
                      primary.withValues(alpha: isDark ? 0.22 : 0.11),
                      AppColors.gold.withValues(alpha: isDark ? 0.10 : 0.08),
                    ],
                  ),
                  border: Border.all(color: primary.withValues(alpha: 0.18)),
                ),
                child: AnimatedSize(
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
                        fontSize: 21,
                        height: 2.0,
                        fontWeight: FontWeight.w700,
                        color: cs.onSurface,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 30),

              // کانتر دایره‌ای
              GestureDetector(
                onTap: _tap,
                child: AnimatedBuilder(
                  animation: Listenable.merge([_pulse, _ripple]),
                  builder: (context, child) {
                    return Transform.scale(
                      scale: _pulse.value,
                      child: SizedBox(
                        width: 260,
                        height: 260,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            // موج لمس
                            if (_ripple.isAnimating)
                              Opacity(
                                opacity: (1 - _ripple.value) * 0.55,
                                child: Container(
                                  width: 196 + 64 * _ripple.value,
                                  height: 196 + 64 * _ripple.value,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: _completed
                                          ? AppColors.gold
                                          : primary,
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
                        width: 236,
                        height: 236,
                        child: TweenAnimationBuilder<double>(
                          tween: Tween<double>(end: _ringValue),
                          duration: AppMotion.slow,
                          curve: AppMotion.emphasized,
                          builder: (context, value, _) {
                            return CircularProgressIndicator(
                              value: value,
                              strokeWidth: 9,
                              strokeCap: StrokeCap.round,
                              backgroundColor: cs.outlineVariant.withValues(
                                alpha: 0.25,
                              ),
                              color: _completed ? AppColors.gold : primary,
                            );
                          },
                        ),
                      ),
                      AnimatedContainer(
                        duration: AppMotion.slow,
                        curve: AppMotion.smooth,
                        width: 196,
                        height: 196,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            begin: Alignment.topRight,
                            end: Alignment.bottomLeft,
                            colors: AppColors.heroGradient(primary, isDark),
                          ),
                          border: Border.all(
                            color: _completed
                                ? AppColors.goldSoft.withValues(alpha: 0.9)
                                : Colors.white.withValues(alpha: 0.12),
                            width: _completed ? 2 : 1,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: (_completed ? AppColors.gold : primary)
                                  .withValues(alpha: _completed ? 0.45 : 0.32),
                              blurRadius: _completed ? 36 : 28,
                              offset: const Offset(0, 12),
                            ),
                          ],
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
                                      '$_count',
                                      key: ValueKey<int>(_count),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 54,
                                        fontWeight: FontWeight.w900,
                                        height: 1.2,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'هدف: $_target',
                                    style: TextStyle(
                                      color: Colors.white.withValues(
                                        alpha: 0.85,
                                      ),
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  AnimatedSwitcher(
                                    duration: AppMotion.medium,
                                    child: Text(
                                      _completed
                                          ? 'تقبّل الله'
                                          : 'برای شمارش لمس کن',
                                      key: ValueKey<bool>(_completed),
                                      style: TextStyle(
                                        color: _completed
                                            ? AppColors.goldSoft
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
              const SizedBox(height: 28),

              // اهداف
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  'هدف شمارش',
                  textDirection: TextDirection.rtl,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: cs.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: _targets.map((t) {
                  final selected = t == _target;
                  return ChoiceChip(
                    label: Text(
                      '$t',
                      style: TextStyle(
                        fontWeight: selected
                            ? FontWeight.w800
                            : FontWeight.w600,
                        color: selected ? primary : cs.onSurface,
                      ),
                    ),
                    selected: selected,
                    onSelected: (_) async {
                      setState(() => _target = t);
                      await _persist();
                    },
                    selectedColor: primary.withValues(alpha: 0.16),
                    backgroundColor: cs.surfaceContainerHighest.withValues(
                      alpha: isDark ? 0.4 : 0.7,
                    ),
                    side: BorderSide(
                      color: selected
                          ? primary.withValues(alpha: 0.45)
                          : cs.outline.withValues(alpha: 0.15),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),

              // دکمه‌ها
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _count == 0 ? null : _reset,
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('بازنشانی'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _tap,
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('شمارش'),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
