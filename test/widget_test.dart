import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:learn_english/app/app.dart';

void main() {
  testWidgets('LEARN ENGLISH App smoke test and UI launch', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: LearnEnglishApp(),
      ),
    );

    // Initial pump
    await tester.pump();

    // Verify app widget renders
    expect(find.byType(LearnEnglishApp), findsOneWidget);
  });
}
