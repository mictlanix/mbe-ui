import 'package:mbe_ui/features/accounts/domain/accounts_filter.dart';
import 'package:mbe_ui/features/accounts/domain/entities/party_account.dart';
import 'package:mbe_ui/features/accounts/domain/repositories/payables_repository.dart';

import 'payables_fixtures.dart';

/// One recorded `list` call. There is no facility or agent: this side never
/// sends one (spec 084 FR-002).
class PayablesListCall {
  const PayablesListCall({
    required this.sort,
    required this.overdueOnly,
    required this.partyId,
    required this.skip,
    required this.limit,
  });

  final AccountsSort sort;
  final bool overdueOnly;
  final int? partyId;
  final int skip;
  final int limit;
}

/// A scriptable [PayablesRepository] for controller, widget and action tests.
/// Set the `*Result`s, or the `*Handler`s to throw or branch.
class FakePayablesRepository implements PayablesRepository {
  FakePayablesRepository({AccountsPage? page, PartyAccount? account})
    : pageResult = page ?? defaultPayablesPage(),
      accountResult = account ?? domainSupplierAccount();

  AccountsPage pageResult;
  PartyAccount accountResult;

  /// When set, decides the result of each `list` call (it may throw).
  Future<AccountsPage> Function(PayablesListCall call)? listHandler;

  /// When set, decides the result of each `account` call (it may throw).
  Future<PartyAccount> Function(int supplierId)? accountHandler;

  /// When set, decides the result of each `emailStatement` call.
  Future<StatementEmailReceipt> Function(
    int supplierId,
    List<int> contactIds,
    List<String> to,
  )?
  emailHandler;

  final listCalls = <PayablesListCall>[];
  final accountCalls = <int>[];
  final emailCalls =
      <({int supplierId, List<int> contacts, List<String> to})>[];

  @override
  Future<AccountsPage> list({
    required AccountsSort sort,
    required bool overdueOnly,
    int? partyId,
    required int skip,
    required int limit,
  }) async {
    final call = PayablesListCall(
      sort: sort,
      overdueOnly: overdueOnly,
      partyId: partyId,
      skip: skip,
      limit: limit,
    );
    listCalls.add(call);
    final handler = listHandler;
    return handler != null ? handler(call) : pageResult;
  }

  @override
  Future<PartyAccount> account({required int supplierId}) async {
    accountCalls.add(supplierId);
    final handler = accountHandler;
    return handler != null ? handler(supplierId) : accountResult;
  }

  @override
  Future<StatementEmailReceipt> emailStatement({
    required int supplierId,
    required List<int> contactIds,
    required List<String> to,
  }) async {
    emailCalls.add((supplierId: supplierId, contacts: contactIds, to: to));
    final handler = emailHandler;
    if (handler != null) return handler(supplierId, contactIds, to);
    return StatementEmailReceipt(
      recipients: to,
      sentAt: DateTime(2027, 2, 1, 11, 42),
    );
  }
}
