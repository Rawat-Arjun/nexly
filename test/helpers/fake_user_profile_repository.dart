import 'package:nexly/features/auth/domain/entities/user_profile.dart';
import 'package:nexly/features/auth/domain/errors/api_failure.dart';
import 'package:nexly/features/auth/domain/services/user_profile_repository.dart';

class FakeUserProfileRepository implements UserProfileRepository {
  FakeUserProfileRepository({UserProfile? initialProfile})
    : profile =
          initialProfile ??
          const UserProfile(
            name: 'Test Patient',
            role: UserRole.patient,
            clinicOwnerApprovalStatus: ClinicOwnerApprovalStatus.notRequested,
          );

  UserProfile? profile;
  bool missingOnGet = false;
  int getCalls = 0;
  final createdRegistrations = <UserProfileRegistration>[];

  @override
  Future<UserProfile> getMyProfile() async {
    getCalls++;
    if (missingOnGet || profile == null) {
      throw const ApiFailure('No profile was found.', statusCode: 404);
    }
    return profile!;
  }

  @override
  Future<UserProfile> createMyProfile(
    UserProfileRegistration registration,
  ) async {
    createdRegistrations.add(registration);
    profile = UserProfile(
      name: registration.name,
      role: UserRole.patient,
      clinicOwnerApprovalStatus:
          registration.requestedRole == RequestedUserRole.clinicOwner
          ? ClinicOwnerApprovalStatus.pending
          : ClinicOwnerApprovalStatus.notRequested,
    );
    return profile!;
  }
}
