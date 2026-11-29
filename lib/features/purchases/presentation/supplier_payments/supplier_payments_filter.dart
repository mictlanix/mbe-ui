import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/features/purchases/domain/entities/supplier_payment.dart';
import 'package:mbe_ui/features/sales/presentation/payments/payments_filter.dart';

part 'supplier_payments_filter.freezed.dart';

/// The "Pagos a proveedores" list's addressable view state (spec 082 research
/// R5, data-model). Every field lives in the URL, so Back from a payment
/// returns to the same page and filters. URL keys: `supplier`, `facility`,
/// `method`, `status`, `from`, `to`, `page`. There is no search box: the
/// endpoint has no free-text parameter.
@freezed
abstract class SupplierPaymentsFilter with _$SupplierPaymentsFilter {
  const SupplierPaymentsFilter._();

  const factory SupplierPaymentsFilter({
    int? supplierId,
    int? facilityId,

    /// The wire method code.
    int? method,
    SupplierPaymentStatus? status,

    /// Both ends or neither: a half-open or reversed range is dropped.
    DateTime? from,
    DateTime? to,
    @Default(0) int pageIndex,
  }) = _SupplierPaymentsFilter;

  /// A non-numeric `supplier`, `facility` or `method`, or an unknown `status`,
  /// is ignored.
  factory SupplierPaymentsFilter.fromQuery(ListQuery query) {
    var from = parsePaymentsDateFacet(query.facet('from'));
    var to = parsePaymentsDateFacet(query.facet('to'));
    if (from == null || to == null || to.isBefore(from)) {
      from = null;
      to = null;
    }
    final status = query.facet('status');
    return SupplierPaymentsFilter(
      supplierId: int.tryParse(query.facet('supplier') ?? ''),
      facilityId: int.tryParse(query.facet('facility') ?? ''),
      method: int.tryParse(query.facet('method') ?? ''),
      status: SupplierPaymentStatus.values
          .where((s) => s.name == status)
          .firstOrNull,
      from: from,
      to: to,
      pageIndex: query.pageIndex,
    );
  }

  /// This filter as a URL query, facets in their canonical order.
  ListQuery toQuery() => ListQuery(pageIndex: pageIndex)
      .withFacet('supplier', supplierId?.toString())
      .withFacet('facility', facilityId?.toString())
      .withFacet('method', method?.toString())
      .withFacet('status', status?.name)
      .withFacet('from', from == null ? null : encodePaymentsDateFacet(from!))
      .withFacet('to', to == null ? null : encodePaymentsDateFacet(to!));

  /// What the drawer badge counts: one per facet in use, the date range as
  /// one. Not the page.
  int get activeFilterCount =>
      (supplierId != null ? 1 : 0) +
      (facilityId != null ? 1 : 0) +
      (method != null ? 1 : 0) +
      (status != null ? 1 : 0) +
      (from != null ? 1 : 0);

  /// Anything narrows the list: tells an empty list from an over-filtered one.
  bool get isNarrowed => activeFilterCount > 0;

  /// "Limpiar filtros": everything emptied, back to page 1.
  SupplierPaymentsFilter cleared() => const SupplierPaymentsFilter();
}
