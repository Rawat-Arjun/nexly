import 'patient_active_queue.dart';

class PatientQueueStatus {
  const PatientQueueStatus({
    required this.sessionDate,
    required this.status,
    required this.patientsWaiting,
    required this.patientsServed,
    required this.tokensIssued,
    required this.currentServingToken,
    required this.nextWaitingToken,
    required this.estimatedWaitMinutes,
  });

  final String sessionDate;
  final PatientQueueSessionStatus status;
  final int patientsWaiting;
  final int patientsServed;
  final int tokensIssued;
  final String? currentServingToken;
  final String? nextWaitingToken;
  final num? estimatedWaitMinutes;
}
