import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:tanusha_chat/main.dart';

void main() {
  testWidgets('App starts in demo mode smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    // passing isFirebaseAvailable: false to force demo mode for test without firebase
    await tester.pumpWidget(TanushaApp(isFirebaseAvailable: false));

    // Verify that our app bar title is present
    expect(find.text('Tanusha'), findsOneWidget);
    
    // Verify we are in chat screen
    expect(find.byType(TextField), findsOneWidget);
  });
}
