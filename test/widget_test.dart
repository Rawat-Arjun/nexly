import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meribaari/app/app.dart';
import 'package:meribaari/features/clinic/presentation/screens/clinic_staff_dashboard_screen.dart';
import 'package:meribaari/features/patient/presentation/screens/patient_home_screen.dart';

void main() {
  testWidgets('app opens on the Nexly authentication welcome screen', (
    tester,
  ) async {
    await tester.pumpWidget(const NexlyApp());
    await tester.pumpAndSettle();

    expect(find.text('Welcome to Nexly'), findsOneWidget);
    expect(find.text('Better Queues. Better Experiences.'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
    expect(find.text('Create Account'), findsOneWidget);
  });

  testWidgets('patient email registration validates its email fields', (
    tester,
  ) async {
    await tester.pumpWidget(const NexlyApp());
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
      await tester.pumpWidget(const NexlyApp());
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
      await tester.pumpWidget(const NexlyApp());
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
    await tester.pumpWidget(const NexlyApp());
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
    await tester.pumpWidget(const NexlyApp());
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

  testWidgets('patient home continues to display clinic discovery', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: PatientHomeScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Clinics near you'), findsOneWidget);
    expect(find.text('Sanjeevani Family Clinic'), findsOneWidget);
  });

  testWidgets('clinic staff dashboard queue controls remain available', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: ClinicStaffDashboardScreen()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Clinic Staff Dashboard'), findsOneWidget);
    expect(find.text('Today\'s queue'), findsOneWidget);
    expect(find.text('Call Next'), findsOneWidget);
  });
}
