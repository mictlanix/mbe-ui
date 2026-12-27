import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/app/theme/app_theme.dart';
import 'package:mbe_ui/core/branding/brand_config.dart';
import 'package:mbe_ui/core/design/text_scale.dart';
import 'package:mbe_ui/core/widgets/app_date_range_picker.dart';

import '../../../golden/golden_harness.dart' show loadGoldenFonts;

/// #483: the header of the date range picker at phone width, with real fonts.
void main() {
  setUpAll(loadGoldenFonts);

  Future<void> open(
    WidgetTester tester, {
    required Size size,
    required double scale,
    required Locale locale,
    DateTimeRange? range,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      MaterialApp(
        locale: locale,
        supportedLocales: [locale],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        theme: AppTheme.of(const BrandConfig(displayName: 'Test')).light,
        home: const Scaffold(body: SizedBox(key: Key('host'))),
      ),
    );
    showAppDateRangePicker(
      context: tester.element(find.byKey(const Key('host'))),
      firstDate: DateTime(2016),
      lastDate: DateTime(2028, 12, 31),
      initialDateRange: range,
    );
    await tester.pumpAndSettle();
  }

  final range = DateTimeRange(
    start: DateTime(2025, 11, 28),
    end: DateTime(2026, 12, 28),
  );

  for (final locale in const [Locale('es', 'MX'), Locale('en', 'US')]) {
    for (final size in const [Size(360, 740), Size(390, 844), Size(844, 390)]) {
      for (final level in TextSizeLevel.values) {
        testWidgets('$locale, ${size.width.toInt()} wide, ${level.name}: both '
            'dates in full and the save button uncut', (tester) async {
          await open(
            tester,
            size: size,
            scale: level.factor,
            locale: locale,
            range: range,
          );
          expect(tester.takeException(), isNull);
          final l10n = MaterialLocalizations.of(
            tester.element(find.byType(CloseButton)),
          );
          for (final date in [range.start, range.end]) {
            final text = find.text(l10n.formatShortDate(date));
            expect(text, findsOneWidget);
            expect(
              tester.renderObject<RenderParagraph>(text).didExceedMaxLines,
              isFalse,
            );
          }
          // The row above the dates keeps its full height.
          final bar = tester.getRect(find.byType(NavigationToolbar));
          expect(bar.height, kToolbarHeight);
          final save = tester.getRect(find.text(l10n.saveButtonLabel));
          expect(save.top, greaterThanOrEqualTo(bar.top));
          expect(save.bottom, lessThanOrEqualTo(bar.bottom));
        });
      }
    }
  }

  testWidgets('before a range is picked nothing overflows', (tester) async {
    await open(
      tester,
      size: const Size(360, 740),
      scale: TextSizeLevel.extraLarge.factor,
      locale: const Locale('es', 'MX'),
    );
    expect(tester.takeException(), isNull);
    expect(
      tester.getSize(find.byType(NavigationToolbar)).height,
      kToolbarHeight,
    );
  });

  testWidgets('a wide window keeps the normal heading size', (tester) async {
    await open(
      tester,
      size: const Size(1280, 800),
      scale: 1,
      locale: const Locale('es', 'MX'),
      range: range,
    );
    final context = tester.element(find.byType(CloseButton));
    final date = tester.widget<Text>(
      find.text(MaterialLocalizations.of(context).formatShortDate(range.end)),
    );
    expect(
      date.style!.fontSize,
      Theme.of(context).textTheme.titleLarge!.fontSize,
    );
  });
}
