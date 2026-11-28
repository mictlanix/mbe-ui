import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;
import 'package:mocktail/mocktail.dart';

import 'package:mbe_ui/core/errors/api_problem.dart';
import 'package:mbe_ui/core/access/user.dart';
import 'package:mbe_ui/core/domain/entity_status.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/features/auth/domain/entities/auth_session.dart';
import 'package:mbe_ui/features/auth/presentation/session/auth_notifier.dart';
import 'package:mbe_ui/features/sales/data/cash_session_repository_impl.dart';
import 'package:mbe_ui/features/sales/data/expense_voucher_repository_impl.dart';
import 'package:mbe_ui/features/sales/domain/entities/cash_session.dart';
import 'package:mbe_ui/features/sales/domain/entities/current_session.dart';
import 'package:mbe_ui/features/sales/domain/entities/expense_voucher.dart';
import 'package:mbe_ui/features/sales/domain/repositories/cash_session_repository.dart';
import 'package:mbe_ui/features/sales/domain/repositories/expense_voucher_repository.dart';
import 'package:mbe_ui/features/sales/presentation/cash_session_detail_controller.dart';
import 'package:mbe_ui/features/sales/presentation/expense_vouchers/expense_voucher_actions.dart';
import 'package:mbe_ui/features/sales/presentation/expense_vouchers/expense_voucher_detail_controller.dart';
import 'package:mbe_ui/features/sales/presentation/expense_vouchers/expense_vouchers_filter.dart';
import 'package:mbe_ui/features/sales/presentation/expense_vouchers/expense_vouchers_list_controller.dart';

import 'expense_voucher_fixtures.dart';

class MockExpenseVoucherRepository extends Mock
    implements ExpenseVoucherRepository {}

class MockCashSessionRepository extends Mock implements CashSessionRepository {}

class _FixedAuthNotifier extends AuthNotifier {
  @override
  Future<AuthState> build() async => AuthState.authenticated(
    token: 't',
    user: User(
      userId: 'u-1',
      email: 'user@example.com',
      administrator: false,
      status: EntityStatus.active,
      sessionVersion: 1,
      privileges: const [],
    ),
  );
}

const _id = 410;

CashSession _session(int id) => CashSession(
  cashSessionId: id,
  cashDrawerId: 1,
  cashDrawerName: 'Caja 1',
  cashDrawerCode: 'CJ1',
  cashierId: 5,
  cashierName: 'Ana Perez',
  start: DateTime(2026, 11, 28, 9),
  openingAmount: '500',
);

AppError _refusal(String codeName, api.ErrorCode code) => AppError.validation(
  [],
  codeName,
  ApiProblem(codeName: codeName, code: code),
);

