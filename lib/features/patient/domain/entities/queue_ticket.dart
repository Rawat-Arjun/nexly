import 'clinic.dart';

enum QueueStatus { waiting, nextInLine, serving, completed, cancelled }

class QueueTicket {
  const QueueTicket({
    required this.clinic,
    required this.tokenNumber,
    required this.patientName,
    required this.estimatedWaitMinutes,
    required this.status,
  });

  final Clinic clinic;
  final String tokenNumber;
  final String patientName;
  final int estimatedWaitMinutes;
  final QueueStatus status;

  QueueTicket copyWith({QueueStatus? status}) {
    return QueueTicket(
      clinic: clinic,
      tokenNumber: tokenNumber,
      patientName: patientName,
      estimatedWaitMinutes: estimatedWaitMinutes,
      status: status ?? this.status,
    );
  }
}
