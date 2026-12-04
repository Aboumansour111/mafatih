import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../theme/app_fonts.dart';
import '../widgets/ui_kit.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static const _urlMafatihYamani = 'https://t.me/MAFATIH10313';
  static const _urlAmalArabi = 'https://t.me/MahdiMedia5';

  Future<void> _openUrl(String url) async {
    final uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      // fallback
      await launchUrl(uri, mode: LaunchMode.platformDefault);
    }
  }

  @override
  Widget build(BuildContext context) {
    final accent = Brand.accent(context);

    final linkStyle = TextStyle(
      color: accent,
      fontWeight: FontWeight.w800,
      decoration: TextDecoration.underline,
      decorationColor: accent.withValues(alpha: 0.5),
    );

    return Scaffold(
      backgroundColor: Brand.background(context),
      body: Backdrop(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.only(
            bottom: 40 + MediaQuery.paddingOf(context).bottom,
          ),
          child: Column(
            children: [
              // هدر
              HeroPanel(
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(36),
                ),
                ornamentSize: 300,
                ornamentAlignment: Alignment.center,
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(18, 10, 18, 28),
                    child: Column(
                      children: [
                        Row(
                          textDirection: TextDirection.rtl,
                          children: [
                            GlassButton(
                              icon: Icons.arrow_forward_rounded,
                              tooltip: 'بازگشت',
                              onTap: () => Navigator.of(context).maybePop(),
                            ),
                            const Spacer(),
                            Text(
                              'درباره ما',
                              textDirection: TextDirection.rtl,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.9),
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const Spacer(),
                            const SizedBox(width: 44),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Container(
                          width: 118,
                          height: 118,
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(34),
                            gradient: const LinearGradient(
                              begin: Alignment.topRight,
                              end: Alignment.bottomLeft,
                              colors: [Brand.goldLight, Brand.goldDeep],
                            ),
                            boxShadow: Brand.sh([
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.3),
                                blurRadius: 24,
                                offset: const Offset(0, 12),
                              ),
                            ]),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(31),
                            child: Image.asset(
                              'assets/images/logo.png',
                              fit: BoxFit.cover,
                              filterQuality: FilterQuality.medium,
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'مفاتیح یمانی',
                          textDirection: TextDirection.rtl,
                          style: TextStyle(
                            fontFamily: AppFonts.display,
                            color: Colors.white,
                            fontSize: 34,
                            height: 1.4,
                          ),
                        ),
                        Text(
                          'همراهی برای لحظه‌های دعا و نیایش',
                          textDirection: TextDirection.rtl,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.82),
                            fontSize: 14,
                            height: 1.6,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    // معرفی — با لینک‌های قابل‌کلیک روی نام کانال‌ها
                    _SectionCard(
                      icon: Icons.favorite_rounded,
                      title: 'معرفی',
                      child: Text.rich(
                        TextSpan(
                          style: TextStyle(
                            fontSize: 15,
                            height: 2.0,
                            color: Brand.text(context),
                          ),
                          children: [
                            const TextSpan(
                              text: 'این اپلیکیشن توسط جمعی از مؤمنین به سید احمدالحسن (ع) یمانی موعود و وصی و فرستادهٔ امام مهدی (ع) توسعه داده شده و منابع اصلی برنامه کانال‌های ',
                            ),
                            TextSpan(
                              text: '«مفاتیح یمانی»',
                              style: linkStyle,
                              recognizer: TapGestureRecognizer()
                                ..onTap = () => _openUrl(_urlMafatihYamani),
                            ),
                            const TextSpan(text: ' و '),
                            TextSpan(
                              text: '«الأعمال العبادية لمجموعة الدعوة المهدوية»',
                              style: linkStyle,
                              recognizer: TapGestureRecognizer()
                                ..onTap = () => _openUrl(_urlAmalArabi),
                            ),
                            const TextSpan(
                              text: ' و کتاب «مفاتیح الجنان» شیخ عباس قمی می‌باشد.',
                            ),
                          ],
                        ),
                        textDirection: TextDirection.rtl,
                        textAlign: TextAlign.justify,
                      ),
                    ),

                    const SizedBox(height: 16),

                    // منابع — کارت‌های قابل‌کلیک
                    const _SectionCard(
                      icon: Icons.library_books_rounded,
                      title: 'منابع اصلی',
                      child: Column(
                        children: [
                          _SourceItem(
                            title: 'کانال مفاتیح یمانی',
                            subtitle:
                                'منبع اصلی ادعیه و اعمال — برای ورود لمس کنید',
                            icon: Icons.telegram,
                            url: _urlMafatihYamani,
                          ),
                          SizedBox(height: 10),
                          _SourceItem(
                            title: 'الأعمال العبادية لمجموعة الدعوة المهدوية',
                            subtitle:
                                'کانال عربی اعمال عبادی — برای ورود لمس کنید',
                            icon: Icons.telegram,
                            url: _urlAmalArabi,
                          ),
                          SizedBox(height: 10),
                          _SourceItem(
                            title: 'مفاتیح الجنان',
                            subtitle: 'اثر شیخ عباس قمی',
                            icon: Icons.menu_book_rounded,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 26),
                    OrnamentDivider(
                      color: Brand.goldOf(context).withValues(alpha: 0.6),
                      width: 130,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget child;

  const _SectionCard({
    required this.icon,
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            textDirection: TextDirection.rtl,
            children: [
              IconMedallion(icon: icon, size: 40),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  textDirection: TextDirection.rtl,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: Brand.text(context),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Divider(height: 1, color: Brand.hairline(context)),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _SourceItem extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final String? url;

  const _SourceItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    this.url,
  });

  Future<void> _open() async {
    if (url == null) return;
    final uri = Uri.parse(url!);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      await launchUrl(uri, mode: LaunchMode.platformDefault);
    }
  }

  @override
  Widget build(BuildContext context) {
    final accent = Brand.accent(context);
    final hasLink = url != null && url!.isNotEmpty;
    final dark = Brand.isDark(context);

    final content = Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: dark ? 0.08 : 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: hasLink
              ? accent.withValues(alpha: 0.22)
              : Brand.hairline(context),
        ),
      ),
      child: Row(
        textDirection: TextDirection.rtl,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: accent.withValues(alpha: 0.12),
            ),
            child: Icon(icon, color: accent, size: 21),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  title,
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: hasLink ? accent : Brand.text(context),
                    height: 1.6,
                  ),
                ),
                Text(
                  subtitle,
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontSize: 12,
                    color: Brand.textSoft(context),
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          if (hasLink) ...[
            const SizedBox(width: 8),
            Icon(
              Icons.open_in_new_rounded,
              size: 17,
              color: Brand.goldOf(context),
            ),
          ],
        ],
      ),
    );

    if (!hasLink) return content;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: _open,
        child: content,
      ),
    );
  }
}
