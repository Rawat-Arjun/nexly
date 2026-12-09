import 'package:flutter_test/flutter_test.dart';
import 'package:meribaari/features/patient/data/datasources/mock_queue_data_source.dart';
import 'package:meribaari/features/patient/domain/entities/clinic.dart';
import 'package:meribaari/features/patient/domain/entities/queue_ticket.dart';

void main() {
  const clinic = Clinic(
    name: 'Sample Clinic',
    doctor: 'Dr. Example',
    specialty: 'General Physician',
    address: 'Central Pune',
    distance: '1 km',
    waitingPatients: 4,
    waitMinutes: 20,
    isOpen: true,
  );

  test(
    'joins append after the existing queue with derived positions',
    () async {
      final dataSource = MockQueueDataSource();
      addTearDown(dataSource.dispose);

      final initialQueue = dataSource.queueForClinic(clinic);
      expect(initialQueue.first.status, QueueStatus.serving);
      expect(initialQueue[1].status, QueueStatus.nextInLine);
      expect(dataSource.positionOf(initialQueue[1]), 1);
      expect(dataSource.waitingCountFor(clinic), 4);

      final ticket = await dataSource.joinQueue(clinic);
      final queue = dataSource.queueForClinic(clinic);

      expect(ticket.clinic, same(clinic));
      expect(ticket.tokenNumber, 'A-006');
      expect(ticket.patientName, 'Asha');
      expect(queue.last, same(ticket));
      expect(dataSource.positionOf(ticket), 5);
      expect(dataSource.estimatedWaitMinutesFor(ticket), 25);
      expect(dataSource.waitingCountFor(clinic), 5);
      expect(dataSource.activeTicketForClinic(clinic), same(ticket));
    },
  );

  test('serving completion advances FIFO and recalculates positions', () async {
    final dataSource = MockQueueDataSource();
    addTearDown(dataSource.dispose);
    final patientTicket = await dataSource.joinQueue(clinic);

    final completedTicket = dataSource.markCurrentlyServingAsCompleted(clinic);

    expect(completedTicket?.tokenNumber, 'A-001');
    expect(completedTicket?.status, QueueStatus.completed);
    expect(dataSource.currentlyServingFor(clinic)?.tokenNumber, 'A-002');
    expect(dataSource.nextInLineFor(clinic)?.tokenNumber, 'A-003');
    expect(dataSource.nextInLineFor(clinic)?.status, QueueStatus.nextInLine);
    expect(dataSource.positionOf(dataSource.nextInLineFor(clinic)!), 1);
    expect(dataSource.positionOf(patientTicket), 4);
    expect(dataSource.estimatedWaitMinutesFor(patientTicket), 20);
    expect(dataSource.waitingCountFor(clinic), 4);
    expect(
      dataSource.queueForClinic(clinic).first.status,
      QueueStatus.completed,
    );
  });

  test('removing the next patient promotes the following FIFO entry', () {
    final dataSource = MockQueueDataSource();
    addTearDown(dataSource.dispose);
    final nextPatient = dataSource.nextInLineFor(clinic)!;

    final removedTicket = dataSource.removeTicketFromQueue(nextPatient);

    expect(removedTicket?.status, QueueStatus.cancelled);
    expect(dataSource.currentlyServingFor(clinic)?.tokenNumber, 'A-001');
    expect(dataSource.nextInLineFor(clinic)?.tokenNumber, 'A-003');
    expect(dataSource.positionOf(dataSource.nextInLineFor(clinic)!), 1);
    expect(dataSource.waitingCountFor(clinic), 3);
  });

  test('queue stream publishes the newly joined patient in order', () async {
    final dataSource = MockQueueDataSource();
    addTearDown(dataSource.dispose);
    final updatedQueue = expectLater(
      dataSource.watchQueue(clinic),
      emits(
        predicate<List<QueueTicket>>(
          (queue) => queue.last.tokenNumber == 'A-006',
        ),
      ),
    );

    await dataSource.joinQueue(clinic);

    await updatedQueue;
  });

  test('duplicate joins reuse one active ticket and token', () async {
    final dataSource = MockQueueDataSource();
    addTearDown(dataSource.dispose);

    final queueLengthBeforeJoin = dataSource.queueForClinic(clinic).length;
    final tickets = await Future.wait([
      dataSource.joinQueue(clinic),
      dataSource.joinQueue(clinic),
    ]);

    expect(tickets[0], same(tickets[1]));
    expect(tickets[0].tokenNumber, 'A-006');
    expect(dataSource.queueForClinic(clinic).length, queueLengthBeforeJoin + 1);
    expect(dataSource.activeTicketForClinic(clinic), same(tickets[0]));
  });

  test(
    'cancellation removes membership and rejoining gets a new token',
    () async {
      final dataSource = MockQueueDataSource();
      addTearDown(dataSource.dispose);

      final firstTicket = await dataSource.joinQueue(clinic);
      final cancelledTicket = dataSource.cancelQueue(firstTicket);

      expect(cancelledTicket?.status, QueueStatus.cancelled);
      expect(dataSource.activeTicketForClinic(clinic), isNull);
      expect(dataSource.queueForClinic(clinic), isNot(contains(firstTicket)));

      final nextTicket = await dataSource.joinQueue(clinic);

      expect(nextTicket.tokenNumber, 'A-007');
      expect(nextTicket.status, QueueStatus.waiting);
      expect(dataSource.activeTicketForClinic(clinic), same(nextTicket));
      expect(dataSource.positionOf(nextTicket), 5);
    },
  );

  test('closed clinics cannot create active queue entries', () async {
    final dataSource = MockQueueDataSource();
    addTearDown(dataSource.dispose);
    const closedClinic = Clinic(
      name: 'Closed Clinic',
      doctor: 'Dr. Example',
      specialty: 'General Physician',
      address: 'Central Pune',
      distance: '1 km',
      waitingPatients: 4,
      waitMinutes: 20,
      isOpen: false,
    );

    await expectLater(
      dataSource.joinQueue(closedClinic),
      throwsA(isA<StateError>()),
    );
    expect(dataSource.activeTicketForClinic(closedClinic), isNull);
    expect(dataSource.queueForClinic(closedClinic), isEmpty);
  });

  test('first patient in an empty queue is next in line', () async {
    final dataSource = MockQueueDataSource();
    addTearDown(dataSource.dispose);
    const emptyClinic = Clinic(
      name: 'Empty Clinic',
      doctor: 'Dr. Example',
      specialty: 'General Physician',
      address: 'Central Pune',
      distance: '1 km',
      waitingPatients: 0,
      waitMinutes: 0,
      isOpen: true,
    );

    final ticket = await dataSource.joinQueue(emptyClinic);

    expect(ticket.status, QueueStatus.nextInLine);
    expect(dataSource.nextInLineFor(emptyClinic), same(ticket));
    expect(dataSource.positionOf(ticket), 1);
    expect(dataSource.waitingCountFor(emptyClinic), 1);
  });
}
