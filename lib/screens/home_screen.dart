import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/amal.dart';
import '../models/category.dart';
import '../models/dua.dart';
import '../models/quran.dart';
import '../models/ziyarat.dart';
import '../services/content_service.dart';
import '../services/favorite_service.dart';
import '../services/library_service.dart';
import '../theme/app_fonts.dart';
import '../theme/arabic_text.dart';
import '../widgets/empty_state.dart';
import '../widgets/motion.dart';
import '../widgets/shell_kit.dart';
import '../widgets/ui_kit.dart';
import 'about_screen.dart';
import 'app_shell.dart';
import 'category_screen.dart';
import 'dhikr_counter_screen.dart';
import 'favorites_screen.dart';
import 'quran_screen.dart';
import 'search_screen.dart';
import 'settings_screen.dart';

/// صفحه اصلی به‌صورت داشبورد: هدر فراگیر، پیشنهاد امروز، شبکه بنتو و چرخ‌وفلک‌ها
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final Future<List<Category>> _categoriesFuture = ContentService()
      .loadCategories();
  late final Future<LibraryData> _libFuture = Library.load();

  List<String> _recents = const [];
  Set<String> _favorites = const {};
  int _dhikrCount = 0;
  int _dhikrTarget = 100;
  String? _dhikrText;

  @override
  void initState() {
    super.initState();
    _refresh();
    AppEvents.changes.addListener(_refresh);
  }

  @override
  void dispose() {
    AppEvents.changes.removeListener(_refresh);
    super.dispose();
  }

  Future<void> _refresh() async {
    final prefs = await SharedPreferences.getInstance();
    final recents = await RecentService.get();
    final favs = await FavoriteService().getFavorites();
    if (!mounted) return;
    setState(() {
      _recents = recents;
      _favorites = favs;
      _dhikrCount = prefs.getInt('dhikr_count') ?? 0;
      _dhikrTarget = prefs.getInt('dhikr_target') ?? 100;
      _dhikrText = prefs.getString('dhikr_text');
    });
  }

  void _goTab(int tab, Widget fallback) {
    final shell = ShellScope.maybe(context);
    if (shell != null) {
      shell.goTo(tab);
    } else {
      Navigator.push(context, MaterialPageRoute(builder: (_) => fallback));
    }
  }

  void _push(Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  void _openCategory(Category c) {
    if (c.id == 'quran') {
      _goTab(AppShell.quran, const QuranScreen());
      return;
    }
    if (c.id == 'favorite') {
      _goTab(AppShell.favorites, const FavoritesScreen());
      return;
    }
    _push(CategoryScreen(category: c));
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Scaffold(
          backgroundColor: Brand.background(context),
          body: FutureBuilder<List<Object>>(
            future: Future.wait<Object>([_categoriesFuture, _libFuture]),
            builder: (context, snap) {
              if (snap.hasError) {
                return EmptyState(
                  icon: Icons.error_outline_rounded,
                  title: 'خطا در بارگذاری دسته‌بندی‌ها',
                  message: '${snap.error}',
                  isError: true,
                );
              }
              final cats = snap.data?[0] as List<Category>?;
              final lib = snap.data?[1] as LibraryData?;
              return EntranceScope(
                child: CustomScrollView(
                  physics: const BouncingScrollPhysics(),
                  slivers: [
                    SliverToBoxAdapter(
                      child: _HeroAndToday(
                        lib: lib,
                        onSearch: () =>
                            _goTab(AppShell.search, const SearchScreen()),
                        onSettings: () => _push(const SettingsScreen()),
                      ),
                    ),
                    if (cats == null || lib == null)
                      const SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 80),
                          child: SoftLoader(),
                        ),
                      )
                    else ...[
                      SliverToBoxAdapter(
                        child: StaggeredEntrance(
                          index: 2,
                          child: _Bento(
                            categories: cats,
                            lib: lib,
                            favoritesCount: _favorites
                                .where((k) => lib.find(k) != null)
                                .length,
                            onOpen: _openCategory,
                          ),
                        ),
                      ),
                      if (_recents.any((k) => lib.find(k) != null))
                        SliverToBoxAdapter(
                          child: StaggeredEntrance(
                            index: 3,
                            child: _RecentsCarousel(
                              items: [
                                for (final k in _recents)
                                  if (lib.find(k) != null) lib.find(k)!,
                              ],
                            ),
                          ),
                        ),
                      SliverToBoxAdapter(
                        child: StaggeredEntrance(
                          index: 4,
                          child: _DhikrWidget(
                            count: _dhikrCount,
                            target: _dhikrTarget,
                            text: _dhikrText,
                            onTap: () => _goTab(
                              AppShell.dhikr,
                              const DhikrCounterScreen(),
                            ),
                          ),
                        ),
                      ),
                      SliverToBoxAdapter(child: _PopularCarousel(lib: lib)),
                      SliverToBoxAdapter(
                        child: _SurahCarousel(
                          lib: lib,
                          onAll: () =>
                              _goTab(AppShell.quran, const QuranScreen()),
                        ),
                      ),
                      if (_favorites.any((k) => lib.find(k) != null))
                        SliverToBoxAdapter(
                          child: _FavoritesStrip(
                            items: [
                              for (final k in _favorites.toList().reversed)
                                if (lib.find(k) != null) lib.find(k)!,
                            ],
                            onAll: () => _goTab(
                              AppShell.favorites,
                              const FavoritesScreen(),
                            ),
                          ),
                        ),
                      SliverToBoxAdapter(
                        child: _Footer(
                          onAbout: () => _push(const AboutScreen()),
                        ),
                      ),
                    ],
                    SliverToBoxAdapter(
                      child: SizedBox(height: bottomSpace(context)),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

// =============================================================
// هدر فراگیر + کارت‌های «امروز»
// =============================================================
class _HeroAndToday extends StatelessWidget {
  final LibraryData? lib;
  final VoidCallback onSearch;
  final VoidCallback onSettings;

  const _HeroAndToday({
    required this.lib,
    required this.onSearch,
    required this.onSettings,
  });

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
    final g = _greeting(now);
    final top = MediaQuery.paddingOf(context).top;

    const todayH = 196.0 + 12 + 124;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
        StaggeredEntrance(
          index: 0,
          beginOffset: const Offset(0, -0.03),
          child: HeroPanel(
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(40),
            ),
            ornamentSize: 340,
            ornamentAlignment: const Alignment(-1.55, -0.35),
            showGoldEdge: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(20, top + 12, 20, 92),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _Logo(),
                      const Spacer(),
                      GlassButton(
                        tooltip: 'تنظیمات',
                        icon: Icons.tune_rounded,
                        onTap: onSettings,
                        size: 44,
                      ),
                      const SizedBox(width: 8),
                      const ThemeGlassButton(),
                    ],
                  ),
                  const SizedBox(height: 30),
                  Row(
                    children: [
                      Icon(g.icon, size: 18, color: Brand.goldLight),
                      const SizedBox(width: 7),
                      Text(
                        g.text,
                        style: const TextStyle(
                          color: Brand.goldLight,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                  const Text(
                    'مفاتیح یمانی',
                    style: TextStyle(
                      fontFamily: AppFonts.display,
                      color: Colors.white,
                      fontSize: 50,
                      height: 1.3,
                      shadows: [
                        Shadow(
                          color: Color(0x40000000),
                          blurRadius: 14,
                          offset: Offset(0, 5),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      HeroStat(
                        icon: Icons.wb_sunny_outlined,
                        label: persianDateLabel(now),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  _HeroSearch(onTap: onSearch),
                ],
              ),
            ),
          ),
        ),
            const SizedBox(height: todayH - 66 + 30),
          ],
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 30,
          height: todayH,
          child: StaggeredEntrance(
            index: 1,
            child: lib == null ? const SizedBox() : _Today(lib: lib!),
          ),
        ),
      ],
    );
  }
}

class _Logo extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 54,
      height: 54,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [Brand.goldLight, Brand.goldDeep],
        ),
        boxShadow: Brand.sh([
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.28),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ]),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Image.asset(
          'assets/images/logo.png',
          fit: BoxFit.cover,
          filterQuality: FilterQuality.medium,
        ),
      ),
    );
  }
}

