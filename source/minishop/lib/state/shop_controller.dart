import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/products_data.dart';
import '../models/product.dart';
import '../models/shop_order.dart';

abstract class ShopStorage {
  Future<String?> read();
  Future<void> write(String value);
}

class PreferencesShopStorage implements ShopStorage {
  final SharedPreferencesAsync _preferences = SharedPreferencesAsync();
  static const _key = 'minishop.state.v1';
  @override
  Future<String?> read() => _preferences.getString(_key);
  @override
  Future<void> write(String value) => _preferences.setString(_key, value);
}

/// État partagé par tous les écrans. Les sauvegardes conservent leur ordre.
class ShopController extends ChangeNotifier {
  ShopController({this.storage});
  final ShopStorage? storage;
  final Map<int, int> _cart = {};
  final Set<int> _favorites = {};
  final List<ShopOrder> _orders = [];
  Future<void> _pendingSave = Future.value();
  bool _darkMode = false;
  bool submitting = false;
  String? storageError;
  Map<int, int> get cart => Map.unmodifiable(_cart);
  Set<int> get favorites => Set.unmodifiable(_favorites);
  List<ShopOrder> get orders => List.unmodifiable(_orders);
  bool get darkMode => _darkMode;
  int get cartCount => _cart.values.fold(0, (sum, quantity) => sum + quantity);
  double get cartTotal => _cart.entries.fold(
    0,
    (sum, entry) => sum + productById(entry.key).price * entry.value,
  );
  Future<void> get saved => _pendingSave;
  Product productById(int id) =>
      products.firstWhere((product) => product.id == id);

  Future<void> load() async {
    try {
      final raw = await storage?.read();
      if (raw == null) return;
      final data = jsonDecode(raw) as Map<String, dynamic>;
      final knownIds = products.map((product) => product.id).toSet();
      final favorites = (data['favorites'] as List)
          .cast<int>()
          .where(knownIds.contains)
          .toSet();
      final cart = <int, int>{};
      for (final entry in (data['cart'] as Map<String, dynamic>).entries) {
        final id = int.tryParse(entry.key);
        final quantity = entry.value;
        if (id != null &&
            knownIds.contains(id) &&
            productById(id).inStock &&
            quantity is int &&
            quantity > 0) {
          cart[id] = quantity.clamp(1, 99);
        }
      }
      final orders = (data['orders'] as List)
          .map((order) => ShopOrder.fromJson(order as Map<String, dynamic>))
          .toList();
      _favorites.addAll(favorites);
      _cart.addAll(cart);
      _orders.addAll(orders);
      _darkMode = data['darkMode'] == true;
    } catch (_) {
      storageError = 'Impossible de restaurer les données locales. Vos changements restent disponibles pendant cette session.';
    }
  }

  String _snapshot({Map<int, int>? cart, List<ShopOrder>? orders}) =>
      jsonEncode({
        'favorites': _favorites.toList(),
        'cart': (cart ?? _cart).map(
          (id, quantity) => MapEntry('$id', quantity),
        ),
        'orders': (orders ?? _orders).map((order) => order.toJson()).toList(),
        'darkMode': _darkMode,
      });
  void _changed() {
    final snapshot = _snapshot();
    _pendingSave = _pendingSave.then((_) async {
      try {
        await storage?.write(snapshot);
        if (storageError != null) {
          storageError = null;
          notifyListeners();
        }
      } catch (_) {
        storageError = 'Sauvegarde indisponible. Vos changements restent disponibles pendant cette session.';
        notifyListeners();
      }
    });
    notifyListeners();
  }

  void toggleFavorite(int id) {
    if (submitting) return;
    if (!_favorites.remove(id)) _favorites.add(id);
    _changed();
  }

  bool addToCart(Product product) {
    if (submitting || !product.inStock || (_cart[product.id] ?? 0) >= 99) {
      return false;
    }
    _cart.update(product.id, (quantity) => quantity + 1, ifAbsent: () => 1);
    _changed();
    return true;
  }

  void setQuantity(int id, int quantity) {
    if (submitting || !_cart.containsKey(id)) return;
    if (quantity <= 0) {
      _cart.remove(id);
    } else {
      _cart[id] = quantity.clamp(1, 99);
    }
    _changed();
  }

  void toggleDarkMode() {
    if (submitting) return;
    _darkMode = !_darkMode;
    _changed();
  }

  /// Commande et panier vidé sont enregistrés dans une seule écriture.
  /// En cas d'échec, le panier reste intact pour pouvoir réessayer.
  Future<ShopOrder> placeOrder({
    required String customer,
    required String phone,
    required String address,
  }) async {
    if (submitting || _cart.isEmpty) {
      throw StateError('Le panier est vide ou une commande est en cours.');
    }
    submitting = true;
    notifyListeners();
    try {
      await _pendingSave;
      final now = DateTime.now();
      final order = ShopOrder(
        id: 'MS-${now.microsecondsSinceEpoch}',
        date: now,
        customer: customer.trim(),
        phone: phone.trim(),
        address: address.trim(),
        lines: _cart.entries.map((entry) {
          final product = productById(entry.key);
          return OrderLine(
            title: product.title,
            price: product.price,
            quantity: entry.value,
          );
        }).toList(),
      );
      await storage?.write(_snapshot(cart: {}, orders: [order, ..._orders]));
      _orders.insert(0, order);
      _cart.clear();
      storageError = null;
      return order;
    } finally {
      submitting = false;
      notifyListeners();
    }
  }
}
