// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:recepie_finder/screens/loading.dart';

void main() {
  testWidgets('loading screen finishes after two seconds', (
    WidgetTester tester,
  ) async {
    bool finished = false;
    await tester.pumpWidget(
      MaterialApp(home: Loading(onFinished: () => finished = true)),
    );

    expect(find.text('Recipe Explorer'), findsOneWidget);
    expect(finished, isFalse);

    await tester.pump(const Duration(seconds: 2));
    expect(finished, isTrue);
  });
}
