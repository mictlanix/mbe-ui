import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/core/design/text_scale.dart';
import 'package:mbe_ui/features/sales/domain/entities/payments_summary.dart';

import 'payments_list_screen_test.dart';

/// Spec 089 US7 (T033, Pagos): at the largest text size, on a phone and on a
/// desktop, the summary neither overflows nor cuts a figure, and the phone is
/// one vertical scroll (constitution §V, §VI).
void main() {
  late PaymentsMocks mocks;
  late SummaryFakes fakes;

  const phone = Size(390, 844);
  const desktop = Size(1280, 1000);
  const longBranch =
      'Sucursal Comercializadora de Materiales para la Construcción del '
      'Norte de México';
  const period = '/sales/payments?date-from=2025-03-01&date-to=2025-03-31';

  setUp(() {
    mocks = PaymentsMocks();
    fakes = SummaryFakes();
    stubPayments(mocks.payments, [
      for (var i = 1; i <= 5; i++) testPayment(id: i),
    ]);
    stubSearch(mocks.payments, [testPayment()]);
  });

  void useExtraLargeText(WidgetTester tester) {
    tester.platformDispatcher.textScaleFactorTestValue =
        TextSizeLevel.extraLarge.factor;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  }

  Finder byKey(String k) => find.byKey(Key(k));

  /// A summary with the biggest amounts and every caption part.
  PaymentsSummary big({bool branches = false}) => PaymentsSummary(
    payments: 1234567,
    collected: '1234567890.12',
    refundsPaidOut: '987654321.00',
    rows: [
      SummaryRow(
        value: branches ? '51' : '1',
        label: longBranch,
        payments: 1234567,
        collected: '1234567890.12',
      ),
    ],
    others: const SummaryRow(
      value: '',
      label: 'Otros',
      payments: 2,
      collected: '40.00',
    ),
    branchOnly: true,
  );

  for (final surface in [phone, desktop]) {
    final name = surface == phone ? 'phone' : 'desktop';

    testWidgets('$name: the strip at the largest text does not overflow', (
      tester,
    ) async {
      useExtraLargeText(tester);
      fakes.summary.result = big();
      await pumpPaymentsSummary(
        tester,
        mocks,
        fakes,
        surface: surface,
        initialLocation: '$period&verified=true&search=ace',
      );

      expect(tester.takeException(), isNull);
      expect(byKey('payments_summary'), findsOneWidget);
      expect(byKey('payments_summary_caption'), findsOneWidget);
      // Amounts are whole: never cut with an ellipsis.
      expect(find.text(r'$1,234,567,890.12'), findsWidgets);
      expect(find.text(r'$987,654,321.00'), findsOneWidget);
      if (surface == phone) {
        expect(byKey('payments_compact_scroll'), findsOneWidget);
      }
    });

    testWidgets('$name: by branch, a long branch name does not overflow', (
      tester,
    ) async {
      useExtraLargeText(tester);
      fakes.summary.branchResult = big(branches: true);
      await pumpPaymentsSummary(
        tester,
        mocks,
        fakes,
        surface: surface,
        user: summaryUser(editor: true, administrator: true),
        // Exportar… shows beside the scope switch and Registrar pago: with
        // larger text it takes its icon form so the action bar fits.
        initialLocation: '$period&scope=all&resumen=sucursal',
      );

      expect(tester.takeException(), isNull);
      expect(byKey('payments_summary'), findsOneWidget);
      expect(byKey('payments_export'), findsOneWidget);
    });

    testWidgets('$name: without a period or after a failure nothing '
        'overflows', (tester) async {
      useExtraLargeText(tester);
      await pumpPaymentsSummary(
        tester,
        mocks,
        fakes,
        surface: surface,
        initialLocation: '/sales/payments',
      );
      expect(tester.takeException(), isNull);
      expect(byKey('payments_summary_needs_period'), findsOneWidget);
    });
  }

  testWidgets('phone: the whole screen is one vertical scroll, down to the '
      'table', (tester) async {
    useExtraLargeText(tester);
    fakes.summary.result = big();
    await pumpPaymentsSummary(
      tester,
      mocks,
      fakes,
      surface: phone,
      initialLocation: '$period&verified=true&search=ace',
    );

    final scroll = tester.state<ScrollableState>(
      find
          .descendant(
            of: byKey('payments_compact_scroll'),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(scroll.position.maxScrollExtent, greaterThan(0));

    await tester.drag(byKey('payments_compact_scroll'), const Offset(0, -3000));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(byKey('payments_table'), findsOneWidget);
  });

  testWidgets('phone: the failed summary and the empty list fit', (
    tester,
  ) async {
    useExtraLargeText(tester);
    fakes.summary.handler = (_) async => throw StateError('boom');
    stubPayments(mocks.payments, const []);
    await pumpPaymentsSummary(tester, mocks, fakes, surface: phone);

    expect(tester.takeException(), isNull);
    expect(byKey('payments_summary_failed'), findsOneWidget);
    expect(byKey('payments_compact_scroll'), findsOneWidget);
  });
}
