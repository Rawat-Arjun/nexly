import 'package:flutter_test/flutter_test.dart';
import 'package:meribaari/app/app.dart';

void main() {
  testWidgets('patient home displays clinic discovery', (tester) async {
    await tester.pumpWidget(const MeriBaariApp());
    await tester.pumpAndSettle();

    expect(find.text('Clinics near you'), findsOneWidget);
    expect(find.text('Sanjeevani Family Clinic'), findsOneWidget);
  });
}
