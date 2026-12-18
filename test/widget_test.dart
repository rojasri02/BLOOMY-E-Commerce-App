
import 'package:flutter_test/flutter_test.dart';
import 'package:ecommerce/main.dart';

void main() {
  testWidgets('BLOOMY app loads successfully', (WidgetTester tester) async {
    await tester.pumpWidget(const BloomyApp());

    expect(find.byType(BloomyApp), findsOneWidget);

    // Allow the splash screen timer to finish.
    await tester.pump(const Duration(seconds: 3));
    await tester.pump();

    expect(find.text('BLOOMY'), findsWidgets);
  });
}
