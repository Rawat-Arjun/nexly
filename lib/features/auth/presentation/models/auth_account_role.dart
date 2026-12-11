enum AuthAccountRole { patient, clinic }

enum AuthMethod { email, phone }

extension AuthAccountRoleLabels on AuthAccountRole {
  String get label => switch (this) {
    AuthAccountRole.patient => 'Patient',
    AuthAccountRole.clinic => 'Clinic',
  };

  String get loginLabel => switch (this) {
    AuthAccountRole.patient => 'Patient Login',
    AuthAccountRole.clinic => 'Clinic Login',
  };

  String get registrationLabel => switch (this) {
    AuthAccountRole.patient => 'Create Patient Account',
    AuthAccountRole.clinic => 'Create Clinic Account',
  };
}
