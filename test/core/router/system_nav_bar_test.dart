import 'package:constellate/core/router/routes.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';

/// Phones with Android's 3-button navigation bar (◁ ○ □) give the app 48 dp
/// less at the bottom. Nothing tappable may hide behind it, or behind the
/// floating tab bar that sits above it (bug found on a Galaxy A26).
const double screenHeight = 915; // pumpApp's test phone
const double systemBar = 48;

Future<void> withNavigationBar(WidgetTester tester) async {
  tester.view.padding = const FakeViewPadding(top: 24, bottom: systemBar);
  tester.view.viewPadding = const FakeViewPadding(top: 24, bottom: systemBar);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Bibliothèque: « Nouveau cours » stays above the tab bar', (tester) async {
    await pumpApp(tester, location: Routes.library, seed: seedDemo);
    await withNavigationBar(tester);

    final button = tester.getRect(find.text('Nouveau cours'));
    final tabBar = tester.getRect(find.bySemanticsLabel('Capturer un concept'));
    expect(button.bottom, lessThan(tabBar.top));
    expect(tabBar.bottom, lessThanOrEqualTo(screenHeight - systemBar));
  });

  testWidgets('Révision: « Voir la réponse » and the grades stay above the system bar', (tester) async {
    await pumpApp(tester, location: Routes.review, seed: seedDemo);
    await withNavigationBar(tester);
    expect(tester.getRect(find.text('Voir la réponse')).bottom, lessThan(screenHeight - systemBar));

    await tester.tap(find.text('Voir la réponse'));
    await tester.pumpAndSettle();
    for (final grade in ['Oublié', 'Hésitant', 'Bien', 'Facile']) {
      expect(tester.getRect(find.text(grade)).bottom, lessThan(screenHeight - systemBar), reason: grade);
    }
  });
}
