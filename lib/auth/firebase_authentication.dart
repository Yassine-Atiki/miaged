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

  @override
  Future<void> signOut() async {
    try {
      await _firebase.signOut();
    } on FirebaseAuthException catch (error) {
      debugPrint('Déconnexion Firebase Authentication : ${error.code}');
      throw const AuthenticationFailure(
        'Impossible de te déconnecter. Réessaie.',
      );
    }
  }

  @override
  Future<void> changePassword({
    required String userId,
    required String currentPassword,
    required String newPassword,
  }) async {
    final user = _firebase.currentUser;
    final email = user?.email;
    if (user == null || user.uid != userId || email == null) {
      throw const AuthenticationFailure(
        'Reconnecte-toi pour modifier le mot de passe.',
      );
    }

    try {
      await user.reauthenticateWithCredential(
        EmailAuthProvider.credential(email: email, password: currentPassword),
      );
      if (_firebase.currentUser?.uid != userId) {
        throw const AuthenticationFailure(
          'Reconnecte-toi pour modifier le mot de passe.',
        );
      }
      await user.updatePassword(newPassword);
    } on FirebaseAuthException catch (error) {
      debugPrint('Modification du mot de passe Firebase : ${error.code}');
      final message = switch (error.code) {
        'invalid-credential' ||
        'wrong-password' => 'Mot de passe actuel incorrect.',
        'weak-password' || 'password-does-not-meet-requirements' =>
          'Choisis un mot de passe plus robuste.',
        'network-request-failed' =>
          'Vérifie ta connexion Internet, puis réessaie.',
        'requires-recent-login' ||
        'user-token-expired' ||
        'user-mismatch' => 'Reconnecte-toi pour modifier le mot de passe.',
        'too-many-requests' => 'Trop de tentatives. Réessaie dans un instant.',
        _ => 'Impossible de modifier le mot de passe. Réessaie.',
      };
      throw AuthenticationFailure(message);
    }
  }
}
