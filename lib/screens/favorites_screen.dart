import 'package:flutter/material.dart';

import '../models/amal.dart';
import '../models/dua.dart';
import '../models/quran.dart';
import '../models/ziyarat.dart';
import '../services/favorite_service.dart';
import '../services/library_service.dart';
import '../widgets/empty_state.dart';
import '../widgets/motion.dart';
import '../widgets/shell_kit.dart';
import '../widgets/ui_kit.dart';

/// علاقه‌مندی‌ها: هدر جمع‌شونده، فیلتر نوع محتوا و شبکه کاشی‌ها
class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  LibraryData? _lib;
  List<Object> _items = const [];
  String _filter = 'all';
  Object? _error;

  @override
  void initState() {
    super.initState();
    _load();
    AppEvents.changes.addListener(_load);
  }

  @override
  void dispose() {
    AppEvents.changes.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final lib = await Library.load();
      final ids = await FavoriteService().getFavorites();
      if (!mounted) return;
      setState(() {
        _lib = lib;
        _items = [
          for (final k in ids.toList().reversed)
            if (lib.find(k) != null) lib.find(k)!,
        ];
      });
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  String _type(Object o) {
    if (o is QuranSurah) return 'quran';
    if (o is Ziyarat) return 'ziyarat';
    if (o is Dua) return o.category == 'other' ? 'other' : 'dua';
    if (o is Amal) return o.category == 'other' ? 'other' : 'amal';
    return 'all';
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    final canPop = Navigator.of(context).canPop();
    const types = [
      ('dua', 'ادعیه', Icons.auto_stories_rounded),
      ('amal', 'اعمال', Icons.calendar_month_rounded),
      ('ziyarat', 'زیارات', Icons.mosque_rounded),
      ('quran', 'قرآن', Icons.menu_book_rounded),
      ('other', 'ملحقات', Icons.auto_awesome_rounded),
    ];
    final counts = <String, int>{};
    for (final o in _items) {
      counts[_type(o)] = (counts[_type(o)] ?? 0) + 1;
    }
    final visible = _filter == 'all'
        ? _items
        : _items.where((o) => _type(o) == _filter).toList();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Brand.background(context),
        body: EntranceScope(
          resetKey: _filter,
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverPersistentHeader(
                pinned: true,
                delegate: CollapsingHero(
                  title: 'علاقه‌مندی‌ها',
                  eyebrow: 'ذخیره‌شده‌های شما',
                  icon: Icons.favorite_rounded,
                  topPadding: top,
                  canPop: canPop,
                  expandedHeight: 220,
                  subtitle: _items.isEmpty
                      ? 'مطالب محبوب خود را با لمس قلب ذخیره کنید'
                      : '${faDigits(_items.length)} مطلب ذخیره‌شده؛ تازه‌ترین‌ها در ابتدا',
                  actions: const [ThemeGlassButton()],
                ),
              ),
              if (_error != null)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: EmptyState(
                    icon: Icons.error_outline_rounded,
                    isError: true,
                    title: 'خطا در بارگذاری علاقه‌مندی‌ها',
                    message: '$_error',
                  ),
                )
              else if (_lib == null)
                const SliverFillRemaining(child: SoftLoader())
              else if (_items.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Padding(
                    padding: EdgeInsets.only(bottom: bottomSpace(context)),
                    child: _Empty(
                      onExplore: () => ShellScope.maybe(context)?.goTo(0),
                    ),
                  ),
                )
              else ...[
                const SliverToBoxAdapter(child: SizedBox(height: 12)),
                SliverPersistentHeader(
                  pinned: true,
                  delegate: ChipBarDelegate(
                    background: Brand.background(context),
                    child: PillRow(
                      children: [
                        ChoicePill(
                          label: 'همه',
                          icon: Icons.apps_rounded,
                          selected: _filter == 'all',
                          count: _items.length,
                          onTap: () => setState(() => _filter = 'all'),
                        ),
                        for (final t in types)
                          if ((counts[t.$1] ?? 0) > 0)
                            ChoicePill(
                              label: t.$2,
                              icon: t.$3,
                              selected: _filter == t.$1,
                              count: counts[t.$1],
                              onTap: () => setState(() => _filter = t.$1),
                            ),
                      ],
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
                  sliver: SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          mainAxisExtent: 158,
                        ),
                    delegate: SliverChildBuilderDelegate((context, i) {
                      final o = visible[i];
                      return ContentTile(
                        key: ValueKey(Item.key(o)),
                        index: i,
                        title: Item.title(o),
                        icon: Item.icon(o),
                        favoriteId: Item.key(o),
                        meta: Item.kind(o),
                        onTap: () => Item.open(context, o),
                      );
                    }, childCount: visible.length),
                  ),
                ),
              ],
              SliverToBoxAdapter(child: SizedBox(height: bottomSpace(context))),
            ],
          ),
        ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  final VoidCallback onExplore;
  const _Empty({required this.onExplore});

  @override
  Widget build(BuildContext context) {
    final gold = Brand.goldOf(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 150,
              height: 150,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CustomPaint(
                    size: const Size.square(150),
                    painter: RosettePainter(color: gold.withValues(alpha: 0.4)),
                  ),
                  Container(
                    width: 74,
                    height: 74,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topRight,
                        end: Alignment.bottomLeft,
                        colors: Brand.hero(context),
                      ),
                    ),
                    child: const Icon(
                      Icons.favorite_rounded,
                      color: Brand.goldLight,
                      size: 32,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'هنوز محتوایی به علاقه‌مندی‌ها اضافه نشده است.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Brand.text(context),
                fontWeight: FontWeight.w900,
                fontSize: 17,
                height: 1.6,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'با لمس آیکون قلب، محتوا را اینجا ذخیره کنید.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Brand.textSoft(context), fontSize: 13),
            ),
            const SizedBox(height: 20),
            PressableScale(
              child: FilledButton.icon(
                onPressed: onExplore,
                icon: const Icon(Icons.explore_rounded),
                label: const Text('کاوش در مفاتیح'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
