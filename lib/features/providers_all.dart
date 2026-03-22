// lib/features/home/presentation/providers/home_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api_client.dart';

// ── Models (inline lightweight) ────────────────────────────────────────────────

class CategoryModel {
  final String id, name, iconUrl;
  const CategoryModel({required this.id, required this.name, required this.iconUrl});
  factory CategoryModel.fromJson(Map<String, dynamic> j) =>
      CategoryModel(id: j['id'], name: j['name'], iconUrl: j['iconUrl'] ?? '');
}

class RestaurantSummaryModel {
  final String id, name, imageUrl, categoryName;
  final double rating, deliveryFee, distanceKm;
  final int deliveryTimeMin;
  final bool open;
  const RestaurantSummaryModel({
    required this.id, required this.name, required this.imageUrl,
    required this.categoryName, required this.rating, required this.deliveryFee,
    required this.distanceKm, required this.deliveryTimeMin, required this.open,
  });
  factory RestaurantSummaryModel.fromJson(Map<String, dynamic> j) =>
      RestaurantSummaryModel(
        id: j['id'], name: j['name'],
        imageUrl: j['imageUrl'] ?? '',
        categoryName: j['categoryName'] ?? '',
        rating: (j['rating'] as num).toDouble(),
        deliveryFee: (j['deliveryFee'] as num).toDouble(),
        distanceKm: (j['distanceKm'] as num? ?? 0).toDouble(),
        deliveryTimeMin: j['deliveryTimeMin'] ?? 30,
        open: j['open'] ?? true,
      );
}

// ── HomeState ─────────────────────────────────────────────────────────────────

class HomeState {
  final AsyncValue<List<CategoryModel>> categories;
  final AsyncValue<List<RestaurantSummaryModel>> restaurants;
  const HomeState({required this.categories, required this.restaurants});
}

class HomeNotifier extends StateNotifier<HomeState> {
  final Ref _ref;
  HomeNotifier(this._ref)
      : super(const HomeState(
          categories: AsyncLoading(),
          restaurants: AsyncLoading(),
        )) {
    load();
  }

  Future<void> load() async {
    final dio = _ref.read(dioProvider);
    try {
      final [catRes, restRes] = await Future.wait([
        dio.get('/categories'),
        dio.get('/restaurants'),
      ]);
      state = HomeState(
        categories: AsyncData((catRes.data as List)
            .map((e) => CategoryModel.fromJson(e)).toList()),
        restaurants: AsyncData(((restRes.data['content'] ?? restRes.data) as List)
            .map((e) => RestaurantSummaryModel.fromJson(e)).toList()),
      );
    } catch (e, st) {
      state = HomeState(
        categories: AsyncError(e, st),
        restaurants: AsyncError(e, st),
      );
    }
  }
}

final homeProvider = StateNotifierProvider<HomeNotifier, HomeState>((ref) {
  return HomeNotifier(ref);
});

// ═══════════════════════════════════════════════════════════════════════════════
// Cart provider
// lib/features/cart/presentation/providers/cart_provider.dart
// ═══════════════════════════════════════════════════════════════════════════════

import 'dart:convert';

class CartItemModel {
  final String id, menuItemId, name, imageUrl, notes;
  final double unitPrice, lineTotal;
  final int quantity;
  const CartItemModel({
    required this.id, required this.menuItemId, required this.name,
    required this.imageUrl, required this.notes, required this.unitPrice,
    required this.lineTotal, required this.quantity,
  });
  factory CartItemModel.fromJson(Map<String, dynamic> j) => CartItemModel(
    id: j['id'], menuItemId: j['menuItemId'], name: j['name'],
    imageUrl: j['imageUrl'] ?? '', notes: j['notes'] ?? '',
    unitPrice: (j['unitPrice'] as num).toDouble(),
    lineTotal: (j['lineTotal'] as num).toDouble(),
    quantity: j['quantity'],
  );
}

