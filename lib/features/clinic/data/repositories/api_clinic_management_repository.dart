import '../../../auth/data/services/backend_api_client.dart';
import '../../../auth/domain/errors/api_failure.dart';
import '../../domain/entities/clinic_owner_clinic.dart';
import '../../domain/repositories/clinic_management_repository.dart';

class ApiClinicManagementRepository implements ClinicManagementRepository {
  const ApiClinicManagementRepository(this._apiClient);

  final BackendApiClient _apiClient;

  @override
  Future<List<ClinicOwnerClinic>> getOwnedClinics() async {
    final response = await _apiClient.getJson('/clinics/mine');
    final clinics = _items(
      response,
      'clinics',
    ).map(_clinicFromJson).toList(growable: false);
    return List.unmodifiable(clinics);
  }

  @override
  Future<ClinicOwnerClinic> createClinic({
    required String name,
    required String city,
    required num averageConsultationTime,
  }) async {
    final response = await _apiClient.postJson(
      '/clinics',
      body: {
        'name': name.trim(),
        'city': city.trim(),
        'averageConsultationTime': averageConsultationTime,
      },
    );
    _requireSuccess(response);
    final String clinicId;
    try {
      clinicId = _requiredString(response, 'clinicId');
    } on FormatException {
      throw const ApiFailure('The server returned invalid clinic data.');
    }
    return _loadClinic(clinicId);
  }

  @override
  Future<ClinicOwnerClinic> updateClinic({
    required ClinicOwnerClinic clinic,
    required String name,
    required String city,
    required num averageConsultationTime,
  }) async {
    final response = await _apiClient.putJson(
      '/clinics/${clinic.id}',
      body: {
        'name': name.trim(),
        'city': city.trim(),
        'averageConsultationTime': averageConsultationTime,
      },
    );
    _requireSuccess(response);
    return _loadClinic(clinic.id);
  }

  Future<ClinicOwnerClinic> _loadClinic(String id) async {
    final clinics = await getOwnedClinics();
    for (final clinic in clinics) {
      if (clinic.id == id) {
        return clinic;
      }
    }
    throw const ApiFailure(
      'The clinic was saved, but could not be reloaded for this account.',
    );
  }

  @override
  Future<List<ClinicDoctor>> getDoctors(String clinicId) async {
    final response = await _apiClient.getJson(
      '/clinics/$clinicId/manage/doctors',
    );
    final doctors = _items(
      response,
      'doctors',
    ).map(_doctorFromJson).toList(growable: false);
    return List.unmodifiable(doctors);
  }

  @override
  Future<ClinicDoctor> createDoctor({
    required String clinicId,
    required String name,
    required String specialization,
    required num averageConsultationTime,
  }) async {
    final response = await _apiClient.postJson(
      '/clinics/$clinicId/doctors',
      body: {
        'name': name.trim(),
        'specialization': specialization.trim(),
        'averageConsultationTime': averageConsultationTime,
      },
    );
    final doctor = response['doctor'];
    if (response['success'] != true || doctor is! Map<String, dynamic>) {
      throw const ApiFailure('The server returned invalid doctor data.');
    }
    try {
      return _doctorFromJson(doctor);
    } on FormatException {
      throw const ApiFailure('The server returned invalid doctor data.');
    }
  }

  @override
  Future<void> updateDoctor({
    required String clinicId,
    required ClinicDoctor doctor,
    required String name,
    required String specialization,
    required num averageConsultationTime,
  }) async {
    final response = await _apiClient.putJson(
      '/clinics/$clinicId/doctors/${doctor.id}',
      body: {
        'name': name.trim(),
        'specialization': specialization.trim(),
        'averageConsultationTime': averageConsultationTime,
      },
    );
    _requireSuccess(response);
  }

  @override
  Future<void> setDoctorAvailability({
    required String clinicId,
    required ClinicDoctor doctor,
    required bool isActive,
  }) async {
    final response = await _apiClient.patchJson(
      '/clinics/$clinicId/doctors/${doctor.id}/availability',
      body: {'isActive': isActive},
    );
    _requireSuccess(response);
  }

