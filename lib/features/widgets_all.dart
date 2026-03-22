// ─────────────────────────────────────────────────────────────────────────────
// lib/features/home/presentation/widgets/restaurant_card.dart
// ─────────────────────────────────────────────────────────────────────────────
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../providers/home_provider.dart';

class RestaurantCard extends StatelessWidget {
  final RestaurantSummaryModel restaurant;
  const RestaurantCard({super.key, required this.restaurant});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push('/restaurant/${restaurant.id}'),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: AppColors.divider, width: 0.5),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Hero image
          ClipRRect(
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
            child: CachedNetworkImage(
              imageUrl: restaurant.imageUrl,
              height: 140,
              width: double.infinity,
              fit: BoxFit.cover,
              placeholder: (_, __) => Container(
                height: 140,
                color: AppColors.shimmer,
              ),
              errorWidget: (_, __, ___) => Container(
                height: 140,
                color: AppColors.shimmer,
                child: const Icon(Icons.restaurant,
                    size: 48, color: AppColors.textHint),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
              Row(children: [
                Expanded(
                  child: Text(restaurant.name,
                      style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                ),
                if (!restaurant.open)
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.error.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text('Closed',
                        style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.error)),
                  ),
              ]),
              const SizedBox(height: 6),

              Row(children: [
                const Icon(Icons.star_rounded,
                    color: AppColors.star, size: 14),
                const SizedBox(width: 3),
                Text(restaurant.rating.toStringAsFixed(1),
                    style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary)),
                const SizedBox(width: 10),
                const Icon(Icons.access_time_rounded,
                    color: AppColors.textHint, size: 14),
                const SizedBox(width: 3),
                Text('${restaurant.deliveryTimeMin} min',
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.textSecondary)),
                const SizedBox(width: 10),
                const Icon(Icons.delivery_dining_rounded,
                    color: AppColors.textHint, size: 14),
                const SizedBox(width: 3),
                Text('\$${restaurant.deliveryFee.toStringAsFixed(2)}',
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.textSecondary)),
                const Spacer(),
                if (restaurant.distanceKm > 0)
                  Text('${restaurant.distanceKm.toStringAsFixed(1)} km',
                      style: const TextStyle(
                          fontSize: 11, color: AppColors.textHint)),
              ]),
            ]),
          ),
        ]),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// lib/features/restaurant/presentation/widgets/menu_item_card.dart
// ─────────────────────────────────────────────────────────────────────────────

class MenuItemCard extends ConsumerWidget {
  final MenuItemModel item;
  const MenuItemCard({super.key, required this.item});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider, width: 0.5),
      ),
      child: Row(children: [
        // Image
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: CachedNetworkImage(
            imageUrl: item.imageUrl ?? '',
            width: 80, height: 80,
            fit: BoxFit.cover,
            placeholder: (_, __) =>
                Container(width: 80, height: 80, color: AppColors.shimmer),
            errorWidget: (_, __, ___) => Container(
              width: 80, height: 80,
              color: AppColors.shimmer,
              child: const Icon(Icons.fastfood,
                  color: AppColors.textHint, size: 32),
            ),
          ),
        ),
        const SizedBox(width: 12),

        // Details
        Expanded(
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
            Text(item.name,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: item.available
                      ? AppColors.textPrimary
                      : AppColors.textHint,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis),
            if (item.description != null) ...[
              const SizedBox(height: 3),
              Text(item.description!,
                  style: const TextStyle(
                      color: AppColors.textSecondary, fontSize: 12),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis),
            ],
            const SizedBox(height: 8),
            Row(children: [
              Text('\$${item.price.toStringAsFixed(2)}',
                  style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary)),
              const Spacer(),
              if (!item.available)
                const Text('Unavailable',
                    style: TextStyle(
                        color: AppColors.textHint, fontSize: 12))
              else
                GestureDetector(
                  onTap: () {
                    ref.read(cartProvider.notifier).addItem(item.id, 1);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('${item.name} added to cart'),
                        duration: const Duration(seconds: 1),
                        backgroundColor: AppColors.primary,
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                    );
                  },
                  child: Container(
                    width: 32, height: 32,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.add,
                        color: Colors.white, size: 20),
                  ),
                ),
            ]),
          ]),
        ),
      ]),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// lib/features/cart/presentation/widgets/cart_item_tile.dart
// ─────────────────────────────────────────────────────────────────────────────

