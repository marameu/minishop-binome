import '../models/product.dart';

// Sample TP 2 data: replace these with your own products if you have them.
const products = <Product>[
  Product(
    id: 1,
    title: 'Casque audio',
    category: 'Électronique',
    price: 129.9,
    rating: 3.9,
    inStock: true,
    description:
        'Un casque confortable pour écouter vos cours et votre musique.',
  ),
  Product(
    id: 2,
    title: 'Montre connectée',
    category: 'Électronique',
    price: 199,
    rating: 4.6,
    inStock: false,
    description:
        'Suivez votre activité et consultez vos notifications au poignet.',
  ),
  Product(
    id: 3,
    title: 'T-shirt coton',
    category: 'Vêtements',
    price: 35,
    rating: 4.2,
    inStock: true,
    description: 'Un t-shirt en coton, léger et agréable au quotidien.',
  ),
  Product(
    id: 4,
    title: 'Veste légère',
    category: 'Vêtements',
    price: 89,
    inStock: true,
    description: 'Une veste légère pour les journées fraîches.',
  ),
  Product(
    id: 5,
    title: 'Lampe de bureau',
    category: 'Maison',
    price: 59.9,
    rating: 4.8,
    inStock: true,
    description: 'Une lampe compacte pour éclairer votre espace de travail.',
  ),
  Product(
    id: 6,
    title: 'Mug en céramique',
    category: 'Maison',
    price: 18.5,
    rating: 3,
    inStock: false,
    description: 'Un mug en céramique pour vos boissons chaudes.',
  ),
];

List<String> categories(List<Product> source) =>
    source.map((product) => product.category).toSet().toList();

List<Product> byCategory(List<Product> source, String? category) =>
    category == null
    ? source
    : source.where((product) => product.category == category).toList();
