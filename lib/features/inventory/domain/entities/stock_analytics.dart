import 'package:decimal/decimal.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;
import 'package:mbe_api_client/mbe_api_client.dart' show DateTimeToDate;

import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/core/widgets/catalog_pagination.dart';
import 'package:mbe_ui/features/analytics/domain/analytics_family.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';

part 'stock_analytics.freezed.dart';

/// Existencias holds this many rows per page (spec 087 research R1).
const kStockPageSize = 50;

/// The chip, and the URL key `vista` (spec 087 data-model.md).
enum StockView {
  all(null, null),
  reorder('reabastecer', api.DetailFlag.belowReorder),
  stockOut('agotados', api.DetailFlag.stockOut),
  dead('sin_movimiento', api.DetailFlag.dead),
  slow('lentos', api.DetailFlag.slow),

  /// Shown only with the cost privilege.
  uncosted('sin_costo', api.DetailFlag.uncosted);

  const StockView(this.url, this.flag);

  /// The `vista` value; null for [all], which leaves the key out.
  final String? url;

  /// The server's flag; null for [all].
  final api.DetailFlag? flag;

  static StockView? fromUrl(String? value) =>
      values.where((v) => v.url != null && v.url == value).firstOrNull;
}

/// The server's three sort keys, each ascending or descending; the wire form
/// is also the URL's `sort` (research R1).
enum StockSort {
  codeAsc('document'),
  codeDesc('-document'),
  onHandAsc('amount'),
  onHandDesc('-amount'),
  lastMovementAsc('date'),
  lastMovementDesc('-date');

  const StockSort(this.wire);

  final String wire;

  static StockSort? fromWire(String? value) =>
      values.where((s) => s.wire == value).firstOrNull;
}

/// Existencias's addressable state (replaces 071's `StockQuery`). URL keys:
/// `almacen` (an id, or `todos`), `al`, `producto`, `vista`, `sort`, `page`.
/// Defaults are left out of the URL.
@freezed
abstract class StockAnalyticsQuery with _$StockAnalyticsQuery {
  const StockAnalyticsQuery._();

  const factory StockAnalyticsQuery({
    int? warehouseId,

    /// "Todos los almacenes": no warehouse filter, chosen on purpose.
    @Default(false) bool allWarehouses,

    /// The day to read the stock at; null means today.
    DateTime? asOf,
    int? productId,
    @Default(StockView.all) StockView view,
    @Default(StockSort.codeAsc) StockSort sort,
    @Default(0) int pageIndex,
  }) = _StockAnalyticsQuery;

  /// Total. The warehouse is `almacen` (`todos` for all of them), else 071's
  /// `warehouse`, else [startingWarehouse]. A future day is clamped to today
  /// and today itself is stored as null; a day before
  /// [kStockHistoryStart] is kept, so the screen can show the history message.
  factory StockAnalyticsQuery.fromQuery(
    ListQuery query,
    DateTime today, {
    int? startingWarehouse,
  }) {
    final almacen = query.facet('almacen');
    final all = almacen == 'todos';
    final warehouse = all
        ? null
        : int.tryParse(almacen ?? '') ??
              int.tryParse(query.facet('warehouse') ?? '') ??
              startingWarehouse;
    final day = parseIsoDate(query.facet('al'));
    final todayOnly = DateTime(today.year, today.month, today.day);
    return StockAnalyticsQuery(
      warehouseId: warehouse,
      allWarehouses: all,
      asOf: day == null || !day.isBefore(todayOnly) ? null : day,
      productId: int.tryParse(query.facet('producto') ?? ''),
      view: StockView.fromUrl(query.facet('vista')) ?? StockView.all,
      sort: StockSort.fromWire(query.facet('sort')) ?? StockSort.codeAsc,
      pageIndex: query.pageIndex,
    );
  }

  /// This query as a URL query, facets in their canonical order.
  ListQuery toQuery() => ListQuery(pageIndex: pageIndex)
      .withFacet('almacen', allWarehouses ? 'todos' : warehouseId?.toString())
      .withFacet('al', asOf == null ? null : formatIsoDate(asOf!))
      .withFacet('producto', productId?.toString())
      .withFacet('vista', view.url)
      .withFacet('sort', sort == StockSort.codeAsc ? null : sort.wire);

