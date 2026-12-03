import 'package:flutter/material.dart';

import '../main.dart';
import '../theme/app_fonts.dart';
import '../theme/app_tokens.dart';
import '../widgets/ui_kit.dart';
import '../widgets/motion.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static const String _arabicSample = 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ';

  @override
  Widget build(BuildContext context) {
    final themeService = ThemeScope.of(context);

    var i = 0;

    return Scaffold(
      backgroundColor: Brand.background(context),
      appBar: const PremiumAppBar(
        title: 'تنظیمات',
        subtitle: 'فونت‌های فارسی و عربی برای مطالعه راحت‌تر',
        icon: Icons.tune_rounded,
        actions: [ThemeGlassButton()],
      ),
      body: EntranceScope(
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.fromLTRB(
            16,
            24,
            16,
            30 + MediaQuery.paddingOf(context).bottom,
          ),
          children: [
            StaggeredEntrance(
              index: i++,
              child: const SectionLabel(
                padding: EdgeInsets.symmetric(horizontal: 4),
                title: 'فونت برنامه',
                subtitle:
                    'فونت عنوان‌ها، منوها و ترجمه‌های فارسی را انتخاب کنید.',
              ),
            ),
            const SizedBox(height: 14),
            StaggeredEntrance(
              index: i++,
              child: _FontGroup(
                children: [
                  for (final font in AppFonts.uiFonts)
                    _FontRow(
                      option: font,
                      previewText: 'مَفاتیح یمانی',
                      previewFamily: font.family,
                      selected: themeService.fontFamily == font.family,
                      onTap: () => themeService.setFont(font.family),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            StaggeredEntrance(
              index: i++,
              child: const SectionLabel(
                padding: EdgeInsets.symmetric(horizontal: 4),
                title: 'فونت متن عربی',
                subtitle: 'برای متن دعاها، زیارات، اعمال و آیات قرآن.',
              ),
            ),
            const SizedBox(height: 14),
            StaggeredEntrance(
              index: i++,
              child: _FontGroup(
                children: [
                  for (final font in AppFonts.arabicFonts)
                    _FontRow(
                      option: font,
                      previewText: _arabicSample,
                      previewFamily: font.family == AppFonts.sameAsUi
                          ? themeService.fontFamily
                          : font.family,
                      previewSize: 21,
                      selected: themeService.arabicFontChoice == font.family,
                      onTap: () => themeService.setArabicFont(font.family),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            StaggeredEntrance(
              index: i++,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Brand.goldOf(context).withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: Brand.goldOf(context).withValues(alpha: 0.22),
                  ),
                ),
                child: Row(
                  textDirection: TextDirection.rtl,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      color: Brand.goldOf(context),
                      size: 21,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'تغییرات بلافاصله اعمال و برای دفعات بعد ذخیره می‌شوند. همه فونت‌ها داخل برنامه هستند و بدون اینترنت کار می‌کنند.',
                        textDirection: TextDirection.rtl,
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          color: Brand.textSoft(context),
                          fontSize: 12.5,
                          height: 1.9,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// گروه کارت تنظیمات با جداکننده‌های باریک
class _FontGroup extends StatelessWidget {
  final List<Widget> children;

  const _FontGroup({required this.children});

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      padding: EdgeInsets.zero,
      radius: 22,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Column(
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: Divider(
                    height: 1,
                    thickness: 1,
                    color: Brand.hairline(context),
                  ),
                ),
              children[i],
            ],
          ],
        ),
      ),
    );
  }
}

class _FontRow extends StatelessWidget {
  final AppFontOption option;
  final String previewText;
  final String previewFamily;
  final double previewSize;
  final bool selected;
  final VoidCallback onTap;

  const _FontRow({
    required this.option,
    required this.previewText,
    required this.previewFamily,
    required this.selected,
    required this.onTap,
    this.previewSize = 20,
  });

  @override
  Widget build(BuildContext context) {
    final accent = Brand.accent(context);
    final gold = Brand.goldOf(context);

    return Material(
      color: selected
          ? accent.withValues(alpha: Brand.isDark(context) ? 0.08 : 0.05)
          : Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 18, 12),
          child: Row(
            textDirection: TextDirection.rtl,
            children: [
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
                        color: selected ? accent : Brand.text(context),
                        fontSize: previewSize,
                        fontWeight: FontWeight.w700,
                        height: 1.7,
                      ),
                    ),
                    Text(
                      '${option.name} • ${option.description}',
                      textDirection: TextDirection.rtl,
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        color: Brand.textSoft(context),
                        fontSize: 11.5,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              AnimatedContainer(
                duration: AppMotion.medium,
                curve: AppMotion.smooth,
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: selected
                      ? const LinearGradient(
                          begin: Alignment.topRight,
                          end: Alignment.bottomLeft,
                          colors: [Brand.goldLight, Brand.gold],
                        )
                      : null,
                  border: Border.all(
                    color: selected
                        ? gold
                        : Brand.textMuted(context).withValues(alpha: 0.5),
                    width: 1.5,
                  ),
                ),
                child: AnimatedSwitcher(
                  duration: AppMotion.medium,
                  transitionBuilder: (child, animation) => ScaleTransition(
                    scale: animation,
                    child: child,
                  ),
                  child: selected
                      ? const Icon(
                          Icons.check_rounded,
                          key: ValueKey(true),
                          size: 16,
                          color: Brand.tealInk,
                        )
                      : const SizedBox.shrink(key: ValueKey(false)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
