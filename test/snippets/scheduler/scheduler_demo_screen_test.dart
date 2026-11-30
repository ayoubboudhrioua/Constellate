import 'package:constellate/snippets/scheduler/presentation/scheduler_demo_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('tapping « Bien » moves OSPF to box 2, « +1 jour » makes it due',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(theme: ThemeData.dark(), home: const SchedulerDemoScreen()),
    );

    expect(find.textContaining('BOX 1 · DUE J+0'), findsOneWidget);
    expect(find.text('À revoir'), findsNWidgets(2)); // status + grade button

    await tester.tap(find.text('Bien'));
    await tester.pump();

    expect(find.textContaining('BOX 2 · DUE J+1 · LAPSES 0'), findsOneWidget);
    expect(find.text('Pas encore dû'), findsOneWidget);
    expect(find.text('Prochaine révision demain'), findsOneWidget);

    await tester.tap(find.text('+1 jour'));
    await tester.pump();

    expect(find.textContaining("À revoir aujourd'hui"), findsOneWidget);
  });
}
