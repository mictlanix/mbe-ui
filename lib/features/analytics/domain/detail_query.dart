import 'package:built_value/built_value.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/core/widgets/catalog_pagination.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';

part 'detail_query.freezed.dart';

/// A drill-down page holds this many rows.
const kDetailPageSize = 20;

/// The server's order, `-` meaning descending.
enum DetailSort {
  dateDesc('-date'),
  dateAsc('date'),
  amountDesc('-amount'),
  amountAsc('amount'),
  documentDesc('-document'),
  documentAsc('document');

  const DetailSort(this.wire);

  final String wire;

  static DetailSort? fromWire(String? value) =>
      values.where((s) => s.wire == value).firstOrNull;
}

/// `creditNotes` to `credit_notes`: the generated enums' wire form.
String wireOf(EnumClass e) =>
    e.name.replaceAllMapped(RegExp('[A-Z]'), (m) => '_${m[0]!.toLowerCase()}');

T? _parseEnum<T extends EnumClass>(Iterable<T> values, String? wire) =>
    values.where((e) => wireOf(e) == wire).firstOrNull;

/// A drill-down's definition, carried in the route's query (research R11).
/// URL keys: `alert`, `kind`, `flag`, `from`, `to`, `facility`, `vat`, `f`
/// (repeats, `dimension:value`), `sort`, `page` (1-based). Defaults are
/// omitted.
@freezed
abstract class DetailQuery with _$DetailQuery {
  const DetailQuery._();

  const factory DetailQuery({
    String? alertKey,
    required api.DetailKind kind,
    api.DetailFlag? flag,
    required DateTime start,
    required DateTime end,
    int? facilityId,
    @Default(api.VatTreatment.excluded) api.VatTreatment vat,
    @Default(<({api.DimensionKey dimension, String value})>[])
    List<({api.DimensionKey dimension, String value})> filters,
    @Default(DetailSort.dateDesc) DetailSort sort,
    @Default(0) int pageIndex,
  }) = _DetailQuery;

  /// Null when the kind, a flag that is present, or either date is unknown
  /// or unreadable (the screen shows its not-found state). Never throws.
  /// An unknown `vat`, `sort` or filter entry is ignored.
  static DetailQuery? fromUri(Uri uri) {
    final q = ListQuery.fromUri(uri);
    final kind = _parseEnum(api.DetailKind.values, q.facet('kind'));
    final flagWire = q.facet('flag');
    final flag = _parseEnum(api.DetailFlag.values, flagWire);
    final start = parseIsoDate(q.facet('from'));
    final end = parseIsoDate(q.facet('to'));
    if (kind == null || start == null || end == null) return null;
    if (flagWire != null && flag == null) return null;
    final filters = <({api.DimensionKey dimension, String value})>[];
    for (final f in q.facetValues('f')) {
      final i = f.indexOf(':');
      if (i < 0) continue;
      final dimension = _parseEnum(api.DimensionKey.values, f.substring(0, i));
      if (dimension != null) {
        filters.add((dimension: dimension, value: f.substring(i + 1)));
      }
    }
    return DetailQuery(
      alertKey: q.facet('alert'),
      kind: kind,
      flag: flag,
      start: start,
      end: end,
      facilityId: int.tryParse(q.facet('facility') ?? ''),
      vat:
          _parseEnum(api.VatTreatment.values, q.facet('vat')) ??
          api.VatTreatment.excluded,
      filters: filters,
      sort: DetailSort.fromWire(q.facet('sort')) ?? DetailSort.dateDesc,
      pageIndex: q.pageIndex,
    );
  }

  ListQuery toQuery() => ListQuery(pageIndex: pageIndex)
      .withFacet('alert', alertKey)
      .withFacet('kind', wireOf(kind))
      .withFacet('flag', flag == null ? null : wireOf(flag!))
      .withFacet('from', formatIsoDate(start))
      .withFacet('to', formatIsoDate(end))
      .withFacet('facility', facilityId?.toString())
      .withFacet('vat', vat == api.VatTreatment.excluded ? null : wireOf(vat))
      .withFacetValues('f', [
        for (final f in filters) '${wireOf(f.dimension)}:${f.value}',
      ])
      .withFacet('sort', sort == DetailSort.dateDesc ? null : sort.wire);

  Uri toUri(String path) => toQuery().toUri(path);

  /// The request for the current page: `skip` = page x 20, `limit` 20.
  api.AnalyticsDetailRequest toRequest() => api.AnalyticsDetailRequest(
    (b) => b
      ..kind = kind
      ..start = start.toDate()
      ..end = end.toDate()
      ..facility = facilityId
      ..flag = flag
      ..vat = vat
      ..sort = sort.wire
      ..skip = pageIndex * kDetailPageSize
      ..limit = kDetailPageSize
      ..filters.replace([
        for (final f in filters)
          api.AnalyticsFilter(
            (x) => x
              ..dimension = f.dimension
              ..values.replace([f.value]),
          ),
      ]),
  );
}

/// One page of a drill-down. [sums] holds only the keys the user may see, so
/// `cost` and `margin` appear only when the server sent them (FR-014,
/// research R13).
class DetailPage {
  const DetailPage({
    required this.asOf,
    required this.page,
    this.sums = const {},
  });

  final DateTime asOf;
  final CatalogPage<api.AnalyticsDetailItem> page;
  final Map<String, String> sums;

  bool get showsCost => sums.containsKey('cost');
  bool get showsMargin => sums.containsKey('margin');
}
