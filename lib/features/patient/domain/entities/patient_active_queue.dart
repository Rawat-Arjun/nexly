enum PatientQueueEntryStatus { waiting, serving, served, noShow, cancelled }

enum PatientQueueSessionStatus { active, paused, completed }

class PatientActiveQueue {
  const PatientActiveQueue({
    required this.entryId,
    required this.clinicId,
    required this.clinicName,
    required this.clinicCity,
    required this.doctorId,
    required this.doctorName,
    required this.doctorSpecialization,
    required this.tokenNumber,
    required this.displayToken,
    required this.status,
    required this.patientsAhead,
    required this.sessionStatus,
    this.estimatedWaitMinutes,
  });

  final String entryId;
  final String clinicId;
  final String clinicName;
  final String clinicCity;
  final String doctorId;
  final String doctorName;
  final String doctorSpecialization;
  final int tokenNumber;
  final String displayToken;
  final PatientQueueEntryStatus status;
  final int patientsAhead;
  final num? estimatedWaitMinutes;
  final PatientQueueSessionStatus sessionStatus;
}
