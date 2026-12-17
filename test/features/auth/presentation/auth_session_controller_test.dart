import 'package:flutter_test/flutter_test.dart';
import 'package:nexly/features/auth/domain/entities/user_profile.dart';
import 'package:nexly/features/auth/domain/errors/api_failure.dart';
import 'package:nexly/features/auth/domain/services/user_profile_repository.dart';
import 'package:nexly/features/auth/presentation/auth_session_controller.dart';
import 'package:nexly/features/auth/presentation/models/auth_session_state.dart';

import '../../../helpers/fake_auth_service.dart';

void main() {
  test(
    'recovers a profile-create conflict by retrieving the existing profile',
    () async {
      final authService = FakeAuthService();
      final repository = _ConflictProfileRepository();
      final controller = AuthSessionController(
        authService: authService,
        profileRepository: repository,
      );
      addTearDown(controller.dispose);
      addTearDown(authService.dispose);
      await Future<void>.delayed(Duration.zero);

      await controller.registerWithEmail(
        email: 'asha@example.com',
        password: 'password123',
        registration: const UserProfileRegistration(
          name: 'Asha Patel',
          requestedRole: RequestedUserRole.patient,
        ),
      );
      await Future<void>.delayed(Duration.zero);

      expect(repository.createCalls, 1);
      expect(repository.getCalls, 1);
      expect(controller.state, isA<AuthSessionProfileReady>());
    },
  );
}

class _ConflictProfileRepository implements UserProfileRepository {
  int createCalls = 0;
  int getCalls = 0;

  @override
  Future<UserProfile> createMyProfile(
    UserProfileRegistration registration,
  ) async {
    createCalls++;
    throw const ApiFailure('Already exists.', statusCode: 409);
  }

  @override
  Future<UserProfile> getMyProfile() async {
    getCalls++;
    return const UserProfile(
      name: 'Asha Patel',
      role: UserRole.patient,
      clinicOwnerApprovalStatus: ClinicOwnerApprovalStatus.notRequested,
    );
  }
}
