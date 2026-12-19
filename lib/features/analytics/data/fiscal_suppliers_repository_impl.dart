import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/network/api_serializers.dart';
import 'package:mbe_ui/core/network/auth_interceptor.dart';
import 'package:mbe_ui/core/network/dio_client.dart';
import 'package:mbe_ui/features/analytics/domain/detail_query.dart';
import 'package:mbe_ui/features/analytics/domain/entities/fiscal_suppliers.dart';
import 'package:mbe_ui/features/analytics/domain/fiscal_suppliers_query.dart';
import 'package:mbe_ui/features/analytics/domain/repositories/fiscal_suppliers_repository.dart';

final fiscalSuppliersRepositoryProvider = Provider<FiscalSuppliersRepository>(
  (ref) => FiscalSuppliersRepositoryImpl(ref.watch(dioProvider)),
);

/// `FiscalSuppliersRepository` backed by the generated `AnalyticsApi`.
class FiscalSuppliersRepositoryImpl implements FiscalSuppliersRepository {
  FiscalSuppliersRepositoryImpl(Dio dio)
    : _api = api.AnalyticsApi(dio, appSerializers);

  final api.AnalyticsApi _api;

  Future<T> _guard<T>(Future<T?> Function() call) async {
    try {
      final r = await call();
      if (r == null) throw const AppError.server();
      return r;
    } on DioException catch (e) {
      final mapped = e.error;
      throw mapped is AppError ? mapped : mapDioException(e);
    }
  }

  Future<api.AnalyticsQueryResponse> _query(
    api.AnalyticsQueryRequest request,
  ) => _guard(
    () async => (await _api.queryApiV1AnalyticsQueryPost(
      analyticsQueryRequest: request,
    )).data,
  );

  @override
  Future<InvoicingSummary> invoicingSummary(FiscalSuppliersQuery query) async =>
      mapInvoicingSummary(
        await _query(query.invoicingKpiRequest()),
        issuerScoped: query.issuer != null,
      );

  @override
  Future<DocumentTypeFigures> documentTypes(FiscalSuppliersQuery query) async =>
      mapDocumentTypes(await _query(query.documentTypeRequest()));

  @override
  Future<int> documentCount(DetailQuery detail) async {
    // One row is enough: the response's `total` is the count.
    final request = detail.toRequest().rebuild(
      (b) => b
        ..skip = 0
        ..limit = 1,
    );
    final r = await _guard(
      () async => (await _api.readDetailApiV1AnalyticsDetailPost(
        analyticsDetailRequest: request,
      )).data,
    );
    return r.total;
  }

  @override
  Future<List<String>> issuers(FiscalSuppliersQuery query) async =>
      mapIssuers(await _query(query.issuersRequest()));

  @override
  Future<PurchasesTable> purchases(
    FiscalSuppliersQuery query, {
    required bool cost,
  }) async => mapPurchases(await _query(query.purchasesRequest(cost: cost)));
}

/// A count the server sends as a string (`"17"`).
int? _count(String? value) => int.tryParse(value ?? '');

/// The KPI row's totals as the server sent them; a measure it did not send
/// stays null.
InvoicingSummary mapInvoicingSummary(
  api.AnalyticsQueryResponse r, {
  required bool issuerScoped,
}) {
  final v = r.totals.values;
  return InvoicingSummary(
    invoiced: v['invoiced'],
    invoices: _count(v['invoices']),
    outputVat: v['output_vat'],
    uninvoicedSales: v['uninvoiced_sales'],
    coverage: v['invoice_coverage'],
    lagDays: v['invoicing_lag'],
    issuerScoped: issuerScoped,
    servedFacility: r.definition.facility,
  );
}

String? _keyValue(api.AnalyticsRow row, api.DimensionKey dimension) => row.keys
    .where((k) => k.dimension == dimension)
    .map((k) => k.value)
    .firstOrNull;

/// The type table's figures. The server lists only the type and status
/// combinations that exist: a missing one is none, not a failure.
DocumentTypeFigures mapDocumentTypes(api.AnalyticsQueryResponse r) {
  final counts = <FiscalDocumentStatus, int>{};
  String? invoiceTotal;
  String? receiptTotal;
  for (final row in r.rows) {
    final type = FiscalDocumentType.fromWire(
      _keyValue(row, api.DimensionKey.documentType),
    );
    final status = FiscalDocumentStatus.fromWire(
      _keyValue(row, api.DimensionKey.documentStatus),
    );
    if (type == null || status == null) continue;
    if (type == FiscalDocumentType.invoice) {
      final n = _count(row.values['invoices']);
      if (n != null) counts[status] = n;
      if (status == FiscalDocumentStatus.stamped) {
        invoiceTotal = row.values['invoiced'];
      }
    }
    if (type == FiscalDocumentType.paymentReceipt &&
        status == FiscalDocumentStatus.stamped) {
      receiptTotal = row.values['payment_receipts'];
    }
  }
  return DocumentTypeFigures(
    invoiceCounts: counts,
    invoiceTotal: invoiceTotal,
    receiptTotal: receiptTotal,
  );
}

/// The issuers' RFCs, in the server's order.
List<String> mapIssuers(api.AnalyticsQueryResponse r) => [
  for (final row in r.rows) ?_keyValue(row, api.DimensionKey.issuer),
];

PurchasesRow _purchasesRow(api.AnalyticsRow x) => PurchasesRow(
  value: x.keys.isEmpty ? null : x.keys.first.value,
  label: x.keys.isEmpty ? null : x.keys.first.label,
  purchases: x.values['purchases'],
  orders: _count(x.values['purchase_orders']),
  ordered: x.values['purchase_quantity'],
  received: x.values['received_quantity'],
  avgPurchasePrice: x.values['average_purchase_price'],
  avgSalePrice: x.values['average_sale_price'],
  spreadPct: x.values['purchase_sale_spread_pct'],
  drill: [
    for (final f in x.drill)
      for (final v in f.values) (dimension: wireOf(f.dimension), value: v),
  ],
);

/// The server's rows, others and totals, in its order and untouched.
PurchasesTable mapPurchases(api.AnalyticsQueryResponse r) {
  final asked = r.definition.measures.toSet();
  return PurchasesTable(
    rows: [for (final x in r.rows) _purchasesRow(x)],
    others: r.others == null ? null : _purchasesRow(r.others!),
    totals: _purchasesRow(r.totals),
    hasSalePrice: asked.contains(api.MeasureKey.averageSalePrice),
    hasSpread: asked.contains(api.MeasureKey.purchaseSaleSpreadPct),
    servedFacility: r.definition.facility,
  );
}
