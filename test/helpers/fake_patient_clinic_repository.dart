import 'package:nexly/features/patient/domain/entities/patient_clinic.dart';
import 'package:nexly/features/patient/domain/entities/patient_queue_status.dart';
import 'package:nexly/features/patient/domain/repositories/patient_clinic_repository.dart';

class FakePatientClinicRepository implements PatientClinicRepository {
  FakePatientClinicRepository({
    List<PatientClinic> clinics = const [],
    Map<String, PatientQueueStatus?> queueStatuses = const {},
    this.joinedToken = 'A-001',
  }) : clinics = List.unmodifiable(clinics),
       queueStatuses = Map.unmodifiable(queueStatuses);

  final List<PatientClinic> clinics;
  final Map<String, PatientQueueStatus?> queueStatuses;
  final String joinedToken;
  Object? clinicsError;
  Object? queueStatusError;
  Object? joinError;
  int clinicRequests = 0;
  int queueStatusRequests = 0;
  final joinedDoctorIds = <String>[];

  @override
  Future<List<PatientClinic>> getClinics() async {
    clinicRequests++;
    if (clinicsError case final error?) {
      throw error;
    }
    return clinics;
  }

  @override
  Future<PatientQueueStatus?> getQueueStatus(
    PatientClinic clinic,
    PatientDoctor doctor,
  ) async {
    queueStatusRequests++;
    if (queueStatusError case final error?) {
      throw error;
    }
    return queueStatuses[doctor.id];
  }

  @override
  Future<String> joinQueue(PatientClinic clinic, PatientDoctor doctor) async {
    if (joinError case final error?) {
      throw error;
    }
    joinedDoctorIds.add(doctor.id);
    return joinedToken;
  }
}
