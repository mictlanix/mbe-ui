import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:mbe_ui/core/widgets/catalog_pagination.dart';
import 'package:mbe_ui/features/purchases/data/purchase_order_repository_impl.dart';
import 'package:mbe_ui/features/purchases/domain/entities/purchase_order.dart';
import 'package:mbe_ui/features/purchases/presentation/to_purchase/to_purchase_filter.dart';

part 'to_purchase_controller.g.dart';

/// Groups shown per page on Por comprar.
const toPurchasePageSize = 20;

/// Fetches and holds one Por comprar page (spec 080 FR-007, research R5):
/// server paging, search and facets (mictlanix/mbe-api#354), in the server's
/// order. A page past the last one is clamped to the last.
@riverpod
class ToPurchaseController extends _$ToPurchaseController {
  @override
  Future<ToPurchasePage> build(ToPurchaseFilter filter) => fetchClampedPage(
    pageIndex: filter.pageIndex,
    pageSize: toPurchasePageSize,
    fetch: (pageIndex) {
      final search = filter.search.trim();
      return ref
          .read(purchaseOrderRepositoryProvider)
          .toPurchase(
            facilityId: filter.facilityId,
            supplierId: filter.supplierId,
            noSupplier: filter.noSupplier,
            search: search.isEmpty ? null : search,
            skip: pageIndex * toPurchasePageSize,
            limit: toPurchasePageSize,
          );
    },
  );
}
