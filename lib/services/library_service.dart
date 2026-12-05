import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/amal.dart';
import '../models/dua.dart';
import '../models/quran.dart';
import '../models/ziyarat.dart';
import '../screens/amal_screen.dart';
import '../screens/dua_screen.dart';
import '../screens/quran_reader_screen.dart';
import '../screens/ziyarat_screen.dart';
import '../utils/app_routes.dart';
import 'content_service.dart';

/// همه محتوای برنامه یک‌بار بارگذاری و برای همه صفحه‌ها نگه داشته می‌شود.
class LibraryData {
  final List<Dua> duas;
  final List<Amal> amals;
  final List<Ziyarat> ziyarat;
  final List<QuranSurah> quran;
  final Map<String, Object> _byKey = {};

  LibraryData({
    required this.duas,
    required this.amals,
    required this.ziyarat,
    required this.quran,
  }) {
    for (final d in duas) {
      _byKey.putIfAbsent('dua:${d.id}', () => d);
    }
    for (final a in amals) {
      _byKey.putIfAbsent('amal:${a.id}', () => a);
    }
    for (final z in ziyarat) {
      _byKey.putIfAbsent('ziyarat:${z.id}', () => z);
    }
    for (final s in quran) {
      _byKey.putIfAbsent(s.id, () => s);
    }
  }

  /// پیدا کردن محتوا با همان شناسه‌ای که در علاقه‌مندی‌ها ذخیره می‌شود
  Object? find(String key) => _byKey[key];

  Dua? dua(String id) => _byKey['dua:$id'] as Dua?;
  Amal? amal(String id) => _byKey['amal:$id'] as Amal?;
  Ziyarat? ziy(String id) => _byKey['ziyarat:$id'] as Ziyarat?;
  QuranSurah? surah(int number) => _byKey['quran_$number'] as QuranSurah?;
}

class Library {
  Library._();

  static Future<LibraryData>? _future;

  static Future<LibraryData> load() => _future ??= _load();

  static Future<LibraryData> _load() async {
    final s = ContentService();
    final r = await Future.wait([
      s.loadDuas(),
      s.loadAmals(),
      s.loadZiyarat(),
      s.loadQuran(),
    ]);
    return LibraryData(
      duas: r[0] as List<Dua>,
      amals: r[1] as List<Amal>,
      ziyarat: r[2] as List<Ziyarat>,
      quran: r[3] as List<QuranSurah>,
    );
  }
}

/// اطلاع‌رسانی ساده برای به‌روز شدن «ادامه مطالعه» و علاقه‌مندی‌ها
class AppEvents {
  AppEvents._();
  static final ValueNotifier<int> changes = ValueNotifier<int>(0);
  static void bump() => changes.value++;
}

/// اطلاعات نمایشی یک محتوا
class Item {
  Item._();

  static String key(Object item) {
    if (item is Dua) return 'dua:${item.id}';
    if (item is Amal) return 'amal:${item.id}';
    if (item is Ziyarat) return 'ziyarat:${item.id}';
    if (item is QuranSurah) return item.id;
    return '';
  }

  static String title(Object item) {
    if (item is Dua) return item.title;
    if (item is Amal) return item.title;
    if (item is Ziyarat) return item.title;
    if (item is QuranSurah) return 'سوره ${item.name}';
    return '';
  }

  static String kind(Object item) {
    if (item is Dua) return item.category == 'other' ? 'ملحقات' : 'دعا';
    if (item is Amal) {
      if (item.category == 'maaref') return 'حدیث و توصیه';
      return item.category == 'other' ? 'ملحقات' : 'اعمال';
    }
    if (item is Ziyarat) return 'زیارت';
    if (item is QuranSurah) return 'قرآن';
    return '';
  }

  static IconData icon(Object item) {
    if (item is Dua) return Icons.auto_stories_rounded;
    if (item is Amal) {
      return item.category == 'maaref'
          ? Icons.lightbulb_rounded
          : Icons.calendar_month_rounded;
    }
    if (item is Ziyarat) return Icons.mosque_rounded;
    if (item is QuranSurah) return Icons.menu_book_rounded;
    return Icons.star_rounded;
  }

  static Widget page(Object item) {
    if (item is Dua) return DuaScreen(dua: item);
    if (item is Amal) return AmalScreen(amal: item);
    if (item is Ziyarat) return ZiyaratScreen(ziyarat: item);
    return QuranReaderScreen(surah: item as QuranSurah);
  }

  /// باز کردن صفحه مطالعه + ثبت در «ادامه مطالعه»
  static Future<void> open(BuildContext context, Object item) async {
    RecentService.add(key(item));
    await Navigator.of(context).push(AppRoutes.slide(page(item)));
    AppEvents.bump();
  }
}

/// آخرین مطالب باز شده (فقط شناسه‌ها، حداکثر ۱۲ مورد)
class RecentService {
  RecentService._();
  static const String _key = 'recent_reads';
  static const int _max = 12;

  static Future<List<String>> get() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_key) ?? <String>[];
  }

  static Future<void> add(String id) async {
    if (id.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_key) ?? <String>[];
    list.remove(id);
    list.insert(0, id);
    if (list.length > _max) list.removeRange(_max, list.length);
    await prefs.setStringList(_key, list);
    AppEvents.bump();
  }
}

/// جستجوهای اخیر
class RecentSearches {
  RecentSearches._();
  static const String _key = 'recent_searches';

