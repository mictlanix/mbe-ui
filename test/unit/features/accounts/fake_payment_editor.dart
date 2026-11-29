import 'dart:async';

import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/features/sales/presentation/payments/payment_editor_controller.dart';

/// One recorded apply.
typedef ApplyCall = ({int paymentId, int saleId, String amount});

/// Spec 059's editor with the write scripted, for the spec 083 tests: it
/// records each call, waits for [gate] when one is given, then answers with
/// [refusal] (null = it went through).
class FakePaymentEditor extends PaymentEditor {
  FakePaymentEditor(this.calls, {this.refusal, this.gate});

  final List<ApplyCall> calls;
  final AppError? refusal;
  final Completer<void>? gate;

  @override
  Future<AppError?> apply({
    required int paymentId,
    required int saleId,
    required String amount,
  }) async {
    calls.add((paymentId: paymentId, saleId: saleId, amount: amount));
    await gate?.future;
    return refusal;
  }
}
