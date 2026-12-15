import 'package:flutter/material.dart';

import '../models/product.dart';

IconData iconForCategory(String category) {
  switch (category) {
    case 'Électronique':
      return Icons.devices;
    case 'Vêtements':
      return Icons.checkroom;
    case 'Maison':
      return Icons.home;
    default:
      return Icons.shopping_bag;
  }
}

class ProductImage extends StatelessWidget {
  final Product product;
  const ProductImage({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(
        iconForCategory(product.category),
        size: 48,
        color: Theme.of(context).colorScheme.onPrimaryContainer,
      ),
    );
  }
}
