// lib/features/orders/presentation/screens/orders_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../providers/orders_provider.dart';

class OrdersScreen extends ConsumerWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersAsync = ref.watch(ordersProvider);

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(title: const Text('My Orders')),
      body: ordersAsync.when(
        loading: () =>
            const Center(child: CircularProgressIndicator(color: AppColors.primary)),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (orders) {
          if (orders.isEmpty) {
            return Center(
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                const Icon(Icons.receipt_long_outlined,
                    size: 80, color: AppColors.textHint),
                const SizedBox(height: 16),
                const Text('No orders yet',
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary)),
                const SizedBox(height: 8),
                const Text('Your order history will appear here',
                    style: TextStyle(color: AppColors.textHint)),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () => context.go('/home'),
                  style:
                      ElevatedButton.styleFrom(minimumSize: const Size(160, 48)),
                  child: const Text('Order Food'),
                ),
              ]),
            );
          }

          return RefreshIndicator(
            color: AppColors.primary,
            onRefresh: () => ref.refresh(ordersProvider.future),
            child: ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.md),
              itemCount: orders.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, i) => _OrderCard(order: orders[i]),
            ),
          );
        },
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final dynamic order;
  const _OrderCard({required this.order});

  Color _statusColor(String status) {
    switch (status) {
      case 'DELIVERED':   return AppColors.success;
      case 'CANCELLED':   return AppColors.error;
      case 'OUT_FOR_DELIVERY':
      case 'PICKED_UP':   return AppColors.info;
      default:            return AppColors.warning;
    }
  }

  String _statusLabel(String status) =>
      status.replaceAll('_', ' ');

  @override
  Widget build(BuildContext context) {
    final color = _statusColor(order.status as String);

    return GestureDetector(
      onTap: () => context.push('/order/${order.id}'),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: AppColors.divider, width: 0.5),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(
              child: Text(order.restaurantName as String,
                  style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary)),
            ),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(_statusLabel(order.status as String),
                  style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: color)),
            ),
          ]),
          const SizedBox(height: 6),
          Text('${order.itemCount} item${order.itemCount == 1 ? '' : 's'} • \$${order.total.toStringAsFixed(2)}',
              style: const TextStyle(
                  color: AppColors.textSecondary, fontSize: 13)),
          const SizedBox(height: 10),
          Row(children: [
            const Icon(Icons.access_time_outlined,
                size: 14, color: AppColors.textHint),
            const SizedBox(width: 4),
            Text(_formatDate(order.createdAt),
                style: const TextStyle(
                    color: AppColors.textHint, fontSize: 12)),
            const Spacer(),
            if (order.status == 'OUT_FOR_DELIVERY' ||
                order.status == 'PICKED_UP')
              TextButton.icon(
                onPressed: () => context.push('/tracking/${order.id}'),
                icon: const Icon(Icons.location_on, size: 14),
                label: const Text('Track'),
                style: TextButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(0, 0)),
              ),
            if (order.status == 'DELIVERED')
              TextButton(
                onPressed: () {},
                style: TextButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(0, 0)),
                child: const Text('Reorder', style: TextStyle(fontSize: 13)),
              ),
          ]),
        ]),
      ),
    );
  }

  String _formatDate(DateTime dt) {
    return '${dt.day}/${dt.month}/${dt.year}  ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }
}
