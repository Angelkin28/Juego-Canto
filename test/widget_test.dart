// This is a basic Flutter widget test for Squishy Dash.

import 'package:flutter_test/flutter_test.dart';

import 'package:squishy_dash/main.dart';

void main() {
  testWidgets('Main menu screen test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const SquishyDashApp());

    // Verify that main menu elements are present
    expect(find.text('SQUISHY DASH'), findsOneWidget);
    expect(find.text('PLAY'), findsOneWidget);
    expect(find.text('LEVEL SELECT'), findsOneWidget);
    expect(find.text('OPTIONS'), findsOneWidget);
  });
}
