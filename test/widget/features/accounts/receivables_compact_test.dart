import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/access/user.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/core/widgets/fact_strip_row.dart';
import 'package:mbe_ui/core/widgets/kpi_tiles.dart';
import 'package:mbe_ui/features/accounts/domain/entities/collection_performance.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/receivables_paths.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/receivables_summary_controller.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/receivables_summary_screen.dart';
import 'package:mbe_ui/features/analytics/domain/entities/customer360.dart';
import 'package:mbe_ui/features/analytics/domain/receivables_detail_link.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';

import '../../../unit/features/accounts/collection_fixtures.dart';
import '../../../unit/features/accounts/fake_receivables_repository.dart';
import '../../../unit/features/accounts/receivables_fixtures.dart';
import 'receivables_harness.dart';

/// Cuentas por cobrar at the compact tier (spec 088 US7, T035): one strip of
/// wrapping facts with the aging figures then the five collection ones, the
/// drill-down taps as on the regular tier, Exportar… in its compact form and
/// the 360 column last.
void main() {
  late ReceivablesHarness harness;
  setUp(() => harness = ReceivablesHarness());

  const phone = Size(360, 800);
  final today = ReceivablesHarness.today;

  // SalesOrders (7) and AccountsReceivable (18) read: the drill-down's rights.
  final drill = ReceivablesHarness.user(
    rights: const {
      SystemObject.accountsReceivable: 2,
      SystemObject.salesOrders: 2,
    },
  );

  Future<GoRouter> pump(
    WidgetTester tester, {
    String location = receivablesPath,
    User? who,
  }) async {
    final router = GoRouter(
      initialLocation: location,
      routes: [
        GoRoute(
          path: receivablesPath,
          builder: (_, s) => Scaffold(
            body: ReceivablesSummaryScreen(query: ListQuery.fromUri(s.uri)),
          ),
        ),
        GoRoute(
          path: analyticsDetailPath,
          builder: (_, _) =>
              const Scaffold(body: Text('detail', key: Key('detail_stand_in'))),
        ),
      ],
    );
    await harness.pumpRouter(tester, router, who: who ?? drill, surface: phone);
    return router;
  }

  String text(WidgetTester tester, String k) =>
      tester.widget<Text>(key(k)).data!;
  String uri(GoRouter router) => currentRouteUri(router).toString();

  const aging = [
    'receivables_totals_owed',
    'receivables_totals_overdue',
    'receivables_totals_current',
    'receivables_totals_1_30',
    'receivables_totals_31_60',
    'receivables_totals_61_90',
    'receivables_totals_90_plus',
  ];
  const collection = [
    'receivables_kpi_dso',
    'receivables_kpi_cei',
    'receivables_kpi_due',
    'receivables_kpi_due_collected',
    'receivables_kpi_credit_sales',
  ];

  testWidgets('one strip of facts: the seven aging figures, then the five '
      'collection ones with the regular keys', (tester) async {
    await pump(tester);

    expect(tester.takeException(), isNull);
    expect(find.byType(KpiTileRow), findsNothing);
    final strip = find.byType(FactStripRow);
    expect(strip, findsOneWidget);
    for (final k in [...aging, ...collection]) {
      expect(
        find.descendant(of: strip, matching: key(k)),
        findsOneWidget,
        reason: k,
      );
    }
    // In reading order: a fact follows the one before it on its line, or
    // starts a lower line.
    final rects = [
      for (final k in [...aging, ...collection]) tester.getRect(key(k)),
    ];
    for (var i = 1; i < rects.length; i++) {
      final prev = rects[i - 1];
      final cur = rects[i];
      expect(
        cur.top > prev.top || (cur.top == prev.top && cur.left > prev.left),
        isTrue,
        reason: '${[...aging, ...collection][i]} after the one before',
      );
    }

    expect(text(tester, 'receivables_kpi_dso'), '41.25 días');
    expect(find.text('DSO · noviembre de 2026'), findsOneWidget);
    expect(text(tester, 'receivables_kpi_cei'), '84.20 %');
    expect(text(tester, 'receivables_kpi_due'), contains('200,000.00'));
    expect(
      text(tester, 'receivables_kpi_due_collected'),
      contains('168,400.00'),
    );
    expect(
      text(tester, 'receivables_kpi_credit_sales'),
      contains('310,000.00'),
    );
  });

  testWidgets('while loading the collection facts read "—"', (tester) async {
    final pending = Completer<CollectionPerformance>();
    harness.analytics.collectionHandler = (_) => pending.future;
    await pump(tester);

    for (final k in collection) {
      expect(text(tester, k), '—', reason: k);
    }
    pending.complete(aCollectionPerformance());
    await tester.pumpAndSettle();
    expect(text(tester, 'receivables_kpi_dso'), '41.25 días');
  });

  testWidgets('after a failure they read "—", and a tap retries', (
    tester,
  ) async {
    var fail = true;
    harness.analytics.collectionHandler = (_) async {
      if (fail) throw const AppError.server();
      return aCollectionPerformance();
    };
    await pump(tester);

    for (final k in collection) {
      expect(text(tester, k), '—', reason: k);
    }
    expect(
      find.byTooltip('No se pudo cargar. Toca para reintentar.'),
      findsWidgets,
    );
    expect(text(tester, 'receivables_totals_owed'), contains('147,420.00'));

    fail = false;
    await tester.tap(key('receivables_kpi_cei'));
    await tester.pumpAndSettle();
    expect(harness.analytics.collectionCalls, hasLength(2));
    expect(text(tester, 'receivables_kpi_cei'), '84.20 %');
  });

  group('with 7, the facts open the drill-down as the tiles do', () {
    testWidgets('Vencido: the flag with the branch and agent', (tester) async {
      final router = await pump(
        tester,
        location: '$receivablesPath?facility=51&agent=9',
      );

      await tester.tap(key('receivables_totals_overdue'));
      await tester.pumpAndSettle();

      expect(
        uri(router),
        receivablesDetailLocation(
          asOf: today,
          overdue: true,
          facilityId: 51,
          salesAgentId: 9,
        ),
      );
    });

    for (final (k, range) in [
      ('current', AgingBucket.current),
      ('31_60', AgingBucket.b31_60),
      ('90_plus', AgingBucket.b90Plus),
    ]) {
      testWidgets('$k: its range', (tester) async {
        final router = await pump(tester);

        await tester.ensureVisible(key('receivables_totals_$k'));
        await tester.tap(key('receivables_totals_$k'));
        await tester.pumpAndSettle();

        expect(
          uri(router),
          receivablesDetailLocation(asOf: today, range: range),
        );
      });
    }

    testWidgets('Adeudo opens nothing', (tester) async {
      final router = await pump(tester);

      await tester.tap(key('receivables_totals_owed'));
      await tester.pumpAndSettle();
      expect(uri(router), receivablesPath);
    });
  });

  testWidgets('with 18 and no 7 no fact taps and Exportar… is absent', (
    tester,
  ) async {
    final router = await pump(tester, who: ReceivablesHarness.user());

    expect(key('receivables_export'), findsNothing);
    await tester.tap(key('receivables_totals_overdue'));
    await tester.pumpAndSettle();
    expect(uri(router), receivablesPath);
  });

  testWidgets('Exportar… is the bar\'s compact icon button', (tester) async {
    await pump(tester);

    expect(
      tester.widget(key('receivables_export')),
      isA<IconButton>().having((b) => b.tooltip, 'tooltip', 'Exportar…'),
    );
  });

  testWidgets('the screen is one vertical scroll: the facts scroll away and '
      'the table, sized to its rows, follows them', (tester) async {
    harness.repository.pageResult = defaultPage(
      items: [
        for (var i = 0; i < receivablesPageSize; i++)
          domainSummary(partyId: 100 + i, name: 'Cliente $i'),
      ],
      total: 120,
    );
    await pump(tester);

    expectOneVerticalScroll(tester);

    final page = key('receivables_compact_scroll');
    await tester.drag(page, const Offset(0, -3000));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    // The facts went up off the screen; the table's end, with its footer,
    // is in view: every row is laid out, none scrolls inside the table.
    expect(key('receivables_kpi_dso').hitTestable(), findsNothing);
    expect(
      tester.getRect(key('receivables_table')).bottom,
      lessThanOrEqualTo(phone.height),
    );
    expect(
      key('receivables_row_${100 + receivablesPageSize - 1}').hitTestable(),
      findsOneWidget,
    );
  });

  testWidgets('the 360 icon sits beside the name (#565)', (tester) async {
    await pump(tester);

    expect(tester.takeException(), isNull);
    final table = key('receivables_table');
    final owed = find.descendant(
      of: table,
      matching: key('receivables_owed_7'),
    );
    final open360 = find.descendant(
      of: table,
      matching: key('receivables_360_7'),
    );
    expect(open360, findsOneWidget);
    expect(tester.getTopLeft(open360).dx, lessThan(tester.getTopLeft(owed).dx));
  });
}
