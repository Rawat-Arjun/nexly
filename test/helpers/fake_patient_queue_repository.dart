import 'package:nexly/features/patient/domain/entities/patient_active_queue.dart';
import 'package:nexly/features/patient/domain/repositories/patient_queue_repository.dart';

class FakePatientQueueRepository implements PatientQueueRepository {
  FakePatientQueueRepository({List<PatientActiveQueue> queues = const []})
    : queues = List.of(queues);

  List<PatientActiveQueue> queues;
  Object? getError;
  Object? leaveError;
  int getCalls = 0;
  final leftQueues = <PatientActiveQueue>[];

  @override
  Future<List<PatientActiveQueue>> getActiveQueues() async {
    getCalls++;
    if (getError case final error?) {
      throw error;
    }
    return List.unmodifiable(queues);
  }

  @override
  Future<void> leaveQueue(PatientActiveQueue queue) async {
    if (leaveError case final error?) {
      throw error;
    }
    leftQueues.add(queue);
    queues = queues.where((entry) => entry.entryId != queue.entryId).toList();
  }
}
