import '../../domain/entities/user_profile.dart';
import '../../domain/errors/api_failure.dart';
import '../../domain/services/user_profile_repository.dart';
import 'backend_api_client.dart';

class ApiUserProfileRepository implements UserProfileRepository {
  const ApiUserProfileRepository(this._apiClient);

  final BackendApiClient _apiClient;

  @override
  Future<UserProfile> getMyProfile() async {
    final response = await _apiClient.getJson('/users/me');
    return _parseProfile(response);
  }

  @override
  Future<UserProfile> createMyProfile(
    UserProfileRegistration registration,
  ) async {
    final response = await _apiClient.postJson(
      '/users/me',
      body: registration.toJson(),
    );
    return _parseProfile(response);
  }

  UserProfile _parseProfile(Map<String, Object?> response) {
    final user = response['user'];
    if (response['success'] != true || user is! Map<String, dynamic>) {
      throw const ApiFailure('The server returned an invalid profile.');
    }
    try {
      return UserProfile.fromJson(user);
    } on FormatException {
      throw const ApiFailure('The server returned an invalid profile.');
    }
  }
}
