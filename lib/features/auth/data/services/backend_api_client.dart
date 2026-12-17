import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../domain/errors/api_failure.dart';
import '../../domain/services/auth_service.dart';

class BackendApiClient {
  BackendApiClient({
    required String baseUrl,
    required this.authService,
    http.Client? httpClient,
    this.timeout = const Duration(seconds: 15),
  }) : _baseUri = Uri.parse(baseUrl),
       _httpClient = httpClient ?? http.Client(),
       _ownsClient = httpClient == null;

  final Uri _baseUri;
  final AuthService authService;
  final http.Client _httpClient;
  final bool _ownsClient;
  final Duration timeout;

  Future<Map<String, Object?>> getJson(String path) =>
      _request(method: 'GET', path: path);

  Future<Map<String, Object?>> postJson(
    String path, {
    required Map<String, Object?> body,
  }) => _request(method: 'POST', path: path, body: body);

  Future<Map<String, Object?>> putJson(
    String path, {
    required Map<String, Object?> body,
  }) => _request(method: 'PUT', path: path, body: body);

  Future<Map<String, Object?>> patchJson(
    String path, {
    required Map<String, Object?> body,
  }) => _request(method: 'PATCH', path: path, body: body);

  Future<Map<String, Object?>> deleteJson(String path) =>
      _request(method: 'DELETE', path: path);

  Future<Map<String, Object?>> _request({
    required String method,
    required String path,
    Map<String, Object?>? body,
  }) async {
    final uri = _baseUri.resolve(path);

    for (var attempt = 0; attempt < 2; attempt++) {
      final token = await authService.getIdToken(forceRefresh: attempt == 1);
      final request = http.Request(method, uri)
        ..headers['Accept'] = 'application/json'
        ..headers['Authorization'] = 'Bearer $token';
      if (body != null) {
        request.headers['Content-Type'] = 'application/json';
        request.body = jsonEncode(body);
      }

      final http.Response response;
      try {
        final streamedResponse = await _httpClient
            .send(request)
            .timeout(timeout);
        response = await http.Response.fromStream(
          streamedResponse,
        ).timeout(timeout);
      } on http.ClientException {
        throw const ApiFailure(
          'Could not reach the server. Check your connection and try again.',
        );
      } on TimeoutException {
        throw const ApiFailure(
          'The server took too long to respond. Please try again.',
        );
      }

      if (response.statusCode == 401 && attempt == 0) {
        continue;
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw _failureFromResponse(response);
      }

      try {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          return decoded;
        }
      } on FormatException {
        throw const ApiFailure('The server returned an invalid response.');
      }
      throw const ApiFailure('The server returned an invalid response.');
    }

    throw const ApiFailure(
      'Your session could not be verified. Please sign in again.',
      statusCode: 401,
    );
  }

  ApiFailure _failureFromResponse(http.Response response) {
    final decoded = _decodeErrorBody(response.body);
    if (decoded != null) {
      return ApiFailure(decoded, statusCode: response.statusCode);
    }

    final message = switch (response.statusCode) {
      400 => 'The request data could not be accepted.',
      401 => 'Your session could not be verified. Please sign in again.',
      403 => 'You are not allowed to perform this action.',
      404 => 'The requested resource was not found.',
      409 => 'The request conflicts with the current resource state.',
      503 => 'The service is temporarily unavailable.',
      _ => 'The server could not complete the request.',
    };
    return ApiFailure(message, statusCode: response.statusCode);
  }

  String? _decodeErrorBody(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic> && decoded['message'] is String) {
        return decoded['message'] as String;
      }
    } on FormatException {
      return null;
    }
    return null;
  }

  void close() {
    if (_ownsClient) {
      _httpClient.close();
    }
  }
}
