import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:mbe_ui/features/catalog/data/product_repository_impl.dart';

part 'kardex_controller.g.dart';

// TODO(087): rebuilt in T018 (kardexPageProvider and kardexTotalsProvider
// replace 071's KardexController).

/// "{code} {name}" for the Kardex's selection strip and product picker, or
/// `null` when the product can't be read (a missing Products right, a
/// deleted product or a failed request): the screen then shows `#id`.
@riverpod
Future<String?> kardexProductLabel(Ref ref, int productId) async {
  final product = await ref.watch(productByIdProvider(productId).future);
  return product == null ? null : '${product.code} ${product.name}';
}
