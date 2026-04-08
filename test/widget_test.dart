import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:serwi/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    // FIXED: was MyApp() which does not exist - the correct class is SerwiApp
    await tester.pumpWidget(const SerwiApp());
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
