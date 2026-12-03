import 'package:flutter/material.dart';

import '../models/dua.dart';
import '../services/favorite_service.dart';
import '../services/font_size_service.dart';
import '../widgets/reader/content_reader.dart';

class DuaScreen extends StatelessWidget {
  final Dua dua;

  const DuaScreen({super.key, required this.dua});

  @override
  Widget build(BuildContext context) {
    return ContentReader(
      title: dua.title,
      kind: ReaderKind.dua,
      favoriteId: FavoriteService().duaId(dua.id),
      loadFontSize: FontSizeService.getDuaFontSize,
      saveFontSize: FontSizeService.setDuaFontSize,
      sections: [
        for (final s in dua.sections)
          ReaderSection(
            arabic: s.arabic,
            translation: s.translation,
            repeatLabel: s.repeatLabel,
          ),
      ],
    );
  }
}
