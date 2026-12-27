import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/app/theme/app_theme.dart';
import 'package:mbe_ui/core/branding/brand_config.dart';
import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/core/layout/breakpoints.dart';
import 'package:mbe_ui/core/widgets/catalog_pagination.dart';
import 'package:mbe_ui/core/widgets/data_table_view.dart';

void main() {
  List<DataTableColumn<int>> columns() => [
    DataTableColumn<int>.text(label: 'ID', text: (i) => 'ID-$i'),
    DataTableColumn<int>.text(label: 'A', text: (i) => 'a' * 40),
    DataTableColumn<int>.text(label: 'B', text: (i) => 'b' * 40),
  ];

  testWidgets('pins no column while the table fits, unpaginated '
      '(#330)', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DataTableView<int>(columns: columns(), rows: const [1, 2, 3]),
        ),
      ),
    );

    final table = tester.widget<DataTable2>(find.byType(DataTable2));
    expect(table.fixedLeftColumns, 0);
  });

  testWidgets('pins no column while the table fits, paginated '
      '(#330)', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DataTableView<int>(
            columns: columns(),
            rows: const [1, 2, 3],
            pagination: const CatalogPage(
              items: [1, 2, 3],
              total: 3,
              pageIndex: 0,
              pageSize: 20,
            ),
            onPageChanged: (_) {},
          ),
        ),
      ),
    );

    final table = tester.widget<PaginatedDataTable2>(
      find.byType(PaginatedDataTable2),
    );
    expect(table.fixedLeftColumns, 0);
  });

  testWidgets(
    'does not render blank filler rows when the result set is smaller than '
    'one page — a short catalog must not look like it has extra padding '
    'below its real data (spec 011 follow-up: renderEmptyRowsInTheEnd)',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DataTableView<int>(
              columns: columns(),
              rows: const [1, 2, 3],
              pagination: const CatalogPage(
                items: [1, 2, 3],
                total: 3,
                pageIndex: 0,
                pageSize: 20,
              ),
              onPageChanged: (_) {},
            ),
          ),
        ),
      );

      final table = tester.widget<PaginatedDataTable2>(
        find.byType(PaginatedDataTable2),
      );
      expect(table.renderEmptyRowsInTheEnd, isFalse);

      // Only the 3 real rows' first-column cells appear — no blank rows
      // padding the table out to the 20-row page size.
      expect(find.text('ID-1'), findsOneWidget);
      expect(find.text('ID-2'), findsOneWidget);
      expect(find.text('ID-3'), findsOneWidget);
    },
  );

  testWidgets(
    'shows page-0 rows after a mutation resets the provider to page 0 while '
    'viewing a later page, instead of staying stuck on a stale row cursor '
    'and rendering blank rows (live-verified regression: creating/editing/ '
    'deleting a record invalidates the list provider, which always refetches '
    'page 0 — PaginatedDataTable2 must resync, not keep showing the old '
    'page)',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DataTableView<int>(
              columns: columns(),
              rows: const [21],
              pagination: const CatalogPage(
                items: [21],
                total: 21,
                pageIndex: 1,
                pageSize: 20,
              ),
              onPageChanged: (_) {},
            ),
          ),
        ),
      );
      expect(find.text('ID-21'), findsOneWidget);

      // Simulate `_invalidateCaches()`: the provider is invalidated and its
      // `build()` always refetches page 0, regardless of which page was
      // being viewed — same widget tree position, new pagination state.
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DataTableView<int>(
              columns: columns(),
              rows: const [1, 2, 3],
              pagination: const CatalogPage(
                items: [1, 2, 3],
                total: 21,
                pageIndex: 0,
                pageSize: 20,
              ),
              onPageChanged: (_) {},
            ),
          ),
        ),
      );

      expect(find.text('ID-1'), findsOneWidget);
      expect(find.text('ID-2'), findsOneWidget);
      expect(find.text('ID-3'), findsOneWidget);
    },
  );

  testWidgets(
    'passes minWidth through to the unpaginated table, so a wide column set '
    'scrolls within its own region rather than the page (spec 033 research.md '
    '§R2, constitution §VI)',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DataTableView<int>(
              columns: columns(),
              rows: const [1, 2, 3],
              minWidth: 2000,
            ),
          ),
        ),
      );

      final table = tester.widget<DataTable2>(find.byType(DataTable2));
      expect(table.minWidth, 2000);
    },
  );

  testWidgets('passes minWidth through to the paginated table', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DataTableView<int>(
            columns: columns(),
            rows: const [1, 2, 3],
            pagination: const CatalogPage(
              items: [1, 2, 3],
              total: 3,
              pageIndex: 0,
              pageSize: 20,
            ),
            onPageChanged: (_) {},
            minWidth: 2000,
          ),
        ),
      ),
    );

    final table = tester.widget<PaginatedDataTable2>(
      find.byType(PaginatedDataTable2),
    );
    expect(table.minWidth, 2000);
  });

  testWidgets(
    'omitting minWidth floors the table at its columns\' narrowest: the '
    'margins, each flexible column\'s minimum and the spacing (#330)',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DataTableView<int>(columns: columns(), rows: const [1, 2, 3]),
          ),
        ),
      );

      final table = tester.widget<DataTable2>(find.byType(DataTable2));
      // 2 × 24 margin + 3 × (56 for a medium column + 24 spacing) + 1.
      expect(table.minWidth, 289);
    },
  );

  group('shrinkWrap (spec 049 US5)', () {
    // The real app theme: a bare ThemeData has no card border and a 4dp
    // margin, so it would not exercise the border/margin arithmetic.
    Future<void> pumpShrunk(
      WidgetTester tester,
      int rowCount, {
      EdgeInsetsGeometry? margin = EdgeInsets.zero,
    }) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.of(const BrandConfig(displayName: 'Test')).light,
          home: Scaffold(
            body: SingleChildScrollView(
              child: DataTableView<int>(
                columns: columns(),
                rows: [for (var i = 0; i < rowCount; i++) i],
                shrinkWrap: true,
                margin: margin,
              ),
            ),
          ),
        ),
      );
    }

    for (final (count, margin) in [
      (1, EdgeInsets.zero),
      (8, EdgeInsets.zero),
      (1, null),
      (8, null),
    ]) {
      testWidgets('sizes to $count row(s) with margin $margin: no vertical '
          'scroll, no blank space', (tester) async {
        await pumpShrunk(tester, count, margin: margin);

        final vertical = tester
            .stateList<ScrollableState>(
              find.descendant(
                of: find.byType(DataTable2),
                matching: find.byType(Scrollable),
              ),
            )
            .where((s) => s.position.axis == Axis.vertical);
        expect(vertical, isNotEmpty);
        for (final scrollable in vertical) {
          expect(scrollable.position.maxScrollExtent, 0);
        }
        // Heading + rows are fully visible: the last row's bottom is within
        // the table's own bounds.
        final table = tester.getRect(find.byType(DataTable2));
        final lastRow = tester.getRect(find.text('ID-${count - 1}'));
        expect(lastRow.bottom, lessThanOrEqualTo(table.bottom));
        // No unneeded blank space: the table is exactly its heading, its
        // rows and their dividers tall.
        final widget = tester.widget<DataTable2>(find.byType(DataTable2));
        expect(
          table.height,
          widget.headingRowHeight! +
              count * widget.dataRowHeight! +
              (count + 1) * widget.dividerThickness!,
        );
      });
    }

    testWidgets('margin overrides the card margin', (tester) async {
      await pumpShrunk(tester, 2);

      final card = tester.getRect(find.byType(Card));
      final table = tester.getRect(find.byType(DataTable2));
      expect(card.left, table.left);
      expect(card.right, table.right);
      expect(card.left, 0);
    });
  });

  group('paginated, not shrink-wrapped: margin (#366)', () {
    Future<void> pumpPaged(
      WidgetTester tester, {
      EdgeInsetsGeometry? margin,
    }) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.of(const BrandConfig(displayName: 'Test')).light,
          home: Scaffold(
            body: SizedBox(
              height: 400,
              child: DataTableView<int>(
                columns: columns(),
                rows: const [1, 2],
                pagination: const CatalogPage(
                  items: [1, 2],
                  total: 2,
                  pageIndex: 0,
                  pageSize: 10,
                ),
                onPageChanged: (_) {},
                margin: margin,
              ),
            ),
          ),
        ),
      );
    }

    Rect surface(WidgetTester tester) => tester.getRect(
      find
          .descendant(of: find.byType(Card), matching: find.byType(Material))
          .first,
    );

    testWidgets('margin zero puts the card flush with the host', (
      tester,
    ) async {
      await pumpPaged(tester, margin: EdgeInsets.zero);

      expect(find.byType(Card), findsOneWidget);
      expect(surface(tester).left, 0);
      expect(surface(tester).right, 800);
    });

    testWidgets('without a margin the card keeps the theme margin', (
      tester,
    ) async {
      await pumpPaged(tester);

      expect(find.byType(Card), findsOneWidget);
      expect(surface(tester).left, greaterThan(0));
    });
  });

  group('shrinkWrap, paginated (spec 052)', () {
    Future<void> pumpShrunkPage(
      WidgetTester tester,
      int pageRows, {
      EdgeInsetsGeometry? margin = EdgeInsets.zero,
    }) async {
      final page = [for (var i = 0; i < pageRows; i++) i];
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.of(const BrandConfig(displayName: 'Test')).light,
          home: Scaffold(
            body: SingleChildScrollView(
              child: DataTableView<int>(
                columns: columns(),
                rows: page,
                pagination: CatalogPage(
                  items: page,
                  // A short page is the only page; a full one has more after.
                  total: pageRows < 10 ? pageRows : 25,
                  pageIndex: 0,
                  pageSize: 10,
                ),
                onPageChanged: (_) {},
                shrinkWrap: true,
                margin: margin,
              ),
            ),
          ),
        ),
      );
    }

    for (final (count, margin) in [
      (1, EdgeInsets.zero),
      (10, EdgeInsets.zero),
      (3, null),
      (10, null),
    ]) {
      testWidgets('sizes to a $count-row page plus the paginator with margin '
          '$margin: no vertical scroll, no blank space', (tester) async {
        await pumpShrunkPage(tester, count, margin: margin);

        expect(tester.takeException(), isNull);
        final vertical = tester
            .stateList<ScrollableState>(
              find.descendant(
                of: find.byType(DataTable2),
                matching: find.byType(Scrollable),
              ),
            )
            .where((s) => s.position.axis == Axis.vertical);
        expect(vertical, isNotEmpty);
        for (final scrollable in vertical) {
          expect(scrollable.position.maxScrollExtent, 0);
        }
        final table = tester.getRect(find.byType(DataTable2));
        final lastRow = tester.getRect(find.text('ID-${count - 1}'));
        expect(lastRow.bottom, lessThanOrEqualTo(table.bottom));
        final widget = tester.widget<DataTable2>(find.byType(DataTable2));
        expect(
          table.height,
          widget.headingRowHeight! +
              count * widget.dataRowHeight! +
              (count + 1) * widget.dividerThickness!,
        );
        // The paginator sits right under the rows, inside the card.
        final card = tester.getRect(find.byType(Card));
        expect(find.byIcon(Icons.chevron_right).evaluate().isNotEmpty, isTrue);
        expect(
          tester.getRect(find.byIcon(Icons.chevron_right)).bottom,
          lessThanOrEqualTo(card.bottom),
        );
      });
    }

    testWidgets('margin overrides the card margin', (tester) async {
      await pumpShrunkPage(tester, 2);

      final card = tester.getRect(find.byType(Card));
      final table = tester.getRect(find.byType(DataTable2));
      expect(card.left, table.left);
      expect(card.left, 0);
    });
  });

  group('mono columns (spec 077 FR-019)', () {
    Future<void> pump(
      WidgetTester tester,
      List<DataTableColumn<int>> cols,
    ) async {
      final base = AppTheme.of(const BrandConfig(displayName: 'X')).light;
      await tester.pumpWidget(
        MaterialApp(
          theme: base,
          builder: (context, child) => Theme(
            data: DesignTheme.forTier(Theme.of(context), LayoutTier.expanded),
            child: child!,
          ),
          home: Scaffold(
            body: DataTableView<int>(columns: cols, rows: const [1]),
          ),
        ),
      );
    }

    TextStyle? styleOf(WidgetTester tester, String text) =>
        tester.widget<Text>(find.text(text)).style;

    testWidgets('DataTableColumn.id sets the recordId role (mono)', (
      tester,
    ) async {
      await pump(tester, [
        DataTableColumn<int>.id(label: 'Folio', text: (i) => '00337298'),
      ]);
      final style = styleOf(tester, '00337298')!;
      expect(style.fontFamily, TypeRoles.monoFamily);
      expect(style.fontSize, 14);
    });

    testWidgets('DataTableColumn.timestamp sets the timestamp role (mono, '
        '12px)', (tester) async {
      await pump(tester, [
        DataTableColumn<int>.timestamp(
          label: 'Fecha',
          text: (i) => '2026-07-28 14:32',
        ),
      ]);
      final style = styleOf(tester, '2026-07-28 14:32')!;
      expect(style.fontFamily, TypeRoles.monoFamily);
      expect(style.fontSize, 12);
    });

    testWidgets('DataTableColumn.text stays body text, never mono', (
      tester,
    ) async {
      await pump(tester, [
        DataTableColumn<int>.text(label: 'Nombre', text: (i) => 'Cemento'),
      ]);
      expect(
        styleOf(tester, 'Cemento')?.fontFamily,
        isNot(TypeRoles.monoFamily),
      );
    });

    testWidgets('ID cells truncate with a tooltip and start at the leading '
        'edge (#469)', (tester) async {
      await pump(tester, [
        DataTableColumn<int>.id(label: 'Folio', text: (i) => 'ABC-$i'),
      ]);
      final text = tester.widget<Text>(find.text('ABC-1'));
      expect(text.overflow, TextOverflow.ellipsis);
      expect(text.maxLines, 1);
      expect(text.textAlign, isNot(TextAlign.end));
      expect(find.byTooltip('ABC-1'), findsOneWidget);
    });
  });

  group('one line, nothing clipped (#330)', () {
    /// Pumps [columns] at [width] × 600 and the text size [scale].
    Future<void> pumpAt(
      WidgetTester tester, {
      required List<DataTableColumn<int>> columns,
      double width = 1400,
      double scale = 1,
      int frozenColumns = 1,
      bool paginated = false,
    }) async {
      tester.view.physicalSize = Size(width, 600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
          home: Scaffold(
            body: DataTableView<int>(
              columns: columns,
              rows: const [1, 2],
              frozenColumns: frozenColumns,
              pagination: paginated
                  ? const CatalogPage(
                      items: [1, 2],
                      total: 2,
                      pageIndex: 0,
                      pageSize: 20,
                    )
                  : null,
              onPageChanged: paginated ? (_) {} : null,
            ),
          ),
        ),
      );
    }

    testWidgets('a bare Text cell stays on one line with an ellipsis', (
      tester,
    ) async {
      await pumpAt(
        tester,
        columns: [
          DataTableColumn<int>(
            label: 'Producto',
            cellBuilder: (context, i) =>
                Text('MANGO DE REPUESTO PARA HACHA TRUPER $i'),
          ),
        ],
        width: 300,
      );

      final text = tester.widget<RichText>(
        find.descendant(
          of: find.byType(Text).at(1),
          matching: find.byType(RichText),
        ),
      );
      expect(text.maxLines, 1);
      expect(text.softWrap, isFalse);
      expect(text.overflow, TextOverflow.ellipsis);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a header is one line, with its label as a tooltip', (
      tester,
    ) async {
      await pumpAt(tester, columns: columns());

      expect(find.byTooltip('ID'), findsOneWidget);
      final header = tester.widget<Text>(find.text('ID'));
      expect(header.maxLines, 1);
      expect(header.overflow, TextOverflow.ellipsis);
    });

    testWidgets('rows and fixed widths grow with the text size', (
      tester,
    ) async {
      final cols = [
        ...columns(),
        DataTableColumn<int>(
          label: 'Estado',
          fixedWidth: 100,
          cellBuilder: (context, i) => const Text('Confirmada'),
        ),
      ];
      await pumpAt(tester, columns: cols, scale: 1.3);

      final table = tester.widget<DataTable2>(find.byType(DataTable2));
      expect(table.dataRowHeight, closeTo(44 * 1.3, 0.01));
      expect(table.headingRowHeight, closeTo(48 * 1.3, 0.01));
      expect(
        (table.columns.last as DataColumn2).fixedWidth,
        closeTo(130, 0.01),
      );
    });

    /// Whether [finder]'s text is laid out whole: on one line, no ellipsis.
    void expectWhole(WidgetTester tester, Finder finder) {
      final paragraph = tester.renderObject<RenderParagraph>(finder);
      expect(
        paragraph.getMaxIntrinsicWidth(double.infinity),
        lessThanOrEqualTo(paragraph.size.width + 0.01),
      );
    }

    testWidgets('a timestamp column fits its widest value and its label, '
        'beside wide text columns and at a larger text size (#368)', (
      tester,
    ) async {
      await pumpAt(
        tester,
        width: 1280,
        scale: 1.3,
        columns: [
          ...columns(),
          DataTableColumn<int>.timestamp(
            label: 'Departure',
            size: ColumnSize.S,
            text: (i) => i == 1 ? '2026-12-08 12:43' : '—',
          ),
          DataTableColumn<int>.timestamp(
            label: 'Date',
            size: ColumnSize.S,
            text: (i) => '2026-12-08',
          ),
        ],
      );

      expectWhole(tester, find.text('2026-12-08 12:43'));
      expectWhole(tester, find.text('2026-12-08').first);
      expectWhole(tester, find.text('Departure'));
    });

    testWidgets('a timestamp column with its own fixedWidth keeps it', (
      tester,
    ) async {
      await pumpAt(
        tester,
        columns: [
          ...columns(),
          DataTableColumn<int>.timestamp(
            label: 'Date',
            fixedWidth: 90,
            text: (i) => '2026-12-08 12:43',
          ),
        ],
      );

      final table = tester.widget<DataTable2>(find.byType(DataTable2));
      expect((table.columns.last as DataColumn2).fixedWidth, 90);
    });

    testWidgets('a smaller text size keeps the normal layout', (tester) async {
      await pumpAt(tester, columns: columns(), scale: 0.9);

      final table = tester.widget<DataTable2>(find.byType(DataTable2));
      expect(table.dataRowHeight, 44);
    });

    testWidgets('too narrow to fit, the identifying columns freeze while the '
        'rest scrolls sideways', (tester) async {
      await pumpAt(tester, columns: columns(), width: 200, frozenColumns: 2);

      expect(
        tester.widget<DataTable2>(find.byType(DataTable2)).fixedLeftColumns,
        2,
      );
      expect(tester.takeException(), isNull);
    });

    List<DataTableColumn<int>> figures(int count, {double? nameMin}) => [
      DataTableColumn<int>(
        label: 'Name',
        minWidth: nameMin,
        cellBuilder: (_, i) => Text('n$i'),
      ),
      for (var c = 0; c < count; c++)
        DataTableColumn<int>(
          label: 'F$c',
          numeric: true,
          fixedWidth: 100,
          cellBuilder: (_, i) => Text('$c-$i'),
        ),
    ];

    testWidgets('many fixed columns do not widen the frozen one (#523)', (
      tester,
    ) async {
      await pumpAt(tester, columns: figures(40), width: 900);
      expect(tester.takeException(), isNull);
      final next = tester.getTopLeft(find.text('F0')).dx;
      expect(next, lessThan(250));

      await pumpAt(tester, columns: figures(40, nameMin: 200), width: 900);
      expect(tester.takeException(), isNull);
      final table = tester.widget<DataTable2>(find.byType(DataTable2));
      expect((table.columns.first as DataColumn2).fixedWidth, 200);
    });

    testWidgets('only fixed columns: the naming one takes the space left '
        '(#524), unless the table scrolls', (tester) async {
      List<DataTableColumn<int>> fixed() => figures(3).skip(1).toList();
      await pumpAt(tester, columns: fixed(), width: 900);
      double? first() =>
          (tester.widget<DataTable2>(find.byType(DataTable2)).columns.first
                  as DataColumn2)
              .fixedWidth;
      expect(first(), isNull);

      await pumpAt(tester, columns: fixed(), width: 300);
      expect(first(), 100);
      expect(tester.takeException(), isNull);
    });

    testWidgets('frozen columns get a band of their own: the heading tint, a '
        'darker corner and a divider on their right edge', (tester) async {
      await pumpAt(tester, columns: columns(), width: 200);

      final table = tester.widget<DataTable2>(find.byType(DataTable2));
      final scheme = Theme.of(
        tester.element(find.byType(DataTable2)),
      ).colorScheme;
      expect(table.fixedColumnsColor, scheme.surfaceContainer);
      expect(table.fixedCornerColor, scheme.surfaceContainerHigh);
      expect(table.border?.right.color, scheme.outlineVariant);
      expect(table.border?.right.style, BorderStyle.solid);
      expect(table.border?.verticalInside, BorderSide.none);
      expect(table.border?.horizontalInside, BorderSide.none);
    });

    testWidgets('a table that fits has no frozen band or divider', (
      tester,
    ) async {
      await pumpAt(tester, columns: columns());

      final table = tester.widget<DataTable2>(find.byType(DataTable2));
      expect(table.fixedLeftColumns, 0);
      expect(table.fixedColumnsColor, isNull);
      expect(table.fixedCornerColor, isNull);
      expect(table.border, isNull);
    });

    testWidgets('paginated and too narrow, the first column freezes', (
      tester,
    ) async {
      await pumpAt(tester, columns: columns(), width: 200, paginated: true);

      expect(
        tester
            .widget<PaginatedDataTable2>(find.byType(PaginatedDataTable2))
            .fixedLeftColumns,
        1,
      );
      final table = tester.widget<PaginatedDataTable2>(
        find.byType(PaginatedDataTable2),
      );
      final scheme = Theme.of(
        tester.element(find.byType(PaginatedDataTable2)),
      ).colorScheme;
      expect(table.fixedColumnsColor, scheme.surfaceContainer);
      expect(table.fixedCornerColor, scheme.surfaceContainerHigh);
      expect(table.border?.right.color, scheme.outlineVariant);
    });
  });

  group('rowTappable (spec 086)', () {
    Future<List<int>> pumpTable(
      WidgetTester tester, {
      bool Function(int item)? rowTappable,
    }) async {
      final taps = <int>[];
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DataTableView<int>(
              columns: [
                DataTableColumn<int>.text(label: 'ID', text: (i) => 'ID-$i'),
              ],
              rows: const [1, 2],
              onRowTap: taps.add,
              rowTappable: rowTappable,
            ),
          ),
        ),
      );
      return taps;
    }

    List<DataRow> rows(WidgetTester tester) =>
        tester.widget<DataTable2>(find.byType(DataTable2)).rows;

    testWidgets('null keeps every row tappable', (tester) async {
      final taps = await pumpTable(tester);

      expect(rows(tester).every((r) => r.onSelectChanged != null), isTrue);
      await tester.tap(find.text('ID-1'));
      await tester.tap(find.text('ID-2'));
      expect(taps, [1, 2]);
    });

    testWidgets('a row it returns false for ignores taps, with no hover '
        'cursor and no chevron', (tester) async {
      final taps = await pumpTable(tester, rowTappable: (i) => i != 2);

      expect(rows(tester)[0].onSelectChanged, isNotNull);
      // No select callback: the row gets no ink, tap or click cursor.
      expect(rows(tester)[1].onSelectChanged, isNull);
      await tester.tap(find.text('ID-2'));
      await tester.tap(find.text('ID-1'));
      expect(taps, [1]);
      expect(find.byIcon(Icons.chevron_right), findsNothing);
    });
  });
}
