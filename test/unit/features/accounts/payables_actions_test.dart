import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;
import 'package:mocktail/mocktail.dart';

import 'package:mbe_ui/core/errors/api_problem.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/features/accounts/data/payables_repository_impl.dart';
import 'package:mbe_ui/features/accounts/domain/accounts_filter.dart';
import 'package:mbe_ui/features/accounts/presentation/payables/payable_account_provider.dart';
import 'package:mbe_ui/features/accounts/presentation/payables/payables_actions.dart';
import 'package:mbe_ui/features/accounts/presentation/payables/payables_summary_controller.dart';
import 'package:mbe_ui/features/purchases/data/supplier_payment_repository_impl.dart';
import 'package:mbe_ui/features/purchases/domain/repositories/supplier_payment_repository.dart';
import 'package:mbe_ui/features/purchases/presentation/supplier_payments/supplier_payment_providers.dart';

import '../purchases/supplier_payment_fixtures.dart';
import 'fake_payables_repository.dart';

class _MockSupplierPaymentRepository extends Mock
    implements SupplierPaymentRepository {}

AppError _refusal(api.ErrorCode code) => AppError.validation(
  const [],
  null,
  ApiProblem(codeName: code.name, code: code),
);

/// Spec 084 contracts/repository.md, research R11: the apply wraps spec 082's
/// supplier-payment actions and refreshes the two views payables owns.
void main() {
  late FakePayablesRepository payables;
  late _MockSupplierPaymentRepository supplierPayments;
  late ProviderContainer container;
  final amount = Decimal.parse('1500.50');

  setUp(() async {
    payables = FakePayablesRepository();
    supplierPayments = _MockSupplierPaymentRepository();
    when(
      () => supplierPayments.supplierBalance(318),
    ).thenAnswer((_) async => supplierBalance());
    container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        payablesRepositoryProvider.overrideWithValue(payables),
        supplierPaymentRepositoryProvider.overrideWithValue(supplierPayments),
      ],
    );
    addTearDown(container.dispose);
    // What the two payables screens and an open supplier balance watch.
    container.listen(
      payablesSummaryControllerProvider(const AccountsFilter()),
      (_, _) {},
    );
    container.listen(payableAccountProvider(318), (_, _) {});
    container.listen(supplierBalanceProvider(318), (_, _) {});
    await container.read(
      payablesSummaryControllerProvider(const AccountsFilter()).future,
    );
    await container.read(payableAccountProvider(318).future);
    await container.read(supplierBalanceProvider(318).future);
    expect(payables.accountCalls, [318]);
    expect(payables.listCalls, hasLength(1));
    clearInteractions(supplierPayments);
  });

  PayablesActions actions() => container.read(payablesActionsProvider.notifier);

  test(
    'applies one order through spec 082 with the amount as a Decimal',
    () async {
      when(() => supplierPayments.apply(212, any())).thenAnswer(
        (_) async => payment(head: paymentSummary(id: 212, supplierId: 318)),
      );

      final refusal = await actions().apply(
        paymentId: 212,
        orderId: 412,
        supplierId: 318,
        amount: amount,
      );

      expect(refusal, isNull);
      final sent =
          verify(
                () => supplierPayments.apply(212, captureAny()),
              ).captured.single
              as List<({int orderId, Decimal amount})>;
      expect(sent, [(orderId: 412, amount: amount)]);
    },
  );

  test('on success the supplier account, the summary and the supplier '
      'balance are read again', () async {
    when(() => supplierPayments.apply(212, any())).thenAnswer(
      (_) async => payment(head: paymentSummary(id: 212, supplierId: 318)),
    );

    await actions().apply(
      paymentId: 212,
      orderId: 412,
      supplierId: 318,
      amount: amount,
    );
    await container.read(payableAccountProvider(318).future);
    await container.read(
      payablesSummaryControllerProvider(const AccountsFilter()).future,
    );
    await container.pump();

    expect(payables.accountCalls, [318, 318]);
    expect(payables.listCalls, hasLength(2));
    verify(() => supplierPayments.supplierBalance(318)).called(1);
  });

  test('a refusal is handed back, and both views are read again anyway: '
      'the screen was out of date', () async {
    final refused = _refusal(
      api.ErrorCode.supplierPaymentPeriodAmountExceedsBalance,
    );
    when(() => supplierPayments.apply(212, any())).thenThrow(refused);

    final refusal = await actions().apply(
      paymentId: 212,
      orderId: 412,
      supplierId: 318,
      amount: amount,
    );
    await container.read(payableAccountProvider(318).future);
    await container.read(
      payablesSummaryControllerProvider(const AccountsFilter()).future,
    );
    await container.pump();

    expect(refusal, same(refused));
    expect(payables.accountCalls, [318, 318]);
    expect(payables.listCalls, hasLength(2));
  });

  test('every filter and page of the summary is refreshed, not just the '
      'first', () async {
    const filtered = AccountsFilter(overdueOnly: true, partyId: 318);
    container.listen(payablesSummaryControllerProvider(filtered), (_, _) {});
    await container.read(payablesSummaryControllerProvider(filtered).future);
    final before = payables.listCalls.length;
    when(() => supplierPayments.apply(212, any())).thenAnswer(
      (_) async => payment(head: paymentSummary(id: 212, supplierId: 318)),
    );

    await actions().apply(
      paymentId: 212,
      orderId: 412,
      supplierId: 318,
      amount: amount,
    );
    await container.read(payablesSummaryControllerProvider(filtered).future);
    await container.read(
      payablesSummaryControllerProvider(const AccountsFilter()).future,
    );
    await container.pump();

    expect(payables.listCalls.length, before + 2);
  });
}
