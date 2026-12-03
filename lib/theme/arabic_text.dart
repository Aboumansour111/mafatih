import 'package:flutter/widgets.dart';

import '../main.dart';

/// خانواده فونت انتخاب‌شده برای متن عربی (دعا، زیارت، اعمال، قرآن)
String arabicFontOf(BuildContext context) {
  return ThemeScope.of(context).arabicFontFamily;
}
