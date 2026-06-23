import 'package:flutter_test/flutter_test.dart';
import 'package:zapmath/main.dart';

void main() {
  testWidgets('ZapMath smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const ZapMathApp());
    expect(find.text('⚡ ZapMath'), findsOneWidget);
  });
}