  @override
  Future<ClinicQueueBoard> getQueueBoard({
    required String clinicId,
    required ClinicDoctor doctor,
  }) async {
    final response = await _apiClient.getJson(
      _queuePath(clinicId, doctor.id, 'board'),
    );
    final board = response['board'];
    if (response['success'] != true || board is! Map<String, dynamic>) {
      throw const ApiFailure('The server returned invalid queue data.');
    }
    try {
      final sessionValue = board['session'];
      final session = sessionValue == null
          ? null
          : _requiredMap(sessionValue, 'session');
      return ClinicQueueBoard(
        sessionId: session == null ? null : _requiredString(session, 'id'),
        sessionDate: session == null
            ? null
            : _requiredString(session, 'sessionDate'),
        sessionStatus: session == null
            ? null
            : _sessionStatus(session['status']),
        currentServingEntryId: session == null
            ? null
            : _optionalString(session, 'currentServingEntryId'),
        entries: _objectList(
          board['entries'],
        ).map(_queueEntryFromJson).toList(),
        patientsServed: _requiredInt(board, 'patientsServed'),
        tokensIssued: _requiredInt(board, 'tokensIssued'),
      );
    } on FormatException {
      throw const ApiFailure('The server returned invalid queue data.');
    }
  }

  @override
  Future<void> createTodaySession({
    required String clinicId,
    required ClinicDoctor doctor,
  }) => _queueAction(clinicId, doctor.id, 'session', method: 'POST');

  @override
  Future<void> pauseQueue({
    required String clinicId,
    required ClinicDoctor doctor,
  }) => _queueAction(clinicId, doctor.id, 'session/pause', method: 'POST');

  @override
  Future<void> resumeQueue({
    required String clinicId,
    required ClinicDoctor doctor,
  }) => _queueAction(clinicId, doctor.id, 'session/resume', method: 'POST');

  @override
  Future<void> completeQueue({
    required String clinicId,
    required ClinicDoctor doctor,
  }) => _queueAction(clinicId, doctor.id, 'session/complete', method: 'POST');

  @override
  Future<String?> callNext({
    required String clinicId,
    required ClinicDoctor doctor,
  }) async {
    final response = await _apiClient.postJson(
      _queuePath(clinicId, doctor.id, 'call-next'),
      body: const {},
    );
    final entry = response['entry'];
    if (response['success'] != true) {
      throw const ApiFailure('The next patient could not be called.');
    }
    if (entry == null) {
      return null;
    }
    if (entry is! Map<String, dynamic>) {
      throw const ApiFailure('The server returned invalid queue data.');
    }
    try {
      return _requiredString(entry, 'displayToken');
    } on FormatException {
      throw const ApiFailure('The server returned invalid queue data.');
    }
  }

  @override
  Future<void> markServed({
    required String clinicId,
    required ClinicDoctor doctor,
    required ClinicQueueEntry entry,
  }) => _queueAction(clinicId, doctor.id, '${entry.id}/served', method: 'POST');

  @override
  Future<void> markNoShow({
    required String clinicId,
    required ClinicDoctor doctor,
    required ClinicQueueEntry entry,
  }) =>
      _queueAction(clinicId, doctor.id, '${entry.id}/no-show', method: 'POST');

  @override
  Future<void> markEmergency({
    required String clinicId,
    required ClinicDoctor doctor,
    required ClinicQueueEntry entry,
  }) => _queueAction(
    clinicId,
    doctor.id,
    '${entry.id}/priority',
    method: 'PATCH',
  );

  Future<void> _queueAction(
    String clinicId,
    String doctorId,
    String action, {
    required String method,
  }) async {
    final path = _queuePath(clinicId, doctorId, action);
    final response = switch (method) {
      'POST' => await _apiClient.postJson(path, body: const {}),
      'PATCH' => await _apiClient.patchJson(path, body: const {}),
      _ => throw ArgumentError.value(method, 'method'),
    };
    _requireSuccess(response);
  }

  static String _queuePath(String clinicId, String doctorId, String action) =>
      '/clinics/$clinicId/doctors/$doctorId/queue/$action';

  static void _requireSuccess(Map<String, Object?> response) {
    if (response['success'] != true) {
      final message = response['message'];
      throw ApiFailure(
        message is String
            ? message
            : 'The server could not complete the request.',
      );
    }
  }

