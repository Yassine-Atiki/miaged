import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miaged2/cart/shopping_cart.dart';
import 'package:miaged2/catalog/catalog_page.dart';
import 'package:miaged2/catalog/clothing.dart';
import 'package:miaged2/catalog/clothing_catalog.dart';

import 'support/empty_cart.dart';

const _coat = Clothing(
  id: 'coat',
  title: 'Veste de test',
  category: 'Veste',
  brand: 'Démo',
  size: 'M',
  price: 240,
  imageUrl: 'assets/catalog/missing-photo.jpg',
);

void main() {
  testWidgets('renders Firestore data and opens the selected garment', (
    tester,
  ) async {
    final source = _TestCatalog();
    addTearDown(source.updates.close);
    await tester.pumpWidget(
      MaterialApp(
        home: CatalogPage(
          catalog: source,
          cart: const EmptyCart(),
          userId: 'demo-user',
          profileBuilder: (_) => const Text('Profil de test'),
        ),
      ),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    source.updates.add([_coat]);
    await tester.pumpAndSettle();
    final navigation = tester.widget<BottomNavigationBar>(
      find.byType(BottomNavigationBar),
    );
    expect(navigation.items.map((item) => item.label), [
      'Acheter',
      'Panier',
      'Profil',
    ]);
    expect(navigation.currentIndex, 0);
    expect(navigation.selectedItemColor, isNot(navigation.unselectedItemColor));
    expect(find.text('Veste de test'), findsOneWidget);
    expect(find.text('Taille M'), findsOneWidget);
    expect(find.text('240 MAD'), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('coat')));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'MIAGED'), findsOneWidget);
    expect(find.text('Veste de test'), findsOneWidget);

    await tester.tap(find.text('Retour'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Panier'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<BottomNavigationBar>(find.byType(BottomNavigationBar))
          .currentIndex,
      1,
    );
    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<BottomNavigationBar>(find.byType(BottomNavigationBar))
          .currentIndex,
      2,
    );
    await tester.tap(find.text('Acheter'));
    await tester.pumpAndSettle();
    expect(find.text('Veste de test'), findsOneWidget);
  });

  testWidgets('uses one live cart count in navigation and the cart', (
    tester,
  ) async {
    final catalog = _TestCatalog();
    final cart = _CountingCart();
    addTearDown(catalog.updates.close);
    addTearDown(cart.updates.close);
    await tester.pumpWidget(
      MaterialApp(
        home: CatalogPage(
          catalog: catalog,
          cart: cart,
          userId: 'demo-user',
          profileBuilder: (_) => const Text('Profil de test'),
        ),
      ),
    );
    catalog.updates.add([_coat]);
    cart.updates.add([]);
    await tester.pumpAndSettle();
    expect(find.text('0'), findsOneWidget);

    cart.updates.add(['coat', 'delisted']);
    await tester.pumpAndSettle();
    expect(find.text('2'), findsOneWidget);
    await tester.tap(find.text('Panier'));
    await tester.pumpAndSettle();
    expect(find.text('2 articles'), findsOneWidget);

    await tester.tap(find.byTooltip('Retirer Veste de test'));
    await tester.pumpAndSettle();
    expect(cart.removed, ['coat']);
    expect(find.text('2'), findsOneWidget);
    cart.updates.add(['delisted']);
    await tester.pumpAndSettle();
    expect(find.text('1'), findsOneWidget);
    expect(find.text('1 article'), findsOneWidget);
    expect(cart.watches, 1);
  });

  testWidgets('distinguishes an empty catalogue from a read error', (
    tester,
  ) async {
    final source = _TestCatalog();
    addTearDown(source.updates.close);
    await tester.pumpWidget(
      MaterialApp(
        home: CatalogPage(
          catalog: source,
          cart: const EmptyCart(),
          userId: 'demo-user',
          profileBuilder: (_) => const Text('Profil de test'),
        ),
      ),
    );
    source.updates.add(const []);
    await tester.pumpAndSettle();
    expect(find.text('Aucun vêtement disponible.'), findsOneWidget);

    source.updates.addError(StateError('firestore unavailable'));
    await tester.pumpAndSettle();
    expect(find.text('Impossible de charger le catalogue.'), findsOneWidget);
    expect(find.text('Réessayer'), findsOneWidget);
  });
}

class _TestCatalog implements ClothingCatalog {
  final updates = StreamController<List<Clothing>>();

  @override
  Stream<List<Clothing>> watchClothes() => updates.stream;
}

class _CountingCart implements ShoppingCart {
  final updates = StreamController<List<String>>();
  final removed = <String>[];
  int watches = 0;

  @override
  Stream<List<String>> watchClothingIds(String userId) {
    watches++;
    return updates.stream;
  }

  @override
  Future<void> add(String userId, String clothingId) async {}

  @override
  Future<void> remove(String userId, String clothingId) async {
    removed.add(clothingId);
  }
}
