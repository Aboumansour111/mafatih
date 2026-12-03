import 'package:flutter/material.dart';

import '../models/quran.dart';
import '../services/library_service.dart';
import '../theme/app_tokens.dart';
import '../widgets/empty_state.dart';
import '../widgets/favorite_button.dart';
import '../widgets/motion.dart';
import '../widgets/shell_kit.dart';
import '../widgets/ui_kit.dart';

/// صفحه قرآن: هدر جمع‌شونده، چرخ‌وفلک سوره‌های پرخوانده، فیلتر و شبکه دوستونه
class QuranScreen extends StatefulWidget {
  const QuranScreen({super.key});

  @override
  State<QuranScreen> createState() => _QuranScreenState();
}

enum _Filter { all, juz30, short, long }

class _QuranScreenState extends State<QuranScreen> {
  late final Future<LibraryData> _future = Library.load();
  final PageController _pager = PageController(viewportFraction: 0.84);
  int _page = 0;
  _Filter _filter = _Filter.all;

  static const _featured = [36, 1, 97, 112, 78, 89, 113, 114];

  @override
  void dispose() {
    _pager.dispose();
    super.dispose();
  }

  bool _match(QuranSurah s) {
    switch (_filter) {
      case _Filter.all:
        return true;
      case _Filter.juz30:
        return s.number >= 78;
      case _Filter.short:
        return s.versesCount <= 11;
      case _Filter.long:
        return s.versesCount >= 20;
    }
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    final canPop = Navigator.of(context).canPop();
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Brand.background(context),
        body: FutureBuilder<LibraryData>(
          future: _future,
          builder: (context, snap) {
            if (snap.hasError) {
              return EmptyState(
                icon: Icons.error_outline_rounded,
                isError: true,
                title: 'خطا در بارگذاری قرآن',
                message: '${snap.error}',
              );
            }
            final lib = snap.data;
            final all = [...?lib?.quran]
              ..sort((a, b) => a.number.compareTo(b.number));
            final featured = [
              for (final n in _featured)
                if (lib?.surah(n) != null) lib!.surah(n)!,
            ];
            final list = all.where(_match).toList();
            final totalVerses = all.fold<int>(0, (a, s) => a + s.versesCount);

            return EntranceScope(
              resetKey: _filter,
              child: CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  SliverPersistentHeader(
                    pinned: true,
                    delegate: CollapsingHero(
                      title: 'قرآن کریم',
                      eyebrow: 'تلاوت و تدبر',
                      icon: Icons.menu_book_rounded,
                      topPadding: top,
                      canPop: canPop,
                      expandedHeight: 238,
                      bigGlyph: 'القرآن',
                      actions: const [ThemeGlassButton()],
                      footer: lib == null
                          ? null
                          : ListView(
                              scrollDirection: Axis.horizontal,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 22,
                              ),
                              children: [
                                HeroStat(
                                  icon: Icons.menu_book_rounded,
                                  label: '${faDigits(all.length)} سوره',
                                ),
                                const SizedBox(width: 8),
                                HeroStat(
                                  icon: Icons.format_list_numbered_rounded,
                                  label: '${faDigits(totalVerses)} آیه',
                                ),
                              ],
                            ),
                    ),
                  ),
                  if (lib == null)
                    const SliverFillRemaining(child: SoftLoader())
                  else ...[
                    const SliverToBoxAdapter(child: SizedBox(height: 22)),
                    const SliverToBoxAdapter(
                      child: BlockHeader(
                        caption: 'برای شروع',
                        title: 'پرخوانده‌ترین سوره‌ها',
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: SizedBox(
                        height: 214,
                        child: PageView.builder(
                          controller: _pager,
                          padEnds: false,
                          physics: const BouncingScrollPhysics(),
                          itemCount: featured.length,
                          onPageChanged: (i) => setState(() => _page = i),
                          itemBuilder: (context, i) => Padding(
                            padding: EdgeInsets.only(
                              right: i == 0 ? 16 : 6,
                              left: 6,
                            ),
                            child: _FeaturedSurah(
                              surah: featured[i],
                              colors: Palettes.all[i % Palettes.all.length],
                            ),
                          ),
                        ),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 14, bottom: 18),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            for (var i = 0; i < featured.length; i++)
                              AnimatedContainer(
                                duration: AppMotion.medium,
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 3,
                                ),
                                width: i == _page ? 22 : 7,
                                height: 7,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(4),
                                  color: i == _page
                                      ? Brand.accent(context)
                                      : Brand.accent(
                                          context,
                                        ).withValues(alpha: 0.2),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    SliverPersistentHeader(
                      pinned: true,
                      delegate: ChipBarDelegate(
                        background: Brand.background(context),
                        child: PillRow(
                          children: [
                            ChoicePill(
                              label: 'همه سوره‌ها',
                              selected: _filter == _Filter.all,
                              count: all.length,
                              onTap: () =>
                                  setState(() => _filter = _Filter.all),
                            ),
                            ChoicePill(
                              label: 'جزء سی‌ام',
                              selected: _filter == _Filter.juz30,
                              count: all.where((s) => s.number >= 78).length,
                              onTap: () =>
                                  setState(() => _filter = _Filter.juz30),
                            ),
                            ChoicePill(
                              label: 'کوتاه',
                              selected: _filter == _Filter.short,
                              count: all.where((s) => s.versesCount <= 11).length,
                              onTap: () =>
                                  setState(() => _filter = _Filter.short),
                            ),
                            ChoicePill(
                              label: 'بلند',
                              selected: _filter == _Filter.long,
                              count: all.where((s) => s.versesCount >= 20).length,
                              onTap: () =>
                                  setState(() => _filter = _Filter.long),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                      sliver: SliverGrid(
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              mainAxisSpacing: 12,
                              crossAxisSpacing: 12,
                              mainAxisExtent: 168,
                            ),
                        delegate: SliverChildBuilderDelegate(
                          (context, i) => StaggeredEntrance(
                            index: i,
                            child: _SurahTile(surah: list[i]),
                          ),
                          childCount: list.length,
                        ),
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
    );
  }
}

class _FeaturedSurah extends StatelessWidget {
  final QuranSurah surah;
  final List<Color> colors;
  const _FeaturedSurah({required this.surah, required this.colors});

  @override
  Widget build(BuildContext context) {
    return GradientCard(
      width: double.infinity,
      height: 214,
      radius: 30,
      ornament: 220,
      colors: colors,
      onTap: () => Item.open(context, surah),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  height: 30,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                    color: Colors.white.withValues(alpha: 0.16),
                  ),
                  child: Text(
                    'سوره ${faDigits(surah.number)}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const Spacer(),
                SizedBox(
                  width: 40,
                  height: 40,
                  child: FavoriteButton(
                    id: surah.id,
                    size: 22,
                    iconColor: Colors.white70,
                  ),
                ),
              ],
            ),
            Expanded(
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: Text(
                  surah.arabicName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Amiri',
                    fontSize: 46,
                    height: 1.3,
                    color: Brand.goldLight,
                  ),
                ),
              ),
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'سوره ${surah.name}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          height: 1.4,
                        ),
                      ),
                      Text(
                        '${faDigits(surah.versesCount)} آیه',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.75),
                          fontSize: 12.5,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 46,
                  height: 46,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                  ),
                  child: Icon(
                    Icons.play_arrow_rounded,
                    color: colors[1],
                    size: 28,
                    textDirection: TextDirection.rtl,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SurahTile extends StatelessWidget {
  final QuranSurah surah;
  const _SurahTile({required this.surah});

  @override
  Widget build(BuildContext context) {
    final dark = Brand.isDark(context);
    return PressableScale(
      pressedScale: 0.96,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          color: Brand.card(context),
          border: Border.all(color: Brand.hairline(context)),
          boxShadow: Brand.cardShadow(context, k: 0.8),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => Item.open(context, surah),
              child: Stack(
                children: [
                  Positioned(
                    left: -40,
                    bottom: -44,
                    width: 130,
                    height: 130,
                    child: CustomPaint(
                      painter: RosettePainter(
                        color: Brand.goldOf(
                          context,
                        ).withValues(alpha: dark ? 0.10 : 0.13),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 8, 12, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: StarBadge(
                                label: faDigits(surah.number),
                                size: 38,
                                fontSize: 12,
                              ),
                            ),
                            const Spacer(),
                            SizedBox(
                              width: 42,
                              height: 42,
                              child: FavoriteButton(
                                id: surah.id,
                                size: 20,
                                iconColor: Brand.textMuted(context),
                              ),
                            ),
                          ],
                        ),
                        Expanded(
                          child: Center(
                            child: Text(
                              surah.arabicName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: 'Amiri',
                                fontSize: 27,
                                height: 1.3,
                                color: dark ? Brand.goldLight : Brand.goldDeep,
                              ),
                            ),
                          ),
                        ),
                        Text(
                          surah.name,
                          style: TextStyle(
                            color: Brand.text(context),
                            fontWeight: FontWeight.w900,
                            fontSize: 16,
                            height: 1.4,
                          ),
                        ),
                        Text(
                          '${faDigits(surah.versesCount)} آیه',
                          style: TextStyle(
                            color: Brand.textSoft(context),
                            fontSize: 12,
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
