import 'user_profile.dart';

abstract interface class ProfileRepository {
  Future<UserProfile> load(String userId);

  Future<void> save(String userId, UserProfile profile);
}

class ProfileFailure implements Exception {
  const ProfileFailure(this.message);

  final String message;
}
