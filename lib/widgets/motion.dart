import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';

/// محدوده‌ای که زمان ظاهر شدن یک فهرست را نگه می‌دارد تا انیمیشن ورود
/// فقط در لحظه باز شدن صفحه اجرا شود و هنگام اسکرول دوباره تکرار نشود.
class EntranceScope extends StatefulWidget {
  final Widget child;

  /// اگر کلید تغییر کند (مثلاً با عوض شدن زیردسته) انیمیشن دوباره اجرا می‌شود.
  final Object? resetKey;

  const EntranceScope({super.key, required this.child, this.resetKey});

  static _EntranceScopeState? _of(BuildContext context) {
    return context.findAncestorStateOfType<_EntranceScopeState>();
  }

  @override
  State<EntranceScope> createState() => _EntranceScopeState();
}

class _EntranceScopeState extends State<EntranceScope> {
  DateTime _start = DateTime.now();

  @override
  void didUpdateWidget(covariant EntranceScope oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.resetKey != widget.resetKey) {
      _start = DateTime.now();
    }
  }

  bool get isFresh =>
      DateTime.now().difference(_start) < const Duration(milliseconds: 900);

  @override
  Widget build(BuildContext context) => widget.child;
}

/// ظاهر شدن نرم و پلکانی (محو + لغزش به بالا) برای آیتم‌های فهرست و شبکه.
class StaggeredEntrance extends StatefulWidget {
  final int index;
  final Widget child;
  final Duration duration;
  final Duration step;
  final int maxStaggered;
  final Offset beginOffset;

  /// اگر false باشد فرزند بدون انیمیشن نمایش داده می‌شود
  final bool animate;

  const StaggeredEntrance({
    super.key,
    required this.index,
    required this.child,
    this.duration = const Duration(milliseconds: 460),
    this.step = const Duration(milliseconds: 55),
    this.maxStaggered = 10,
    this.beginOffset = const Offset(0, 0.14),
    this.animate = true,
  });

  @override
  State<StaggeredEntrance> createState() => _StaggeredEntranceState();
}

class _StaggeredEntranceState extends State<StaggeredEntrance>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;
  Animation<double>? _curve;

  @override
  void initState() {
    super.initState();

    final scope = EntranceScope._of(context);
    final shouldAnimate = widget.animate && (scope == null || scope.isFresh);

    if (!shouldAnimate) return;

    final controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    );
    _controller = controller;
    _curve = CurvedAnimation(parent: controller, curve: AppMotion.emphasized);

    final order = widget.index.clamp(0, widget.maxStaggered);
    final delay = widget.step * order;

    if (delay == Duration.zero) {
      controller.forward();
    } else {
      Future.delayed(delay, () {
        if (mounted) controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final curve = _curve;
    if (curve == null) return widget.child;

    return FadeTransition(
      opacity: curve,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: widget.beginOffset,
          end: Offset.zero,
        ).animate(curve),
        child: widget.child,
      ),
    );
  }
}

/// بازخورد لمسی نرم: کارت هنگام فشردن کمی کوچک می‌شود.
/// از Listener استفاده می‌کند تا با InkWell و onTap فرزند تداخلی نداشته باشد.
class PressableScale extends StatefulWidget {
  final Widget child;
  final double pressedScale;
  final bool enabled;

  const PressableScale({
    super.key,
    required this.child,
    this.pressedScale = 0.965,
    this.enabled = true,
  });

  @override
  State<PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<PressableScale> {
  bool _pressed = false;
  Offset? _downPosition;

  void _set(bool value) {
    if (!widget.enabled || _pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (event) {
        _downPosition = event.position;
        _set(true);
      },
      // اگر کاربر در حال اسکرول است، حالت فشرده لغو شود
      onPointerMove: (event) {
        final start = _downPosition;
        if (start != null && (event.position - start).distance > 10) {
          _set(false);
        }
      },
      onPointerUp: (_) => _set(false),
      onPointerCancel: (_) => _set(false),
      child: AnimatedScale(
        scale: _pressed ? widget.pressedScale : 1,
        duration: _pressed
            ? const Duration(milliseconds: 110)
            : const Duration(milliseconds: 260),
        curve: _pressed ? Curves.easeOut : Curves.easeOutBack,
        child: widget.child,
      ),
    );
  }
}

/// AnimatedSwitcher با محو شدن و لغزش ملایم؛ برای تغییر وضعیت‌ها.
class SmoothSwitcher extends StatelessWidget {
  final Widget child;
  final Duration duration;
  final Offset offset;

  const SmoothSwitcher({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 320),
    this.offset = const Offset(0, 0.03),
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: duration,
      switchInCurve: AppMotion.emphasized,
      switchOutCurve: Curves.easeInCubic,
      layoutBuilder: (currentChild, previousChildren) {
        return Stack(
          alignment: Alignment.topCenter,
          children: [...previousChildren, ?currentChild],
        );
      },
      transitionBuilder: (child, animation) {
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: offset,
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}