class CartModel {
  final String id, restaurantId, restaurantName;
  final List<CartItemModel> items;
  final double subtotal, deliveryFee, total;
  const CartModel({
    required this.id, required this.restaurantId, required this.restaurantName,
    required this.items, required this.subtotal, required this.deliveryFee,
    required this.total,
  });
  factory CartModel.fromJson(Map<String, dynamic> j) => CartModel(
    id: j['id'], restaurantId: j['restaurantId'],
    restaurantName: j['restaurantName'],
    items: (j['items'] as List).map((e) => CartItemModel.fromJson(e)).toList(),
    subtotal: (j['subtotal'] as num).toDouble(),
    deliveryFee: (j['deliveryFee'] as num).toDouble(),
    total: (j['total'] as num).toDouble(),
  );
}

class CartNotifier extends StateNotifier<AsyncValue<CartModel?>> {
  final Ref _ref;
  CartNotifier(this._ref) : super(const AsyncLoading()) {
    load();
  }

  Future<void> load() async {
    try {
      final res = await _ref.read(dioProvider).get('/cart');
      state = AsyncData(CartModel.fromJson(res.data));
    } catch (_) {
      state = const AsyncData(null);
    }
  }

  Future<void> addItem(String menuItemId, int qty, {String? notes}) async {
    await _ref.read(dioProvider).post('/cart/items', data: {
      'menuItemId': menuItemId,
      'quantity': qty,
      if (notes != null) 'notes': notes,
    });
    await load();
  }

  Future<void> updateItem(String itemId, int qty) async {
    if (qty == 0) {
      await _ref.read(dioProvider).delete('/cart/items/$itemId');
    } else {
      await _ref.read(dioProvider).patch('/cart/items/$itemId',
          data: {'quantity': qty});
    }
    await load();
  }

  Future<void> clearCart() async {
    await _ref.read(dioProvider).delete('/cart');
    state = const AsyncData(null);
  }
}

final cartProvider =
    StateNotifierProvider<CartNotifier, AsyncValue<CartModel?>>((ref) {
  return CartNotifier(ref);
});

final cartItemCountProvider = Provider<int>((ref) {
  return ref.watch(cartProvider).maybeWhen(
    data: (cart) => cart?.items.fold(0, (sum, i) => sum! + i.quantity) ?? 0,
    orElse: () => 0,
  );
});

// ═══════════════════════════════════════════════════════════════════════════════
// Restaurant detail & menu providers
// ═══════════════════════════════════════════════════════════════════════════════

class RestaurantDetailModel {
  final String id, name;
  final String? description, imageUrl, address;
  final double rating, deliveryFee, minOrder;
  final int deliveryTimeMin, totalReviews;
  final bool open;
  const RestaurantDetailModel({
    required this.id, required this.name, this.description, this.imageUrl,
    this.address, required this.rating, required this.deliveryFee,
    required this.minOrder, required this.deliveryTimeMin,
    required this.totalReviews, required this.open,
  });
  factory RestaurantDetailModel.fromJson(Map<String, dynamic> j) =>
      RestaurantDetailModel(
        id: j['id'], name: j['name'], description: j['description'],
        imageUrl: j['imageUrl'], address: j['address'],
        rating: (j['rating'] as num).toDouble(),
        deliveryFee: (j['deliveryFee'] as num? ?? 0).toDouble(),
        minOrder: (j['minOrder'] as num? ?? 0).toDouble(),
        deliveryTimeMin: j['deliveryTimeMin'] ?? 30,
        totalReviews: j['totalReviews'] ?? 0,
        open: j['open'] ?? true,
      );
}

class MenuItemModel {
  final String id, name;
  final String? description, imageUrl;
  final double price;
  final bool available;
  const MenuItemModel({
    required this.id, required this.name, this.description,
    this.imageUrl, required this.price, required this.available,
  });
  factory MenuItemModel.fromJson(Map<String, dynamic> j) => MenuItemModel(
    id: j['id'], name: j['name'], description: j['description'],
    imageUrl: j['imageUrl'],
    price: (j['price'] as num).toDouble(),
    available: j['available'] ?? true,
  );
}

