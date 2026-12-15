import 'package:flutter/material.dart';

import '../state/shop_scope.dart';
import '../widgets/empty_state.dart';
import '../widgets/product_image.dart';
import 'checkout_screen.dart';
import 'orders_screen.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final shop = ShopScope.of(context);
    final entries = shop.cart.entries.toList();
    return Scaffold(
      appBar: AppBar(title: Text('Mon panier (${shop.cartCount})')),
      body: entries.isEmpty
          ? EmptyState(
              icon: Icons.shopping_bag_outlined,
              title: 'Votre panier est vide',
              message: 'Découvrez le catalogue et ajoutez vos coups de cœur.',
              action: FilledButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Voir le catalogue'),
              ),
            )
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 850),
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: entries.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final entry = entries[index];
                    final product = shop.productById(entry.key);
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                SizedBox(
                                  width: 64,
                                  height: 64,
                                  child: ProductImage(product: product),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        product.title,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        '${product.price.toStringAsFixed(2)} DT / unité',
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Supprimer ${product.title}',
                                  onPressed: shop.submitting
                                      ? null
                                      : () => shop.setQuantity(product.id, 0),
                                  icon: const Icon(Icons.delete_outline),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                IconButton(
                                  tooltip: 'Diminuer ${product.title}',
                                  onPressed: shop.submitting
                                      ? null
                                      : () => shop.setQuantity(
                                          product.id,
                                          entry.value - 1,
                                        ),
                                  icon: const Icon(Icons.remove_circle_outline),
                                ),
                                Text(
                                  '${entry.value}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Augmenter ${product.title}',
                                  onPressed:
                                      shop.submitting || entry.value >= 99
                                      ? null
                                      : () => shop.setQuantity(
                                          product.id,
                                          entry.value + 1,
                                        ),
                                  icon: const Icon(Icons.add_circle_outline),
                                ),
                                const Spacer(),
                                Flexible(
                                  child: Text(
                                    '${(product.price * entry.value).toStringAsFixed(2)} DT',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
      bottomNavigationBar: entries.isEmpty
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total', style: TextStyle(fontSize: 20)),
                        Text(
                          '${shop.cartTotal.toStringAsFixed(2)} DT',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: shop.submitting
                            ? null
                            : () async {
                                final ordered = await Navigator.push<bool>(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const CheckoutScreen(),
                                  ),
                                );
                                if (!context.mounted || ordered != true) return;
                                Navigator.pushReplacement(
                                  context,
                                  MaterialPageRoute<void>(
                                    builder: (_) => const OrdersScreen(),
                                  ),
                                );
                              },
                        icon: const Icon(Icons.arrow_forward),
                        label: const Text('Passer la commande'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
