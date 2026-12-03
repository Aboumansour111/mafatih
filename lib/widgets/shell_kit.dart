import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_fonts.dart';
import '../theme/app_tokens.dart';
import 'favorite_button.dart';
import 'motion.dart';
import 'ui_kit.dart';

// =============================================================
// فضای رزروشده برای نوار ناوبری شناور
// =============================================================
class ShellScope extends InheritedWidget {
  final ValueChanged<int> goTo;
  final int index;

  const ShellScope({
    super.key,
    required this.goTo,
    required this.index,
    required super.child,
  });

  static ShellScope? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ShellScope>();

  static ShellScope? maybe(BuildContext context) =>
      context.getInheritedWidgetOfExactType<ShellScope>();

  @override
  bool updateShouldNotify(ShellScope old) => old.index != index;
}

/// ارتفاع نوار شناور (برای فاصله پایین فهرست‌ها)
const double kNavBarHeight = 66;

double bottomSpace(BuildContext context) {
  final pad = MediaQuery.paddingOf(context).bottom;
  return ShellScope.maybe(context) != null
      ? pad + kNavBarHeight + 34
      : pad + 28;
}

// =============================================================
// شیشه مات
// =============================================================
class Glass extends StatelessWidget {
  final Widget child;
  final BorderRadius radius;
  final double blur;
  final Color? tint;
  final Color? border;
  final EdgeInsetsGeometry? padding;

