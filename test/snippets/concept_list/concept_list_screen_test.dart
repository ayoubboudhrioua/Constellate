import 'package:constellate/snippets/concept_list/presentation/concept_list_demo_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> pumpScreen(WidgetTester tester) async {
  await tester.pumpWidget(
    MaterialApp(theme: ThemeData.dark(), home: const ConceptListDemoScreen()),
  );
  await tester.pumpAndSettle(); // let load() finish
}

void main() {
  testWidgets('duplicate name shows « Ce concept existe déjà » and can open the existing one',
      (tester) async {
    await pumpScreen(tester);

    await tester.tap(find.text('Ajouter'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Nom'), '  ospf ');
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();

    expect(find.text('Ce concept existe déjà'), findsOneWidget);

    await tester.tap(find.text('Ouvrir « OSPF »'));
    await tester.pumpAndSettle();

    // The existing concept is now open for editing.
    expect(find.text('Modifier le concept'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'OSPF'), findsOneWidget);
  });

  testWidgets('add then delete a concept', (tester) async {
    await pumpScreen(tester);

    await tester.tap(find.text('Ajouter'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Nom'), 'Métrique');
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();
    expect(find.text('Métrique'), findsOneWidget);

    await tester.tap(find.byTooltip('Supprimer « Métrique »'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Supprimer'));
    await tester.pumpAndSettle();
    expect(find.text('Métrique'), findsNothing);
  });

  testWidgets('search with no result shows the empty state', (tester) async {
    await pumpScreen(tester);
    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pump();
    expect(find.text('Aucun concept ne correspond à « zzz ».'), findsOneWidget);
  });
}
