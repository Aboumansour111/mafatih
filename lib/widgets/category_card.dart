import 'package:flutter/material.dart';

import '../models/category.dart';
import '../screens/category_screen.dart';
import '../screens/quran_screen.dart';
import 'ui_kit.dart';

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
    final dark = Brand.isDark(context);

    return SurfaceCard(
      onTap: _openCategory,
      radius: 24,
      pressedScale: 0.965,
      padding: EdgeInsets.zero,
      child: Stack(
        children: [
          // ستاره هشت‌پر کم‌رنگ در گوشه کارت
          Positioned(
            left: -34,
            bottom: -34,
            width: 118,
            height: 118,
            child: IgnorePointer(
              child: CustomPaint(
                painter: RosettePainter(
                  color: Brand.goldOf(context)
                      .withValues(alpha: dark ? 0.11 : 0.13),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 16, 16, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  textDirection: TextDirection.rtl,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    IconMedallion(icon: _getIcon(widget.category.icon)),
                    const Spacer(),
                    const ChevronBubble(size: 28),
                  ],
                ),
                const Spacer(),
                Text(
                  widget.category.title,
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.right,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: Brand.text(context),
                    height: 1.5,
                  ),
                ),
                Text(
                  _getSubtitle(widget.category.icon),
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.right,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    color: Brand.textSoft(context),
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