  static Future<List<String>> get() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_key) ?? <String>[];
  }

  static Future<void> add(String q) async {
    q = q.trim();
    if (q.length < 2) return;
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_key) ?? <String>[];
    list.remove(q);
    list.insert(0, q);
    if (list.length > 8) list.removeRange(8, list.length);
    await prefs.setStringList(_key, list);
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}

// =============================================================
// تقویم: هجری قمری (جدولی، تقریبی ±۱ روز) و پیشنهاد امروز
// =============================================================
class HijriDate {
  final int year, month, day;
  const HijriDate(this.year, this.month, this.day);

  static const months = [
    'محرم',
    'صفر',
    'ربیع‌الاول',
    'ربیع‌الثانی',
    'جمادی‌الاول',
    'جمادی‌الثانی',
    'رجب',
    'شعبان',
    'رمضان',
    'شوال',
    'ذی‌القعده',
    'ذی‌الحجه',
  ];

  String get monthName => months[month - 1];

  factory HijriDate.from(DateTime g) {
    final a = (14 - g.month) ~/ 12;
    final y = g.year + 4800 - a;
    final m = g.month + 12 * a - 3;
    // یک روز تأخیر نسبت به تقویم جدولی برای نزدیکی به رؤیت در ایران
    final jd = g.day +
        (153 * m + 2) ~/ 5 +
        365 * y +
        y ~/ 4 -
        y ~/ 100 +
        y ~/ 400 -
        32045 -
        1;
    var l = jd - 1948440 + 10632;
    final n = (l - 1) ~/ 10631;
    l = l - 10631 * n + 354;
    final j = ((10985 - l) ~/ 5316) * ((50 * l) ~/ 17719) +
        (l ~/ 5670) * ((43 * l) ~/ 15238);
    l = l -
        ((30 - j) ~/ 15) * ((17719 * j) ~/ 50) -
        (j ~/ 16) * ((15238 * j) ~/ 43) +
        29;
    final hm = (24 * l) ~/ 709;
    final hd = l - (709 * hm) ~/ 24;
    final hy = 30 * n + j - 30;
    return HijriDate(hy, hm, hd);
  }
}

class TodayPick {
  final String key;
  final String eyebrow;
  const TodayPick(this.key, this.eyebrow);

  /// دعای ویژه امروز یا امشب بر اساس روز هفته
  static TodayPick dua(DateTime now) {
    final evening = now.hour >= 17;
    final w = now.weekday; // ۱ = دوشنبه ... ۷ = یکشنبه
    if (evening && w == DateTime.thursday) {
      return const TodayPick('dua:dua_kumayl', 'ویژه شب جمعه');
    }
    if (evening && w == DateTime.tuesday) {
      return const TodayPick('dua:dua_tawassul', 'ویژه شب چهارشنبه');
    }
    switch (w) {
      case DateTime.friday:
        return const TodayPick('dua:dua_nudba', 'ویژه روز جمعه');
      case DateTime.saturday:
        return const TodayPick('dua:dua_shanbe', 'دعای امروز');
      case DateTime.sunday:
        return const TodayPick('dua:dua_yekshanbe', 'دعای امروز');
      case DateTime.monday:
        return const TodayPick('dua:dua_doshanbe', 'دعای امروز');
      case DateTime.tuesday:
        return const TodayPick('dua:dua_seshanbe', 'دعای امروز');
      case DateTime.wednesday:
        return const TodayPick('dua:dua_chaharshanbe', 'دعای امروز');
      default:
        return const TodayPick('dua:dua_panjshanbe', 'دعای امروز');
    }
  }

  /// زیارت مخصوص روز هفته
  static String ziyarat(DateTime now) {
    switch (now.weekday) {
      case DateTime.saturday:
        return 'ziyarat:ziyarat_rasul_shanbe';
      case DateTime.sunday:
        return 'ziyarat:ziyarat_amir_yekshanbe';
      case DateTime.monday:
        return 'ziyarat:ziyarat_hasan_hussein_doshanbe';
      case DateTime.tuesday:
        return 'ziyarat:ziyarat_sajjad_baqir_sadiq_seshanbe';
      case DateTime.wednesday:
        return 'ziyarat:ziyarat_kazem_reza_jawad_hadi';
      case DateTime.thursday:
        return 'ziyarat:ziyarat_askari_panjshanbe';
      default:
        return 'ziyarat:ziyarat_mahdi_jome';
    }
  }

  /// اعمال ماه قمری جاری
  static String monthAmal(HijriDate h) {
    const ids = [
      'amal_187', // Muharram card -> Mafatih ERF 898 (amal_muharram deleted in s14: AI-made, no source)
      'amal_safar',
      'amal_rabi1',
      'amal_215',
      'amal_jamadi1',
      'amal_jamadi2',
      'amal_002', // Rajab card -> full ERF 83 item (amal_rajab_mushtarak deleted in s15: truncated duplicate)
      'amal_034', // Sha'ban card -> full ERF 99 item (amal_shaban_mushtarak deleted in s15: truncated duplicate)
      'amal_082', // Ramadan card -> ERF 120 item (amal_ramadan_mushtarak deleted in s16: identical duplicate)
      'amal_shawal',
      'amal_149', // Dhu'l-Qa'da card -> ERF 648 item (amal_dhu_qada deleted in s16b: identical cross-section duplicate)
      'amal_dhu_hijja_mushtarak',
    ];
    return 'amal:${ids[h.month - 1]}';
  }
}
