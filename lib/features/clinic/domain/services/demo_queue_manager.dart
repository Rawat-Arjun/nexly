import '../entities/queue_patient.dart';

enum QueueActionResult {
  success,
  queuePaused,
  patientAlreadyServing,
  noWaitingPatients,
  patientNotWaiting,
  alreadyPrioritized,
}

class DemoQueueManager {
  DemoQueueManager({required List<QueuePatient> entries})
    : _entries = List.of(entries);

  final List<QueuePatient> _entries;
  bool _isPaused = false;

  List<QueuePatient> get entries => List.unmodifiable(_entries);

  bool get isPaused => _isPaused;

  int get totalPatientsToday => _entries.length;

  int get waitingPatientCount => _entries
      .where((entry) => entry.status == QueuePatientStatus.waiting)
      .length;

  int get completedPatientCount => _entries
      .where((entry) => entry.status == QueuePatientStatus.served)
      .length;

  QueuePatient? get currentlyServing {
    for (final entry in _entries) {
      if (entry.status == QueuePatientStatus.serving) {
        return entry;
      }
    }
    return null;
  }

  QueueActionResult callNext() {
    if (_isPaused) {
      return QueueActionResult.queuePaused;
    }
    if (currentlyServing != null) {
      return QueueActionResult.patientAlreadyServing;
    }

    final nextIndex = _entries.indexWhere(
      (entry) => entry.status == QueuePatientStatus.waiting,
    );
    if (nextIndex == -1) {
      return QueueActionResult.noWaitingPatients;
    }

    _entries[nextIndex] = _entries[nextIndex].copyWith(
      status: QueuePatientStatus.serving,
    );
    return QueueActionResult.success;
  }

  bool markCurrentAsServed() {
    return _updateCurrentStatus(QueuePatientStatus.served);
  }

  bool markCurrentAsNoShow() {
    return _updateCurrentStatus(QueuePatientStatus.noShow);
  }

  bool cancelPatientToken(String tokenNumber) {
    final index = _entries.indexWhere(
      (entry) =>
          entry.tokenNumber == tokenNumber &&
          entry.status == QueuePatientStatus.waiting,
    );
    if (index == -1) {
      return false;
    }

    _entries[index] = _entries[index].copyWith(
      status: QueuePatientStatus.cancelled,
    );
    return true;
  }

  QueueActionResult giveEmergencyPriority(String tokenNumber) {
    final index = _entries.indexWhere(
      (entry) =>
          entry.tokenNumber == tokenNumber &&
          entry.status == QueuePatientStatus.waiting,
    );
    if (index == -1) {
      return QueueActionResult.patientNotWaiting;
    }
    if (_entries[index].hasEmergencyPriority) {
      return QueueActionResult.alreadyPrioritized;
    }

    final prioritizedEntry = _entries
        .removeAt(index)
        .copyWith(hasEmergencyPriority: true);
    final firstRegularWaiterIndex = _entries.indexWhere(
      (entry) =>
          entry.status == QueuePatientStatus.waiting &&
          !entry.hasEmergencyPriority,
    );
    final insertionIndex = firstRegularWaiterIndex != -1
        ? firstRegularWaiterIndex
        : _entries.lastIndexWhere(
                (entry) =>
                    entry.status == QueuePatientStatus.waiting ||
                    entry.status == QueuePatientStatus.serving,
              ) +
              1;
    _entries.insert(insertionIndex, prioritizedEntry);
    return QueueActionResult.success;
  }

  void pauseQueue() {
    _isPaused = true;
  }

  void resumeQueue() {
    _isPaused = false;
  }

  bool _updateCurrentStatus(QueuePatientStatus status) {
    final index = _entries.indexWhere(
      (entry) => entry.status == QueuePatientStatus.serving,
    );
    if (index == -1) {
      return false;
    }

    _entries[index] = _entries[index].copyWith(status: status);
    return true;
  }
}