  /// Another warehouse, back on page 1. The product survives.
  StockAnalyticsQuery withWarehouse(int id) =>
      copyWith(warehouseId: id, allWarehouses: false, pageIndex: 0);

  StockAnalyticsQuery withAllWarehouses() =>
      copyWith(warehouseId: null, allWarehouses: true, pageIndex: 0);

  /// Null is today.
  StockAnalyticsQuery withAsOf(DateTime? day) =>
      copyWith(asOf: day, pageIndex: 0);

  StockAnalyticsQuery withProduct(int? id) =>
      copyWith(productId: id, pageIndex: 0);

  StockAnalyticsQuery withView(StockView value) =>
      copyWith(view: value, pageIndex: 0);

  StockAnalyticsQuery withSort(StockSort value) =>
      copyWith(sort: value, pageIndex: 0);

  /// The day before the server's stock history, which it refuses.
  bool get isBeforeHistory =>
      asOf != null && asOf!.isBefore(kStockHistoryStart);

  /// The day the figures are read at.
  DateTime day(DateTime today) =>
      asOf ?? DateTime(today.year, today.month, today.day);

  /// The page's request: kind `stock` at one day, with the warehouse and
  /// product filters, the chosen view's flag and the sort.
  api.AnalyticsDetailRequest toDetailRequest(DateTime today) =>
      _detailRequest(today, flag: view.flag, skip: pageIndex * kStockPageSize);

  /// [forView]'s total: the same request with its flag, one row.
  api.AnalyticsDetailRequest countRequest(StockView forView, DateTime today) =>
      _detailRequest(today, flag: forView.flag, skip: 0, limit: 1);

  api.AnalyticsDetailRequest _detailRequest(
    DateTime today, {
    required api.DetailFlag? flag,
    required int skip,
    int limit = kStockPageSize,
  }) {
    final d = day(today).toDate();
    return api.AnalyticsDetailRequest(
      (b) => b
        ..kind = api.DetailKind.stock
        ..start = d
        ..end = d
        ..flag = flag
        ..sort = sort.wire
        ..skip = skip
        ..limit = limit
        ..filters.replace([
          ?_filter(api.DimensionKey.warehouse, warehouseId),
          ?_filter(api.DimensionKey.product, productId),
        ]),
    );
  }

  /// The KPI queries (research R2), over the 365 days ending on the day.
  /// With no warehouse chosen one request holds all five measures. With one,
  /// the stock measures are filtered by warehouse and turnover, which the
  /// server cannot split by warehouse, goes in a second request filtered by
  /// its branch ([facilityId]); without a [facilityId] turnover is left out.
  List<api.AnalyticsQueryRequest> kpiRequests(
    DateTime today, {
    int? facilityId,
  }) {
    final end = day(today);
    final start = DateTime(end.year, end.month, end.day - 365).toDate();
    final endDate = end.toDate();
    const stockMeasures = [
      api.MeasureKey.stockValue,
      api.MeasureKey.stockCostCoverage,
      api.MeasureKey.onHand,
      api.MeasureKey.suggestedQuantity,
    ];
    api.AnalyticsQueryRequest request(
      List<api.MeasureKey> measures, {
      api.AnalyticsFilter? filter,
      int? facility,
    }) => api.AnalyticsQueryRequest(
      (b) => b
        ..measures.replace(measures)
        ..start = start
        ..end = endDate
        ..facility = facility
        ..filters.replace([?filter]),
    );

    final warehouse = _filter(api.DimensionKey.warehouse, warehouseId);
    if (warehouse == null) {
      return [
        request([...stockMeasures, api.MeasureKey.turnover]),
      ];
    }
    return [
      request(stockMeasures, filter: warehouse),
      if (facilityId != null)
        request([api.MeasureKey.turnover], facility: facilityId),
    ];
  }
}

