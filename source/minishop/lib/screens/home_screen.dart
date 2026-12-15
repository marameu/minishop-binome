import 'package:flutter/material.dart';

import '../data/products_data.dart';
import '../models/product.dart';
import '../state/shop_scope.dart';
import '../widgets/empty_state.dart';
import '../widgets/product_tile.dart';
import 'cart_screen.dart';
import 'orders_screen.dart';
import 'product_detail_screen.dart';

enum CatalogSort { recommended, priceAscending, priceDescending, rating }

String normalized(String value) {
  var result = value.toLowerCase();
  const accents = {
    'à': 'a',
    'â': 'a',
    'ä': 'a',
    'é': 'e',
    'è': 'e',
    'ê': 'e',
    'ë': 'e',
    'î': 'i',
    'ï': 'i',
    'ô': 'o',
    'ö': 'o',
    'ù': 'u',
    'û': 'u',
    'ü': 'u',
    'ç': 'c',
    'œ': 'oe',
  };
  for (final entry in accents.entries) {
    result = result.replaceAll(entry.key, entry.value);
  }
  return result.trim();
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _search = TextEditingController();
  String? _category;
  CatalogSort _sort = CatalogSort.recommended;
  bool _inStockOnly = false;
  int _page = 0;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _resetFilters() => setState(() {
    _search.clear();
    _category = null;
    _inStockOnly = false;
    _sort = CatalogSort.recommended;
  });

  @override
  Widget build(BuildContext context) {
    final shop = ShopScope.of(context);
    final palette = Theme.of(context).colorScheme;
    final source = _page == 1
        ? products
              .where((product) => shop.favorites.contains(product.id))
              .toList()
        : products;
    final query = normalized(_search.text);
    final List<Product> visible = byCategory(source, _category)
        .where(
          (product) =>
              (!_inStockOnly || product.inStock) &&
              normalized('${product.title} ${product.category}')
                  .contains(query),
        )
        .toList();
    switch (_sort) {
      case CatalogSort.recommended:
        break;
      case CatalogSort.priceAscending:
        visible.sort((a, b) => a.price.compareTo(b.price));
      case CatalogSort.priceDescending:
        visible.sort((a, b) => b.price.compareTo(a.price));
      case CatalogSort.rating:
        visible.sort((a, b) => (b.rating ?? -1).compareTo(a.rating ?? -1));
    }

    Widget chip(String label, String? value) => Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: _category == value,
        onSelected: (_) => setState(() => _category = value),
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'MiniShop',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            tooltip: shop.darkMode ? 'Mode clair' : 'Mode sombre',
            onPressed: shop.submitting ? null : shop.toggleDarkMode,
            icon: Icon(
              shop.darkMode
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
            ),
          ),
          IconButton(
            tooltip: 'Mes commandes',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(builder: (_) => const OrdersScreen()),
            ),
            icon: const Icon(Icons.receipt_long_outlined),
          ),
          IconButton(
            tooltip: 'Panier',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(builder: (_) => const CartScreen()),
            ),
            icon: Badge(
              isLabelVisible: shop.cartCount > 0,
              label: Text('${shop.cartCount}'),
              child: const Icon(Icons.shopping_cart_outlined),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1150),
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Column(
                  children: [
                    if (shop.storageError != null)
                      MaterialBanner(
                        content: Text(shop.storageError!),
                        leading: const Icon(Icons.cloud_off_outlined),
                        actions: [
                          TextButton(
                            onPressed: () {
                              shop.storageError = null;
                              setState(() {});
                            },
                            child: const Text('Fermer'),
                          ),
                        ],
                      ),
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: palette.primaryContainer,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _page == 1
                                ? 'Vos coups de cœur'
                                : 'Les petits plaisirs du quotidien',
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(
                                  color: palette.onPrimaryContainer,
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _page == 1
                                ? '${shop.favorites.length} favori(s) à retrouver ici.'
                                : 'Explorez, choisissez et composez votre panier.',
                            style: TextStyle(color: palette.onPrimaryContainer),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: TextField(
                        controller: _search,
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          hintText: 'Rechercher un produit…',
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: _search.text.isEmpty
                              ? null
                              : IconButton(
                                  tooltip: 'Effacer la recherche',
                                  onPressed: () => setState(_search.clear),
                                  icon: const Icon(Icons.close),
                                ),
                        ),
                      ),
                    ),
                    SizedBox(
                      height: 58,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        children: [
                          chip('Tous', null),
                          for (final category in categories(products))
                            chip(category, category),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Wrap(
                        spacing: 12,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          SizedBox(
                            width: 210,
                            child: DropdownButtonFormField<CatalogSort>(
                              initialValue: _sort,
                              key: ValueKey(_sort),
                              isExpanded: true,
                              decoration: const InputDecoration(
                                labelText: 'Trier par',
                                isDense: true,
                              ),
                              items: const [
                                DropdownMenuItem(
                                  value: CatalogSort.recommended,
                                  child: Text('Ordre initial'),
                                ),
                                DropdownMenuItem(
                                  value: CatalogSort.priceAscending,
                                  child: Text('Prix croissant'),
                                ),
                                DropdownMenuItem(
                                  value: CatalogSort.priceDescending,
                                  child: Text('Prix décroissant'),
                                ),
                                DropdownMenuItem(
                                  value: CatalogSort.rating,
                                  child: Text('Meilleures notes'),
                                ),
                              ],
                              onChanged: (value) =>
                                  setState(() => _sort = value!),
                            ),
                          ),
                          FilterChip(
                            label: const Text('En stock uniquement'),
                            selected: _inStockOnly,
                            onSelected: (value) =>
                                setState(() => _inStockOnly = value),
                          ),
                          Text('${visible.length} produit(s)'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
              if (visible.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: EmptyState(
                    icon: _page == 1 && source.isEmpty
                        ? Icons.favorite_border
                        : Icons.search_off,
                    title: _page == 1 && source.isEmpty
                        ? 'Vos favoris vous attendent'
                        : 'Aucun produit trouvé',
                    message: _page == 1 && source.isEmpty
                        ? 'Touchez le cœur d’un produit pour le retrouver ici.'
                        : 'Essayez un autre mot ou réinitialisez les filtres.',
                    action: TextButton(
                      onPressed: () {
                        _resetFilters();
                        if (source.isEmpty) setState(() => _page = 0);
                      },
                      child: Text(
                        source.isEmpty
                            ? 'Explorer le catalogue'
                            : 'Réinitialiser les filtres',
                      ),
                    ),
                  ),
                )
              else
                SliverLayoutBuilder(
                  builder: (context, constraints) {
                    final columns = (constraints.crossAxisExtent / 240)
                        .floor()
                        .clamp(2, 4);
                    return SliverPadding(
                      padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
                      sliver: SliverGrid(
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: columns,
                          mainAxisExtent: 280,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                        ),
                        delegate: SliverChildBuilderDelegate(
                          (context, index) => ProductTile(
                            key: ValueKey(visible[index].id),
                            product: visible[index],
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute<void>(
                                builder: (_) => ProductDetailScreen(
                                  product: visible[index],
                                ),
                              ),
                            ),
                          ),
                          childCount: visible.length,
                        ),
                      ),
                    );
                  },
                ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _page,
        onDestinationSelected: (index) => setState(() {
          _page = index;
          _search.clear();
          _category = null;
          _inStockOnly = false;
        }),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.storefront_outlined),
            selectedIcon: Icon(Icons.storefront),
            label: 'Catalogue',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border),
            selectedIcon: Icon(Icons.favorite),
            label: 'Favoris',
          ),
        ],
      ),
    );
  }
}
