import 'package:mbe_ui/features/accounts/domain/accounts_filter.dart';
import 'package:mbe_ui/features/accounts/domain/entities/party_account.dart';

/// Accounts payable over mbe-api's `/accounts-payable` (spec 084
/// contracts/repository.md). It is company-wide: no facility, no sales agent.
/// The statement PDF is not here: it goes through the shared document path
/// (`DocumentKind.supplierStatement`), and applying a payment through spec
/// 082's `SupplierPaymentActions`.
abstract interface class PayablesRepository {
  /// `GET /accounts-payable` — one page of suppliers with an open purchase
  /// order, with the totals of the whole filter and the balance cutoff
  /// ([AccountsPage.cutoff], null before go-live). [limit] is at most 200.
  Future<AccountsPage> list({
    required AccountsSort sort,
    required bool overdueOnly,
    int? partyId,
    required int skip,
    required int limit,
  });

  /// `GET /accounts-payable/{supplier_id}` — the supplier's figures, open
  /// orders and the payments with credit that can be applied.
  Future<PartyAccount> account({required int supplierId});

  /// `POST /accounts-payable/{supplier_id}/statement/email` — sends the
  /// statement to the supplier's chosen [contactIds] and the typed [to]
  /// addresses. At least one of the two, 1–10 recipients in all.
  Future<StatementEmailReceipt> emailStatement({
    required int supplierId,
    required List<int> contactIds,
    required List<String> to,
  });
}
