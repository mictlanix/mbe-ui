import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/widgets/catalog_pagination.dart';
import 'package:mbe_ui/features/sales/data/expense_voucher_repository_impl.dart';
import 'package:mbe_ui/features/sales/domain/entities/expense_voucher.dart';
import 'package:mbe_ui/features/sales/presentation/expense_vouchers/expense_vouchers_filter.dart';
import 'package:mbe_ui/features/sales/presentation/expense_vouchers/voucher_current_employee.dart';

part 'expense_vouchers_list_controller.g.dart';

const _pageSize = 20;

/// Fetches and holds the "Tickets de gasto" page (spec 081 research R12):
/// server paging, filtered by the URL facets.
///
/// `mine` sends the signed-in employee id as `creator` (a user with no
/// employee id sends nothing); a picked creator wins. `facility` is sent only
/// for an administrator: anyone else is scoped by the server.
@riverpod
class ExpenseVouchersListController extends _$ExpenseVouchersListController {
  @override
  Future<ExpenseVoucherPage> build(ExpenseVouchersFilter filter) {
    final isAdministrator = ref.watch(accessControlProvider).isAdministrator;
    final creator =
        filter.creatorId ??
        (filter.mine ? ref.watch(currentEmployeeIdProvider) : null);
    return fetchClampedPage(
      pageIndex: filter.pageIndex,
      pageSize: _pageSize,
      fetch: (pageIndex) async {
        final result = await ref
            .read(expenseVoucherRepositoryProvider)
            .list(
              status: filter.status,
              facility: isAdministrator ? filter.facilityId : null,
              creator: creator,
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
      },
    );
  }
}
