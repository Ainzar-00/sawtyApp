import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sawty/app.dart';

void main() {
  testWidgets('SawtyApp smoke test - mounts cleanly', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: SawtyApp(),
      ),
    );

    // Pump frames to advance splash animation and auth delay
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));

    expect(find.byType(SawtyApp), findsOneWidget);
  });
}
