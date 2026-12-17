import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nexly/features/auth/data/services/backend_api_client.dart';
import 'package:nexly/features/auth/domain/errors/api_failure.dart';
import 'package:nexly/features/patient/data/repositories/api_patient_queue_repository.dart';
import 'package:nexly/features/patient/domain/entities/patient_active_queue.dart';

import '../../../../helpers/fake_auth_service.dart';

void main() {
  late FakeAuthService authService;

  setUp(() {
    authService = FakeAuthService();
  });

  tearDown(() async {
    await authService.dispose();
  });

  test(
    'discovers active entries through supported clinic and queue routes',
    () async {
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
                  'averageConsultationTime': 10,
                },
              ],
            }),
            200,
          );
        }
        if (request.url.path ==
            '/clinics/aaaaaaaaaaaaaaaaaaaaaaaa/doctors/bbbbbbbbbbbbbbbbbbbbbbbb/queue/my-entry') {
          return http.Response(
            jsonEncode({
              'success': true,
              'entry': {
                'id': 'cccccccccccccccccccccccc',
                'tokenNumber': 12,
                'displayToken': 'A-012',
                'status': 'waiting',
                'patientsAhead': 2,
                'estimatedWaitMinutes': 20,
                'sessionStatus': 'active',
              },
            }),
            200,
          );
        }
        fail('Unexpected API route ${request.url.path}');
      });
      final repository = ApiPatientQueueRepository(
        BackendApiClient(
          baseUrl: 'https://api.example.test',
          authService: authService,
          httpClient: httpClient,
        ),
      );
      addTearDown(httpClient.close);

      final queues = await repository.getActiveQueues();

      expect(requestPaths, [
        '/clinics',
        '/clinics/aaaaaaaaaaaaaaaaaaaaaaaa/doctors',
        '/clinics/aaaaaaaaaaaaaaaaaaaaaaaa/doctors/bbbbbbbbbbbbbbbbbbbbbbbb/queue/my-entry',
      ]);
      expect(queues, hasLength(1));
      expect(queues.single.clinicName, 'Sanjeevani Clinic');
      expect(queues.single.doctorName, 'Dr. Mehta');
      expect(queues.single.displayToken, 'A-012');
      expect(queues.single.patientsAhead, 2);
      expect(queues.single.estimatedWaitMinutes, 20);
      expect(queues.single.status, PatientQueueEntryStatus.waiting);
    },
  );

  test('treats the backend my-entry 404 as no active queue', () async {
    final httpClient = MockClient((request) async {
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
              },
            ],
          }),
          200,
        );
      }
      if (request.url.path ==
          '/clinics/aaaaaaaaaaaaaaaaaaaaaaaa/doctors/bbbbbbbbbbbbbbbbbbbbbbbb/queue/my-entry') {
        return http.Response(
          jsonEncode({'success': false, 'message': 'No active queue entry'}),
          404,
        );
      }
      fail('Unexpected API route ${request.url.path}');
    });
    final repository = ApiPatientQueueRepository(
      BackendApiClient(
        baseUrl: 'https://api.example.test',
        authService: authService,
        httpClient: httpClient,
      ),
    );
    addTearDown(httpClient.close);

    expect(await repository.getActiveQueues(), isEmpty);
  });

  test('shows a real terminal queue status returned by the backend', () async {
    final httpClient = MockClient((request) async {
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
              },
            ],
          }),
          200,
        );
      }
      if (request.url.path.endsWith('/queue/my-entry')) {
        return http.Response(
          jsonEncode({
            'success': true,
            'entry': {
              'id': 'cccccccccccccccccccccccc',
              'tokenNumber': 12,
              'displayToken': 'A-012',
              'status': 'no_show',
              'patientsAhead': 0,
              'estimatedWaitMinutes': null,
              'sessionStatus': 'completed',
            },
          }),
          200,
        );
      }
      fail('Unexpected API route ${request.url.path}');
    });
    final repository = ApiPatientQueueRepository(
      BackendApiClient(
        baseUrl: 'https://api.example.test',
        authService: authService,
        httpClient: httpClient,
      ),
    );
    addTearDown(httpClient.close);

    final queues = await repository.getActiveQueues();

    expect(queues.single.status, PatientQueueEntryStatus.noShow);
    expect(queues.single.displayToken, 'A-012');
  });

  test('uses the supported leave route', () async {
    http.Request? sentRequest;
    final httpClient = MockClient((request) async {
      sentRequest = request;
      return http.Response(
        jsonEncode({'success': true, 'message': 'Queue entry cancelled'}),
        200,
      );
    });
    final repository = ApiPatientQueueRepository(
      BackendApiClient(
        baseUrl: 'https://api.example.test',
        authService: authService,
        httpClient: httpClient,
      ),
    );
    addTearDown(httpClient.close);

    await repository.leaveQueue(_queue());

    expect(sentRequest?.method, 'POST');
    expect(
      sentRequest?.url.path,
      '/clinics/aaaaaaaaaaaaaaaaaaaaaaaa/doctors/bbbbbbbbbbbbbbbbbbbbbbbb/queue/leave',
    );
    expect(sentRequest?.body, '{}');
  });

  test(
    'does not replace clinic API errors with an empty queue result',
    () async {
      final httpClient = MockClient(
        (_) async => http.Response(
          jsonEncode({'success': false, 'message': 'Internal server error'}),
          500,
        ),
      );
      final repository = ApiPatientQueueRepository(
        BackendApiClient(
          baseUrl: 'https://api.example.test',
          authService: authService,
          httpClient: httpClient,
        ),
      );
      addTearDown(httpClient.close);

      await expectLater(
        repository.getActiveQueues(),
        throwsA(isA<ApiFailure>()),
      );
    },
  );
}

PatientActiveQueue _queue() => const PatientActiveQueue(
  entryId: 'cccccccccccccccccccccccc',
  clinicId: 'aaaaaaaaaaaaaaaaaaaaaaaa',
  clinicName: 'Sanjeevani Clinic',
  clinicCity: 'Pune',
  doctorId: 'bbbbbbbbbbbbbbbbbbbbbbbb',
  doctorName: 'Dr. Mehta',
  doctorSpecialization: 'General Physician',
  tokenNumber: 12,
  displayToken: 'A-012',
  status: PatientQueueEntryStatus.waiting,
  patientsAhead: 2,
  estimatedWaitMinutes: 20,
  sessionStatus: PatientQueueSessionStatus.active,
);
