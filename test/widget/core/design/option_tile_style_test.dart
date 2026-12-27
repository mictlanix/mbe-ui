import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/app/theme/app_theme.dart';
import 'package:mbe_ui/core/branding/brand_config.dart';
import 'package:mbe_ui/core/design/design_theme.dart';
import 'package:mbe_ui/core/layout/breakpoints.dart';

/// Radio, checkbox and switch options read as a text field's value does, in
/// both brands and at every width (#515).
void main() {
  final brands = {
    'XBE': const BrandConfig(displayName: 'XBE'),
    'Casa Maestra': BrandConfig.resolve(
      brandId: 'xbe.cm',
      displayName: '',
      seedColorHex: '',
      hasSeedColor: false,
      lockupAsset: '',
      markAsset: '',
    ),
  };

  for (final MapEntry(key: name, value: brand) in brands.entries) {
    for (final tier in LayoutTier.values) {
      testWidgets('$name, ${tier.name}', (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.of(brand).light,
            // As the app does, over the localized theme.
            builder: (context, child) => Theme(
              data: DesignTheme.forTier(Theme.of(context), tier),
              child: child!,
            ),
            home: Scaffold(
              body: RadioGroup<int>(
                groupValue: 1,
                onChanged: (_) {},
                child: Column(
                  children: [
                    const RadioListTile<int>(value: 1, title: Text('radio')),
                    CheckboxListTile(
                      value: true,
                      onChanged: (_) {},
                      title: const Text('checkbox'),
                    ),
                    SwitchListTile(
                      value: true,
                      onChanged: (_) {},
                      title: const Text('switch'),
                    ),
                    TextFormField(initialValue: 'field'),
                  ],
                ),
              ),
            ),
          ),
        );

        final field = tester
            .widget<EditableText>(find.byType(EditableText))
            .style;
        for (final option in ['radio', 'checkbox', 'switch']) {
          final style = tester
              .widget<RichText>(
                find.descendant(
                  of: find.text(option),
                  matching: find.byType(RichText),
                ),
              )
              .text
              .style!;
          expect(style.fontFamily, field.fontFamily, reason: option);
          expect(style.fontWeight, field.fontWeight, reason: option);
          expect(style.fontSize, field.fontSize, reason: option);
        }
      });
    }
  }
}
