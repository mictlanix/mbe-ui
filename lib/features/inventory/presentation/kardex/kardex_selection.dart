/// The Kardex screen's selection and its range check (spec 071, research R4;
/// spec 087: no length cap, a page, and the start of the stock history).
///
/// Plain Dart, no codegen. It keys a Riverpod family, so `==` and `hashCode`
/// are written by hand.
library;

import 'package:mbe_api_client/mbe_api_client.dart' as api;
import 'package:mbe_api_client/mbe_api_client.dart' show DateTimeToDate;

import 'package:mbe_ui/features/analytics/domain/analytics_family.dart';

/// The kardex holds this many rows per page.
const int kardexPageSize = 50;

enum KardexSelectionState { incomplete, reversed, beforeHistory, ready }

class KardexSelection {
  const KardexSelection({
    this.productId,
    this.warehouseId,
    required this.from,
    required this.to,
    this.pageIndex = 0,
  });

  /// The default range: today - 29 days through today (30 days inclusive).
  factory KardexSelection.initial({DateTime? today}) {
    final t = _dateOnly(today ?? DateTime.now());
    return KardexSelection(from: DateTime(t.year, t.month, t.day - 29), to: t);
  }

  /// Reads `product`, `warehouse`, `from`, `to` (`yyyy-MM-dd`) and `page`
  /// (1-based). Missing or unreadable values fall back to the defaults.
  factory KardexSelection.fromUri(Uri uri, {DateTime? today}) {
    final defaults = KardexSelection.initial(today: today);
    final q = uri.queryParameters;
    // Missing, empty or non-numeric ids count as missing.
    int? id(String key) => int.tryParse(q[key] ?? '');

    return KardexSelection(
      productId: id('product'),
      warehouseId: id('warehouse'),
      from: _parseDate(q['from']) ?? defaults.from,
      to: _parseDate(q['to']) ?? defaults.to,
      pageIndex: switch (int.tryParse(q['page'] ?? '')) {
        final n? when n > 0 => n - 1,
        _ => 0,
      },
    );
  }

  final int? productId;
  final int? warehouseId;

  /// Date-only (midnight, local).
  final DateTime from;
  final DateTime to;

  /// 0-based; `skip` is this times [kardexPageSize].
  final int pageIndex;

  /// Checks run in this order: incomplete, reversed, beforeHistory.
  KardexSelectionState get state {
    if (productId == null || warehouseId == null) {
      return KardexSelectionState.incomplete;
    }
    if (to.isBefore(from)) return KardexSelectionState.reversed;
    if (from.isBefore(kStockHistoryStart)) {
      return KardexSelectionState.beforeHistory;
    }
    return KardexSelectionState.ready;
  }

  Uri toUri(String path) => Uri(
    path: path,
    queryParameters: {
      'product': ?productId?.toString(),
      'warehouse': ?warehouseId?.toString(),
      'from': _formatDate(from),
      'to': _formatDate(to),
      if (pageIndex > 0) 'page': '${pageIndex + 1}',
    },
  );

  /// Wrap a value in a closure to set it, including to null.
  KardexSelection copyWith({
    int? Function()? productId,
    int? Function()? warehouseId,
    DateTime? from,
    DateTime? to,
    int? pageIndex,
  }) => KardexSelection(
    productId: productId != null ? productId() : this.productId,
    warehouseId: warehouseId != null ? warehouseId() : this.warehouseId,
    from: from ?? this.from,
    to: to ?? this.to,
    pageIndex: pageIndex ?? this.pageIndex,
  );

  /// `GET /analytics/kardex` for this page. Only for a `ready` selection.
  api.AnalyticsKardexRequest toKardexRequest() => api.AnalyticsKardexRequest(
    (b) => b
      ..product = productId
      ..warehouse = warehouseId
      ..start = from.toDate()
      ..end = to.toDate()
      ..skip = pageIndex * kardexPageSize
      ..limit = kardexPageSize,
  );

  /// The range's totals in and out: the `movements` detail over the same
  /// product, warehouse and range, one row. Only for a `ready` selection.
  api.AnalyticsDetailRequest toMovementsRequest() => api.AnalyticsDetailRequest(
    (b) => b
      ..kind = api.DetailKind.movements
      ..start = from.toDate()
      ..end = to.toDate()
      ..skip = 0
      ..limit = 1
      ..filters.replace([
        _filter(api.DimensionKey.product, productId!),
        _filter(api.DimensionKey.warehouse, warehouseId!),
      ]),
  );

  @override
  bool operator ==(Object other) =>
      other is KardexSelection &&
      other.productId == productId &&
      other.warehouseId == warehouseId &&
      other.from == from &&
      other.to == to &&
      other.pageIndex == pageIndex;

  @override
  int get hashCode => Object.hash(productId, warehouseId, from, to, pageIndex);
}

api.AnalyticsFilter _filter(api.DimensionKey dimension, int id) =>
    api.AnalyticsFilter(
      (b) => b
        ..dimension = dimension
        ..values.replace(['$id']),
    );

DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

String _formatDate(DateTime d) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${d.year.toString().padLeft(4, '0')}-${two(d.month)}-${two(d.day)}';
}

final _datePattern = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

DateTime? _parseDate(String? value) {
  if (value == null) return null;
  final m = _datePattern.firstMatch(value);
  if (m == null) return null;
  final y = int.parse(m[1]!), mo = int.parse(m[2]!), d = int.parse(m[3]!);
  final date = DateTime(y, mo, d);
  // Reject dates that roll over, such as 2026-02-30.
  if (date.year != y || date.month != mo || date.day != d) return null;
  return date;
}
