import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:mbe_ui/core/widgets/info_banner.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// Why the caller's cash session matters on the current screen (spec 081
/// research R5, contracts/error-messages.md).
enum VoucherSessionBannerKind {
  /// The caller has no open session.
  noSession,

  /// The caller's session was opened on an earlier day and never closed: it
  /// blocks creating and confirming, as in POS and refunds.
  stale,

  /// The draft belongs to another session than the caller's current one, so
  /// confirming moves it into the current session.
  moves,
}

/// What the session is needed for: only the wording changes (spec 082).
enum VoucherSessionPurpose {
  /// Registering and confirming expense vouchers (spec 081): the default.
  expenseVoucher,

  /// Paying a supplier in cash (spec 082).
  supplierPayment,
}

/// The session notice on the vouchers list and on an own draft. The text
/// differs between the list (`forDraft: false`, "registrar tickets de gasto")
/// and a draft ("confirmar este ticket"). A stale session also offers a link
/// to its close screen, pushed so Back returns here, like
/// `PosSessionBlockedBanner`.
class VoucherSessionBanner extends StatelessWidget {
  const VoucherSessionBanner({
    super.key,
    required this.kind,
    this.sessionId,
    this.forDraft = false,
    this.purpose = VoucherSessionPurpose.expenseVoucher,
  });

  final VoucherSessionBannerKind kind;

  /// The stale session to close, or the current session a draft moves into.
  /// Not needed for [VoucherSessionBannerKind.noSession].
  final int? sessionId;

  final bool forDraft;

  /// What to say the session is for. [VoucherSessionPurpose.supplierPayment]
  /// has no draft variant and, with no session, links to the cash sessions
  /// screen so the user can open one.
  final VoucherSessionPurpose purpose;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final id = '${sessionId ?? ''}';
    final payment = purpose == VoucherSessionPurpose.supplierPayment;
    final message = switch (kind) {
      VoucherSessionBannerKind.noSession =>
        payment
            ? l10n.supplierPaymentCashNoSession
            : forDraft
            ? l10n.expenseVoucherBannerDraftNoSession
            : l10n.expenseVoucherBannerNoSession,
      VoucherSessionBannerKind.stale =>
        payment
            ? l10n.supplierPaymentCashStale(id)
            : forDraft
            ? l10n.expenseVoucherBannerDraftStaleSession(id)
            : l10n.expenseVoucherBannerStaleSession(id),
      VoucherSessionBannerKind.moves => l10n.expenseVoucherBannerDraftMoves(id),
    };
    final stale = kind == VoucherSessionBannerKind.stale && sessionId != null;
    final openOne = payment && kind == VoucherSessionBannerKind.noSession;
    return Column(
      key: const Key('voucher_session_banner'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InfoBanner(message: message),
        if (openOne)
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton(
              key: const Key('voucher_session_banner_open'),
              onPressed: () => context.push('/sales/cash-sessions'),
              child: Text(l10n.supplierPaymentCashNoSessionLink),
            ),
          ),
        if (stale)
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton(
              key: const Key('voucher_session_banner_view'),
              onPressed: () => context.push('/sales/cash-sessions/$sessionId'),
              child: Text(l10n.expenseVoucherBannerViewSession),
            ),
          ),
      ],
    );
  }
}
