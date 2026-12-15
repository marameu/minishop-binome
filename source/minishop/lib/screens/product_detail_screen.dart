import 'package:flutter/material.dart';

import '../models/product.dart';
import '../state/shop_scope.dart';
import '../widgets/favorite_button.dart';
import '../widgets/product_image.dart';
import '../widgets/rating_stars.dart';

class ProductDetailScreen extends StatelessWidget {
  final Product product;
  const ProductDetailScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Détail du produit'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        actions: [FavoriteButton(productId: product.id)],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SizedBox(height: 250, child: ProductImage(product: product)),
          const SizedBox(height: 16),
          Text(product.title, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(
                '${product.price.toStringAsFixed(2)} DT',
                style: TextStyle(
                  fontSize: 20,
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Flexible(child: RatingStars(rating: product.rating)),
            ],
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: Chip(
              label: Text(
                product.inStock ? 'En stock' : 'Rupture de stock',
                style: TextStyle(
                  color: product.inStock
                      ? Colors.green.shade900
                      : Colors.red.shade900,
                ),
              ),
              backgroundColor: product.inStock
                  ? Colors.green[100]
                  : Colors.red[100],
            ),
          ),
          const SizedBox(height: 12),
          Text(product.description, style: const TextStyle(fontSize: 16)),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton.icon(
            icon: const Icon(Icons.add_shopping_cart),
            label: const Text('Ajouter au panier'),
            onPressed: product.inStock && !ShopScope.of(context).submitting
                ? () {
                    final added = ShopScope.of(context).addToCart(product);
                    ScaffoldMessenger.of(context).hideCurrentSnackBar();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          added
                              ? '${product.title} ajouté au panier'
                              : 'Maximum : 99 exemplaires par produit.',
                        ),
                      ),
                    );
                  }
                : null,
          ),
        ),
      ),
    );
  }
}
