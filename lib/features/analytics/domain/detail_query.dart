import 'package:decimal/decimal.dart';
import 'package:built_value/built_value.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/access/access_right.dart';
import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/core/widgets/catalog_pagination.dart';
import 'package:mbe_ui/features/analytics/domain/analytics_family.dart';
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
  documentAsc('document'),
  // Stock only (mbe-api#387), for Existencias's export; the drill-down sheet
  // offers [general].
  valueDesc('-value'),
  valueAsc('value'),
  coverAsc('cover'),
  coverDesc('-cover'),
  suggestedDesc('-suggested'),
  suggestedAsc('suggested'),
  nameAsc('name'),
  nameDesc('-name');

  const DetailSort(this.wire);

  final String wire;

  /// The sorts every kind takes: date, amount and document.
  static const general = [
    dateDesc,
    dateAsc,
    amountDesc,
    amountAsc,
    documentDesc,
    documentAsc,
  ];

  static DetailSort? fromWire(String? value) =>
      values.where((s) => s.wire == value).firstOrNull;
}

/// `creditNotes` to `credit_notes`: the generated enums' wire form.
String wireOf(EnumClass e) =>
    e.name.replaceAllMapped(RegExp('[A-Z]'), (m) => '_${m[0]!.toLowerCase()}');

T? _parseEnum<T extends EnumClass>(Iterable<T> values, String? wire) =>
    values.where((e) => wireOf(e) == wire).firstOrNull;

/// A drill-down's definition, carried in the route's query (research R11).
/// URL keys: `search`, `alert`, `kind`, `flag`, `from`, `to`, `facility`,
/// `vat`, `f` (repeats, `dimension:value`), `sort`, `page` (1-based).
/// Defaults are omitted.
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

    /// Stock only: the server's products search (mbe-api#387).
    @Default('') String search,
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
      search: q.search,
      pageIndex: q.pageIndex,
    );
  }

  ListQuery toQuery() => ListQuery(search: search, pageIndex: pageIndex)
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

  /// The one date an "as of" list is read at, or null for a list of a period:
  /// receivables are a balance at their end date, and `overdue` ignores the
  /// period and answers for [today].
  DateTime? asOfDate(DateTime today) => kind == api.DetailKind.receivables
      ? end
      : flag == api.DetailFlag.overdue
      ? today
      : null;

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
      ..search = search.isEmpty ? null : search
      ..skip = pageIndex * kDetailPageSize
      ..limit = kDetailPageSize
      // One filter per dimension holding all its values, as the alert sent
      // it: separate single-value filters on one dimension would narrow the
      // rows instead of matching any of the values.
      ..filters.replace([
        for (final dimension in {for (final f in filters) f.dimension})
          api.AnalyticsFilter(
            (x) => x
              ..dimension = dimension
              ..values.replace([
                for (final f in filters)
                  if (f.dimension == dimension) f.value,
              ]),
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
    this.missingMonthEnds = const [],
  });

  final DateTime asOf;
  final CatalogPage<api.AnalyticsDetailItem> page;
  final Map<String, String> sums;

  /// Receivable month-ends never recorded: the list is then empty (#556).
  final List<DateTime> missingMonthEnds;

  bool get showsCost => sums.containsKey('cost');
  bool get showsMargin => sums.containsKey('margin');

  /// The share of the amount whose lines have a cost, as the server sent it,
  /// when it is below 1: the cost and margin then cover only part of the list
  /// (#543). Null with full coverage, or for a list or user without it.
  String? get partialCostCoverage {
    final value = sums['cost_coverage'];
    final parsed = value == null ? null : Decimal.tryParse(value);
    return parsed != null && parsed < Decimal.one ? value : null;
  }
}

/// Whether the user may open a drill-down of [kind] (research R13 "Alert
/// tap"): for a non-administrator the server's detail route also needs READ
/// on the documents behind the kind. Orders and lines need SalesOrders (7),
/// refunds CustomerRefunds (22); stock needs nothing beyond the inventory
/// family that showed the alert; movements need Kardex (32) or Store
/// movements (99) read (spec 087 research R7); receivables need SalesOrders
/// (7) read and a receivables right, Accounts receivable (18) or Customer
/// debt report (46) read (spec 088 research R6); commission lines need
/// Commissions (112) read or the own-commissions flag (spec 090 R8). Administrators pass, as
/// with every `can`.
/// The kinds no alert uses are not built (research R13 "Scope"), so they
/// are refused.
bool canOpenDetail(AccessControlService access, api.DetailKind kind) =>
    switch (kind) {
      api.DetailKind.orders || api.DetailKind.lines => access.can(
        SystemObject.salesOrders,
        AccessRight.read,
      ),
      api.DetailKind.refunds => access.can(
        SystemObject.customerRefunds,
        AccessRight.read,
      ),
      api.DetailKind.stock => true,
      api.DetailKind.movements =>
        access.can(SystemObject.kardex, AccessRight.read) ||
            access.can(SystemObject.storeMovementsSummary, AccessRight.read),
      api.DetailKind.receivables =>
        access.can(SystemObject.salesOrders, AccessRight.read) &&
            (access.can(SystemObject.accountsReceivable, AccessRight.read) ||
                access.can(SystemObject.customerDebtReport, AccessRight.read)),
      // Spec 089 research R4: CustomerPayments (8) read, since a row opens
      // the payment, and the payments family (33 or 109) the server's
      // detail route asks for.
      api.DetailKind.payments =>
        access.can(SystemObject.customerPayments, AccessRight.read) &&
            heldFamilies(access).contains(AnalyticsFamily.payments),
      // Spec 090 research R8: Commissions by salesperson (112) read, or a
      // commission agent who reads only their own lines (the server forces
      // the salesperson filter).
      api.DetailKind.commissionLines =>
        access.can(SystemObject.commissionsBySalesPerson, AccessRight.read) ||
            access.readsOwnCommissionsOnly,
      // Spec 091 research R6: the fiscal documents (FiscalDocuments, 23), the
      // unbilled sales lines (SalesOrders, 7) and the purchase lines
      // (PurchasesOrders, 20), each the right the server's detail route asks
      // for on top of the family.
      api.DetailKind.invoices => access.can(
        SystemObject.fiscalDocuments,
        AccessRight.read,
      ),
      api.DetailKind.uninvoicedLines => access.can(
        SystemObject.salesOrders,
        AccessRight.read,
      ),
      api.DetailKind.purchases => access.can(
        SystemObject.purchasesOrders,
        AccessRight.read,
      ),
      _ => false,
    };
