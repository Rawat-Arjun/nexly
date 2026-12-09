import '../../domain/entities/clinic.dart';
import '../../domain/entities/queue_ticket.dart';

class MockQueueDataSource {
  const MockQueueDataSource();

  Future<QueueTicket> joinQueue(Clinic clinic) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));

    return QueueTicket(
      clinic: clinic,
      tokenNumber: 'A-012',
      queuePosition: clinic.waitingPatients + 1,
      patientsAhead: clinic.waitingPatients,
      estimatedWaitMinutes: clinic.waitMinutes,
      status: QueueStatus.waiting,
    );
  }
}
