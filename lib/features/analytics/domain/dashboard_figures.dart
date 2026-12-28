import 'package:flutter/foundation.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/features/analytics/domain/analytics_family.dart';
import 'package:mbe_ui/features/analytics/domain/explore_definition.dart';

/// How a measure's figure is formatted (research R10). Server decimals stay
/// strings: the UI formats, never computes (FR-012).
enum MeasureUnit {
  money,
  count,
  quantity,
  ratio,

  /// How many times something happens in the period, such as turnover
  /// (#587). The server sends it as a [ratio]; it is not a share.
  times,
  days,
  unknown;

  /// An unrecognised unit is [unknown], never an error.
  static MeasureUnit fromWire(String? value) =>
      values.where((u) => u != unknown && u.name == value).firstOrNull ??
      unknown;
}

/// How a series is drawn. A kind this app doesn't know is [unknown], drawn
/// as a table.
enum ChartKind {
  line,
  bar,
  donut,
  heatmap,
  unknown;

  static ChartKind fromWire(String? value) =>
      values.where((k) => k != unknown && k.name == value).firstOrNull ??
      unknown;
}

/// A point of a KPI's sparkline.
typedef SparklinePoint = ({DateTime date, String? value});

@immutable
class KpiFigure {
  const KpiFigure({
    required this.key,
    this.value,
    this.comparison,
    this.change,
    this.changePct,
    this.sparkline = const [],
    this.drill,
  });

  final String key;
  final String? value;
  final String? comparison;
  final String? change;
  final String? changePct;
  final List<SparklinePoint> sparkline;

  /// The KPI's Explorar definition (research R16): its one measure, its own
  /// dates as a custom period, facility, comparison and VAT. Null when the
  /// server sent no measure this app knows.
  final ExploreDefinition? drill;

  @override
  bool operator ==(Object other) =>
      other is KpiFigure &&
      other.key == key &&
      other.value == value &&
      other.comparison == comparison &&
      other.change == change &&
      other.changePct == changePct &&
      listEquals(other.sparkline, sparkline) &&
      other.drill == drill;

  @override
  int get hashCode => Object.hash(
    key,
    value,
    comparison,
    change,
    changePct,
    sparkline.length,
    drill,
  );
}

/// One dimension value of a row: the dimension, its value (null for none)
/// and the server's label.
@immutable
class SeriesKey {
  const SeriesKey({required this.dimension, this.value, required this.label});

  final api.DimensionKey dimension;
  final String? value;
  final String label;

  @override
  bool operator ==(Object other) =>
      other is SeriesKey &&
      other.dimension == dimension &&
      other.value == value &&
      other.label == label;

  @override
  int get hashCode => Object.hash(dimension, value, label);
}

/// One row of a series. Every map is keyed by measure key; a null comparison,
/// change or share map means the server sent none.
@immutable
class SeriesRow {
  const SeriesRow({
    this.keys = const [],
    this.values = const {},
    this.comparison,
    this.change,
    this.share = const {},
  });

  final List<SeriesKey> keys;
  final Map<String, String?> values;
  final Map<String, String?>? comparison;
  final Map<String, String?>? change;
  final Map<String, String?> share;

  @override
  bool operator ==(Object other) =>
      other is SeriesRow &&
      listEquals(other.keys, keys) &&
      mapEquals(other.values, values) &&
      mapEquals(other.comparison, comparison) &&
      mapEquals(other.change, change) &&
      mapEquals(other.share, share);

  @override
  int get hashCode => Object.hash(keys.length, values.length, share.length);
}

/// A series as the server answered it (`AnalyticsQueryResponse`).
@immutable
class SeriesData {
  const SeriesData({
    this.measures = const [],
    this.grouped = true,
    this.rows = const [],
    this.others,
    this.totals = const SeriesRow(),
  });

  /// The measure keys, first is the one charts draw.
  final List<String> measures;

  /// Whether the series has a dimension. One without it ("Cobrado vs.
  /// vencido") never has rows: its figures are the [totals].
  final bool grouped;
  final List<SeriesRow> rows;

  /// The "Otros" row, or null.
  final SeriesRow? others;
  final SeriesRow totals;

  @override
  bool operator ==(Object other) =>
      other is SeriesData &&
      listEquals(other.measures, measures) &&
      other.grouped == grouped &&
      listEquals(other.rows, rows) &&
      other.others == others &&
      other.totals == totals;

  @override
  int get hashCode => Object.hash(measures.length, rows.length, others);
}

@immutable
class SeriesFigure {
  const SeriesFigure({
    required this.key,
    required this.chart,
    required this.data,
    this.drill,
  });

  final String key;
  final ChartKind chart;
  final SeriesData data;

  /// The series' own report as an Explorar definition (#511), its dates as a
  /// custom period. Null when the server named no measure this app knows.
  final ExploreDefinition? drill;

  @override
  bool operator ==(Object other) =>
      other is SeriesFigure &&
      other.key == key &&
      other.chart == chart &&
      other.data == data &&
      other.drill == drill;

  @override
  int get hashCode => Object.hash(key, chart, data, drill);
}

@immutable
class AlertFigure {
  const AlertFigure({
    required this.key,
    this.facilityId,
    required this.count,
    this.amount,
    this.detail,
  });

  final String key;
  final int? facilityId;
  final int count;
  final String? amount;

  /// The drill-down request; null for an alert with no list behind it.
  final api.AnalyticsDetailRequest? detail;

  @override
  bool operator ==(Object other) =>
      other is AlertFigure &&
      other.key == key &&
      other.facilityId == facilityId &&
      other.count == count &&
      other.amount == amount &&
      other.detail == detail;

  @override
  int get hashCode => Object.hash(key, facilityId, count, amount, detail);
}

/// One family's answer (research R4).
@immutable
class FamilyDashboard {
  const FamilyDashboard({
    required this.family,
    required this.asOf,
    required this.start,
    required this.end,
    required this.comparisonStart,
    required this.comparisonEnd,
    this.kpis = const [],
    this.series = const [],
    this.alerts = const [],
    this.missingMonthEnds = const [],
  });

  final AnalyticsFamily family;
  final DateTime asOf;
  final DateTime start;
  final DateTime end;
  final DateTime comparisonStart;
  final DateTime comparisonEnd;
  final List<KpiFigure> kpis;
  final List<SeriesFigure> series;
  final List<AlertFigure> alerts;

  /// Receivable month-ends never recorded: figures read there are null (#556).
  final List<DateTime> missingMonthEnds;

  /// False means no section: alerts still go to the alerts area (FR-009).
  bool get hasSection => kpis.isNotEmpty || series.isNotEmpty;

  /// Nothing at all to show for this family.
  bool get isEmpty => !hasSection && alerts.isEmpty;
}
