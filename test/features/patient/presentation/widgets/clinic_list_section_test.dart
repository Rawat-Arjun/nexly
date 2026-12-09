import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meribaari/features/patient/data/datasources/mock_queue_data_source.dart';
import 'package:meribaari/features/patient/domain/entities/clinic.dart';
import 'package:meribaari/features/patient/presentation/widgets/clinic_list_section.dart';

void main() {
  testWidgets('clinic preview reflects join and cancellation updates', (
    tester,
  ) async {
    const clinic = Clinic(
      name: 'Sample Clinic',
      doctor: 'Dr. Example',
      specialty: 'General Physician',
      address: 'Central Pune',
      distance: '1 km',
      waitingPatients: 2,
      waitMinutes: 10,
      isOpen: true,
    );
    final dataSource = MockQueueDataSource(clinics: [clinic]);
    addTearDown(dataSource.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: ClinicListSection(
              clinics: const [clinic],
              categories: const ['All', 'General Physician'],
              selectedCategory: 'All',
              onCategorySelected: (_) {},
              onClinicSelected: (_) {},
              queueDataSource: dataSource,
            ),
          ),
        ),
      ),
    );

    expect(find.text('2 patients'), findsOneWidget);
    expect(find.text('~10 min'), findsOneWidget);

    final joining = dataSource.joinQueue(clinic);
    await tester.pump(const Duration(milliseconds: 700));
    final ticket = await joining;
    await tester.pump();

    expect(find.text('3 patients'), findsOneWidget);
    expect(find.text('~15 min'), findsOneWidget);

    expect(dataSource.cancelQueue(ticket), isNotNull);
    await tester.pumpAndSettle();

    expect(find.text('2 patients'), findsOneWidget);
    expect(find.text('~10 min'), findsOneWidget);
  });

  testWidgets('closed clinics display unavailable queue information', (
    tester,
  ) async {
    const clinic = Clinic(
      name: 'Closed Clinic',
      doctor: 'Dr. Example',
      specialty: 'General Physician',
      address: 'Central Pune',
      distance: '1 km',
      waitingPatients: 3,
      waitMinutes: 15,
      isOpen: false,
    );
    final dataSource = MockQueueDataSource(clinics: [clinic]);
    addTearDown(dataSource.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: ClinicListSection(
              clinics: const [clinic],
              categories: const ['All'],
              selectedCategory: 'All',
              onCategorySelected: (_) {},
              onClinicSelected: (_) {},
              queueDataSource: dataSource,
            ),
          ),
        ),
      ),
    );

    expect(find.text('Closed'), findsOneWidget);
    expect(find.text('Unavailable'), findsNWidgets(2));
    expect(find.text('Queue unavailable'), findsOneWidget);
  });
}
