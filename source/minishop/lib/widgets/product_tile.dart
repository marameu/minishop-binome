import 'package:flutter/material.dart';

import '../models/product.dart';
import 'favorite_button.dart';
import 'product_image.dart';
import 'rating_stars.dart';

class ProductTile extends StatelessWidget {
  final Product product;
  final VoidCallback onTap;
  const ProductTile({super.key, required this.product, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: ProductImage(product: product)),
              const SizedBox(height: 8),
              Text(
                product.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                '${product.price.toStringAsFixed(2)} DT',
                style: TextStyle(color: Theme.of(context).colorScheme.primary),
              ),
              Row(
                children: [
                  Expanded(child: RatingStars(rating: product.rating)),
                  FavoriteButton(productId: product.id),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
