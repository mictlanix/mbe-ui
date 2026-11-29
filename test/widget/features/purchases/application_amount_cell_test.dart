import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/core/widgets/data_table_view.dart';
import 'package:mbe_ui/features/purchases/presentation/supplier_payments/application_amount_cell.dart';

import 'supplier_payments_harness.dart';

/// Spec 082 research R7 (T020): the "A pagar" cell is a control band in a
/// table row, so it has equal insets and shares the row's text baseline
/// (constitution §VI).
void main() {
  late Map<int, String> typed;

  setUp(() => typed = {1: '', 2: '12.50'});

  Future<void> pump(WidgetTester tester, {double scale = 1}) async {
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final h = SupplierPaymentsHarness();
    await h.pump(
      tester,
      child: StatefulBuilder(
        builder: (context, setState) => DataTableView<int>(
          shrinkWrap: true,
          rows: const [1, 2],
          columns: [
            DataTableColumn(
              label: 'Orden',
              size: ColumnSize.S,
              cellBuilder: (context, id) => Text('#$id'),
            ),
            DataTableColumn(
              label: 'Saldo',
              size: ColumnSize.M,
              numeric: true,
              cellBuilder: (context, id) =>
                  Text(r'$1,160.00', key: Key('balance_$id')),
            ),
            DataTableColumn(
              label: 'A pagar',
              size: ColumnSize.M,
              numeric: true,
              cellBuilder: (context, id) => ApplicationAmountCell(
                key: Key('cell_$id'),
                value: typed[id]!,
                hasError: id == 2,
                onChanged: (v) => setState(() => typed[id] = v),
              ),
            ),
          ],
        ),
      ),
    );
  }

  double baselineY(WidgetTester tester, Finder finder) {
    final box = tester.renderObject<RenderBox>(finder);
    return box.localToGlobal(Offset.zero).dy +
        box.getDryBaseline(box.constraints, TextBaseline.alphabetic)!;
  }

  for (final scale in [1.0, 1.3]) {
    testWidgets('same inset above and below, one baseline with the row at '
        'text scale $scale', (tester) async {
      await pump(tester, scale: scale);

      for (final id in [1, 2]) {
        final field = tester.getRect(find.byKey(Key('cell_$id')));
        final saldo = tester.getRect(find.byKey(Key('balance_$id')));
        // The cell and its neighbour are centred in the same row, so equal
        // centres mean equal insets above and below.
        expect(field.center.dy, closeTo(saldo.center.dy, 0.5));

        final editable = find.descendant(
          of: find.byKey(Key('cell_$id')),
          matching: find.byType(EditableText),
        );
        expect(
          baselineY(tester, editable),
          closeTo(baselineY(tester, find.byKey(Key('balance_$id'))), 0.5),
        );
      }
    });
  }

  testWidgets('follows a value set from outside, and reports typing', (
    tester,
  ) async {
    await pump(tester);

    expect(
      tester.widget<TextField>(find.byType(TextField).last).controller!.text,
      '12.50',
    );

    await tester.enterText(find.byType(TextField).first, '3.5');
    await tester.pump();
    expect(typed[1], '3.5');
  });

  testWidgets('keeps at most two decimals', (tester) async {
    await pump(tester);

    await tester.enterText(find.byType(TextField).first, '3.456');
    await tester.pump();

    expect(typed[1], '3.45');
  });
}
