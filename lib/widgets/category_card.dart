import 'package:flutter/material.dart';

import '../models/category.dart';
import '../screens/category_screen.dart';
import '../screens/quran_screen.dart';
import '../theme/app_tokens.dart';
import 'islamic_pattern.dart';
import 'motion.dart';

class CategoryCard extends StatefulWidget {
  final Category category;

  const CategoryCard({super.key, required this.category});

  @override
  State<CategoryCard> createState() => _CategoryCardState();
}

class _CategoryCardState extends State<CategoryCard> {
  IconData _getIcon(String icon) {
    switch (icon) {
      case 'dua':
        return Icons.auto_stories_rounded;

      case 'calendar':
        return Icons.calendar_month_rounded;

      case 'mosque':
        return Icons.mosque_rounded;

      case 'quran':
        return Icons.menu_book_rounded;

      case 'maaref':
        return Icons.lightbulb_rounded;

      case 'favorite':
        return Icons.favorite_rounded;

      default:
        return Icons.auto_awesome_rounded;
    }
  }

  String _getSubtitle(String icon) {
    switch (icon) {
      case 'dua':
        return 'دعا و نیایش';

      case 'calendar':
        return 'اعمال و مناسبت‌ها';

      case 'mosque':
        return 'زیارات';

      case 'quran':
        return 'قرآن کریم';

      case 'maaref':
        return 'احادیث، سخنان و توصیه‌ها';

      case 'favorite':
        return 'ذخیره‌شده‌ها';

      default:
        return 'مطالعه و نیایش';
    }
  }

  void _openCategory() {
    if (widget.category.id == 'quran') {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const QuranScreen()),
      );

      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CategoryScreen(category: widget.category),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final isDark = theme.brightness == Brightness.dark;

    final primary = colorScheme.primary;

    return PressableScale(
      child: Container(
        decoration: softCardDecoration(context, radius: AppRadii.xl - 2),

        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadii.xl - 2),

          child: Material(
            color: Colors.transparent,

            child: InkWell(
              onTap: _openCategory,

              splashColor: primary.withValues(alpha: 0.10),
              highlightColor: primary.withValues(alpha: 0.04),

              child: Stack(
                children: [
                  // =================================================
                  // نقش هندسی ملایم در گوشه کارت
                  // =================================================
                  Positioned(
                    left: -34,
                    bottom: -34,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        OctagramMark(
                          size: 124,
                          color: primary.withValues(
                            alpha: isDark ? 0.05 : 0.035,
                          ),
                        ),
                        OctagramMark(
                          size: 124,
                          filled: false,
                          color: primary.withValues(
                            alpha: isDark ? 0.16 : 0.11,
                          ),
                        ),
                        OctagramMark(
                          size: 70,
                          filled: false,
                          color: AppColors.accent(context)
                              .withValues(alpha: isDark ? 0.16 : 0.14),
                        ),
                      ],
                    ),
                  ),

                  // =================================================
                  // محتوای کارت
                  // =================================================
                  Padding(
                    padding: const EdgeInsets.all(17),

                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,

                      children: [
                        // آیکون
                        Align(
                          alignment: Alignment.centerRight,

                          child: Container(
                            width: 58,
                            height: 58,

                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(19),

                              gradient: LinearGradient(
                                begin: Alignment.topRight,
                                end: Alignment.bottomLeft,
                                colors: AppColors.heroGradient(primary, isDark),
                              ),

                              boxShadow: AppShadows.glow(
                                primary,
                                alpha: isDark ? 0.18 : 0.22,
                              ),
                            ),

                            child: Icon(
                              _getIcon(widget.category.icon),
                              size: 29,
                              color: Colors.white,
                            ),
                          ),
                        ),

                        const Spacer(),

                        // عنوان
                        Text(
                          widget.category.title,
                          textDirection: TextDirection.rtl,
                          textAlign: TextAlign.right,

                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,

                          style: TextStyle(
                            color: colorScheme.onSurface,
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            height: 1.5,
                          ),
                        ),

                        const SizedBox(height: 4),

                        // توضیح
                        Text(
                          _getSubtitle(widget.category.icon),
                          textDirection: TextDirection.rtl,
                          textAlign: TextAlign.right,

                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,

                          style: TextStyle(
                            color: colorScheme.onSurfaceVariant,
                            fontSize: 11.5,
                            height: 1.5,
                          ),
                        ),

                        const SizedBox(height: 10),

                        // خط و فلش
                        Row(
                          children: [
                            Container(
                              width: 26,
                              height: 26,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: primary.withValues(alpha: 0.10),
                              ),
                              child: Icon(
                                Icons.arrow_back_rounded,
                                size: 16,
                                color: primary,
                              ),
                            ),

                            const Spacer(),

                            Container(
                              width: 30,
                              height: 3,

                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    AppColors.accent(context)
                                        .withValues(alpha: 0.7),
                                    primary.withValues(alpha: 0.45),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
