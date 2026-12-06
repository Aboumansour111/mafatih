import 'package:flutter/material.dart';

import '../models/amal.dart';
import '../models/category.dart';
import '../models/dua.dart';
import '../models/quran.dart';
import '../models/ziyarat.dart';
import '../services/content_service.dart';
import '../services/library_service.dart';
import '../theme/app_tokens.dart';
import '../theme/app_fonts.dart';
import '../widgets/empty_state.dart';
import '../widgets/motion.dart';
import '../widgets/shell_kit.dart';
import '../widgets/ui_kit.dart';
import 'app_shell.dart';
import 'category_screen.dart';
import 'quran_screen.dart';

enum SearchMode { titleOnly, titleAndContent }

enum SearchResultType { dua, ziyarat, quran, amal }

class SearchResult {
  final String title;
  final String subtitle;
  final SearchResultType type;
  final dynamic data;

  SearchResult({
    required this.title,
    required this.subtitle,
    required this.type,
    required this.data,
  });
}

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();

  SearchMode _mode = SearchMode.titleOnly;

  List<Dua> _duas = [];
  List<Ziyarat> _ziyarats = [];
  List<QuranSurah> _quran = [];
  List<Amal> _amals = [];

  List<SearchResult> _results = [];

  bool _loading = true;

  final FocusNode _focus = FocusNode();
  SearchResultType? _typeFilter;
  List<String> _recent = const [];
  List<Category> _categories = const [];

  @override
  void initState() {
    super.initState();
    _loadContent();
    _loadRecent();
    ContentService().loadCategories().then((c) {
      if (mounted) setState(() => _categories = c);
    });
    _focus.addListener(() {
      if (mounted) setState(() {});
    });
  }

  Future<void> _loadRecent() async {
    final r = await RecentSearches.get();
    if (mounted) setState(() => _recent = r);
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _loadContent() async {
    try {
      final lib = await Library.load();

      if (!mounted) return;

      setState(() {
        _duas = lib.duas;
        _ziyarats = lib.ziyarat;
        _quran = lib.quran;
        _amals = lib.amals;
        _loading = false;
      });
      if (_controller.text.trim().isNotEmpty) _search(_controller.text);
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _loading = false;
      });
    }
  }

  String _normalize(String text) {
    return text
        .trim()
        .toLowerCase()
        .replaceAll('ي', 'ی')
        .replaceAll('ى', 'ی')
        .replaceAll('ك', 'ک')
        .replaceAll('ة', 'ه')
        .replaceAll('ۀ', 'ه')
        .replaceAll('ؤ', 'و')
        .replaceAll('إ', 'ا')
        .replaceAll('أ', 'ا')
        .replaceAll('ٱ', 'ا')
        .replaceAll(RegExp(r'[\u064B-\u065F\u0670]'), '')
        .replaceAll('\u200c', ' ')
        .replaceAll(RegExp(r'\s+'), ' ');
  }

  bool _contains(String text, String query) {
    return _normalize(text).contains(_normalize(query));
  }


  /// مسیر بخشِ هر نتیجه (مثلاً «اعمال • ماه رمضان») تا ردیف‌های هم‌نام از هم جدا شوند.
  String _sectionPath(String fallback, String category, String subcategory) {
    Category? cat;
    for (final c in _categories) {
      if (c.id == category) {
        cat = c;
        break;
      }
    }
    final head = cat?.title ?? fallback;
    var sub = subcategory.trim();
    if (cat != null) {
      for (final sc in cat.subcategories) {
        if (sc.id == sub) {
          sub = sc.title;
          break;
        }
      }
    }
    if (sub.isEmpty) return head;
    if (sub.contains(head)) return sub;
    return '$head • $sub';
  }
  void _search(String value) {
    final query = value.trim();

    if (query.isEmpty) {
      setState(() {
        _results = [];
        _typeFilter = null;
      });
      return;
    }

    final results = <SearchResult>[];

    // دعاها
    for (final dua in _duas) {
      bool matched = _contains(dua.title, query);

      if (_mode == SearchMode.titleAndContent && !matched) {
        for (final section in dua.sections) {
          if (_contains(section.arabic, query) ||
              _contains(section.translation, query)) {
            matched = true;
            break;
          }
        }
      }

      if (matched) {
        results.add(
          SearchResult(
            title: dua.title,
            subtitle: _sectionPath('دعا', dua.category, dua.subcategory),
            type: SearchResultType.dua,
            data: dua,
          ),
        );
      }
    }

    // اعمال
    for (final amal in _amals) {
      bool matched = _contains(amal.title, query);

      if (_mode == SearchMode.titleAndContent && !matched) {
        for (final section in amal.sections) {
          if (_contains(section.arabic, query) ||
              _contains(section.translation, query)) {
            matched = true;
            break;
          }
        }
      }

      if (matched) {
        results.add(
          SearchResult(
            title: amal.title,
            subtitle: _sectionPath('اعمال', amal.category, amal.subcategory),
            type: SearchResultType.amal,
            data: amal,
          ),
        );
      }
    }

    // زیارت‌ها
    for (final ziyarat in _ziyarats) {
      bool matched = _contains(ziyarat.title, query);

      if (_mode == SearchMode.titleAndContent && !matched) {
        for (final section in ziyarat.sections) {
          if (_contains(section.arabic, query) ||
              _contains(section.translation, query)) {
            matched = true;
            break;
          }
        }
      }

      if (matched) {
        results.add(
          SearchResult(
            title: ziyarat.title,
            subtitle: _sectionPath('زیارت', ziyarat.category, ziyarat.subcategory),
            type: SearchResultType.ziyarat,
            data: ziyarat,
          ),
        );
      }
    }

    // قرآن
    for (final surah in _quran) {
      bool matched =
          _contains(surah.name, query) || _contains(surah.arabicName, query);

      if (_mode == SearchMode.titleAndContent && !matched) {
        for (final verse in surah.verses) {
          if (_contains(verse.arabic, query) ||
              _contains(verse.translation, query)) {
            matched = true;
            break;
          }
        }
      }

      if (matched) {
        results.add(
          SearchResult(
            title: surah.name,
            subtitle: 'قرآن کریم • سوره ${surah.number}',
            type: SearchResultType.quran,
            data: surah,
          ),
        );
      }
    }

    setState(() {
      _results = results;
      if (_typeFilter != null && !results.any((r) => r.type == _typeFilter)) {
        _typeFilter = null;
      }
    });
  }

  void _changeSearchMode(SearchMode mode) {
    setState(() {
      _mode = mode;
    });

    if (_controller.text.trim().isNotEmpty) {
      _search(_controller.text);
    }
  }

  void _clearSearch() {
    _controller.clear();

    setState(() {
      _results = [];
      _typeFilter = null;
    });
  }

  void _openResult(SearchResult result) {
    RecentSearches.add(_controller.text).then((_) => _loadRecent());
    _focus.unfocus();
    Item.open(context, result.data as Object);
  }

  void _useQuery(String q) {
    _controller.text = q;
    _controller.selection = TextSelection.collapsed(offset: q.length);
    _search(q);
    RecentSearches.add(q).then((_) => _loadRecent());
  }

  static const _suggestions = [
    'کمیل',
    'عاشورا',
    'توسل',
    'ندبه',
    'عهد',
    'جامعه کبیره',
    'یس',
    'صلوات',
    'حرز',
    'جوشن',
    'نماز شب',
    'استخاره',
  ];

  static const _groups = [
    (SearchResultType.dua, 'ادعیه', Icons.auto_stories_rounded),
    (SearchResultType.amal, 'اعمال', Icons.calendar_month_rounded),
    (SearchResultType.ziyarat, 'زیارات', Icons.mosque_rounded),
    (SearchResultType.quran, 'قرآن کریم', Icons.menu_book_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.of(context).canPop();
    final top = MediaQuery.paddingOf(context).top;
    final query = _controller.text.trim();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Brand.background(context),
        body: GestureDetector(
          onTap: () => _focus.unfocus(),
          behavior: HitTestBehavior.translucent,
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              SliverToBoxAdapter(child: _header(context, top, canPop)),
              SliverPersistentHeader(
                pinned: true,
                delegate: ChipBarDelegate(
                  background: Brand.background(context),
                  height: 84,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                    child: _field(context, canPop),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
                  child: PillSelector<SearchMode>(
                    value: _mode,
                    onChanged: _changeSearchMode,
                    segments: const [
                      PillSegment(
                        value: SearchMode.titleOnly,
                        label: 'فقط در عنوان‌ها',
                        icon: Icons.title_rounded,
                      ),
                      PillSegment(
                        value: SearchMode.titleAndContent,
                        label: 'عنوان و محتوا',
                        icon: Icons.manage_search_rounded,
                      ),
                    ],
                  ),
                ),
              ),
              if (_loading)
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.only(top: 60),
                    child: SoftLoader(),
                  ),
                )
              else if (query.isEmpty)
                ..._idle(context)
              else if (_results.isEmpty)
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.only(top: 30),
                    child: EmptyState(
                      icon: Icons.search_off_rounded,
                      title: 'نتیجه‌ای پیدا نشد',
                      message:
                          'عبارت دیگری را امتحان کنید یا جستجو در محتوا را فعال کنید.',
                    ),
                  ),
                )
              else
                ..._resultSlivers(context, query),
              SliverToBoxAdapter(child: SizedBox(height: bottomSpace(context))),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context, double top, bool canPop) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20, top + 12, 20, 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (canPop) ...[
            Material(
              color: Brand.card(context),
              shape: const CircleBorder(),
              child: IconButton(
                tooltip: 'بازگشت',
                onPressed: () => Navigator.of(context).maybePop(),
                icon: Icon(
                  Icons.arrow_back_rounded,
                  color: Brand.text(context),
                ),
              ),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'کتابخانه را بگردید',
                  style: TextStyle(
                    color: Brand.goldOf(context),
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  'جستجو',
                  style: TextStyle(
                    fontFamily: AppFonts.display,
                    color: Brand.text(context),
                    fontSize: 40,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              _loading
                  ? ''
                  : '${faDigits(_duas.length + _amals.length + _ziyarats.length + _quran.length)} مطلب',
              style: TextStyle(
                color: Brand.textMuted(context),
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _field(BuildContext context, bool canPop) {
    final dark = Brand.isDark(context);
    final focused = _focus.hasFocus;
    return AnimatedContainer(
      duration: AppMotion.medium,
      height: 60,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        color: Brand.card(context),
        border: Border.all(
          color: focused
              ? Brand.accent(context).withValues(alpha: 0.6)
              : Brand.hairline(context),
          width: focused ? 1.6 : 1,
        ),
        boxShadow: Brand.cardShadow(context, k: dark ? 0.6 : 1),
      ),
      child: Row(
        children: [
          const SizedBox(width: 18),
          Icon(Icons.search_rounded, color: Brand.accent(context), size: 26),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: _controller,
              focusNode: _focus,
              autofocus: canPop,
              textInputAction: TextInputAction.search,
              onChanged: _search,
              onSubmitted: (v) {
                RecentSearches.add(v).then((_) => _loadRecent());
              },
              style: TextStyle(
                color: Brand.text(context),
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
              decoration: InputDecoration(
                isDense: true,
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
                hintText: 'دعا، زیارت، عمل یا سوره…',
                hintStyle: TextStyle(
                  color: Brand.textMuted(context),
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
          ),
          if (_controller.text.isNotEmpty)
            IconButton(
              tooltip: 'پاک کردن',
              onPressed: _clearSearch,
              icon: Icon(
                Icons.cancel_rounded,
                color: Brand.textMuted(context),
              ),
            )
          else
            const SizedBox(width: 12),
        ],
      ),
    );
  }

  // ----------------------------------------------------------
  // حالت بدون عبارت: اخیر، پیشنهادها، مرور سریع
  // ----------------------------------------------------------
  List<Widget> _idle(BuildContext context) {
    Widget chips(List<String> items, IconData icon) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final q in items)
            ChoicePill(
              label: q,
              icon: icon,
              selected: false,
              onTap: () => _useQuery(q),
            ),
        ],
      ),
    );

    return [
      if (_recent.isNotEmpty) ...[
        SliverToBoxAdapter(
          child: BlockHeader(
            title: 'جستجوهای اخیر',
            action: 'پاک کردن',
            onAction: () async {
              await RecentSearches.clear();
              _loadRecent();
            },
          ),
        ),
        SliverToBoxAdapter(child: chips(_recent, Icons.history_rounded)),
        const SliverToBoxAdapter(child: SizedBox(height: 26)),
      ],
      const SliverToBoxAdapter(
        child: BlockHeader(caption: 'پیشنهاد برای شما', title: 'پرجستجوها'),
      ),
      SliverToBoxAdapter(child: chips(_suggestions, Icons.north_west_rounded)),
      const SliverToBoxAdapter(child: SizedBox(height: 28)),
      const SliverToBoxAdapter(child: BlockHeader(title: 'مرور بر اساس دسته')),
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        sliver: SliverGrid(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            mainAxisExtent: 92,
          ),
          delegate: SliverChildListDelegate([
            for (final (i, g) in _groups.indexed)
              GradientCard(
                width: double.infinity,
                height: 92,
                radius: 24,
                ornament: 110,
                colors: Palettes.all[i],
                onTap: () => _browse(g.$1),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Icon(g.$3, color: Colors.white, size: 24),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              g.$2,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            Text(
                              '${faDigits(_countOf(g.$1))} مطلب',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.75),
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
          ]),
        ),
      ),
    ];
  }

  int _countOf(SearchResultType t) {
    switch (t) {
      case SearchResultType.dua:
        return _duas.where((d) => d.category == 'duas').length;
      case SearchResultType.amal:
        return _amals.where((a) => a.category == 'amal').length;
      case SearchResultType.ziyarat:
        return _ziyarats.where((z) => z.category == 'ziyarat').length;
      case SearchResultType.quran:
        return _quran.length;
    }
  }

  void _browse(SearchResultType t) {
    if (t == SearchResultType.quran) {
      final shell = ShellScope.maybe(context);
      if (shell != null) {
        shell.goTo(AppShell.quran);
      } else {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const QuranScreen()),
        );
      }
      return;
    }
    final id = switch (t) {
      SearchResultType.dua => 'duas',
      SearchResultType.amal => 'amal',
      _ => 'ziyarat',
    };
    Category? cat;
    for (final c in _categories) {
      if (c.id == id) cat = c;
    }
    if (cat == null) return;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => CategoryScreen(category: cat!)),
    );
  }

  // ----------------------------------------------------------
  // نتایج گروه‌بندی‌شده
  // ----------------------------------------------------------
  List<Widget> _resultSlivers(BuildContext context, String query) {
    final byType = <SearchResultType, List<SearchResult>>{};
    for (final r in _results) {
      byType.putIfAbsent(r.type, () => []).add(r);
    }
    final groups = _groups.where((g) => byType[g.$1] != null).toList();

    return [
      SliverToBoxAdapter(
        child: PillRow(
          children: [
            ChoicePill(
              label: 'همه نتایج',
              selected: _typeFilter == null,
              count: _results.length,
              onTap: () => setState(() => _typeFilter = null),
            ),
            for (final g in groups)
              ChoicePill(
                label: g.$2,
                icon: g.$3,
                selected: _typeFilter == g.$1,
                count: byType[g.$1]!.length,
                onTap: () => setState(() => _typeFilter = g.$1),
              ),
          ],
        ),
      ),
      const SliverToBoxAdapter(child: SizedBox(height: 18)),
      for (final g in groups)
        if (_typeFilter == null || _typeFilter == g.$1)
          SliverToBoxAdapter(
            child: _ResultGroup(
              key: ValueKey('g${g.$1}'),
              title: g.$2,
              icon: g.$3,
              results: byType[g.$1]!,
              limit: _typeFilter == null ? 5 : null,
              query: query,
              onOpen: _openResult,
              onMore: () => setState(() => _typeFilter = g.$1),
            ),
          ),
    ];
  }
}

