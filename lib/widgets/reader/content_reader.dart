import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../main.dart';
import '../../services/font_size_service.dart';
import '../../services/reader_settings_service.dart';
import '../../theme/arabic_text.dart';
import '../favorite_button.dart';
import '../motion.dart';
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
  late final double _expandedHeight =
      214 +
      (widget.title.length > 22 ? 40 : 0) +
      (widget.source.trim().isNotEmpty ? 34 : 0);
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
    final topPadding = MediaQuery.paddingOf(context).top;
    const bottomHeight = 3.0;
    return SliverAppBar(
      pinned: true,
      stretch: true,
      expandedHeight: _expandedHeight,
      backgroundColor: palette.headerGradient.last,
      foregroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      systemOverlayStyle: SystemUiOverlayStyle.light,
      leading: IconButton(
        icon: const Icon(Icons.arrow_forward_ios_rounded, size: 20),
        tooltip: 'بازگشت',
        onPressed: () => Navigator.of(context).maybePop(),
      ),
      actions: [
        FavoriteButton(
          id: widget.favoriteId,
          size: 23,
          iconColor: Colors.white,
        ),
        IconButton(
          tooltip: 'کپی کل متن',
          icon: const Icon(Icons.copy_all_rounded, size: 22),
          onPressed: () => _copy(_buildCopyText(), 'متن با موفقیت کپی شد.'),
        ),
        IconButton(
          tooltip: 'تنظیمات مطالعه',
          icon: const Icon(Icons.tune_rounded, size: 22),
          onPressed: () => _openSettings(palette, uiFont),
        ),
        const SizedBox(width: 4),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(bottomHeight),
        child: ValueListenableBuilder<double>(
          valueListenable: _progress,
          builder: (context, value, _) {
            return Container(
              height: bottomHeight,
              alignment: Alignment.centerRight,
              color: palette.headerGold.withValues(alpha: 0.18),
              child: FractionallySizedBox(
                widthFactor: value,
                heightFactor: 1,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        palette.headerGold.withValues(alpha: 0.75),
                        palette.headerGold,
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
      flexibleSpace: LayoutBuilder(
        builder: (context, constraints) {
          final minH = kToolbarHeight + topPadding + bottomHeight;
          final maxH = _expandedHeight + topPadding;
          final t = ((constraints.maxHeight - minH) / (maxH - minH)).clamp(
            0.0,
            1.0,
          );
          return _HeaderBackground(
            palette: palette,
            expandedT: t,
            topPadding: topPadding,
            title: widget.title,
            source: widget.source,
            kindLabel: widget.kind.label,
            uiFont: uiFont,
          );
        },
      ),
    );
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
            fontSize: _fontSize * 0.64,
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
    return Padding(
      padding: const EdgeInsets.only(bottom: 40),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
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
            ],
          ),
          const SizedBox(height: 10),
          Text(
            widget.kind == ReaderKind.quran
                ? 'صَدَقَ اللّٰهُ الْعَلِيُّ الْعَظِيمُ'
                : 'التماس دعا',
            textDirection: TextDirection.rtl,
            style: TextStyle(
              fontFamily: uiFont,
              fontSize: 12,
              color: palette.muted,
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
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        Widget tile(IconData icon, String label, VoidCallback onTap) {
          return ListTile(
            leading: Icon(icon, color: palette.gold),
            title: Text(
              label,
              style: TextStyle(fontFamily: uiFont, color: palette.ink),
            ),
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
              padding: const EdgeInsets.only(bottom: 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  tile(
                    Icons.content_copy_rounded,
                    section.isInstruction ? 'کپی متن' : 'کپی این بخش',
                    () => _copy(_sectionCopyText(section), 'بخش کپی شد.'),
                  ),
                  if (!section.isInstruction && _translationVisible(section))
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
                    () => _copy(_buildCopyText(), 'متن با موفقیت کپی شد.'),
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
      showDragHandle: true,
      backgroundColor: initialPalette.sheet,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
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

            return _ReaderSettingsSheet(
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
            );
          },
        );
      },
    );
  }
}

// ───────────────────────── اجزای صفحه ─────────────────────────

class _HeaderBackground extends StatelessWidget {
  final ReaderPalette palette;
  final double expandedT;
  final double topPadding;
  final String title;
  final String source;
  final String kindLabel;
  final String uiFont;

  const _HeaderBackground({
    required this.palette,
    required this.expandedT,
    required this.topPadding,
    required this.title,
    required this.source,
    required this.kindLabel,
    required this.uiFont,
  });

  @override
  Widget build(BuildContext context) {
    final t = expandedT;
    final collapsedOpacity = ((0.35 - t) / 0.35).clamp(0.0, 1.0);
    final expandedOpacity = ((t - 0.25) / 0.75).clamp(0.0, 1.0);

    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: palette.headerGradient,
            ),
          ),
        ),
        IgnorePointer(
          child: ClipRect(
            child: ShaderMask(
              blendMode: BlendMode.dstIn,
              shaderCallback: (rect) => const RadialGradient(
                center: Alignment(0, 0.15),
                radius: 1.1,
                colors: [Colors.white, Color(0x55ffffff), Colors.transparent],
                stops: [0, 0.6, 1],
              ).createShader(rect),
              child: CustomPaint(
                painter: HeaderOrnamentPainter(
                  lineColor: Colors.white.withValues(alpha: 0.06),
                  goldColor: palette.headerGold.withValues(
                    alpha: 0.22 * expandedOpacity,
                  ),
                  medallionTop: topPadding + kToolbarHeight - 14,
                  medallionBottomInset: 16,
                ),
              ),
            ),
          ),
        ),
        // عنوان باز
        Positioned(
          left: 24,
          right: 24,
          top: topPadding + kToolbarHeight - 14,
          bottom: 16,
          child: ClipRect(
            child: OverflowBox(
              minHeight: 0,
              maxHeight: double.infinity,
              child: Opacity(
                opacity: expandedOpacity,
                child: Transform.translate(
                  offset: Offset(0, (1 - t) * 18),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          EightPointStar(size: 8, color: palette.headerGold),
                          const SizedBox(width: 8),
                          Text(
                            kindLabel,
                            textDirection: TextDirection.rtl,
                            style: TextStyle(
                              fontFamily: uiFont,
                              fontSize: 12.5,
                              letterSpacing: 1.5,
                              fontWeight: FontWeight.w600,
                              color: palette.headerGold,
                            ),
                          ),
                          const SizedBox(width: 8),
                          EightPointStar(size: 8, color: palette.headerGold),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        title,
                        textDirection: TextDirection.rtl,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'Estedad',
                          fontSize: 27,
                          height: 1.45,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          shadows: [
                            Shadow(
                              color: Color(0x40000000),
                              blurRadius: 12,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                      ),
                      if (source.trim().isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          source.trim(),
                          textDirection: TextDirection.rtl,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: uiFont,
                            fontSize: 12,
                            height: 1.6,
                            color: Colors.white.withValues(alpha: 0.68),
                          ),
                        ),
                      ],
                      const SizedBox(height: 14),
                      GoldHairline(color: palette.headerGold, width: 110),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        // عنوان جمع‌شده در نوار بالا
        Positioned(
          left: 56,
          right: 150,
          top: topPadding,
          height: kToolbarHeight,
          child: IgnorePointer(
            child: Opacity(
              opacity: collapsedOpacity,
              child: Center(
                child: Text(
                  title,
                  textDirection: TextDirection.rtl,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Estedad',
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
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
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: palette.noteBackground,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: palette.noteBorder),
      ),
      child: Row(
        textDirection: TextDirection.rtl,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(top: size * 0.35),
            child: Icon(
              Icons.info_outline_rounded,
              size: 18,
              color: palette.noteIcon,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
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

class _ReaderFab extends StatelessWidget {
  final ReaderPalette palette;
  final VoidCallback onTap;

  const _ReaderFab({required this.palette, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: palette.isDark ? 0.35 : 0.10),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: palette.sheet,
        shape: StadiumBorder(
          side: BorderSide(color: palette.gold.withValues(alpha: 0.5)),
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.text_fields_rounded, size: 20, color: palette.gold),
                const SizedBox(width: 6),
                Text(
                  'تنظیم متن',
                  textDirection: TextDirection.rtl,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: palette.ink,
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
    fontWeight: FontWeight.w600,
    color: palette.ink,
  );

  @override
  Widget build(BuildContext context) {
    final accent = palette.isDark ? palette.gold : palette.primary;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 0, 22, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'تنظیمات مطالعه',
                textAlign: TextAlign.center,
                style: _label.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 18),
              // اندازهٔ متن
              Row(
                children: [
                  Text('اندازهٔ متن', style: _label),
                  const Spacer(),
                  Text(
                    toPersianDigits(fontSize.round()),
                    style: _label.copyWith(color: palette.muted),
                  ),
                ],
              ),
              Row(
                children: [
                  _RoundIcon(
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
                        inactiveTrackColor: accent.withValues(alpha: 0.18),
                        overlayColor: accent.withValues(alpha: 0.12),
                        trackHeight: 3,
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
                  _RoundIcon(
                    label: 'A+',
                    big: true,
                    palette: palette,
                    onTap: fontSize < FontSizeService.maxFontSize
                        ? () => onFontSize(fontSize + 1)
                        : null,
                  ),
                ],
              ),
              const SizedBox(height: 14),
              // فاصلهٔ سطرها
              Text('فاصلهٔ سطرها', style: _label),
              const SizedBox(height: 10),
              Row(
                children: [
                  for (final entry in const [
                    (1.9, 'فشرده'),
                    (2.2, 'متعادل'),
                    (2.5, 'باز'),
                  ])
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: _ChoiceChip(
                          label: entry.$2,
                          selected: lineHeight == entry.$1,
                          palette: palette,
                          uiFont: uiFont,
                          onTap: () => onLineHeight(entry.$1),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 18),
              // حالت نمایش
              Text('حالت نمایش', style: _label),
              const SizedBox(height: 10),
              Row(
                children: [
                  for (final entry in const [
                    (ReaderThemeMode.auto, 'خودکار', null),
                    (ReaderThemeMode.light, 'روشن', ReaderPalette.light),
                    (ReaderThemeMode.sepia, 'کرم', ReaderPalette.sepia),
                    (ReaderThemeMode.night, 'شب', ReaderPalette.night),
                  ])
                    Expanded(
                      child: _ThemeSwatch(
                        label: entry.$2,
                        preview: entry.$3,
                        selected: themeMode == entry.$1,
                        palette: palette,
                        uiFont: uiFont,
                        onTap: () => onTheme(entry.$1),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              // ترجمه
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                value: showTranslation,
                onChanged: onTranslation,
                activeThumbColor: accent,
                title: Text('نمایش ترجمه', style: _label),
                subtitle: Text(
                  'توضیحات و دستورها همیشه نمایش داده می‌شوند',
                  style: TextStyle(
                    fontFamily: uiFont,
                    fontSize: 11.5,
                    color: palette.muted,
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

class _RoundIcon extends StatelessWidget {
  final String label;
  final bool big;
  final ReaderPalette palette;
  final VoidCallback? onTap;

  const _RoundIcon({
    required this.label,
    required this.big,
    required this.palette,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return InkResponse(
      onTap: onTap,
      radius: 24,
      child: Container(
        width: 40,
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: palette.gold.withValues(alpha: 0.45)),
        ),
        child: Text(
          label,
          textDirection: TextDirection.ltr,
          style: TextStyle(
            fontSize: big ? 17 : 13,
            fontWeight: FontWeight.w700,
            color: enabled ? palette.ink : palette.muted.withValues(alpha: 0.5),
          ),
        ),
      ),
    );
  }
}

class _ChoiceChip extends StatelessWidget {
  final String label;
  final bool selected;
  final ReaderPalette palette;
  final String uiFont;
  final VoidCallback onTap;

  const _ChoiceChip({
    required this.label,
    required this.selected,
    required this.palette,
    required this.uiFont,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final accent = palette.isDark ? palette.gold : palette.primary;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? accent.withValues(alpha: 0.12) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? accent : palette.muted.withValues(alpha: 0.3),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: uiFont,
            fontSize: 13,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? accent : palette.ink,
          ),
        ),
      ),
    );
  }
}

class _ThemeSwatch extends StatelessWidget {
  final String label;
  final ReaderPalette? preview;
  final bool selected;
  final ReaderPalette palette;
  final String uiFont;
  final VoidCallback onTap;

  const _ThemeSwatch({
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
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 46,
              height: 46,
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
                  color: selected
                      ? accent
                      : palette.muted.withValues(alpha: 0.35),
                  width: selected ? 2.2 : 1,
                ),
              ),
              alignment: Alignment.center,
              child: p == null
                  ? Icon(
                      Icons.brightness_auto_rounded,
                      size: 18,
                      color: palette.gold,
                    )
                  : Text(
                      'ع',
                      style: TextStyle(
                        fontFamily: 'Amiri',
                        fontSize: 18,
                        height: 1.2,
                        color: p.ink,
                      ),
                    ),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                fontFamily: uiFont,
                fontSize: 12,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? accent : palette.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
