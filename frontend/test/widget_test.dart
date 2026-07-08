import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:frontend/main.dart';

void main() {
  testWidgets('App loads smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const ProviderScope(child: ResilienceCopilotApp()));

    // Verify that the app title or a basic widget is present.
    // For now, we just ensure it builds without crashing.
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
