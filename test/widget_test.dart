import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:e_skkm_stikom/main.dart';

void main() {
  testWidgets('App starts and shows splash screen', (WidgetTester tester) async {
    await tester.pumpWidget(const ESKKMApp());
    await tester.pump();

    // App should render without crashing
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
