import 'package:mbe_api_client/mbe_api_client.dart' as api;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/widgets/catalog_pagination.dart';
import 'package:mbe_ui/features/accounts/data/receivables_repository_impl.dart';
import 'package:mbe_ui/features/accounts/domain/accounts_filter.dart';
import 'package:mbe_ui/features/accounts/domain/entities/party_account.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/accounts_scope.dart';

part 'receivables_summary_controller.g.dart';

/// Rows per page. The server allows up to 200 and defaults to 50.
const receivablesPageSize = 50;

/// What the summary screen shows: the page, the scope the server says it
/// covered, and the totals of the whole filter.
class ReceivablesView {
  const ReceivablesView({
    required this.page,
    required this.scope,
    required this.totals,
    this.asOf,
    this.missingMonthEnds = const [],
    this.facilityRefused = false,
  });

  final CatalogPage<PartyAccountSummary> page;
  final AccountScope scope;
  final AccountTotals? totals;

  /// The day the balances are at, as the server answered (mbe-api#388).
  final DateTime? asOf;

  /// Receivable month-ends never recorded: the list is then empty (#556).
  final List<DateTime> missingMonthEnds;

  /// The server refused the facility named in the address (403
  /// `facility.other_facility`), so this page was loaded without it. The
  /// screen says so and drops the facet from the URL (spec Edge Cases).
  final bool facilityRefused;
}

/// Fetches and holds the receivables summary (spec 083 FR-002, FR-004,
/// FR-005, research R4/R6): one request per page, with the totals and scope in
/// the same response.
///
/// A scoped user's request always carries their own facility, never the
/// server's default. A wide user's carries the filter's, and a refused one is
/// retried once without it. The screen must not watch this for
/// [NoFacilityScope]: there is nothing to scope the request to.
@riverpod
class ReceivablesSummaryController extends _$ReceivablesSummaryController {
  @override
  Future<ReceivablesView> build(AccountsFilter filter) async {
    final scope = ref.watch(accountsScopeProvider);
    final int? facilityId = switch (scope) {
      WideAccountsScope() => filter.facilityId,
      ScopedAccountsScope(:final facilityId) => facilityId,
      NoFacilityScope() => throw StateError(
        'The summary must not load for a user with no facility',
      ),
    };

    try {
      return await _load(filter, facilityId);
    } on AppError catch (e) {
      final refused =
          e.problem?.code == api.ErrorCode.facilityPeriodOtherFacility;
      // Only a wide user's own facet can be refused. A scoped user sends their
      // own facility, so a refusal there is a real fault and is surfaced.
      if (refused && scope is WideAccountsScope && facilityId != null) {
        return _load(filter, null, facilityRefused: true);
      }
      rethrow;
    }
  }

  Future<ReceivablesView> _load(
    AccountsFilter filter,
    int? facilityId, {
    bool facilityRefused = false,
  }) async {
    AccountsPage? last;
    final page = await fetchClampedPage<PartyAccountSummary>(
      pageIndex: filter.pageIndex,
      pageSize: receivablesPageSize,
      fetch: (pageIndex) async {
        final result = await ref
            .read(receivablesRepositoryProvider)
            .list(
              sort: filter.sort,
              overdueOnly: filter.overdueOnly,
              partyId: filter.partyId,
              salesAgentId: filter.salesAgentId,
              facilityId: facilityId,
              asOf: filter.asOf,
              skip: pageIndex * receivablesPageSize,
              limit: receivablesPageSize,
            );
        last = result;
        return CatalogPage(
          items: result.items,
          total: result.total,
          pageIndex: pageIndex,
          pageSize: receivablesPageSize,
        );
      },
    );
    return ReceivablesView(
      page: page,
      scope: last!.scope,
      totals: last!.totals,
      asOf: last!.asOf,
      missingMonthEnds: last!.missingMonthEnds,
      facilityRefused: facilityRefused,
    );
  }
}
