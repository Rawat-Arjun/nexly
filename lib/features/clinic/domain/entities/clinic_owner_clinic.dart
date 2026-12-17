class ClinicOwnerClinic {
  const ClinicOwnerClinic({
    required this.id,
    required this.name,
    required this.city,
    required this.averageConsultationTime,
    required this.isActive,
  });

  final String id;
  final String name;
  final String city;
  final num averageConsultationTime;
  final bool isActive;
}

class ClinicDoctor {
  const ClinicDoctor({
    required this.id,
    required this.name,
    required this.specialization,
    required this.averageConsultationTime,
    required this.isActive,
  });

  final String id;
  final String name;
  final String specialization;
  final num averageConsultationTime;
  final bool isActive;
}

enum ClinicQueueSessionStatus { active, paused, completed }

enum ClinicQueueEntryStatus { waiting, serving }

enum ClinicQueuePriority { normal, emergency }

class ClinicQueueEntry {
  const ClinicQueueEntry({
    required this.id,
    required this.tokenNumber,
    required this.displayToken,
    required this.priority,
    required this.status,
    required this.joinedAt,
  });

  final String id;
  final int tokenNumber;
  final String displayToken;
  final ClinicQueuePriority priority;
  final ClinicQueueEntryStatus status;
  final DateTime joinedAt;
}

class ClinicQueueBoard {
  ClinicQueueBoard({
    required this.sessionId,
    required this.sessionDate,
    required this.sessionStatus,
    required this.currentServingEntryId,
    required List<ClinicQueueEntry> entries,
    required this.patientsServed,
    required this.tokensIssued,
  }) : entries = List.unmodifiable(entries);

  final String? sessionId;
  final String? sessionDate;
  final ClinicQueueSessionStatus? sessionStatus;
  final String? currentServingEntryId;
  final List<ClinicQueueEntry> entries;
  final int patientsServed;
  final int tokensIssued;

  int get patientsWaiting => entries
      .where((entry) => entry.status == ClinicQueueEntryStatus.waiting)
      .length;

  ClinicQueueEntry? get currentlyServing {
    for (final entry in entries) {
      if (entry.status == ClinicQueueEntryStatus.serving) {
        return entry;
      }
    }
    return null;
  }
}
