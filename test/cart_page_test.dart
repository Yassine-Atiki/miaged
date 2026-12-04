import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miaged2/cart/cart_page.dart';
import 'package:miaged2/cart/cart_write.dart';
import 'package:miaged2/cart/shopping_cart.dart';
import 'package:miaged2/catalog/clothing.dart';

const _shirt = Clothing(
  id: 'shirt',
  title: 'T-shirt blanc',
  brand: 'Démo',
  category: 'Haut',
  size: 'M',
  price: 99,
  imageUrl: 'assets/catalog/t-shirt.jpg',
);
const _jeans = Clothing(
  id: 'jeans',
  title: 'Jean en denim',
  brand: 'Démo',
  category: 'Pantalon',
  size: '38',
  price: 179.5,
  imageUrl: 'assets/catalog/jean.jpg',
);

void main() {
  testWidgets('shows each item and recomputes the total when Firestore emits', (
    tester,
  ) async {
    final cart = _Cart();
    addTearDown(cart.changes.close);
    await _openCart(tester, cart);
    cart.changes.add(['shirt', 'jeans']);
    await tester.pumpAndSettle();

    for (final text in [
      'T-shirt blanc',
      'Taille M',
      '99 MAD',
      'Jean en denim',
      'Taille 38',
      '179,50 MAD',
      '278,50 MAD',
    ]) {
      expect(find.text(text), findsOneWidget);
    }
    expect(find.byType(Image), findsNWidgets(2));
    expect(find.byType(IconButton), findsNWidgets(2));
    expect(find.byType(FilledButton), findsNothing);
    expect(find.byType(TextButton), findsNothing);
    expect(find.byType(OutlinedButton), findsNothing);

    await tester.tap(find.byTooltip('Retirer T-shirt blanc'));
    await tester.pumpAndSettle();
    expect(cart.removedIds, ['shirt']);
    expect(find.text('278,50 MAD'), findsOneWidget);

    cart.changes.add(['jeans']);
    await tester.pumpAndSettle();
    expect(find.text('T-shirt blanc'), findsNothing);
    expect(find.text('179,50 MAD'), findsNWidgets(2));

    cart.changes.add([]);
    await tester.pumpAndSettle();
    expect(find.text('Ton panier est vide.'), findsOneWidget);
    expect(find.text('0 MAD'), findsOneWidget);
    expect(find.byType(IconButton), findsNothing);
  });

  testWidgets('keeps the item and its total when deletion fails', (
    tester,
  ) async {
    final cart = _Cart()..reject = true;
    addTearDown(cart.changes.close);
    await _openCart(tester, cart);
    cart.changes.add(['shirt']);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Retirer T-shirt blanc'));
    await tester.pumpAndSettle();

    expect(find.text('Suppression refusée.'), findsOneWidget);
    expect(find.text('T-shirt blanc'), findsOneWidget);
    expect(find.text('99 MAD'), findsNWidgets(2));
    expect(find.byTooltip('Retirer T-shirt blanc'), findsOneWidget);
  });

  testWidgets(
    'keeps an unavailable article removable without counting its price',
    (tester) async {
      final cart = _Cart();
      addTearDown(cart.changes.close);
      await _openCart(tester, cart);
      cart.changes.add(['shirt', 'delisted']);
      await tester.pumpAndSettle();

      expect(find.text('Article indisponible'), findsOneWidget);
      expect(find.text('Prix indisponible'), findsOneWidget);
      expect(find.text('99 MAD'), findsNWidgets(2));
      await tester.tap(find.byTooltip('Retirer Article indisponible'));
      await tester.pumpAndSettle();
      expect(cart.removedIds, ['delisted']);
    },
  );
}

Future<void> _openCart(WidgetTester tester, _Cart cart) {
  return tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: StreamBuilder<List<String>>(
          stream: cart.changes.stream,
          builder: (context, items) => CartPage(
            items: items,
            cart: cart,
            userId: 'demo-user',
            catalog: const AsyncSnapshot.withData(ConnectionState.active, [
              _shirt,
              _jeans,
            ]),
          ),
        ),
      ),
    ),
  );
}

class _Cart implements ShoppingCart {
  final changes = StreamController<List<String>>();
  final removedIds = <String>[];
  bool reject = false;

  @override
  Stream<List<String>> watchClothingIds(String userId) => changes.stream;

  @override
  Future<void> add(String userId, String clothingId) async {}

  @override
  Future<void> remove(String userId, String clothingId) async {
    removedIds.add(clothingId);
    if (reject) throw const CartWriteFailure('Suppression refusée.');
  }
}
