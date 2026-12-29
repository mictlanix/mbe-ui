import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:mbe_ui/core/widgets/catalog_pagination.dart';
import 'package:mbe_ui/features/accounts/data/payables_repository_impl.dart';
import 'package:mbe_ui/features/accounts/domain/accounts_filter.dart';
import 'package:mbe_ui/features/accounts/domain/entities/party_account.dart';

part 'payables_summary_controller.g.dart';

/// Rows per page. The server allows up to 200 and defaults to 50.
const payablesPageSize = 50;

/// What the payables summary screen shows: the page, the totals of the whole
/// filter, and the balance cutoff (null before go-live).
class PayablesView {
  const PayablesView({
    required this.page,
    required this.totals,
    required this.cutoff,
  });

  final CatalogPage<PartyAccountSummary> page;
  final AccountTotals? totals;

  /// Only orders confirmed on or after it count. Null means balances start at
  /// go-live, so nothing is listed yet (spec 084 FR-007).
  final DateTime? cutoff;
}

/// Fetches and holds the payables summary (spec 084 FR-002, FR-004, FR-005,
/// research R4): one request per page, with the totals and the cutoff in the
/// same response.
///
/// It is company-wide, so it never sends a facility or a sales agent: the
/// repository has no parameter for either. The screen hands it a filter that
/// is already cleaned of both (data-model "Filter").
@riverpod
class PayablesSummaryController extends _$PayablesSummaryController {
  @override
  Future<PayablesView> build(AccountsFilter filter) async {
    AccountsPage? last;
    final page = await fetchClampedPage<PartyAccountSummary>(
      pageIndex: filter.pageIndex,
      pageSize: payablesPageSize,
      fetch: (pageIndex) async {
        final result = await ref
            .read(payablesRepositoryProvider)
            .list(
              sort: filter.sort,
              overdueOnly: filter.overdueOnly,
              partyId: filter.partyId,
              skip: pageIndex * payablesPageSize,
              limit: payablesPageSize,
            );
        last = result;
        return CatalogPage(
          items: result.items,
          total: result.total,
          pageIndex: pageIndex,
          pageSize: payablesPageSize,
        );
      },
    );
    return PayablesView(page: page, totals: last!.totals, cutoff: last!.cutoff);
  }
}
