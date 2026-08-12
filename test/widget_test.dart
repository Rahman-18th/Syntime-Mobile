import 'package:flutter_test/flutter_test.dart';
import 'package:syntime_app/app/syntime_app.dart';

void main() {
  testWidgets('SynTime app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const SynTimeApp());

    expect(find.text('SynTime'), findsOneWidget);
  });
}