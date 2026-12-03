import 'package:flutter/material.dart';

import '../models/amal.dart';
import '../models/category.dart';
import '../models/dua.dart';
import '../services/library_service.dart';
import '../utils/persian_sort.dart';
import '../widgets/empty_state.dart';
import '../widgets/motion.dart';
import '../widgets/shell_kit.dart';
import '../widgets/ui_kit.dart';
import 'favorites_screen.dart';
import 'quran_screen.dart';

/// صفحه دسته (ادعیه، اعمال، زیارات، ملحقات): هدر بزرگ جمع‌شونده،
/// برگزیده‌های افقی، فیلتر چسبان زیرمجموعه‌ها و شبکه کاشی‌ها
class CategoryScreen extends StatefulWidget {
  final Category category;

  const CategoryScreen({super.key, required this.category});

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _Chip {
  final String id;
  final String title;
  final IconData icon;
  final int count;
  const _Chip(this.id, this.title, this.icon, this.count);
}

class _Entry {
  final Object item;
  final String sub;
  const _Entry(this.item, this.sub);
}

class _CategoryScreenState extends State<CategoryScreen> {
  late final Future<LibraryData> _future = Library.load();

  /// null یعنی «همه»
  String? _selected;

  String get _id => widget.category.id;

  @override
  Widget build(BuildContext context) {
    if (_id == 'quran') return const QuranScreen();
    if (_id == 'favorite') return const FavoritesScreen();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: PopScope(
        canPop: _selected == null,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop && _selected != null) setState(() => _selected = null);
        },
        child: Scaffold(
          backgroundColor: Brand.background(context),
          body: FutureBuilder<LibraryData>(
            future: _future,
            builder: (context, snap) {
              if (snap.hasError) {
                return EmptyState(
                  icon: Icons.error_outline_rounded,
                  isError: true,
                  title: 'خطا در بارگذاری ${widget.category.title}',
                  message: '${snap.error}',
                );
              }
              return _body(snap.data);
            },
          ),
        ),
      ),
    );
  }

  // ----------------------------------------------------------
  // داده‌ها
  // ----------------------------------------------------------
  List<_Entry> _entries(LibraryData lib) {
    switch (_id) {
      case 'duas':
        return [
          for (final d in lib.duas)
            if (d.category == _id) _Entry(d, d.subcategory.trim()),
        ];
      case 'amal':
      case 'maaref':
        return [
          for (final a in lib.amals)
            if (a.category == _id) _Entry(a, a.subcategory.trim()),
        ];
      case 'ziyarat':
        return [
          for (final z in lib.ziyarat)
            if (z.category == _id) _Entry(z, z.subcategory.trim()),
        ];
      case 'other':
        final items = sortByPersianTitle<Object>(
          <Object>[
            ...lib.duas.where((d) => d.category == 'other'),
            ...lib.amals.where((a) => a.category == 'other'),
          ],
          Item.title,
        );
        return [
          for (final i in items)
            _Entry(
              i,
              (i is Dua ? i.subcategory : (i as Amal).subcategory).trim(),
            ),
        ];
    }
    return const [];
  }

  String _otherLabel() {
    switch (_id) {
      case 'duas':
        return 'سایر دعاها';
      case 'amal':
        return 'سایر اعمال';
      case 'ziyarat':
        return 'سایر زیارات';
      case 'maaref':
        return 'سایر احادیث و توصیه‌ها';
    }
    return 'سایر';
  }

  List<_Chip> _chips(List<_Entry> entries) {
    final counts = <String, int>{};
    for (final e in entries) {
      counts[e.sub] = (counts[e.sub] ?? 0) + 1;
    }
    final chips = <_Chip>[];
    final used = <String>{};
    // زیرمجموعه‌های تعریف‌شده در categories.json به همان ترتیب
    for (final s in widget.category.subcategories) {
      if ((counts[s.id] ?? 0) == 0 && _id != 'duas' && _id != 'ziyarat') {
        continue;
      }
      chips.add(_Chip(s.id, s.title, _iconFor(s.icon, s.id), counts[s.id] ?? 0));
      used.add(s.id);
    }
    // زیرمجموعه‌های دیگری که در داده‌ها وجود دارند
    final rest = counts.keys.where((k) => k.isNotEmpty && !used.contains(k)).toList()
      ..sort();
    for (final k in rest) {
      chips.add(_Chip(k, k, _amalIcon(k), counts[k]!));
    }
    if ((counts[''] ?? 0) > 0) {
      chips.add(_Chip('', _otherLabel(), Icons.more_horiz_rounded, counts['']!));
    }
    return chips;
  }

  String _subTitle(String sub) {
    if (sub.isEmpty) return _otherLabel();
    for (final s in widget.category.subcategories) {
      if (s.id == sub) return s.title;
    }
    return sub;
  }

  ({String eyebrow, IconData icon, String glyph, String unit, String? featured})
  _meta() {
    switch (_id) {
      case 'duas':
        return (
          eyebrow: 'دعا و نیایش',
          icon: Icons.auto_stories_rounded,
          glyph: 'دعاء',
          unit: 'دعا',
          featured: 'مشهور',
        );
      case 'amal':
        return (
          eyebrow: 'اعمال و مناسبت‌ها',
          icon: Icons.calendar_month_rounded,
          glyph: 'أعمال',
          unit: 'عمل',
          featured: 'اعمال ماهانه',
        );
      case 'ziyarat':
        return (
          eyebrow: 'زیارت‌نامه‌ها',
          icon: Icons.mosque_rounded,
          glyph: 'زيارة',
          unit: 'زیارت',
          featured: 'مشهور',
        );
      case 'maaref':
        return (
          eyebrow: 'احادیث، سخنان و توصیه‌ها',
          icon: Icons.lightbulb_rounded,
          glyph: 'حديث',
          unit: 'مورد',
          featured: null,
        );
    }
    return (
      eyebrow: 'ادعیه و اعمال تکمیلی',
      icon: Icons.auto_awesome_rounded,
      glyph: 'ملحقات',
      unit: 'مورد',
      featured: null,
    );
  }

  // ----------------------------------------------------------
  // رابط
  // ----------------------------------------------------------
  Widget _body(LibraryData? lib) {
    final top = MediaQuery.paddingOf(context).top;
    final meta = _meta();
    final entries = lib == null ? const <_Entry>[] : _entries(lib);
    final chips = _chips(entries);
    final visible = _selected == null
        ? entries
        : entries.where((e) => e.sub == _selected).toList();
    final featured = meta.featured == null
        ? const <_Entry>[]
        : entries.where((e) => e.sub == meta.featured).take(10).toList();

    return EntranceScope(
      resetKey: _selected,
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverPersistentHeader(
            pinned: true,
            delegate: CollapsingHero(
              title: _selected == null
                  ? widget.category.title
                  : _subTitle(_selected!),
              eyebrow: _selected == null ? meta.eyebrow : widget.category.title,
              icon: meta.icon,
              topPadding: top,
              canPop: true,
              onBack: () {
                if (_selected != null) {
                  setState(() => _selected = null);
                } else {
                  Navigator.of(context).maybePop();
                }
              },
              expandedHeight: 236,
              bigGlyph: meta.glyph,
              actions: const [ThemeGlassButton()],
              footer: lib == null
                  ? null
                  : ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 22),
                      children: [
                        HeroStat(
                          icon: meta.icon,
                          label: '${faDigits(visible.length)} ${meta.unit}',
                        ),
                        const SizedBox(width: 8),
                        HeroStat(
                          icon: Icons.layers_rounded,
                          label: '${faDigits(chips.length)} بخش',
                        ),
                      ],
                    ),
            ),
          ),
          if (lib == null)
            const SliverFillRemaining(child: SoftLoader())
          else ...[
            if (_selected == null && featured.length >= 3) ...[
              const SliverToBoxAdapter(child: SizedBox(height: 22)),
              SliverToBoxAdapter(
                child: BlockHeader(
                  caption: 'برگزیده‌ها',
                  title: _subTitle(meta.featured!),
                  action: 'همه',
                  onAction: () => setState(() => _selected = meta.featured),
                ),
              ),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 168,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: featured.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 12),
                    itemBuilder: (context, i) {
                      final item = featured[i].item;
                      return GradientCard(
                        width: 176,
                        height: 168,
                        colors: Palettes.all[i % Palettes.all.length],
                        ornament: 130,
                        onTap: () => _open(item),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Item.icon(item),
                                color: Brand.goldLight,
                                size: 22,
                              ),
                              const Spacer(),
                              Text(
                                Item.title(item),
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 17,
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
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 10)),
            ] else
              const SliverToBoxAdapter(child: SizedBox(height: 10)),
            SliverPersistentHeader(
              pinned: true,
              delegate: ChipBarDelegate(
                background: Brand.background(context),
                height: 66,
                child: PillRow(
                  children: [
                    ChoicePill(
                      label: 'همه',
                      icon: Icons.apps_rounded,
                      selected: _selected == null,
                      count: entries.length,
                      onTap: () => setState(() => _selected = null),
                    ),
                    for (final c in chips)
                      ChoicePill(
                        label: c.title,
                        icon: c.icon,
                        selected: _selected == c.id,
                        count: c.count,
                        onTap: () => setState(() => _selected = c.id),
                      ),
                  ],
                ),
              ),
            ),
            if (visible.isEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.only(top: 40),
                  child: EmptyState(
                    icon: Icons.auto_stories_outlined,
                    title: switch (_id) {
                      'duas' => 'هنوز دعایی در این زیرمجموعه اضافه نشده است.',
                      'amal' => 'هنوز عملی در این زیرمجموعه اضافه نشده است.',
                      'ziyarat' =>
                        'هنوز زیارتی در این زیرمجموعه اضافه نشده است.',
                      _ => 'هنوز موردی در ملحقات اضافه نشده است.',
                    },
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    mainAxisExtent: 158,
                  ),
                  delegate: SliverChildBuilderDelegate((context, i) {
                    final e = visible[i];
                    return ContentTile(
                      index: i,
                      title: Item.title(e.item),
                      icon: Item.icon(e.item),
                      favoriteId: Item.key(e.item),
                      meta: _selected == null
                          ? _subTitle(e.sub)
                          : Item.kind(e.item),
                      onTap: () => _open(e.item),
                    );
                  }, childCount: visible.length),
                ),
              ),
          ],
          SliverToBoxAdapter(child: SizedBox(height: bottomSpace(context))),
        ],
      ),
    );
  }

  Future<void> _open(Object item) async {
    await Item.open(context, item);
    if (mounted) setState(() {});
  }

  // ----------------------------------------------------------
  // آیکون‌ها
  // ----------------------------------------------------------
  IconData _iconFor(String icon, String id) {
    switch (icon) {
      case 'auto_stories':
        return Icons.auto_stories_rounded;
      case 'today':
        return Icons.today_rounded;
      case 'event':
        return Icons.event_rounded;
      case 'volunteer_activism':
        return Icons.volunteer_activism_rounded;
      case 'person':
        return Icons.person_rounded;
      case 'view_week':
        return Icons.view_week_rounded;
      case 'calendar_month':
        return Icons.calendar_month_rounded;
      case 'mosque':
        return Icons.mosque_rounded;
      case 'groups':
        return Icons.groups_rounded;
      case 'more':
        return Icons.more_horiz_rounded;
    }
    return _amalIcon(id);
  }

  IconData _amalIcon(String subcategory) {
    switch (subcategory) {
      case 'تعقیبات نماز':
      case 'نمازها':
      case 'نمازهای مستحب':
        return Icons.mosque_rounded;
      case 'اذکار و محافظت':
      case 'حرز و حفاظت':
      case 'عوذه و حفاظت':
      case 'حفظ':
        return Icons.shield_rounded;
      case 'سجده شکر':
      case 'حاجات':
      case 'اعمال حاجات':
      case 'حاجت و درمان':
        return Icons.volunteer_activism_rounded;
      case 'اعمال روزانه':
        return Icons.today_rounded;
      case 'اعمال هفتگی':
      case 'جمعه و ایام هفته':
      case 'هفتگی':
        return Icons.view_week_rounded;
      case 'اعمال ماهانه':
      case 'رجب':
      case 'شعبان':
      case 'رمضان':
      case 'شوال':
      case 'ذی‌القعده':
      case 'ذی‌الحجه':
      case 'محرم':
      case 'صفر':
      case 'ربیع‌الاول':
      case 'ربیع‌الثانی':
        return Icons.nights_stay_rounded;
      case 'اعمال مناسبتی':
      case 'مناسبتی':
        return Icons.event_rounded;
      case 'ماه‌های قمری و رومی':
        return Icons.date_range_rounded;
      case 'اذکار':
      case 'صلوات':
      case 'صلوات‌ها':
        return Icons.blur_circular_rounded;
      case 'مناجات':
        return Icons.favorite_outline_rounded;
      case 'میت و احتضار':
        return Icons.spa_outlined;
      case 'استخاره':
        return Icons.help_outline_rounded;
      case 'رزق':
        return Icons.savings_outlined;
      case 'قرآن':
        return Icons.menu_book_rounded;
      case 'ملحقات':
        return Icons.auto_awesome_rounded;
    }
    return Icons.auto_stories_rounded;
  }
}

