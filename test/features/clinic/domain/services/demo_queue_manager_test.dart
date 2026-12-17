import 'package:flutter_test/flutter_test.dart';
import 'package:nexly/features/clinic/domain/entities/queue_patient.dart';
import 'package:nexly/features/clinic/domain/services/demo_queue_manager.dart';

void main() {
  group('DemoQueueManager', () {
    test('a paused queue cannot advance until resumed', () {
      final manager = DemoQueueManager(
        entries: [
          const QueuePatient(
            tokenNumber: 'A-010',
            patientName: 'Patient One',
            status: QueuePatientStatus.waiting,
          ),
        ],
      );

      manager.pauseQueue();
      expect(manager.callNext(), QueueActionResult.queuePaused);
      expect(manager.currentlyServing, isNull);

      manager.resumeQueue();
      expect(manager.callNext(), QueueActionResult.success);
      expect(manager.currentlyServing?.tokenNumber, 'A-010');
    });

    test('emergency priority moves a waiting patient ahead without changing '
        'token numbers', () {
      final manager = DemoQueueManager(
        entries: [
          const QueuePatient(
            tokenNumber: 'A-010',
            patientName: 'Patient One',
            status: QueuePatientStatus.waiting,
          ),
          const QueuePatient(
            tokenNumber: 'A-011',
            patientName: 'Patient Two',
            status: QueuePatientStatus.waiting,
          ),
        ],
      );

      expect(manager.giveEmergencyPriority('A-011'), QueueActionResult.success);
      expect(manager.entries.map((entry) => entry.tokenNumber), [
        'A-011',
        'A-010',
      ]);
      expect(manager.entries.first.hasEmergencyPriority, isTrue);
    });

    test(
      'cancelling a token updates its status without removing the entry',
      () {
        final manager = DemoQueueManager(
          entries: [
            const QueuePatient(
              tokenNumber: 'A-010',
              patientName: 'Patient One',
              status: QueuePatientStatus.waiting,
            ),
          ],
        );

        expect(manager.cancelPatientToken('A-010'), isTrue);
        expect(manager.totalPatientsToday, 1);
        expect(manager.waitingPatientCount, 0);
        expect(manager.entries.single.status, QueuePatientStatus.cancelled);
      },
    );
  });
}
