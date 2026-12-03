/// Persian alphabetical ordering for content titles.
///
/// Titles are normalized (Arabic letter forms → Persian, diacritics, tatweel,
/// ZWNJ and punctuation removed) and then compared letter by letter using the
/// Persian alphabet order. Digits sort before letters.
library;

const String _persianAlphabet =
    'ابپتثجچحخدذرزژسشصضطظعغفقکگلمنوهی';

const Map<String, String> _charMap = {
  'ي': 'ی',
  'ى': 'ی',
  'ئ': 'ی',
  'ك': 'ک',
  'ة': 'ه',
  'ۀ': 'ه',
  'ؤ': 'و',
  'أ': 'ا',
  'إ': 'ا',
  'آ': 'ا',
  'ٱ': 'ا',
  'ء': '',
  // Persian and Arabic-Indic digits → ASCII
  '۰': '0', '۱': '1', '۲': '2', '۳': '3', '۴': '4',
  '۵': '5', '۶': '6', '۷': '7', '۸': '8', '۹': '9',
  '٠': '0', '١': '1', '٢': '2', '٣': '3', '٤': '4',
  '٥': '5', '٦': '6', '٧': '7', '٨': '8', '٩': '9',
};

final RegExp _diacritics = RegExp(r'[\u0610-\u061A\u064B-\u065F\u0670\u06D6-\u06ED\u0640]');
final RegExp _separators = RegExp(r'[\u200c\u200d\u200e\u200f\s]+');
final RegExp _punctuation = RegExp(r'[()\[\]{}«»"\u0027\-–—_.,،؛:;!?؟/\\*]');

final Map<String, String> _keyCache = {};

/// Normalized text used for comparison (exposed for tests/search).
String persianNormalize(String text) {
  var s = text.replaceAll(_diacritics, '');
  final buffer = StringBuffer();
  for (final rune in s.runes) {
    final ch = String.fromCharCode(rune);
    buffer.write(_charMap[ch] ?? ch);
  }
  s = buffer.toString().replaceAll(_punctuation, ' ');
  s = s.replaceAll(_separators, ' ').trim().toLowerCase();
  return s;
}

/// Sort key: every character becomes one code unit whose value encodes its
/// rank (space < digits < Persian letters < latin < anything else).
String persianSortKey(String text) {
  final cached = _keyCache[text];
  if (cached != null) return cached;
  final normalized = persianNormalize(text);
  final codes = <int>[];
  for (final rune in normalized.runes) {
    final ch = String.fromCharCode(rune);
    int code;
    if (ch == ' ') {
      code = 0x21;
    } else if (rune >= 0x30 && rune <= 0x39) {
      code = 0x30 + (rune - 0x30);
    } else {
      final idx = _persianAlphabet.indexOf(ch);
      if (idx >= 0) {
        code = 0x100 + idx;
      } else if (rune >= 0x61 && rune <= 0x7a) {
        code = 0x200 + (rune - 0x61);
      } else {
        code = 0x1000 + rune;
      }
    }
    codes.add(code);
  }
  final key = String.fromCharCodes(codes);
  _keyCache[text] = key;
  return key;
}

int comparePersian(String a, String b) {
  final c = persianSortKey(a).compareTo(persianSortKey(b));
  return c != 0 ? c : a.compareTo(b);
}

/// Returns a new list sorted by [title] in Persian alphabetical order.
/// The sort is stable for equal titles.
List<T> sortByPersianTitle<T>(Iterable<T> items, String Function(T) title) {
  final indexed = items.toList().asMap().entries.toList();
  indexed.sort((x, y) {
    final c = comparePersian(title(x.value), title(y.value));
    return c != 0 ? c : x.key.compareTo(y.key);
  });
  return indexed.map((e) => e.value).toList();
}
