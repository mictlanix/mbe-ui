import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/widgets/kpi_tiles.dart';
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

  // Wide enough for six cards on one row in the test font, whose glyphs are a
  // full em wide.
  const wide = Size(2600, 1000);

  Finder cardsIn(String row) =>
      find.descendant(of: key(row), matching: find.byType(KpiTileCard));
  List<Rect> rectsIn(WidgetTester tester, String row) => [
    for (final e in cardsIn(row).evaluate())
      tester.getRect(find.byWidget(e.widget)),
  ];

  // The bucket card shows one bucket; the others are out of the tree.
  const bucketKeys = ['1_30', '31_60', '61_90', '90_plus'];
  void expectBucket(String shown) {
    for (final k in bucketKeys) {
      expect(
        key('receivable_account_bucket_$k'),
        k == shown ? findsOneWidget : findsNothing,
        reason: k,
      );
    }
  }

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
    expect(text('receivable_account_utilization'), '113.41 %');
    expect(text('receivable_account_available'), contains('0.00'));
    expect(text('receivable_account_oldest'), '2026-08-14');
    expect(text('receivable_account_bucket_current'), contains('56,200.00'));
    final amounts = ['30,000.00', '10,200.00', '0.00', '0.00'];
    for (final (i, k) in bucketKeys.indexed) {
      if (i > 0) {
        await tester.tap(key('receivable_account_buckets_next'));
        await tester.pump();
      }
      expect(text('receivable_account_bucket_$k'), contains(amounts[i]));
    }
  });

  group('two rows of tiles (#476)', () {
    testWidgets('six cards, then five below them', (tester) async {
      await pumpHeader(tester, surface: wide);

      expect(cardsIn('receivable_account_figures'), findsNWidgets(6));
      expect(cardsIn('receivable_account_details'), findsNWidgets(5));
      expect(
        tester.getTopLeft(key('receivable_account_details')).dy,
        greaterThan(tester.getBottomLeft(key('receivable_account_figures')).dy),
      );
      final row1 = rectsIn(tester, 'receivable_account_figures');
      final row2 = rectsIn(tester, 'receivable_account_details');
      // Each row is a single line.
      expect(row1.map((r) => r.top).toSet(), hasLength(1));
      expect(row2.map((r) => r.top).toSet(), hasLength(1));
    });

    for (final (name, surface) in [
      ('filled', wide),
      ('wrapped', const Size(1400, 1000)),
    ]) {
      testWidgets('the columns line up, $name', (tester) async {
        await pumpHeader(tester, surface: surface);

        final row1 = rectsIn(tester, 'receivable_account_figures');
        final row2 = rectsIn(tester, 'receivable_account_details');
        // The first four cards of each row share their columns.
        for (var i = 0; i < 4; i++) {
          expect(row2[i].left, moreOrLessEquals(row1[i].left), reason: '$i');
          expect(row2[i].width, moreOrLessEquals(row1[i].width), reason: '$i');
        }
        // The bucket card spans two columns, gap included.
        final bucket = tester.getRect(key('receivable_account_buckets'));
        expect(
          bucket.width,
          moreOrLessEquals(2 * row1[0].width + KpiTileRow.spacing),
        );
        if (name == 'filled') {
          expect(bucket.right, moreOrLessEquals(row1.last.right));
        }
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('the overdue card pages through the four ranges with their '
        'long labels', (tester) async {
      await pumpHeader(tester, surface: wide);

      final labels = [
        'Vencido 1–30 días',
        'Vencido 31–60 días',
        'Vencido 61–90 días',
        'Vencido +90 días',
      ];
      for (final (i, k) in bucketKeys.indexed) {
        if (i > 0) {
          await tester.tap(key('receivable_account_buckets_next'));
          await tester.pump();
        }
        expectBucket(k);
        expect(
          find.descendant(
            of: key('receivable_account_buckets'),
            matching: find.text(labels[i]),
          ),
          findsOneWidget,
        );
        expect(
          tester.widget<Text>(key('receivable_account_buckets_position')).data,
          '${i + 1} / 4',
        );
      }
      expect(
        tester
            .widget<IconButton>(key('receivable_account_buckets_next'))
            .onPressed,
        isNull,
      );
    });

    testWidgets('used past the limit carries the warning, the error tone and '
        'the available credit on hover', (tester) async {
      await pumpHeader(tester, surface: wide);

      final card = find.ancestor(
        of: key('receivable_account_utilization'),
        matching: find.byType(KpiTileCard),
      );
      final icon = tester.widget<Icon>(
        find.descendant(of: card, matching: find.byType(Icon)),
      );
      expect(icon.icon, Icons.warning_amber_rounded);
      expect(icon.semanticLabel, 'Sobre el límite');
      final error = Theme.of(tester.element(card)).colorScheme.error;
      expect(icon.color, error);
      expect(
        tester.widget<Text>(key('receivable_account_utilization')).style?.color,
        error,
      );
      final tooltip = tester.widget<Tooltip>(
        find.ancestor(
          of: key('receivable_account_utilization'),
          matching: find.byType(Tooltip),
        ),
      );
      expect(tooltip.message, contains('0.00'));
    });

    testWidgets('used within the limit has no warning', (tester) async {
      await pumpHeader(
        tester,
        surface: wide,
        summary: domainSummary(utilization: '0.5', availableCredit: '42500.00'),
      );

      expect(find.byIcon(Icons.warning_amber_rounded), findsNothing);
      expect(find.byIcon(Icons.data_usage_outlined), findsOneWidget);
    });

    testWidgets('nothing overflows at text scale 2.0 at 1280 px', (
      tester,
    ) async {
      await harness.pumpChild(
        tester,
        Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: const TextScaler.linear(2)),
            child: ReceivableAccountHeader(
              summary: domainSummary(),
              actions: actions,
            ),
          ),
        ),
        surface: const Size(1280, 2400),
      );

      expect(tester.takeException(), isNull);
      expect(key('receivable_account_details'), findsOneWidget);
      expect(key('header_actions'), findsOneWidget);
    });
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

  testWidgets('the actions sit under the tiles', (tester) async {
    await pumpHeader(tester);

    expect(
      find.descendant(
        of: key('receivable_account_actions'),
        matching: key('header_actions'),
      ),
      findsOneWidget,
    );
    expect(
      tester.getTopLeft(key('header_actions')).dy,
      greaterThan(tester.getBottomLeft(key('receivable_account_details')).dy),
    );
  });

  group('compact tier', () {
    testWidgets('folds the second row and the limit and available tiles, and '
        'keeps the actions in view', (tester) async {
      await pumpHeader(tester, surface: const Size(400, 900));

      expect(tester.takeException(), isNull);
      expect(cardsIn('receivable_account_figures'), findsNWidgets(4));
      expect(key('receivable_account_limit'), findsNothing);
      expect(key('receivable_account_available'), findsNothing);
      expect(key('receivable_account_details'), findsNothing);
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
      expect(cardsIn('receivable_account_figures'), findsNWidgets(6));
      expect(key('receivable_account_details'), findsOneWidget);
      expect(key('receivable_account_buckets'), findsOneWidget);
      expect(find.text('Menos detalles'), findsOneWidget);
      expect(tester.takeException(), isNull);
      expect(key('header_actions'), findsOneWidget);

      await tester.tap(key('receivable_account_details_toggle'));
      await tester.pumpAndSettle();
      expect(key('receivable_account_details'), findsNothing);
      expect(key('receivable_account_limit'), findsNothing);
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
