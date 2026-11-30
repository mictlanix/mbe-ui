import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/features/accounts/domain/entities/party_account.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/receivable_account_header.dart';

import '../../../unit/features/accounts/receivables_fixtures.dart';
import 'receivables_harness.dart';

void main() {
  late ReceivablesHarness harness;
  setUp(() => harness = ReceivablesHarness());

  const actions = Text('acciones', key: Key('header_actions'));

  Future<void> pumpHeader(
    WidgetTester tester, {
    PartyAccountSummary? summary,
    bool administrator = false,
    Size surface = const Size(1400, 1000),
  }) => harness.pumpChild(
    tester,
    ReceivableAccountHeader(
      summary: summary ?? domainSummary(),
      actions: actions,
    ),
    who: ReceivablesHarness.user(
      rights: administrator
          ? const {}
          : const {SystemObject.accountsReceivable: 2},
      administrator: administrator,
    ),
    surface: surface,
  );

  String Function(String) textOf(WidgetTester tester) =>
      (k) => tester.widget<Text>(key(k)).data!;

  testWidgets('shows the 14 figures the server gives, none recomputed', (
    tester,
  ) async {
    final text = textOf(tester);
    await pumpHeader(tester);

    expect(text('receivable_account_owed'), contains('96,400.00'));
    expect(text('receivable_account_overdue'), contains('40,200.00'));
    expect(text('receivable_account_credit'), contains('1,500.00'));
    expect(text('receivable_account_net'), contains('94,900.00'));
    expect(text('receivable_account_limit'), contains('85,000.00'));
    expect(text('receivable_account_days'), '30');
    expect(key('receivable_account_utilization'), findsOneWidget);
    expect(find.text('113.41 %'), findsOneWidget);
    expect(text('receivable_account_available'), contains('0.00'));
    expect(text('receivable_account_oldest'), '2026-08-14');
    expect(text('receivable_account_bucket_current'), contains('56,200.00'));
    expect(text('receivable_account_bucket_1_30'), contains('30,000.00'));
    expect(text('receivable_account_bucket_31_60'), contains('10,200.00'));
    expect(text('receivable_account_bucket_61_90'), contains('0.00'));
    expect(text('receivable_account_bucket_90_plus'), contains('0.00'));
  });

  testWidgets('a customer with no limit reads "Sin límite" for the limit, the '
      'use and the available credit, and "—" for the days', (tester) async {
    final text = textOf(tester);
    await pumpHeader(
      tester,
      summary: domainSummary(
        creditLimit: null,
        utilization: null,
        availableCredit: null,
      ),
    );

    expect(text('receivable_account_limit'), 'Sin límite');
    expect(text('receivable_account_available'), 'Sin límite');
    expect(find.text('Sin límite'), findsNWidgets(3));
    expect(text('receivable_account_days'), '—');
  });

  testWidgets('a net below zero shows as negative', (tester) async {
    final text = textOf(tester);
    await pumpHeader(
      tester,
      summary: domainSummary(owed: '0.00', credit: '1500.00', net: '-1500.00'),
    );

    expect(text('receivable_account_net'), contains('-'));
  });

  testWidgets('a wide user reads "Todas las sucursales"', (tester) async {
    await pumpHeader(tester, administrator: true);

    expect(
      tester
          .widget<Text>(
            find.descendant(
              of: key('receivable_account_scope'),
              matching: find.byType(Text),
            ),
          )
          .data,
      'Todas las sucursales',
    );
  });

  testWidgets('a scoped user is told that use, available and the statement '
      'include every facility', (tester) async {
    await pumpHeader(tester);

    expect(
      find.text(
        'Uso, disponible y el estado de cuenta consideran todas las '
        'sucursales.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('the actions sit on the third strip', (tester) async {
    await pumpHeader(tester);

    expect(
      find.descendant(
        of: key('receivable_account_buckets'),
        matching: key('header_actions'),
      ),
      findsOneWidget,
    );
  });

  group('compact tier', () {
    testWidgets('folds the limits and buckets, and keeps the actions in '
        'view', (tester) async {
      await pumpHeader(tester, surface: const Size(400, 900));

      expect(tester.takeException(), isNull);
      expect(key('receivable_account_figures'), findsOneWidget);
      expect(key('receivable_account_limits'), findsNothing);
      expect(key('receivable_account_buckets'), findsNothing);
      expect(key('header_actions'), findsOneWidget);
      expect(find.text('Más detalles'), findsOneWidget);
    });

    testWidgets('"Más detalles" opens them and "Menos detalles" folds them', (
      tester,
    ) async {
      await pumpHeader(tester, surface: const Size(400, 900));

      await tester.tap(key('receivable_account_details_toggle'));
      await tester.pumpAndSettle();
      expect(key('receivable_account_limits'), findsOneWidget);
      expect(key('receivable_account_buckets'), findsOneWidget);
      expect(find.text('Menos detalles'), findsOneWidget);
      expect(key('header_actions'), findsOneWidget);

      await tester.tap(key('receivable_account_details_toggle'));
      await tester.pumpAndSettle();
      expect(key('receivable_account_limits'), findsNothing);
      expect(key('header_actions'), findsOneWidget);
    });
  });

  testWidgets('the expanded tier has no disclosure toggle', (tester) async {
    await pumpHeader(tester);

    expect(key('receivable_account_details_toggle'), findsNothing);
  });

  group('the scope line (spec 084 showScopeNote)', () {
    testWidgets('is shown by default, so receivables keep their note', (
      tester,
    ) async {
      await pumpHeader(tester);

      expect(key('receivable_account_scope'), findsOneWidget);
    });

    testWidgets('showScopeNote: false leaves it out, and still shows the '
        'figures and the actions', (tester) async {
      await harness.pumpChild(
        tester,
        ReceivableAccountHeader(
          summary: domainSummary(),
          actions: actions,
          showScopeNote: false,
        ),
      );

      expect(key('receivable_account_scope'), findsNothing);
      expect(key('receivable_account_owed'), findsOneWidget);
      expect(key('header_actions'), findsOneWidget);
    });
  });
}
