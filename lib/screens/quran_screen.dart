import 'package:flutter/material.dart';

import '../theme/arabic_text.dart';
import '../widgets/empty_state.dart';
import '../widgets/motion.dart';
import '../widgets/ui_kit.dart';
import '../models/quran.dart';
import '../services/content_service.dart';
import '../widgets/favorite_button.dart';
import 'quran_reader_screen.dart';

class QuranScreen extends StatefulWidget {
  const QuranScreen({super.key});

  @override
  State<QuranScreen> createState() => _QuranScreenState();
}

class _QuranScreenState extends State<QuranScreen> {
  late final Future<List<QuranSurah>> _future = ContentService().loadQuran();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Brand.background(context),
      body: Backdrop(
        child: EntranceScope(
          child: FutureBuilder<List<QuranSurah>>(
            future: _future,
            builder: (context, snapshot) {
              final surahs = snapshot.data ?? const <QuranSurah>[];

              return CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  // =====================================================
                  // هدر قرآن
                  // =====================================================
                  const SliverToBoxAdapter(child: _QuranHero()),

                  const SliverToBoxAdapter(child: SizedBox(height: 26)),

                  SliverToBoxAdapter(
                    child: SectionLabel(
                      title: 'سوره‌های قرآن',
                      subtitle: 'سوره مورد نظر خود را برای مطالعه انتخاب کنید',
                      trailing: surahs.isEmpty
                          ? null
                          : TagPill(label: '${faDigits(surahs.length)} سوره'),
                    ),
                  ),

                  const SliverToBoxAdapter(child: SizedBox(height: 16)),

                  // =====================================================
                  // لیست سوره‌ها
                  // =====================================================
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                    sliver: _buildList(context, snapshot, surahs),
                  ),

                  // =====================================================
                  // پایین صفحه
                  // =====================================================
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.only(
                        left: 20,
                        right: 20,
                        bottom: 30 + MediaQuery.paddingOf(context).bottom,
                      ),
                      child: OrnamentDivider(
                        color: Brand.goldOf(context).withValues(alpha: 0.55),
                        width: 120,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildList(
    BuildContext context,
    AsyncSnapshot<List<QuranSurah>> snapshot,
    List<QuranSurah> surahs,
  ) {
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
          isError: true,
          title: 'خطا در بارگذاری قرآن',
          message: '${snapshot.error}',
        ),
      );
    }

    if (surahs.isEmpty) {
      return const SliverToBoxAdapter(
        child: EmptyState(
          icon: Icons.menu_book_outlined,
          title: 'هنوز سوره‌ای اضافه نشده است.',
        ),
      );
    }

    return SliverList(
      delegate: SliverChildBuilderDelegate((context, index) {
        final surah = surahs[index];

        return StaggeredEntrance(
          index: index,
          child: _SurahCard(
            surah: surah,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => QuranReaderScreen(surah: surah),
                ),
              );
            },
          ),
        );
      }, childCount: surahs.length),
    );
  }
}

// =============================================================
// هدر
// =============================================================
class _QuranHero extends StatelessWidget {
  const _QuranHero();

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.canPop(context);

    return HeroPanel(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(36)),
      ornamentSize: 250,
      ornamentAlignment: const Alignment(-1.3, 0.2),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 26),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                textDirection: TextDirection.rtl,
                children: [
                  if (canPop)
                    GlassButton(
                      icon: Icons.arrow_forward_rounded,
                      tooltip: 'بازگشت',
                      onTap: () => Navigator.of(context).maybePop(),
                    ),
                  const Spacer(),
                  const ThemeGlassButton(),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                textDirection: TextDirection.rtl,
                children: [
                  Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(19),
                      color: Colors.white.withValues(alpha: 0.10),
                      border: Border.all(
                        color: Brand.goldLight.withValues(alpha: 0.55),
                        width: 1.2,
                      ),
                    ),
                    child: const Icon(
                      Icons.menu_book_rounded,
                      color: Brand.goldLight,
                      size: 30,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Text(
                          'قرآن کریم',
                          textDirection: TextDirection.rtl,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 30,
                            fontWeight: FontWeight.w800,
                            height: 1.4,
                          ),
                        ),
                        Text(
                          'آرامش دل، نور جان و راهنمای زندگی',
                          textDirection: TextDirection.rtl,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.78),
                            fontSize: 13.5,
                            height: 1.7,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: Colors.black.withValues(alpha: 0.12),
                  border: Border.all(
                    color: Brand.goldLight.withValues(alpha: 0.22),
                  ),
                ),
                child: Row(
                  textDirection: TextDirection.rtl,
                  children: [
                    const OctagramMark(size: 10, color: Brand.goldLight),
                    Expanded(
                      child: Text(
                        'وَرَتِّلِ الْقُرْآنَ تَرْتِيلًا',
                        textDirection: TextDirection.rtl,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: arabicFontOf(context),
                          color: Brand.goldLight,
                          fontSize: 20,
                          height: 1.8,
                        ),
                      ),
                    ),
                    const OctagramMark(size: 10, color: Brand.goldLight),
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

// =============================================================
// کارت سوره
// =============================================================
class _SurahCard extends StatelessWidget {
  final QuranSurah surah;
  final VoidCallback onTap;

  const _SurahCard({required this.surah, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: SurfaceCard(
        onTap: onTap,
        radius: 20,
        padding: const EdgeInsets.fromLTRB(6, 12, 12, 12),
        child: Row(
          textDirection: TextDirection.rtl,
          children: [
            StarBadge(label: faDigits(surah.number), size: 52, fontSize: 15),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    surah.name,
                    textDirection: TextDirection.rtl,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Brand.text(context),
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      height: 1.5,
                    ),
                  ),
                  Text(
                    '${faDigits(surah.versesCount)} آیه',
                    textDirection: TextDirection.rtl,
                    style: TextStyle(
                      color: Brand.textSoft(context),
                      fontSize: 12,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            if (surah.arabicName.isNotEmpty) ...[
              const SizedBox(width: 8),
              Text(
                surah.arabicName,
                textDirection: TextDirection.rtl,
                style: TextStyle(
                  fontFamily: arabicFontOf(context),
                  color: Brand.goldOf(context),
                  fontSize: 19,
                  height: 1.6,
                ),
              ),
            ],
            const SizedBox(width: 4),
            FavoriteButton(id: surah.id, size: 24),
          ],
        ),
      ),
    );
  }
}
