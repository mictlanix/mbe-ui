import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:mbe_ui/features/catalog/data/product_repository_impl.dart';
import 'package:mbe_ui/features/catalog/data/warehouse_repository_impl.dart';
import 'package:mbe_ui/features/inventory/data/stock_repository_impl.dart';
import 'package:mbe_ui/features/inventory/domain/entities/stock.dart';

part 'product_stock_controller.g.dart';

/// The facility a warehouse belongs to.
typedef WarehouseFacility = ({int facilityId, String facilityName});

/// What the product view shows (spec 071 research R6): the product's stock,
/// its code and name for the title, and the facility of each listed
/// warehouse.
class ProductStockView {
  const ProductStockView({
    required this.stock,
    required this.code,
    required this.name,
    required this.facilities,
  });

  final ProductStock stock;
  final String code;
  final String name;

  /// Keyed by warehouse id. A warehouse whose lookup failed is absent.
  final Map<int, WarehouseFacility> facilities;
}

/// One product's stock in every warehouse, keyed by product id (spec 071
/// US2). A failed stock load keeps the repository's `AppError` (a missing
/// product is a `NotFound`). The name and facility lookups never fail the
/// view: they only label it.
@riverpod
class ProductStockController extends _$ProductStockController {
  @override
  Future<ProductStockView> build(int productId) async {
    final stock = await ref.watch(stockRepositoryProvider).product(productId);

    // Each stock row carries the product's code and name, so the catalog is
    // asked only when there is no row (#345). A stock-only supervisor may
    // lack Products read: then the code stays empty and the screen shows the id.
    var code = '';
    var name = '';
    if (stock.warehouses.isNotEmpty) {
      code = stock.warehouses.first.productCode;
      name = stock.warehouses.first.productName;
    } else {
      final product = await ref.watch(productByIdProvider(productId).future);
      if (product != null) {
        code = product.code;
        name = product.name;
      }
    }

    // `StockRow` carries only the warehouse id: each distinct warehouse comes
    // from the session's shared lookup, which the name cells use too (#345).
    final ids = {for (final row in stock.warehouses) row.warehouseId};
    Future<(int, WarehouseFacility)?> facilityOf(int id) async {
      final w = await ref.watch(warehouseByIdProvider(id).future);
      if (w == null) return null;
      return (id, (facilityId: w.facilityId, facilityName: w.facilityName));
    }

    final resolved = await Future.wait(ids.map(facilityOf));

    return ProductStockView(
      stock: stock,
      code: code,
      name: name,
      facilities: {
        for (final entry in resolved)
          if (entry != null) entry.$1: entry.$2,
      },
    );
  }
}
