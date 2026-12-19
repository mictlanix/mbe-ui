import 'package:mbe_ui/features/sales/domain/entities/payments_summary.dart';

/// Pagos' summary over the analytics query route (spec 089
/// contracts/repository.md). Every failure is an `AppError`.
abstract class PaymentsSummaryRepository {
  /// `POST /analytics/query` with `payments`, `collected` and
  /// `refunds_paid_out`, grouped by [PaymentsSummaryKey.by], no comparison,
  /// over the key's period, branch and filters.
  Future<PaymentsSummary> summary(PaymentsSummaryKey key);
}
