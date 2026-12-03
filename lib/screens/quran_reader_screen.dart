import 'package:flutter/material.dart';

import '../models/quran.dart';
import '../services/font_size_service.dart';
import '../widgets/reader/content_reader.dart';

/// صفحهٔ مطالعهٔ سوره — همان طراحی مشترک دعا/زیارت/اعمال
class QuranReaderScreen extends StatelessWidget {
  final QuranSurah surah;

  const QuranReaderScreen({super.key, required this.surah});

  @override
  Widget build(BuildContext context) {
    final arabicName = surah.arabicName.trim();
    return ContentReader(
      title: 'سوره ${surah.name}',
      source: arabicName.isEmpty ? '' : 'سُورَةُ $arabicName · ${surah.versesCount} آیه',
      kind: ReaderKind.quran,
      favoriteId: surah.id,
      loadFontSize: FontSizeService.getQuranFontSize,
      saveFontSize: FontSizeService.setQuranFontSize,
      sections: [
        for (final v in surah.verses)
          ReaderSection(arabic: v.arabic, translation: v.translation),
      ],
    );
  }
}
