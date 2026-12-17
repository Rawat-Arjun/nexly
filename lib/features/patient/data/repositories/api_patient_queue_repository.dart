import 'package:nexly/features/auth/data/services/backend_api_client.dart';
import 'package:nexly/features/auth/domain/errors/api_failure.dart';
import 'package:nexly/features/patient/domain/entities/patient_active_queue.dart';
import 'package:nexly/features/patient/domain/repositories/patient_queue_repository.dart';

class ApiPatientQueueRepository implements PatientQueueRepository {
  const ApiPatientQueueRepository(this._apiClient);

  final BackendApiClient _apiClient;

  @override
  Future<List<PatientActiveQueue>> getActiveQueues() async {
    final clinicResponse = await _apiClient.getJson('/clinics');
    final List<_ClinicRef> clinics;
    try {
      clinics = _parseItems(
        clinicResponse,
        'clinics',
      ).map(_ClinicRef.fromJson).toList();
    } on FormatException {
      throw const ApiFailure('The server returned invalid clinic data.');
    }
    final providers = <_QueueProvider>[];

    for (final clinic in clinics) {
      final doctorResponse = await _apiClient.getJson(
        '/clinics/${clinic.id}/doctors',
      );
      final List<_DoctorRef> doctors;
      try {
        doctors = _parseItems(
          doctorResponse,
          'doctors',
        ).map(_DoctorRef.fromJson).toList();
      } on FormatException {
        throw const ApiFailure('The server returned invalid doctor data.');
      }
      providers.addAll(doctors.map((doctor) => _QueueProvider(clinic, doctor)));
    }

    final queues = <PatientActiveQueue>[];
    for (var start = 0; start < providers.length; start += 4) {
      final batch = providers.skip(start).take(4);
      final matches = await Future.wait(batch.map(_findActiveEntry));
      queues.addAll(matches.whereType<PatientActiveQueue>());
    }
    return List.unmodifiable(queues);
  }

  @override
  Future<void> leaveQueue(PatientActiveQueue queue) async {
    final response = await _apiClient.postJson(
      '/clinics/${queue.clinicId}/doctors/${queue.doctorId}/queue/leave',
      body: const {},
    );
    if (response['success'] != true) {
      throw const ApiFailure('The queue request could not be completed.');
    }
  }

  Future<PatientActiveQueue?> _findActiveEntry(_QueueProvider provider) async {
    final path =
        '/clinics/${provider.clinic.id}/doctors/${provider.doctor.id}/queue/my-entry';
    final Map<String, Object?> response;
    try {
      response = await _apiClient.getJson(path);
    } on ApiFailure catch (failure) {
      if (failure.isNotFound) {
        return null;
      }
      rethrow;
    }

    final entry = response['entry'];
    if (response['success'] != true || entry is! Map<String, dynamic>) {
      throw const ApiFailure('The server returned an invalid queue entry.');
    }

    try {
      return PatientActiveQueue(
        entryId: _requiredString(entry, 'id'),
        clinicId: provider.clinic.id,
        clinicName: provider.clinic.name,
        clinicCity: provider.clinic.city,
        doctorId: provider.doctor.id,
        doctorName: provider.doctor.name,
        doctorSpecialization: provider.doctor.specialization,
        tokenNumber: _requiredInt(entry, 'tokenNumber'),
        displayToken: _requiredString(entry, 'displayToken'),
        status: switch (entry['status']) {
          'waiting' => PatientQueueEntryStatus.waiting,
          'serving' => PatientQueueEntryStatus.serving,
          'served' => PatientQueueEntryStatus.served,
          'no_show' => PatientQueueEntryStatus.noShow,
          'cancelled' => PatientQueueEntryStatus.cancelled,
          _ => throw const FormatException('Queue entry status is invalid.'),
        },
        patientsAhead: _requiredInt(entry, 'patientsAhead'),
        estimatedWaitMinutes: _optionalNumber(entry, 'estimatedWaitMinutes'),
        sessionStatus: switch (entry['sessionStatus']) {
          'active' => PatientQueueSessionStatus.active,
          'paused' => PatientQueueSessionStatus.paused,
          'completed' => PatientQueueSessionStatus.completed,
          _ => throw const FormatException('Queue session status is invalid.'),
        },
      );
    } on FormatException {
      throw const ApiFailure('The server returned an invalid queue entry.');
    }
  }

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

  static int _requiredInt(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is! int) {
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
}

class _ClinicRef {
  const _ClinicRef({required this.id, required this.name, required this.city});

  final String id;
  final String name;
  final String city;

  factory _ClinicRef.fromJson(Map<String, dynamic> json) => _ClinicRef(
    id: ApiPatientQueueRepository._requiredString(json, '_id'),
    name: ApiPatientQueueRepository._requiredString(json, 'name'),
    city: ApiPatientQueueRepository._requiredString(json, 'city'),
  );
}

class _DoctorRef {
  const _DoctorRef({
    required this.id,
    required this.name,
    required this.specialization,
  });

  final String id;
  final String name;
  final String specialization;

  factory _DoctorRef.fromJson(Map<String, dynamic> json) => _DoctorRef(
    id: ApiPatientQueueRepository._requiredString(json, '_id'),
    name: ApiPatientQueueRepository._requiredString(json, 'name'),
    specialization: ApiPatientQueueRepository._requiredString(
      json,
      'specialization',
    ),
  );
}

class _QueueProvider {
  const _QueueProvider(this.clinic, this.doctor);

  final _ClinicRef clinic;
  final _DoctorRef doctor;
}
