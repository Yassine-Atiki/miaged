abstract interface class Authentication {
  Stream<String?> get signedInUserId;

  Future<void> signIn({required String email, required String password});

  Future<void> signOut();

  Future<void> changePassword({
    required String userId,
    required String currentPassword,
    required String newPassword,
  });
}

class AuthenticationFailure implements Exception {
  const AuthenticationFailure(this.message);

  final String message;
}
