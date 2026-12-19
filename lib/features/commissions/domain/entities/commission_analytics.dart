import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:mbe_ui/features/commissions/domain/entities/commission_period.dart';

part 'commission_analytics.freezed.dart';

/// What Comisiones del mes groups its table by (spec 090 research R6): a view
/// choice, kept in the address as `agrupar`.
enum CommissionGroupBy {
  agent('agente'),
  label('etiqueta'),
  participation('participacion');

  const CommissionGroupBy(this.wire);

  /// The value in the address.
  final String wire;

  /// [value] read from the address. Absent or unknown is [agent], or [label]
  /// when an agent is chosen (one agent's own row says nothing); `agente`
  /// with an agent chosen reads as [label] too.
  static CommissionGroupBy fromWire(
    String? value, {
    required bool agentChosen,
  }) {
    final read = values.where((g) => g.wire == value).firstOrNull;
    if (agentChosen) {
      return read == null || read == agent ? label : read;
    }
    return read ?? agent;
  }
}

/// What one commissions summary query needs (spec 090 data-model.md). A null
/// [agentId] asks for every agent (or, for Mis comisiones, for the user's
/// own: the server forces it).
@freezed
abstract class CommissionSummaryKey with _$CommissionSummaryKey {
  const factory CommissionSummaryKey({
    required CommissionMonth month,
    int? agentId,
    @Default(CommissionGroupBy.agent) CommissionGroupBy groupBy,
  }) = _CommissionSummaryKey;
}

/// One row of the grouped table, as the server sends it. [value] is the
/// key's value (an agent id, a label id or a participation id as a string),
/// null for "(none)"; [label] is the server's name.
@freezed
abstract class CommissionGroupRow with _$CommissionGroupRow {
  const factory CommissionGroupRow({
    String? value,
    String? label,
    String? commission,
    String? base,
    int? lines,

    /// The row's `drill` filters, the drill-down's own (`""` for none).
    @Default(<({String dimension, String value})>[])
    List<({String dimension, String value})> drill,
  }) = _CommissionGroupRow;
}

/// A month's commissions for a [CommissionSummaryKey] (spec 090 US1). Every
/// figure is the server's: money as decimal strings, counts as sent.
@freezed
abstract class CommissionSummary with _$CommissionSummary {
  const factory CommissionSummary({
    String? commission,
    String? base,
    int? lines,
    @Default(<CommissionGroupRow>[]) List<CommissionGroupRow> rows,

    /// The server limited the answer to the user's branch although none was
    /// asked (research R5).
    @Default(false) bool branchOnly,
  }) = _CommissionSummary;
}

/// What the 6-month chart asks for: the 5 months before [month] and [month].
@freezed
abstract class CommissionSeriesKey with _$CommissionSeriesKey {
  const CommissionSeriesKey._();

  const factory CommissionSeriesKey({
    required CommissionMonth month,
    int? agentId,
  }) = _CommissionSeriesKey;

  /// The six months, oldest first.
  List<CommissionMonth> get months {
    var m = month;
    final result = <CommissionMonth>[m];
    for (var i = 0; i < 5; i++) {
      m = m.previous;
      result.add(m);
    }
    return result.reversed.toList();
  }

  /// The first day of the oldest month.
  DateTime get start {
    final first = months.first;
    return DateTime(first.year, first.month);
  }

  /// The last day of [month].
  DateTime get end => DateTime(month.year, month.month + 1, 0);
}

/// One month of the chart: its commission and whether it is still
/// provisional (the server's `commission_status`).
@freezed
abstract class CommissionSeriesPoint with _$CommissionSeriesPoint {
  const factory CommissionSeriesPoint({
    required CommissionMonth month,
    required String commission,
    required bool provisional,
  }) = _CommissionSeriesPoint;
}

/// The chart's six slots, oldest first. A null slot is a month the server
/// sent no row for (no lines).
@freezed
abstract class CommissionSeries with _$CommissionSeries {
  const factory CommissionSeries({
    required List<CommissionMonth> months,
    required List<CommissionSeriesPoint?> slots,
  }) = _CommissionSeries;
}
