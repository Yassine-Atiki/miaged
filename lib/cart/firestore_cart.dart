import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import 'cart_write.dart';
import 'shopping_cart.dart';

class FirestoreCart implements ShoppingCart {
  FirestoreCart(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _itemsFor(String userId) {
    return _firestore.collection('users').doc(userId).collection('cart_items');
  }

  @override
  Stream<List<String>> watchClothingIds(String userId) {
    // Le cache initial peut ne contenir qu'une partie du panier.
    return _itemsFor(userId)
        .snapshots(includeMetadataChanges: true)
        .skipWhile((snapshot) => snapshot.metadata.isFromCache)
        .map(
          (snapshot) =>
              snapshot.docs.map((item) => item.id).toList(growable: false),
        )
        .distinct(listEquals);
  }

  @override
  Future<void> add(String userId, String clothingId) async {
    // Le même vêtement utilise toujours le même document pour ce compte.
    try {
      await _itemsFor(userId).doc(clothingId).set({'clothingId': clothingId});
    } on FirebaseException catch (error) {
      debugPrint('Ajout au panier Firestore : ${error.code}');
      final message = switch (error.code) {
        'unauthenticated' => 'Connecte-toi pour ajouter un vêtement.',
        'permission-denied' =>
          'Ajout refusé. Reviens au catalogue puis réessaie.',
        'unavailable' => 'Vérifie ta connexion Internet, puis réessaie.',
        _ => 'Impossible d’ajouter le vêtement. Réessaie dans un instant.',
      };
      throw CartWriteFailure(message);
    }
  }

  @override
  Future<void> remove(String userId, String clothingId) async {
    try {
      await _itemsFor(userId).doc(clothingId).delete();
    } on FirebaseException catch (error) {
      debugPrint('Suppression du panier Firestore : ${error.code}');
      final message = switch (error.code) {
        'unavailable' => 'Vérifie ta connexion Internet, puis réessaie.',
        'unauthenticated' || 'permission-denied' =>
          'Suppression refusée. Vérifie que tu es toujours connecté.',
        _ => 'Impossible de retirer ce vêtement. Réessaie dans un instant.',
      };
      throw CartWriteFailure(message);
    }
  }
}
