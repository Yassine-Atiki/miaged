import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import 'clothing.dart';
import 'clothing_catalog.dart';

class FirestoreClothingCatalog implements ClothingCatalog {
  FirestoreClothingCatalog(FirebaseFirestore firestore)
    : _clothes = firestore.collection('clothes');

  final CollectionReference<Map<String, dynamic>> _clothes;

  @override
  Stream<List<Clothing>> watchClothes() {
    return _clothes.snapshots().map((snapshot) {
      final clothes = <Clothing>[];
      for (final document in snapshot.docs) {
        try {
          clothes.add(Clothing.fromDocument(document.id, document.data()));
        } on FormatException catch (error) {
          debugPrint(
            'Vêtement Firestore ignoré (${document.id}) : ${error.message}',
          );
        }
      }
      clothes.sort((a, b) {
        final byTitle = a.title.toLowerCase().compareTo(b.title.toLowerCase());
        return byTitle == 0 ? a.id.compareTo(b.id) : byTitle;
      });
      return clothes;
    });
  }
}
