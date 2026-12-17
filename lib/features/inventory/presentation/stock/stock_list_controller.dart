import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:mbe_ui/features/auth/domain/entities/auth_session.dart';
import 'package:mbe_ui/features/auth/presentation/session/auth_notifier.dart';

part 'stock_list_controller.g.dart';

// TODO(087): rebuilt in T010 (the page, counts and KPI providers replace
// 071's StockListController and StockQuery, removed with the 071 list).

/// The warehouse Existencias starts on (FR-002, research R7): the user's
/// point-of-sale warehouse, from the session settings (mbe-api#369), so it
/// needs no Points of Sale read (#336). No facility rule, since stock has no
/// facility scope. `null` when the user has no point of sale.
@riverpod
Future<int?> stockStartingWarehouse(Ref ref) async {
  final state = ref.watch(authProvider).value;
  return state is AuthAuthenticated
      ? state.user.settings?.pointSaleWarehouseId
      : null;
}
