import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/access/user.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/features/analytics/data/fiscal_suppliers_repository_impl.dart';
import 'package:mbe_ui/features/analytics/domain/entities/fiscal_suppliers.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';
import 'package:mbe_ui/features/analytics/presentation/fiscal/fiscal_suppliers_screen.dart';

import '../../../unit/features/analytics/fake_fiscal_suppliers_repository.dart';
import '../../../unit/features/analytics/fiscal_suppliers_fixtures.dart';
import 'analytics_harness.dart';

/// A holder of FiscalDocumentsReport (48) alone, scoped to branch 51.
final _fiscalOnly = AnalyticsHarness.user(
  rights: {SystemObject.fiscalDocumentsReport: 2},
);

/// A holder of ProductsBySupplierReport (75) alone.
final _purchasesOnly = AnalyticsHarness.user(
  rights: {SystemObject.productsBySupplierReport: 2},
);

/// Spec 091 T012: Facturación's KPI row, issuer filter and type table.
void main() {
  late AnalyticsHarness harness;
  late FakeFiscalSuppliersRepository fake;
  Uri? opened;

  setUp(() {
    harness = AnalyticsHarness();
    opened = null;
    fake = FakeFiscalSuppliersRepository();
  });

  Future<GoRouter> pump(
    WidgetTester tester, {
    String location = analyticsFiscalPath,
    User? who,
    Size surface = AnalyticsHarness.desktop,
  }) => harness.pumpRouter(
    tester,
    location: location,
    who: who ?? AnalyticsHarness.admin(),
    surface: surface,
    extraOverrides: [fiscalSuppliersRepositoryProvider.overrideWithValue(fake)],
    routes: [
      GoRoute(
        path: analyticsDetailPath,
        builder: (context, state) {
          opened = state.uri;
          return const Text('detail');
        },
      ),
      GoRoute(
        path: analyticsExplorePath,
        builder: (context, state) {
          opened = state.uri;
          return const Text('explore');
        },
      ),
      GoRoute(
        path: analyticsFiscalPath,
        // The app shell supplies the Scaffold the page sits in.
        builder: (context, state) => Scaffold(
          body: FiscalSuppliersScreen(query: ListQuery.fromUri(state.uri)),
        ),
      ),
    ],
  );

  /// The text of the `Text` carrying [k], or the first inside it.
  String textOf(String k) {
    final w = key(k).evaluate().first.widget;
    if (w is Text) return w.data!;
    return (find
                .descendant(of: key(k), matching: find.byType(Text))
                .evaluate()
                .first
                .widget
            as Text)
        .data!;
  }

  group('the KPI row', () {
    testWidgets('shows the server\'s figures, formatted, and nothing derived', (
      tester,
    ) async {
      // Wide enough for the chips' row in the test font.
      await pump(tester, surface: const Size(2000, 1000));

      expect(key('fiscal_invoicing'), findsOneWidget);
      expect(find.text(r'$469.03'), findsWidgets);
      expect(find.text(r'$74.97'), findsOneWidget);
      expect(find.text(r'$172.43'), findsOneWidget);
      expect(find.text('17'), findsWidgets);
      for (final k in [
        'fiscal_kpi_invoiced',
        'fiscal_kpi_invoices',
        'fiscal_kpi_output_vat',
        'fiscal_kpi_uninvoiced',
        'fiscal_kpi_more',
      ]) {
        expect(key(k), findsOneWidget, reason: k);
      }
      // The last complete month, as the scope line says.
      expect(textOf('fiscal_scope'), '2026-11-01 a 2026-11-30');
      // In the chips' row (#561), and the table without a card (#563).
      expect(
        tester.getCenter(key('fiscal_scope')).dy,
        moreOrLessEquals(
          tester.getCenter(key('fiscal_filters')).dy,
          epsilon: 2,
        ),
      );
      expect(
        find.ancestor(of: key('fiscal_types'), matching: find.byType(Card)),
        findsNothing,
      );
      expect(fake.summaryCalls.single.start, DateTime(2026, 11));
    });

    testWidgets('an issuer drops the sales-side figures and says why', (
      tester,
    ) async {
      await pump(tester, location: '$analyticsFiscalPath?issuer=DRA2110148A1');

      expect(key('fiscal_kpi_invoiced'), findsOneWidget);
      expect(key('fiscal_kpi_uninvoiced'), findsNothing);
      expect(key('fiscal_kpi_more'), findsNothing);
      expect(key('fiscal_issuer_caption'), findsOneWidget);
      expect(fake.summaryCalls.single.issuer, 'DRA2110148A1');
    });

    testWidgets('an empty period reads zeros', (tester) async {
      fake
        ..summaryResult = const InvoicingSummary(
          invoiced: '0.00',
          invoices: 0,
          outputVat: '0.00',
          uninvoicedSales: '0.00',
          coverage: '0',
          lagDays: '0',
        )
        ..typesResult = const DocumentTypeFigures();
      await pump(tester);

      expect(find.text(r'$0.00'), findsWidgets);
      for (final t in FiscalDocumentType.values) {
        expect(key('fiscal_type_${t.wire}_stamped'), findsOneWidget);
      }
      expect(textOf('fiscal_type_invoice_stamped'), '0');
      expect(textOf('fiscal_type_invoice_cancelled'), '0');
    });

    testWidgets('the branch caption shows when the server forced the scope', (
      tester,
    ) async {
      fake.summaryResult = anInvoicingSummary().copyWith(servedFacility: 51);
      await pump(tester, who: _fiscalOnly);
      expect(key('fiscal_branch_caption'), findsOneWidget);
      expect(find.text('Solo tu sucursal'), findsOneWidget);
    });

    testWidgets('no caption when the branch was asked for', (tester) async {
      fake.summaryResult = anInvoicingSummary().copyWith(servedFacility: 51);
      await pump(tester, location: '$analyticsFiscalPath?facility=51');
      expect(key('fiscal_branch_caption'), findsNothing);
    });
  });

  group('the type table', () {
    testWidgets('every type\'s counts and total from the one query', (
      tester,
    ) async {
      await pump(tester);

      expect(key('fiscal_types'), findsOneWidget);
      expect(textOf('fiscal_type_invoice_stamped'), '17');
      expect(textOf('fiscal_type_invoice_cancelled'), '19');
      expect(textOf('fiscal_type_invoice_pending'), '10');
      expect(textOf('fiscal_type_invoice_total'), r'$469.03');
      expect(textOf('fiscal_type_credit_note_stamped'), '2');
      expect(textOf('fiscal_type_credit_note_cancelled'), '3');
      expect(textOf('fiscal_type_credit_note_pending'), '0');
      expect(textOf('fiscal_type_credit_note_total'), r'$40.50');
      expect(textOf('fiscal_type_payment_receipt_stamped'), '0');
      expect(textOf('fiscal_type_payment_receipt_cancelled'), '4');
      // A type with no stamped document has no total.
      expect(textOf('fiscal_type_payment_receipt_total'), '—');
      // No table total row, and no request beyond the query.
      expect(key('fiscal_types_total'), findsNothing);
      expect(fake.typesCalls, hasLength(1));
    });
  });

  group('taps open the documents behind a figure (US2)', () {
    Future<void> tapKey(WidgetTester tester, String k) async {
      await tester.tap(key(k));
      await tester.pumpAndSettle();
    }

    for (final k in [
      'fiscal_kpi_invoiced',
      'fiscal_kpi_invoices',
      'fiscal_kpi_output_vat',
    ]) {
      testWidgets('$k opens the stamped invoices of the period', (
        tester,
      ) async {
        await pump(tester);
        await tapKey(tester, k);

        expect(opened?.path, analyticsDetailPath);
        final q = opened!.queryParameters;
        expect(q['kind'], 'invoices');
        expect(q['from'], '2026-11-01');
        expect(q['to'], '2026-11-30');
        expect(opened!.queryParametersAll['f'], isNull);
      });
    }

    testWidgets('Ventas sin facturar opens the unbilled lines', (tester) async {
      await pump(tester);
      await tapKey(tester, 'fiscal_kpi_uninvoiced');
      expect(opened?.queryParameters['kind'], 'uninvoiced_lines');
    });

    testWidgets('an issuer and a branch travel with the tap', (tester) async {
      await pump(
        tester,
        location: '$analyticsFiscalPath?issuer=DRA2110148A1&facility=51',
      );
      await tapKey(tester, 'fiscal_kpi_invoiced');

      expect(opened!.queryParameters['facility'], '51');
      expect(opened!.queryParametersAll['f'], ['issuer:DRA2110148A1']);
    });

    testWidgets('a Factura count opens its type and status', (tester) async {
      await pump(tester);
      await tapKey(tester, 'fiscal_type_invoice_cancelled');
      expect(opened!.queryParametersAll['f'], [
        'document_type:invoice',
        'document_status:cancelled',
      ]);
    });

    testWidgets('a credit-note count opens its type and status', (
      tester,
    ) async {
      await pump(tester);
      await tapKey(tester, 'fiscal_type_credit_note_stamped');
      expect(opened!.queryParametersAll['f'], [
        'document_type:credit_note',
        'document_status:stamped',
      ]);
    });

    testWidgets('a Pendientes count opens its documents (#539)', (
      tester,
    ) async {
      await pump(tester);
      await tapKey(tester, 'fiscal_type_invoice_pending');
      expect(opened!.queryParametersAll['f'], [
        'document_type:invoice',
        'document_status:pending',
      ]);
    });

    testWidgets('the credit-note Total opens its stamped documents', (
      tester,
    ) async {
      await pump(tester);
      await tapKey(tester, 'fiscal_type_credit_note_total');
      expect(opened!.queryParametersAll['f'], [
        'document_type:credit_note',
        'document_status:stamped',
      ]);
    });

    testWidgets('a Total opens the type\'s stamped documents', (tester) async {
      await pump(tester);
      await tapKey(tester, 'fiscal_type_invoice_total');
      expect(opened!.queryParametersAll['f'], [
        'document_type:invoice',
        'document_status:stamped',
      ]);
    });

    testWidgets('coverage, lag, "—" and zero cells are inert', (tester) async {
      await pump(tester);

      for (final k in [
        // No total, and zero counts: nothing to list.
        'fiscal_type_payment_receipt_total',
        'fiscal_type_payment_receipt_stamped',
        'fiscal_type_credit_note_pending',
      ]) {
        await tester.ensureVisible(key(k));
        await tester.tap(key(k), warnIfMissed: false);
        await tester.pumpAndSettle();
        expect(opened, isNull, reason: k);
      }
      expect(
        find.descendant(
          of: key('fiscal_kpi_coverage'),
          matching: find.byType(InkWell),
        ),
        findsNothing,
      );
      expect(
        find.descendant(
          of: key('fiscal_kpi_lag'),
          matching: find.byType(InkWell),
        ),
        findsNothing,
      );
    });

    testWidgets('a holder of 48 alone sees the figures without taps', (
      tester,
    ) async {
      await pump(tester, who: _fiscalOnly);
      await tester.tap(key('fiscal_kpi_invoiced'));
      await tester.tap(key('fiscal_kpi_uninvoiced'));
      await tester.tap(key('fiscal_type_invoice_stamped'));
      await tester.pumpAndSettle();
      expect(opened, isNull);
    });

    testWidgets('a holder of 23 alone opens documents but not the unbilled '
        'lines', (tester) async {
      await pump(
        tester,
        who: AnalyticsHarness.user(rights: {SystemObject.fiscalDocuments: 2}),
      );
      await tapKey(tester, 'fiscal_kpi_uninvoiced');
      expect(opened, isNull);
      await tapKey(tester, 'fiscal_kpi_invoiced');
      expect(opened?.queryParameters['kind'], 'invoices');
    });
  });

  testWidgets('Abrir en Explorar goes to Explorar, not over the page', (
    tester,
  ) async {
    final router = await pump(tester);
    await tester.ensureVisible(key('fiscal_purchases_explore'));
    await tester.tap(key('fiscal_purchases_explore'));
    await tester.pumpAndSettle();

    expect(opened?.path, analyticsExplorePath);
    // Pushed, the shell keeps this page's title (#636).
    expect(router.canPop(), isFalse);
  });

  group('failures and rights', () {
    testWidgets('a failed summary shows its own banner while the table stays', (
      tester,
    ) async {
      fake.summaryHandler = (_) async => throw const AppError.server();
      await pump(tester);

      expect(key('fiscal_invoicing_error'), findsOneWidget);
      expect(key('fiscal_kpis'), findsNothing);
      expect(key('fiscal_types'), findsOneWidget);

      fake.summaryHandler = null;
      await tester.tap(find.text('Reintentar').first);
      await tester.pumpAndSettle();
      expect(key('fiscal_kpis'), findsOneWidget);
    });

    testWidgets('a holder of the purchases family alone sees no Facturación', (
      tester,
    ) async {
      await pump(tester, who: _purchasesOnly);
      expect(key('fiscal_invoicing'), findsNothing);
      expect(fake.summaryCalls, isEmpty);
    });
  });

  group('the strip', () {
    testWidgets('a preset period changes the address', (tester) async {
      final router = await pump(tester);

      await tester.tap(key('fiscal_period_year'));
      await tester.pumpAndSettle();

      final uri = router.routeInformationProvider.value.uri;
      expect(uri.queryParameters['from'], '2026-01-01');
      expect(uri.queryParameters['to'], '2026-12-16');
      expect(fake.summaryCalls.last.start, DateTime(2026));
    });

    testWidgets('in December the last 12 months stay selected, though they '
        'are this year too (#564)', (tester) async {
      final router = await pump(tester);
      bool selected(String k) =>
          tester.widget<ChoiceChip>(key('fiscal_period_$k')).selected;

      await tester.tap(key('fiscal_period_last12'));
      await tester.pumpAndSettle();
      expect(selected('last12'), isTrue);
      expect(selected('year'), isFalse);
      expect(
        router.routeInformationProvider.value.uri.queryParameters['period'],
        'last-12-months',
      );

      await tester.tap(key('fiscal_period_year'));
      await tester.pumpAndSettle();
      expect(selected('year'), isTrue);
      expect(
        router.routeInformationProvider.value.uri.queryParameters,
        isNot(contains('period')),
      );
    });

    testWidgets('the filters button is absent for a scoped user with one '
        'issuer', (tester) async {
      fake.issuersResult = [(rfc: 'DRA2110148A1', name: 'DISTRIBUIDORA RAMOS')];
      await pump(tester, who: _fiscalOnly);
      expect(key('fiscal_filters'), findsNothing);
    });

    testWidgets('with several issuers it offers them, and choosing one '
        'lives in the address', (tester) async {
      final router = await pump(tester, who: _fiscalOnly);

      expect(key('fiscal_filters'), findsOneWidget);
      await tester.tap(key('fiscal_filters'));
      await tester.pumpAndSettle();
      await tester.tap(key('fiscal_issuer'));
      await tester.pumpAndSettle();
      // A name with its RFC; an issuer without a name is its RFC (#556).
      expect(
        find.text('DRA2110148A1 — DISTRIBUIDORA RAMOS').hitTestable(),
        findsOneWidget,
      );
      await tester.tap(find.text('CAG190523ES5').last);
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('filter_sheet_apply_button')));
      await tester.pumpAndSettle();
      final uri = router.routeInformationProvider.value.uri;
      expect(uri.queryParameters['issuer'], 'CAG190523ES5');
      expect(fake.summaryCalls.last.issuer, 'CAG190523ES5');
    });

    testWidgets('a wide-scope user always has the filters button', (
      tester,
    ) async {
      fake.issuersResult = [(rfc: 'DRA2110148A1', name: 'DISTRIBUIDORA RAMOS')];
      await pump(tester);
      expect(key('fiscal_filters'), findsOneWidget);
    });
  });
}
