import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/features/analytics/domain/detail_query.dart';
import 'package:mbe_ui/features/analytics/domain/export_job.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';

/// The commission lines behind a Comisiones figure (spec 090 research R8):
/// the `commission_lines` drill-down over [start]–[end], narrowed by the
/// chosen [agentId] and by [filters], a row's own `drill` (`""` selects the
/// lines with no value, such as no label).
///
/// It takes plain values, never commissions' types: commissions builds its
/// links here, and analytics never imports commissions (plan, Constitution
/// Check I). Callers check `canOpenDetail(access, api.DetailKind.commissionLines)`
/// first.
DetailQuery commissionLinesDetailQuery({
  required DateTime start,
  required DateTime end,
  int? agentId,
  List<({api.DimensionKey dimension, String value})> filters = const [],
}) => DetailQuery(
  kind: api.DetailKind.commissionLines,
  start: start,
  end: end,
  filters: [
    if (agentId != null)
      (dimension: api.DimensionKey.salesperson, value: '$agentId'),
    for (final f in filters)
      // The chosen agent already narrows by salesperson; the row's own
      // salesperson filter would repeat it.
      if (agentId == null || f.dimension != api.DimensionKey.salesperson) f,
  ],
);

/// [commissionLinesDetailQuery]'s address under `analyticsDetailPath`, to
/// `push`.
String commissionLinesDetailLocation({
  required DateTime start,
  required DateTime end,
  int? agentId,
  List<({api.DimensionKey dimension, String value})> filters = const [],
}) => commissionLinesDetailQuery(
  start: start,
  end: end,
  agentId: agentId,
  filters: filters,
).toUri(analyticsDetailPath).toString();

/// What Exportar… exports on a Comisiones month (spec 090 research R9): the
/// month's `commission_lines` detail under the same agent filter.
DetailExportSource commissionLinesExportSource({
  required DateTime start,
  required DateTime end,
  int? agentId,
  List<({api.DimensionKey dimension, String value})> filters = const [],
}) => DetailExportSource(
  commissionLinesDetailQuery(
    start: start,
    end: end,
    agentId: agentId,
    filters: filters,
  ),
);
