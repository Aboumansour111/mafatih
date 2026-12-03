import 'package:flutter/material.dart';

import '../widgets/empty_state.dart';
import '../widgets/motion.dart';
import '../widgets/ui_kit.dart';
import '../models/amal.dart';
import '../models/dua.dart';
import '../models/quran.dart';
import '../models/ziyarat.dart';
import '../services/content_service.dart';
import 'amal_screen.dart';
import 'dua_screen.dart';
import 'quran_reader_screen.dart';
import 'ziyarat_screen.dart';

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
  final ContentService _contentService = ContentService();

  SearchMode _mode = SearchMode.titleOnly;

  List<Dua> _duas = [];
  List<Ziyarat> _ziyarats = [];
  List<QuranSurah> _quran = [];
  List<Amal> _amals = [];

  List<SearchResult> _results = [];

  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadContent();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _loadContent() async {
    try {
      final results = await Future.wait([
        _contentService.loadDuas(),
        _contentService.loadZiyarat(),
        _contentService.loadQuran(),
        _contentService.loadAmals(),
      ]);

      if (!mounted) return;

      setState(() {
        _duas = results[0] as List<Dua>;
        _ziyarats = results[1] as List<Ziyarat>;
        _quran = results[2] as List<QuranSurah>;
        _amals = results[3] as List<Amal>;
        _loading = false;
      });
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

  void _search(String value) {
    final query = value.trim();

    if (query.isEmpty) {
      setState(() {
        _results = [];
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
            subtitle: 'دعا',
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
            subtitle: 'اعمال',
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
            subtitle: 'زیارت',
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
    });
  }

  void _openResult(SearchResult result) {
    Widget page;

    switch (result.type) {
      case SearchResultType.dua:
        page = DuaScreen(dua: result.data as Dua);
        break;

      case SearchResultType.amal:
        page = AmalScreen(amal: result.data as Amal);
        break;

      case SearchResultType.ziyarat:
        page = ZiyaratScreen(ziyarat: result.data as Ziyarat);
        break;

      case SearchResultType.quran:
        page = QuranReaderScreen(surah: result.data as QuranSurah);
        break;
    }

    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  IconData _getIcon(SearchResultType type) {
    switch (type) {
      case SearchResultType.dua:
        return Icons.auto_stories_rounded;

      case SearchResultType.amal:
        return Icons.checklist_rounded;

      case SearchResultType.ziyarat:
        return Icons.mosque_rounded;

      case SearchResultType.quran:
        return Icons.menu_book_rounded;
    }
  }

  Widget _buildSearchModeSelector(BuildContext context) {
    return PillSelector<SearchMode>(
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
    );
  }

  Widget _buildEmptyState(BuildContext context, {required bool noResults}) {
    return SmoothSwitcher(
      child: EmptyState(
        key: ValueKey<bool>(noResults),
        icon: noResults
            ? Icons.search_off_rounded
            : Icons.manage_search_rounded,
        title: noResults
            ? 'نتیجه‌ای پیدا نشد'
            : 'عبارت مورد نظر خود را وارد کنید',
        message: noResults
            ? 'عبارت دیگری را امتحان کنید'
            : 'در عنوان و متن دعاها، زیارات، اعمال و قرآن جستجو کنید',
      ),
    );
  }

  Widget _buildResultItem(BuildContext context, SearchResult result, int index) {
    return StaggeredEntrance(
      index: index,
      child: SurfaceCard(
        radius: 20,
        onTap: () => _openResult(result),
        padding: const EdgeInsets.fromLTRB(12, 12, 14, 12),
        child: Row(
          textDirection: TextDirection.rtl,
          children: [
            IconMedallion(
              icon: _getIcon(result.type),
              size: 46,
              filled: false,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    result.title,
                    textDirection: TextDirection.rtl,
                    textAlign: TextAlign.right,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w800,
                      color: Brand.text(context),
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 4),
                  TagPill(label: faDigits(result.subtitle)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const ChevronBubble(size: 30),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dark = Brand.isDark(context);
    final hasQuery = _controller.text.trim().isNotEmpty;

    final field = Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        boxShadow: Brand.sh([
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ]),
      ),
      child: TextField(
        controller: _controller,
        textDirection: TextDirection.rtl,
        textAlign: TextAlign.right,
        onChanged: _search,
        cursorColor: Brand.accent(context),
        style: TextStyle(color: Brand.text(context), fontSize: 15),
        decoration: InputDecoration(
          hintText: 'عبارت مورد نظر را جستجو کنید...',
          hintTextDirection: TextDirection.rtl,
          hintStyle: TextStyle(color: Brand.textMuted(context), fontSize: 14),
          prefixIcon: hasQuery
              ? IconButton(
                  tooltip: 'پاک کردن',
                  icon: Icon(
                    Icons.close_rounded,
                    color: Brand.textSoft(context),
                  ),
                  onPressed: _clearSearch,
                )
              : null,
          suffixIcon: Icon(
            Icons.search_rounded,
            color: dark ? Brand.goldLight : Brand.teal,
          ),
          filled: true,
          fillColor: dark ? Brand.darkCardHigh : Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide(
              color: dark
                  ? Brand.goldLight.withValues(alpha: 0.18)
                  : Colors.white,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: Brand.gold, width: 1.4),
          ),
        ),
      ),
    );

    return Scaffold(
      backgroundColor: Brand.background(context),
      appBar: PremiumAppBar(
        title: 'جستجو',
        subtitle: 'در ادعیه، زیارات، اعمال و قرآن',
        icon: Icons.search_rounded,
        bottomHeight: 78,
        bottom: Padding(
          padding: const EdgeInsets.only(bottom: 20),
          child: field,
        ),
      ),
      body: _loading
          ? const SoftLoader()
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 18, 16, 6),
                  child: _buildSearchModeSelector(context),
                ),
                if (hasQuery && _results.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(0, 12, 0, 2),
                    child: SectionLabel(
                      title: 'نتایج',
                      trailing: TagPill(
                        label: '${faDigits(_results.length)} مورد',
                      ),
                    ),
                  ),
                Expanded(
                  child: !hasQuery
                      ? _buildEmptyState(context, noResults: false)
                      : _results.isEmpty
                      ? _buildEmptyState(context, noResults: true)
                      : EntranceScope(
                          resetKey: _results.length,
                          child: ListView.separated(
                            physics: const BouncingScrollPhysics(),
                            padding: EdgeInsets.fromLTRB(
                              16,
                              12,
                              16,
                              30 + MediaQuery.paddingOf(context).bottom,
                            ),
                            itemCount: _results.length,
                            separatorBuilder: (BuildContext context, int index) {
                              return const SizedBox(height: 10);
                            },
                            itemBuilder: (context, index) {
                              return _buildResultItem(
                                context,
                                _results[index],
                                index,
                              );
                            },
                          ),
                        ),
                ),
              ],
            ),
    );
  }
}
