import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart' show debugPrint;

import 'clothing_draft.dart';

class FirestoreClothingPublications {
  FirestoreClothingPublications(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _images =>
      _firestore.collection('clothing_images');

  Future<void> publish(String userId, ClothingDraft draft) async {
    final clothing = _firestore.collection('clothes').doc();
    final image = _images.doc(clothing.id);
    final batch = _firestore.batch();
    batch.set(clothing, {
      'title': draft.title,
      'category': draft.category.label,
      'size': draft.size,
      'brand': draft.brand,
      'price': draft.price,
      'imageUrl': 'firestore:${clothing.id}',
      'ownerId': userId,
    });
    batch.set(image, {'content': Blob(draft.photo)});
    try {
      await batch.commit();
    } on FirebaseException catch (error) {
      debugPrint('Publication du vêtement : ${error.code}');
      throw const ClothingCreationFailure(
        'Impossible d’enregistrer le vêtement. Réessaie.',
      );
    }
  }

  Future<Uint8List> loadImage(String imageId) async {
    final data = (await _images.doc(imageId).get()).data();
    final content = data?['content'];
    if (content is! Blob) throw const FormatException('Photo indisponible.');
    return content.bytes;
  }
}
