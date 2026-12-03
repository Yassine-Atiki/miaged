import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miaged2/cart/cart_write.dart';
import 'package:miaged2/catalog/clothing.dart';
import 'package:miaged2/catalog/clothing_detail_page.dart';

const _clothing = Clothing(
  id: 'demo-us2-veste',
  title: 'Veste noire',
  category: 'Veste',
  brand: 'Zara',
  size: 'L',
  price: 349,
  imageUrl: 'assets/catalog/veste.jpg',
);

void main() {
  testWidgets(
    'shows the selected clothing and adds its ID just once while saving',
    (tester) async {
      final result = Completer<void>();
      final addedIds = <String>[];
      await tester.pumpWidget(
        MaterialApp(
          home: ClothingDetailPage(
            clothing: _clothing,
            addToCart: (id) {
              addedIds.add(id);
              return result.future;
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(Image), findsOneWidget);
      for (final value in [
        'Veste noire',
        'Catégorie',
        'Veste',
        'Taille',
        'L',
        'Marque',
        'Zara',
        'Prix',
        '349 MAD',
        'Retour',
      ]) {
        expect(find.text(value), findsOneWidget);
      }

      final addButton = find.widgetWithText(FilledButton, 'Ajouter au panier');
      await tester.ensureVisible(addButton);
      await tester.tap(addButton);
      await tester.pump();
      expect(addedIds, ['demo-us2-veste']);
      final pendingButton = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Ajout en cours…'),
      );
      expect(pendingButton.onPressed, isNull);

      result.complete();
      await tester.pumpAndSettle();
      expect(find.text('Vêtement ajouté au panier.'), findsOneWidget);
    },
  );

  testWidgets('lets the user retry after a Firestore write error', (
    tester,
  ) async {
    var attempts = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: ClothingDetailPage(
          clothing: _clothing,
          addToCart: (_) async {
            attempts++;
            if (attempts == 1) {
              throw const CartWriteFailure('Ajout indisponible.');
            }
          },
        ),
      ),
    );
    final addButton = find.widgetWithText(FilledButton, 'Ajouter au panier');
    await tester.ensureVisible(addButton);
    await tester.tap(addButton);
    await tester.pumpAndSettle();
    expect(find.text('Ajout indisponible.'), findsOneWidget);
    expect(find.text('Vêtement ajouté au panier.'), findsNothing);

    await tester.tap(addButton);
    await tester.pumpAndSettle();
    expect(attempts, 2);
    expect(find.text('Vêtement ajouté au panier.'), findsOneWidget);
  });
}
