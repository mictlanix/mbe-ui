import 'dart:async';

import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;
import 'package:mocktail/mocktail.dart';

import 'package:mbe_ui/core/errors/api_problem.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/widgets/catalog_pagination.dart';
import 'package:mbe_ui/features/accounts/domain/accounts_filter.dart';
import 'package:mbe_ui/features/accounts/domain/entities/party_account.dart';
import 'package:mbe_ui/features/accounts/presentation/payables/payable_account_provider.dart';
import 'package:mbe_ui/features/accounts/presentation/payables/payables_summary_controller.dart';
import 'package:mbe_ui/features/purchases/data/supplier_payment_repository_impl.dart';
import 'package:mbe_ui/features/purchases/domain/entities/supplier_payment.dart';
import 'package:mbe_ui/features/purchases/domain/repositories/supplier_payment_repository.dart';
import 'package:mbe_ui/features/purchases/presentation/supplier_payments/supplier_payment_actions.dart';
import 'package:mbe_ui/features/purchases/presentation/supplier_payments/supplier_payment_detail_controller.dart';
import 'package:mbe_ui/features/purchases/presentation/supplier_payments/supplier_payment_providers.dart';
import 'package:mbe_ui/features/purchases/presentation/supplier_payments/supplier_payments_filter.dart';
import 'package:mbe_ui/features/purchases/presentation/supplier_payments/supplier_payments_list_controller.dart';
import 'package:mbe_ui/features/sales/domain/entities/current_session.dart';
import 'package:mbe_ui/features/sales/presentation/current_session_controller.dart';

import 'supplier_payment_fixtures.dart';

class MockSupplierPaymentRepository extends Mock
    implements SupplierPaymentRepository {}

var _listBuilds = 0;
var _balanceBuilds = 0;
var _order1Builds = 0;
var _order2Builds = 0;
var _sessionBuilds = 0;
var _accountBuilds = 0;
var _summaryBuilds = 0;

class _CountingSummary extends PayablesSummaryController {
  @override
  Future<PayablesView> build(AccountsFilter filter) {
    _summaryBuilds++;
    return Completer<PayablesView>().future;
  }
}

class _CountingList extends SupplierPaymentsListController {
  @override
  Future<SupplierPaymentPage> build(SupplierPaymentsFilter filter) async {
    _listBuilds++;
    return const CatalogPage<SupplierPaymentSummary>(
      items: [],
      total: 0,
      pageIndex: 0,
      pageSize: 20,
    );
  }
}

class _CountingSession extends CurrentSessionController {
  @override
  Future<CurrentSession> build() async {
    _sessionBuilds++;
    return const CurrentSession(state: SessionState.none);
  }
}

AppError _refusal(api.ErrorCode code) => AppError.validation(
  const [],
  null,
  ApiProblem(codeName: code.name, code: code),
);

