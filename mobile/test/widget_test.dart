import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fingrow/app/app.dart';

void main() {
  testWidgets('FinGrowApp smoke test mounts cleanly', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: FinGrowApp(),
      ),
    );


    expect(find.byType(FinGrowApp), findsOneWidget);


    await tester.pump(const Duration(seconds: 3));
    await tester.pump(const Duration(milliseconds: 500));
  });
}
