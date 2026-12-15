import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minishop/main.dart';
import 'package:minishop/widgets/product_tile.dart';
import 'package:minishop/widgets/rating_stars.dart';

void main() {
  testWidgets('filters products and restores all categories', (tester) async {
    await tester.pumpWidget(const MainApp());
    expect(
      tester
          .widget<SliverGrid>(find.byType(SliverGrid))
          .delegate
          .estimatedChildCount,
      6,
    );
    await tapVisible(tester, find.widgetWithText(ChoiceChip, 'Vêtements'));
    await tester.pumpAndSettle();
    expect(find.byType(ProductTile), findsNWidgets(2));
    expect(find.text('T-shirt coton'), findsOneWidget);
    expect(find.text('Casque audio'), findsNothing);
    expect(find.text('Pas encore noté'), findsOneWidget);
    await tapVisible(tester, find.widgetWithText(ChoiceChip, 'Tous'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<SliverGrid>(find.byType(SliverGrid))
          .delegate
          .estimatedChildCount,
      6,
    );
  });

  testWidgets('opens the selected product and shows its cart message', (
    tester,
  ) async {
    await tester.pumpWidget(const MainApp());
    await tapVisible(tester, find.text('Casque audio'));
    await tester.pumpAndSettle();
    expect(find.text('Détail du produit'), findsOneWidget);
    expect(find.text('Casque audio'), findsOneWidget);
    expect(find.text('En stock'), findsOneWidget);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNotNull,
    );
    await tapVisible(tester, find.text('Ajouter au panier'));
    await tester.pumpAndSettle();
    expect(find.text('Casque audio ajouté au panier'), findsOneWidget);
    await tapVisible(tester, find.byTooltip('Retour'));
    await tester.pumpAndSettle();
    expect(find.text('MiniShop'), findsOneWidget);
  });

  testWidgets('out-of-stock products disable the cart button', (tester) async {
    await tester.pumpWidget(const MainApp());
    await tapVisible(tester, find.text('Montre connectée'));
    await tester.pumpAndSettle();
    expect(find.text('Rupture de stock'), findsOneWidget);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
  });

  testWidgets('3.9 uses three full stars and two empty stars', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: RatingStars(rating: 3.9))),
    );
    expect(find.byIcon(Icons.star), findsNWidgets(3));
    expect(find.byIcon(Icons.star_border), findsNWidgets(2));
    expect(find.text('3.9'), findsOneWidget);
  });

  testWidgets('narrow phone layout supports filters, favorites, and details', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 740));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const MainApp());
    expect(tester.takeException(), isNull);
    await tapVisible(tester, find.byTooltip('Ajouter aux favoris').first);
    await tester.pumpAndSettle();
    expect(find.byTooltip('Retirer des favoris'), findsOneWidget);
    expect(find.text('Détail du produit'), findsNothing);
    await tapVisible(tester, find.text('Casque audio'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}

Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}
