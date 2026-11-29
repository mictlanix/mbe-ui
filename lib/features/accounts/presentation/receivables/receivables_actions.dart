import 'package:decimal/decimal.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/receivable_account_provider.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/receivables_summary_controller.dart';
import 'package:mbe_ui/features/sales/presentation/payments/payment_editor_controller.dart';

part 'receivables_actions.g.dart';

/// The writes of the receivables screens (spec 083 FR-011, FR-013, research
/// R11): applying a payment to an open order.
///
/// The write itself is spec 059's [PaymentEditor.apply], so a payment, its
/// applications, the Pagos list and the order's own views refresh exactly as
/// they do there. This adds the two views this feature owns: the customer's
/// account and the summary, whose totals, buckets and rows all move.
///
/// Keep-alive: a write outlives the dialog that started it, so the provider
/// must not dispose between the request and its refresh.
@Riverpod(keepAlive: true)
class ReceivablesActions extends _$ReceivablesActions {
  @override
  void build() {}

  /// Applies [amount] of payment [paymentId] to order [saleId] of customer
  /// [customerId]. Returns the refusal, or null when it went through.
  ///
  /// The two views are invalidated either way: a refusal means the screen was
  /// out of date (an order settled, a payment used up elsewhere), and the
  /// fresh read is what the user needs next (US3 #5).
  Future<AppError?> apply({
    required int paymentId,
    required int saleId,
    required int customerId,
    required Decimal amount,
  }) async {
    final refusal = await ref
        .read(paymentEditorProvider.notifier)
        .apply(
          paymentId: paymentId,
          saleId: saleId,
          // The server reads a decimal string, "1500" or "1500.5" alike.
          amount: amount.toString(),
        );
    ref.invalidate(receivableAccountProvider(customerId));
    // Every filter and page: the figures of any of them may have moved.
    ref.invalidate(receivablesSummaryControllerProvider);
    return refusal;
  }
}
