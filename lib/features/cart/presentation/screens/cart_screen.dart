// lib/features/cart/presentation/screens/cart_screen.dart
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../providers/cart_provider.dart';
import '../widgets/cart_item_tile.dart';

class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartAsync = ref.watch(cartProvider);

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: const Text('My Cart'),
        actions: [
          cartAsync.maybeWhen(
            data: (cart) => cart != null && cart.items.isNotEmpty
                ? TextButton(
                    onPressed: () => ref.read(cartProvider.notifier).clearCart(),
                    child: const Text('Clear',
                        style: TextStyle(color: AppColors.error)),
                  )
                : const SizedBox(),
            orElse: () => const SizedBox(),
          ),
        ],
      ),
      body: cartAsync.when(
        loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.primary)),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (cart) {
          if (cart == null || cart.items.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.shopping_bag_outlined,
                      size: 80, color: AppColors.textHint),
                  const SizedBox(height: 16),
                  const Text('Your cart is empty',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      )),
                  const SizedBox(height: 8),
                  const Text('Add items from a restaurant to get started',
                      style: TextStyle(color: AppColors.textHint)),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () => context.go('/home'),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(160, 48),
                    ),
                    child: const Text('Browse Restaurants'),
                  ),
                ],
              ),
            );
          }

          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  children: [
                    // Restaurant info header
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.divider),
                      ),
                      child: Row(children: [
                        const Icon(Icons.store_outlined,
                            color: AppColors.primary, size: 20),
                        const SizedBox(width: 8),
                        Text(cart.restaurantName,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            )),
                      ]),
                    ),
                    const SizedBox(height: 12),

                    // Cart items
                    ...cart.items.map((item) => CartItemTile(item: item)),
                    const SizedBox(height: 16),

                    // Price breakdown
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.divider),
                      ),
                      child: Column(children: [
                        _PriceRow('Subtotal',
                            '\$${cart.subtotal.toStringAsFixed(2)}'),
                        const SizedBox(height: 8),
                        _PriceRow('Delivery fee',
                            '\$${cart.deliveryFee.toStringAsFixed(2)}'),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 10),
                          child: Divider(color: AppColors.divider),
                        ),
                        _PriceRow(
                          'Total',
                          '\$${cart.total.toStringAsFixed(2)}',
                          isBold: true,
                        ),
                      ]),
                    ),
                  ],
                ),
              ),

              // Checkout button
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: ElevatedButton(
                    onPressed: () => context.push('/checkout'),
                    child: Text(
                        'Proceed to Checkout • \$${cart.total.toStringAsFixed(2)}'),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _PriceRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isBold;
  const _PriceRow(this.label, this.value, {this.isBold = false});

  @override
  Widget build(BuildContext context) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: TextStyle(
                color: isBold ? AppColors.textPrimary : AppColors.textSecondary,
                fontWeight: isBold ? FontWeight.w600 : FontWeight.w400,
                fontSize: isBold ? 16 : 14,
              )),
          Text(value,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
                fontSize: isBold ? 16 : 14,
              )),
        ],
      );
}
