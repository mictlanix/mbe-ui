import 'package:mbe_ui/features/accounts/domain/accounts_filter.dart';
import 'package:mbe_ui/features/accounts/domain/entities/party_account.dart';

/// Accounts receivable over mbe-api's `/accounts-receivable` (spec 083
/// contracts/repository.md). The statement PDF is not here: it goes through
/// the shared document path (`DocumentKind.customerStatement`), and applying a
/// payment through spec 059's `PaymentEditor`.
abstract interface class ReceivablesRepository {
  /// `GET /accounts-receivable` — one page of customers with an open credit
  /// order, with the totals and scope of the whole filter. [facilityId] null
  /// means every facility, which only a wide-scope caller may ask for (the
  /// controller always passes a scoped user's own facility, research R6).
  /// [limit] is at most 200. [asOf] null is today; an earlier day reads the
  /// stored month-end on or before it, which [AccountsPage.asOf] names.
  Future<AccountsPage> list({
    required AccountsSort sort,
    required bool overdueOnly,
    int? partyId,
    int? salesAgentId,
    int? facilityId,
    DateTime? asOf,
    required int skip,
    required int limit,
  });

  /// `GET /accounts-receivable/{customer_id}` — the customer's figures, open
  /// orders and applicable payments. It takes no facility: the server scopes
  /// it to the caller (research R6).
  Future<PartyAccount> account({required int customerId});

  /// `POST /accounts-receivable/{customer_id}/statement/email` — sends the
  /// statement to the customer's chosen [contactIds] and the typed [to]
  /// addresses. At least one of the two, 1–10 recipients in all.
  Future<StatementEmailReceipt> emailStatement({
    required int customerId,
    required List<int> contactIds,
    required List<String> to,
  });
}
