import 'package:flutter_test/flutter_test.dart';
import 'package:nexly/features/auth/domain/entities/user_profile.dart';

void main() {
  test('parses the backend patient profile response', () {
    final profile = UserProfile.fromJson({
      'name': 'Asha Patel',
      'email': 'asha@example.com',
      'phone': null,
      'role': 'patient',
      'clinicOwnerApprovalStatus': 'not_requested',
    });

    expect(profile.name, 'Asha Patel');
    expect(profile.email, 'asha@example.com');
    expect(profile.role, UserRole.patient);
    expect(
      profile.clinicOwnerApprovalStatus,
      ClinicOwnerApprovalStatus.notRequested,
    );
  });

  test('parses an approved clinic-owner profile', () {
    final profile = UserProfile.fromJson({
      'name': 'Asha Patel',
      'email': null,
      'phone': '+15551234567',
      'role': 'clinic_owner',
      'clinicOwnerApprovalStatus': 'approved',
    });

    expect(profile.role, UserRole.clinicOwner);
    expect(
      profile.clinicOwnerApprovalStatus,
      ClinicOwnerApprovalStatus.approved,
    );
  });

  test('rejects unknown roles and approval statuses', () {
    final profile = {
      'name': 'Asha Patel',
      'email': null,
      'phone': null,
      'role': 'admin',
      'clinicOwnerApprovalStatus': 'not_requested',
    };

    expect(() => UserProfile.fromJson(profile), throwsFormatException);
    expect(
      () => UserProfile.fromJson({
        ...profile,
        'role': 'patient',
        'clinicOwnerApprovalStatus': 'unknown',
      }),
      throwsFormatException,
    );
  });

  test('registration serializes only backend-approved profile fields', () {
    const registration = UserProfileRegistration(
      name: 'Asha Patel',
      requestedRole: RequestedUserRole.clinicOwner,
    );

    expect(registration.toJson(), {
      'name': 'Asha Patel',
      'requestedRole': 'clinic_owner',
    });
  });
}
