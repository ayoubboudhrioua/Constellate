import 'package:constellate/core/theme/palette.dart';
import 'package:constellate/core/theme/tokens.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

/// WCAG contrast ratio of [foreground] (blended over [background] when it is
/// semi-transparent) against [background]: 1 (none) to 21 (black on white).
double contrast(Color foreground, Color background) {
  final fg = Color.alphaBlend(foreground, background).computeLuminance();
  final bg = background.computeLuminance();
  final (hi, lo) = fg > bg ? (fg, bg) : (bg, fg);
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  // Every text color / background pair the screens use, in both themes.
  // WCAG AA asks for 4.5:1 for normal text.
  final pairs = <String, (Color, Color)>{};
  for (final p in [ConstellatePalette.plan, ConstellatePalette.galaxie]) {
    final name = p.appearance.name;
    for (final (i, bg) in p.background.indexed) {
      pairs['$name: text on background $i'] = (p.text, bg);
      pairs['$name: muted text on background $i'] = (p.textMuted, bg);
      final card = Color.alphaBlend(p.surfaceStrong, bg); // the lightest card on that background
      pairs['$name: text on a card (background $i)'] = (p.text, card);
      pairs['$name: muted text on a card (background $i)'] = (p.textMuted, card);
    }
    pairs['$name: tab labels on the tab bar'] = (p.textMuted, Color.alphaBlend(p.navBar, p.background[1]));
  }
  pairs.addAll({
    'navy on a yellow button': (Brand.navy, Brand.soleil),
    'navy on a white button / card': (Brand.navy, Brand.white),
    'navy on « À revoir » / « Oublié » pills': (Brand.navy, StatusColors.due),
    'navy on « Fragile » pills': (Brand.navy, StatusColors.fragile),
    'navy on « Stable » / « Facile » pills': (Brand.navy, StatusColors.stable),
    'navy on « Nouveau » pills': (Brand.navy, StatusColors.fresh),
    'navy on « À jour » pills': (Brand.navy, StatusColors.none),
    'ciel links on the Plan background': (Brand.ciel, Brand.bleuNuit),
  });

  for (final MapEntry(key: name, value: (text, background)) in pairs.entries) {
    test('$name meets WCAG AA (4.5:1)', () {
      expect(contrast(text, background), greaterThanOrEqualTo(4.5));
    });
  }

  test('the background grid stays faint (it must not compete with text)', () {
    expect(contrast(ConstellatePalette.plan.gridLine, Brand.bleuNuit), lessThan(1.5));
  });
}
