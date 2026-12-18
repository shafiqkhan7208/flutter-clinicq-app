import 'package:clinic_q/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('ClinicQ splash screen opens', (tester) async {
    await tester.pumpWidget(const ClinicQApp());
    expect(find.text('ClinicQ'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
  });
}
