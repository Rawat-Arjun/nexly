import 'package:nexly/features/auth/data/services/backend_api_client.dart';
import 'package:nexly/features/auth/domain/errors/api_failure.dart';
import 'package:nexly/features/patient/domain/entities/patient_active_queue.dart';
import 'package:nexly/features/patient/domain/entities/patient_clinic.dart';
import 'package:nexly/features/patient/domain/entities/patient_queue_status.dart';
import 'package:nexly/features/patient/domain/repositories/patient_clinic_repository.dart';

class ApiPatientClinicRepository implements PatientClinicRepository {
  const ApiPatientClinicRepository(this._apiClient);

  final BackendApiClient _apiClient;

  @override
  Future<List<PatientClinic>> getClinics() async {
    final response = await _apiClient.getJson('/clinics');
    final List<_ClinicSummary> clinics;
    try {
      clinics = _parseItems(
        response,
        'clinics',
      ).map(_ClinicSummary.fromJson).toList();
    } on FormatException {
      throw const ApiFailure('The server returned invalid clinic data.');
    }

    final clinicsWithDoctors = <PatientClinic>[];
    for (var start = 0; start < clinics.length; start += 4) {
      final batch = clinics.skip(start).take(4);
      final results = await Future.wait(batch.map(_loadDoctors));
      clinicsWithDoctors.addAll(results);
    }
    return List.unmodifiable(clinicsWithDoctors);
  }

  Future<PatientClinic> _loadDoctors(_ClinicSummary clinic) async {
    final response = await _apiClient.getJson(
      '/clinics/${clinic.id}/doctors',
    );
    final List<PatientDoctor> doctors;
    try {
      doctors = _parseItems(
        response,
        'doctors',
      ).map(_DoctorSummary.fromJson).map((doctor) => doctor.toEntity()).toList();
    } on FormatException {
      throw const ApiFailure('The server returned invalid doctor data.');
    }
    return clinic.toEntity(doctors);
  }

  @override
  Future<PatientQueueStatus?> getQueueStatus(
    PatientClinic clinic,
    PatientDoctor doctor,
  ) async {
    final response = await _getQueueResponse(clinic, doctor);
    if (response == null) {
      return null;
    }
    final queue = response['queue'];
    if (response['success'] != true || queue is! Map<String, dynamic>) {
      throw const ApiFailure('The server returned invalid queue status.');
    }

    try {
      return PatientQueueStatus(
        sessionDate: _requiredString(queue, 'sessionDate'),
        status: _parseSessionStatus(queue['status']),
        patientsWaiting: _requiredInt(queue, 'patientsWaiting'),
        patientsServed: _requiredInt(queue, 'patientsServed'),
        tokensIssued: _requiredInt(queue, 'tokensIssued'),
        currentServingToken: _optionalToken(queue, 'currentServingToken'),
        nextWaitingToken: _optionalToken(queue, 'nextWaitingToken'),
        estimatedWaitMinutes: _optionalNumber(queue, 'estimatedWaitMinutes'),
      );
    } on FormatException {
      throw const ApiFailure('The server returned invalid queue status.');
    }
  }

  @override
  Future<String> joinQueue(PatientClinic clinic, PatientDoctor doctor) async {
    final response = await _apiClient.postJson(
      _queuePath(clinic, doctor, 'join'),
      body: const {},
    );
    final entry = response['entry'];
    if (response['success'] != true || entry is! Map<String, dynamic>) {
      throw const ApiFailure('The server returned an invalid queue entry.');
    }

    try {
      _requiredInt(entry, 'tokenNumber');
      _requiredString(entry, 'displayToken');
      _parseEntryStatus(entry['status']);
      _requiredInt(entry, 'patientsAhead');
      _optionalNumber(entry, 'estimatedWaitMinutes');
      return _requiredString(entry, 'displayToken');
    } on FormatException {
      throw const ApiFailure('The server returned an invalid queue entry.');
    }
  }

