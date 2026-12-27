import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/core/branding/chart_palette.dart';

void main() {
  for (final brightness in Brightness.values) {
    test(
      '${brightness.name}: nine distinct colours, no red or green (#505)',
      () {
        final colors = ChartPalette.of(brightness);
        expect(colors.toSet(), hasLength(9));
        for (final color in colors) {
          final hsv = HSVColor.fromColor(color);
          // Browns and greys are too dull to read as red or green.
          if (hsv.saturation < 0.45) continue;
          expect(hsv.hue, inExclusiveRange(20, 345), reason: '$color');
          expect(hsv.hue < 65 || hsv.hue > 180, isTrue, reason: '$color');
        }
      },
    );
  }
}
