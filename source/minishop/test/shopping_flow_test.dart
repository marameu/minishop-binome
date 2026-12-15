import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minishop/main.dart';
import 'package:minishop/screens/home_screen.dart';
import 'package:minishop/state/shop_controller.dart';
import 'package:minishop/widgets/product_tile.dart';

void main() {
  testWidgets('search without accents, sorting, stock filter and empty state', (
    tester,
  ) async {
    await tester.pumpWidget(const MainApp());
    await tester.enterText(find.byType(TextField), 'electronique');
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<SliverGrid>(find.byType(SliverGrid))
          .delegate
          .estimatedChildCount,
      2,
    );
    await tapVisible(
      tester,
      find.widgetWithText(FilterChip, 'En stock uniquement'),
    );
    await tester.pumpAndSettle();
    expect(find.text('Montre connectée'), findsNothing);
    await tester.enterText(find.byType(TextField), 'introuvable');
    await tester.pumpAndSettle();
    expect(find.text('Aucun produit trouvé'), findsOneWidget);
    await tapVisible(tester, find.text('Réinitialiser les filtres'));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.byType(DropdownButtonFormField<CatalogSort>));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('Prix croissant').last);
    await tester.pumpAndSettle();
    expect(
      tester
          .widgetList<ProductTile>(find.byType(ProductTile))
          .first
          .product
          .title,
      'Mug en céramique',
    );
  });

  testWidgets('favorites stay synchronized between catalog and details', (
    tester,
  ) async {
    await tester.pumpWidget(const MainApp());
    await tapVisible(tester, find.byTooltip('Ajouter aux favoris').first);
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('Casque audio'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Retirer des favoris'), findsOneWidget);
    await tapVisible(tester, find.byTooltip('Retirer des favoris'));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.byTooltip('Retour'));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('Favoris'));
    await tester.pumpAndSettle();
    expect(find.text('Vos favoris vous attendent'), findsOneWidget);
  });

  testWidgets('cart quantities, form validation and successful order history', (
    tester,
  ) async {
    final shop = ShopController();
    await tester.pumpWidget(MainApp(controller: shop));
    await tapVisible(tester, find.text('Casque audio'));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('Ajouter au panier'));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.byTooltip('Retour'));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.byTooltip('Panier'));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.byTooltip('Augmenter Casque audio'));
    await tester.pumpAndSettle();
    expect(shop.cartCount, 2);
    expect(find.text('259.80 DT'), findsNWidgets(2));
    await tapVisible(tester, find.text('Passer la commande'));
    await tester.pumpAndSettle();
    final confirm = find.text('Confirmer la commande simulée');
    await tester.ensureVisible(confirm);
    await tapVisible(tester, confirm);
    await tester.pumpAndSettle();
    expect(shop.orders, isEmpty);
    expect(find.textContaining('Saisissez votre nom complet'), findsOneWidget);
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Test Étudiant');
    await tester.enterText(fields.at(1), '20123456');
    await tester.enterText(fields.at(2), '12 rue Exemple, Tunis');
    await tester.ensureVisible(confirm);
    await tapVisible(tester, confirm);
    await tester.pumpAndSettle();
    expect(find.text('Mes commandes'), findsOneWidget);
    expect(shop.cart, isEmpty);
    expect(shop.orders.single.total, closeTo(259.8, .001));
    await tapVisible(tester, find.byType(ExpansionTile));
    await tester.pumpAndSettle();
    expect(find.text('Test Étudiant'), findsOneWidget);
    expect(find.text('2 × Casque audio'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}
