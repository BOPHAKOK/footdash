// lib/features/cart/presentation/screens/checkout_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../providers/cart_provider.dart';
import '../providers/checkout_provider.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  String _paymentMethod = 'COD';
  final _voucherCtrl = TextEditingController();
  bool _isPlacing = false;

  @override
  void dispose() {
    _voucherCtrl.dispose();
    super.dispose();
  }

  Future<void> _placeOrder() async {
    setState(() => _isPlacing = true);
    try {
      final orderId = await ref.read(checkoutProvider.notifier).placeOrder(
        paymentMethod: _paymentMethod,
        voucherCode: _voucherCtrl.text.trim(),
      );
      if (!mounted) return;
      context.go('/tracking/$orderId');
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to place order: $e'),
            backgroundColor: AppColors.error),
      );
    } finally {
      if (mounted) setState(() => _isPlacing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cartAsync = ref.watch(cartProvider);

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(title: const Text('Checkout')),
      body: cartAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (cart) {
          if (cart == null) {
            WidgetsBinding.instance.addPostFrameCallback(
                (_) => context.go('/cart'));
            return const SizedBox();
          }

          return ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              // ── Delivery address ──────────────────────
              _Section(
                title: 'Delivery Address',
                icon: Icons.location_on_outlined,
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.primary, width: 1.5),
                  ),
                  child: Row(children: [
                    const Icon(Icons.home_outlined,
                        color: AppColors.primary, size: 20),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Home',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                )),
                            Text('123 Norodom Blvd, Phnom Penh',
                                style: TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 13,
                                )),
                          ]),
                    ),
                    TextButton(
                      onPressed: () => context.push('/addresses'),
                      child: const Text('Change'),
                    ),
                  ]),
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // ── Payment method ────────────────────────
              _Section(
                title: 'Payment Method',
                icon: Icons.payment_outlined,
                child: Column(
                  children: [
                    _PaymentOption(
                      label: 'Cash on Delivery',
                      icon: Icons.money_outlined,
                      value: 'COD',
                      groupValue: _paymentMethod,
                      onChanged: (v) => setState(() => _paymentMethod = v!),
                    ),
                    _PaymentOption(
                      label: 'Credit / Debit Card',
                      icon: Icons.credit_card_outlined,
                      value: 'CARD',
                      groupValue: _paymentMethod,
                      onChanged: (v) => setState(() => _paymentMethod = v!),
                    ),
                    _PaymentOption(
                      label: 'E-Wallet',
                      icon: Icons.account_balance_wallet_outlined,
                      value: 'E_WALLET',
                      groupValue: _paymentMethod,
                      onChanged: (v) => setState(() => _paymentMethod = v!),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // ── Promo code ────────────────────────────
              _Section(
                title: 'Promo Code',
                icon: Icons.local_offer_outlined,
                child: Row(children: [
                  Expanded(
                    child: TextFormField(
                      controller: _voucherCtrl,
                      decoration: const InputDecoration(
                        hintText: 'Enter voucher code',
                        prefixIcon: Icon(Icons.confirmation_number_outlined),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(80, 52),
                    ),
                    child: const Text('Apply'),
                  ),
                ]),
              ),
              const SizedBox(height: AppSpacing.md),

              // ── Order summary ─────────────────────────
              _Section(
                title: 'Order Summary',
                icon: Icons.receipt_outlined,
                child: Column(children: [
                  _SummaryRow('Subtotal', '\$${cart.subtotal.toStringAsFixed(2)}'),
                  const SizedBox(height: 6),
                  _SummaryRow('Delivery Fee', '\$${cart.deliveryFee.toStringAsFixed(2)}'),
                  const SizedBox(height: 6),
                  _SummaryRow('Discount', '-\$0.00'),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 10),
                    child: Divider(color: AppColors.divider),
                  ),
                  _SummaryRow(
                    'Total',
                    '\$${cart.total.toStringAsFixed(2)}',
                    bold: true,
                  ),
                ]),
              ),
              const SizedBox(height: AppSpacing.xl),

              ElevatedButton(
                onPressed: _isPlacing ? null : _placeOrder,
                child: _isPlacing
                    ? const SizedBox(width: 22, height: 22,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2))
                    : Text(
                        'Place Order • \$${cart.total.toStringAsFixed(2)}'),
              ),
              const SizedBox(height: AppSpacing.md),
            ],
          );
        },
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;
  const _Section({required this.title, required this.icon, required this.child});

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(icon, color: AppColors.primary, size: 18),
            const SizedBox(width: 6),
            Text(title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                )),
          ]),
          const SizedBox(height: 10),
          child,
        ],
      );
}

class _PaymentOption extends StatelessWidget {
  final String label, value, groupValue;
  final IconData icon;
  final ValueChanged<String?> onChanged;
  const _PaymentOption({
    required this.label, required this.icon,
    required this.value, required this.groupValue,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: value == groupValue ? AppColors.primary : AppColors.divider,
            width: value == groupValue ? 1.5 : 0.5,
          ),
        ),
        child: RadioListTile<String>(
          value: value,
          groupValue: groupValue,
          onChanged: onChanged,
          activeColor: AppColors.primary,
          title: Row(children: [
            Icon(icon, size: 18, color: AppColors.textSecondary),
            const SizedBox(width: 8),
            Text(label, style: const TextStyle(fontSize: 14)),
          ]),
        ),
      );
}

class _SummaryRow extends StatelessWidget {
  final String label, value;
  final bool bold;
  const _SummaryRow(this.label, this.value, {this.bold = false});

  @override
  Widget build(BuildContext context) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(
            color: bold ? AppColors.textPrimary : AppColors.textSecondary,
            fontWeight: bold ? FontWeight.w600 : FontWeight.w400,
          )),
          Text(value, style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
          )),
        ],
      );
}
