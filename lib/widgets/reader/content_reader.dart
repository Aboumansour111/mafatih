import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../main.dart';
import '../../services/font_size_service.dart';
import '../../services/reader_settings_service.dart';
import '../../theme/app_fonts.dart';
import '../../theme/arabic_text.dart';
import '../favorite_button.dart';
import '../motion.dart';
import '../ui_kit.dart';
import 'reader_palette.dart';

/// یک بخش از متن: عربی + ترجمه. اگر عربی خالی باشد، بخش «توضیح/دستور» است
/// و همیشه (حتی با پنهان بودن ترجمه) نمایش داده می‌شود.
const List<String> _arabicFallback = ['NotoNaskhArabic', 'Vazirmatn'];

class ReaderSection {
  final String arabic;
  final String translation;
  final String? repeatLabel;

  const ReaderSection({
    required this.arabic,
    required this.translation,
    this.repeatLabel,
  });

  bool get isInstruction => arabic.trim().isEmpty;
}

enum ReaderKind { dua, ziyarat, amal, quran }

extension on ReaderKind {
  String get label {
    switch (this) {
      case ReaderKind.dua:
        return 'دعا';
      case ReaderKind.ziyarat:
        return 'زیارت';
      case ReaderKind.amal:
        return 'اعمال';
      case ReaderKind.quran:
        return 'قرآن کریم';
    }
  }
}

/// صفحهٔ مطالعهٔ مشترک برای دعا، زیارت و اعمال
class ContentReader extends StatefulWidget {
  final String title;
  final String source;
  final ReaderKind kind;
  final List<ReaderSection> sections;
  final String favoriteId;
  final Future<double> Function() loadFontSize;
  final Future<void> Function(double size) saveFontSize;

  const ContentReader({
    super.key,
    required this.title,
    this.source = '',
    required this.kind,
    required this.sections,
    required this.favoriteId,
    required this.loadFontSize,
    required this.saveFontSize,
  });

  @override
  State<ContentReader> createState() => _ContentReaderState();
}

class _ContentReaderState extends State<ContentReader> {
  static const String _bismillah = 'بِسْمِ اللّٰهِ الرَّحْمٰنِ الرَّحِيمِ';

  final ScrollController _scroll = ScrollController();
  final ValueNotifier<double> _progress = ValueNotifier(0);

  double _fontSize = FontSizeService.defaultFontSize;
  bool _showTranslation = true;
  double _lineHeight = ReaderSettingsService.defaultLineHeight;
  ReaderThemeMode _themeMode = ReaderThemeMode.auto;

