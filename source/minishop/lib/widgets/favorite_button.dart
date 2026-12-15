import 'package:flutter/material.dart';

import '../state/shop_scope.dart';

class FavoriteButton extends StatelessWidget {
  const FavoriteButton({super.key, required this.productId});
  final int productId;

  @override
  Widget build(BuildContext context) {
    final shop = ShopScope.of(context);
    final isFavorite = shop.favorites.contains(productId);
    return IconButton(
      tooltip: isFavorite ? 'Retirer des favoris' : 'Ajouter aux favoris',
      onPressed: shop.submitting ? null : () => shop.toggleFavorite(productId),
      icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border),
      color: isFavorite ? Colors.red : null,
    );
  }
}
