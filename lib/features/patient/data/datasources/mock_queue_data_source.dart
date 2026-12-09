import 'dart:async';

import '../../domain/entities/clinic.dart';
import '../../domain/entities/queue_ticket.dart';
import 'mock_clinic_data.dart';

class MockQueueDataSource {
  MockQueueDataSource({List<Clinic> clinics = mockClinicData}) {
    for (final clinic in clinics) {
      _queues[_clinicKey(clinic)] = _seedClinic(clinic);
    }
  }

  static const _demoPatientName = 'Asha';
  static const _samplePatientNames = [
    'Riya Shah',
    'Kabir Desai',
    'Neha Kulkarni',
    'Aarav Mehta',
    'Mira Patel',
  ];

  final Map<String, List<QueueTicket>> _queues = {};
  final Map<String, int> _nextTokenNumbers = {};
  final Map<String, String> _activePatientTokens = {};
  final Map<String, StreamController<List<QueueTicket>>> _queueStreams = {};
  bool _isDisposed = false;

  List<QueueTicket> queueForClinic(Clinic clinic) {
    return List.unmodifiable(_queueFor(clinic));
  }

  List<QueueTicket> activeQueueForClinic(Clinic clinic) {
    return List.unmodifiable(
      _queueFor(clinic).where((ticket) => _isActiveStatus(ticket.status)),
    );
  }

  Stream<List<QueueTicket>> watchQueue(Clinic clinic) {
    final clinicKey = _clinicKey(clinic);
    _queueFor(clinic);
    return _queueStreams
        .putIfAbsent(
          clinicKey,
          () => StreamController<List<QueueTicket>>.broadcast(),
        )
        .stream;
  }

  QueueTicket? activeTicketForClinic(Clinic clinic) {
    final tokenNumber = _activePatientTokens[_clinicKey(clinic)];
    if (tokenNumber == null) {
      return null;
    }

    for (final ticket in _queueFor(clinic)) {
      if (ticket.tokenNumber == tokenNumber) {
        return ticket;
      }
    }
    return null;
  }

  QueueTicket? currentlyServingFor(Clinic clinic) {
    for (final ticket in _queueFor(clinic)) {
      if (ticket.status == QueueStatus.serving) {
        return ticket;
      }
    }
    return null;
  }

  QueueTicket? nextInLineFor(Clinic clinic) {
    for (final ticket in _queueFor(clinic)) {
      if (ticket.status == QueueStatus.nextInLine) {
        return ticket;
      }
    }
    for (final ticket in _queueFor(clinic)) {
      if (ticket.status == QueueStatus.waiting) {
        return ticket;
      }
    }
    return null;
  }

  int waitingCountFor(Clinic clinic) {
    return _queueFor(
      clinic,
    ).where((ticket) => _isWaitingStatus(ticket.status)).length;
  }

  int? positionOf(QueueTicket ticket) {
    final currentTicket = _queueFor(
      ticket.clinic,
    ).where((entry) => entry.tokenNumber == ticket.tokenNumber);
    if (currentTicket.isEmpty ||
        !_isWaitingStatus(currentTicket.first.status)) {
      return null;
    }

    final waitingTickets = _queueFor(
      ticket.clinic,
    ).where((entry) => _isWaitingStatus(entry.status)).toList();
    final index = waitingTickets.indexWhere(
      (entry) => entry.tokenNumber == ticket.tokenNumber,
    );
    return index == -1 ? null : index + 1;
  }

  int estimatedWaitMinutesFor(QueueTicket ticket) {
    final position = positionOf(ticket);
    if (position == null) {
      return ticket.estimatedWaitMinutes;
    }

    final clinic = ticket.clinic;
    if (clinic.waitingPatients == 0) {
      return clinic.waitMinutes;
    }

    return (clinic.waitMinutes * position / clinic.waitingPatients).ceil();
  }

  int? estimatedWaitMinutesForQueue(Clinic clinic) {
    if (!clinic.isOpen) {
      return null;
    }

    final waitingCount = waitingCountFor(clinic);
    if (waitingCount == 0) {
      return 0;
    }

    if (clinic.waitingPatients == 0) {
      return clinic.waitMinutes;
    }

    return (clinic.waitMinutes * waitingCount / clinic.waitingPatients).ceil();
  }

  Future<QueueTicket> joinQueue(Clinic clinic) async {
    if (!clinic.isOpen) {
      throw StateError('Cannot join a closed clinic queue.');
    }
    if (_isDisposed) {
      throw StateError('The mock queue data source has been disposed.');
    }

    _queueFor(clinic);
    final existingTicket = activeTicketForClinic(clinic);
    if (existingTicket != null) {
      return existingTicket;
    }

    await Future<void>.delayed(const Duration(milliseconds: 600));

    if (_isDisposed) {
      throw StateError('The mock queue data source has been disposed.');
    }

    final activeTicketAfterDelay = activeTicketForClinic(clinic);
    if (activeTicketAfterDelay != null) {
      return activeTicketAfterDelay;
    }

    final clinicKey = _clinicKey(clinic);
    final tokenSequence = _nextTokenNumbers[clinicKey]!;
    final ticket = QueueTicket(
      clinic: clinic,
      tokenNumber: 'A-${tokenSequence.toString().padLeft(3, '0')}',
      patientName: _demoPatientName,
      estimatedWaitMinutes: clinic.waitMinutes,
      status:
          currentlyServingFor(clinic) == null && nextInLineFor(clinic) == null
          ? QueueStatus.nextInLine
          : QueueStatus.waiting,
    );

    _queues[clinicKey]!.add(ticket);
    _activePatientTokens[clinicKey] = ticket.tokenNumber;
    _nextTokenNumbers[clinicKey] = tokenSequence + 1;
    _notifyQueueChanged(clinicKey);
    return ticket;
  }

