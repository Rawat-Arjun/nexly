import '../entities/user_profile.dart';

abstract interface class UserProfileRepository {
  Future<UserProfile> getMyProfile();

  Future<UserProfile> createMyProfile(UserProfileRegistration registration);
}
