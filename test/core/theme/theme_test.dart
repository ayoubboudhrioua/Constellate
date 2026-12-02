import 'package:constellate/core/theme/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('the real theme loads its fonts from assets, without the internet', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: buildConstellateTheme(),
      home: Builder(
        builder: (context) => Column(children: [
          Text('Titre', style: Theme.of(context).textTheme.headlineMedium),
          Text('Texte', style: Theme.of(context).textTheme.bodyLarge),
          Text('Texte gras', style: Theme.of(context).textTheme.titleMedium),
          Text('MONO', style: Theme.of(context).textTheme.labelSmall),
        ]),
      ),
    ));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
