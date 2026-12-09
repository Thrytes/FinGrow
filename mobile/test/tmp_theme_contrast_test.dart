import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:fingrow/core/theme/palette.dart';
import 'package:fingrow/core/theme/theme.dart';

void main() {
  test('dark palette uses matte champagne gold brand tokens', () {
    final dark = FinGrowPalette.dark;
    expect(dark.primaryText, const Color(0xFFE2C058));
    expect(dark.primary, const Color(0xFFD4AF37));
    expect(dark.background, const Color(0xFF0A0A0B));
    expect(dark.surface, const Color(0xFF141416));
    expect(dark.textOnAccent, const Color(0xFF0A0A0B));
  });

  test('dark palette relies on hairlines instead of drop shadows', () {
    final dark = FinGrowPalette.dark;
    expect(dark.cardShadow, isEmpty);
    expect(dark.elevatedShadow, isEmpty);
  });

  test('dark ThemeData routes gold text roles to primaryText', () {
    final theme = FinGrowTheme.darkTheme;
    final scheme = theme.colorScheme;

    expect(scheme.onPrimaryContainer, const Color(0xFFE2C058));
    expect(scheme.onSecondaryContainer, const Color(0xFFE2C058));

    final tbStyle = theme.textButtonTheme.style;
    final tbFg = tbStyle?.foregroundColor?.resolve({});
    expect(tbFg, const Color(0xFFE2C058));

    final segStyle = theme.segmentedButtonTheme.style;
    final selFg = segStyle?.foregroundColor?.resolve({WidgetState.selected});
    expect(selFg, const Color(0xFFE2C058));
  });
}
