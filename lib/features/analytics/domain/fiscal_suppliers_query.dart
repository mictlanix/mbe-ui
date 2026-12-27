import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;
import 'package:mbe_api_client/mbe_api_client.dart' show DateTimeToDate;

import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/analytics/domain/detail_query.dart';
import 'package:mbe_ui/features/analytics/domain/entities/fiscal_suppliers.dart';
import 'package:mbe_ui/features/analytics/domain/explore_definition.dart';
import 'package:mbe_ui/features/analytics/domain/export_job.dart';
import 'package:mbe_ui/features/analytics/domain/range_period.dart';

part 'fiscal_suppliers_query.freezed.dart';

/// Compras por proveedor's grouping; [wire] is the URL value `group`.
enum PurchasesGroupBy {
  supplier('supplier'),
  product('product'),
  month('month');

  const PurchasesGroupBy(this.wire);

  final String wire;

  /// Total: an absent or unknown value is the default, by supplier.
  static PurchasesGroupBy fromWire(String? value) =>
      values.where((g) => g.wire == value).firstOrNull ?? supplier;
}

/// The page's top-100 limit when grouped by product (research R7).
const kPurchasesProductTop = 100;

/// Fiscal y proveedores' addressable state (spec 091 data-model.md). URL
/// keys: `from`, `to`, `period`, `facility`, `issuer`, `group`, `product`,
/// `supplier`. Defaults are left out.
@freezed
abstract class FiscalSuppliersQuery with _$FiscalSuppliersQuery {
  const FiscalSuppliersQuery._();

  const factory FiscalSuppliersQuery({
    required DateTime start,
    required DateTime end,

    /// The pressed preset, when the dates alone would mean another (#564).
    RangePeriod? period,

    /// Null: the server scopes.
    int? facilityId,

    /// An issuer's RFC; null: every issuer.
    String? issuer,
    @Default(PurchasesGroupBy.supplier) PurchasesGroupBy groupBy,
    int? productId,
    int? supplierId,
  }) = _FiscalSuppliersQuery;

  /// The default range: the last complete month before [today].
  static ({DateTime start, DateTime end}) defaultRange(DateTime today) {
    final (start, end) = const DashboardChoice(
      period: PresetPeriod(PeriodPreset.lastMonth),
    ).resolve(today);
    return (start: start, end: end);
  }

  /// Total. A missing or invalid date takes the default; a range whose end
  /// precedes its start takes the default for both.
  factory FiscalSuppliersQuery.fromQuery(ListQuery query, DateTime today) {
    final fallback = defaultRange(today);
    var start = parseIsoDate(query.facet('from')) ?? fallback.start;
    var end = parseIsoDate(query.facet('to')) ?? fallback.end;
    if (end.isBefore(start)) {
      start = fallback.start;
      end = fallback.end;
    }
    final issuer = query.facet('issuer');
    return FiscalSuppliersQuery(
      start: start,
      end: end,
      period: RangePeriod.fromWire(query.facet('period')),
      facilityId: int.tryParse(query.facet('facility') ?? ''),
      issuer: issuer == null || issuer.isEmpty ? null : issuer,
      groupBy: PurchasesGroupBy.fromWire(query.facet('group')),
      productId: int.tryParse(query.facet('product') ?? ''),
      supplierId: int.tryParse(query.facet('supplier') ?? ''),
    );
  }

  /// The URL query, in the canonical order; defaults are left out.
  ListQuery toQuery(DateTime today) {
    final d = defaultRange(today);
    return const ListQuery()
        .withFacet('from', start == d.start ? null : formatIsoDate(start))
        .withFacet('to', end == d.end ? null : formatIsoDate(end))
        .withFacet('period', period?.wire)
        .withFacet('facility', facilityId?.toString())
        .withFacet('issuer', issuer)
        .withFacet(
          'group',
          groupBy == PurchasesGroupBy.supplier ? null : groupBy.wire,
        )
        .withFacet('product', productId?.toString())
        .withFacet('supplier', supplierId?.toString());
  }

