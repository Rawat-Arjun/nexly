enum QueuePatientStatus { waiting, serving, served, noShow, cancelled }

class QueuePatient {
  const QueuePatient({
    required this.tokenNumber,
    required this.patientName,
    required this.status,
    this.hasEmergencyPriority = false,
  });

  final String tokenNumber;
  final String patientName;
  final QueuePatientStatus status;
  final bool hasEmergencyPriority;

  QueuePatient copyWith({
    QueuePatientStatus? status,
    bool? hasEmergencyPriority,
  }) {
    return QueuePatient(
      tokenNumber: tokenNumber,
      patientName: patientName,
      status: status ?? this.status,
      hasEmergencyPriority: hasEmergencyPriority ?? this.hasEmergencyPriority,
    );
  }
}
