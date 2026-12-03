abstract interface class Authentication {
  Stream<String?> get signedInUserId;

  Future<void> signIn({required String email, required String password});
}

class AuthenticationFailure implements Exception {
  const AuthenticationFailure(this.message);

  final String message;
}
