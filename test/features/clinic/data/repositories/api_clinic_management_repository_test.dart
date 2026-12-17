import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nexly/features/auth/data/services/backend_api_client.dart';
import 'package:nexly/features/auth/domain/errors/api_failure.dart';
import 'package:nexly/features/clinic/data/repositories/api_clinic_management_repository.dart';
import 'package:nexly/features/clinic/domain/entities/clinic_owner_clinic.dart';

import '../../../../helpers/fake_auth_service.dart';

void main() {
  late FakeAuthService authService;

  setUp(() {
    authService = FakeAuthService();
  });

  tearDown(() async {
    await authService.dispose();
  });

  test('loads clinics only through the authenticated owner lookup', () async {
    final requestPaths = <String>[];
    final httpClient = MockClient((request) async {
      requestPaths.add(request.url.path);
      expect(request.method, 'GET');
      expect(request.headers['Authorization'], 'Bearer test-token');
      return http.Response(
        jsonEncode({
          'success': true,
          'clinics': [
            {
              '_id': 'aaaaaaaaaaaaaaaaaaaaaaaa',
              'name': 'Owner Clinic',
              'city': 'Portland',
              'averageConsultationTime': 15,
              'isActive': true,
            },
          ],
        }),
        200,
      );
    });
    final repository = ApiClinicManagementRepository(
      BackendApiClient(
        baseUrl: 'https://api.example.test',
        authService: authService,
        httpClient: httpClient,
      ),
    );
    addTearDown(httpClient.close);

    final clinics = await repository.getOwnedClinics();

    expect(requestPaths, ['/clinics/mine']);
    expect(clinics.single.id, 'aaaaaaaaaaaaaaaaaaaaaaaa');
    expect(clinics.single.name, 'Owner Clinic');
    expect(clinics.single.isActive, isTrue);
  });

  test('creates doctors and changes availability through owner APIs', () async {
    final requests = <http.Request>[];
    final httpClient = MockClient((request) async {
      requests.add(request);
      if (request.method == 'POST') {
        return http.Response(
          jsonEncode({
            'success': true,
            'doctor': {
              '_id': 'bbbbbbbbbbbbbbbbbbbbbbbb',
              'clinicId': 'aaaaaaaaaaaaaaaaaaaaaaaa',
              'name': 'Dr. Rowan Lee',
              'specialization': 'Cardiology',
              'averageConsultationTime': 20,
              'isActive': true,
            },
          }),
          201,
        );
      }
      return http.Response(
        jsonEncode({'success': true, 'message': 'Doctor availability updated'}),
        200,
      );
    });
    final repository = ApiClinicManagementRepository(
      BackendApiClient(
        baseUrl: 'https://api.example.test',
        authService: authService,
        httpClient: httpClient,
      ),
    );
    addTearDown(httpClient.close);

    final doctor = await repository.createDoctor(
      clinicId: 'aaaaaaaaaaaaaaaaaaaaaaaa',
      name: ' Dr. Rowan Lee ',
      specialization: ' Cardiology ',
      averageConsultationTime: 20,
    );
    await repository.setDoctorAvailability(
      clinicId: 'aaaaaaaaaaaaaaaaaaaaaaaa',
      doctor: doctor,
      isActive: false,
    );

    expect(doctor.name, 'Dr. Rowan Lee');
    expect(doctor.isActive, isTrue);
    expect(requests.map((request) => '${request.method} ${request.url.path}'), [
      'POST /clinics/aaaaaaaaaaaaaaaaaaaaaaaa/doctors',
      'PATCH /clinics/aaaaaaaaaaaaaaaaaaaaaaaa/doctors/'
          'bbbbbbbbbbbbbbbbbbbbbbbb/availability',
    ]);
    expect(jsonDecode(requests.first.body), {
      'name': 'Dr. Rowan Lee',
      'specialization': 'Cardiology',
      'averageConsultationTime': 20,
    });
    expect(jsonDecode(requests.last.body), {'isActive': false});
  });

  test(
    'uses supported queue board and emergency-priority operations',
    () async {
      final requests = <http.Request>[];
      final httpClient = MockClient((request) async {
        requests.add(request);
        if (request.url.path.endsWith('/queue/board')) {
          return http.Response(
            jsonEncode({
              'success': true,
              'board': {
                'session': {
                  'id': 'dddddddddddddddddddddddd',
                  'sessionDate': '2026-12-17',
                  'status': 'active',
                  'currentServingEntryId': null,
                },
                'entries': [
                  {
                    'id': 'eeeeeeeeeeeeeeeeeeeeeeee',
                    'tokenNumber': 7,
                    'displayToken': 'A-007',
                    'priority': 'normal',
                    'status': 'waiting',
                    'joinedAt': '2026-12-17T09:30:00.000Z',
                  },
                ],
                'patientsWaiting': 1,
                'patientsServed': 2,
                'tokensIssued': 3,
              },
            }),
            200,
          );
        }
        if (request.url.path.endsWith('/queue/call-next')) {
          return http.Response(
            jsonEncode({
              'success': true,
              'entry': {
                'id': 'eeeeeeeeeeeeeeeeeeeeeeee',
                'displayToken': 'A-007',
              },
            }),
            200,
          );
        }
        return http.Response(jsonEncode({'success': true}), 200);
      });
      final repository = ApiClinicManagementRepository(
        BackendApiClient(
          baseUrl: 'https://api.example.test',
          authService: authService,
          httpClient: httpClient,
        ),
      );
      addTearDown(httpClient.close);
      const clinic = ClinicOwnerClinic(
        id: 'aaaaaaaaaaaaaaaaaaaaaaaa',
        name: 'Owner Clinic',
        city: 'Portland',
        averageConsultationTime: 15,
        isActive: true,
      );
      const doctor = ClinicDoctor(
        id: 'bbbbbbbbbbbbbbbbbbbbbbbb',
        name: 'Dr. Rowan Lee',
        specialization: 'Cardiology',
        averageConsultationTime: 20,
        isActive: true,
      );

      final board = await repository.getQueueBoard(
        clinicId: clinic.id,
        doctor: doctor,
      );
      expect(board.sessionStatus, ClinicQueueSessionStatus.active);
      expect(board.patientsWaiting, 1);
      expect(board.entries.single.displayToken, 'A-007');

      expect(
        await repository.callNext(clinicId: clinic.id, doctor: doctor),
        'A-007',
      );
      await repository.markEmergency(
        clinicId: clinic.id,
        doctor: doctor,
        entry: board.entries.single,
      );

      expect(
        requests.map((request) => '${request.method} ${request.url.path}'),
        [
          'GET /clinics/${clinic.id}/doctors/${doctor.id}/queue/board',
          'POST /clinics/${clinic.id}/doctors/${doctor.id}/queue/call-next',
          'PATCH /clinics/${clinic.id}/doctors/${doctor.id}/queue/'
              '${board.entries.single.id}/priority',
        ],
      );
      expect(jsonDecode(requests.last.body), isEmpty);
    },
  );

  test('preserves authenticated backend authorization errors', () async {
    final httpClient = MockClient(
      (_) async => http.Response(
        jsonEncode({
          'success': false,
          'message': 'You are not allowed to perform this action.',
        }),
        403,
      ),
    );
    final repository = ApiClinicManagementRepository(
      BackendApiClient(
        baseUrl: 'https://api.example.test',
        authService: authService,
        httpClient: httpClient,
      ),
    );
    addTearDown(httpClient.close);

    await expectLater(
      repository.getOwnedClinics(),
      throwsA(
        isA<ApiFailure>()
            .having((failure) => failure.statusCode, 'statusCode', 403)
            .having(
              (failure) => failure.message,
              'message',
              'You are not allowed to perform this action.',
            ),
      ),
    );
  });
}
