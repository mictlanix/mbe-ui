import 'package:decimal/decimal.dart';

import 'package:mbe_ui/features/accounts/domain/accounts_filter.dart';
import 'package:mbe_ui/features/accounts/domain/entities/party_account.dart';
import 'package:mbe_ui/features/accounts/domain/repositories/receivables_repository.dart';

import 'receivables_fixtures.dart';

/// One recorded `list` call.
class ListCall {
  const ListCall({
    required this.sort,
    required this.overdueOnly,
    required this.partyId,
    required this.salesAgentId,
    required this.facilityId,
    this.asOf,
    required this.skip,
    required this.limit,
  });

  final AccountsSort sort;
  final bool overdueOnly;
  final int? partyId;
  final int? salesAgentId;
  final int? facilityId;
  final DateTime? asOf;
  final int skip;
  final int limit;
}

/// A scriptable [ReceivablesRepository] for controller, widget and action
/// tests. Set the `*Result`s, or the `*Handler`s to throw or branch.
class FakeReceivablesRepository implements ReceivablesRepository {
  FakeReceivablesRepository({AccountsPage? page, PartyAccount? account})
    : pageResult = page ?? defaultPage(),
      accountResult = account ?? domainAccount();

  AccountsPage pageResult;
  PartyAccount accountResult;

  /// When set, decides the result of each `list` call (it may throw).
  Future<AccountsPage> Function(ListCall call)? listHandler;

  /// When set, decides the result of each `account` call (it may throw).
  Future<PartyAccount> Function(int customerId)? accountHandler;

  /// When set, decides the result of each `emailStatement` call.
  Future<StatementEmailReceipt> Function(
    int customerId,
    List<int> contactIds,
    List<String> to,
  )?
  emailHandler;

  final listCalls = <ListCall>[];
  final accountCalls = <int>[];
  final emailCalls =
      <({int customerId, List<int> contacts, List<String> to})>[];

  @override
  Future<AccountsPage> list({
    required AccountsSort sort,
    required bool overdueOnly,
    int? partyId,
    int? salesAgentId,
    int? facilityId,
    DateTime? asOf,
    required int skip,
    required int limit,
  }) async {
    final call = ListCall(
      sort: sort,
      overdueOnly: overdueOnly,
      partyId: partyId,
      salesAgentId: salesAgentId,
      facilityId: facilityId,
      asOf: asOf,
      skip: skip,
      limit: limit,
    );
    listCalls.add(call);
    final handler = listHandler;
    return handler != null ? handler(call) : pageResult;
  }

  @override
  Future<PartyAccount> account({required int customerId}) async {
    accountCalls.add(customerId);
    final handler = accountHandler;
    return handler != null ? handler(customerId) : accountResult;
  }

  @override
  Future<StatementEmailReceipt> emailStatement({
    required int customerId,
    required List<int> contactIds,
    required List<String> to,
  }) async {
    emailCalls.add((customerId: customerId, contacts: contactIds, to: to));
    final handler = emailHandler;
    if (handler != null) return handler(customerId, contactIds, to);
    return StatementEmailReceipt(
      recipients: to,
      sentAt: DateTime(2026, 11, 29, 11, 42),
    );
  }
}

/// A page of two customers: one over its limit, one with no limit.
AccountsPage defaultPage({
  List<PartyAccountSummary>? items,
  int? total,
  bool allFacilities = true,
  int? facilityId,
}) {
  final rows =
      items ??
      [
        domainSummary(),
        domainSummary(
          partyId: 8,
          name: 'Ferremat del Sureste',
          owed: '51020.00',
          overdue: '0.00',
          credit: '0.00',
          net: '51020.00',
          utilization: null,
          creditLimit: null,
          availableCredit: null,
          salesAgentName: null,
        ),
      ];
  return AccountsPage(
    items: rows,
    total: total ?? rows.length,
    scope: AccountScope(facilityId: facilityId, allFacilities: allFacilities),
    totals: AccountTotals(
      owed: Decimal.parse('147420.00'),
      overdue: Decimal.parse('40200.00'),
      buckets: domainBuckets(
        current: '107220.00',
        d1: '30000.00',
        d2: '10200.00',
      ),
    ),
  );
}
