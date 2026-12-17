enum UserRole { patient, clinicOwner }

enum ClinicOwnerApprovalStatus { notRequested, pending, approved, rejected }

enum RequestedUserRole { patient, clinicOwner }

extension RequestedUserRoleValue on RequestedUserRole {
  String get backendValue => switch (this) {
    RequestedUserRole.patient => 'patient',
    RequestedUserRole.clinicOwner => 'clinic_owner',
  };
}

class UserProfileRegistration {
  const UserProfileRegistration({
    required this.name,
    required this.requestedRole,
  });

  final String name;
  final RequestedUserRole requestedRole;

  Map<String, Object?> toJson() => {
    'name': name.trim(),
    'requestedRole': requestedRole.backendValue,
  };
}

class UserProfile {
  const UserProfile({
    required this.name,
    required this.role,
    required this.clinicOwnerApprovalStatus,
    this.email,
    this.phone,
  });

  final String name;
  final String? email;
  final String? phone;
  final UserRole role;
  final ClinicOwnerApprovalStatus clinicOwnerApprovalStatus;

  factory UserProfile.fromJson(Map<String, Object?> json) {
    final name = json['name'];
    final email = json['email'];
    final phone = json['phone'];
    final role = json['role'];
    final approvalStatus = json['clinicOwnerApprovalStatus'];

    if (name is! String || name.trim().isEmpty) {
      throw const FormatException('Profile name is missing.');
    }
    if (email != null && email is! String) {
      throw const FormatException('Profile email is invalid.');
    }
    if (phone != null && phone is! String) {
      throw const FormatException('Profile phone is invalid.');
    }

    return UserProfile(
      name: name,
      email: email as String?,
      phone: phone as String?,
      role: switch (role) {
        'patient' => UserRole.patient,
        'clinic_owner' => UserRole.clinicOwner,
        _ => throw const FormatException('Profile role is invalid.'),
      },
      clinicOwnerApprovalStatus: switch (approvalStatus) {
        'not_requested' => ClinicOwnerApprovalStatus.notRequested,
        'pending' => ClinicOwnerApprovalStatus.pending,
        'approved' => ClinicOwnerApprovalStatus.approved,
        'rejected' => ClinicOwnerApprovalStatus.rejected,
        _ => throw const FormatException('Clinic approval status is invalid.'),
      },
    );
  }
}