  /// The part of the state Facturación reads (period, branch, issuer): the
  /// purchases fields are cleared so a Compras change never reloads it.
  FiscalSuppliersQuery get invoicingKey => copyWith(
    period: null,
    groupBy: PurchasesGroupBy.supplier,
    productId: null,
    supplierId: null,
  );

  /// What the issuers list reads (period and branch).
  FiscalSuppliersQuery get periodKey => invoicingKey.copyWith(issuer: null);

  /// The part of the state Compras reads: the issuer is cleared so choosing
  /// one never reloads it.
  FiscalSuppliersQuery get purchasesKey => copyWith(issuer: null, period: null);

  api.AnalyticsFilter _filter(api.DimensionKey d, String value) =>
      api.AnalyticsFilter(
        (f) => f
          ..dimension = d
          ..values.replace([value]),
      );

  /// The fiscal filters: the issuer only (the facility is a request field).
  List<api.AnalyticsFilter> get _fiscalFilters => [
    if (issuer case final i?) _filter(api.DimensionKey.issuer, i),
  ];

  /// Facturación's KPI row (research R4). With an issuer chosen the three
  /// sales-side measures are not asked for: the server refuses them with
  /// `analytics.dimension_not_applicable`.
  api.AnalyticsQueryRequest invoicingKpiRequest() => api.AnalyticsQueryRequest(
    (b) => b
      ..measures.replace([
        api.MeasureKey.invoiced,
        api.MeasureKey.invoices,
        api.MeasureKey.outputVat,
        if (issuer == null) ...[
          api.MeasureKey.uninvoicedSales,
          api.MeasureKey.invoiceCoverage,
          api.MeasureKey.invoicingLag,
        ],
      ])
      ..dimensions.replace(const <api.DimensionKey>[])
      ..start = start.toDate()
      ..end = end.toDate()
      ..facility = facilityId
      ..filters.replace(_fiscalFilters),
  );

  /// The type table's query (research R5): counts and amounts by document
  /// type and status.
  api.AnalyticsQueryRequest documentTypeRequest() => api.AnalyticsQueryRequest(
    (b) => b
      ..measures.replace([
        api.MeasureKey.fiscalDocuments,
        api.MeasureKey.invoiced,
        api.MeasureKey.credited,
        api.MeasureKey.paymentReceipts,
      ])
      ..dimensions.replace([
        api.DimensionKey.documentType,
        api.DimensionKey.documentStatus,
      ])
      ..start = start.toDate()
      ..end = end.toDate()
      ..facility = facilityId
      ..filters.replace(_fiscalFilters),
  );

  /// The issuers present in the period (research R3): `invoiced` grouped by
  /// issuer, with no issuer filter.
  api.AnalyticsQueryRequest issuersRequest() => api.AnalyticsQueryRequest(
    (b) => b
      ..measures.replace([api.MeasureKey.invoiced])
      ..dimensions.replace([api.DimensionKey.issuer])
      ..start = start.toDate()
      ..end = end.toDate()
      ..facility = facilityId,
  );

  /// The `invoices` drill-down, for the period, branch and issuer, narrowed
  /// to a [type] and [status] when given. Without a status the server
  /// defaults to stamped; the export names every status ([allStatuses]).
  DetailQuery invoicesDetail({
    FiscalDocumentType? type,
    FiscalDocumentStatus? status,
    bool allStatuses = false,
  }) => DetailQuery(
    kind: api.DetailKind.invoices,
    start: start,
    end: end,
    facilityId: facilityId,
    filters: [
      if (issuer case final i?) (dimension: api.DimensionKey.issuer, value: i),
      if (type != null)
        (dimension: api.DimensionKey.documentType, value: type.wire),
      if (status != null)
        (dimension: api.DimensionKey.documentStatus, value: status.wire),
      if (allStatuses && status == null)
        for (final s in FiscalDocumentStatus.values)
          (dimension: api.DimensionKey.documentStatus, value: s.wire),
    ],
  );