  late final bool _showBismillah = _computeShowBismillah();
  late final List<int?> _numbers = _computeNumbers();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_updateProgress);
    _loadSettings();
  }

  @override
  void dispose() {
    _scroll.removeListener(_updateProgress);
    _scroll.dispose();
    _progress.dispose();
    super.dispose();
  }

  Future<void> _loadSettings() async {
    final results = await Future.wait<Object>([
      widget.loadFontSize(),
      ReaderSettingsService.getShowTranslation(),
      ReaderSettingsService.getLineHeight(),
      ReaderSettingsService.getTheme(),
    ]);
    if (!mounted) return;
    setState(() {
      _fontSize = (results[0] as double).clamp(
        FontSizeService.minFontSize,
        FontSizeService.maxFontSize,
      );
      _showTranslation = results[1] as bool;
      _lineHeight = results[2] as double;
      _themeMode = results[3] as ReaderThemeMode;
    });
  }

  void _updateProgress() {
    if (!_scroll.hasClients) return;
    final max = _scroll.position.maxScrollExtent;
    _progress.value = max <= 0 ? 0 : (_scroll.offset / max).clamp(0.0, 1.0);
  }

  // ───────────────────────── منطق محتوا ─────────────────────────

  static String _stripMarks(String s) => s.replaceAll(
    RegExp('[\u064B-\u065F\u0670\u0640\u06D6-\u06ED\\s\\[\\]«»()]'),
    '',
  );

  bool _computeShowBismillah() {
    if (widget.kind == ReaderKind.amal) return false;
    final firstArabic = widget.sections.firstWhere(
      (s) => !s.isInstruction,
      orElse: () => const ReaderSection(arabic: '', translation: ''),
    );
    if (firstArabic.arabic.trim().isEmpty) return false;
    return !_stripMarks(firstArabic.arabic).startsWith('بسم');
  }

  List<int?> _computeNumbers() {
    var n = 0;
    return [for (final s in widget.sections) s.isInstruction ? null : ++n];
  }

  bool _translationVisible(ReaderSection s) =>
      (_showTranslation || s.isInstruction) && s.translation.trim().isNotEmpty;

  String _sectionCopyText(ReaderSection section, {bool arabicOnly = false}) {
    final buffer = StringBuffer();
    if (section.arabic.trim().isNotEmpty) {
      buffer.writeln(section.arabic.trim());
    }
    if (!arabicOnly && _translationVisible(section)) {
      buffer.writeln();
      buffer.writeln('ترجمه:');
      buffer.writeln(section.translation.trim());
    }
    return buffer.toString().trim();
  }

  String _buildCopyText() {
    final buffer = StringBuffer();
    buffer.writeln(widget.title);
    if (widget.kind == ReaderKind.amal && widget.source.trim().isNotEmpty) {
      buffer.writeln(widget.source.trim());
    }
    buffer.writeln();
    for (final section in widget.sections) {
      if (section.arabic.trim().isNotEmpty) {
        buffer.writeln(section.arabic.trim());
      }
      if (_translationVisible(section)) {
        buffer.writeln();
        buffer.writeln('ترجمه:');
        buffer.writeln(section.translation.trim());
      }
      buffer.writeln();
    }
    return buffer.toString().trim();
  }

  Future<void> _copy(String text, String message) async {
    if (text.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message, textDirection: TextDirection.rtl),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  // ───────────────────────── تنظیمات ─────────────────────────

  void _setFontSize(double value) {
    final v = value
        .clamp(FontSizeService.minFontSize, FontSizeService.maxFontSize)
        .roundToDouble();
    if (v == _fontSize) return;
    setState(() => _fontSize = v);
    widget.saveFontSize(v);
  }

  void _setShowTranslation(bool value) {
    setState(() => _showTranslation = value);
    ReaderSettingsService.setShowTranslation(value);
  }

  void _setLineHeight(double value) {
    setState(() => _lineHeight = value);
    ReaderSettingsService.setLineHeight(value);
  }

  void _setTheme(ReaderThemeMode mode) {
    setState(() => _themeMode = mode);
    ReaderSettingsService.setTheme(mode);
  }

  // ───────────────────────── ساخت صفحه ─────────────────────────

  @override
  Widget build(BuildContext context) {
    final palette = ReaderPalette.resolve(
      _themeMode,
      Theme.of(context).brightness,
    );
    final uiFont = ThemeScope.of(context).fontFamily;
    final arabicFont = arabicFontOf(context);

    return AnimatedTheme(
      data: Theme.of(context)
          .copyWith(scaffoldBackgroundColor: palette.background),
      child: Scaffold(
        backgroundColor: palette.background,
        floatingActionButtonLocation: FloatingActionButtonLocation.startFloat,
        floatingActionButton: _ReaderFab(
          palette: palette,
          onTap: () => _openSettings(palette, uiFont),
        ),
        body: EntranceScope(
          child: Scrollbar(
            controller: _scroll,
            child: CustomScrollView(
              controller: _scroll,
              physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              slivers: [
                _buildAppBar(palette, uiFont),
                if (_showBismillah)
                  SliverToBoxAdapter(
                    child: _Bismillah(
                      text: _bismillah,
                      palette: palette,
                      fontFamily: arabicFont,
                      fontSize: _fontSize + 5,
                    ),
                  )
                else
                  const SliverToBoxAdapter(child: SizedBox(height: 26)),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(22, 0, 22, 110),
                  sliver: SliverList.builder(
                    itemCount: widget.sections.length,
                    itemBuilder: (context, index) {
                      final child = _buildSectionWithSpacing(
                        index,
                        palette,
                        uiFont,
                        arabicFont,
                      );
                      if (index >= 6) return child;
                      return StaggeredEntrance(
                        index: index,
                        beginOffset: const Offset(0, 0.04),
                        child: child,
                      );
                    },
                  ),
                ),
                SliverToBoxAdapter(child: _buildEnding(palette, uiFont)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar(ReaderPalette palette, String uiFont) {
    final media = MediaQuery.of(context);
    final topPadding = media.padding.top;
    final width = media.size.width;
    final titleStyle = _ReaderHero.titleStyle(widget.title);
    final contentWidth = math.max(120.0, width - 44);
    final titlePainter = TextPainter(
      text: TextSpan(text: widget.title, style: titleStyle),
      textDirection: TextDirection.rtl,
      maxLines: 2,
      textScaler: media.textScaler,
    )..layout(maxWidth: contentWidth);
    final source = widget.source.trim();
    var sourceHeight = 0.0;
    if (source.isNotEmpty) {
      final sp = TextPainter(
        text: TextSpan(
          text: source,
          style: TextStyle(fontFamily: uiFont, fontSize: 13.5, height: 1.6),
        ),
        textDirection: TextDirection.rtl,
        maxLines: 2,
        textScaler: media.textScaler,
      )..layout(maxWidth: contentWidth);
      sourceHeight = sp.height + 4;
    }
    final contentHeight =
        _ReaderHero.eyebrowHeight +
        10 +
        titlePainter.height +
        sourceHeight +
        16 +
        _ReaderHero.chipHeight;
    final expanded =
        _ReaderHero.barTop + 44 + 20 + contentHeight + _ReaderHero.bottomGap;

    return SliverPersistentHeader(
      pinned: true,
      delegate: _ReaderHero(
        palette: palette,
        uiFont: uiFont,
        topPadding: topPadding,
        expandedHeight: expanded,
        title: widget.title,
        source: source,
        kind: widget.kind,
        meta: _metaChips(),
        progress: _progress,
        favoriteId: widget.favoriteId,
        onBack: () => Navigator.of(context).maybePop(),
        onCopy: () => _copy(_buildCopyText(), 'متن با موفقیت کپی شد.'),
        onSettings: () => _openSettings(palette, uiFont),
      ),
    );
  }

  List<(IconData, String)> _metaChips() {
    final count = widget.sections.where((s) => !s.isInstruction).length;
    var words = 0;
    for (final s in widget.sections) {
      words += s.arabic.trim().isEmpty
          ? 0
          : s.arabic.trim().split(RegExp(r'\s+')).length;
    }
    final minutes = math.max(1, (words / 110).round());
    return [
      if (count > 0)
        widget.kind == ReaderKind.quran
            ? (Icons.auto_stories_rounded, '${toPersianDigits(count)} آیه')
            : (Icons.layers_rounded, '${toPersianDigits(count)} بخش'),
      if (words > 0)
        (Icons.schedule_rounded, 'حدود ${toPersianDigits(minutes)} دقیقه'),
    ];
  }

  Widget _buildSectionWithSpacing(
    int index,
    ReaderPalette palette,
    String uiFont,
    String arabicFont,
  ) {
    final section = widget.sections[index];
    final prev = index > 0 ? widget.sections[index - 1] : null;
    Widget? before;
    if (palette.continuous) {
      if (!section.isInstruction) {
        before = ModernDivider(
          number: widget.sections.length > 2 ? _numbers[index] : null,
          line: palette.ink.withValues(alpha: 0.08),
          accent: palette.primary,
          fontFamily: uiFont,
          topGap: index == 0 ? 4 : 30,
        );
        if (index == 0 && widget.sections.length <= 2) before = null;
      } else if (prev != null) {
        before = const SizedBox(height: 26);
      }
    } else if (prev != null) {
      before = (!prev.isInstruction && !section.isInstruction)
          ? SectionSeparator(color: palette.gold)
          : const SizedBox(height: 22);
    }
    final body = section.isInstruction
        ? _InstructionNote(
            text: section.translation,
            palette: palette,
            fontFamily: uiFont,
            fontSize: _fontSize * 0.72,
          )
        : _wrapPage(
            _buildDuaSection(section, index, palette, uiFont, arabicFont),
            palette,
          );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ?before,
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onLongPress: () => _showSectionActions(section, palette, uiFont),
          child: body,
        ),
      ],
    );
  }

  /// در حالت‌های روشن و کرم، هر بخش روی یک «برگه» با حاشیهٔ طلایی نازک
  /// قرار می‌گیرد. در حالت شب (card == null) بدون تغییر برمی‌گردد.
  Widget _wrapPage(Widget child, ReaderPalette palette) {
    final card = palette.card;
    if (card == null) return child;
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: palette.cardBorder ?? palette.gold.withValues(alpha: 0.2),
        ),
        boxShadow: [
          BoxShadow(
            color: palette.cardShadow ?? const Color(0x14000000),
            blurRadius: 22,
            offset: const Offset(0, 8),
          ),
          BoxShadow(
            color: (palette.cardShadow ?? const Color(0x14000000))
                .withValues(alpha: 0.05),
            blurRadius: 3,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildDuaSection(
    ReaderSection section,
    int index,
    ReaderPalette palette,
    String uiFont,
    String arabicFont,
  ) {
    final paragraphs = section.arabic
        .split(RegExp(r'\n\s*\n'))
        .map((p) => p.trim())
        .where((p) => p.isNotEmpty)
        .toList();
    final repeat = (section.repeatLabel ?? '').trim();
    final showTranslation = _translationVisible(section);
    final number = _numbers[index];
    final arabicSize = _fontSize + 3;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (number != null &&
            widget.sections.length > 2 &&
            !palette.continuous)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Center(
              child: SectionNumberBadge(
                number: number,
                color: palette.gold,
                fontFamily: uiFont,
              ),
            ),
          ),
        if (repeat.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Center(
              child: _RepeatPill(
                label: repeat,
                palette: palette,
                fontFamily: uiFont,
              ),
            ),
          ),
        for (var i = 0; i < paragraphs.length; i++)
          Padding(
            padding: EdgeInsets.only(top: i == 0 ? 0 : arabicSize * 0.15),
            child: Text(
              paragraphs[i],
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: arabicFont,
                fontFamilyFallback: _arabicFallback,
                color: palette.ink,
                fontSize: arabicSize,
                height: _lineHeight,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        AnimatedSize(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: showTranslation
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (palette.continuous)
                      const SizedBox(height: 16)
                    else
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        child: GoldHairline(color: palette.gold, width: 120),
                      ),
                    Text(
                      section.translation.trim(),
                      textDirection: TextDirection.rtl,
                      textAlign: TextAlign.justify,
                      style: TextStyle(
                        fontFamily: uiFont,
                        color: palette.translation,
                        fontSize: math.max(13, _fontSize * 0.68),
                        height: math.max(1.9, _lineHeight - 0.25),
                      ),
                    ),
                  ],
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }

  Widget _buildEnding(ReaderPalette palette, String uiFont) {
    Widget line(bool towardStart) => Container(
      width: 56,
      height: 1,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            palette.gold.withValues(alpha: towardStart ? 0 : 0.55),
            palette.gold.withValues(alpha: towardStart ? 0.55 : 0),
          ],
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 40),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              line(true),
              const SizedBox(width: 10),
              EightPointStar(
                size: 9,
                color: palette.gold.withValues(alpha: 0.6),
              ),
              const SizedBox(width: 8),
              EightPointStar(size: 15, color: palette.gold),
              const SizedBox(width: 8),
              EightPointStar(
                size: 9,
                color: palette.gold.withValues(alpha: 0.6),
              ),
              const SizedBox(width: 10),
              line(false),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: palette.gold.withValues(alpha: palette.isDark ? 0.10 : 0.08),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: palette.gold.withValues(alpha: 0.35)),
            ),
            child: Text(
              widget.kind == ReaderKind.quran
                  ? 'صَدَقَ اللّٰهُ الْعَلِيُّ الْعَظِيمُ'
                  : 'التماس دعا',
              textDirection: TextDirection.rtl,
              style: TextStyle(
                fontFamily: uiFont,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: palette.isDark ? palette.gold : palette.muted,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ───────────────────────── برگه‌ها ─────────────────────────

  void _showSectionActions(
    ReaderSection section,
    ReaderPalette palette,
    String uiFont,
  ) {
    HapticFeedback.selectionClick();
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: palette.sheet,
      showDragHandle: false,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      builder: (ctx) {
        Widget tile(IconData icon, String label, VoidCallback onTap) {
          return _SheetTile(
            icon: icon,
            label: label,
            palette: palette,
            uiFont: uiFont,
            onTap: () {
              Navigator.pop(ctx);
              onTap();
            },
          );
        }

        return Directionality(
          textDirection: TextDirection.rtl,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 14),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _SheetHandle(palette: palette),
                  _SheetHeader(
                    palette: palette,
                    uiFont: uiFont,
                    eyebrow: section.isInstruction ? 'توضیح' : 'این بخش',
                    title: 'گزینه‌های کپی',
                    icon: Icons.content_copy_rounded,
                  ),
                  const SizedBox(height: 14),
                  _SheetCard(
                    palette: palette,
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        tile(
                          Icons.content_copy_rounded,
                          section.isInstruction ? 'کپی متن' : 'کپی این بخش',
                          () => _copy(_sectionCopyText(section), 'بخش کپی شد.'),
                        ),
                        if (!section.isInstruction &&
                            _translationVisible(section))
                          tile(
                            Icons.format_quote_rounded,
                            'کپی فقط متن عربی',
                            () => _copy(
                              _sectionCopyText(section, arabicOnly: true),
                              'متن عربی کپی شد.',
                            ),
                          ),
                        tile(
                          Icons.copy_all_rounded,
                          'کپی کل متن',
                          () => _copy(
                            _buildCopyText(),
                            'متن با موفقیت کپی شد.',
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _openSettings(ReaderPalette initialPalette, String uiFont) {
    final brightness = Theme.of(context).brightness;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: false,
      backgroundColor: initialPalette.sheet,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheet) {
            final palette = ReaderPalette.resolve(_themeMode, brightness);
            void update(VoidCallback fn) {
              if (!mounted) return;
              fn();
              setSheet(() {});
            }

            return AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              decoration: BoxDecoration(
                color: palette.sheet,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(30),
                ),
              ),
              child: _ReaderSettingsSheet(
                palette: palette,
                uiFont: uiFont,
                fontSize: _fontSize,
                showTranslation: _showTranslation,
                lineHeight: _lineHeight,
                themeMode: _themeMode,
                onFontSize: (v) => update(() => _setFontSize(v)),
                onTranslation: (v) => update(() => _setShowTranslation(v)),
                onLineHeight: (v) => update(() => _setLineHeight(v)),
                onTheme: (m) => update(() => _setTheme(m)),
              ),
            );
          },
        );
      },
    );
  }
}

// ───────────────────────── اجزای صفحه ─────────────────────────

/// هدر بزرگ جمع‌شوندهٔ صفحهٔ مطالعه — هم‌خانواده با هدرهای طراحی جدید
class _ReaderHero extends SliverPersistentHeaderDelegate {
  final ReaderPalette palette;
  final String uiFont;
  final double topPadding;
  final double expandedHeight;
  final String title;
  final String source;
  final ReaderKind kind;
  final List<(IconData, String)> meta;
  final ValueNotifier<double> progress;
  final String favoriteId;
  final VoidCallback onBack;
  final VoidCallback onCopy;
  final VoidCallback onSettings;

  _ReaderHero({
    required this.palette,
    required this.uiFont,
    required this.topPadding,
    required this.expandedHeight,
    required this.title,
    required this.source,
    required this.kind,
    required this.meta,
    required this.progress,
    required this.favoriteId,
    required this.onBack,
    required this.onCopy,
    required this.onSettings,
  });

  static const double barTop = 9;
  static const double bar = 66;
  static const double eyebrowHeight = 30;
  static const double chipHeight = 32;
  static const double bottomGap = 30;

  static TextStyle titleStyle(String title) => TextStyle(
    fontFamily: AppFonts.display,
    color: Colors.white,
    fontSize: title.length > 22 ? 30 : 36,
    height: 1.4,
    shadows: const [
      Shadow(color: Color(0x33000000), blurRadius: 10, offset: Offset(0, 3)),
    ],
  );

  @override
  double get minExtent => topPadding + bar;

  @override
  double get maxExtent => math.max(minExtent + 1, topPadding + expandedHeight);

  List<Color> get _gradient => palette.isDark
      ? const [Color(0xff0c3830), Color(0xff082520), Color(0xff041210)]
      : const [Color(0xff128070), Color(0xff0b6457), Color(0xff06433a)];

  Color get _gold => palette.isDark ? palette.gold : Brand.goldLight;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlaps) {
    final range = maxExtent - minExtent;
    final t = (shrinkOffset / range).clamp(0.0, 1.0);
    final fade = (1 - t * 2.2).clamp(0.0, 1.0);
    final collapsedFade = ((t - 0.55) / 0.45).clamp(0.0, 1.0);
    final radius = ui.lerpDouble(34, 24, t)!;
    final borderRadius = BorderRadius.vertical(bottom: Radius.circular(radius));
    final dark = palette.isDark;
    final glyph = switch (kind) {
      ReaderKind.dua => 'دعاء',
      ReaderKind.ziyarat => 'زيارة',
      ReaderKind.amal => 'أعمال',
      ReaderKind.quran => 'القرآن',
    };

    final hero = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: Brand.sh([
          BoxShadow(
            color: (dark ? Colors.black : Brand.tealDeep).withValues(
              alpha: dark ? 0.5 : 0.16 * (1 - t * 0.4),
            ),
            blurRadius: 30,
            offset: const Offset(0, 12),
          ),
        ]),
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: _gradient,
              stops: const [0, 0.5, 1],
            ),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Positioned.fill(
                child: ShaderMask(
                  blendMode: BlendMode.dstIn,
                  shaderCallback: (rect) => const LinearGradient(
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                    colors: [
                      Colors.white,
                      Color(0x55ffffff),
                      Colors.transparent,
                    ],
                    stops: [0, 0.5, 1],
                  ).createShader(rect),
                  child: IslamicPattern(
                    opacity: dark ? 0.05 : 0.075,
                    tileSize: 46,
                  ),
                ),
              ),
              Positioned(
                right: -80,
                top: -110,
                child: IgnorePointer(
                  child: Container(
                    width: 280,
                    height: 280,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          Colors.white.withValues(alpha: dark ? 0.06 : 0.14),
                          Colors.white.withValues(alpha: 0),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: IgnorePointer(
                  child: Align(
                    alignment: const Alignment(-1.3, 0.1),
                    child: SizedBox.square(
                      dimension: 260,
                      child: CustomPaint(
                        painter: RosettePainter(
                          color: _gold.withValues(alpha: dark ? 0.10 : 0.12),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              // واژهٔ بزرگ محو (واترمارک)
              Positioned(
                left: 16,
                bottom: 16,
                child: IgnorePointer(
                  child: Opacity(
                    opacity: fade * (dark ? 0.13 : 0.16),
                    child: Text(
                      glyph,
                      textDirection: TextDirection.rtl,
                      style: TextStyle(
                        fontFamily: 'Amiri',
                        fontSize: 104,
                        height: 1.1,
                        color: _gold,
                      ),
                    ),
                  ),
                ),
              ),
              // لبهٔ طلایی پایین
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  height: 2,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Brand.gold.withValues(alpha: 0),
                        Brand.gold.withValues(alpha: dark ? 0.85 : 0.75),
                        Brand.gold.withValues(alpha: 0),
                      ],
                    ),
                  ),
                ),
              ),
              // محتوای باز
              Positioned(
                right: 22,
                left: 22,
                top: topPadding + barTop + 48,
                bottom: bottomGap,
                child: ClipRect(
                  child: OverflowBox(
                    alignment: Alignment.bottomCenter,
                    minHeight: 0,
                    maxHeight: double.infinity,
                    child: IgnorePointer(
                      ignoring: fade < 0.3,
                      child: Opacity(
                        opacity: fade,
                        child: Transform.translate(
                          offset: Offset(0, t * 18),
                          child: _expandedContent(),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              // عنوان جمع‌شده
              Positioned(
                right: 20 + 44 + 12,
                left: 3 * 52.0 + 8,
                top: topPadding + barTop,
                height: 44,
                child: IgnorePointer(
                  child: Opacity(
                    opacity: collapsedFade,
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        title,
                        textDirection: TextDirection.rtl,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: titleStyle(title).copyWith(
                          fontSize: 20,
                          height: 1.3,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              // دکمه‌های شیشه‌ای
              Positioned(
                top: topPadding + barTop,
                left: 16,
                right: 16,
                height: 44,
                child: Row(
                  textDirection: TextDirection.rtl,
                  children: [
                    GlassButton(
                      tooltip: 'بازگشت',
                      icon: Icons.arrow_back_rounded,
                      onTap: onBack,
                      size: 44,
                    ),
                    const Spacer(),
                    GlassButton(
                      tooltip: 'تنظیمات مطالعه',
                      icon: Icons.tune_rounded,
                      onTap: onSettings,
                      size: 44,
                    ),
                    const SizedBox(width: 8),
                    GlassButton(
                      tooltip: 'کپی کل متن',
                      icon: Icons.copy_all_rounded,
                      onTap: onCopy,
                      size: 44,
                    ),
                    const SizedBox(width: 8),
                    GlassButton(
                      size: 44,
                      child: SizedBox.expand(
                        child: FavoriteButton(
                          id: favoriteId,
                          size: 22,
                          iconColor: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // نوار پیشرفت مطالعه
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: 3,
                child: ValueListenableBuilder<double>(
                  valueListenable: progress,
                  builder: (context, value, _) => Align(
                    alignment: Alignment.centerRight,
                    child: FractionallySizedBox(
                      widthFactor: value,
                      heightFactor: 1,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              _gold.withValues(alpha: 0.75),
                              _gold,
                            ],
                          ),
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
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Directionality(textDirection: TextDirection.rtl, child: hero),
    );
  }

  Widget _expandedContent() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // برچسب نوع
        Container(
          height: eyebrowHeight,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            color: _gold.withValues(alpha: 0.14),
            border: Border.all(color: _gold.withValues(alpha: 0.45)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              EightPointStar(size: 10, color: _gold),
              const SizedBox(width: 7),
              Text(
                kind.label,
                textDirection: TextDirection.rtl,
                style: TextStyle(
                  fontFamily: uiFont,
                  color: _gold,
                  fontSize: 12.5,
                  height: 1.2,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Text(
          title,
          textDirection: TextDirection.rtl,
          textAlign: TextAlign.right,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: titleStyle(title),
        ),
        if (source.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            source,
            textDirection: TextDirection.rtl,
            textAlign: TextAlign.right,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: uiFont,
              fontSize: 13.5,
              height: 1.6,
              color: Colors.white.withValues(alpha: 0.78),
            ),
          ),
        ],
        const SizedBox(height: 16),
        SizedBox(
          height: chipHeight,
          child: Row(
            children: [
              for (var i = 0; i < meta.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                _HeroChip(
                  icon: meta[i].$1,
                  label: meta[i].$2,
                  gold: _gold,
                  uiFont: uiFont,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  @override
  bool shouldRebuild(covariant _ReaderHero old) =>
      old.palette != palette ||
      old.title != title ||
      old.source != source ||
      old.topPadding != topPadding ||
      old.expandedHeight != expandedHeight ||
      old.uiFont != uiFont ||
      old.meta.length != meta.length;
}

class _HeroChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color gold;
  final String uiFont;

  const _HeroChip({
    required this.icon,
    required this.label,
    required this.gold,
    required this.uiFont,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: _ReaderHero.chipHeight,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Colors.white.withValues(alpha: 0.12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        textDirection: TextDirection.rtl,
        children: [
          Icon(icon, size: 15, color: gold),
          const SizedBox(width: 6),
          Text(
            label,
            textDirection: TextDirection.rtl,
            style: TextStyle(
              fontFamily: uiFont,
              color: Colors.white,
              fontSize: 12.5,
              height: 1.2,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _Bismillah extends StatelessWidget {
  final String text;
  final ReaderPalette palette;
  final String fontFamily;
  final double fontSize;

  const _Bismillah({
    required this.text,
    required this.palette,
    required this.fontFamily,
    required this.fontSize,
  });

  @override
  Widget build(BuildContext context) {
    final color = palette.isDark ? palette.gold : palette.primary;
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 30, 22, 26),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (!palette.continuous) ...[
                EightPointStar(size: 10, color: palette.gold),
                const SizedBox(width: 14),
              ],
              Flexible(
                child: Text(
                  text,
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: fontFamily,
                    fontFamilyFallback: _arabicFallback,
                    fontSize: fontSize,
                    height: 1.9,
                    color: color,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (!palette.continuous) ...[
                const SizedBox(width: 14),
                EightPointStar(size: 10, color: palette.gold),
              ],
            ],
          ),
          if (!palette.continuous) ...[
            const SizedBox(height: 6),
            GoldHairline(color: palette.gold, width: 180),
          ],
        ],
      ),
    );
  }
}

class _InstructionNote extends StatelessWidget {
  final String text;
  final ReaderPalette palette;
  final String fontFamily;
  final double fontSize;

  const _InstructionNote({
    required this.text,
    required this.palette,
    required this.fontFamily,
    required this.fontSize,
  });

  static final RegExp _url = RegExp(r'^https?://\S+$');

  @override
  Widget build(BuildContext context) {
    final lines = text
        .split(RegExp(r'\n\s*\n|\n'))
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();
    final size = math.max(13.0, fontSize);

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      decoration: BoxDecoration(
        color: palette.noteBackground,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: palette.noteBorder, width: 1.4),
      ),
      child: Row(
        textDirection: TextDirection.rtl,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Accent bar so explanations stand out from translations,
          // especially in night mode.
          Container(
            width: 4,
            decoration: BoxDecoration(
              color: palette.noteIcon,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  textDirection: TextDirection.rtl,
                  children: [
                    Icon(
                      Icons.info_rounded,
                      size: 16,
                      color: palette.noteIcon,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'توضیح',
                      textDirection: TextDirection.rtl,
                      style: TextStyle(
                        fontFamily: fontFamily,
                        fontSize: math.max(12.0, size * 0.85),
                        fontWeight: FontWeight.w700,
                        color: palette.noteIcon,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                for (final line in lines)
                  if (_url.hasMatch(line))
                    Text(
                      line,
                      textDirection: TextDirection.ltr,
                      textAlign: TextAlign.right,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        height: 1.8,
                        color: palette.muted,
                      ),
                    )
                  else
                    Text(
                      line,
                      textDirection: TextDirection.rtl,
                      textAlign: TextAlign.justify,
                      style: TextStyle(
                        fontFamily: fontFamily,
                        fontSize: size,
                        height: 1.95,
                        fontWeight: FontWeight.w600,
                        color: palette.noteText,
                      ),
                    ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RepeatPill extends StatelessWidget {
  final String label;
  final ReaderPalette palette;
  final String fontFamily;

  const _RepeatPill({
    required this.label,
    required this.palette,
    required this.fontFamily,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: palette.gold.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: palette.gold.withValues(alpha: 0.45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        textDirection: TextDirection.rtl,
        children: [
          Icon(Icons.repeat_rounded, size: 14, color: palette.gold),
          const SizedBox(width: 6),
          Text(
            label,
            textDirection: TextDirection.rtl,
            style: TextStyle(
              fontFamily: fontFamily,
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: palette.isDark ? palette.gold : palette.ink,
            ),
          ),
        ],
      ),
    );
  }
}

/// دکمهٔ شناور شیشه‌ای تنظیم متن — هم‌خانواده با نوار ناوبری شناور
class _ReaderFab extends StatelessWidget {
  final ReaderPalette palette;
  final VoidCallback onTap;

  const _ReaderFab({required this.palette, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final dark = palette.isDark;
    final accent = dark ? palette.gold : palette.primary;
    return Semantics(
      button: true,
      label: 'تنظیم متن',
      child: PressableScale(
        pressedScale: 0.94,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            boxShadow: Brand.sh([
              BoxShadow(
                color: (dark ? Colors.black : Brand.tealDeep).withValues(
                  alpha: dark ? 0.5 : 0.16,
                ),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ]),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: BackdropFilter(
              filter: ui.ImageFilter.blur(sigmaX: 12, sigmaY: 12),
              child: Material(
                color: dark
                    ? const Color(0xff0c1d19).withValues(alpha: 0.86)
                    : Colors.white.withValues(alpha: 0.86),
                shape: StadiumBorder(
                  side: BorderSide(
                    color: dark
                        ? palette.gold.withValues(alpha: 0.28)
                        : Brand.teal.withValues(alpha: 0.10),
                  ),
                ),
                child: InkWell(
                  customBorder: const StadiumBorder(),
                  onTap: onTap,
                  child: SizedBox(
                    height: 54,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(7, 7, 18, 7),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                begin: Alignment.topRight,
                                end: Alignment.bottomLeft,
                                colors: dark
                                    ? const [
                                        Color(0xff1a8a77),
                                        Color(0xff0d5247),
                                      ]
                                    : const [Brand.tealBright, Brand.tealDeep],
                              ),
                            ),
                            child: const Icon(
                              Icons.tune_rounded,
                              size: 20,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            'Aa',
                            textDirection: TextDirection.ltr,
                            style: TextStyle(
                              fontSize: 18,
                              height: 1.1,
                              fontWeight: FontWeight.w800,
                              color: accent,
                            ),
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
    );
  }
}

// ───────────────────────── اجزای برگه‌ها ─────────────────────────

class _SheetHandle extends StatelessWidget {
  final ReaderPalette palette;
  const _SheetHandle({required this.palette});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 42,
        height: 4.5,
        margin: const EdgeInsets.only(top: 12, bottom: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(3),
          color: palette.muted.withValues(alpha: 0.35),
        ),
      ),
    );
  }
}

class _SheetHeader extends StatelessWidget {
  final ReaderPalette palette;
  final String uiFont;
  final String eyebrow;
  final String title;
  final IconData icon;

  const _SheetHeader({
    required this.palette,
    required this.uiFont,
    required this.eyebrow,
    required this.title,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final dark = palette.isDark;
    return Row(
      textDirection: TextDirection.rtl,
      children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: dark
                  ? const [Color(0xff16705f), Color(0xff0a3d35)]
                  : const [Brand.tealBright, Brand.tealDeep],
            ),
            border: Border.all(color: Brand.gold.withValues(alpha: 0.45)),
          ),
          child: Icon(icon, size: 21, color: Brand.goldLight),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  EightPointStar(size: 8, color: palette.gold),
                  const SizedBox(width: 6),
                  Text(
                    eyebrow,
                    style: TextStyle(
                      fontFamily: uiFont,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: palette.gold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: AppFonts.display,
                  fontSize: 21,
                  height: 1.35,
                  color: palette.ink,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SheetCard extends StatelessWidget {
  final ReaderPalette palette;
  final Widget child;
  final EdgeInsetsGeometry padding;

  const _SheetCard({
    required this.palette,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(14, 12, 14, 14),
  });

  @override
  Widget build(BuildContext context) {
    final dark = palette.isDark;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: dark
            ? Colors.white.withValues(alpha: 0.04)
            : palette.ink.withValues(alpha: 0.03),
        border: Border.all(
          color: dark
              ? palette.gold.withValues(alpha: 0.14)
              : palette.ink.withValues(alpha: 0.07),
        ),
      ),
      child: child,
    );
  }
}

class _SheetTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final ReaderPalette palette;
  final String uiFont;
  final VoidCallback onTap;

  const _SheetTile({
    required this.icon,
    required this.label,
    required this.palette,
    required this.uiFont,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        child: Row(
          textDirection: TextDirection.rtl,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(13),
                color: palette.gold.withValues(alpha: 0.12),
                border: Border.all(color: palette.gold.withValues(alpha: 0.3)),
              ),
              child: Icon(icon, size: 19, color: palette.gold),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontFamily: uiFont,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: palette.ink,
                ),
              ),
            ),
            Icon(
              Icons.chevron_left_rounded,
              size: 20,
              color: palette.muted.withValues(alpha: 0.7),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReaderSettingsSheet extends StatelessWidget {
  final ReaderPalette palette;
  final String uiFont;
  final double fontSize;
  final bool showTranslation;
  final double lineHeight;
  final ReaderThemeMode themeMode;
  final ValueChanged<double> onFontSize;
  final ValueChanged<bool> onTranslation;
  final ValueChanged<double> onLineHeight;
  final ValueChanged<ReaderThemeMode> onTheme;

  const _ReaderSettingsSheet({
    required this.palette,
    required this.uiFont,
    required this.fontSize,
    required this.showTranslation,
    required this.lineHeight,
    required this.themeMode,
    required this.onFontSize,
    required this.onTranslation,
    required this.onLineHeight,
    required this.onTheme,
  });

  TextStyle get _label => TextStyle(
    fontFamily: uiFont,
    fontSize: 13.5,
    fontWeight: FontWeight.w700,
    color: palette.ink,
  );

  Widget _sectionTitle(IconData icon, String text, {Widget? trailing}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icon, size: 17, color: palette.gold),
          const SizedBox(width: 7),
          Text(text, style: _label),
          const Spacer(),
          ?trailing,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final accent = palette.isDark ? palette.gold : palette.primary;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _SheetHandle(palette: palette),
              _SheetHeader(
                palette: palette,
                uiFont: uiFont,
                eyebrow: 'متن و نمایش',
                title: 'تنظیمات مطالعه',
                icon: Icons.tune_rounded,
              ),
              const SizedBox(height: 16),
              // اندازهٔ متن
              _SheetCard(
                palette: palette,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _sectionTitle(
                      Icons.format_size_rounded,
                      'اندازهٔ متن',
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          color: accent.withValues(alpha: 0.12),
                        ),
                        child: Text(
                          toPersianDigits(fontSize.round()),
                          style: _label.copyWith(color: accent),
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        _StepButton(
                          label: 'A-',
                          big: false,
                          palette: palette,
                          onTap: fontSize > FontSizeService.minFontSize
                              ? () => onFontSize(fontSize - 1)
                              : null,
                        ),
                        Expanded(
                          child: SliderTheme(
                            data: SliderTheme.of(context).copyWith(
                              activeTrackColor: accent,
                              thumbColor: accent,
                              inactiveTrackColor: accent.withValues(
                                alpha: 0.18,
                              ),
                              overlayColor: accent.withValues(alpha: 0.12),
                              trackHeight: 4,
                            ),
                            child: Slider(
                              value: fontSize,
                              min: FontSizeService.minFontSize,
                              max: FontSizeService.maxFontSize,
                              divisions:
                                  (FontSizeService.maxFontSize -
                                          FontSizeService.minFontSize)
                                      .round(),
                              onChanged: onFontSize,
                            ),
                          ),
                        ),
                        _StepButton(
                          label: 'A+',
                          big: true,
                          palette: palette,
                          onTap: fontSize < FontSizeService.maxFontSize
                              ? () => onFontSize(fontSize + 1)
                              : null,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              // فاصلهٔ سطرها
              _SheetCard(
                palette: palette,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _sectionTitle(
                      Icons.format_line_spacing_rounded,
                      'فاصلهٔ سطرها',
                    ),
                    _Segmented<double>(
                      palette: palette,
                      uiFont: uiFont,
                      value: lineHeight,
                      onChanged: onLineHeight,
                      segments: const [
                        (1.9, 'فشرده'),
                        (2.2, 'متعادل'),
                        (2.5, 'باز'),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              // حالت نمایش
              _SheetCard(
                palette: palette,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _sectionTitle(Icons.palette_outlined, 'حالت نمایش'),
                    Row(
                      children: [
                        for (final entry in const [
                          (ReaderThemeMode.auto, 'خودکار', null),
                          (ReaderThemeMode.light, 'روشن', ReaderPalette.light),
                          (ReaderThemeMode.sepia, 'کرم', ReaderPalette.sepia),
                          (ReaderThemeMode.night, 'شب', ReaderPalette.night),
                        ])
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 3,
                              ),
                              child: _ThemeOption(
                                label: entry.$2,
                                preview: entry.$3,
                                selected: themeMode == entry.$1,
                                palette: palette,
                                uiFont: uiFont,
                                onTap: () => onTheme(entry.$1),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              // ترجمه
              _SheetCard(
                palette: palette,
                padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
                child: Row(
                  children: [
                    Icon(Icons.translate_rounded, size: 17, color: palette.gold),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('نمایش ترجمه', style: _label),
                          const SizedBox(height: 2),
                          Text(
                            'توضیحات و دستورها همیشه نمایش داده می‌شوند',
                            style: TextStyle(
                              fontFamily: uiFont,
                              fontSize: 11.5,
                              height: 1.5,
                              color: palette.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch.adaptive(
                      value: showTranslation,
                      onChanged: onTranslation,
                      activeThumbColor: Colors.white,
                      activeTrackColor: accent,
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

class _StepButton extends StatelessWidget {
  final String label;
  final bool big;
  final ReaderPalette palette;
  final VoidCallback? onTap;

  const _StepButton({
    required this.label,
    required this.big,
    required this.palette,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return PressableScale(
      pressedScale: 0.9,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: palette.sheet,
            border: Border.all(color: palette.gold.withValues(alpha: 0.4)),
          ),
          child: Text(
            label,
            textDirection: TextDirection.ltr,
            style: TextStyle(
              fontSize: big ? 17 : 13,
              fontWeight: FontWeight.w800,
              color: enabled
                  ? palette.ink
                  : palette.muted.withValues(alpha: 0.5),
            ),
          ),
        ),
      ),
    );
  }
}

/// انتخابگر کپسولی هم‌خانواده با طراحی جدید (با رنگ‌های صفحهٔ مطالعه)
class _Segmented<T> extends StatelessWidget {
  final ReaderPalette palette;
  final String uiFont;
  final T value;
  final ValueChanged<T> onChanged;
  final List<(T, String)> segments;

  const _Segmented({
    required this.palette,
    required this.uiFont,
    required this.value,
    required this.onChanged,
    required this.segments,
  });

  @override
  Widget build(BuildContext context) {
    const height = 46.0;
    final dark = palette.isDark;
    final index = segments.indexWhere((s) => s.$1 == value);
    return Container(
      height: height,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: dark
            ? Colors.white.withValues(alpha: 0.05)
            : Brand.teal.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(height / 2),
        border: Border.all(
          color: dark
              ? palette.gold.withValues(alpha: 0.14)
              : palette.ink.withValues(alpha: 0.07),
        ),
      ),
      child: LayoutBuilder(
        builder: (context, c) {
          final w = c.maxWidth / segments.length;
          return Stack(
            children: [
              if (index >= 0)
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 320),
                  curve: Curves.easeOutCubic,
                  right: w * index,
                  top: 0,
                  bottom: 0,
                  width: w,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(height / 2),
                      gradient: LinearGradient(
                        begin: Alignment.topRight,
                        end: Alignment.bottomLeft,
                        colors: dark
                            ? const [Color(0xff16705f), Color(0xff0c4a40)]
                            : const [Brand.tealBright, Brand.teal],
                      ),
                      border: Border.all(
                        color: Brand.gold.withValues(alpha: 0.45),
                      ),
                    ),
                  ),
                ),
              Row(
                textDirection: TextDirection.rtl,
                children: [
                  for (final s in segments)
                    Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          onChanged(s.$1);
                        },
                        child: Center(
                          child: Text(
                            s.$2,
                            maxLines: 1,
                            textDirection: TextDirection.rtl,
                            style: TextStyle(
                              fontFamily: uiFont,
                              fontSize: 13,
                              fontWeight: s.$1 == value
                                  ? FontWeight.w800
                                  : FontWeight.w600,
                              color: s.$1 == value
                                  ? Colors.white
                                  : palette.translation,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ThemeOption extends StatelessWidget {
  final String label;
  final ReaderPalette? preview;
  final bool selected;
  final ReaderPalette palette;
  final String uiFont;
  final VoidCallback onTap;

  const _ThemeOption({
    required this.label,
    required this.preview,
    required this.selected,
    required this.palette,
    required this.uiFont,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final accent = palette.isDark ? palette.gold : palette.primary;
    final p = preview;
    return PressableScale(
      pressedScale: 0.94,
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.fromLTRB(4, 10, 4, 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            color: selected
                ? accent.withValues(alpha: 0.10)
                : Colors.transparent,
            border: Border.all(
              color: selected
                  ? accent.withValues(alpha: 0.8)
                  : palette.muted.withValues(alpha: 0.22),
              width: selected ? 1.6 : 1,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: p == null
                          ? const LinearGradient(
                              begin: Alignment.topRight,
                              end: Alignment.bottomLeft,
                              colors: [
                                Color(0xfffaf6ef),
                                Color(0xfffaf6ef),
                                Color(0xff0b1513),
                                Color(0xff0b1513),
                              ],
                              stops: [0, 0.5, 0.5, 1],
                            )
                          : null,
                      color: p?.background,
                      border: Border.all(
                        color: palette.muted.withValues(alpha: 0.35),
                      ),
                    ),
                    alignment: Alignment.center,
                    child: p == null
                        ? Icon(
                            Icons.brightness_auto_rounded,
                            size: 17,
                            color: palette.gold,
                          )
                        : Text(
                            'ع',
                            style: TextStyle(
                              fontFamily: 'Amiri',
                              fontSize: 17,
                              height: 1.2,
                              color: p.ink,
                            ),
                          ),
                  ),
                  if (selected)
                    Positioned(
                      right: -4,
                      bottom: -3,
                      child: Container(
                        width: 18,
                        height: 18,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: accent,
                          border: Border.all(color: palette.sheet, width: 2),
                        ),
                        child: Icon(
                          Icons.check_rounded,
                          size: 11,
                          color: palette.isDark ? palette.sheet : Colors.white,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 7),
              Text(
                label,
                maxLines: 1,
                style: TextStyle(
                  fontFamily: uiFont,
                  fontSize: 12,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                  color: selected ? accent : palette.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
