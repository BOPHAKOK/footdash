// lib/features/restaurant/presentation/screens/restaurant_detail_screen.dart
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../providers/restaurant_detail_provider.dart';
import '../widgets/menu_item_card.dart';
import '../../../cart/presentation/providers/cart_provider.dart';

class RestaurantDetailScreen extends ConsumerStatefulWidget {
  final String id;
  const RestaurantDetailScreen({super.key, required this.id});

  @override
  ConsumerState<RestaurantDetailScreen> createState() =>
      _RestaurantDetailScreenState();
}

class _RestaurantDetailScreenState
    extends ConsumerState<RestaurantDetailScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabCtrl;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final detailAsync = ref.watch(restaurantDetailProvider(widget.id));
    final cartCount   = ref.watch(cartItemCountProvider);

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: detailAsync.when(
        loading: () =>
            const Center(child: CircularProgressIndicator(color: AppColors.primary)),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (detail) => NestedScrollView(
          headerSliverBuilder: (_, innerBoxScrolled) => [
            // ── Hero app bar ────────────────────────────
            SliverAppBar(
              expandedHeight: 220,
              pinned: true,
              backgroundColor: AppColors.surface,
              leading: IconButton(
                icon: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.9),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.arrow_back, size: 20,
                      color: AppColors.textPrimary),
                ),
                onPressed: () => context.pop(),
              ),
              flexibleSpace: FlexibleSpaceBar(
                background: CachedNetworkImage(
                  imageUrl: detail.imageUrl ?? '',
                  fit: BoxFit.cover,
                  errorWidget: (_, __, ___) => Container(
                    color: AppColors.shimmer,
                    child: const Icon(Icons.restaurant, size: 60,
                        color: AppColors.textHint),
                  ),
                ),
              ),
            ),

            // ── Restaurant info ──────────────────────────
            SliverToBoxAdapter(
              child: Container(
                color: AppColors.surface,
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Expanded(
                        child: Text(detail.name,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            )),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: detail.open
                              ? AppColors.success.withOpacity(0.1)
                              : AppColors.error.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          detail.open ? 'Open' : 'Closed',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: detail.open ? AppColors.success : AppColors.error,
                          ),
                        ),
                      ),
                    ]),
                    const SizedBox(height: 8),
                    Row(children: [
                      const Icon(Icons.star_rounded,
                          color: AppColors.star, size: 18),
                      const SizedBox(width: 4),
                      Text(detail.rating.toStringAsFixed(1),
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          )),
                      Text(' (${detail.totalReviews} reviews)',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                          )),
                      const SizedBox(width: 16),
                      const Icon(Icons.access_time_rounded,
                          color: AppColors.textSecondary, size: 16),
                      const SizedBox(width: 4),
                      Text('${detail.deliveryTimeMin} min',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                          )),
                      const SizedBox(width: 16),
                      const Icon(Icons.delivery_dining_rounded,
                          color: AppColors.textSecondary, size: 16),
                      const SizedBox(width: 4),
                      Text('\$${detail.deliveryFee.toStringAsFixed(2)}',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                          )),
                    ]),
                  ],
                ),
              ),
            ),

            // ── Tab bar ──────────────────────────────────
            SliverPersistentHeader(
              pinned: true,
              delegate: _TabBarDelegate(
                TabBar(
                  controller: _tabCtrl,
                  labelColor: AppColors.primary,
                  unselectedLabelColor: AppColors.textSecondary,
                  indicatorColor: AppColors.primary,
                  indicatorWeight: 3,
                  tabs: const [
                    Tab(text: 'Menu'),
                    Tab(text: 'Info'),
                    Tab(text: 'Reviews'),
                  ],
                ),
              ),
            ),
          ],
          body: TabBarView(
            controller: _tabCtrl,
            children: [
              // Menu tab
              _MenuTab(restaurantId: widget.id),
              // Info tab
              _InfoTab(detail: detail),
              // Reviews tab
              _ReviewsTab(restaurantId: widget.id),
            ],
          ),
        ),
      ),

      // ── Sticky cart bar ────────────────────────────────
      bottomNavigationBar: cartCount > 0
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: ElevatedButton(
                  onPressed: () => context.push('/cart'),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text('$cartCount',
                            style: const TextStyle(fontWeight: FontWeight.w700)),
                      ),
                      const Text('View Cart'),
                      const Icon(Icons.arrow_forward_rounded, size: 18),
                    ],
                  ),
                ),
              ),
            )
          : null,
    );
  }
}

// ── Pinned tab bar helper ─────────────────────────────────────────────────────
class _TabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;
  const _TabBarDelegate(this.tabBar);

  @override
  double get minExtent => tabBar.preferredSize.height;
  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  Widget build(_, __, ___) => Container(
        color: AppColors.surface,
        child: tabBar,
      );

  @override
  bool shouldRebuild(_) => false;
}

// ── Menu tab ──────────────────────────────────────────────────────────────────
class _MenuTab extends ConsumerWidget {
  final String restaurantId;
  const _MenuTab({required this.restaurantId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final menuAsync = ref.watch(restaurantMenuProvider(restaurantId));
    return menuAsync.when(
      loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.primary)),
      error: (e, _) => Center(child: Text('$e')),
      data: (categories) => ListView.builder(
        padding: const EdgeInsets.all(AppSpacing.md),
        itemCount: categories.length,
        itemBuilder: (_, i) {
          final cat = categories[i];
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(cat.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  )),
              const SizedBox(height: 8),
              ...cat.items.map((item) => MenuItemCard(item: item)),
              const SizedBox(height: 12),
            ],
          );
        },
      ),
    );
  }
}

// ── Info tab (placeholder) ────────────────────────────────────────────────────
class _InfoTab extends StatelessWidget {
  final dynamic detail;
  const _InfoTab({required this.detail});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _InfoRow(Icons.location_on_outlined, detail.address ?? 'N/A'),
        const SizedBox(height: 12),
        _InfoRow(Icons.access_time_outlined,
            'Delivery: ${detail.deliveryTimeMin} min'),
        const SizedBox(height: 12),
        _InfoRow(Icons.delivery_dining_outlined,
            'Delivery fee: \$${detail.deliveryFee}'),
        const SizedBox(height: 12),
        _InfoRow(Icons.shopping_bag_outlined,
            'Min order: \$${detail.minOrder}'),
      ]),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;
  const _InfoRow(this.icon, this.text);

  @override
  Widget build(BuildContext context) => Row(children: [
        Icon(icon, color: AppColors.primary, size: 20),
        const SizedBox(width: 10),
        Text(text, style: const TextStyle(color: AppColors.textPrimary, fontSize: 14)),
      ]);
}

// ── Reviews tab (placeholder) ─────────────────────────────────────────────────
class _ReviewsTab extends ConsumerWidget {
  final String restaurantId;
  const _ReviewsTab({required this.restaurantId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const Center(child: Text('Reviews coming soon'));
  }
}
