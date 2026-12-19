import 'package:mbe_ui/features/inventory/domain/entities/kardex.dart';
import 'package:mbe_ui/features/inventory/presentation/kardex/kardex_selection.dart';

/// The kardex over the analytics routes (spec 087 contracts/repository.md).
/// Throws `AppError` on failure. The selection is checked first by the
/// presentation layer; the server's coded refusals (`analytics.before_history`
/// with its `earliest`, `kardex.range_reversed`, `facility.other_facility`)
/// still arrive as the error's problem.
abstract class KardexRepository {
  /// `GET /analytics/kardex` for [selection]'s page. [selection] must be
  /// `ready`.
  Future<KardexPage> page(KardexSelection selection);
}
