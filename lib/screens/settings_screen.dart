import 'package:flutter/material.dart';

import '../main.dart';
import '../theme/app_fonts.dart';
import '../theme/app_tokens.dart';
import '../widgets/islamic_pattern.dart';
import '../widgets/motion.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static const String _arabicSample = 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final themeService = ThemeScope.of(context);

    var i = 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('تنظیمات', textDirection: TextDirection.rtl),
        centerTitle: true,
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 30),
        children: [
          StaggeredEntrance(
            index: i++,
            child: _buildHeader(context, colorScheme),
          ),

          const SizedBox(height: 26),

          StaggeredEntrance(
            index: i++,
            child: _SectionHeading(
              title: 'فونت برنامه',
              subtitle:
                  'فونت عنوان‌ها، منوها و ترجمه‌های فارسی را انتخاب کنید.',
              icon: Icons.text_fields_rounded,
            ),
          ),

          const SizedBox(height: 14),

          for (final font in AppFonts.uiFonts)
            StaggeredEntrance(
              index: i++,
              child: _FontCard(
                option: font,
                previewText: 'مَفاتیح یمانی',
                previewFamily: font.family,
                selected: themeService.fontFamily == font.family,
                onTap: () => themeService.setFont(font.family),
              ),
            ),

          const SizedBox(height: 22),

          StaggeredEntrance(
            index: i++,
            child: _SectionHeading(
              title: 'فونت متن عربی',
              subtitle: 'برای متن دعاها، زیارات، اعمال و آیات قرآن.',
              icon: Icons.auto_stories_rounded,
            ),
          ),

          const SizedBox(height: 14),

          for (final font in AppFonts.arabicFonts)
            StaggeredEntrance(
              index: i++,
              child: _FontCard(
                option: font,
                previewText: _arabicSample,
                previewFamily: font.family == AppFonts.sameAsUi
                    ? themeService.fontFamily
                    : font.family,
                previewSize: 21,
                selected: themeService.arabicFontChoice == font.family,
                onTap: () => themeService.setArabicFont(font.family),
              ),
            ),

          const SizedBox(height: 22),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colorScheme.primary.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(AppRadii.md),
              border: Border.all(
                color: colorScheme.primary.withValues(alpha: 0.12),
              ),
            ),
            child: Row(
              textDirection: TextDirection.rtl,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  color: colorScheme.primary,
                  size: 21,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'تغییرات بلافاصله اعمال و برای دفعات بعد ذخیره می‌شوند. همه فونت‌ها داخل برنامه هستند و بدون اینترنت کار می‌کنند.',
                    textDirection: TextDirection.rtl,
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      color: colorScheme.onSurfaceVariant,
                      fontSize: 12,
                      height: 1.9,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, ColorScheme colorScheme) {
    return PatternOverlay(
      radius: 25,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 21),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(25),
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [
              colorScheme.primary,
              Color.lerp(
                    colorScheme.primary,
                    colorScheme.surface,
                    Theme.of(context).brightness == Brightness.dark
                        ? 0.35
                        : 0.15,
                  ) ??
                  colorScheme.primary,
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: colorScheme.primary.withValues(alpha: 0.20),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          textDirection: TextDirection.rtl,
          children: [
            Container(
              width: 55,
              height: 55,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.13),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
              ),
              child: const Icon(
                Icons.text_fields_rounded,
                color: Colors.white,
                size: 28,
              ),
            ),

            const SizedBox(width: 15),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text(
                    'ظاهر نوشته‌ها',
                    textDirection: TextDirection.rtl,
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'فونت‌های فارسی و عربی برای مطالعه راحت‌تر',
                    textDirection: TextDirection.rtl,
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.78),
                      fontSize: 12,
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

class _SectionHeading extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;

  const _SectionHeading({
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Row(
      textDirection: TextDirection.rtl,
      children: [
        Container(
          width: 5,
          height: 34,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [cs.primary, AppColors.accent(context)],
            ),
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                title,
                textDirection: TextDirection.rtl,
                textAlign: TextAlign.right,
                style: TextStyle(
                  color: cs.onSurface,
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                textDirection: TextDirection.rtl,
                textAlign: TextAlign.right,
                style: TextStyle(
                  color: cs.onSurfaceVariant,
                  fontSize: 12,
                  height: 1.7,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FontCard extends StatelessWidget {
  final AppFontOption option;
  final String previewText;
  final String previewFamily;
  final double previewSize;
  final bool selected;
  final VoidCallback onTap;

  const _FontCard({
    required this.option,
    required this.previewText,
    required this.previewFamily,
    required this.selected,
    required this.onTap,
    this.previewSize = 20,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: PressableScale(
        pressedScale: 0.975,
        child: AnimatedContainer(
          duration: AppMotion.medium,
          curve: AppMotion.smooth,
          decoration: softCardDecoration(
            context,
            radius: AppRadii.lg - 1,
            highlighted: selected,
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(AppRadii.lg - 1),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
                child: Row(
                  textDirection: TextDirection.rtl,
                  children: [
                    AnimatedContainer(
                      duration: AppMotion.medium,
                      curve: AppMotion.smooth,
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        gradient: selected
                            ? LinearGradient(
                                begin: Alignment.topRight,
                                end: Alignment.bottomLeft,
                                colors: AppColors.heroGradient(
                                  colorScheme.primary,
                                  Theme.of(context).brightness ==
                                      Brightness.dark,
                                ),
                              )
                            : null,
                        color: selected
                            ? null
                            : colorScheme.primary.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(AppRadii.sm),
                      ),
                      child: AnimatedSwitcher(
                        duration: AppMotion.medium,
                        transitionBuilder: (child, animation) {
                          return ScaleTransition(
                            scale: animation,
                            child: FadeTransition(
                              opacity: animation,
                              child: child,
                            ),
                          );
                        },
                        child: Icon(
                          selected
                              ? Icons.check_rounded
                              : Icons.text_fields_rounded,
                          key: ValueKey<bool>(selected),
                          color: selected ? Colors.white : colorScheme.primary,
                          size: 22,
                        ),
                      ),
                    ),

                    const SizedBox(width: 13),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            previewText,
                            textDirection: TextDirection.rtl,
                            textAlign: TextAlign.right,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: previewFamily,
                              color: colorScheme.onSurface,
                              fontSize: previewSize,
                              fontWeight: FontWeight.w700,
                              height: 1.7,
                            ),
                          ),

                          const SizedBox(height: 1),

                          Text(
                            '${option.name} • ${option.description}',
                            textDirection: TextDirection.rtl,
                            textAlign: TextAlign.right,
                            style: TextStyle(
                              color: colorScheme.onSurfaceVariant,
                              fontSize: 11.5,
                            ),
                          ),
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
