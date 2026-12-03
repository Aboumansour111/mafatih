import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/category.dart';
import '../services/content_service.dart';
import '../theme/app_fonts.dart';
import '../widgets/category_card.dart';
import '../widgets/empty_state.dart';
import '../widgets/motion.dart';
import '../widgets/ui_kit.dart';
import 'search_screen.dart';
import 'settings_screen.dart';
import 'about_screen.dart';
import 'dhikr_counter_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // یک‌بار بارگذاری می‌شود تا با تغییر تم/فونت لیست از نو ساخته نشود
  late final Future<List<Category>> _categoriesFuture = ContentService()
      .loadCategories();

  void _openSearch(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SearchScreen()),
    );
  }

  void _openSettings(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SettingsScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final compact = width < 380;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Brand.background(context),
        body: Backdrop(
          child: EntranceScope(
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                // =====================================================
                // هدر
                // =====================================================
                SliverToBoxAdapter(
                  child: StaggeredEntrance(
                    index: 0,
                    beginOffset: const Offset(0, -0.04),
                    child: _HomeHero(
                      onSettings: () => _openSettings(context),
                      onSearch: () => _openSearch(context),
                    ),
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 28)),

                // =====================================================
                // عنوان بخش
                // =====================================================
                const SliverToBoxAdapter(
                  child: StaggeredEntrance(
                    index: 1,
                    child: SectionLabel(
                      title: 'دسترسی سریع',
                      subtitle: 'محتوای مورد نیاز خود را انتخاب کنید',
                    ),
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 16)),

                // =====================================================
                // دسته‌بندی‌ها
                // =====================================================
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 22),
                  sliver: FutureBuilder<List<Category>>(
                    future: _categoriesFuture,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const SliverToBoxAdapter(
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 80),
                            child: SoftLoader(),
                          ),
                        );
                      }

                      if (snapshot.hasError) {
                        return SliverToBoxAdapter(
                          child: EmptyState(
                            icon: Icons.error_outline_rounded,
                            title: 'خطا در بارگذاری دسته‌بندی‌ها',
                            message: '${snapshot.error}',
                            isError: true,
                          ),
                        );
                      }

                      final categories = snapshot.data ?? [];

                      if (categories.isEmpty) {
                        return const SliverToBoxAdapter(
                          child: EmptyState(
                            icon: Icons.auto_stories_outlined,
                            title: 'هنوز محتوایی اضافه نشده است.',
                          ),
                        );
                      }

                      return SliverGrid(
                        delegate: SliverChildBuilderDelegate((context, index) {
                          return StaggeredEntrance(
                            index: index + 2,
                            child: CategoryCard(category: categories[index]),
                          );
                        }, childCount: categories.length),
                        gridDelegate:
                            SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              mainAxisSpacing: 14,
                              crossAxisSpacing: 14,
                              childAspectRatio: compact ? 1.0 : 1.12,
                            ),
                      );
                    },
                  ),
                ),

                // =====================================================
                // ذکرشمار
                // =====================================================
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(16, 0, 16, 14),
                    child: StaggeredEntrance(index: 8, child: _DhikrBanner()),
                  ),
                ),

                // =====================================================
                // درباره ما
                // =====================================================
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                    child: StaggeredEntrance(
                      index: 9,
                      child: SurfaceCard(
                        radius: 20,
                        padding: const EdgeInsets.fromLTRB(14, 14, 16, 14),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const AboutScreen(),
                            ),
                          );
                        },
                        child: Row(
                          textDirection: TextDirection.rtl,
                          children: [
                            const IconMedallion(
                              icon: Icons.info_outline_rounded,
                              size: 44,
                              filled: false,
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    'درباره ما',
                                    textDirection: TextDirection.rtl,
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                      color: Brand.text(context),
                                    ),
                                  ),
                                  Text(
                                    'معرفی برنامه و منابع',
                                    textDirection: TextDirection.rtl,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Brand.textSoft(context),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            const ChevronBubble(),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                // =====================================================
                // پایین صفحه
                // =====================================================
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.only(
                      left: 20,
                      right: 20,
                      top: 18,
                      bottom: 30 + MediaQuery.paddingOf(context).bottom,
                    ),
                    child: Column(
                      children: [
                        OrnamentDivider(
                          color: Brand.goldOf(context).withValues(alpha: 0.6),
                          width: 130,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'مفاتیح یمانی',
                          textDirection: TextDirection.rtl,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: AppFonts.display,
                            color: Brand.textMuted(context),
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// =============================================================
// هدر صفحه اصلی
// =============================================================
class _HomeHero extends StatelessWidget {
  final VoidCallback onSettings;
  final VoidCallback onSearch;

  const _HomeHero({required this.onSettings, required this.onSearch});

  ({String text, IconData icon}) _greeting(DateTime now) {
    final h = now.hour;
    if (h >= 4 && h < 11) {
      return (text: 'صبح بخیر', icon: Icons.wb_twilight_rounded);
    }
    if (h >= 11 && h < 15) {
      return (text: 'ظهر بخیر', icon: Icons.wb_sunny_rounded);
    }
    if (h >= 15 && h < 19) {
      return (text: 'عصر بخیر', icon: Icons.wb_twilight_rounded);
    }
    return (text: 'شب بخیر', icon: Icons.nightlight_round);
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final greeting = _greeting(now);
    final dark = Brand.isDark(context);

    return HeroPanel(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(36)),
      ornamentSize: 270,
      ornamentAlignment: const Alignment(-1.35, -0.15),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ردیف بالا: نشان + سلام / دکمه‌ها
              Row(
                textDirection: TextDirection.rtl,
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(17),
                      gradient: const LinearGradient(
                        begin: Alignment.topRight,
                        end: Alignment.bottomLeft,
                        colors: [Brand.goldLight, Brand.goldDeep],
                      ),
                      boxShadow: Brand.sh([
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.25),
                          blurRadius: 12,
                          offset: const Offset(0, 5),
                        ),
                      ]),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(15),
                      child: Image.asset(
                        'assets/images/logo.png',
                        fit: BoxFit.cover,
                        filterQuality: FilterQuality.medium,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Row(
                          textDirection: TextDirection.rtl,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              greeting.icon,
                              size: 16,
                              color: Brand.goldLight,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              greeting.text,
                              textDirection: TextDirection.rtl,
                              style: const TextStyle(
                                color: Brand.goldLight,
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          persianDateLabel(now),
                          textDirection: TextDirection.rtl,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.72),
                            fontSize: 12,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  GlassButton(
                    tooltip: 'تنظیمات',
                    icon: Icons.tune_rounded,
                    onTap: onSettings,
                  ),
                  const SizedBox(width: 8),
                  const ThemeGlassButton(),
                ],
              ),

              const SizedBox(height: 26),

              // عنوان
              const Text(
                'مفاتیح یمانی',
                textDirection: TextDirection.rtl,
                textAlign: TextAlign.right,
                style: TextStyle(
                  fontFamily: AppFonts.display,
                  color: Colors.white,
                  fontSize: 42,
                  height: 1.35,
                  shadows: [
                    Shadow(
                      color: Color(0x40000000),
                      blurRadius: 12,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
              ),

              Row(
                textDirection: TextDirection.rtl,
                children: [
                  const OctagramMark(size: 10, color: Brand.goldLight),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      'همراهی برای لحظه‌های دعا و نیایش',
                      textDirection: TextDirection.rtl,
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.84),
                        fontSize: 14,
                        height: 1.8,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 22),

              // نوار جستجو
              PressableScale(
                pressedScale: 0.98,
                child: Material(
                  color: dark
                      ? Colors.white.withValues(alpha: 0.10)
                      : Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: onSearch,
                    child: Container(
                      height: 54,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: dark
                              ? Brand.goldLight.withValues(alpha: 0.18)
                              : Colors.white,
                        ),
                        boxShadow: Brand.sh(dark
                            ? null
                            : [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.16),
                                  blurRadius: 18,
                                  offset: const Offset(0, 8),
                                ),
                              ]),
                      ),
                      child: Row(
                        textDirection: TextDirection.rtl,
                        children: [
                          Icon(
                            Icons.search_rounded,
                            color: dark ? Brand.goldLight : Brand.teal,
                            size: 24,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'جستجو در ادعیه، زیارات، اعمال و قرآن…',
                              textDirection: TextDirection.rtl,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: dark
                                    ? Colors.white.withValues(alpha: 0.62)
                                    : const Color(0xff7c8a86),
                                fontSize: 14,
                              ),
                            ),
                          ),
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: (dark ? Brand.goldLight : Brand.teal)
                                  .withValues(alpha: 0.12),
                            ),
                            child: Icon(
                              Icons.arrow_back_rounded,
                              size: 18,
                              color: dark ? Brand.goldLight : Brand.teal,
                            ),
                          ),
                        ],
                      ),
                    ),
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

// =============================================================
// بنر ذکرشمار
// =============================================================
class _DhikrBanner extends StatelessWidget {
  const _DhikrBanner();

  @override
  Widget build(BuildContext context) {
    final dark = Brand.isDark(context);

    return PressableScale(
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            begin: Alignment.centerRight,
            end: Alignment.centerLeft,
            colors: dark
                ? const [Color(0xff123f37), Color(0xff0a2622)]
                : const [Color(0xff0d6e60), Color(0xff073f37)],
          ),
          border: Border.all(color: Brand.gold.withValues(alpha: 0.35)),
          boxShadow: Brand.sh([
            BoxShadow(
              color: (dark ? Colors.black : Brand.tealDeep).withValues(
                alpha: dark ? 0.4 : 0.25,
              ),
              blurRadius: 22,
              offset: const Offset(0, 10),
            ),
          ]),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            children: [
              const Positioned.fill(
                child: IslamicPattern(opacity: 0.06, tileSize: 38),
              ),
              Positioned(
                left: -40,
                top: -40,
                bottom: -40,
                width: 170,
                child: CustomPaint(
                  painter: RosettePainter(
                    color: Brand.goldLight.withValues(alpha: 0.22),
                  ),
                ),
              ),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const DhikrCounterScreen(),
                      ),
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 18, 18, 18),
                    child: Row(
                      textDirection: TextDirection.rtl,
                      children: [
                        Container(
                          width: 54,
                          height: 54,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withValues(alpha: 0.10),
                            border: Border.all(
                              color: Brand.goldLight.withValues(alpha: 0.6),
                              width: 1.3,
                            ),
                          ),
                          child: const Icon(
                            Icons.fingerprint_rounded,
                            color: Brand.goldLight,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              const Text(
                                'ذکرشمار',
                                textDirection: TextDirection.rtl,
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                  height: 1.5,
                                ),
                              ),
                              Text(
                                'صلوات و اذکار را با شمارنده ثبت کنید',
                                textDirection: TextDirection.rtl,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: Colors.white.withValues(alpha: 0.75),
                                  height: 1.6,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Container(
                          width: 38,
                          height: 38,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              begin: Alignment.topRight,
                              end: Alignment.bottomLeft,
                              colors: [Brand.goldLight, Brand.gold],
                            ),
                          ),
                          child: const Icon(
                            Icons.arrow_back_rounded,
                            size: 20,
                            color: Brand.tealInk,
                          ),
                        ),
                      ],
                    ),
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
