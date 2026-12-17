import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexly/app/app.dart';
import 'package:nexly/features/auth/domain/entities/auth_user.dart';
import 'package:nexly/features/auth/domain/entities/user_profile.dart';
import 'package:nexly/features/auth/presentation/screens/phone_verification_screen.dart';
import 'package:nexly/features/clinic/domain/entities/clinic_owner_clinic.dart';
import 'package:nexly/features/patient/domain/entities/patient_clinic.dart';

import 'helpers/fake_auth_service.dart';
import 'helpers/fake_clinic_management_repository.dart';
import 'helpers/fake_patient_clinic_repository.dart';
import 'helpers/fake_patient_queue_repository.dart';
import 'helpers/fake_user_profile_repository.dart';

Future<FakeAuthService> pumpNexlyApp(
  WidgetTester tester, {
  AuthUser? initialUser,
  FakeUserProfileRepository? profileRepository,
  FakePatientClinicRepository? clinicRepository,
  FakeClinicManagementRepository? clinicManagementRepository,
}) async {
  final authService = FakeAuthService(initialUser: initialUser);
  final repository = profileRepository ?? FakeUserProfileRepository();
  final patientClinicRepository =
      clinicRepository ?? FakePatientClinicRepository();
  final queueRepository = FakePatientQueueRepository();
  final clinicOperationsRepository =
      clinicManagementRepository ?? FakeClinicManagementRepository();
  addTearDown(authService.dispose);
  await tester.pumpWidget(
    NexlyApp(
      authService: authService,
      profileRepository: repository,
      patientClinicRepository: patientClinicRepository,
      patientQueueRepository: queueRepository,
      clinicManagementRepository: clinicOperationsRepository,
    ),
  );
  await tester.pumpAndSettle();
  return authService;
}

