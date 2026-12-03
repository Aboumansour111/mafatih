import 'package:flutter/material.dart';

import '../models/amal.dart';
import '../services/favorite_service.dart';
import '../services/font_size_service.dart';
import '../widgets/reader/content_reader.dart';

class AmalScreen extends StatelessWidget {
  final Amal amal;

  const AmalScreen({super.key, required this.amal});

  @override
  Widget build(BuildContext context) {
    return ContentReader(
      title: amal.title,
      source: amal.source,
      kind: ReaderKind.amal,
      favoriteId: FavoriteService().amalId(amal.id),
      loadFontSize: FontSizeService.getAmalFontSize,
      saveFontSize: FontSizeService.setAmalFontSize,
      sections: [
        for (final s in amal.sections)
          ReaderSection(
            arabic: s.arabic,
            translation: s.translation,
            repeatLabel: s.repeatLabel,
          ),
      ],
    );
  }
}
