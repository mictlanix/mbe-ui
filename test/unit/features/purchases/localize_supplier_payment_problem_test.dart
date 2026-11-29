import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/errors/api_problem.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/errors/localize_problem.dart';
import 'package:mbe_ui/features/purchases/presentation/supplier_payments/localize_supplier_payment_problem.dart';

import '../../core/errors/problem_test_env.dart';

AppError _refusal(api.ErrorCode code) => AppError.validation(
  const [],
  null,
  ApiProblem(codeName: code.name, code: code),
);

void main() {
  late ProblemEnv env;

  setUpAll(() async => env = await ProblemEnv.load());

  test('not_confirmed reads as a payment refusal, not a print one', () {
    final error = localizeSupplierPaymentProblem(
      _refusal(api.ErrorCode.purchaseOrderPeriodNotConfirmed),
      env.es,
    );

    final message = error.userMessage(env.es, env.fmtEs);
    expect(message, contains('no acepta pagos'));
    expect(message, isNot(contains('imprimir')));
  });

  test('every other error is returned unchanged', () {
    final error = _refusal(api.ErrorCode.supplierPaymentPeriodAlreadyCancelled);
    expect(localizeSupplierPaymentProblem(error, env.es), same(error));

    final cancelled = _refusal(api.ErrorCode.supplierPaymentPeriodCancelled);
    expect(localizeSupplierPaymentProblem(cancelled, env.es), same(cancelled));
  });

  test('080 keeps its own text for the same code', () {
    final raw = _refusal(api.ErrorCode.purchaseOrderPeriodNotConfirmed);
    expect(raw.userMessage(env.es, env.fmtEs), contains('imprimir'));
  });
}
