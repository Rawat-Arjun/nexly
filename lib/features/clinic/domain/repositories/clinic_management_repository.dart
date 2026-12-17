import '../entities/clinic_owner_clinic.dart';

abstract interface class ClinicManagementRepository {
  Future<List<ClinicOwnerClinic>> getOwnedClinics();

  Future<ClinicOwnerClinic> createClinic({
    required String name,
    required String city,
    required num averageConsultationTime,
  });

  Future<ClinicOwnerClinic> updateClinic({
    required ClinicOwnerClinic clinic,
    required String name,
    required String city,
    required num averageConsultationTime,
  });

  Future<List<ClinicDoctor>> getDoctors(String clinicId);

  Future<ClinicDoctor> createDoctor({
    required String clinicId,
    required String name,
    required String specialization,
    required num averageConsultationTime,
  });

  Future<void> updateDoctor({
    required String clinicId,
    required ClinicDoctor doctor,
    required String name,
    required String specialization,
    required num averageConsultationTime,
  });

  Future<void> setDoctorAvailability({
    required String clinicId,
    required ClinicDoctor doctor,
    required bool isActive,
  });

  Future<ClinicQueueBoard> getQueueBoard({
    required String clinicId,
    required ClinicDoctor doctor,
  });

  Future<void> createTodaySession({
    required String clinicId,
    required ClinicDoctor doctor,
  });

  Future<void> pauseQueue({
    required String clinicId,
    required ClinicDoctor doctor,
  });

  Future<void> resumeQueue({
    required String clinicId,
    required ClinicDoctor doctor,
  });

  Future<void> completeQueue({
    required String clinicId,
    required ClinicDoctor doctor,
  });

  Future<String?> callNext({
    required String clinicId,
    required ClinicDoctor doctor,
  });

  Future<void> markServed({
    required String clinicId,
    required ClinicDoctor doctor,
    required ClinicQueueEntry entry,
  });

  Future<void> markNoShow({
    required String clinicId,
    required ClinicDoctor doctor,
    required ClinicQueueEntry entry,
  });

  Future<void> markEmergency({
    required String clinicId,
    required ClinicDoctor doctor,
    required ClinicQueueEntry entry,
  });
}
