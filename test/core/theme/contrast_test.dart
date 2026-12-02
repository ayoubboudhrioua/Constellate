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
  // Every text colour / background pair the screens use. WCAG AA asks for 4.5:1
  // for normal text.
  final pairs = {
    'ink on the paper (plateDeep)': (BlueprintColors.ink, BlueprintColors.plateDeep),
    'muted ink on the paper': (BlueprintColors.inkMuted, BlueprintColors.plateDeep),
    'ink on a plate card': (BlueprintColors.ink, BlueprintColors.plate),
    'muted ink on a plate card / bottom bar': (BlueprintColors.inkMuted, BlueprintColors.plate),
    'ink on a raised surface': (BlueprintColors.ink, BlueprintColors.plateRaised),
    'cyan (links, active tab) on a plate': (BlueprintColors.cyan, BlueprintColors.plate),
    'cyan on the paper': (BlueprintColors.cyan, BlueprintColors.plateDeep),
    'dark text on a terracotta clay button': (BlueprintColors.plateDeep, ClayColors.terracotta),
    'dark text on the butter review card': (BlueprintColors.plateDeep, ClayColors.butter),
    'dark letters on history dots (sage)': (BlueprintColors.plateDeep, ClayColors.sage),
    'dark letters on history dots (coral)': (BlueprintColors.plateDeep, StatusColors.fragile),
    'dark letters on history dots (amber)': (BlueprintColors.plateDeep, StatusColors.due),
  };

  for (final MapEntry(key: name, value: (text, background)) in pairs.entries) {
    test('$name meets WCAG AA (4.5:1)', () {
      expect(contrast(text, background), greaterThanOrEqualTo(4.5));
    });
  }

  test('the background grid stays faint (it must not compete with text)', () {
    expect(contrast(BlueprintColors.gridLine, BlueprintColors.plateDeep), lessThan(1.5));
  });
}
