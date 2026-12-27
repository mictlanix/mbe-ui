import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/core/widgets/catalog_filter_sheet.dart';

/// Only "Apply" returns `true`, so a caller that edits a draft can discard it
/// on every other way out (#535).
void main() {
  Future<List<bool>> open(WidgetTester tester, double width) async {
    tester.view
      ..physicalSize = Size(width, 900)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final results = <bool>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async => results.add(
                await showCatalogFilterSheet(
                  context,
                  title: 'Filters',
                  clearAllLabel: 'Clear',
                  applyLabel: 'Apply',
                  onClearAll: () {},
                  builder: (_) => const Text('Body'),
                ),
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    return results;
  }

  for (final width in [390.0, 1280.0]) {
    testWidgets('Apply gives true, tapping outside false, at $width', (
      tester,
    ) async {
      final applied = await open(tester, width);
      await tester.tap(find.text('Apply'));
      await tester.pumpAndSettle();
      expect(applied, [true]);

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(4, 4));
      await tester.pumpAndSettle();
      expect(applied, [true, false]);
    });
  }

  testWidgets('the close button gives false', (tester) async {
    final results = await open(tester, 1280);
    await tester.tap(find.byKey(const Key('filter_sheet_close_button')));
    await tester.pumpAndSettle();
    expect(results, [false]);
  });
}
