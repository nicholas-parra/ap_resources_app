import 'package:ap_resources_app/view/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Home opens Biology Unit 1 through Courses and can return',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: HomeScreen()));

    await tester.tap(find.text('Courses'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('AP Biology'));
    await tester.pumpAndSettle();

    expect(find.text('AP Biology'), findsOneWidget);
    expect(find.text('Unit 1'), findsOneWidget);

    await tester.tap(find.text('Unit 1'));
    await tester.pumpAndSettle();

    expect(find.text('Chemistry of Life'), findsOneWidget);
    expect(
      find.text('Topic 1.1 · Structure of Water and Hydrogen Bonding'),
      findsOneWidget,
    );

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('AP Biology'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Your AP Courses'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Home'), findsOneWidget);
  });
}
