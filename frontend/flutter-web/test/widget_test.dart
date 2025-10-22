import 'package:atlas_frontend/app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Atlas app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: AtlasApp(),
      ),
    );

    // Verify that Atlas title is present
    expect(find.text('🚀 Atlas'), findsOneWidget);
    expect(find.text('Modern E-commerce Platform'), findsOneWidget);
  });
}