class _ResultGroup extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<SearchResult> results;
  final int? limit;
  final String query;
  final ValueChanged<SearchResult> onOpen;
  final VoidCallback onMore;

  const _ResultGroup({
    super.key,
    required this.title,
    required this.icon,
    required this.results,
    required this.limit,
    required this.query,
    required this.onOpen,
    required this.onMore,
  });

  @override
  Widget build(BuildContext context) {
    final shown = limit == null ? results : results.take(limit!).toList();
    final accent = Brand.accent(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(6, 0, 6, 10),
            child: Row(
              children: [
                Icon(icon, size: 18, color: Brand.goldOf(context)),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: TextStyle(
                    color: Brand.text(context),
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  faDigits(results.length),
                  style: TextStyle(
                    color: Brand.textMuted(context),
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              color: Brand.card(context),
              border: Border.all(color: Brand.hairline(context)),
              boxShadow: Brand.cardShadow(context, k: 0.7),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Column(
                children: [
                  for (final (i, r) in shown.indexed) ...[
                    if (i > 0)
                      Divider(
                        height: 1,
                        indent: 70,
                        endIndent: 16,
                        color: Brand.hairline(context),
                      ),
                    StaggeredEntrance(
                      index: i,
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () => onOpen(r),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                            child: Row(
                              children: [
                                Container(
                                  width: 42,
                                  height: 42,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(14),
                                    color: accent.withValues(alpha: 0.1),
                                  ),
                                  child: Icon(icon, size: 20, color: accent),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      _Highlighted(
                                        text: r.title,
                                        query: query,
                                      ),
                                      Text(
                                        faDigits(r.subtitle),
                                        style: TextStyle(
                                          color: Brand.textSoft(context),
                                          fontSize: 12,
                                          height: 1.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Icon(
                                  Icons.chevron_left_rounded,
                                  color: Brand.textMuted(context),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                  if (limit != null && results.length > limit!)
                    Material(
                      color: accent.withValues(alpha: 0.06),
                      child: InkWell(
                        onTap: onMore,
                        child: SizedBox(
                          height: 48,
                          child: Center(
                            child: Text(
                              'مشاهده همه ${faDigits(results.length)} مورد',
                              style: TextStyle(
                                color: accent,
                                fontWeight: FontWeight.w800,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ),
                      ),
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

/// پررنگ کردن بخش مطابق با عبارت جستجو در عنوان
class _Highlighted extends StatelessWidget {
  final String text;
  final String query;
  const _Highlighted({required this.text, required this.query});

  @override
  Widget build(BuildContext context) {
    final base = TextStyle(
      color: Brand.text(context),
      fontSize: 15,
      fontWeight: FontWeight.w700,
      height: 1.55,
    );
    final i = query.isEmpty ? -1 : text.indexOf(query);
    if (i < 0) return Text(text, style: base);
    return Text.rich(
      TextSpan(
        style: base,
        children: [
          TextSpan(text: text.substring(0, i)),
          TextSpan(
            text: text.substring(i, i + query.length),
            style: TextStyle(
              color: Brand.accent(context),
              fontWeight: FontWeight.w900,
              backgroundColor: Brand.goldOf(context).withValues(alpha: 0.14),
            ),
          ),
          TextSpan(text: text.substring(i + query.length)),
        ],
      ),
    );
  }
}