  Future<Map<String, Object?>?> _getQueueResponse(
    PatientClinic clinic,
    PatientDoctor doctor,
  ) async {
    try {
      return await _apiClient.getJson(_queuePath(clinic, doctor, 'status'));
    } on ApiFailure catch (failure) {
      if (failure.isNotFound) {
        return null;
      }
      rethrow;
    }
  }

  static String _queuePath(
    PatientClinic clinic,
    PatientDoctor doctor,
    String action,
  ) =>
      '/clinics/${clinic.id}/doctors/${doctor.id}/queue/$action';

  static List<Map<String, dynamic>> _parseItems(
    Map<String, Object?> response,
    String key,
  ) {
    final items = response[key];
    if (response['success'] != true || items is! List) {
      throw const ApiFailure('The server returned an invalid response.');
    }
    return items.map((item) {
      if (item is! Map<String, dynamic>) {
        throw const ApiFailure('The server returned an invalid response.');
      }
      return item;
    }).toList();
  }

  static String _requiredString(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is! String || value.trim().isEmpty) {
      throw FormatException('Missing $key.');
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

  static int _requiredInt(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is! int) {
      throw FormatException('Invalid $key.');
    }
    return value;
  }

  static num _requiredNumber(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is! num) {
      throw FormatException('Invalid $key.');
    }
    return value;
  }

  static num? _optionalNumber(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value != null && value is! num) {
      throw FormatException('Invalid $key.');
    }
    return value as num?;
  }

  static String? _optionalToken(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value == null) {
      return null;
    }
    if (value is! Map<String, dynamic>) {
      throw FormatException('Invalid $key.');
    }
    return _requiredString(value, 'displayToken');
  }

  static PatientQueueSessionStatus _parseSessionStatus(Object? value) =>
      switch (value) {
        'active' => PatientQueueSessionStatus.active,
        'paused' => PatientQueueSessionStatus.paused,
        'completed' => PatientQueueSessionStatus.completed,
        _ => throw const FormatException('Queue session status is invalid.'),
      };

  static String _parseEntryStatus(Object? value) => switch (value) {
    'waiting' || 'serving' => value as String,
    _ => throw const FormatException('Queue entry status is invalid.'),
  };
}

class _ClinicSummary {
  const _ClinicSummary({
    required this.id,
    required this.name,
    required this.city,
    required this.averageConsultationTime,
  });

  final String id;
  final String name;
  final String city;
  final num averageConsultationTime;

  factory _ClinicSummary.fromJson(Map<String, dynamic> json) => _ClinicSummary(
    id: ApiPatientClinicRepository._requiredObjectId(json, '_id'),
    name: ApiPatientClinicRepository._requiredString(json, 'name'),
    city: ApiPatientClinicRepository._requiredString(json, 'city'),
    averageConsultationTime: ApiPatientClinicRepository._requiredNumber(
      json,
      'averageConsultationTime',
    ),
  );

  PatientClinic toEntity(List<PatientDoctor> doctors) => PatientClinic(
    id: id,
    name: name,
    city: city,
    averageConsultationTime: averageConsultationTime,
    doctors: List.unmodifiable(doctors),
  );
}

class _DoctorSummary {
  const _DoctorSummary({
    required this.id,
    required this.name,
    required this.specialization,
    required this.averageConsultationTime,
  });

  final String id;
  final String name;
  final String specialization;
  final num averageConsultationTime;

  factory _DoctorSummary.fromJson(Map<String, dynamic> json) =>
      _DoctorSummary(
        id: ApiPatientClinicRepository._requiredObjectId(json, '_id'),
        name: ApiPatientClinicRepository._requiredString(json, 'name'),
        specialization: ApiPatientClinicRepository._requiredString(
          json,
          'specialization',
        ),
        averageConsultationTime: ApiPatientClinicRepository._requiredNumber(
          json,
          'averageConsultationTime',
        ),
      );

  PatientDoctor toEntity() => PatientDoctor(
    id: id,
    name: name,
    specialization: specialization,
    averageConsultationTime: averageConsultationTime,
  );
}
