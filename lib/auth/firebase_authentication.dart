import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import 'authentication.dart';

class FirebaseAuthentication implements Authentication {
  final FirebaseAuth _firebase = FirebaseAuth.instance;

  @override
  late final Stream<String?> signedInUserId = _firebase.authStateChanges().map(
    (user) => user?.uid,
  );

  @override
  Future<void> signIn({required String email, required String password}) async {
    try {
      await _firebase.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (error) {
      // Ne pas journaliser le login, le mot de passe ou le message du serveur.
      debugPrint('Firebase Authentication : ${error.code}');
      final message = switch (error.code) {
        'invalid-credential' ||
        'wrong-password' ||
        'user-not-found' ||
        'user-disabled' => 'Login ou mot de passe incorrect.',
        'invalid-email' => 'Saisis une adresse e-mail valide.',
        'network-request-failed' =>
          'Vérifie ta connexion Internet, puis réessaie.',
        'too-many-requests' => 'Trop de tentatives. Réessaie dans un instant.',
        _ => 'Connexion indisponible. Réessaie dans un instant.',
      };
      throw AuthenticationFailure(message);
    }
  }
}