api.AnalyticsFilter? _filter(api.DimensionKey dimension, int? id) => id == null
    ? null
    : api.AnalyticsFilter(
        (b) => b
          ..dimension = dimension
          ..values.replace(['$id']),
      );

/// One product in one warehouse on the chosen day (an item of the analytics
/// stock list). Figures are the server's decimal strings.
///
/// Absent and null are apart: [costVisible] says whether the server sent the
/// cost keys at all (it does not without the cost privilege); [value] and
/// [unitCost] are then null for an uncosted product, and meaningless
/// otherwise. [reserved] and [available] are null on a past day.
@freezed
abstract class StockPair with _$StockPair {
  const factory StockPair({
    required int productId,

    /// Empty when the server sends none.
    required String productCode,
    required String productName,
    required int warehouseId,
    int? facilityId,
    String? onHand,
    String? reserved,
    String? available,
    String? inTransit,
    String? velocity,

    /// In days.
    String? cover,
    String? reorderPoint,
    String? suggested,
    DateTime? lastMovement,
    @Default(false) bool costVisible,
    String? value,
    String? unitCost,
  }) = _StockPair;
}

/// One page of the analytics stock list.
@freezed
abstract class StockPage with _$StockPage {
  const StockPage._();

  const factory StockPage({
    required DateTime asOf,
    required List<StockPair> items,

    /// The pair count.
    required int total,
    required int pageIndex,

    /// The server's totals as sent: `quantity`, `suggested`, and `value`
    /// (the last absent without the cost privilege).
    @Default(<String, String>{}) Map<String, String> sums,
  }) = _StockPage;

  CatalogPage<StockPair> get page => CatalogPage(
    items: items,
    total: total,
    pageIndex: pageIndex,
    pageSize: kStockPageSize,
  );

  /// Absent without cost.
  String? get sumValue => sums['value'];
}

/// The four stock KPIs and Rotación (research R2). Every figure is the
/// server's string; null when its response held none. The row is asked only
/// with the cost privilege.
@freezed
abstract class StockKpis with _$StockKpis {
  const factory StockKpis({
    String? stockValue,

    /// A ratio.
    String? costCoverage,
    String? onHand,
    String? suggestedQuantity,

    /// Over the 365 days ending on the day; of the warehouse's branch when a
    /// warehouse is chosen.
    String? turnover,

    /// The Sin costo view's total, filled from the chip counts.
    int? uncostedCount,
  }) = _StockKpis;
}

/// The labels a row may carry (research R3).
@freezed
abstract class StockRowLabels with _$StockRowLabels {
  const StockRowLabels._();

  const factory StockRowLabels({
    @Default(false) bool stockOut,
    @Default(false) bool belowReorder,
    @Default(false) bool slow,
  }) = _StockRowLabels;

  static const none = StockRowLabels();

  /// In a chip's view every row has that chip's flag, so the label follows
  /// the chip and no rule is applied. In Todo each label is chosen from the
  /// row's own figures; nothing is computed.
  // simplified: per-row flags derived from the server's figures at the default thresholds; drop when mbe-api#387 sends item flags.
  factory StockRowLabels.of(StockPair pair, StockView view) {
    switch (view) {
      case StockView.reorder:
        return const StockRowLabels(belowReorder: true);
      case StockView.stockOut:
        return const StockRowLabels(stockOut: true);
      case StockView.slow:
        return const StockRowLabels(slow: true);
      case StockView.dead || StockView.uncosted:
        return none;
      case StockView.all:
        final velocity = _positive(pair.velocity);
        return StockRowLabels(
          // `available` is null on a past day: no label then.
          stockOut:
              velocity && pair.available != null && !_positive(pair.available),
          belowReorder: _positive(pair.suggested),
          slow: velocity && (_decimal(pair.cover) ?? Decimal.zero) > _slowCover,
        );
    }
  }
}

final _slowCover = Decimal.fromInt(180);

Decimal? _decimal(String? s) => s == null ? null : Decimal.tryParse(s);

bool _positive(String? s) => (_decimal(s) ?? Decimal.zero) > Decimal.zero;