  const Glass({
    super.key,
    required this.child,
    this.radius = const BorderRadius.all(Radius.circular(24)),
    this.blur = 22,
    this.tint,
    this.border,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final dark = Brand.isDark(context);
    return ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: radius,
            color: tint ??
                (dark
                    ? const Color(0xff0d1f1b).withValues(alpha: 0.78)
                    : Colors.white.withValues(alpha: 0.80)),
            border: Border.all(
              color: border ??
                  (dark
                      ? Brand.goldLight.withValues(alpha: 0.14)
                      : Colors.white.withValues(alpha: 0.9)),
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

// =============================================================
// نوار ناوبری شناور قرصی
// =============================================================
class NavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  const NavItem(this.icon, this.activeIcon, this.label);
}

class FloatingNavBar extends StatelessWidget {
  final List<NavItem> items;
  final int index;
  final ValueChanged<int> onTap;

  const FloatingNavBar({
    super.key,
    required this.items,
    required this.index,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final dark = Brand.isDark(context);
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(14, 0, 14, bottom + 14),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(34),
          boxShadow: Brand.sh([
            BoxShadow(
              color: (dark ? Colors.black : Brand.tealDeep).withValues(
                alpha: dark ? 0.55 : 0.18,
              ),
              blurRadius: 30,
              offset: const Offset(0, 12),
            ),
          ]),
        ),
        child: Glass(
          radius: BorderRadius.circular(34),
          tint: dark
              ? const Color(0xff0c1d19).withValues(alpha: 0.86)
              : Colors.white.withValues(alpha: 0.86),
          border: dark
              ? Brand.goldLight.withValues(alpha: 0.16)
              : Brand.teal.withValues(alpha: 0.08),
          child: SizedBox(
            height: kNavBarHeight,
            child: LayoutBuilder(
              builder: (context, c) {
                const selFlex = 2.7;
                final unit = (c.maxWidth - 12) / (items.length - 1 + selFlex);
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Row(
                    children: [
                      for (var i = 0; i < items.length; i++)
                        _NavButton(
                          item: items[i],
                          selected: i == index,
                          width: i == index ? unit * selFlex : unit,
                          onTap: () {
                            if (i != index) HapticFeedback.selectionClick();
                            onTap(i);
                          },
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  final NavItem item;
  final bool selected;
  final double width;
  final VoidCallback onTap;

  const _NavButton({
    required this.item,
    required this.selected,
    required this.width,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final dark = Brand.isDark(context);
    final idle = dark ? const Color(0xff8fa9a1) : const Color(0xff6f807b);
    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 380),
          curve: Curves.easeOutCubic,
          width: width,
          height: kNavBarHeight,
          alignment: Alignment.center,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 380),
            curve: Curves.easeOutCubic,
            height: 48,
            margin: const EdgeInsets.symmetric(horizontal: 2),
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: selected
                  ? LinearGradient(
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                      colors: dark
                          ? const [Color(0xff1a8a77), Color(0xff0d5247)]
                          : const [Brand.tealBright, Brand.tealDeep],
                    )
                  : null,
              boxShadow: selected
                  ? Brand.sh([
                      BoxShadow(
                        color: Brand.teal.withValues(alpha: dark ? 0.5 : 0.35),
                        blurRadius: 14,
                        offset: const Offset(0, 6),
                      ),
                    ])
                  : null,
            ),
            child: ClipRect(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    selected ? item.activeIcon : item.icon,
                    size: 23,
                    color: selected ? Colors.white : idle,
                  ),
                  if (selected) ...[
                    const SizedBox(width: 6),
                    Flexible(
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: 1),
                        duration: const Duration(milliseconds: 420),
                        curve: Curves.easeOutCubic,
                        builder: (context, v, child) => Opacity(
                          opacity: v,
                          child: child,
                        ),
                        child: Text(
                          item.label,
                          maxLines: 1,
                          softWrap: false,
                          overflow: TextOverflow.fade,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            height: 1.2,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// =============================================================
// دکمه شیشه‌ای روی هدر
// =============================================================
class HeroIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final String? tooltip;

  const HeroIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    return GlassButton(icon: icon, onTap: onTap, tooltip: tooltip, size: 44);
  }
}

// =============================================================
// هدر بزرگ جمع‌شونده
// =============================================================
class CollapsingHero extends SliverPersistentHeaderDelegate {
  final String title;
  final String? eyebrow;
  final String? subtitle;
  final IconData? icon;
  final double topPadding;
  final double expandedHeight;
  final bool canPop;
  final VoidCallback? onBack;
  final List<Widget> actions;
  final Widget? footer;
  final String? bigGlyph;

  CollapsingHero({
    required this.title,
    required this.topPadding,
    this.eyebrow,
    this.subtitle,
    this.icon,
    this.expandedHeight = 250,
    this.canPop = false,
    this.onBack,
    this.actions = const [],
    this.footer,
    this.bigGlyph,
  });

  static const double _bar = 62;

  @override
  double get minExtent => topPadding + _bar;

  @override
  double get maxExtent => topPadding + expandedHeight;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlaps) {
    final range = maxExtent - minExtent;
    final t = (shrinkOffset / range).clamp(0.0, 1.0);
    final fade = (1 - t * 1.8).clamp(0.0, 1.0);
    final radius = ui.lerpDouble(34, 24, t)!;
    final titleSize = ui.lerpDouble(40, 21, t)!;
    final leftReserve = actions.length * 52.0 + 16;
    final rightCollapsed = canPop ? 20 + 44 + 12.0 : 20.0;
    final titleRight = ui.lerpDouble(22, rightCollapsed, t)!;
    final footerH = footer == null ? 0.0 : 52.0;
    final titleBottomExpanded = 20 + footerH + (subtitle == null ? 0 : 30);
    final titleBottom = ui.lerpDouble(titleBottomExpanded, 12, t)!;

    return HeroPanel(
      borderRadius: BorderRadius.vertical(bottom: Radius.circular(radius)),
      ornamentSize: 260,
      ornamentAlignment: const Alignment(-1.3, 0.1),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (bigGlyph != null)
            Positioned(
              left: 18,
              bottom: 14 + footerH,
              child: Opacity(
                opacity: fade * 0.16,
                child: Text(
                  bigGlyph!,
                  textDirection: TextDirection.rtl,
                  style: const TextStyle(
                    fontFamily: 'Amiri',
                    fontSize: 96,
                    height: 1.1,
                    color: Brand.goldLight,
                  ),
                ),
              ),
            ),
          // نوار بالا
          Positioned(
            top: topPadding + 9,
            left: 16,
            right: 16,
            height: 44,
            child: Row(
              textDirection: TextDirection.rtl,
              children: [
                if (canPop)
                  GlassButton(
                    tooltip: 'بازگشت',
                    icon: Icons.arrow_back_rounded,
                    onTap: onBack ?? () => Navigator.of(context).maybePop(),
                    size: 44,
                  ),
                const Spacer(),
                for (final a in actions) ...[const SizedBox(width: 8), a],
              ],
            ),
          ),
          // ابرو و آیکون
          if (eyebrow != null)
            Positioned(
              right: 22,
              bottom: titleBottomExpanded + 54,
              child: Opacity(
                opacity: fade,
                child: Row(
                  textDirection: TextDirection.rtl,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icon != null) ...[
                      Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Brand.goldLight.withValues(alpha: 0.16),
                          border: Border.all(
                            color: Brand.goldLight.withValues(alpha: 0.45),
                          ),
                        ),
                        child: Icon(icon, size: 15, color: Brand.goldLight),
                      ),
                      const SizedBox(width: 8),
                    ],
                    Text(
                      eyebrow!,
                      textDirection: TextDirection.rtl,
                      style: const TextStyle(
                        color: Brand.goldLight,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          // عنوان
          Positioned(
            right: titleRight,
            left: ui.lerpDouble(22, leftReserve, t),
            bottom: titleBottom,
            child: Text(
              title,
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.right,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: AppFonts.display,
                color: Colors.white,
                fontSize: titleSize,
                height: 1.45,
                shadows: const [
                  Shadow(
                    color: Color(0x33000000),
                    blurRadius: 10,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
            ),
          ),
          if (subtitle != null)
            Positioned(
              right: 22,
              left: 22,
              bottom: 18 + footerH,
              child: Opacity(
                opacity: fade,
                child: Text(
                  subtitle!,
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.right,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.8),
                    fontSize: 13.5,
                    height: 1.6,
                  ),
                ),
              ),
            ),
          if (footer != null)
            Positioned(
              right: 0,
              left: 0,
              bottom: 12,
              height: 40,
              child: Opacity(
                opacity: fade,
                child: IgnorePointer(ignoring: fade < 0.3, child: footer!),
              ),
            ),
        ],
      ),
    );
  }

  @override
  bool shouldRebuild(covariant CollapsingHero old) =>
      old.title != title ||
      old.subtitle != subtitle ||
      old.eyebrow != eyebrow ||
      old.topPadding != topPadding ||
      old.expandedHeight != expandedHeight ||
      old.canPop != canPop ||
      old.footer != footer ||
      old.actions != actions;
}

/// برچسب شیشه‌ای کوچک روی هدر (مثل «۳۳۵ دعا»)
class HeroStat extends StatelessWidget {
  final String label;
  final IconData? icon;
  const HeroStat({super.key, required this.label, this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 34,
      padding: const EdgeInsets.symmetric(horizontal: 13),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(17),
        color: Colors.white.withValues(alpha: 0.12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        textDirection: TextDirection.rtl,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 15, color: Brand.goldLight),
            const SizedBox(width: 6),
          ],
          Text(
            label,
            textDirection: TextDirection.rtl,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

// =============================================================
// نوار فیلتر چسبان
// =============================================================
class ChipBarDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;
  final Color background;
  final double height;

  ChipBarDelegate({
    required this.child,
    required this.background,
    this.height = 64,
  });

  @override
  double get minExtent => height;
  @override
  double get maxExtent => height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlaps) {
    return Container(
      color: background,
      alignment: Alignment.center,
      child: child,
    );
  }

  @override
  bool shouldRebuild(covariant ChipBarDelegate old) =>
      old.child != child || old.background != background;
}

class ChoicePill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final int? count;
  final IconData? icon;

  const ChoicePill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.count,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final dark = Brand.isDark(context);
    final fg = selected ? Colors.white : Brand.text(context);
    return PressableScale(
      pressedScale: 0.94,
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: AnimatedContainer(
          duration: AppMotion.medium,
          curve: AppMotion.smooth,
          height: 42,
          padding: const EdgeInsets.symmetric(horizontal: 15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(21),
            gradient: selected
                ? LinearGradient(
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                    colors: dark
                        ? const [Color(0xff1a8a77), Color(0xff0d5247)]
                        : const [Brand.tealBright, Brand.tealDeep],
                  )
                : null,
            color: selected ? null : Brand.card(context),
            border: Border.all(
              color: selected
                  ? Brand.gold.withValues(alpha: 0.55)
                  : Brand.hairline(context),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            textDirection: TextDirection.rtl,
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: 16,
                  color: selected ? Brand.goldLight : Brand.accent(context),
                ),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                textDirection: TextDirection.rtl,
                style: TextStyle(
                  color: fg,
                  fontSize: 13,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                  height: 1.3,
                ),
              ),
              if (count != null) ...[
                const SizedBox(width: 7),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7),
                  height: 21,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(11),
                    color: selected
                        ? Colors.white.withValues(alpha: 0.18)
                        : Brand.accent(context).withValues(alpha: 0.1),
                  ),
                  child: Text(
                    faDigits(count!),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: selected ? Colors.white : Brand.accent(context),
                    ),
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

/// ردیف افقی پیل‌ها (راست‌به‌چپ)
class PillRow extends StatelessWidget {
  final List<Widget> children;
  final EdgeInsets padding;
  const PillRow({
    super.key,
    required this.children,
    this.padding = const EdgeInsets.symmetric(horizontal: 16),
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 46,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: padding,
        itemCount: children.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (_, i) => Center(child: children[i]),
      ),
    );
  }
}

// =============================================================
// سرعنوان بخش با پیوند «همه»
// =============================================================
class BlockHeader extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onAction;
  final String? caption;

  const BlockHeader({
    super.key,
    required this.title,
    this.action,
    this.onAction,
    this.caption,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (caption != null)
                  Text(
                    caption!,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Brand.goldOf(context),
                      height: 1.4,
                    ),
                  ),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w900,
                    color: Brand.text(context),
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
          if (action != null)
            GestureDetector(
              onTap: onAction,
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 4, right: 8),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      action!,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: Brand.accent(context),
                      ),
                    ),
                    const SizedBox(width: 2),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 20,
                      color: Brand.accent(context),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// =============================================================
// کاشی محتوا برای شبکه دوستونه
// =============================================================
class ContentTile extends StatelessWidget {
  final String title;
  final String? meta;
  final IconData icon;
  final String favoriteId;
  final VoidCallback onTap;
  final int index;
  final String? badge;

  const ContentTile({
    super.key,
    required this.title,
    required this.icon,
    required this.favoriteId,
    required this.onTap,
    this.meta,
    this.index = 0,
    this.badge,
  });

  @override
  Widget build(BuildContext context) {
    final dark = Brand.isDark(context);
    final accent = Brand.accent(context);
    final gold = Brand.goldOf(context);
    return StaggeredEntrance(
      index: index,
      child: PressableScale(
        pressedScale: 0.96,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            color: Brand.card(context),
            border: Border.all(color: Brand.hairline(context)),
            boxShadow: Brand.cardShadow(context, k: 0.8),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onTap,
                child: Stack(
                  children: [
                    Positioned(
                      left: -34,
                      bottom: -34,
                      width: 110,
                      height: 110,
                      child: CustomPaint(
                        painter: RosettePainter(
                          color: gold.withValues(alpha: dark ? 0.10 : 0.13),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(4, 6, 14, 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Container(
                                  width: 38,
                                  height: 38,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(13),
                                    color: accent.withValues(
                                      alpha: dark ? 0.14 : 0.09,
                                    ),
                                  ),
                                  child: badge != null
                                      ? Center(
                                          child: Text(
                                            badge!,
                                            style: TextStyle(
                                              color: accent,
                                              fontWeight: FontWeight.w900,
                                              fontSize: 14,
                                            ),
                                          ),
                                        )
                                      : Icon(icon, size: 20, color: accent),
                                ),
                              ),
                              const Spacer(),
                              SizedBox(
                                width: 44,
                                height: 44,
                                child: FavoriteButton(
                                  id: favoriteId,
                                  size: 21,
                                  iconColor: Brand.textMuted(context),
                                ),
                              ),
                            ],
                          ),
                          const Spacer(),
                          Text(
                            title,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                              color: Brand.text(context),
                              height: 1.55,
                            ),
                          ),
                          if (meta != null) ...[
                            const SizedBox(height: 2),
                            Text(
                              meta!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: gold,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// =============================================================
// کارت افقی چرخ‌وفلک (گرادیانی)
// =============================================================
class GradientCard extends StatelessWidget {
  final double width;
  final double height;
  final List<Color> colors;
  final Widget child;
  final VoidCallback? onTap;
  final double radius;
  final double ornament;

  const GradientCard({
    super.key,
    required this.colors,
    required this.child,
    this.width = 200,
    this.height = 150,
    this.onTap,
    this.radius = 26,
    this.ornament = 150,
  });

  @override
  Widget build(BuildContext context) {
    final dark = Brand.isDark(context);
    return PressableScale(
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: colors,
          ),
          boxShadow: Brand.sh([
            BoxShadow(
              color: colors.last.withValues(alpha: dark ? 0.45 : 0.30),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ]),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: Stack(
            children: [
              const Positioned.fill(
                child: IslamicPattern(opacity: 0.06, tileSize: 34),
              ),
              if (ornament > 0)
                Positioned(
                  left: -ornament * 0.35,
                  top: -ornament * 0.3,
                  width: ornament,
                  height: ornament,
                  child: CustomPaint(
                    painter: RosettePainter(
                      color: Brand.goldLight.withValues(alpha: 0.2),
                    ),
                  ),
                ),
              Material(
                color: Colors.transparent,
                child: InkWell(onTap: onTap, child: SizedBox.expand(child: child)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// پالت گرادیان‌ها برای تنوع کارت‌ها
class Palettes {
  Palettes._();
  static const teal = [Color(0xff159280), Color(0xff0a5c50), Color(0xff053a33)];
  static const ink = [Color(0xff21403a), Color(0xff11261f), Color(0xff081512)];
  static const gold = [Color(0xffd8b56a), Color(0xffa98439), Color(0xff6f5420)];
  static const plum = [Color(0xff5b4a7a), Color(0xff3a2f57), Color(0xff221b36)];
  static const sea = [Color(0xff2a7da0), Color(0xff175a78), Color(0xff0c3a50)];
  static const rose = [Color(0xffb0605a), Color(0xff7d3d3a), Color(0xff4c2221)];
  static const all = [teal, gold, sea, plum, rose, ink];
}

/// حلقه پیشرفت ساده
class ProgressRing extends StatelessWidget {
  final double value;
  final double size;
  final double stroke;
  final Color color;
  final Color track;
  final Widget? child;

  const ProgressRing({
    super.key,
    required this.value,
    required this.size,
    required this.color,
    required this.track,
    this.stroke = 8,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: _RingPainter(value, stroke, color, track),
        child: Center(child: child),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double v, stroke;
  final Color color, track;
  _RingPainter(this.v, this.stroke, this.color, this.track);

  @override
  void paint(Canvas canvas, Size size) {
    final r = Rect.fromLTWH(
      stroke / 2,
      stroke / 2,
      size.width - stroke,
      size.height - stroke,
    );
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = track;
    canvas.drawArc(r, 0, math.pi * 2, false, p);
    if (v > 0) {
      p.color = color;
      canvas.drawArc(r, -math.pi / 2, math.pi * 2 * v.clamp(0, 1), false, p);
    }
  }

  @override
  bool shouldRepaint(covariant _RingPainter o) =>
      o.v != v || o.color != color || o.track != track;
}

/// متن کوچک توضیحی
class Caption extends StatelessWidget {
  final String text;
  const Caption(this.text, {super.key});
  @override
  Widget build(BuildContext context) => Text(
    text,
    style: TextStyle(fontSize: 12, color: Brand.textSoft(context), height: 1.6),
  );
}

/// ستاره کوچک تزئینی
class Spark extends StatelessWidget {
  final Color? color;
  const Spark({super.key, this.color});
  @override
  Widget build(BuildContext context) =>
      OctagramMark(size: 9, color: color ?? Brand.goldOf(context));
}
