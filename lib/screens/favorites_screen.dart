import 'package:flutter/material.dart';

import '../models/dua.dart';
import '../models/ziyarat.dart';
import '../services/content_service.dart';
import '../services/favorite_service.dart';
import '../widgets/empty_state.dart';
import '../widgets/ui_kit.dart';
import 'dua_screen.dart';
import 'ziyarat_screen.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  final FavoriteService _favoriteService = FavoriteService();
  final ContentService _contentService = ContentService();

  List<Dua> _favoriteDuas = [];
  List<Ziyarat> _favoriteZiyarats = [];

  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    if (mounted) {
      setState(() {
        _loading = true;
      });
    }

    try {
      final results = await Future.wait([
        _contentService.loadDuas(),
        _contentService.loadZiyarat(),
        _favoriteService.getFavorites(),
      ]);

      final duas = results[0] as List<Dua>;
      final ziyarats = results[1] as List<Ziyarat>;
      final favoriteIds = results[2] as Set<String>;

      final favoriteDuaIds = favoriteIds
          .where((id) => id.startsWith('dua:'))
          .map((id) => id.substring(4))
          .toSet();

      final favoriteZiyaratIds = favoriteIds
          .where((id) => id.startsWith('ziyarat:'))
          .map((id) => id.substring(8))
          .toSet();

      final favoriteDuas = duas
          .where((dua) => favoriteDuaIds.contains(dua.id))
          .toList();

      final favoriteZiyarats = ziyarats
          .where((ziyarat) => favoriteZiyaratIds.contains(ziyarat.id))
          .toList();

      if (!mounted) return;

      setState(() {
        _favoriteDuas = favoriteDuas;
        _favoriteZiyarats = favoriteZiyarats;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _favoriteDuas = [];
        _favoriteZiyarats = [];
        _loading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'خطا در بارگذاری علاقه‌مندی‌ها',
            textDirection: TextDirection.rtl,
          ),
        ),
      );
    }
  }

  Future<void> _removeDua(Dua dua) async {
    await _favoriteService.toggleDuaFavorite(dua.id);
    await _loadFavorites();
  }

  Future<void> _removeZiyarat(Ziyarat ziyarat) async {
    await _favoriteService.toggleZiyaratFavorite(ziyarat.id);
    await _loadFavorites();
  }

  Future<void> _openDua(Dua dua) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => DuaScreen(dua: dua)),
    );

    await _loadFavorites();
  }

  Future<void> _openZiyarat(Ziyarat ziyarat) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ZiyaratScreen(ziyarat: ziyarat)),
    );

    await _loadFavorites();
  }

  @override
  Widget build(BuildContext context) {
    final totalFavorites = _favoriteDuas.length + _favoriteZiyarats.length;

    return Scaffold(
      backgroundColor: Brand.background(context),
      appBar: PremiumAppBar(
        title: 'علاقه‌مندی‌ها',
        subtitle: totalFavorites == 0
            ? 'موارد مورد علاقه شما اینجا نمایش داده می‌شوند'
            : '${faDigits(totalFavorites)} مورد ذخیره شده',
        icon: Icons.favorite_rounded,
        actions: const [ThemeGlassButton()],
      ),
      body: RefreshIndicator(
        onRefresh: _loadFavorites,
        color: Brand.accent(context),
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          slivers: [
            const SliverToBoxAdapter(child: SizedBox(height: 22)),
            if (_loading)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: SoftLoader(),
              )
            else if (totalFavorites == 0)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyState(
                  icon: Icons.favorite_border_rounded,
                  title: 'هنوز موردی ذخیره نکرده‌اید',
                  message:
                      'با لمس قلب کنار دعاها و زیارت‌ها،\nآن‌ها را به علاقه‌مندی‌های خود اضافه کنید.',
                ),
              )
            else ...[
              if (_favoriteDuas.isNotEmpty)
                SliverToBoxAdapter(
                  child: SectionLabel(
                    title: 'دعاها',
                    trailing: TagPill(
                      label: '${faDigits(_favoriteDuas.length)} مورد',
                    ),
                  ),
                ),
              if (_favoriteDuas.isNotEmpty)
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final dua = _favoriteDuas[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _buildFavoriteCard(
                          context,
                          title: dua.title,
                          subtitle: 'دعا',
                          icon: Icons.auto_stories_rounded,
                          onTap: () => _openDua(dua),
                          onRemove: () => _removeDua(dua),
                        ),
                      );
                    }, childCount: _favoriteDuas.length),
                  ),
                ),
              if (_favoriteZiyarats.isNotEmpty)
                SliverToBoxAdapter(
                  child: SectionLabel(
                    title: 'زیارت‌ها',
                    trailing: TagPill(
                      label: '${faDigits(_favoriteZiyarats.length)} مورد',
                    ),
                  ),
                ),
              if (_favoriteZiyarats.isNotEmpty)
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 35),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final ziyarat = _favoriteZiyarats[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _buildFavoriteCard(
                          context,
                          title: ziyarat.title,
                          subtitle: 'زیارت',
                          icon: Icons.mosque_rounded,
                          onTap: () => _openZiyarat(ziyarat),
                          onRemove: () => _removeZiyarat(ziyarat),
                        ),
                      );
                    }, childCount: _favoriteZiyarats.length),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildFavoriteCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
    required VoidCallback onRemove,
  }) {
    return SurfaceCard(
      radius: 20,
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(4, 12, 12, 12),
      child: Row(
        textDirection: TextDirection.rtl,
        children: [
          IconMedallion(icon: icon, size: 46, filled: false),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  title,
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.right,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Brand.text(context),
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                    height: 1.55,
                  ),
                ),
                const SizedBox(height: 3),
                TagPill(label: subtitle),
              ],
            ),
          ),
          const SizedBox(width: 4),
          IconButton(
            tooltip: 'حذف از علاقه‌مندی‌ها',
            onPressed: onRemove,
            icon: const Icon(
              Icons.favorite_rounded,
              color: Color(0xffe0565b),
              size: 23,
            ),
          ),
        ],
      ),
    );
  }
}
