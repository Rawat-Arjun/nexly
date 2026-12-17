import 'package:nexly/features/clinic/domain/entities/clinic_owner_clinic.dart';
import 'package:nexly/features/clinic/domain/repositories/clinic_management_repository.dart';

class FakeClinicManagementRepository implements ClinicManagementRepository {
  FakeClinicManagementRepository({
    List<ClinicOwnerClinic> clinics = const [],
    List<ClinicDoctor> doctors = const [],
  }) : clinics = List.of(clinics),
       doctors = List.of(doctors);

  final List<ClinicOwnerClinic> clinics;
  final List<ClinicDoctor> doctors;

  int clinicRequests = 0;
  int doctorRequests = 0;
  int doctorCreations = 0;

  @override
  Future<List<ClinicOwnerClinic>> getOwnedClinics() async {
    clinicRequests++;
    return List.unmodifiable(clinics);
  }

  @override
  Future<ClinicOwnerClinic> createClinic({
    required String name,
    required String city,
    required num averageConsultationTime,
  }) async {
    throw UnimplementedError('Configure this operation in the test.');
  }

  @override
  Future<ClinicOwnerClinic> updateClinic({
    required ClinicOwnerClinic clinic,
    required String name,
    required String city,
    required num averageConsultationTime,
  }) async {
    throw UnimplementedError('Configure this operation in the test.');
  }

  @override
  Future<List<ClinicDoctor>> getDoctors(String clinicId) async {
    doctorRequests++;
    return List.unmodifiable(doctors);
  }

  @override
  Future<ClinicDoctor> createDoctor({
    required String clinicId,
    required String name,
    required String specialization,
    required num averageConsultationTime,
  }) async {
    doctorCreations++;
    final doctor = ClinicDoctor(
      id: 'aaaaaaaaaaaaaaaaaaaaaaaa',
      name: name,
      specialization: specialization,
      averageConsultationTime: averageConsultationTime,
      isActive: true,
    );
    doctors.add(doctor);
    return doctor;
  }

  @override
  Future<void> updateDoctor({
    required String clinicId,
    required ClinicDoctor doctor,
    required String name,
    required String specialization,
    required num averageConsultationTime,
  }) async {}

  @override
  Future<void> setDoctorAvailability({
    required String clinicId,
    required ClinicDoctor doctor,
    required bool isActive,
  }) async {}

  @override
  Future<ClinicQueueBoard> getQueueBoard({
    required String clinicId,
    required ClinicDoctor doctor,
  }) async => ClinicQueueBoard(
    sessionId: null,
    sessionDate: null,
    sessionStatus: null,
    currentServingEntryId: null,
    entries: const [],
    patientsServed: 0,
    tokensIssued: 0,
  );

  @override
  Future<void> createTodaySession({
    required String clinicId,
    required ClinicDoctor doctor,
  }) async {}

  @override
  Future<void> pauseQueue({
    required String clinicId,
    required ClinicDoctor doctor,
  }) async {}

  @override
  Future<void> resumeQueue({
    required String clinicId,
    required ClinicDoctor doctor,
  }) async {}

  @override
  Future<void> completeQueue({
    required String clinicId,
    required ClinicDoctor doctor,
  }) async {}

  @override
  Future<String?> callNext({
    required String clinicId,
    required ClinicDoctor doctor,
  }) async => null;

  @override
  Future<void> markServed({
    required String clinicId,
    required ClinicDoctor doctor,
    required ClinicQueueEntry entry,
  }) async {}

  @override
  Future<void> markNoShow({
    required String clinicId,
    required ClinicDoctor doctor,
    required ClinicQueueEntry entry,
  }) async {}

  @override
  Future<void> markEmergency({
    required String clinicId,
    required ClinicDoctor doctor,
    required ClinicQueueEntry entry,
  }) async {}
}
