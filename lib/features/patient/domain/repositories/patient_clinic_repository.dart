import '../entities/patient_clinic.dart';
import '../entities/patient_queue_status.dart';

abstract interface class PatientClinicRepository {
  Future<List<PatientClinic>> getClinics();

  Future<PatientQueueStatus?> getQueueStatus(
    PatientClinic clinic,
    PatientDoctor doctor,
  );

  Future<String> joinQueue(PatientClinic clinic, PatientDoctor doctor);
}
