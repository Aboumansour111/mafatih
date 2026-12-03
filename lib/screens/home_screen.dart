import 'package:flutter/material.dart';

import '../models/category.dart';
import '../services/content_service.dart';
import '../theme/app_fonts.dart';
import '../theme/app_tokens.dart';
import '../widgets/category_card.dart';
import '../widgets/empty_state.dart';
import '../widgets/islamic_pattern.dart';
import '../widgets/motion.dart';
import '../widgets/theme_toggle_button.dart';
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
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primary = theme.colorScheme.primary;

    return Scaffold(
      body: SafeArea(
        child: EntranceScope(
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              // =====================================================
              // هدر
              // =====================================================
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                  child: StaggeredEntrance(
                    index: 0,
                    beginOffset: const Offset(0, -0.06),
                    child: _HomeHeader(
                      primary: primary,
                      isDark: isDark,
                      onSettings: () => _openSettings(context),
                      onSearch: () => _openSearch(context),
                    ),
                  ),
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 26)),

              // =====================================================
              // عنوان بخش
              // =====================================================
              SliverToBoxAdapter(
                child: StaggeredEntrance(
                  index: 1,
                  child: _SectionTitle(
                    title: 'دسترسی سریع',
                    subtitle: 'محتوای مورد نیاز خود را انتخاب کنید',
                    primary: primary,
                  ),
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 16)),

              // =====================================================
              // دسته‌بندی‌ها
              // =====================================================
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 26),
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
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 14,
                            crossAxisSpacing: 14,
                            childAspectRatio: 0.98,
                          ),
                    );
                  },
                ),
              ),

              // =====================================================
              // ذکرشمار
              // =====================================================
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                  child: StaggeredEntrance(
                    index: 8,
                    child: _DhikrBanner(primary: primary, isDark: isDark),
                  ),
                ),
              ),

              // =====================================================
              // درباره ما
              // =====================================================
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: StaggeredEntrance(
                    index: 9,
                    child: PressableScale(
                      child: Container(
                        decoration: softCardDecoration(
                          context,
                          radius: AppRadii.md,
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(AppRadii.md),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const AboutScreen(),
                                ),
                              );
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 16,
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 38,
                                    height: 38,
                                    decoration: BoxDecoration(
                                      color: primary.withValues(alpha: 0.10),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Icon(
                                      Icons.info_outline_rounded,
                                      color: primary,
                                      size: 21,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      'درباره ما',
                                      textDirection: TextDirection.rtl,
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                        color: theme.colorScheme.onSurface,
                                      ),
                                    ),
                                  ),
                                  Icon(
                                    Icons.arrow_back_ios_rounded,
                                    size: 16,
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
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
                  padding: const EdgeInsets.only(
                    left: 20,
                    right: 20,
                    top: 8,
                    bottom: 30,
                  ),
                  child: Column(
                    children: [
                      OrnamentDivider(
                        color: AppColors.accent(context)
                            .withValues(alpha: 0.55),
                        width: 110,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'مفاتیح یمانی',
                        textDirection: TextDirection.rtl,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: theme.colorScheme.onSurfaceVariant.withValues(
                            alpha: 0.55,
                          ),
                          fontSize: 12,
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
    );
  }
}

// =============================================================
// هدر صفحه اصلی
// =============================================================
class _HomeHeader extends StatelessWidget {
  final Color primary;
  final bool isDark;
  final VoidCallback onSettings;
  final VoidCallback onSearch;

  const _HomeHeader({
    required this.primary,
    required this.isDark,
    required this.onSettings,
    required this.onSearch,
  });

  @override
  Widget build(BuildContext context) {
    final gold = AppColors.goldSoft;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadii.xxl),
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: AppColors.heroGradient(primary, isDark),
        ),
        boxShadow: AppShadows.glow(primary, alpha: isDark ? 0.18 : 0.26),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadii.xxl),
        child: Stack(
          children: [
            // نقش هندسی اسلامی با شفافیت کم
            const Positioned.fill(
              child: IslamicPattern(opacity: 0.07, tileSize: 44),
            ),

            // درخشش نرم گوشه
            Positioned(
              left: -60,
              top: -70,
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      Colors.white.withValues(alpha: 0.16),
                      Colors.white.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // دکمه‌های بالای هدر
                  Row(
                    children: [
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.14),
                          border: Border.all(
                            color: gold.withValues(alpha: 0.45),
                            width: 1.2,
                          ),
                        ),
                        child: const Icon(
                          Icons.menu_book_rounded,
                          color: Colors.white,
                          size: 25,
                        ),
                      ),
                      const Spacer(),
                      _GlassIconButton(
                        tooltip: 'تنظیمات',
                        icon: Icons.settings_rounded,
                        onPressed: onSettings,
                      ),
                      const SizedBox(width: 8),
                      _GlassIconButton(
                        tooltip: 'جستجو',
                        icon: Icons.search_rounded,
                        onPressed: onSearch,
                      ),
                      const SizedBox(width: 8),
                      Container(
                        width: 44,
                        height: 44,
                        decoration: _glassDecoration(),
                        child: const ThemeToggleButton(iconColor: Colors.white),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // عنوان
                  const Text(
                    'مفاتیح یمانی',
                    textDirection: TextDirection.rtl,
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      fontFamily: AppFonts.display,
                      color: Colors.white,
                      fontSize: 34,
                      height: 1.45,
                      letterSpacing: 0.2,
                    ),
                  ),

                  const SizedBox(height: 2),

                  Row(
                    textDirection: TextDirection.rtl,
                    children: [
                      OctagramMark(
                        size: 10,
                        color: gold.withValues(alpha: 0.9),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          'همراهی برای لحظه‌های دعا و نیایش',
                          textDirection: TextDirection.rtl,
                          textAlign: TextAlign.right,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.82),
                            fontSize: 14,
                            height: 1.8,
                          ),
                        ),
                      ),
                    ],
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

BoxDecoration _glassDecoration() {
  return BoxDecoration(
    color: Colors.white.withValues(alpha: 0.13),
    borderRadius: BorderRadius.circular(AppRadii.sm),
    border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
  );
}

class _GlassIconButton extends StatelessWidget {
  final String tooltip;
  final IconData icon;
  final VoidCallback onPressed;

  const _GlassIconButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      pressedScale: 0.9,
      child: Container(
        width: 44,
        height: 44,
        decoration: _glassDecoration(),
        child: IconButton(
          tooltip: tooltip,
          onPressed: onPressed,
          icon: Icon(icon, color: Colors.white, size: 22),
        ),
      ),
    );
  }
}

