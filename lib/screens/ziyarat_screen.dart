import 'package:flutter/material.dart';

import '../models/ziyarat.dart';
import '../services/favorite_service.dart';
import '../services/font_size_service.dart';
import '../widgets/reader/content_reader.dart';

class ZiyaratScreen extends StatelessWidget {
  final Ziyarat ziyarat;

  const ZiyaratScreen({super.key, required this.ziyarat});

  @override
  Widget build(BuildContext context) {
    return ContentReader(
      title: ziyarat.title,
      kind: ReaderKind.ziyarat,
      favoriteId: FavoriteService().ziyaratId(ziyarat.id),
      loadFontSize: FontSizeService.getZiyaratFontSize,
      saveFontSize: FontSizeService.setZiyaratFontSize,
      sections: [
        for (final s in ziyarat.sections)
          ReaderSection(
            arabic: s.arabic,
            translation: s.translation,
            repeatLabel: s.repeatLabel,
          ),
      ],
    );
  }
}
