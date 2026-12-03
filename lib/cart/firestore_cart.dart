import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import 'cart_write.dart';

class FirestoreCart {
  FirestoreCart(this._firestore, this._auth);

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  Future<void> add(String clothingId) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) {
      throw const CartWriteFailure('Connecte-toi pour ajouter un vêtement.');
    }

    // Le même vêtement utilise toujours le même document pour ce compte.
    final item = _firestore
        .collection('users')
        .doc(userId)
        .collection('cart_items')
        .doc(clothingId);
    try {
      await item.set({'clothingId': clothingId});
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
}