class CartItemTile extends ConsumerWidget {
  final CartItemModel item;
  const CartItemTile({super.key, required this.item});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider, width: 0.5),
      ),
      child: Row(children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: CachedNetworkImage(
            imageUrl: item.imageUrl,
            width: 60, height: 60,
            fit: BoxFit.cover,
            errorWidget: (_, __, ___) => Container(
              width: 60, height: 60,
              color: AppColors.shimmer,
              child: const Icon(Icons.fastfood, color: AppColors.textHint),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(item.name,
                style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary)),
            Text('\$${item.unitPrice.toStringAsFixed(2)}',
                style: const TextStyle(
                    color: AppColors.textSecondary, fontSize: 12)),
          ]),
        ),
        // Qty controls
        Row(children: [
          _QtyBtn(
            icon: Icons.remove,
            onTap: () => ref.read(cartProvider.notifier)
                .updateItem(item.id, item.quantity - 1),
          ),
          SizedBox(
            width: 32,
            child: Text('${item.quantity}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary)),
          ),
          _QtyBtn(
            icon: Icons.add,
            onTap: () => ref.read(cartProvider.notifier)
                .updateItem(item.id, item.quantity + 1),
          ),
        ]),
      ]),
    );
  }
}

class _QtyBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _QtyBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          width: 28, height: 28,
          decoration: BoxDecoration(
            color: AppColors.bg,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.divider),
          ),
          child: Icon(icon, size: 16, color: AppColors.primary),
        ),
      );
}

// ─────────────────────────────────────────────────────────────────────────────
// lib/features/home/presentation/widgets/category_chip.dart
// ─────────────────────────────────────────────────────────────────────────────

class CategoryChip extends StatelessWidget {
  final CategoryModel category;
  const CategoryChip({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push('/search?categoryId=${category.id}'),
      child: Container(
        width: 68,
        margin: const EdgeInsets.only(right: 12),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Container(
            width: 54, height: 54,
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.08),
              borderRadius: BorderRadius.circular(16),
            ),
            child: category.iconUrl.isNotEmpty
                ? CachedNetworkImage(
                    imageUrl: category.iconUrl,
                    width: 32, height: 32,
                    fit: BoxFit.contain,
                  )
                : const Icon(Icons.fastfood,
                    color: AppColors.primary, size: 28),
          ),
          const SizedBox(height: 5),
          Text(category.name,
              style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textSecondary),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis),
        ]),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// lib/features/home/presentation/widgets/banner_carousel.dart
// ─────────────────────────────────────────────────────────────────────────────

class BannerCarousel extends StatefulWidget {
  const BannerCarousel({super.key});

  @override
  State<BannerCarousel> createState() => _BannerCarouselState();
}

class _BannerCarouselState extends State<BannerCarousel> {
  final _ctrl = PageController();
  int _current = 0;

  final _banners = const [
    (title: 'Free Delivery', sub: 'Orders over \$15', color: Color(0xFFFF6B35)),
    (title: '50% Off Pizza', sub: 'Today only', color: Color(0xFF9C27B0)),
    (title: 'New Restaurants', sub: 'Discover local gems', color: Color(0xFF1976D2)),
  ];

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      SizedBox(
        height: 130,
        child: PageView.builder(
          controller: _ctrl,
          onPageChanged: (i) => setState(() => _current = i),
          itemCount: _banners.length,
          itemBuilder: (_, i) {
            final b = _banners[i];
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: b.color,
                borderRadius: BorderRadius.circular(16),
                gradient: LinearGradient(
                  colors: [b.color, b.color.withOpacity(0.7)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Row(children: [
                Expanded(child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                  Text(b.title, style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text(b.sub, style: const TextStyle(
                      color: Colors.white70, fontSize: 13)),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text('Order Now',
                        style: TextStyle(
                            color: b.color,
                            fontWeight: FontWeight.w700,
                            fontSize: 12)),
                  ),
                ])),
                const Icon(Icons.local_offer_rounded,
                    color: Colors.white24, size: 80),
              ]),
            );
          },
        ),
      ),
      const SizedBox(height: 8),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(
          _banners.length,
          (i) => AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: i == _current ? 18 : 6,
            height: 6,
            margin: const EdgeInsets.symmetric(horizontal: 3),
            decoration: BoxDecoration(
              color: i == _current ? AppColors.primary : AppColors.divider,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        ),
      ),
    ]);
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// lib/features/auth/presentation/widgets/auth_text_field.dart
// ─────────────────────────────────────────────────────────────────────────────

class AuthTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label, hint;
  final IconData prefixIcon;
  final Widget? suffixIcon;
  final TextInputType? keyboardType;
  final bool obscureText;
  final String? Function(String?)? validator;

  const AuthTextField({
    super.key,
    required this.controller,
    required this.label,
    required this.hint,
    required this.prefixIcon,
    this.suffixIcon,
    this.keyboardType,
    this.obscureText = false,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label,
          style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppColors.textPrimary)),
      const SizedBox(height: 6),
      TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        obscureText: obscureText,
        validator: validator,
        decoration: InputDecoration(
          hintText: hint,
          prefixIcon: Icon(prefixIcon, size: 20, color: AppColors.textHint),
          suffixIcon: suffixIcon,
        ),
      ),
    ]);
  }
}

// Required imports for widgets file
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/home_provider.dart';
import '../../cart/presentation/providers/cart_provider.dart';
import '../../restaurant/presentation/providers/restaurant_detail_provider.dart';
