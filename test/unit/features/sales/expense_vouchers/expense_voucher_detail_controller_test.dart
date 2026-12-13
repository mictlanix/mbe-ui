import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/features/sales/data/cash_session_repository_impl.dart';
import 'package:mbe_ui/features/sales/data/expense_voucher_repository_impl.dart';
import 'package:mbe_ui/features/sales/domain/entities/cash_session.dart';
import 'package:mbe_ui/features/sales/domain/entities/current_session.dart';
import 'package:mbe_ui/features/sales/domain/entities/expense_voucher.dart';
import 'package:mbe_ui/features/sales/domain/repositories/cash_session_repository.dart';
import 'package:mbe_ui/features/sales/domain/repositories/expense_voucher_repository.dart';
import 'package:mbe_ui/features/sales/presentation/expense_vouchers/expense_voucher_detail_controller.dart';

import 'expense_voucher_fixtures.dart';

class MockExpenseVoucherRepository extends Mock
    implements ExpenseVoucherRepository {}

class MockCashSessionRepository extends Mock implements CashSessionRepository {}

CashSession _session({DateTime? end}) => CashSession(
  cashSessionId: 77,
  cashDrawerId: 1,
  cashDrawerName: 'Caja 1',
  cashDrawerCode: 'CJ1',
  cashierId: 5,
  cashierName: 'Ana Perez',
  start: DateTime(2026, 11, 28, 9),
  end: end,
  openingAmount: '500',
);

/// Spec 081 research R6 (T008).
void main() {
  late MockExpenseVoucherRepository vouchers;
  late MockCashSessionRepository sessions;
  late ProviderContainer container;
  final provider = expenseVoucherDetailControllerProvider(410);
  final current = CurrentSession(state: SessionState.open, session: _session());

  setUp(() {
    vouchers = MockExpenseVoucherRepository();
    sessions = MockCashSessionRepository();
    when(
      () => sessions.get(cashSessionId: 77),
    ).thenAnswer((_) async => _session());
    when(() => sessions.getCurrent()).thenAnswer((_) async => current);
    container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        expenseVoucherRepositoryProvider.overrideWithValue(vouchers),
        cashSessionRepositoryProvider.overrideWithValue(sessions),
      ],
    );
    addTearDown(container.dispose);
  });

  /// Keeps the autodispose family alive, as the screen does. Called after the
  /// stubs, since listening builds the provider.
  Future<ExpenseVoucherDetail> load() {
    container.listen(provider, (_, _) {});
    return container.read(provider.future);
  }

  test(
    'a draft loads the voucher, its session and the caller session',
    () async {
      when(() => vouchers.get(410)).thenAnswer((_) async => aVoucher());

      final detail = await load();

      expect(detail.voucher, aVoucher());
      expect(detail.voucherSession?.cashSessionId, 77);
      expect(detail.callerSession, current);
    },
  );

  test('a confirmed voucher skips the caller session', () async {
    when(
      () => vouchers.get(410),
    ).thenAnswer((_) async => aVoucher(state: ExpenseVoucherState.confirmed));

    final detail = await load();

    expect(detail.voucherSession, isNotNull);
    expect(detail.callerSession, isNull);
    verifyNever(() => sessions.getCurrent());
  });

  test('a failed session read keeps the voucher', () async {
    when(() => vouchers.get(410)).thenAnswer((_) async => aVoucher());
    when(
      () => sessions.get(cashSessionId: 77),
    ).thenAnswer((_) async => throw const AppError.network());

    final detail = await load();

    expect(detail.voucher, aVoucher());
    expect(detail.voucherSession, isNull);
    expect(detail.callerSession, current);
  });

  test('a failed voucher read is an error', () async {
    when(
      () => vouchers.get(410),
    ).thenAnswer((_) async => throw const AppError.network());
    container.listen(provider, (_, _) {});

    await expectLater(
      container.read(provider.future),
      throwsA(isA<NetworkError>()),
    );
    verifyNever(() => sessions.get(cashSessionId: any(named: 'cashSessionId')));
  });

  test('a 404 or 403 on the voucher keeps its AppError', () async {
    for (final error in const [
      AppError.notFound(),
      AppError.auth('forbidden'),
    ]) {
      when(() => vouchers.get(410)).thenAnswer((_) async => throw error);
      final fresh = ProviderContainer(
        retry: (_, _) => null,
        overrides: [
          expenseVoucherRepositoryProvider.overrideWithValue(vouchers),
          cashSessionRepositoryProvider.overrideWithValue(sessions),
        ],
      );
      addTearDown(fresh.dispose);
      fresh.listen(provider, (_, _) {});

      await expectLater(fresh.read(provider.future), throwsA(error));
    }
  });

  test('put shows the voucher and keeps the sessions', () async {
    when(() => vouchers.get(410)).thenAnswer((_) async => aVoucher());
    await load();
    clearInteractions(vouchers);
    clearInteractions(sessions);

    final written = aVoucher(comment: 'written');
    container.read(provider.notifier).put(written);

    final detail = container.read(provider).value!;
    expect(detail.voucher, written);
    expect(detail.voucherSession?.cashSessionId, 77);
    expect(detail.callerSession, current);
    verifyNoMoreInteractions(vouchers);
    verifyNoMoreInteractions(sessions);
  });

  test('put of a voucher in another session drops the held session', () async {
    when(() => vouchers.get(410)).thenAnswer((_) async => aVoucher());
    await load();

    container
        .read(provider.notifier)
        .put(aVoucher(state: ExpenseVoucherState.confirmed, cashSessionId: 90));

    expect(container.read(provider).value?.voucherSession, isNull);
  });

  test('put of a draft confirmed into the caller session takes that session '
      'as its own (#421)', () async {
    final closed = _session(
      end: DateTime(2026, 11, 27, 20),
    ).copyWith(cashSessionId: 60);
    when(() => sessions.get(cashSessionId: 60)).thenAnswer((_) async => closed);
    when(
      () => vouchers.get(410),
    ).thenAnswer((_) async => aVoucher(cashSessionId: 60));
    await load();
    clearInteractions(sessions);

    container
        .read(provider.notifier)
        .put(aVoucher(state: ExpenseVoucherState.confirmed, cashSessionId: 77));

    final session = container.read(provider).value?.voucherSession;
    expect(session?.cashSessionId, 77);
    expect(session?.cashDrawerName, 'Caja 1');
    verifyNoMoreInteractions(sessions);
  });

  test('refresh reloads the voucher and both sessions', () async {
    when(() => vouchers.get(410)).thenAnswer((_) async => aVoucher());
    await load();
    when(
      () => vouchers.get(410),
    ).thenAnswer((_) async => aVoucher(comment: 'later'));
    when(
      () => sessions.get(cashSessionId: 77),
    ).thenAnswer((_) async => _session(end: DateTime(2026, 11, 28, 18)));

    await container.read(provider.notifier).refresh();

    final detail = container.read(provider).value!;
    expect(detail.voucher.comment, 'later');
    expect(detail.voucherSession?.end, isNotNull);
    verify(() => sessions.getCurrent()).called(2);
  });
}
