import 'package:flutter_test/flutter_test.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart' show ChoiceChip, TextField;
import 'package:task_studio/main.dart';

void main() {
  testWidgets('shows starter tasks and summary', (tester) async {
    await tester.pumpWidget(const TaskStudioApp());

    expect(find.text('Task Studio'), findsOneWidget);
    expect(find.text('Plan the next app feature'), findsOneWidget);
    expect(find.text('2 tasks to go.'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
  });

  testWidgets('adds a task from the dialog', (tester) async {
    await tester.pumpWidget(const TaskStudioApp());

    await tester.tap(find.byTooltip('Add task'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Prepare a client demo');
    await tester.tap(find.text('Add task'));
    await tester.pumpAndSettle();

    expect(find.text('Prepare a client demo'), findsOneWidget);
  });

  testWidgets('filters completed tasks', (tester) async {
    await tester.pumpWidget(const TaskStudioApp());

    await tester.tap(find.widgetWithText(ChoiceChip, 'Completed'));
    await tester.pumpAndSettle();

    expect(find.text('Write a short project update'), findsOneWidget);
    expect(find.text('Plan the next app feature'), findsNothing);
  });
}
