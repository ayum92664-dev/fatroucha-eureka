import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:whats_next/main.dart';

void main() {
  testWidgets('App loads without crashing', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    // Check that the home screen has the "Start Quiz" button
    expect(find.text('Start Quiz'), findsOneWidget);
  });
}
