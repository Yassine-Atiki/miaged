import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import 'profile_repository.dart';
import 'user_profile.dart';

class FirestoreProfiles implements ProfileRepository {
  FirestoreProfiles(this._firestore, this._auth);

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  DocumentReference<Map<String, dynamic>> _document(String userId) {
    return _firestore.collection('users').doc(userId);
  }

  String _currentLogin(String userId) {
    final user = _auth.currentUser;
    final email = user?.email;
    if (user?.uid != userId || email == null) {
      throw const ProfileFailure('Reconnecte-toi pour accéder à ton profil.');
    }
    return email;
  }

  @override
  Future<UserProfile> load(String userId) async {
    final email = _currentLogin(userId);
    try {
      final data = (await _document(userId).get()).data();
      String readText(String key) {
        final value = data?[key];
        return value is String ? value : '';
      }

      return UserProfile(
        login: readText('login') == email ? readText('login') : email,
        birthday: DateTime.tryParse(readText('birthday')),
        address: readText('address'),
        postalCode: readText('postalCode'),
        city: readText('city'),
      );
    } on FirebaseException catch (error) {
      debugPrint('Lecture du profil Firestore : ${error.code}');
      throw const ProfileFailure('Impossible de charger le profil.');
    }
  }

  @override
  Future<void> save(String userId, UserProfile profile) async {
    final email = _currentLogin(userId);
    try {
      await _document(userId).set({
        'login': email,
        'birthday': profile.storedBirthday,
        'address': profile.address,
        'postalCode': profile.postalCode,
        'city': profile.city,
      }, SetOptions(merge: true));
    } on FirebaseException catch (error) {
      debugPrint('Enregistrement du profil Firestore : ${error.code}');
      final message = error.code == 'unavailable'
          ? 'Vérifie ta connexion Internet, puis réessaie.'
          : 'Impossible d’enregistrer le profil. Réessaie.';
      throw ProfileFailure(message);
    }
  }
}
