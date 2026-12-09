import 'clinic.dart';

enum QueueStatus { waiting, cancelled }

class QueueTicket {
  const QueueTicket({
    required this.clinic,
    required this.tokenNumber,
    required this.queuePosition,
    required this.patientsAhead,
    required this.estimatedWaitMinutes,
    required this.status,
  });

  final Clinic clinic;
  final String tokenNumber;
  final int queuePosition;
  final int patientsAhead;
  final int estimatedWaitMinutes;
  final QueueStatus status;

  QueueTicket copyWith({QueueStatus? status}) {
    return QueueTicket(
      clinic: clinic,
      tokenNumber: tokenNumber,
      queuePosition: queuePosition,
      patientsAhead: patientsAhead,
      estimatedWaitMinutes: estimatedWaitMinutes,
      status: status ?? this.status,
    );
  }
}
