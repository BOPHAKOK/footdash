// lib/features/profile/presentation/screens/addresses_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/network/api_client.dart';

class AddressModel {
  final String id, label, fullAddress;
  final bool isDefault;
  const AddressModel({
    required this.id, required this.label,
    required this.fullAddress, required this.isDefault,
  });
  factory AddressModel.fromJson(Map<String, dynamic> j) => AddressModel(
    id: j['id'], label: j['label'],
    fullAddress: j['fullAddress'], isDefault: j['defaultAddress'] ?? false,
  );
}

final addressesProvider = FutureProvider<List<AddressModel>>((ref) async {
  final res = await ref.read(dioProvider).get('/users/me/addresses');
  return (res.data as List).map((e) => AddressModel.fromJson(e)).toList();
});

class AddressesScreen extends ConsumerWidget {
  const AddressesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final addressesAsync = ref.watch(addressesProvider);

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(title: const Text('Saved Addresses')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddDialog(context, ref),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Add Address',
            style: TextStyle(color: Colors.white)),
      ),
      body: addressesAsync.when(
        loading: () =>
            const Center(child: CircularProgressIndicator(color: AppColors.primary)),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (addresses) => addresses.isEmpty
            ? Center(
                child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                  const Icon(Icons.location_off_outlined,
                      size: 64, color: AppColors.textHint),
                  const SizedBox(height: 12),
                  const Text('No saved addresses',
                      style: TextStyle(
                          color: AppColors.textSecondary, fontSize: 16)),
                ]))
            : ListView.separated(
                padding: const EdgeInsets.all(AppSpacing.md),
                itemCount: addresses.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (_, i) => _AddressCard(address: addresses[i]),
              ),
      ),
    );
  }

  void _showAddDialog(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => _AddAddressSheet(onSaved: () {
        ref.invalidate(addressesProvider);
        Navigator.pop(context);
      }),
    );
  }
}

class _AddressCard extends StatelessWidget {
  final AddressModel address;
  const _AddressCard({required this.address});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: address.isDefault ? AppColors.primary : AppColors.divider,
            width: address.isDefault ? 1.5 : 0.5,
          ),
        ),
        child: Row(children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              address.label == 'Home' ? Icons.home_outlined
                  : address.label == 'Work' ? Icons.work_outlined
                  : Icons.location_on_outlined,
              color: AppColors.primary,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Text(address.label,
                    style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary)),
                if (address.isDefault) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Text('Default',
                        style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary)),
                  ),
                ],
              ]),
              const SizedBox(height: 2),
              Text(address.fullAddress,
                  style: const TextStyle(
                      color: AppColors.textSecondary, fontSize: 13),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis),
            ]),
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert,
                color: AppColors.textHint),
            onSelected: (v) {},
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'edit',
                  child: Text('Edit')),
              PopupMenuItem(value: 'default',
                  child: Text('Set as default')),
              PopupMenuItem(value: 'delete',
                  child: Text('Delete',
                      style: TextStyle(color: AppColors.error))),
            ],
          ),
        ]),
      );
}

class _AddAddressSheet extends StatefulWidget {
  final VoidCallback onSaved;
  const _AddAddressSheet({required this.onSaved});

  @override
  State<_AddAddressSheet> createState() => _AddAddressSheetState();
}

class _AddAddressSheetState extends State<_AddAddressSheet> {
  final _labelCtrl   = TextEditingController();
  final _addressCtrl = TextEditingController();
  String _label = 'Home';

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20, right: 20, top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Column(mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
        const Text('Add Address',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
        const SizedBox(height: 16),
        const Text('Label', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
        const SizedBox(height: 8),
        Wrap(spacing: 8, children: ['Home', 'Work', 'Other'].map((l) =>
          ChoiceChip(
            label: Text(l),
            selected: _label == l,
            onSelected: (_) => setState(() => _label = l),
            selectedColor: AppColors.primary.withOpacity(0.15),
            labelStyle: TextStyle(
              color: _label == l ? AppColors.primary : AppColors.textSecondary,
              fontWeight: _label == l ? FontWeight.w600 : FontWeight.w400,
            ),
          )
        ).toList()),
        const SizedBox(height: 12),
        TextFormField(
          controller: _addressCtrl,
          maxLines: 2,
          decoration: const InputDecoration(
            labelText: 'Full Address',
            hintText: '123 Street, City',
            prefixIcon: Icon(Icons.location_on_outlined),
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: widget.onSaved,
            child: const Text('Save Address'),
          ),
        ),
      ]),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// lib/features/orders/presentation/screens/order_detail_screen.dart
// ─────────────────────────────────────────────────────────────────────────────

class OrderDetailScreen extends ConsumerWidget {
  final String id;
  const OrderDetailScreen({super.key, required this.id});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(title: const Text('Order Details')),
      body: const Center(
        child: Text('Order detail loading...'),
      ),
    );
  }
}
