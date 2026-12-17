import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:mbe_ui/features/catalog/data/product_repository_impl.dart';
import 'package:mbe_ui/features/inventory/data/kardex_repository_impl.dart';
import 'package:mbe_ui/features/inventory/domain/entities/kardex.dart';
import 'package:mbe_ui/features/inventory/presentation/kardex/kardex_selection.dart';

part 'kardex_controller.g.dart';

/// One page of a product's kardex in one warehouse (spec 087 US4,
/// contracts/repository.md), keyed by the screen's [KardexSelection], which
/// carries the page: `GET /analytics/kardex` skips `pageIndex` ×
/// [kardexPageSize]. Only a `ready` selection asks; an incomplete one, a
/// reversed range or a start before the stock history holds `null`. A
/// failure keeps the repository's `AppError`.
@riverpod
Future<KardexPage?> kardexPage(Ref ref, KardexSelection selection) async {
  if (selection.state != KardexSelectionState.ready) return null;
  return ref.read(kardexRepositoryProvider).page(selection);
}

/// The range's totals in and out (research R4: the kardex sends none). Key
/// it on the selection without its page (`copyWith(pageIndex: 0)`), so
/// paging asks once per range. `null` unless the selection is `ready`.
@riverpod
Future<KardexTotals?> kardexTotals(Ref ref, KardexSelection selection) async {
  if (selection.state != KardexSelectionState.ready) return null;
  return ref.read(kardexRepositoryProvider).totals(selection);
}

/// "{code} {name}" for the Kardex's selection strip and product picker, or
/// `null` when the product can't be read (a missing Products right, a
/// deleted product or a failed request): the screen then shows `#id`.
@riverpod
Future<String?> kardexProductLabel(Ref ref, int productId) async {
  final product = await ref.watch(productByIdProvider(productId).future);
  return product == null ? null : '${product.code} ${product.name}';
}
