import 'package:mbe_ui/features/sales/domain/entities/payments_summary.dart';
import 'package:mbe_ui/features/sales/domain/repositories/payments_summary_repository.dart';

import 'payments_summary_fixtures.dart';

/// A scriptable [PaymentsSummaryRepository]: answers [result] (by method),
/// [branchResult] when the key asks by branch, or whatever [handler] returns
/// or throws. Every key asked is recorded in [calls].
class FakePaymentsSummaryRepository implements PaymentsSummaryRepository {
  PaymentsSummary result = aPaymentsSummary();
  PaymentsSummary branchResult = aBranchSummary();

  Future<PaymentsSummary> Function(PaymentsSummaryKey key)? handler;

  final calls = <PaymentsSummaryKey>[];

  @override
  Future<PaymentsSummary> summary(PaymentsSummaryKey key) async {
    calls.add(key);
    final h = handler;
    if (h != null) return h(key);
    return key.by == SummaryBy.facility ? branchResult : result;
  }
}
