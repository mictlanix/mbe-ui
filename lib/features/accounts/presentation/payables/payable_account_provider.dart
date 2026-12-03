import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:mbe_ui/features/accounts/data/payables_repository_impl.dart';
import 'package:mbe_ui/features/accounts/domain/entities/party_account.dart';

part 'payable_account_provider.g.dart';

/// One supplier's account: the figures, the open orders and the payments with
/// credit that can be applied (spec 084 FR-008, FR-010). One request. It is
/// company-wide for every reader of 19, so there is no facility to scope by.
///
/// Auto-dispose and keyed by the supplier, so leaving the screen drops it and
/// an apply invalidates exactly this one (FR-014).
@riverpod
Future<PartyAccount> payableAccount(Ref ref, int supplierId) =>
    ref.watch(payablesRepositoryProvider).account(supplierId: supplierId);
