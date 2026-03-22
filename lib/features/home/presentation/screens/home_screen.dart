// lib/features/home/presentation/screens/home_screen.dart
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';
import '../../../../core/theme/app_theme.dart';
import '../providers/home_provider.dart';
import '../widgets/category_chip.dart';
import '../widgets/restaurant_card.dart';
import '../widgets/banner_carousel.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final homeState = ref.watch(homeProvider);

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: CustomScrollView(
        slivers: [
          // ── App bar ─────────────────────────────────────
          SliverAppBar(
            floating: true,
            snap: true,
            backgroundColor: AppColors.surface,
            expandedHeight: 110,
            flexibleSpace: FlexibleSpaceBar(
              background: Padding(
                padding: const EdgeInsets.fromLTRB(16, 48, 16, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      const Icon(Icons.location_on,
                          color: AppColors.primary, size: 18),
                      const SizedBox(width: 4),
                      const Text('Phnom Penh, KH',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textPrimary,
                          )),
                      const Icon(Icons.keyboard_arrow_down,
                          color: AppColors.textSecondary, size: 18),
                      const Spacer(),
                      Stack(children: [
                        IconButton(
                          icon: const Icon(Icons.notifications_outlined),
                          onPressed: () {},
                        ),
                        Positioned(
                          right: 8, top: 8,
                          child: Container(
                            width: 8, height: 8,
                            decoration: const BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ]),
                    ]),
                    const SizedBox(height: 6),
                    GestureDetector(
                      onTap: () => context.push('/search'),
                      child: Container(
                        height: 42,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: AppColors.bg,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.divider),
                        ),
                        child: const Row(children: [
                          Icon(Icons.search, color: AppColors.textHint, size: 20),
                          SizedBox(width: 8),
                          Text('Search restaurants or dishes',
                              style: TextStyle(
                                color: AppColors.textHint,
                                fontSize: 14,
                              )),
                        ]),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Column(children: [
              // ── Banners ──────────────────────────────────
              const BannerCarousel(),
              const SizedBox(height: AppSpacing.lg),

              // ── Categories ───────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Categories',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        )),
                    TextButton(
                      onPressed: () {},
                      child: const Text('See all',
                          style: TextStyle(color: AppColors.primary)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              homeState.categories.when(
                data: (cats) => SizedBox(
                  height: 92,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                    itemCount: cats.length,
                    itemBuilder: (_, i) => CategoryChip(category: cats[i]),
                  ),
                ),
                loading: () => _shimmerRow(height: 92),
                error: (_, __) => const SizedBox(),
              ),

              const SizedBox(height: AppSpacing.lg),

              // ── Featured ─────────────────────────────────
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text('🔥 Popular Near You',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      )),
                ),
              ),
              const SizedBox(height: 12),
            ]),
          ),

          // ── Restaurant list ──────────────────────────────
          homeState.restaurants.when(
            data: (restaurants) => SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (_, i) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: RestaurantCard(restaurant: restaurants[i]),
                  ),
                  childCount: restaurants.length,
                ),
              ),
            ),
            loading: () => SliverToBoxAdapter(
              child: Column(
                children: List.generate(4, (_) => Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: _shimmerCard(),
                )),
              ),
            ),
            error: (e, _) => SliverToBoxAdapter(
              child: Center(child: Text('Error: $e')),
            ),
          ),

          const SliverToBoxAdapter(
            child: SizedBox(height: AppSpacing.xxl),
          ),
        ],
      ),
    );
  }

  Widget _shimmerRow({required double height}) => Shimmer.fromColors(
        baseColor: AppColors.shimmer,
        highlightColor: Colors.white,
        child: SizedBox(
          height: height,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: 5,
            itemBuilder: (_, __) => Container(
              width: 70, height: height,
              margin: const EdgeInsets.only(right: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      );

  Widget _shimmerCard() => Shimmer.fromColors(
        baseColor: AppColors.shimmer,
        highlightColor: Colors.white,
        child: Container(
          height: 220,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      );
}
