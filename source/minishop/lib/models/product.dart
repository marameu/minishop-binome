class Product {
  final int id;
  final String title;
  final String category;
  final double price;
  final double? rating;
  final bool inStock;
  final String description;

  const Product({
    required this.id,
    required this.title,
    required this.category,
    required this.price,
    this.rating,
    required this.inStock,
    required this.description,
  });
}
