import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/core/widgets/catalog_filter_sheet.dart';
import 'package:mbe_ui/core/widgets/filter_field_grid.dart';

void main() {
  // #406: filters open in a centred dialog from 600 px up, a bottom sheet
  // below; fields go two to a row in the dialog, wide fields across both.
  Future<void> openFilters(WidgetTester tester, Size surface) async {
    tester.view.physicalSize = surface;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showCatalogFilterSheet<int>(
                context,
                title: 'Filtros',
                clearAllLabel: 'Limpiar filtros',
                applyLabel: 'Aplicar',
                initial: 0,
                cleared: 0,
                onApply: (_) {},
                builder: (_, _) => const FilterFieldGrid(
                  children: [
                    WideFilterField(
                      child: TextField(
                        key: Key('product'),
                        decoration: InputDecoration(labelText: 'Producto'),
                      ),
                    ),
                    TextField(
                      key: Key('a'),
                      decoration: InputDecoration(labelText: 'A'),
                    ),
                    TextField(
                      key: Key('b'),
                      decoration: InputDecoration(labelText: 'B'),
                    ),
                    TextField(
                      key: Key('c'),
                      decoration: InputDecoration(labelText: 'C'),
                    ),
                  ],
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  Rect rect(WidgetTester tester, String key) =>
      tester.getRect(find.byKey(Key(key)));

  testWidgets('wide: a centred dialog at most 640 px, fields in two columns, '
      'the product field across both, Clear all leading and Apply trailing', (
    tester,
  ) async {
    await openFilters(tester, const Size(1900, 1000));

    expect(find.byType(Dialog), findsOneWidget);
    expect(find.byType(BottomSheet), findsNothing);
    final dialog = tester.getRect(
      find
          .descendant(of: find.byType(Dialog), matching: find.byType(Material))
          .first,
    );
    expect(dialog.width, lessThanOrEqualTo(640));
    expect(dialog.center.dx, moreOrLessEquals(950, epsilon: 1));

    expect(rect(tester, 'a').top, rect(tester, 'b').top);
    expect(rect(tester, 'a').right, lessThan(rect(tester, 'b').left));
    expect(rect(tester, 'c').left, rect(tester, 'a').left);
    expect(rect(tester, 'c').top, greaterThan(rect(tester, 'a').bottom));
    // Left without a partner, C has the row to itself.
    expect(rect(tester, 'c').right, rect(tester, 'b').right);
    expect(rect(tester, 'product').left, rect(tester, 'a').left);
    expect(rect(tester, 'product').right, rect(tester, 'b').right);

    final clear = rect(tester, 'filter_sheet_clear_all_button');
    final apply = rect(tester, 'filter_sheet_apply_button');
    expect(clear.top, apply.top);
    expect(clear.left, lessThan(dialog.center.dx));
    expect(apply.right, greaterThan(dialog.right - 40));

    await tester.tap(find.byKey(const Key('filter_sheet_close_button')));
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsNothing);
  });

  testWidgets('medium widths get the dialog too', (tester) async {
    await openFilters(tester, const Size(700, 900));

    expect(find.byType(Dialog), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('phone: a bottom sheet, the fields stacked', (tester) async {
    await openFilters(tester, const Size(390, 800));

    expect(find.byType(Dialog), findsNothing);
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(rect(tester, 'b').top, greaterThan(rect(tester, 'a').bottom));
    expect(rect(tester, 'a').left, rect(tester, 'b').left);

    await tester.tap(find.byKey(const Key('filter_sheet_apply_button')));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsNothing);
  });
}
