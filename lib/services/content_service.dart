import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/amal.dart';
import '../models/category.dart';
import '../models/dua.dart';
import '../models/quran.dart';
import '../models/ziyarat.dart';
import '../utils/persian_sort.dart';

class ContentService {
  Future<List<Dua>> loadDuas() async {
    final String jsonString = await rootBundle.loadString('lib/data/duas.json');
    final List<dynamic> jsonList = json.decode(jsonString);

    final String correctionsString =
        await rootBundle.loadString('lib/data/dua_corrections.json');
    final Map<String, dynamic> corrections = json.decode(correctionsString);

    final correctedList = jsonList.map((item) {
      if (item is Map<String, dynamic>) {
        final correction = corrections[item['id']];
        if (correction is Map<String, dynamic>) {
          return <String, dynamic>{...item, ...correction};
        }
      }
      return item;
    }).toList();

    return sortByPersianTitle(
      correctedList.map((item) => Dua.fromJson(item)),
      (d) => d.title,
    );
  }

  Future<List<Amal>> loadAmals() async {
    final String jsonString = await rootBundle.loadString(
      'lib/data/amals.json',
    );

    final dynamic decoded = json.decode(jsonString);

    final List<dynamic> jsonList;

    if (decoded is List) {
      jsonList = decoded;
    } else if (decoded is Map<String, dynamic>) {
      jsonList = decoded['items'] as List<dynamic>? ?? [];
    } else {
      throw const FormatException('فرمت amals.json نامعتبر است.');
    }

    return sortByPersianTitle(
      jsonList.map((item) => Amal.fromJson(item)),
      (a) => a.title,
    );
  }

  Future<List<Category>> loadCategories() async {
    final String data = await rootBundle.loadString('lib/data/categories.json');

    final List<dynamic> jsonResult = json.decode(data);

    return jsonResult.map((item) => Category.fromJson(item)).toList();
  }

  Future<List<Ziyarat>> loadZiyarat() async {
    final String data = await rootBundle.loadString('lib/data/ziyarat.json');

    final List<dynamic> jsonResult = json.decode(data);

    return sortByPersianTitle(
      jsonResult.map((item) => Ziyarat.fromJson(item)),
      (z) => z.title,
    );
  }

  Future<List<QuranSurah>> loadQuran() async {
    final String data = await rootBundle.loadString('lib/data/quran.json');

    final List<dynamic> jsonResult = json.decode(data);

    return jsonResult.map((item) => QuranSurah.fromJson(item)).toList();
  }
}
