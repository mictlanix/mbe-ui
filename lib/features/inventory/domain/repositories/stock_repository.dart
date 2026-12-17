import 'package:mbe_ui/features/inventory/domain/entities/stock.dart';

/// Stock levels (spec 071), over the generated `StockApi`. Every method
/// throws `AppError` on failure.
abstract class StockRepository {
  /// `GET /stock/products/{product}`: one product in every warehouse.
  Future<ProductStock> product(int productId);
}
