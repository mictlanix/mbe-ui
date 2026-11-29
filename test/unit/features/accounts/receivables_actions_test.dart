import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/features/accounts/data/receivables_repository_impl.dart';
import 'package:mbe_ui/features/accounts/domain/accounts_filter.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/receivable_account_provider.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/receivables_actions.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/receivables_summary_controller.dart';
import 'package:mbe_ui/features/sales/presentation/payments/payment_editor_controller.dart';
import 'package:mbe_ui/features/sales/presentation/register_controller.dart'
    show userFacilityIdProvider;

import 'accounts_test_access.dart';
import 'fake_payment_editor.dart';
import 'fake_receivables_repository.dart';

void main() {
  late FakeReceivablesRepository repository;
  late List<ApplyCall> editorCalls;

  ProviderContainer containerWith({AppError? refusal}) {
    repository = FakeReceivablesRepository();
    editorCalls = [];
    final container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        receivablesRepositoryProvider.overrideWithValue(repository),
        accessControlProvider.overrideWithValue(
          accessFor(const {}, administrator: true),
        ),
        userFacilityIdProvider.overrideWithValue(51),
        paymentEditorProvider.overrideWith(
          () => FakePaymentEditor(editorCalls, refusal: refusal),
        ),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  /// Loads the summary and the account, as the two screens would.
  Future<void> openBoth(ProviderContainer container) async {
    container.listen(
      receivablesSummaryControllerProvider(const AccountsFilter()),
      (_, _) {},
    );
    container.listen(receivableAccountProvider(7), (_, _) {});
    await container.read(
      receivablesSummaryControllerProvider(const AccountsFilter()).future,
    );
    await container.read(receivableAccountProvider(7).future);
  }

  test(
    'applies through spec 059 with the amount as a decimal string',
    () async {
      final container = containerWith();

      final refusal = await container
          .read(receivablesActionsProvider.notifier)
          .apply(
            paymentId: 4410,
            saleId: 881,
            customerId: 7,
            amount: Decimal.parse('1500.50'),
          );

      expect(refusal, isNull);
      expect(editorCalls, [(paymentId: 4410, saleId: 881, amount: '1500.5')]);
    },
  );

  test('on success the account and the summary are read again', () async {
    final container = containerWith();
    await openBoth(container);
    expect(repository.accountCalls, [7]);
    expect(repository.listCalls, hasLength(1));

    await container
        .read(receivablesActionsProvider.notifier)
        .apply(
          paymentId: 4410,
          saleId: 881,
          customerId: 7,
          amount: Decimal.parse('1500'),
        );
    await container.read(receivableAccountProvider(7).future);
    await container.read(
      receivablesSummaryControllerProvider(const AccountsFilter()).future,
    );

    expect(repository.accountCalls, [7, 7]);
    expect(repository.listCalls, hasLength(2));
  });

  test('a refusal is returned, and both views are read again too', () async {
    const refusal = AppError.server();
    final container = containerWith(refusal: refusal);
    await openBoth(container);

    final result = await container
        .read(receivablesActionsProvider.notifier)
        .apply(
          paymentId: 4410,
          saleId: 881,
          customerId: 7,
          amount: Decimal.parse('1500'),
        );
    await container.read(receivableAccountProvider(7).future);
    await container.read(
      receivablesSummaryControllerProvider(const AccountsFilter()).future,
    );

    expect(result, same(refusal));
    expect(repository.accountCalls, [7, 7]);
    expect(repository.listCalls, hasLength(2));
  });

  test(
    'every filter of the summary is refreshed, not only the open one',
    () async {
      final container = containerWith();
      const overdue = AccountsFilter(overdueOnly: true);
      container.listen(
        receivablesSummaryControllerProvider(overdue),
        (_, _) {},
      );
      container.listen(
        receivablesSummaryControllerProvider(const AccountsFilter()),
        (_, _) {},
      );
      await container.read(
        receivablesSummaryControllerProvider(overdue).future,
      );
      await container.read(
        receivablesSummaryControllerProvider(const AccountsFilter()).future,
      );
      expect(repository.listCalls, hasLength(2));

      await container
          .read(receivablesActionsProvider.notifier)
          .apply(paymentId: 1, saleId: 2, customerId: 7, amount: Decimal.one);
      await container.read(
        receivablesSummaryControllerProvider(overdue).future,
      );
      await container.read(
        receivablesSummaryControllerProvider(const AccountsFilter()).future,
      );

      expect(repository.listCalls, hasLength(4));
    },
  );

  test('another customer\'s account is left alone', () async {
    final container = containerWith();
    container.listen(receivableAccountProvider(7), (_, _) {});
    container.listen(receivableAccountProvider(8), (_, _) {});
    await container.read(receivableAccountProvider(7).future);
    await container.read(receivableAccountProvider(8).future);

    await container
        .read(receivablesActionsProvider.notifier)
        .apply(paymentId: 1, saleId: 2, customerId: 7, amount: Decimal.one);
    await container.read(receivableAccountProvider(7).future);
    await container.read(receivableAccountProvider(8).future);

    expect(repository.accountCalls, [7, 8, 7]);
  });
}
