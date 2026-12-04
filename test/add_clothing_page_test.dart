import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miaged2/listing/add_clothing_page.dart';
import 'package:miaged2/listing/clothing_draft.dart';

void main() {
  testWidgets('sets the category on import and publishes the numeric price', (
    tester,
  ) async {
    final photo = (await rootBundle.load('assets/catalog/jean.jpg')).buffer
        .asUint8List();
    ClothingDraft? saved;
    await tester.pumpWidget(
      MaterialApp(
        home: AddClothingPage(
          pickPhoto: () async => photo,
          classify: (_) async => ClothingCategory.pants,
          publish: (draft) async {
            saved = draft;
          },
        ),
      ),
    );
    await tap(tester, 'Importer une photo');
    expect(tester.widget<TextField>(field('Catégorie')).readOnly, isTrue);
    expect(find.text('Pantalon'), findsOneWidget);
    for (final input in {
      'Titre': 'Jean de test',
      'Taille': 'M',
      'Marque': 'Démo',
      'Prix': '19a9',
    }.entries) {
      await tester.ensureVisible(field(input.key));
      await tester.enterText(field(input.key), input.value);
    }
    await tap(tester, 'Valider');
    expect(saved?.category, ClothingCategory.pants);
    expect(saved?.price, 199);
    expect(saved?.photo, photo);
  });

  testWidgets('a new unrecognized photo clears the previous category', (
    tester,
  ) async {
    final photo = (await rootBundle.load('assets/catalog/jean.jpg')).buffer
        .asUint8List();
    var attempts = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: AddClothingPage(
          pickPhoto: () async => Uint8List.fromList(photo),
          classify: (_) async =>
              ++attempts == 1 ? ClothingCategory.pants : null,
          publish: (_) async =>
              fail('Une photo non catégorisée ne peut pas être publiée.'),
        ),
      ),
    );
    await tap(tester, 'Importer une photo');
    expect(find.text('Pantalon'), findsOneWidget);
    await tap(tester, 'Changer la photo');
    expect(find.text('Pantalon'), findsNothing);
    expect(
      find.text('Vêtement non reconnu. Essaie une autre photo.'),
      findsOneWidget,
    );
    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, 'Valider'))
          .onPressed,
      isNull,
    );
  });
}

Finder field(String label) => find.byWidgetPredicate(
  (widget) => widget is TextField && widget.decoration?.labelText == label,
);

Future<void> tap(WidgetTester tester, String label) async {
  final target = find.text(label).first;
  await tester.ensureVisible(target);
  await tester.tap(target);
  await tester.pumpAndSettle();
}
