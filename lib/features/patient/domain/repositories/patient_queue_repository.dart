import '../entities/patient_active_queue.dart';

abstract interface class PatientQueueRepository {
  Future<List<PatientActiveQueue>> getActiveQueues();

  Future<void> leaveQueue(PatientActiveQueue queue);
}