/// Spec 081 contracts/repository.md, research R5 and R13 (T010).
void main() {
  late MockExpenseVoucherRepository repository;
  late MockCashSessionRepository sessions;
  late ProviderContainer container;
  final detail = expenseVoucherDetailControllerProvider(_id);
  final written = aVoucher(comment: 'written');
  final open = CurrentSession(state: SessionState.open, session: _session(77));

  setUpAll(() => registerFallbackValue(Decimal.zero));

  setUp(() async {
    repository = MockExpenseVoucherRepository();
    sessions = MockCashSessionRepository();
    when(() => repository.get(_id)).thenAnswer((_) async => aVoucher());
    when(
      () => sessions.get(cashSessionId: any(named: 'cashSessionId')),
    ).thenAnswer(
      (i) async => _session(i.namedArguments[#cashSessionId] as int),
    );
    when(() => sessions.getCurrent()).thenAnswer((_) async => open);
    container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        expenseVoucherRepositoryProvider.overrideWithValue(repository),
        cashSessionRepositoryProvider.overrideWithValue(sessions),
        authProvider.overrideWith(_FixedAuthNotifier.new),
      ],
    );
    addTearDown(container.dispose);
    await container.read(authProvider.future);
    // The detail screen keeps it alive.
    container.listen(detail, (_, _) {});
    await container.read(detail.future);
    clearInteractions(repository);
    clearInteractions(sessions);
  });

  ExpenseVoucherActions actions() =>
      container.read(expenseVoucherActionsProvider.notifier);

  /// Keeps a Cortes de caja detail alive and counts its builds.
  Future<void> watchSession(int id) async {
    final provider = cashSessionDetailControllerProvider(id);
    container.listen(provider, (_, _) {});
    await container.read(provider.future);
    clearInteractions(sessions);
  }

  /// Each write on voucher [_id], the repository call it makes.
  final cases =
      <
        ({
          String name,
          Future<AppError?> Function(ExpenseVoucherActions a) run,
          Future<ExpenseVoucher> Function() call,
        })
      >[
        (
          name: 'updateNotes',
          run: (a) => a.updateNotes(_id, 'n'),
          call: () => repository.updateNotes(_id, 'n'),
        ),
        (
          name: 'addLine',
          run: (a) =>
              a.addLine(_id, expenseId: 7, amount: Decimal.ten, comment: 'c'),
          call: () => repository.addLine(
            _id,
            expenseId: 7,
            amount: Decimal.ten,
            comment: 'c',
          ),
        ),
        (
          name: 'updateLine',
          run: (a) => a.updateLine(_id, 900, amount: Decimal.ten),
          call: () => repository.updateLine(
            _id,
            900,
            expenseId: null,
            amount: Decimal.ten,
            comment: null,
          ),
        ),
        (
          name: 'removeLine',
          run: (a) => a.removeLine(_id, 900),
          call: () => repository.removeLine(_id, 900),
        ),
        (
          name: 'confirm',
          run: (a) => a.confirm(_id),
          call: () => repository.confirm(_id),
        ),
        (
          name: 'cancel',
          run: (a) => a.cancel(_id),
          call: () => repository.cancel(_id),
        ),
        (
          name: 'voidVoucher',
          run: (a) => a.voidVoucher(_id, 'why'),
          call: () => repository.voidVoucher(_id, 'why'),
        ),
      ];

  for (final c in cases) {
    group(c.name, () {
      test('puts the response into the detail and returns null', () async {
        when(c.call).thenAnswer((_) async => written);

        final error = await c.run(actions());

        expect(error, isNull);
        expect(container.read(detail).value?.voucher, written);
        verifyNever(() => repository.get(_id));
      });

      test('reloads the vouchers list on success only', () async {
        when(
          () => repository.list(
            status: any(named: 'status'),
            facility: any(named: 'facility'),
            creator: any(named: 'creator'),
            from: any(named: 'from'),
            to: any(named: 'to'),
            skip: any(named: 'skip'),
            limit: any(named: 'limit'),
          ),
        ).thenAnswer((_) async => aVoucherPage());
        final list = expenseVouchersListControllerProvider(
          const ExpenseVouchersFilter(),
        );
        container.listen(list, (_, _) {});
        await container.read(list.future);
        Future<ExpenseVoucherPage> listed() => repository.list(
          status: null,
          facility: null,
          creator: null,
          from: null,
          to: null,
          skip: 0,
          limit: 20,
        );
        clearInteractions(repository);

        when(c.call).thenAnswer(
          (_) async => throw _refusal(
            'expense_voucher.total_not_positive',
            api.ErrorCode.expenseVoucherPeriodTotalNotPositive,
          ),
        );
        await c.run(actions());
        await Future<void>.delayed(Duration.zero);
        verifyNever(listed);

        when(c.call).thenAnswer((_) async => written);
        await c.run(actions());
        await container.read(list.future);
        verify(listed).called(1);
      });

      test('a refusal comes back and leaves the detail', () async {
        final refusal = _refusal(
          'expense_voucher.total_not_positive',
          api.ErrorCode.expenseVoucherPeriodTotalNotPositive,
        );
        when(c.call).thenAnswer((_) async => throw refusal);

        final error = await c.run(actions());

        expect(error, refusal);
        expect(container.read(detail).value?.voucher, aVoucher());
        verifyNever(() => repository.get(_id));
      });

      test(
        'reloads the Cortes de caja detail only on confirm and void',
        () async {
          when(c.call).thenAnswer((_) async => written);
          await watchSession(77);

          await c.run(actions());
          await Future<void>.delayed(Duration.zero);
          await container.read(cashSessionDetailControllerProvider(77).future);

          final reloads = c.name == 'confirm' || c.name == 'voidVoucher';
          Future<CashSession> read() => sessions.get(cashSessionId: 77);
          if (reloads) {
            verify(read).called(1);
          } else {
            verifyNever(read);
          }
        },
      );
    });
  }

  test('confirm reloads the response session, not the draft one', () async {
    when(
      () => repository.confirm(_id),
    ).thenAnswer((_) async => aVoucher(cashSessionId: 90));
    await watchSession(90);

    await actions().confirm(_id);
    await container.read(cashSessionDetailControllerProvider(90).future);

    verify(() => sessions.get(cashSessionId: 90)).called(1);
  });

  group('create', () {
    test('returns the new id', () async {
      when(
        () => repository.create(),
      ).thenAnswer((_) async => aVoucher(id: 555));

      final result = await actions().create();

      expect(result.error, isNull);
      expect(result.id, 555);
    });

    test('a refusal returns the error and no id', () async {
      final refusal = _refusal(
        'cash_session.not_open',
        api.ErrorCode.cashSessionPeriodNotOpen,
      );
      when(() => repository.create()).thenAnswer((_) async => throw refusal);

      final result = await actions().create();

      expect(result.error, refusal);
      expect(result.id, isNull);
    });

    for (final state in [SessionState.stale, SessionState.none]) {
      test('a $state session sends nothing', () async {
        when(
          () => sessions.getCurrent(),
        ).thenAnswer((_) async => CurrentSession(state: state));

        final result = await actions().create();

        expect(
          result.error?.problem?.code,
          api.ErrorCode.cashSessionPeriodNotOpen,
        );
        expect(result.id, isNull);
        verifyNever(() => repository.create());
      });
    }

    test('a failed session read sends nothing', () async {
      when(
        () => sessions.getCurrent(),
      ).thenAnswer((_) async => throw const AppError.network());

      final result = await actions().create();

      expect(
        result.error?.problem?.code,
        api.ErrorCode.cashSessionPeriodNotOpen,
      );
      verifyNever(() => repository.create());
    });
  });

  group('confirm without a valid session', () {
    test('a stale session sends nothing', () async {
      when(() => sessions.getCurrent()).thenAnswer(
        (_) async =>
            CurrentSession(state: SessionState.stale, session: _session(77)),
      );

      final error = await actions().confirm(_id);

      expect(error?.problem?.code, api.ErrorCode.cashSessionPeriodNotOpen);
      verifyNever(() => repository.confirm(_id));
    });

    test('a failed session read sends nothing', () async {
      when(
        () => sessions.getCurrent(),
      ).thenAnswer((_) async => throw const AppError.network());

      final error = await actions().confirm(_id);

      expect(error?.problem?.code, api.ErrorCode.cashSessionPeriodNotOpen);
      verifyNever(() => repository.confirm(_id));
    });
  });

  group('after a refusal the detail reloads on', () {
    final codes = {
      'expense_voucher.not_cashier':
          api.ErrorCode.expenseVoucherPeriodNotCashier,
      'expense_voucher.not_confirmed':
          api.ErrorCode.expenseVoucherPeriodNotConfirmed,
      'document.not_editable': api.ErrorCode.documentPeriodNotEditable,
      'cash_session.closed': api.ErrorCode.cashSessionPeriodClosed,
      'cash_session.not_open': api.ErrorCode.cashSessionPeriodNotOpen,
      'lock.busy': api.ErrorCode.lockPeriodBusy,
    };
    for (final entry in codes.entries) {
      test(entry.key, () async {
        final refusal = _refusal(entry.key, entry.value);
        when(
          () => repository.cancel(_id),
        ).thenAnswer((_) async => throw refusal);
        when(
          () => repository.get(_id),
        ).thenAnswer((_) async => aVoucher(comment: 'reloaded'));

        final error = await actions().cancel(_id);

        expect(error, refusal);
        verify(() => repository.get(_id)).called(1);
        expect(container.read(detail).value?.voucher.comment, 'reloaded');
      });
    }

    test('but not on another refusal', () async {
      when(() => repository.cancel(_id)).thenAnswer(
        (_) async => throw _refusal(
          'expense_voucher.total_not_positive',
          api.ErrorCode.expenseVoucherPeriodTotalNotPositive,
        ),
      );

      await actions().cancel(_id);

      verifyNever(() => repository.get(_id));
    });

    test('and a refusal with no detail loaded reads nothing', () async {
      when(() => repository.cancel(999)).thenAnswer(
        (_) async => throw _refusal('lock.busy', api.ErrorCode.lockPeriodBusy),
      );

      await actions().cancel(999);

      verifyNever(() => repository.get(999));
    });
  });
}
