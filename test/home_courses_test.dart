import 'package:ap_resources_app/view/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Home opens Courses and Back returns to Home', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: HomeScreen()));

    await tester.tap(find.text('Courses'));
    await tester.pumpAndSettle();

    expect(find.text('AP Biology'), findsOneWidget);
    expect(find.text('AP U.S. History'), findsOneWidget);
    expect(find.text('AP Computer Science A'), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('AP Biology'), findsNothing);
  });
}