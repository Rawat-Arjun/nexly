import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nexly/features/auth/data/services/api_user_profile_repository.dart';
import 'package:nexly/features/auth/data/services/backend_api_client.dart';
import 'package:nexly/features/auth/domain/entities/user_profile.dart';
import 'package:nexly/features/auth/domain/errors/api_failure.dart';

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
    'retries one unauthorized response with a refreshed Firebase token',
    () async {
      final authorizationHeaders = <String?>[];
      var requestCount = 0;
      final httpClient = MockClient((request) async {
        requestCount++;
        expect(request.method, 'GET');
        expect(request.url.path, '/users/me');
        authorizationHeaders.add(request.headers['Authorization']);
        if (requestCount == 1) {
          return http.Response(
            jsonEncode({'success': false, 'message': 'Unauthorized'}),
            401,
          );
        }
        return http.Response(jsonEncode({'success': true}), 200);
      });
      final apiClient = BackendApiClient(
        baseUrl: 'https://api.example.test',
        authService: authService,
        httpClient: httpClient,
      );
      addTearDown(httpClient.close);

      await apiClient.getJson('/users/me');

      expect(requestCount, 2);
      expect(authorizationHeaders, [
        'Bearer test-token',
        'Bearer refreshed-test-token',
      ]);
      expect(authService.tokenRefreshRequests, [false, true]);
    },
  );

  test('maps backend validation failures to a typed API error', () async {
    final httpClient = MockClient(
      (_) async => http.Response(
        jsonEncode({'success': false, 'message': 'Invalid request data'}),
        400,
      ),
    );
    final apiClient = BackendApiClient(
      baseUrl: 'https://api.example.test',
      authService: authService,
      httpClient: httpClient,
    );
    addTearDown(httpClient.close);

    await expectLater(
      apiClient.getJson('/users/me'),
      throwsA(
        isA<ApiFailure>()
            .having((error) => error.statusCode, 'statusCode', 400)
            .having(
              (error) => error.message,
              'message',
              'The profile details could not be accepted.',
            ),
      ),
    );
  });

  test('turns transport failures into a user-facing API error', () async {
    final httpClient = MockClient(
      (_) async => throw http.ClientException('offline'),
    );
    final apiClient = BackendApiClient(
      baseUrl: 'https://api.example.test',
      authService: authService,
      httpClient: httpClient,
    );
    addTearDown(httpClient.close);

    await expectLater(
      apiClient.getJson('/users/me'),
      throwsA(
        isA<ApiFailure>().having(
          (error) => error.message,
          'message',
          'Could not reach the server. Check your connection and try again.',
        ),
      ),
    );
  });

  test(
    'POSTs only allowed registration fields and parses the profile',
    () async {
      final httpClient = MockClient((request) async {
        if (request.method == 'POST') {
          expect(request.url.path, '/users/me');
          expect(jsonDecode(request.body), {
            'name': 'Asha Patel',
            'requestedRole': 'clinic_owner',
          });
          return http.Response(
            jsonEncode({
              'success': true,
              'user': {
                'name': 'Asha Patel',
                'email': null,
                'phone': null,
                'role': 'patient',
                'clinicOwnerApprovalStatus': 'pending',
              },
            }),
            201,
          );
        }
        fail('Unexpected HTTP method ${request.method}');
      });
      final apiClient = BackendApiClient(
        baseUrl: 'https://api.example.test',
        authService: authService,
        httpClient: httpClient,
      );
      final repository = ApiUserProfileRepository(apiClient);
      addTearDown(httpClient.close);

      final profile = await repository.createMyProfile(
        const UserProfileRegistration(
          name: 'Asha Patel',
          requestedRole: RequestedUserRole.clinicOwner,
        ),
      );

      expect(profile.role, UserRole.patient);
      expect(
        profile.clinicOwnerApprovalStatus,
        ClinicOwnerApprovalStatus.pending,
      );
    },
  );
}
