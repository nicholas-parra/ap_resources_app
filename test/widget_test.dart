import 'package:ap_resources_app/view/courses_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Course without units opens and returns to Courses',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: CoursesScreen()),
    );

    await tester.tap(find.text('AP Computer Science A'));
    await tester.pumpAndSettle();

    expect(find.text('AP Computer Science A'), findsOneWidget);
    expect(find.text('No units available yet.'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.text('Your AP Courses'), findsOneWidget);
  });
}