  /// What Exportar… exports of Facturación: the `invoices` list under the
  /// period, branch and issuer, every status named. The detail defaults to
  /// stamped, so the explicit filter is what makes the file hold the
  /// cancelled and pending documents too (research R5, R9).
  DetailExportSource invoicesExport() =>
      DetailExportSource(invoicesDetail(allStatuses: true));

  /// What Exportar… exports of Compras: the `purchases` lines under the
  /// period, branch and the product and supplier choices.
  DetailExportSource purchasesExport() => DetailExportSource(purchasesDetail());

  /// The unbilled sale lines of the period and branch.
  DetailQuery uninvoicedDetail() => DetailQuery(
    kind: api.DetailKind.uninvoicedLines,
    start: start,
    end: end,
    facilityId: facilityId,
  );

  /// The purchase lines under the section's filters.
  DetailQuery purchasesDetail({
    List<({api.DimensionKey dimension, String value})> extra = const [],
    DateTime? from,
    DateTime? to,
  }) => DetailQuery(
    kind: api.DetailKind.purchases,
    start: from ?? start,
    end: to ?? end,
    facilityId: facilityId,
    filters: [
      if (productId case final p?)
        (dimension: api.DimensionKey.product, value: '$p'),
      if (supplierId case final s?)
        (dimension: api.DimensionKey.supplier, value: '$s'),
      ...extra,
    ],
  );

  /// The measures Compras shows, as its request asks for them.
  /// The difference needs the cost privilege: without it the server refuses
  /// the whole query.
  List<api.MeasureKey> purchasesMeasures({required bool cost}) => [
    api.MeasureKey.purchases,
    api.MeasureKey.purchaseOrders,
    api.MeasureKey.purchaseQuantity,
    api.MeasureKey.receivedQuantity,
    api.MeasureKey.averagePurchasePrice,
    api.MeasureKey.averageSalePrice,
    if (cost) api.MeasureKey.purchaseSaleSpreadPct,
  ];

  /// Compras opened in Explorar (FR-009): the section's measures and
  /// grouping, the period, the branch and the product and supplier choices,
  /// as a table. A chosen product by month is that product's purchase-price
  /// history.
  ExploreDefinition purchasesExplore({required bool cost}) => ExploreDefinition(
    period: CustomPeriod(start, end),
    facility: facilityId,
    comparison: ExploreComparison.none,
    measures: purchasesMeasures(cost: cost),
    dimensions: [
      switch (groupBy) {
        PurchasesGroupBy.supplier => api.DimensionKey.supplier,
        PurchasesGroupBy.product => api.DimensionKey.product,
        PurchasesGroupBy.month => api.DimensionKey.date,
      },
    ],
    grain: api.Grain.month,
    top: groupBy == PurchasesGroupBy.product ? kPurchasesProductTop : null,
    filters: [
      if (productId case final p?)
        ExploreFilter(dimension: api.DimensionKey.product, value: '$p'),
      if (supplierId case final s?)
        ExploreFilter(dimension: api.DimensionKey.supplier, value: '$s'),
    ],
    view: ExploreView.table,
  );

  /// Compras por proveedor's query (research R7).
  api.AnalyticsQueryRequest purchasesRequest({required bool cost}) {
    return api.AnalyticsQueryRequest(
      (b) => b
        ..measures.replace(purchasesMeasures(cost: cost))
        ..dimensions.replace([
          switch (groupBy) {
            PurchasesGroupBy.supplier => api.DimensionKey.supplier,
            PurchasesGroupBy.product => api.DimensionKey.product,
            PurchasesGroupBy.month => api.DimensionKey.date,
          },
        ])
        ..grain = groupBy == PurchasesGroupBy.month ? api.Grain.month : null
        ..top = groupBy == PurchasesGroupBy.product
            ? kPurchasesProductTop
            : null
        ..start = start.toDate()
        ..end = end.toDate()
        ..facility = facilityId
        ..filters.replace([
          if (productId case final p?) _filter(api.DimensionKey.product, '$p'),
          if (supplierId case final s?)
            _filter(api.DimensionKey.supplier, '$s'),
        ]),
    );
  }
}
