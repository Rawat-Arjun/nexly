import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexly/app/app.dart';
import 'package:nexly/features/auth/domain/entities/auth_user.dart';
import 'package:nexly/features/auth/domain/entities/user_profile.dart';
import 'package:nexly/features/auth/domain/errors/api_failure.dart';
import 'package:nexly/features/patient/domain/entities/patient_active_queue.dart';
import 'package:nexly/features/patient/domain/entities/patient_clinic.dart';
import 'package:nexly/features/patient/domain/entities/patient_queue_status.dart';
import 'package:nexly/features/patient/presentation/screens/clinic_details_screen.dart';
import 'package:nexly/features/patient/presentation/screens/patient_my_queue_screen.dart';
import 'package:nexly/features/patient/presentation/screens/patient_queue_history_screen.dart';

import '../../../helpers/fake_auth_service.dart';
import '../../../helpers/fake_clinic_management_repository.dart';
import '../../../helpers/fake_patient_clinic_repository.dart';
import '../../../helpers/fake_patient_queue_repository.dart';
import '../../../helpers/fake_user_profile_repository.dart';

void main() {
  testWidgets('patient tabs show real profile and retain home search state', (
    tester,
  ) async {
    final authService = FakeAuthService(
      initialUser: const AuthUser(id: 'patient-user'),
    );
    final profileRepository = FakeUserProfileRepository(
      initialProfile: const UserProfile(
        name: 'Asha Patel',
        email: 'asha@example.com',
        phone: '+14155552671',
        role: UserRole.patient,
        clinicOwnerApprovalStatus: ClinicOwnerApprovalStatus.notRequested,
      ),
    );
    final queueRepository = FakePatientQueueRepository(queues: [_queue()]);
    final clinicRepository = FakePatientClinicRepository();
    addTearDown(authService.dispose);

    await tester.pumpWidget(
      NexlyApp(
        authService: authService,
        profileRepository: profileRepository,
        patientClinicRepository: clinicRepository,
        patientQueueRepository: queueRepository,
        clinicManagementRepository: FakeClinicManagementRepository(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Sanjeevani');
    await tester.tap(find.text('My Queue'));
    await tester.pumpAndSettle();
    expect(find.text('A-012'), findsOneWidget);
    expect(find.text('Sanjeevani Clinic'), findsOneWidget);

    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();
    expect(find.byType(PatientQueueHistoryScreen), findsOneWidget);
    expect(find.text('Queue history is not available yet'), findsOneWidget);
    expect(find.text('A-012'), findsNothing);

    await tester.tap(find.text('Profile').last);
    await tester.pumpAndSettle();
    expect(find.text('Asha Patel'), findsNWidgets(2));
    expect(find.text('asha@example.com'), findsOneWidget);
    expect(find.text('+14155552671'), findsOneWidget);

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller?.text,
      'Sanjeevani',
    );
  });

  testWidgets('clinic details joins through the repository for active queues', (
    tester,
  ) async {
    final repository = FakePatientClinicRepository(
      clinics: [_clinic()],
      queueStatuses: {
        'bbbbbbbbbbbbbbbbbbbbbbbb': const PatientQueueStatus(
          sessionDate: '2026-12-17',
          status: PatientQueueSessionStatus.active,
          patientsWaiting: 3,
          patientsServed: 2,
          tokensIssued: 5,
          currentServingToken: 'A-001',
          nextWaitingToken: 'A-002',
          estimatedWaitMinutes: 10,
        ),
      },
    );
    var joined = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => ClinicDetailsScreen(
                    clinic: _clinic(),
                    repository: repository,
                    onQueueJoined: () => joined = true,
                  ),
                ),
              ),
              child: const Text('Open clinic'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open clinic'));
    await tester.pumpAndSettle();

    expect(find.text('3 patients waiting'), findsOneWidget);
    await tester.tap(find.text('Join Queue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirm & Join'));
    await tester.pumpAndSettle();

    expect(repository.joinedDoctorIds, ['bbbbbbbbbbbbbbbbbbbbbbbb']);
    expect(joined, isTrue);
    expect(find.text('Token A-001 added to queue.'), findsOneWidget);
  });

  testWidgets('clinic listing retries errors and displays a real empty state', (
    tester,
  ) async {
    final authService = FakeAuthService(
      initialUser: const AuthUser(id: 'patient-user'),
    );
    final repository = FakePatientClinicRepository()
      ..clinicsError = const ApiFailure('Clinic service unavailable');
    addTearDown(authService.dispose);

    await tester.pumpWidget(
      NexlyApp(
        authService: authService,
        profileRepository: FakeUserProfileRepository(),
        patientClinicRepository: repository,
        patientQueueRepository: FakePatientQueueRepository(),
        clinicManagementRepository: FakeClinicManagementRepository(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Clinic service unavailable'), findsOneWidget);
    expect(find.text('Sanjeevani Clinic'), findsNothing);

    repository.clinicsError = null;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(repository.clinicRequests, 2);
    expect(find.text('No clinics available'), findsOneWidget);
  });

  testWidgets('my queue supports confirmed leave and reports the empty state', (
    tester,
  ) async {
    final queueRepository = FakePatientQueueRepository(queues: [_queue()]);
    await tester.pumpWidget(
      MaterialApp(home: PatientMyQueueScreen(repository: queueRepository)),
    );
    await tester.pumpAndSettle();

    expect(find.text('A-012'), findsOneWidget);
    expect(find.text('Leave Queue'), findsOneWidget);
    await tester.tap(find.text('Leave Queue'));
    await tester.pumpAndSettle();
    expect(find.text('Leave this queue?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Leave queue'));
    await tester.pumpAndSettle();

    expect(queueRepository.leftQueues.map((queue) => queue.entryId), [
      'cccccccccccccccccccccccc',
    ]);
    expect(find.text('No queue updates today'), findsOneWidget);
  });

  testWidgets('my queue shows an API error and retries without fake data', (
    tester,
  ) async {
    final queueRepository = FakePatientQueueRepository()
      ..getError = const ApiFailure('Temporary backend error');
    await tester.pumpWidget(
      MaterialApp(home: PatientMyQueueScreen(repository: queueRepository)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Temporary backend error'), findsOneWidget);
    expect(find.text('No queue updates today'), findsNothing);

    queueRepository.getError = null;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(queueRepository.getCalls, 2);
    expect(find.text('No queue updates today'), findsOneWidget);
  });

  testWidgets('my queue displays the backend no-show status', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: PatientMyQueueScreen(
          repository: FakePatientQueueRepository(
            queues: [_queue(status: PatientQueueEntryStatus.noShow)],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('No-show'), findsOneWidget);
    expect(
      find.text('The clinic marked this visit as a no-show.'),
      findsOneWidget,
    );
  });
}

PatientActiveQueue _queue({
  PatientQueueEntryStatus status = PatientQueueEntryStatus.waiting,
}) => PatientActiveQueue(
  entryId: 'cccccccccccccccccccccccc',
  clinicId: 'aaaaaaaaaaaaaaaaaaaaaaaa',
  clinicName: 'Sanjeevani Clinic',
  clinicCity: 'Pune',
  doctorId: 'bbbbbbbbbbbbbbbbbbbbbbbb',
  doctorName: 'Dr. Mehta',
  doctorSpecialization: 'General Physician',
  tokenNumber: 12,
  displayToken: 'A-012',
  status: status,
  patientsAhead: 2,
  estimatedWaitMinutes: 20,
  sessionStatus: PatientQueueSessionStatus.active,
);

PatientClinic _clinic() => const PatientClinic(
  id: 'aaaaaaaaaaaaaaaaaaaaaaaa',
  name: 'Sanjeevani Clinic',
  city: 'Pune',
  averageConsultationTime: 10,
  doctors: [
    PatientDoctor(
      id: 'bbbbbbbbbbbbbbbbbbbbbbbb',
      name: 'Dr. Mehta',
      specialization: 'General Physician',
      averageConsultationTime: 10,
    ),
  ],
);
