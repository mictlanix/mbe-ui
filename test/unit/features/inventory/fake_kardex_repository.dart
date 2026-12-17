import 'package:mbe_ui/features/inventory/domain/entities/kardex.dart';
import 'package:mbe_ui/features/inventory/domain/repositories/kardex_repository.dart';
import 'package:mbe_ui/features/inventory/presentation/kardex/kardex_selection.dart';

import 'kardex_fixtures.dart';

/// A scriptable [KardexRepository]. Set a `*Result`, or a `*Handler` to throw
/// or branch; every call is recorded.
class FakeKardexRepository implements KardexRepository {
  KardexPage pageResult = aKardexPage();
  KardexTotals totalsResult = aKardexTotals();

  Future<KardexPage> Function(KardexSelection selection)? pageHandler;
  Future<KardexTotals> Function(KardexSelection selection)? totalsHandler;

  final pageCalls = <KardexSelection>[];
  final totalsCalls = <KardexSelection>[];

  @override
  Future<KardexPage> page(KardexSelection selection) async {
    pageCalls.add(selection);
    final handler = pageHandler;
    return handler != null ? handler(selection) : pageResult;
  }

  @override
  Future<KardexTotals> totals(KardexSelection selection) async {
    totalsCalls.add(selection);
    final handler = totalsHandler;
    return handler != null ? handler(selection) : totalsResult;
  }
}