void main() {
  testWidgets('app opens on the Nexly authentication welcome screen', (
    tester,
  ) async {
    await pumpNexlyApp(tester);

    expect(find.text('Welcome to Nexly'), findsOneWidget);
    expect(find.text('Better Queues. Better Experiences.'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
    expect(find.text('Create Account'), findsOneWidget);
  });

  testWidgets('restores an existing Firebase session on startup', (
    tester,
  ) async {
    await pumpNexlyApp(
      tester,
      initialUser: const AuthUser(id: 'test-user', email: 'person@example.com'),
    );

    expect(find.text('Clinics'), findsOneWidget);
    expect(find.text("You're signed in"), findsNothing);
  });

  testWidgets('routes only an approved clinic-owner profile to clinic home', (
    tester,
  ) async {
    final repository = FakeUserProfileRepository(
      initialProfile: const UserProfile(
        name: 'Clinic Owner',
        role: UserRole.clinicOwner,
        clinicOwnerApprovalStatus: ClinicOwnerApprovalStatus.approved,
      ),
    );
    await pumpNexlyApp(
      tester,
      initialUser: const AuthUser(id: 'clinic-user'),
      profileRepository: repository,
    );

    expect(find.text('Dashboard'), findsWidgets);
    expect(
      find.text('No clinic is registered to this account'),
      findsOneWidget,
    );
    expect(find.text('Clinics'), findsNothing);
  });

  testWidgets('approved clinic owners can navigate all clinic tabs', (
    tester,
  ) async {
    final repository = FakeUserProfileRepository(
      initialProfile: const UserProfile(
        name: 'Clinic Owner',
        email: 'owner@example.com',
        phone: '+15555550123',
        role: UserRole.clinicOwner,
        clinicOwnerApprovalStatus: ClinicOwnerApprovalStatus.approved,
      ),
    );
    await pumpNexlyApp(
      tester,
      initialUser: const AuthUser(id: 'clinic-user'),
      profileRepository: repository,
    );

    await tester.tap(find.text('Queue'));
    await tester.pumpAndSettle();
    expect(
      find.text('No clinic is associated with this account'),
      findsOneWidget,
    );

    await tester.tap(find.text('Doctors'));
    await tester.pumpAndSettle();
    expect(find.text('Register your clinic first'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('owner@example.com'), findsOneWidget);
    expect(find.text('+15555550123'), findsOneWidget);
    expect(find.text('ACCESS: APPROVED'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('No clinic is linked to this account'),
      180,
    );
    expect(find.text('No clinic is linked to this account'), findsOneWidget);

    await tester.tap(find.text('Dashboard'));
    await tester.pumpAndSettle();
    expect(
      find.text('No clinic is registered to this account'),
      findsOneWidget,
    );
  });

  testWidgets('shows pending approval instead of granting clinic access', (
    tester,
  ) async {
    final repository = FakeUserProfileRepository(
      initialProfile: const UserProfile(
        name: 'Pending Owner',
        role: UserRole.patient,
        clinicOwnerApprovalStatus: ClinicOwnerApprovalStatus.pending,
      ),
    );
    await pumpNexlyApp(
      tester,
      initialUser: const AuthUser(id: 'pending-user'),
      profileRepository: repository,
    );

    expect(find.text('Clinic request pending'), findsOneWidget);
    expect(find.text('Clinic overview is unavailable'), findsNothing);
    expect(find.text('Clinics'), findsNothing);
  });

  testWidgets('shows rejected clinic-owner requests without dashboard access', (
    tester,
  ) async {
    final repository = FakeUserProfileRepository(
      initialProfile: const UserProfile(
        name: 'Rejected Owner',
        role: UserRole.patient,
        clinicOwnerApprovalStatus: ClinicOwnerApprovalStatus.rejected,
      ),
    );
    await pumpNexlyApp(
      tester,
      initialUser: const AuthUser(id: 'rejected-user'),
      profileRepository: repository,
    );

    expect(find.text('Clinic request not approved'), findsOneWidget);
    expect(find.text('Clinic overview is unavailable'), findsNothing);
    expect(find.text('Clinics'), findsNothing);
  });

  testWidgets('handles a missing backend profile without guessing a role', (
    tester,
  ) async {
    final repository = FakeUserProfileRepository()..missingOnGet = true;
    await pumpNexlyApp(
      tester,
      initialUser: const AuthUser(id: 'profile-missing-user'),
      profileRepository: repository,
    );

    expect(find.text('Profile setup required'), findsOneWidget);
    expect(find.text('Clinics'), findsNothing);
    expect(find.text('Clinic overview is unavailable'), findsNothing);
    expect(find.text('Welcome to Nexly'), findsNothing);
  });

  testWidgets('patient email registration validates its email fields', (
    tester,
  ) async {
    await pumpNexlyApp(tester);
    await tester.tap(find.text('Create Account'));
    await tester.pumpAndSettle();

    expect(find.text('How would you like to use Nexly?'), findsOneWidget);
    await tester.tap(find.text('Patient'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('Continue with Email'), findsOneWidget);
    expect(find.text('Continue with Phone'), findsOneWidget);
    expect(find.text('OR'), findsOneWidget);
    expect(find.text('Email Address'), findsNothing);
    await tester.tap(find.text('Continue with Email'));
    await tester.pumpAndSettle();

    expect(find.text('Name'), findsOneWidget);
    expect(find.text('Email Address'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Confirm Password'), findsOneWidget);
    expect(find.text('Phone Number'), findsNothing);

    await tester.ensureVisible(find.text('Register'));
    await tester.tap(find.text('Register'));
    await tester.pumpAndSettle();
    expect(find.text('Name is required.'), findsOneWidget);
    expect(find.text('Email address is required.'), findsOneWidget);
    expect(find.text('Password is required.'), findsOneWidget);

    await tester.tap(find.byTooltip('Show password').first);
    await tester.pumpAndSettle();
    expect(
      tester.widget<EditableText>(find.byType(EditableText).at(2)).obscureText,
      isFalse,
    );

    await tester.enterText(find.byType(TextFormField).at(1), 'not-an-email');
    await tester.enterText(find.byType(TextFormField).at(2), 'Password123');
    await tester.enterText(find.byType(TextFormField).at(3), 'Password321');
    await tester.ensureVisible(find.text('Register'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Register'));
    await tester.pumpAndSettle();

    expect(find.text('Enter a valid email address.'), findsOneWidget);
    expect(find.text('Passwords do not match.'), findsOneWidget);
  });

  testWidgets(
    'patient phone registration only asks for name and phone number',
    (tester) async {
      await pumpNexlyApp(tester);
      await tester.tap(find.text('Create Account'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Patient'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continue with Phone'));
      await tester.pumpAndSettle();

      expect(find.text('Name'), findsOneWidget);
      expect(find.text('Phone Number'), findsOneWidget);
      expect(find.text('Email Address'), findsNothing);
      expect(find.text('Password'), findsNothing);
      expect(find.text('OTP'), findsNothing);
    },
  );

  testWidgets(
    'clinic email registration only requests owner and clinic essentials',
    (tester) async {
      await pumpNexlyApp(tester);
      await tester.tap(find.text('Create Account'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Clinic'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Continue with Email'));
      await tester.pumpAndSettle();

      expect(find.text('Owner Name'), findsOneWidget);
      expect(find.text('Clinic Name'), findsOneWidget);
      expect(find.text('Clinic Address'), findsOneWidget);
      expect(find.text('Email Address'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);
      expect(find.text('Phone Number'), findsNothing);
      expect(find.text('Clinic Phone Number'), findsNothing);
      expect(find.text('Clinic Specialty / Type'), findsNothing);

      await tester.tap(find.byTooltip('Go back'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continue with Phone'));
      await tester.pumpAndSettle();
      expect(find.text('Phone Number'), findsOneWidget);
      expect(find.text('Email Address'), findsNothing);
      expect(find.text('Password'), findsNothing);
    },
  );

  testWidgets('login opens role-specific forgot password form', (tester) async {
    await pumpNexlyApp(tester);
    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Patient Login'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue with Email'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Forgot Password?'));
    await tester.pumpAndSettle();

    expect(find.text('Forgot your password?'), findsOneWidget);
    expect(find.text('Send Reset Link'), findsOneWidget);
    await tester.tap(find.text('Send Reset Link'));
    await tester.pumpAndSettle();
    expect(find.text('Email address is required.'), findsOneWidget);
    expect(find.text('Password reset email sent.'), findsNothing);
  });

  testWidgets('clinic login has separate email and phone forms', (
    tester,
  ) async {
    await pumpNexlyApp(tester);
    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clinic Login'));
    await tester.pumpAndSettle();

    expect(find.text('Continue with Email'), findsOneWidget);
    expect(find.text('Continue with Phone'), findsOneWidget);
    expect(find.text('OR'), findsOneWidget);
    await tester.tap(find.text('Continue with Email'));
    await tester.pumpAndSettle();
    expect(find.text('Email Address'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Forgot Password?'), findsOneWidget);

    await tester.tap(find.byTooltip('Go back'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue with Phone'));
    await tester.pumpAndSettle();

    expect(find.text('Phone Number'), findsOneWidget);
    expect(find.text('Email Address'), findsNothing);
    expect(find.text('Password'), findsNothing);
    expect(find.text('Forgot Password?'), findsNothing);
    expect(find.text('OTP'), findsNothing);
  });

  testWidgets('email login creates an authenticated session', (tester) async {
    final authService = await pumpNexlyApp(tester);
    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Patient Login'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue with Email'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'person@example.com',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'password123');
    await tester.tap(find.widgetWithText(FilledButton, 'Login'));
    await tester.pumpAndSettle();

    expect(authService.signedInEmail, 'person@example.com');
    expect(find.text('Clinics'), findsOneWidget);
  });

  testWidgets('login role selection does not override the backend role', (
    tester,
  ) async {
    await pumpNexlyApp(tester);
    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clinic Login'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue with Email'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'person@example.com',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'password123');
    await tester.tap(find.widgetWithText(FilledButton, 'Login'));
    await tester.pumpAndSettle();

    expect(find.text('Clinics'), findsOneWidget);
    expect(find.text('Clinic Staff Dashboard'), findsNothing);
  });

  testWidgets('email registration calls the auth service', (tester) async {
    final authService = await pumpNexlyApp(tester);
    await tester.tap(find.text('Create Account'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Patient'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue with Email'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'Asha');
    await tester.enterText(find.byType(TextFormField).at(1), 'new@example.com');
    await tester.enterText(find.byType(TextFormField).at(2), 'password123');
    await tester.enterText(find.byType(TextFormField).at(3), 'password123');
    await tester.ensureVisible(find.text('Register'));
    await tester.tap(find.widgetWithText(FilledButton, 'Register'));
    await tester.pumpAndSettle();

    expect(authService.registeredEmail, 'new@example.com');
    expect(find.text('Clinics'), findsOneWidget);
  });

  testWidgets('clinic registration remains pending until backend approval', (
    tester,
  ) async {
    final repository = FakeUserProfileRepository();
    await pumpNexlyApp(tester, profileRepository: repository);
    await tester.tap(find.text('Create Account'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clinic'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue with Email'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'Asha Patel');
    await tester.enterText(find.byType(TextFormField).at(1), 'Nexly Clinic');
    await tester.enterText(find.byType(TextFormField).at(2), '1 Main Street');
    await tester.enterText(
      find.byType(TextFormField).at(3),
      'asha@example.com',
    );
    await tester.enterText(find.byType(TextFormField).at(4), 'password123');
    await tester.enterText(find.byType(TextFormField).at(5), 'password123');
    await tester.ensureVisible(find.text('Register'));
    await tester.tap(find.widgetWithText(FilledButton, 'Register'));
    await tester.pumpAndSettle();

    expect(repository.createdRegistrations, hasLength(1));
    expect(
      repository.createdRegistrations.single.requestedRole,
      RequestedUserRole.clinicOwner,
    );
    expect(find.text('Clinic request pending'), findsOneWidget);
    expect(find.text('Clinic Staff Dashboard'), findsNothing);
  });

  testWidgets('phone login verifies an OTP, resends, and signs out', (
    tester,
  ) async {
    final authService = await pumpNexlyApp(tester);
    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Patient Login'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue with Phone'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).first, '+14155552671');
    await tester.tap(find.widgetWithText(FilledButton, 'Login'));
    await tester.pumpAndSettle();
    expect(find.byType(PhoneVerificationScreen), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).first, '000000');
    await tester.tap(find.text('Verify Code'));
    await tester.pumpAndSettle();
    expect(
      find.text('That verification code is incorrect. Try again.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Resend Code'));
    await tester.pumpAndSettle();
    expect(authService.phoneCodeRequests, 2);
    expect(find.text('A new verification code was sent.'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).first, '123456');
    await tester.tap(find.text('Verify Code'));
    await tester.pumpAndSettle();
    expect(find.text('Clinics'), findsOneWidget);
    expect(authService.phoneCodeVerifications, 2);

    await tester.tap(find.byTooltip('Account options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome to Nexly'), findsOneWidget);
  });

  testWidgets('forgot password sends a Firebase reset request', (tester) async {
    final authService = await pumpNexlyApp(tester);
    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Patient Login'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue with Email'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Forgot Password?'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextFormField).first,
      'person@example.com',
    );
    await tester.tap(find.text('Send Reset Link'));
    await tester.pumpAndSettle();

    expect(authService.resetEmail, 'person@example.com');
    expect(
      find.text(
        'If an account exists for this email, a reset link has been sent.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('patient home continues to display clinic discovery', (
    tester,
  ) async {
    const clinic = PatientClinic(
      id: 'aaaaaaaaaaaaaaaaaaaaaaaa',
      name: 'Sanjeevani Family Clinic',
      city: 'Pune',
      averageConsultationTime: 10,
      doctors: [
        PatientDoctor(
          id: 'bbbbbbbbbbbbbbbbbbbbbbbb',
          name: 'Dr. Meera Kulkarni',
          specialization: 'General Physician',
          averageConsultationTime: 10,
        ),
      ],
    );
    await pumpNexlyApp(
      tester,
      initialUser: const AuthUser(id: 'patient-user'),
      clinicRepository: FakePatientClinicRepository(clinics: [clinic]),
    );

    expect(find.text('Clinics'), findsOneWidget);
    expect(find.text('Sanjeevani Family Clinic'), findsOneWidget);
  });

  testWidgets('clinic doctor form validates and creates through repository', (
    tester,
  ) async {
    final clinicManagementRepository = FakeClinicManagementRepository(
      clinics: const [
        ClinicOwnerClinic(
          id: 'cccccccccccccccccccccccc',
          name: 'Owner Clinic',
          city: 'Portland',
          averageConsultationTime: 15,
          isActive: true,
        ),
      ],
    );
    final repository = FakeUserProfileRepository(
      initialProfile: const UserProfile(
        name: 'Clinic Owner',
        role: UserRole.clinicOwner,
        clinicOwnerApprovalStatus: ClinicOwnerApprovalStatus.approved,
      ),
    );
    await pumpNexlyApp(
      tester,
      initialUser: const AuthUser(id: 'clinic-user'),
      profileRepository: repository,
      clinicManagementRepository: clinicManagementRepository,
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Doctors'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Add'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add doctor').last);
    await tester.pumpAndSettle();
    expect(find.text('Enter a doctor name.'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'Dr. Rowan Lee');
    await tester.enterText(find.byType(TextFormField).at(1), 'Cardiology');
    await tester.enterText(find.byType(TextFormField).at(2), '20');
    await tester.tap(find.text('Add doctor').last);
    await tester.pumpAndSettle();

    expect(clinicManagementRepository.doctorCreations, 1);
    expect(find.text('Dr. Rowan Lee'), findsOneWidget);
  });
}
