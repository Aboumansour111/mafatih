import 'dart:convert';
import 'dart:isolate';

import 'package:flutter/services.dart';

import '../data/duplicate_aliases.dart';
import '../models/amal.dart';
import '../models/category.dart';
import '../models/dua.dart';
import '../models/quran.dart';
import '../models/ziyarat.dart';
import '../utils/persian_sort.dart';

class ContentService {
  // تجزیه JSON و مرتب‌سازی فارسی در یک Isolate جدا انجام می‌شود
  // تا رشته اصلی (UI) قفل نشود و برنامه روان بماند.
  Future<List<Dua>> loadDuas() async {
    // Cleaned data is split into parts (duas_1..3.json).
    final List<String> jsonParts = await Future.wait([
      rootBundle.loadString('lib/data/duas_1.json'),
      rootBundle.loadString('lib/data/duas_2.json'),
      rootBundle.loadString('lib/data/duas_3.json'),
    ]);
    final String correctionsString =
        await rootBundle.loadString('lib/data/dua_corrections.json');
    final String titleCorrectionsString =
        await rootBundle.loadString('lib/data/title_corrections.json');
    return Isolate.run(
      () => _parseDuas(jsonParts, correctionsString, titleCorrectionsString),
    );
  }

  Future<List<Amal>> loadAmals() async {
    // Cleaned data is split into parts (amals_1..3.json).
    final List<String> jsonParts = await Future.wait([
      rootBundle.loadString('lib/data/amals_1.json'),
      rootBundle.loadString('lib/data/amals_2.json'),
      rootBundle.loadString('lib/data/amals_3.json'),
    ]);
    final String titleCorrectionsString =
        await rootBundle.loadString('lib/data/title_corrections.json');
    return Isolate.run(() => _parseAmals(jsonParts, titleCorrectionsString));
  }

  Future<List<Category>> loadCategories() async {
    final String data = await rootBundle.loadString('lib/data/categories.json');

    final List<dynamic> jsonResult = json.decode(data);

    return jsonResult.map((item) => Category.fromJson(item)).toList();
  }

  Future<List<Ziyarat>> loadZiyarat() async {
    final String data = await rootBundle.loadString('lib/data/ziyarat.json');
    final String titleCorrectionsString =
        await rootBundle.loadString('lib/data/title_corrections.json');
    return Isolate.run(() => _parseZiyarat(data, titleCorrectionsString));
  }

  Future<List<QuranSurah>> loadQuran() async {
    final String data = await rootBundle.loadString('lib/data/quran.json');
    return Isolate.run(() => _parseQuran(data));
  }
}

/// Applies a corrected title for distinct content that shared a title with
/// another item (see docs/title_duplicate_decisions.csv).
dynamic _applyTitleCorrection(
  dynamic item,
  String prefix,
  Map<String, dynamic> titleCorrections,
) {
  if (item is Map<String, dynamic>) {
    final corrected = titleCorrections['$prefix:${item['id']}'];
    if (corrected is String) {
      return <String, dynamic>{...item, 'title': corrected};
    }
  }
  return item;
}

List<Dua> _parseDuas(
  List<String> jsonParts,
  String correctionsString,
  String titleCorrectionsString,
) {
  final Map<String, dynamic> titleCorrections =
      json.decode(titleCorrectionsString);
  final List<dynamic> jsonList = [
    for (final part in jsonParts) ...(json.decode(part) as List<dynamic>),
  ];
  final Map<String, dynamic> corrections = json.decode(correctionsString);

  final correctedList = jsonList
      .where(
        (item) =>
            item is! Map<String, dynamic> ||
            !removedDuplicateKeys.contains('dua:${item['id']}'),
      )
      .map((item) {
    if (item is Map<String, dynamic>) {
      final correction = corrections[item['id']];
      final base = correction is Map<String, dynamic>
          ? <String, dynamic>{...item, ...correction}
          : item;
      return _applyTitleCorrection(base, 'dua', titleCorrections);
    }
    return item;
  }).toList();

  return sortByPersianTitle(
    correctedList.map((item) => Dua.fromJson(item)),
    (d) => d.title,
  );
}

List<Amal> _parseAmals(List<String> jsonParts, String titleCorrectionsString) {
  final Map<String, dynamic> titleCorrections =
      json.decode(titleCorrectionsString);
  final List<dynamic> jsonList = [
    for (final part in jsonParts) ...(json.decode(part) as List<dynamic>),
  ];

  return sortByPersianTitle(
    jsonList
        .where(
          (item) =>
              item is! Map<String, dynamic> ||
              !removedDuplicateKeys.contains('amal:${item['id']}'),
        )
        .map((item) => Amal.fromJson(
              _applyTitleCorrection(item, 'amal', titleCorrections),
            )),
    (a) => a.title,
  );
}

List<Ziyarat> _parseZiyarat(String data, String titleCorrectionsString) {
  final Map<String, dynamic> titleCorrections =
      json.decode(titleCorrectionsString);
  final List<dynamic> jsonResult = json.decode(data);
  return sortByPersianTitle(
    jsonResult
        .where(
          (item) =>
              item is! Map<String, dynamic> ||
              !removedDuplicateKeys.contains('ziyarat:${item['id']}'),
        )
        .map((item) => Ziyarat.fromJson(
              _applyTitleCorrection(item, 'ziyarat', titleCorrections),
            )),
    (z) => z.title,
  );
}

List<QuranSurah> _parseQuran(String data) {
  final List<dynamic> jsonResult = json.decode(data);
  return jsonResult.map((item) => QuranSurah.fromJson(item)).toList();
}
