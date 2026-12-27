import 'package:flutter/foundation.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

/// One dimension value of a row. A null [value] is "(none)", shown as
/// "Sin valor"; [label] is the server's.
@immutable
class RowKey {
  const RowKey({required this.dimension, this.value, required this.label});

  final api.DimensionKey dimension;
  final String? value;
  final String label;

  @override
  bool operator ==(Object other) =>
      other is RowKey &&
      other.dimension == dimension &&
      other.value == value &&
      other.label == label;

  @override
  int get hashCode => Object.hash(dimension, value, label);
}

/// A row of a result, or its Otros or Total row (empty [keys]). Figures stay
/// the server's decimal strings; an absent key is not shown, a present null
/// is an empty cell, never zero (FR-014).
@immutable
class ExploreRow {
  const ExploreRow({
    this.keys = const [],
    this.values = const {},
    this.share = const {},
    this.comparison,
    this.change,
    this.changePct,
    this.drill = const [],
  });

  final List<RowKey> keys;
  final Map<String, String?> values;
  final Map<String, String?> share;

  /// Null when no comparison was requested.
  final Map<String, String?>? comparison;
  final Map<String, String?>? change;
  final Map<String, String?>? changePct;
  final List<api.AnalyticsFilter> drill;

  @override
  bool operator ==(Object other) =>
      other is ExploreRow &&
      listEquals(other.keys, keys) &&
      mapEquals(other.values, values) &&
      mapEquals(other.share, share) &&
      _nullableMapEquals(other.comparison, comparison) &&
      _nullableMapEquals(other.change, change) &&
      _nullableMapEquals(other.changePct, changePct) &&
      listEquals(other.drill, drill);

  @override
  int get hashCode => Object.hash(keys.length, values.length, share.length);
}

bool _nullableMapEquals(Map<String, String?>? a, Map<String, String?>? b) =>
    a == null || b == null ? a == b : mapEquals(a, b);

/// A query's answer (research R7, R13).
@immutable
class ExploreResult {
  const ExploreResult({
    required this.asOf,
    this.effectiveGrain,
    this.start,
    this.end,
    this.compared,
    this.rows = const [],
    this.others,
    required this.totals,
    this.overlapping = false,
    this.missingMonthEnds = const [],
  });

  final DateTime asOf;

  /// The grain the server used; differs from the requested one for
  /// commissions (R13).
  final api.Grain? effectiveGrain;

  /// The dates the server used (`definition.start`/`end`); a balance at a
  /// date that is not a month-end reads at the previous month-end (spec 088
  /// research R5). Null when not known.
  final DateTime? start;
  final DateTime? end;

  /// [start] and [end] together, or null when either is unknown.
  ({DateTime start, DateTime end})? get served => switch ((start, end)) {
    (final DateTime s, final DateTime e) => (start: s, end: e),
    _ => null,
  };

  /// The comparison period the server read; null without a comparison.
  final ({DateTime start, DateTime end})? compared;

  /// Server order, except aging and due ranges, which come in their order.
  final List<ExploreRow> rows;
  final ExploreRow? others;

  /// Empty keys; carries share, comparison, change and change % like a row.
  final ExploreRow totals;

  /// Rows may overlap, so they need not add up to the total (FR-013).
  final bool overlapping;

  /// Receivable month-ends never recorded: figures read there are null (#556).
  final List<DateTime> missingMonthEnds;

  /// `cost_coverage` from the totals, whether the user chose it or the
  /// request added it hidden; shown when below 1.
  String? get coverage => totals.values['cost_coverage'];

  @override
  bool operator ==(Object other) =>
      other is ExploreResult &&
      other.asOf == asOf &&
      other.effectiveGrain == effectiveGrain &&
      other.start == start &&
      other.end == end &&
      other.compared == compared &&
      listEquals(other.rows, rows) &&
      other.others == others &&
      other.totals == totals &&
      other.overlapping == overlapping &&
      listEquals(other.missingMonthEnds, missingMonthEnds);

  @override
  int get hashCode => Object.hash(asOf, effectiveGrain, rows.length, totals);
}
