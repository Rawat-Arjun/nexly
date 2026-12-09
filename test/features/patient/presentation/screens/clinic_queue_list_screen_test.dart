import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meribaari/features/patient/data/datasources/mock_queue_data_source.dart';
import 'package:meribaari/features/patient/domain/entities/clinic.dart';
import 'package:meribaari/features/patient/presentation/screens/clinic_queue_list_screen.dart';

void main() {
  testWidgets(
    'joining updates the list and keeps the token across navigation',
    (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      const clinic = Clinic(
        name: 'Sample Clinic',
        doctor: 'Dr. Example',
        specialty: 'General Physician',
        address: 'Central Pune',
        distance: '1 km',
        waitingPatients: 1,
        waitMinutes: 10,
        isOpen: true,
      );
      final dataSource = MockQueueDataSource();
      addTearDown(dataSource.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: ClinicQueueListScreen(
            clinic: clinic,
            queueDataSource: dataSource,
          ),
        ),
      );

      await tester.tap(find.text('Join Queue'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Confirm & Join'));
      await tester.pump(const Duration(milliseconds: 700));
      await tester.pumpAndSettle();

      expect(find.text('View My Queue'), findsOneWidget);
      expect(find.text('A-003'), findsOneWidget);
      expect(find.text('YOU'), findsOneWidget);

      await tester.tap(find.text('View My Queue'));
      await tester.pumpAndSettle();

      expect(find.text('A-003'), findsOneWidget);
      expect(find.text('YOUR DEMO TOKEN'), findsOneWidget);
      expect(find.text('2nd in queue'), findsOneWidget);
      expect(find.text('A-001'), findsOneWidget);
      expect(find.text('A-002'), findsOneWidget);
      expect(find.text('CURRENTLY SERVING'), findsOneWidget);
    },
  );
}