/// Spec 082 contracts/repository.md, research R16 (T011).
void main() {
  late MockSupplierPaymentRepository repository;
  late ProviderContainer container;
  final detail = supplierPaymentDetailControllerProvider(501);
  final applied = [(orderId: 11080, amount: Decimal.parse('400'))];

  setUpAll(() => registerFallbackValue(Decimal.zero));

  setUp(() async {
    repository = MockSupplierPaymentRepository();
    _listBuilds = _balanceBuilds = _order1Builds = _order2Builds = 0;
    _sessionBuilds = 0;
    when(() => repository.get(501)).thenAnswer((_) async => payment());
    when(() => repository.supplierBalance(12)).thenAnswer((_) async {
      _balanceBuilds++;
      return supplierBalance();
    });
    when(() => repository.orderPayments(11080)).thenAnswer((_) async {
      _order1Builds++;
      return orderPayments();
    });
    when(() => repository.orderPayments(11081)).thenAnswer((_) async {
      _order2Builds++;
      return orderPayments(orderId: 11081);
    });
    container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        supplierPaymentRepositoryProvider.overrideWithValue(repository),
        supplierPaymentsListControllerProvider(
          const SupplierPaymentsFilter(),
        ).overrideWith(_CountingList.new),
        currentSessionControllerProvider.overrideWith(_CountingSession.new),
        payableAccountProvider(12).overrideWith((ref) {
          _accountBuilds++;
          return Completer<PartyAccount>().future;
        }),
        payablesSummaryControllerProvider(
          const AccountsFilter(),
        ).overrideWith(_CountingSummary.new),
      ],
    );
    addTearDown(container.dispose);
    // Everything an open screen would be watching.
    container.listen(detail, (_, _) {});
    container.listen(
      supplierPaymentsListControllerProvider(const SupplierPaymentsFilter()),
      (_, _) {},
    );
    container.listen(supplierBalanceProvider(12), (_, _) {});
    container.listen(purchaseOrderPaymentsProvider(11080), (_, _) {});
    container.listen(purchaseOrderPaymentsProvider(11081), (_, _) {});
    container.listen(currentSessionControllerProvider, (_, _) {});
    // The supplier's account and the summary, open under the payment (#474).
    container.listen(payableAccountProvider(12), (_, _) {});
    container.listen(
      payablesSummaryControllerProvider(const AccountsFilter()),
      (_, _) {},
    );
    await container.read(detail.future);
    await container.read(supplierBalanceProvider(12).future);
    await container.read(purchaseOrderPaymentsProvider(11080).future);
    await container.read(purchaseOrderPaymentsProvider(11081).future);
    await container.read(currentSessionControllerProvider.future);
    await container.read(
      supplierPaymentsListControllerProvider(
        const SupplierPaymentsFilter(),
      ).future,
    );
    _listBuilds = _balanceBuilds = _order1Builds = _order2Builds = 0;
    _sessionBuilds = _accountBuilds = _summaryBuilds = 0;
    clearInteractions(repository);
  });

  SupplierPaymentActions actions() =>
      container.read(supplierPaymentActionsProvider.notifier);

  test('apply puts the answer in the detail without another GET and '
      'refreshes the list, the balance and the touched order', () async {
    final answer = payment(
      applications: [application(), application(id: 9002, orderId: 11081)],
    );
    when(() => repository.apply(501, applied)).thenAnswer((_) async => answer);

    final error = await actions().apply(501, applied, supplierId: 12);
    await container.pump();

    expect(error, isNull);
    expect(container.read(detail).value, answer);
    verifyNever(() => repository.get(501));
    expect(_listBuilds, 1);
    expect(_balanceBuilds, 1);
    expect(_order1Builds, 1);
    expect(_order2Builds, 1, reason: 'the response names order 11081 too');
    expect(_sessionBuilds, 0, reason: 'not a cash payment');
    expect(_accountBuilds, 1, reason: "the supplier's account (#474)");
    expect(_summaryBuilds, 1, reason: 'the payables summary (#474)');
  });

  test('create answers the new payment and refreshes the same views', () async {
    when(
      () => repository.create(
        supplierId: 12,
        amount: Decimal.parse('1000'),
        method: 3,
        date: null,
        reference: null,
        comment: null,
        facilityId: null,
        applications: applied,
      ),
    ).thenAnswer((_) async => payment());

    final result = await actions().create(
      supplierId: 12,
      amount: Decimal.parse('1000'),
      method: 3,
      applications: applied,
    );
    await container.pump();

    expect(result.error, isNull);
    expect(result.payment!.id, 501);
    expect(_listBuilds, 1);
    expect(_balanceBuilds, 1);
    expect(_order1Builds, 1);
  });

  test('a cash payment also refreshes the caller session', () async {
    when(
      () => repository.create(
        supplierId: 12,
        amount: Decimal.parse('50'),
        method: 1,
        date: null,
        reference: null,
        comment: null,
        facilityId: null,
        applications: const [],
      ),
    ).thenAnswer((_) async => cashPayment());

    await actions().create(
      supplierId: 12,
      amount: Decimal.parse('50'),
      method: 1,
    );
    await container.pump();

    expect(_sessionBuilds, 1);
  });

  test('reverse and cancel put the answer in the detail', () async {
    final reversed = payment(applications: [application(reversed: true)]);
    when(
      () => repository.reverse(501, 9001, reason: 'mal'),
    ).thenAnswer((_) async => reversed);

    expect(await actions().reverse(501, 9001, reason: 'mal'), isNull);
    expect(container.read(detail).value, reversed);
    await container.pump();
    expect(_order1Builds, 1, reason: 'the reverse refreshed its order');
    expect(_accountBuilds, 1, reason: "the supplier's account (#474)");
    expect(_summaryBuilds, 1, reason: 'the payables summary (#474)');

    final cancelled = cancelledPayment();
    when(
      () => repository.cancel(501, reason: 'dup'),
    ).thenAnswer((_) async => cancelled);

    expect(await actions().cancel(501, reason: 'dup'), isNull);
    expect(container.read(detail).value, cancelled);
    await container.pump();
    expect(_order1Builds, 2, reason: 'the cancel refreshed it again');
    expect(_accountBuilds, 2);
    expect(_summaryBuilds, 2);
  });

  test(
    'a refusal comes back as the error and leaves the screen alone',
    () async {
      final refusal = _refusal(api.ErrorCode.supplierPaymentPeriodCutoffNotSet);
      when(() => repository.apply(501, applied)).thenThrow(refusal);

      final error = await actions().apply(501, applied, supplierId: 12);
      await container.pump();

      expect(error, same(refusal));
      verifyNever(() => repository.get(501));
      expect(_listBuilds, 0);
      expect(_balanceBuilds, 0);
      expect(_accountBuilds, 0);
      expect(_summaryBuilds, 0);
    },
  );

  test('a stale refusal reloads the detail and the balances', () async {
    for (final code in [
      api.ErrorCode.supplierPaymentPeriodAlreadyCancelled,
      api.ErrorCode.supplierPaymentPeriodApplicationAlreadyReversed,
      api.ErrorCode.supplierPaymentPeriodAmountExceedsBalance,
      api.ErrorCode.supplierPaymentPeriodAmountsExceedCredit,
    ]) {
      _listBuilds = _balanceBuilds = _order1Builds = 0;
      _accountBuilds = _summaryBuilds = 0;
      clearInteractions(repository);
      when(() => repository.apply(501, applied)).thenThrow(_refusal(code));

      final error = await actions().apply(501, applied, supplierId: 12);
      await container.pump();

      expect(isStaleSupplierPaymentRefusal(error!), isTrue, reason: '$code');
      verify(() => repository.get(501)).called(1);
      expect(_balanceBuilds, 1, reason: '$code');
      expect(_order1Builds, 1, reason: '$code');
      expect(_listBuilds, 1, reason: '$code');
      expect(_accountBuilds, 1, reason: '$code');
      expect(_summaryBuilds, 1, reason: '$code');
    }
  });

  test('other refusals are not stale', () {
    expect(
      isStaleSupplierPaymentRefusal(
        _refusal(api.ErrorCode.supplierPaymentPeriodOrderOtherSupplier),
      ),
      isFalse,
    );
  });
}
