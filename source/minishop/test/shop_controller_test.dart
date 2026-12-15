import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:minishop/data/products_data.dart';
import 'package:minishop/state/shop_controller.dart';

class MemoryStorage implements ShopStorage {
  String? value;
  bool failWrites = false;
  Completer<void>? gate;
  @override
  Future<String?> read() async => value;
  @override
  Future<void> write(String snapshot) async {
    if (gate != null) await gate!.future;
    if (failWrites) throw StateError('Storage unavailable');
    value = snapshot;
  }
}

void main() {
  test('stock, quantity bounds and totals are enforced', () async {
    final shop = ShopController();
    expect(shop.addToCart(products[1]), isFalse);
    shop.addToCart(products[0]);
    shop.addToCart(products[0]);
    shop.addToCart(products[2]);
    expect(shop.cartCount, 3);
    expect(shop.cartTotal, closeTo(294.8, .001));
    shop.setQuantity(1, 500);
    expect(shop.cart[1], 99);
    expect(shop.addToCart(products[0]), isFalse);
    shop.setQuantity(1, 0);
    expect(shop.cartCount, 1);
    await shop.saved;
  });

  test(
    'rapid changes, favorites, theme and cart survive a new controller',
    () async {
      final storage = MemoryStorage();
      final shop = ShopController(storage: storage);
      shop.toggleFavorite(1);
      shop.toggleFavorite(3);
      shop.toggleFavorite(1);
      shop.toggleDarkMode();
      shop.addToCart(products.first);
      shop.setQuantity(1, 3);
      await shop.saved;
      final restored = ShopController(storage: storage);
      await restored.load();
      expect(restored.favorites, {3});
      expect(restored.darkMode, isTrue);
      expect(restored.cart, {1: 3});
    },
  );

  test('checkout snapshots lines and restores order with empty cart', () async {
    final storage = MemoryStorage();
    final shop = ShopController(storage: storage);
    shop.addToCart(products.first);
    shop.setQuantity(1, 2);
    final order = await shop.placeOrder(
      customer: 'Test Étudiant',
      phone: '20123456',
      address: '12 rue Exemple, Tunis',
    );
    expect(order.total, closeTo(259.8, .001));
    expect(shop.cart, isEmpty);
    final restored = ShopController(storage: storage);
    await restored.load();
    expect(restored.orders.single.id, order.id);
    expect(restored.orders.single.lines.single.quantity, 2);
    expect(restored.cart, isEmpty);
    // Later cart edits do not change an existing order.
    restored.addToCart(products[2]);
    expect(restored.orders.single.total, closeTo(259.8, .001));
    await restored.saved;
  });

  test(
    'failed checkout retains the cart and retry creates only one order',
    () async {
      final storage = MemoryStorage();
      final shop = ShopController(storage: storage);
      shop.addToCart(products.first);
      await shop.saved;
      storage.failWrites = true;
      await expectLater(
        shop.placeOrder(
          customer: 'Test',
          phone: '20123456',
          address: '12 rue Exemple',
        ),
        throwsStateError,
      );
      expect(shop.cartCount, 1);
      expect(shop.orders, isEmpty);
      expect(shop.submitting, isFalse);
      storage.failWrites = false;
      await shop.placeOrder(
        customer: 'Test',
        phone: '20123456',
        address: '12 rue Exemple',
      );
      expect(shop.orders, hasLength(1));
      expect(shop.cart, isEmpty);
    },
  );

  test('double submission is rejected while the first is saving', () async {
    final storage = MemoryStorage();
    final shop = ShopController(storage: storage);
    shop.addToCart(products.first);
    await shop.saved;
    storage.gate = Completer<void>();
    final first = shop.placeOrder(
      customer: 'Test',
      phone: '20123456',
      address: '12 rue Exemple',
    );
    await expectLater(
      shop.placeOrder(
        customer: 'Test',
        phone: '20123456',
        address: '12 rue Exemple',
      ),
      throwsStateError,
    );
    storage.gate!.complete();
    await first;
    expect(shop.orders, hasLength(1));
  });

  test('invalid saved data does not prevent opening the app', () async {
    final storage = MemoryStorage()..value = 'invalid JSON';
    final shop = ShopController(storage: storage);
    await shop.load();
    expect(shop.storageError, isNotNull);
    expect(shop.cart, isEmpty);
    shop.toggleFavorite(1);
    await shop.saved;
    expect(shop.storageError, isNull);
  });
}
