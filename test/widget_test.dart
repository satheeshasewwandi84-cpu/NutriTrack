import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';

import 'package:nutritrack/main.dart';

void main() {
  testWidgets('NutriTrack app loads successfully',
          (WidgetTester tester) async {
        // Build the NutriTrack app.
        await tester.pumpWidget(const NutriTrack());

        // Check whether the MaterialApp is displayed.
        expect(find.byType(MaterialApp), findsOneWidget);
      });
}