  QueueTicket? cancelQueue(QueueTicket ticket) {
    final clinicKey = _clinicKey(ticket.clinic);
    if (_activePatientTokens[clinicKey] != ticket.tokenNumber) {
      return null;
    }

    return removeTicketFromQueue(ticket);
  }

  QueueTicket? removeTicketFromQueue(QueueTicket ticket) {
    final queue = _queueFor(ticket.clinic);
    final index = queue.indexWhere(
      (entry) => entry.tokenNumber == ticket.tokenNumber,
    );
    if (index == -1 || !_isWaitingStatus(queue[index].status)) {
      return null;
    }

    final cancelledTicket = queue
        .removeAt(index)
        .copyWith(status: QueueStatus.cancelled);
    final clinicKey = _clinicKey(ticket.clinic);
    if (_activePatientTokens[clinicKey] == ticket.tokenNumber) {
      _activePatientTokens.remove(clinicKey);
    }
    _normalizeQueue(queue);
    _notifyQueueChanged(clinicKey);
    return cancelledTicket;
  }

  QueueTicket? markCurrentlyServingAsCompleted(Clinic clinic) {
    final queue = _queueFor(clinic);
    final servingIndex = queue.indexWhere(
      (ticket) => ticket.status == QueueStatus.serving,
    );
    if (servingIndex == -1) {
      return null;
    }

    final completedTicket = queue[servingIndex].copyWith(
      status: QueueStatus.completed,
    );
    queue[servingIndex] = completedTicket;
    final clinicKey = _clinicKey(clinic);
    if (_activePatientTokens[clinicKey] == completedTicket.tokenNumber) {
      _activePatientTokens.remove(clinicKey);
    }
    _normalizeQueue(queue);
    _notifyQueueChanged(clinicKey);
    return completedTicket;
  }

  void dispose() {
    _isDisposed = true;
    for (final stream in _queueStreams.values) {
      unawaited(stream.close());
    }
    _queueStreams.clear();
  }

  List<QueueTicket> _queueFor(Clinic clinic) {
    final key = _clinicKey(clinic);
    return _queues.putIfAbsent(key, () => _seedClinic(clinic));
  }

  List<QueueTicket> _seedClinic(Clinic clinic) {
    final key = _clinicKey(clinic);
    final queue = <QueueTicket>[];

    if (clinic.isOpen && clinic.waitingPatients > 0) {
      queue.add(
        QueueTicket(
          clinic: clinic,
          tokenNumber: 'A-001',
          patientName: 'Current patient',
          estimatedWaitMinutes: clinic.waitMinutes,
          status: QueueStatus.serving,
        ),
      );

      for (var index = 0; index < clinic.waitingPatients; index++) {
        final tokenSequence = index + 2;
        queue.add(
          QueueTicket(
            clinic: clinic,
            tokenNumber: 'A-${tokenSequence.toString().padLeft(3, '0')}',
            patientName:
                _samplePatientNames[index % _samplePatientNames.length],
            estimatedWaitMinutes: clinic.waitMinutes,
            status: index == 0 ? QueueStatus.nextInLine : QueueStatus.waiting,
          ),
        );
      }
    }

    _nextTokenNumbers[key] = queue.length + 1;
    return queue;
  }

  void _notifyQueueChanged(String clinicKey) {
    final stream = _queueStreams[clinicKey];
    if (stream != null && !stream.isClosed) {
      stream.add(List.unmodifiable(_queues[clinicKey]!));
    }
  }

  void _normalizeQueue(List<QueueTicket> queue) {
    final waitingIndexes = <int>[];
    var servingIndex = -1;
    for (var index = 0; index < queue.length; index++) {
      final status = queue[index].status;
      if (status == QueueStatus.serving && servingIndex == -1) {
        servingIndex = index;
      } else if (_isWaitingStatus(status) || status == QueueStatus.serving) {
        waitingIndexes.add(index);
      }
    }

    if (servingIndex == -1 && waitingIndexes.isNotEmpty) {
      servingIndex = waitingIndexes.removeAt(0);
    }
    if (servingIndex != -1) {
      queue[servingIndex] = queue[servingIndex].copyWith(
        status: QueueStatus.serving,
      );
    }

    for (var index = 0; index < waitingIndexes.length; index++) {
      final queueIndex = waitingIndexes[index];
      queue[queueIndex] = queue[queueIndex].copyWith(
        status: index == 0 ? QueueStatus.nextInLine : QueueStatus.waiting,
      );
    }
  }

  static bool _isWaitingStatus(QueueStatus status) {
    return status == QueueStatus.nextInLine || status == QueueStatus.waiting;
  }

  static bool _isActiveStatus(QueueStatus status) {
    return _isWaitingStatus(status) || status == QueueStatus.serving;
  }

  String _clinicKey(Clinic clinic) {
    return '${clinic.name}|${clinic.address}';
  }
}