// =============================================================
// عنوان بخش
// =============================================================
class _SectionTitle extends StatelessWidget {
  final String title;
  final String subtitle;
  final Color primary;

  const _SectionTitle({
    required this.title,
    required this.subtitle,
    required this.primary,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        textDirection: TextDirection.rtl,
        children: [
          Container(
            width: 5,
            height: 30,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [primary, AppColors.accent(context)],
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
                  style: TextStyle(
                    color: cs.onSurface,
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  textDirection: TextDirection.rtl,
                  style: TextStyle(color: cs.onSurfaceVariant, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// =============================================================
// بنر ذکرشمار
// =============================================================
class _DhikrBanner extends StatelessWidget {
  final Color primary;
  final bool isDark;

  const _DhikrBanner({required this.primary, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return PressableScale(
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadii.lg),
          gradient: LinearGradient(
            begin: Alignment.centerRight,
            end: Alignment.centerLeft,
            colors: [
              primary.withValues(alpha: isDark ? 0.26 : 0.13),
              AppColors.gold.withValues(alpha: isDark ? 0.10 : 0.09),
            ],
          ),
          border: Border.all(color: primary.withValues(alpha: 0.20)),
          boxShadow: AppShadows.soft(context, strength: 0.8),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadii.lg),
          child: Stack(
            children: [
              Positioned(
                left: -10,
                top: -14,
                bottom: -14,
                width: 130,
                child: IslamicPattern(
                  color: primary,
                  opacity: isDark ? 0.10 : 0.08,
                  tileSize: 36,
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
                    padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
                    child: Row(
                      children: [
                        Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              begin: Alignment.topRight,
                              end: Alignment.bottomLeft,
                              colors: AppColors.heroGradient(primary, isDark),
                            ),
                            boxShadow: AppShadows.glow(primary, alpha: 0.22),
                          ),
                          child: const Icon(
                            Icons.fingerprint_rounded,
                            color: Colors.white,
                            size: 26,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                'ذکرشمار',
                                textDirection: TextDirection.rtl,
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                  color: theme.colorScheme.onSurface,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'صلوات و اذکار را با شمارنده ثبت کنید',
                                textDirection: TextDirection.rtl,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          Icons.arrow_back_ios_rounded,
                          size: 16,
                          color: theme.colorScheme.onSurfaceVariant,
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