class _HeroSearch extends StatelessWidget {
  final VoidCallback onTap;
  const _HeroSearch({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      pressedScale: 0.98,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 56,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            color: Colors.white.withValues(alpha: 0.13),
            border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
          ),
          child: Row(
            children: [
              const SizedBox(width: 10),
              const Icon(Icons.search_rounded, color: Colors.white, size: 24),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'جستجو در ادعیه، زیارات، اعمال و قرآن…',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.75),
                    fontSize: 14,
                  ),
                ),
              ),
              Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                    colors: [Brand.goldLight, Brand.gold],
                  ),
                ),
                child: const Icon(
                  Icons.arrow_forward_rounded,
                  size: 20,
                  color: Brand.tealInk,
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
// امروز: کارت ویژه بزرگ + دو کاشی
// =============================================================
class _Today extends StatelessWidget {
  final LibraryData lib;
  const _Today({required this.lib});

  int _sections(Object item) {
    if (item is Dua) return item.sections.length;
    if (item is Amal) return item.sections.length;
    if (item is Ziyarat) return item.sections.length;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final pick = TodayPick.dua(now);
    final featured = lib.find(pick.key);
    final ziy = lib.find(TodayPick.ziyarat(now));
    final hijri = HijriDate.from(now);
    final month = lib.find(TodayPick.monthAmal(hijri));
    final dark = Brand.isDark(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          if (featured != null)
            GradientCard(
              width: double.infinity,
              height: 196,
              radius: 30,
              ornament: 230,
              colors: dark
                  ? const [Color(0xffa8843f), Color(0xff6e5422), Color(0xff3d2e12)]
                  : const [Color(0xffd0a95c), Color(0xff9c7631), Color(0xff5e4519)],
              onTap: () => Item.open(context, featured),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          height: 28,
                          padding: const EdgeInsets.symmetric(horizontal: 11),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            color: Brand.tealDeep,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.auto_awesome_rounded,
                                size: 14,
                                color: Brand.goldLight,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                pick.eyebrow,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w900,
                                  height: 1.3,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '${faDigits(_sections(featured))} بند',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.7),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Text(
                      Item.title(featured),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: AppFonts.display,
                        color: Colors.white,
                        fontSize: 36,
                        height: 1.35,
                      ),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'وقتی برای نیایش؛ از همین‌جا شروع کنید',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.75),
                              fontSize: 12.5,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Container(
                          height: 40,
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            color: Colors.white,
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'شروع خواندن',
                                style: TextStyle(
                                  color: Color(0xff6e5422),
                                  fontWeight: FontWeight.w900,
                                  fontSize: 13,
                                ),
                              ),
                              SizedBox(width: 4),
                              Icon(
                                Icons.play_arrow_rounded,
                                size: 20,
                                color: Color(0xff6e5422),
                                textDirection: TextDirection.rtl,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 12),
          Row(
            children: [
              if (ziy != null)
                Expanded(
                  child: _MiniFeature(
                    eyebrow: 'زیارت امروز',
                    icon: Icons.mosque_rounded,
                    title: Item.title(ziy),
                    onTap: () => Item.open(context, ziy),
                    gold: false,
                  ),
                ),
              if (ziy != null && month != null) const SizedBox(width: 12),
              if (month != null)
                Expanded(
                  child: _MiniFeature(
                    eyebrow: 'ماه ${hijri.monthName}',
                    icon: Icons.nights_stay_rounded,
                    title: Item.title(month),
                    onTap: () => Item.open(context, month),
                    gold: true,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniFeature extends StatelessWidget {
  final String eyebrow;
  final String title;
  final IconData icon;
  final VoidCallback onTap;
  final bool gold;

  const _MiniFeature({
    required this.eyebrow,
    required this.title,
    required this.icon,
    required this.onTap,
    required this.gold,
  });

  @override
  Widget build(BuildContext context) {
    final dark = Brand.isDark(context);
    final accent = gold ? Brand.goldOf(context) : Brand.accent(context);
    return PressableScale(
      child: Container(
        height: 124,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          color: Brand.card(context),
          border: Border.all(color: Brand.hairline(context)),
          boxShadow: Brand.cardShadow(context),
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
                    left: -30,
                    top: -30,
                    width: 100,
                    height: 100,
                    child: CustomPaint(
                      painter: RosettePainter(
                        color: accent.withValues(alpha: dark ? 0.16 : 0.14),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 30,
                              height: 30,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: accent.withValues(alpha: 0.13),
                              ),
                              child: Icon(icon, size: 16, color: accent),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                eyebrow,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: accent,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        Text(
                          title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Brand.text(context),
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            height: 1.55,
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
    );
  }
}

// =============================================================
// شبکه بنتو دسته‌بندی‌ها
// =============================================================
class _Bento extends StatelessWidget {
  final List<Category> categories;
  final LibraryData lib;
  final int favoritesCount;
  final ValueChanged<Category> onOpen;

  const _Bento({
    required this.categories,
    required this.lib,
    required this.favoritesCount,
    required this.onOpen,
  });

  Category? _c(String id) {
    for (final c in categories) {
      if (c.id == id) return c;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final duas = _c('duas');
    final amal = _c('amal');
    final ziy = _c('ziyarat');
    final quran = _c('quran');
    final other = _c('other');
    final maaref = _c('maaref');
    final fav = _c('favorite');

    final nDuas = lib.duas.where((d) => d.category == 'duas').length;
    final nAmal = lib.amals.where((a) => a.category == 'amal').length;
    final nZiy = lib.ziyarat.where((z) => z.category == 'ziyarat').length;
    final nMaaref = lib.amals.where((a) => a.category == 'maaref').length;
    final nOther =
        lib.duas.where((d) => d.category == 'other').length +
        lib.amals.where((a) => a.category == 'other').length;

    Widget tile(
      Category? c, {
      required double height,
      required IconData icon,
      required String count,
      required _TileStyle style,
      String? glyph,
      String? blurb,
    }) {
      if (c == null) return const SizedBox.shrink();
      return _BentoTile(
        title: c.title,
        count: count,
        icon: icon,
        height: height,
        style: style,
        glyph: glyph,
        blurb: blurb,
        onTap: () => onOpen(c),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Padding(
            padding: EdgeInsets.only(bottom: 0),
            child: BlockHeader(caption: 'کتابخانه', title: 'کاوش در مفاتیح'),
          ),
          Row(
            children: [
              Expanded(
                child: tile(
                  duas,
                  height: 252,
                  icon: Icons.auto_stories_rounded,
                  count: '${faDigits(nDuas)} دعا',
                  style: _TileStyle.teal,
                  glyph: 'دعا',
                  blurb: 'ادعیه مشهور، روزانه، مناسبتی و حاجات',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  children: [
                    tile(
                      amal,
                      height: 120,
                      icon: Icons.calendar_month_rounded,
                      count: '${faDigits(nAmal)} عمل',
                      style: _TileStyle.light,
                    ),
                    const SizedBox(height: 12),
                    tile(
                      ziy,
                      height: 120,
                      icon: Icons.mosque_rounded,
                      count: '${faDigits(nZiy)} زیارت',
                      style: _TileStyle.ink,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          tile(
            quran,
            height: 116,
            icon: Icons.menu_book_rounded,
            count: '${faDigits(lib.quran.length)} سوره',
            style: _TileStyle.gold,
            glyph: 'القرآن الكريم',
          ),
          if (maaref != null) ...[
            const SizedBox(height: 12),
            tile(
              maaref,
              height: 108,
              icon: Icons.lightbulb_rounded,
              count: '${faDigits(nMaaref)} مورد',
              style: _TileStyle.ink,
              blurb: 'احادیث، سخنان و توصیه‌های اهل‌بیت',
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                flex: 5,
                child: tile(
                  other,
                  height: 108,
                  icon: Icons.auto_awesome_rounded,
                  count: '${faDigits(nOther)} مورد',
                  style: _TileStyle.light,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 4,
                child: tile(
                  fav,
                  height: 108,
                  icon: Icons.favorite_rounded,
                  count: favoritesCount == 0
                      ? 'خالی'
                      : '${faDigits(favoritesCount)} مورد',
                  style: _TileStyle.rose,
                ),
              ),
            ],
          ),
          const SizedBox(height: 30),
        ],
      ),
    );
  }
}

enum _TileStyle { teal, gold, ink, light, rose }

class _BentoTile extends StatelessWidget {
  final String title;
  final String count;
  final IconData icon;
  final double height;
  final _TileStyle style;
  final String? glyph;
  final String? blurb;
  final VoidCallback onTap;

  const _BentoTile({
    required this.title,
    required this.count,
    required this.icon,
    required this.height,
    required this.style,
    required this.onTap,
    this.glyph,
    this.blurb,
  });

  @override
  Widget build(BuildContext context) {
    final dark = Brand.isDark(context);
    final light = style == _TileStyle.light || style == _TileStyle.rose;
    final List<Color>? colors = switch (style) {
      _TileStyle.teal => dark
          ? const [Color(0xff1a7d6c), Color(0xff0d4a40), Color(0xff072d27)]
          : Palettes.teal,
      _TileStyle.gold => dark
          ? const [Color(0xffb8964f), Color(0xff7d6129), Color(0xff4a3a17)]
          : Palettes.gold,
      _TileStyle.ink => dark
          ? const [Color(0xff1d3832), Color(0xff13261f), Color(0xff0c1a16)]
          : const [Color(0xff2b4a43), Color(0xff16302a), Color(0xff0b1d19)],
      _ => null,
    };
    final fg = light ? Brand.text(context) : Colors.white;
    final sub = light
        ? Brand.textSoft(context)
        : Colors.white.withValues(alpha: 0.75);
    final iconColor = switch (style) {
      _TileStyle.rose => const Color(0xffd9534f),
      _TileStyle.light => Brand.accent(context),
      _ => Brand.goldLight,
    };

    final compact = height < 130;
    final content = Padding(
      padding: EdgeInsets.all(compact ? 14 : 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: compact ? 36 : 42,
                height: compact ? 36 : 42,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(compact ? 12 : 14),
                  color: light
                      ? iconColor.withValues(alpha: dark ? 0.16 : 0.10)
                      : Colors.white.withValues(alpha: 0.14),
                  border: light
                      ? null
                      : Border.all(
                          color: Brand.goldLight.withValues(alpha: 0.35),
                        ),
                ),
                child: Icon(icon, color: iconColor, size: compact ? 19 : 22),
              ),
              const Spacer(),
              Icon(
                Icons.arrow_outward_rounded,
                size: 20,
                color: light ? Brand.textMuted(context) : Colors.white70,
                textDirection: TextDirection.rtl,
              ),
            ],
          ),
          const Spacer(),
          if (blurb != null) ...[
            Text(
              blurb!,
              maxLines: 2,
              style: TextStyle(color: sub, fontSize: 12, height: 1.6),
            ),
            const SizedBox(height: 6),
          ],
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: fg,
              fontSize: height > 200 ? 26 : 17,
              fontWeight: FontWeight.w900,
              height: compact ? 1.3 : 1.4,
            ),
          ),
          Text(
            count,
            style: TextStyle(
              color: light ? Brand.goldOf(context) : Brand.goldLight,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              height: compact ? 1.3 : 1.5,
            ),
          ),
        ],
      ),
    );

    final glyphW = glyph == null
        ? null
        : Positioned(
            left: 14,
            bottom: glyph!.length > 4 ? 10 : 4,
            child: Text(
              glyph!,
              style: TextStyle(
                fontFamily: 'Amiri',
                fontSize: glyph!.length > 4 ? 40 : 76,
                height: 1.2,
                color: Colors.white.withValues(alpha: 0.16),
              ),
            ),
          );

    if (colors != null) {
      return SizedBox(
        height: height,
        child: GradientCard(
          width: double.infinity,
          height: height,
          colors: colors,
          ornament: height * 0.9,
          onTap: onTap,
          child: Stack(children: [?glyphW, content]),
        ),
      );
    }

    return PressableScale(
      child: Container(
        height: height,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(26),
          color: Brand.card(context),
          border: Border.all(color: Brand.hairline(context)),
          boxShadow: Brand.cardShadow(context),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(26),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              child: Stack(
                children: [
                  Positioned(
                    left: -36,
                    bottom: -40,
                    width: 120,
                    height: 120,
                    child: CustomPaint(
                      painter: RosettePainter(
                        color: Brand.goldOf(
                          context,
                        ).withValues(alpha: dark ? 0.12 : 0.16),
                      ),
                    ),
                  ),
                  content,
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
// ادامه مطالعه
// =============================================================
class _RecentsCarousel extends StatelessWidget {
  final List<Object> items;
  const _RecentsCarousel({required this.items});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const BlockHeader(caption: 'از همان‌جا که ماندید', title: 'ادامه مطالعه'),
        SizedBox(
          height: 112,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, i) {
              final item = items[i];
              return _RecentCard(item: item, first: i == 0);
            },
          ),
        ),
        const SizedBox(height: 30),
      ],
    );
  }
}

class _RecentCard extends StatelessWidget {
  final Object item;
  final bool first;
  const _RecentCard({required this.item, required this.first});

  @override
  Widget build(BuildContext context) {
    final accent = Brand.accent(context);
    return PressableScale(
      child: Container(
        width: 236,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          color: Brand.card(context),
          border: Border.all(
            color: first
                ? Brand.goldOf(context).withValues(alpha: 0.45)
                : Brand.hairline(context),
          ),
          boxShadow: Brand.cardShadow(context, k: 0.8),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(24),
            onTap: () => Item.open(context, item),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Container(
                    width: 56,
                    height: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      gradient: LinearGradient(
                        begin: Alignment.topRight,
                        end: Alignment.bottomLeft,
                        colors: Brand.hero(context),
                      ),
                    ),
                    child: Icon(Item.icon(item), color: Brand.goldLight),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          Item.kind(item),
                          style: TextStyle(
                            color: Brand.goldOf(context),
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          Item.title(item),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Brand.text(context),
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Icon(Icons.play_circle_fill_rounded,
                                size: 15, color: accent),
                            const SizedBox(width: 4),
                            Text(
                              'ادامه',
                              style: TextStyle(
                                color: accent,
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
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
          ),
        ),
      ),
    );
  }
}

// =============================================================
// ویجت ذکرشمار با حلقه پیشرفت
// =============================================================
class _DhikrWidget extends StatelessWidget {
  final int count;
  final int target;
  final String? text;
  final VoidCallback onTap;

  const _DhikrWidget({
    required this.count,
    required this.target,
    required this.text,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final dark = Brand.isDark(context);
    final progress = target <= 0
        ? 0.0
        : (count == 0
              ? 0.0
              : ((count % target) == 0 ? 1.0 : (count % target) / target));
    final rounds = target > 0 ? count ~/ target : 0;
    final dhikr = text ?? 'اللَّهُمَّ صَلِّ عَلَىٰ مُحَمَّدٍ وَآلِ مُحَمَّدٍ';

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 30),
      child: GradientCard(
        width: double.infinity,
        height: 158,
        radius: 30,
        ornament: 180,
        colors: dark
            ? const [Color(0xff173a33), Color(0xff0d241f), Color(0xff081512)]
            : const [Color(0xff21403a), Color(0xff13302a), Color(0xff0a1f1b)],
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(
                          Icons.fingerprint_rounded,
                          color: Brand.goldLight,
                          size: 18,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'ذکرشمار',
                          style: TextStyle(
                            color: Brand.goldLight,
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Text(
                      dhikr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: arabicFontOf(context),
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        height: 1.7,
                      ),
                    ),
                    Text(
                      'هدف ${faDigits(target)} • ${faDigits(rounds)} دور کامل',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.7),
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      height: 34,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(17),
                        color: Colors.white.withValues(alpha: 0.12),
                        border: Border.all(
                          color: Brand.goldLight.withValues(alpha: 0.35),
                        ),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'ادامه شمارش',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          SizedBox(width: 4),
                          Icon(
                            Icons.arrow_forward_rounded,
                            size: 16,
                            color: Brand.goldLight,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              TweenAnimationBuilder<double>(
                tween: Tween(end: progress),
                duration: const Duration(milliseconds: 700),
                curve: Curves.easeOutCubic,
                builder: (context, v, _) => ProgressRing(
                  value: v,
                  size: 112,
                  stroke: 9,
                  color: Brand.goldLight,
                  track: Colors.white.withValues(alpha: 0.12),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        faDigits(count),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                          height: 1.2,
                        ),
                      ),
                      Text(
                        'از ${faDigits(target)}',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.65),
                          fontSize: 11,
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
// پرخواننده‌ها
// =============================================================
class _PopularCarousel extends StatelessWidget {
  final LibraryData lib;
  const _PopularCarousel({required this.lib});

  static const _keys = [
    'dua:dua_kumayl',
    'ziyarat:ziyarat_ashura',
    'dua:dua_ahd',
    'dua:dua_tawassul',
    'dua:dua_nudba',
    'ziyarat:ziyarat_ale_yasin',
    'dua:dua_samat',
    'dua:dua_abu_hamza',
    'ziyarat:ziyarat_jamie_kabira',
    'dua:dua_sabah_ali',
    'dua:dua_mujir',
  ];

  @override
  Widget build(BuildContext context) {
    final items = [
      for (final k in _keys)
        if (lib.find(k) != null) lib.find(k)!,
    ];
    if (items.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const BlockHeader(caption: 'ادعیه و زیارات مشهور', title: 'پرخواننده‌ها'),
        SizedBox(
          height: 196,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, i) {
              final item = items[i];
              final pal = Palettes.all[i % Palettes.all.length];
              return GradientCard(
                width: 158,
                height: 196,
                colors: pal,
                ornament: 140,
                onTap: () => Item.open(context, item),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.16),
                        ),
                        child: Icon(
                          Item.icon(item),
                          size: 18,
                          color: Colors.white,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        Item.kind(item),
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.75),
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        Item.title(item),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 19,
                          fontWeight: FontWeight.w900,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 30),
      ],
    );
  }
}

// =============================================================
// سوره‌های منتخب
// =============================================================
class _SurahCarousel extends StatelessWidget {
  final LibraryData lib;
  final VoidCallback onAll;
  const _SurahCarousel({required this.lib, required this.onAll});

  static const featured = [36, 1, 97, 112, 78, 89, 91, 113, 114, 103];

  @override
  Widget build(BuildContext context) {
    final items = <QuranSurah>[
      for (final n in featured)
        if (lib.surah(n) != null) lib.surah(n)!,
    ];
    if (items.isEmpty) return const SizedBox.shrink();
    final dark = Brand.isDark(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BlockHeader(
          caption: 'قرآن کریم',
          title: 'سوره‌های منتخب',
          action: 'همه',
          onAction: onAll,
        ),
        SizedBox(
          height: 150,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, i) {
              final s = items[i];
              return PressableScale(
                child: Container(
                  width: 124,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(26),
                    color: Brand.card(context),
                    border: Border.all(color: Brand.hairline(context)),
                    boxShadow: Brand.cardShadow(context, k: 0.8),
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(26),
                      onTap: () => Item.open(context, s),
                      child: Stack(
                        children: [
                          Positioned(
                            top: 10,
                            left: 10,
                            child: StarBadge(
                              label: faDigits(s.number),
                              size: 30,
                              fontSize: 10,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(12, 30, 12, 12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Expanded(
                                  child: Center(
                                    child: Text(
                                      s.arabicName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontFamily: 'Amiri',
                                        fontSize: 26,
                                        height: 1.3,
                                        color: dark
                                            ? Brand.goldLight
                                            : Brand.goldDeep,
                                      ),
                                    ),
                                  ),
                                ),
                                Text(
                                  s.name,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Brand.text(context),
                                    fontWeight: FontWeight.w900,
                                    fontSize: 15,
                                  ),
                                ),
                                Text(
                                  '${faDigits(s.versesCount)} آیه',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Brand.textSoft(context),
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
              );
            },
          ),
        ),
        const SizedBox(height: 30),
      ],
    );
  }
}

// =============================================================
// نوار علاقه‌مندی‌ها
// =============================================================
class _FavoritesStrip extends StatelessWidget {
  final List<Object> items;
  final VoidCallback onAll;
  const _FavoritesStrip({required this.items, required this.onAll});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BlockHeader(
          caption: 'ذخیره‌شده‌های شما',
          title: 'علاقه‌مندی‌ها',
          action: 'همه',
          onAction: onAll,
        ),
        SizedBox(
          height: 52,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, i) {
              final item = items[i];
              return PressableScale(
                pressedScale: 0.95,
                child: Material(
                  color: Brand.card(context),
                  borderRadius: BorderRadius.circular(26),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(26),
                    onTap: () => Item.open(context, item),
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(16, 0, 8, 0),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(26),
                        border: Border.all(color: Brand.hairline(context)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: const Color(0xffd9534f)
                                  .withValues(alpha: 0.12),
                            ),
                            child: const Icon(
                              Icons.favorite_rounded,
                              size: 17,
                              color: Color(0xffd9534f),
                            ),
                          ),
                          const SizedBox(width: 10),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 210),
                            child: Text(
                              Item.title(item),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Brand.text(context),
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 30),
      ],
    );
  }
}

class _Footer extends StatelessWidget {
  final VoidCallback onAbout;
  const _Footer({required this.onAbout});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        PressableScale(
          child: GestureDetector(
            onTap: onAbout,
            child: Container(
              height: 46,
              padding: const EdgeInsets.symmetric(horizontal: 18),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(23),
                color: Brand.card(context),
                border: Border.all(color: Brand.hairline(context)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    size: 18,
                    color: Brand.accent(context),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'درباره برنامه و منابع',
                    style: TextStyle(
                      color: Brand.text(context),
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 18),
        OrnamentDivider(
          color: Brand.goldOf(context).withValues(alpha: 0.6),
          width: 120,
        ),
        const SizedBox(height: 8),
        Text(
          'مفاتیح یمانی',
          style: TextStyle(
            fontFamily: AppFonts.display,
            color: Brand.textMuted(context),
            fontSize: 16,
          ),
        ),
      ],
    );
  }
}
