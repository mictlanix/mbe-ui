import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/core/widgets/kpi_tiles.dart';
import 'package:mbe_ui/features/accounts/domain/entities/collection_performance.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/receivables_summary_controller.dart';

import '../../../unit/features/accounts/collection_fixtures.dart';
import '../../../unit/features/accounts/fake_receivables_repository.dart';
import '../../../unit/features/accounts/receivables_fixtures.dart';
import 'receivables_harness.dart';

/// Cuentas por cobrar's collection figures (spec 088 US1, T014).
void main() {
  late ReceivablesHarness harness;
  setUp(() => harness = ReceivablesHarness());

  // Wide enough for the four cards and the group on one row.
  const wide = Size(1800, 1000);
  final admin = ReceivablesHarness.user(rights: const {}, administrator: true);

  String text(WidgetTester tester, String k) =>
      tester.widget<Text>(key(k)).data!;
  String path(GoRouter router) => currentRouteUri(router).toString();
  Finder next() => key('receivables_totals_buckets_next');

  testWidgets('the five figures and the changes render for the default '
      'period, last month', (tester) async {
    await harness.pump(tester, who: admin, surface: wide);

    expect(text(tester, 'receivables_kpi_dso'), '41.25 días');
    expect(find.text('DSO · noviembre de 2026'), findsOneWidget);
    expect(find.text('2 días vs periodo anterior'), findsOneWidget);
    expect(text(tester, 'receivables_kpi_cei'), '84.20 %');
    expect(find.text('CEI · noviembre de 2026'), findsOneWidget);
    expect(find.text('3.10 pts vs periodo anterior'), findsOneWidget);
    expect(harness.analytics.collectionCalls, [const CollectionKey()]);

    // The three amounts are the group's last three entries.
    for (var i = 0; i < 5; i++) {
      await tester.tap(next());
      await tester.pumpAndSettle();
    }
    expect(text(tester, 'receivables_kpi_due'), contains('200,000.00'));
    await tester.tap(next());
    await tester.pumpAndSettle();
    expect(
      text(tester, 'receivables_kpi_due_collected'),
      contains('168,400.00'),
    );
    await tester.tap(next());
    await tester.pumpAndSettle();
    expect(
      text(tester, 'receivables_kpi_credit_sales'),
      contains('310,000.00'),
    );
  });

  testWidgets('one row: Adeudo, Vencido, DSO, CEI, then the group, which '
      'pages across all eight entries', (tester) async {
    // The test font's glyphs are a full em wide, so the row needs room.
    await harness.pump(tester, who: admin, surface: const Size(2800, 1000));

    final cards = find.descendant(
      of: key('receivables_totals'),
      matching: find.byType(KpiTileCard),
    );
    expect(cards, findsNWidgets(5));
    final tops = {for (var i = 0; i < 5; i++) tester.getRect(cards.at(i)).top};
    expect(tops, hasLength(1));
    final lefts = [
      for (final k in [
        'receivables_totals_owed',
        'receivables_totals_overdue',
        'receivables_kpi_dso',
        'receivables_kpi_cei',
        'receivables_totals_current',
      ])
        tester.getTopLeft(key(k)).dx,
    ];
    expect([...lefts]..sort(), lefts);

    final entries = [
      'receivables_totals_current',
      'receivables_totals_1_30',
      'receivables_totals_31_60',
      'receivables_totals_61_90',
      'receivables_totals_90_plus',
      'receivables_kpi_due',
      'receivables_kpi_due_collected',
      'receivables_kpi_credit_sales',
    ];
    for (final (i, k) in entries.indexed) {
      if (i > 0) {
        await tester.tap(next());
        await tester.pumpAndSettle();
      }
      expect(
        find.descendant(
          of: key('receivables_totals_buckets'),
          matching: key(k),
        ),
        findsOneWidget,
        reason: k,
      );
      expect(
        text(tester, 'receivables_totals_buckets_position'),
        '${i + 1} / 8',
      );
    }
    expect(tester.widget<IconButton>(next()).onPressed, isNull);
  });

  testWidgets('Saldo al shows the day, and Hoy clears it from the address '
      '(mbe-api#388)', (tester) async {
    final router = await harness.pump(
      tester,
      who: admin,
      surface: wide,
      location: '/sales/receivables?as-of=2026-11-30',
    );
    await tester.tap(key('receivables_filters_button'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: key('receivables_as_of'),
        matching: find.text('2026-11-30'),
      ),
      findsOneWidget,
    );
    await tester.tap(key('receivables_as_of_today'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('filter_sheet_apply_button')));
    await tester.pumpAndSettle();
    expect(path(router), '/sales/receivables');
    expect(harness.repository.listCalls.last.asOf, isNull);
  });

  testWidgets('choosing another period names it in the labels, asks once, '
      'and keeps the page', (tester) async {
    harness.repository.pageResult = defaultPage(
      items: [
        for (var i = 0; i < receivablesPageSize; i++)
          domainSummary(partyId: 100 + i, name: 'Cliente $i'),
      ],
      total: 120,
    );
    final router = await harness.pump(
      tester,
      who: admin,
      surface: wide,
      location: '/sales/receivables?page=2',
    );
    final listCalls = harness.repository.listCalls.length;

    await tester.tap(key('receivables_filters_button'));
    await tester.pumpAndSettle();
    await tester.tap(key('receivables_collection_period'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Últimos 3 meses').last);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('filter_sheet_apply_button')));
    await tester.pumpAndSettle();
    expect(path(router), '/sales/receivables?page=2&collection=3m');
    expect(harness.analytics.collectionCalls, [
      const CollectionKey(),
      const CollectionKey(collectionPeriod: CollectionPeriod.lastMonths(3)),
    ]);
    // The list did not reload for it.
    expect(harness.repository.listCalls, hasLength(listCalls));

    expect(find.text('DSO · Últimos 3 meses'), findsOneWidget);
  });

  testWidgets('a page change, a sort or "Solo vencidos" do not ask again', (
    tester,
  ) async {
    harness.repository.pageResult = defaultPage(
      items: [
        for (var i = 0; i < receivablesPageSize; i++)
          domainSummary(partyId: 100 + i, name: 'Cliente $i'),
      ],
      total: 120,
    );
    final router = await harness.pump(tester, who: admin, surface: wide);

    for (final location in [
      '/sales/receivables?page=2',
      '/sales/receivables?sort=oldest',
      '/sales/receivables?overdue=1',
    ]) {
      router.go(location);
      await tester.pumpAndSettle();
    }
    expect(harness.analytics.collectionCalls, hasLength(1));
  });

  testWidgets('a collection in the address is read', (tester) async {
    await harness.pump(
      tester,
      who: admin,
      surface: wide,
      location: '/sales/receivables?collection=2026-03',
    );

    expect(
      harness.analytics.collectionCalls.single.collectionPeriod,
      const CollectionPeriod.month(2026, 3),
    );
    expect(find.text('DSO · marzo de 2026'), findsOneWidget);
  });

  testWidgets('a null DSO reads "—" with its reason', (tester) async {
    harness.analytics.collectionResult = aCollectionWithoutDso();
    await harness.pump(tester, who: admin, surface: wide);

    expect(text(tester, 'receivables_kpi_dso'), '—');
    expect(
      find.byTooltip('Sin ventas a crédito en el periodo'),
      findsOneWidget,
    );
  });

  testWidgets('while loading the figures read "—" and the list is there', (
    tester,
  ) async {
    final pending = Completer<CollectionPerformance>();
    harness.analytics.collectionHandler = (_) => pending.future;
    await harness.pump(tester, who: admin, surface: wide);

    expect(text(tester, 'receivables_kpi_dso'), '—');
    expect(key('receivables_row_7'), findsOneWidget);
    pending.complete(aCollectionPerformance());
    await tester.pumpAndSettle();
    expect(text(tester, 'receivables_kpi_dso'), '41.25 días');
  });

  testWidgets('a failed collection query leaves the list and the other tiles '
      'working, and a tap retries', (tester) async {
    var fail = true;
    harness.analytics.collectionHandler = (_) async {
      if (fail) throw const AppError.server();
      return aCollectionPerformance();
    };
    await harness.pump(tester, who: admin, surface: wide);

    expect(text(tester, 'receivables_kpi_dso'), '—');
    expect(text(tester, 'receivables_kpi_cei'), '—');
    expect(
      find.byTooltip('No se pudo cargar. Toca para reintentar.'),
      findsWidgets,
    );
    expect(text(tester, 'receivables_totals_owed'), contains('147,420.00'));
    expect(key('receivables_row_7'), findsOneWidget);

    fail = false;
    await tester.tap(key('receivables_kpi_dso'));
    await tester.pumpAndSettle();
    expect(harness.analytics.collectionCalls, hasLength(2));
    expect(text(tester, 'receivables_kpi_dso'), '41.25 días');
  });

  testWidgets("a branch-scoped user's figures are the fake's, asked for "
      'their own branch', (tester) async {
    harness.analytics.collectionResult = aCollectionWithoutDso();
    await harness.pump(
      tester,
      who: ReceivablesHarness.user(facilityId: 51),
      surface: wide,
      location: '/sales/receivables?facility=99',
    );

    expect(harness.analytics.collectionCalls.single.facilityId, 51);
    expect(text(tester, 'receivables_kpi_cei'), '84.20 %');
  });

  testWidgets('without 18 or 46 the collection set and its facet are absent', (
    tester,
  ) async {
    // The summary itself is gated at the route; here only the collection
    // gate is under test, so 18 is held without its read bit.
    await harness.pump(
      tester,
      who: ReceivablesHarness.user(
        rights: const {
          SystemObject.accountsReceivable: 4,
          SystemObject.customerPayments: 6,
        },
      ),
      surface: wide,
    );

    expect(key('receivables_totals'), findsOneWidget);
    for (final k in [
      'receivables_kpi_dso',
      'receivables_kpi_cei',
      'receivables_kpi_due',
      'receivables_kpi_due_collected',
      'receivables_kpi_credit_sales',
    ]) {
      expect(key(k), findsNothing, reason: k);
    }
    expect(harness.analytics.collectionCalls, isEmpty);

    await tester.tap(key('receivables_filters_button'));
    await tester.pumpAndSettle();
    expect(key('receivables_collection_period'), findsNothing);
  });

  testWidgets('46 alone shows the collection set', (tester) async {
    await harness.pump(
      tester,
      who: ReceivablesHarness.user(
        rights: const {
          SystemObject.accountsReceivable: 4,
          SystemObject.customerDebtReport: 2,
        },
      ),
      surface: wide,
    );

    expect(key('receivables_kpi_dso'), findsOneWidget);
  });
}
