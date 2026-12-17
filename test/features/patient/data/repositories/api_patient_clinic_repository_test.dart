import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nexly/features/auth/data/services/backend_api_client.dart';
import 'package:nexly/features/auth/domain/errors/api_failure.dart';
import 'package:nexly/features/patient/data/repositories/api_patient_clinic_repository.dart';
import 'package:nexly/features/patient/domain/entities/patient_active_queue.dart';
import 'package:nexly/features/patient/domain/entities/patient_clinic.dart';

import '../../../../helpers/fake_auth_service.dart';

void main() {
  late FakeAuthService authService;

  setUp(() {
    authService = FakeAuthService();
  });

  tearDown(() async {
    await authService.dispose();
  });

  test('loads real clinic and doctor fields from supported routes', () async {
    final requestPaths = <String>[];
    final httpClient = MockClient((request) async {
      requestPaths.add(request.url.path);
      if (request.url.path == '/clinics') {
        return http.Response(
          jsonEncode({
            'success': true,
            'clinics': [
              {
                '_id': 'aaaaaaaaaaaaaaaaaaaaaaaa',
                'name': 'Sanjeevani Clinic',
                'city': 'Pune',
                'averageConsultationTime': 10,
              },
            ],
          }),
          200,
        );
      }
      if (request.url.path == '/clinics/aaaaaaaaaaaaaaaaaaaaaaaa/doctors') {
        return http.Response(
          jsonEncode({
            'success': true,
            'doctors': [
              {
                '_id': 'bbbbbbbbbbbbbbbbbbbbbbbb',
                'name': 'Dr. Mehta',
                'specialization': 'General Physician',
                'averageConsultationTime': 12,
              },
            ],
          }),
          200,
        );
      }
      fail('Unexpected API route ${request.url.path}');
    });
    final repository = ApiPatientClinicRepository(
      BackendApiClient(
        baseUrl: 'https://api.example.test',
        authService: authService,
        httpClient: httpClient,
      ),
    );
    addTearDown(httpClient.close);

    final clinics = await repository.getClinics();

    expect(requestPaths, [
      '/clinics',
      '/clinics/aaaaaaaaaaaaaaaaaaaaaaaa/doctors',
    ]);
    expect(clinics, hasLength(1));
    expect(clinics.single.name, 'Sanjeevani Clinic');
    expect(clinics.single.city, 'Pune');
    expect(clinics.single.doctors.single.name, 'Dr. Mehta');
    expect(clinics.single.doctors.single.specialization, 'General Physician');
    expect(clinics.single.doctors.single.averageConsultationTime, 12);
  });

  test('parses the public queue status response', () async {
    final httpClient = MockClient(
      (_) async => http.Response(
        jsonEncode({
          'success': true,
          'queue': {
            'sessionDate': '2026-12-17',
            'status': 'active',
            'currentServingToken': {
              'tokenNumber': 2,
              'displayToken': 'A-002',
            },
            'nextWaitingToken': {
              'tokenNumber': 3,
              'displayToken': 'A-003',
            },
            'patientsWaiting': 4,
            'patientsServed': 1,
            'tokensIssued': 6,
            'estimatedWaitMinutes': 12,
          },
        }),
        200,
      ),
    );
    final repository = ApiPatientClinicRepository(
      BackendApiClient(
        baseUrl: 'https://api.example.test',
        authService: authService,
        httpClient: httpClient,
      ),
    );
    addTearDown(httpClient.close);

    final status = await repository.getQueueStatus(_clinic(), _doctor());

    expect(status?.status, PatientQueueSessionStatus.active);
    expect(status?.patientsWaiting, 4);
    expect(status?.currentServingToken, 'A-002');
    expect(status?.nextWaitingToken, 'A-003');
    expect(status?.estimatedWaitMinutes, 12);
  });

  test('represents a missing queue session without fabricating a status', () async {
    final httpClient = MockClient(
      (_) async => http.Response(
        jsonEncode({'success': false, 'message': 'Queue resource not found'}),
        404,
      ),
    );
    final repository = ApiPatientClinicRepository(
      BackendApiClient(
        baseUrl: 'https://api.example.test',
        authService: authService,
        httpClient: httpClient,
      ),
    );
    addTearDown(httpClient.close);

    expect(await repository.getQueueStatus(_clinic(), _doctor()), isNull);
  });

  test('joins using the existing endpoint and returns its real token', () async {
    http.Request? sentRequest;
    final httpClient = MockClient((request) async {
      sentRequest = request;
      return http.Response(
        jsonEncode({
          'success': true,
          'entry': {
            'tokenNumber': 11,
            'displayToken': 'A-011',
            'status': 'waiting',
            'patientsAhead': 2,
            'estimatedWaitMinutes': 24,
          },
        }),
        201,
      );
    });
    final repository = ApiPatientClinicRepository(
      BackendApiClient(
        baseUrl: 'https://api.example.test',
        authService: authService,
        httpClient: httpClient,
      ),
    );
    addTearDown(httpClient.close);

    expect(await repository.joinQueue(_clinic(), _doctor()), 'A-011');
    expect(sentRequest?.method, 'POST');
    expect(
      sentRequest?.url.path,
      '/clinics/aaaaaaaaaaaaaaaaaaaaaaaa/doctors/bbbbbbbbbbbbbbbbbbbbbbbb/queue/join',
    );
    expect(sentRequest?.body, '{}');
  });

  test('surfaces backend errors instead of showing sample clinics', () async {
    final httpClient = MockClient(
      (_) async => http.Response(
        jsonEncode({'success': false, 'message': 'Service unavailable'}),
        503,
      ),
    );
    final repository = ApiPatientClinicRepository(
      BackendApiClient(
        baseUrl: 'https://api.example.test',
        authService: authService,
        httpClient: httpClient,
      ),
    );
    addTearDown(httpClient.close);

    await expectLater(repository.getClinics(), throwsA(isA<ApiFailure>()));
  });
}

PatientClinic _clinic() => const PatientClinic(
  id: 'aaaaaaaaaaaaaaaaaaaaaaaa',
  name: 'Sanjeevani Clinic',
  city: 'Pune',
  averageConsultationTime: 10,
  doctors: [],
);

PatientDoctor _doctor() => const PatientDoctor(
  id: 'bbbbbbbbbbbbbbbbbbbbbbbb',
  name: 'Dr. Mehta',
  specialization: 'General Physician',
  averageConsultationTime: 10,
);