  static List<Map<String, dynamic>> _items(
    Map<String, Object?> response,
    String key,
  ) {
    if (response['success'] != true) {
      throw const ApiFailure('The server returned an invalid response.');
    }
    return _objectList(response[key]);
  }

  static List<Map<String, dynamic>> _objectList(Object? value) {
    if (value is! List) {
      throw const ApiFailure('The server returned an invalid response.');
    }
    return value.map((item) {
      if (item is! Map<String, dynamic>) {
        throw const ApiFailure('The server returned an invalid response.');
      }
      return item;
    }).toList();
  }

  static ClinicOwnerClinic _clinicFromJson(Map<String, dynamic> json) {
    try {
      return ClinicOwnerClinic(
        id: _requiredObjectId(json, '_id'),
        name: _requiredString(json, 'name'),
        city: _requiredString(json, 'city'),
        averageConsultationTime: _requiredNumber(
          json,
          'averageConsultationTime',
        ),
        isActive: _requiredBool(json, 'isActive'),
      );
    } on FormatException {
      throw const ApiFailure('The server returned invalid clinic data.');
    }
  }

  static ClinicDoctor _doctorFromJson(Map<String, dynamic> json) {
    try {
      return ClinicDoctor(
        id: _requiredObjectId(json, '_id'),
        name: _requiredString(json, 'name'),
        specialization: _requiredString(json, 'specialization'),
        averageConsultationTime: _requiredNumber(
          json,
          'averageConsultationTime',
        ),
        isActive: _requiredBool(json, 'isActive'),
      );
    } on FormatException {
      throw const ApiFailure('The server returned invalid doctor data.');
    }
  }

  static ClinicQueueEntry _queueEntryFromJson(Map<String, dynamic> json) {
    final joinedAt = DateTime.tryParse(_requiredString(json, 'joinedAt'));
    if (joinedAt == null) {
      throw const FormatException('Queue entry timestamp is invalid.');
    }
    return ClinicQueueEntry(
      id: _requiredObjectId(json, 'id'),
      tokenNumber: _requiredInt(json, 'tokenNumber'),
      displayToken: _requiredString(json, 'displayToken'),
      priority: switch (json['priority']) {
        'normal' => ClinicQueuePriority.normal,
        'emergency' => ClinicQueuePriority.emergency,
        _ => throw const FormatException('Queue priority is invalid.'),
      },
      status: switch (json['status']) {
        'waiting' => ClinicQueueEntryStatus.waiting,
        'serving' => ClinicQueueEntryStatus.serving,
        _ => throw const FormatException('Queue entry status is invalid.'),
      },
      joinedAt: joinedAt,
    );
  }

  static Map<String, dynamic> _requiredMap(Object? value, String key) {
    if (value is! Map<String, dynamic>) {
      throw FormatException('Invalid $key.');
    }
    return value;
  }

  static String _requiredObjectId(Map<String, dynamic> json, String key) {
    final value = _requiredString(json, key);
    if (!RegExp(r'^[0-9a-fA-F]{24}$').hasMatch(value)) {
      throw FormatException('Invalid $key.');
    }
    return value;
  }

  static String _requiredString(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is! String || value.trim().isEmpty) {
      throw FormatException('Missing $key.');
    }
    return value;
  }

  static String? _optionalString(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value != null && value is! String) {
      throw FormatException('Invalid $key.');
    }
    return value as String?;
  }

  static num _requiredNumber(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is! num) {
      throw FormatException('Invalid $key.');
    }
    return value;
  }

  static int _requiredInt(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is! int) {
      throw FormatException('Invalid $key.');
    }
    return value;
  }

  static bool _requiredBool(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is! bool) {
      throw FormatException('Invalid $key.');
    }
    return value;
  }

  static ClinicQueueSessionStatus _sessionStatus(Object? value) =>
      switch (value) {
        'active' => ClinicQueueSessionStatus.active,
        'paused' => ClinicQueueSessionStatus.paused,
        'completed' => ClinicQueueSessionStatus.completed,
        _ => throw const FormatException('Queue session status is invalid.'),
      };
}
