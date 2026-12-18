import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:mbe_ui/core/config/formatting_settings.dart';
import 'package:mbe_ui/core/formatting/app_formatters.dart';
import 'package:mbe_ui/core/widgets/kpi_tiles.dart';
import 'package:mbe_ui/features/accounts/domain/entities/collection_performance.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/receivables_totals_strip.dart';
import 'package:mbe_ui/l10n/app_localizations_es.dart';

import 'collection_fixtures.dart';

/// The mapping from the collection figures to their tiles (spec 088 T011):
/// every figure the server's, formatted; nothing derived.
void main() {
  final l10n = AppLocalizationsEs();
  late AppFormatters fmt;
  final today = DateTime(2026, 12, 18);

  setUpAll(() async {
    await initializeDateFormatting();
    fmt = AppFormatters(
      locale: const Locale('es', 'MX'),
      settings: const FormattingSettings(),
    );
  });

  ({
    KpiTile dso,
    KpiTile cei,
    KpiTile due,
    KpiTile dueCollected,
    KpiTile creditSales,
  })
  tiles(AsyncValue<CollectionPerformance> value, {void Function()? onRetry}) =>
      collectionKpiTiles(
        collection: value,
        periodLabel: 'noviembre de 2026',
        fmt: fmt,
        l10n: l10n,
        onRetry: onRetry,
      );

  test('a full period: days, a percentage, amounts and the changes', () {
    final t = tiles(AsyncData(aCollectionPerformance()));

    expect(t.dso.value, '41.25 días');
    expect(t.dso.label, 'DSO · noviembre de 2026');
    expect(t.dso.change?.text, '2 días vs periodo anterior');
    expect(t.dso.change?.direction, KpiChangeDirection.down);
    expect(t.dso.tooltip, contains('2026-11-01 – 2026-11-30'));
    expect(t.dso.onTap, isNull);

    expect(t.cei.value, '84.20 %');
    expect(t.cei.label, 'CEI · noviembre de 2026');
    expect(t.cei.change?.text, '3.10 pts vs periodo anterior');
    expect(t.cei.change?.direction, KpiChangeDirection.up);

    expect(t.due.value, r'$200,000.00');
    expect(t.due.label, 'Vencía en el periodo');
    expect(t.dueCollected.value, r'$168,400.00');
    expect(t.dueCollected.label, 'Cobrado de lo que vencía');
    expect(t.creditSales.value, r'$310,000.00');
    expect(t.creditSales.label, 'Ventas a crédito');
  });

  test('a null DSO reads "—" and says there were no credit sales', () {
    final t = tiles(AsyncData(aCollectionWithoutDso()));

    expect(t.dso.value, emptyValuePlaceholder);
    expect(t.dso.tooltip, 'Sin ventas a crédito en el periodo');
    expect(t.dso.change, isNull);
    expect(t.cei.value, '84.20 %');
  });

  test('while loading every value reads "—" and nothing is tappable', () {
    final t = tiles(const AsyncLoading(), onRetry: () {});

    for (final tile in [t.dso, t.cei, t.due, t.dueCollected, t.creditSales]) {
      expect(tile.value, emptyValuePlaceholder);
      expect(tile.onTap, isNull);
      expect(tile.change, isNull);
    }
  });

  test('a failure reads "—" with a retry tooltip, and a tap retries', () {
    var retried = 0;
    final t = tiles(
      AsyncError(Exception('boom'), StackTrace.empty),
      onRetry: () => retried++,
    );

    for (final tile in [t.dso, t.cei, t.due, t.dueCollected, t.creditSales]) {
      expect(tile.value, emptyValuePlaceholder);
      expect(tile.tooltip, 'No se pudo cargar. Toca para reintentar.');
    }
    t.cei.onTap!();
    expect(retried, 1);
  });

  group('the period in the labels', () {
    String label(CollectionPeriod p) =>
        collectionPeriodLabel(p, today, fmt, l10n);

    test('last month and a chosen month name the month', () {
      expect(label(const CollectionPeriod.lastMonth()), 'noviembre de 2026');
      expect(label(const CollectionPeriod.month(2026, 3)), 'marzo de 2026');
    });

    test('this month names today, and a span its months', () {
      expect(
        label(const CollectionPeriod.thisMonth()),
        'Este mes (al 2026-12-18)',
      );
      expect(label(const CollectionPeriod.lastMonths(6)), 'Últimos 6 meses');
    });
  });
}
