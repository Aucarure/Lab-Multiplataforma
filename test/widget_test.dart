import 'package:flutter_test/flutter_test.dart';
import 'package:laboratorio/main.dart';

void main() {
  testWidgets('NexCalc app renders', (WidgetTester tester) async {
    await tester.pumpWidget(const NexCalcApp());
    // Verify that the display shows '0' initially
    expect(find.text('0'), findsWidgets);
  });
}
