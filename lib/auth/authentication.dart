abstract interface class Authentication {
  Stream<bool> get signedIn;

  Future<void> signIn({required String email, required String password});
}

class AuthenticationFailure implements Exception {
  const AuthenticationFailure(this.message);

  final String message;
}
