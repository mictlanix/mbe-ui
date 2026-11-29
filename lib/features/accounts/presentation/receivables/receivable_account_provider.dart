import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:mbe_ui/features/accounts/data/receivables_repository_impl.dart';
import 'package:mbe_ui/features/accounts/domain/entities/party_account.dart';

part 'receivable_account_provider.g.dart';

/// One customer's account: the figures, the open orders and the payments that
/// can be applied (spec 083 FR-007, FR-008). One request. The server scopes it
/// to the caller, so a scoped user sees their own facility's orders only and a
/// wide user every facility's (research R6).
///
/// Auto-dispose and keyed by the customer, so leaving the screen drops it and
/// an apply invalidates exactly this one (FR-013).
@riverpod
Future<PartyAccount> receivableAccount(Ref ref, int customerId) =>
    ref.watch(receivablesRepositoryProvider).account(customerId: customerId);