class MenuCategoryModel {
  final String id, name;
  final List<MenuItemModel> items;
  const MenuCategoryModel({required this.id, required this.name, required this.items});
  factory MenuCategoryModel.fromJson(Map<String, dynamic> j) => MenuCategoryModel(
    id: j['id'], name: j['name'],
    items: (j['items'] as List).map((e) => MenuItemModel.fromJson(e)).toList(),
  );
}

final restaurantDetailProvider =
    FutureProvider.family<RestaurantDetailModel, String>((ref, id) async {
  final res = await ref.read(dioProvider).get('/restaurants/$id');
  return RestaurantDetailModel.fromJson(res.data);
});

final restaurantMenuProvider =
    FutureProvider.family<List<MenuCategoryModel>, String>((ref, id) async {
  final res = await ref.read(dioProvider).get('/restaurants/$id/menu');
  return (res.data as List).map((e) => MenuCategoryModel.fromJson(e)).toList();
});

// ═══════════════════════════════════════════════════════════════════════════════
// Orders provider
// ═══════════════════════════════════════════════════════════════════════════════

class OrderSummaryModel {
  final String id, restaurantName, status;
  final String? restaurantImage;
  final double total;
  final int itemCount;
  final DateTime createdAt;
  const OrderSummaryModel({
    required this.id, required this.restaurantName, required this.status,
    this.restaurantImage, required this.total, required this.itemCount,
    required this.createdAt,
  });
  factory OrderSummaryModel.fromJson(Map<String, dynamic> j) => OrderSummaryModel(
    id: j['id'], restaurantName: j['restaurantName'],
    status: j['status'], restaurantImage: j['restaurantImage'],
    total: (j['total'] as num).toDouble(),
    itemCount: j['itemCount'] ?? 0,
    createdAt: DateTime.parse(j['createdAt']),
  );
}

final ordersProvider = FutureProvider<List<OrderSummaryModel>>((ref) async {
  final res = await ref.read(dioProvider).get('/orders');
  final content = res.data['content'] ?? res.data;
  return (content as List).map((e) => OrderSummaryModel.fromJson(e)).toList();
});

// ═══════════════════════════════════════════════════════════════════════════════
// Profile provider
// ═══════════════════════════════════════════════════════════════════════════════

class UserProfileModel {
  final String id, name, email, phone, role;
  final String? avatarUrl;
  final bool verified;
  const UserProfileModel({
    required this.id, required this.name, required this.email,
    required this.phone, required this.role, this.avatarUrl,
    required this.verified,
  });
  factory UserProfileModel.fromJson(Map<String, dynamic> j) => UserProfileModel(
    id: j['id'], name: j['name'], email: j['email'], phone: j['phone'],
    role: j['role'], avatarUrl: j['avatarUrl'], verified: j['verified'] ?? false,
  );
}

final profileProvider = FutureProvider<UserProfileModel>((ref) async {
  final res = await ref.read(dioProvider).get('/users/me');
  return UserProfileModel.fromJson(res.data);
});

// ═══════════════════════════════════════════════════════════════════════════════
// Checkout provider
// ═══════════════════════════════════════════════════════════════════════════════

class CheckoutNotifier extends StateNotifier<AsyncValue<void>> {
  final Ref _ref;
  CheckoutNotifier(this._ref) : super(const AsyncData(null));

  Future<String> placeOrder({
    required String paymentMethod,
    String? voucherCode,
    String deliveryAddress = '123 Norodom Blvd, Phnom Penh',
  }) async {
    state = const AsyncLoading();
    try {
      final res = await _ref.read(dioProvider).post('/orders', data: {
        'paymentMethod': paymentMethod,
        'deliveryAddress': deliveryAddress,
        if (voucherCode != null && voucherCode.isNotEmpty)
          'voucherCode': voucherCode,
      });
      state = const AsyncData(null);
      return res.data['id'] as String;
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow;
    }
  }
}

final checkoutProvider =
    StateNotifierProvider<CheckoutNotifier, AsyncValue<void>>((ref) {
  return CheckoutNotifier(ref);
});
