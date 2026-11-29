import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:mbe_ui/core/widgets/catalog_pagination.dart';
import 'package:mbe_ui/features/purchases/data/supplier_payment_repository_impl.dart';
import 'package:mbe_ui/features/purchases/domain/entities/supplier_payment.dart';
import 'package:mbe_ui/features/purchases/presentation/supplier_payments/supplier_payments_filter.dart';

part 'supplier_payments_list_controller.g.dart';

const _pageSize = 20;

/// Fetches and holds the "Pagos a proveedores" page (spec 082 FR-003, research
/// R5): server paging, filtered by the URL facets. The server orders newest
/// first, so the request carries no sort. No facility restriction is added: a
/// reader sees every facility (research R5).
@riverpod
class SupplierPaymentsListController extends _$SupplierPaymentsListController {
  @override
  Future<SupplierPaymentPage> build(SupplierPaymentsFilter filter) =>
      fetchClampedPage(
        pageIndex: filter.pageIndex,
        pageSize: _pageSize,
        fetch: (pageIndex) => _fetch(filter, pageIndex),
      );

  Future<SupplierPaymentPage> _fetch(
    SupplierPaymentsFilter filter,
    int pageIndex,
  ) async {
    final result = await ref
        .read(supplierPaymentRepositoryProvider)
        .list(
          supplierId: filter.supplierId,
          facilityId: filter.facilityId,
          method: filter.method,
          status: filter.status,
          from: filter.from,
          to: filter.to,
          skip: pageIndex * _pageSize,
          limit: _pageSize,
        );
    return CatalogPage(
      items: result.items,
      total: result.total,
      pageIndex: pageIndex,
      pageSize: _pageSize,
    );
  }
}
