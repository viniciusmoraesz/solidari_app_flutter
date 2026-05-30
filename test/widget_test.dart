import 'package:flutter_test/flutter_test.dart';
import 'package:solidari_flutter/app.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const SolidariApp());
    expect(find.byType(SolidariApp), findsOneWidget);
  });
}
