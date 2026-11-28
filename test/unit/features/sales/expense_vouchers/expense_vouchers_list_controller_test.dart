import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:mbe_ui/core/access/user.dart';
import 'package:mbe_ui/core/domain/entity_status.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/features/auth/domain/entities/auth_session.dart';
import 'package:mbe_ui/features/auth/presentation/session/auth_notifier.dart';
import 'package:mbe_ui/features/sales/data/expense_voucher_repository_impl.dart';
import 'package:mbe_ui/features/sales/domain/entities/expense_voucher.dart';
import 'package:mbe_ui/features/sales/domain/repositories/expense_voucher_repository.dart';
import 'package:mbe_ui/features/sales/presentation/expense_vouchers/expense_vouchers_filter.dart';
import 'package:mbe_ui/features/sales/presentation/expense_vouchers/expense_vouchers_list_controller.dart';

import 'expense_voucher_fixtures.dart';

class MockExpenseVoucherRepository extends Mock
    implements ExpenseVoucherRepository {}

class _FixedAuthNotifier extends AuthNotifier {
  _FixedAuthNotifier(this._state);
  final AuthState _state;
  @override
  Future<AuthState> build() async => _state;
}

User _user({bool administrator = false, int? employeeId = 5}) => User(
  userId: 'u-1',
  email: 'user@example.com',
  employeeId: employeeId,
  administrator: administrator,
  status: EntityStatus.active,
  sessionVersion: 1,
  privileges: const [],
);

/// Spec 081 research R12 (T011).
void main() {
  late MockExpenseVoucherRepository repository;

  setUp(() => repository = MockExpenseVoucherRepository());

  Future<ProviderContainer> container({User? user}) async {
    final c = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        expenseVoucherRepositoryProvider.overrideWithValue(repository),
        authProvider.overrideWith(
          () => _FixedAuthNotifier(
            AuthState.authenticated(token: 't', user: user ?? _user()),
          ),
        ),
      ],
    );
    addTearDown(c.dispose);
    await c.read(authProvider.future);
    return c;
  }

  When<Future<ExpenseVoucherPage>> whenList() => when(
    () => repository.list(
      status: any(named: 'status'),
      facility: any(named: 'facility'),
      creator: any(named: 'creator'),
      from: any(named: 'from'),
      to: any(named: 'to'),
      skip: any(named: 'skip'),
      limit: any(named: 'limit'),
    ),
  );

  /// A fake server holding [rows], paged by `skip` and `limit`.
  void serve(List<ExpenseVoucherSummary> rows) {
    whenList().thenAnswer((invocation) async {
      final skip = invocation.namedArguments[#skip] as int;
      final limit = invocation.namedArguments[#limit] as int;
      final end = (skip + limit).clamp(0, rows.length);
      return ExpenseVoucherPage(
        items: skip >= rows.length ? const [] : rows.sublist(skip, end),
        total: rows.length,
        pageIndex: skip ~/ limit,
        pageSize: limit,
      );
    });
  }

  Future<ExpenseVoucherPage> read(
    ProviderContainer c,
    ExpenseVouchersFilter filter,
  ) => c.read(expenseVouchersListControllerProvider(filter).future);

  void verifyCall({
    ExpenseVoucherStatusFilter? status,
    int? facility,
    int? creator,
    DateTime? from,
    DateTime? to,
    int skip = 0,
  }) => verify(
    () => repository.list(
      status: status,
      facility: facility,
      creator: creator,
      from: from,
      to: to,
      skip: skip,
      limit: 20,
    ),
  ).called(1);

  test('the default sends no filters, 20 per page', () async {
    serve([aVoucherSummary()]);

    await read(await container(), const ExpenseVouchersFilter());

    verifyCall();
  });

  test('mine sends the signed-in employee id as creator', () async {
    serve([aVoucherSummary()]);

    await read(
      await container(user: _user(employeeId: 42)),
      const ExpenseVouchersFilter(mine: true),
    );

    verifyCall(creator: 42);
  });

  test('mine without an employee id sends no creator', () async {
    serve([aVoucherSummary()]);

    await read(
      await container(user: _user(employeeId: null)),
      const ExpenseVouchersFilter(mine: true),
    );

    verifyCall();
  });

  test('a picked creator overrides mine', () async {
    serve([aVoucherSummary()]);

    await read(
      await container(user: _user(employeeId: 42)),
      const ExpenseVouchersFilter(mine: true, creatorId: 9),
    );

    verifyCall(creator: 9);
  });

  test('the facility is sent for an administrator', () async {
    serve([aVoucherSummary()]);

    await read(
      await container(user: _user(administrator: true)),
      const ExpenseVouchersFilter(facilityId: 3),
    );

    verifyCall(facility: 3);
  });

  test('the facility is dropped for anyone else', () async {
    serve([aVoucherSummary()]);

    await read(await container(), const ExpenseVouchersFilter(facilityId: 3));

    verifyCall();
  });

  test('the status and the dates reach the repository', () async {
    serve([aVoucherSummary()]);

    await read(
      await container(),
      ExpenseVouchersFilter(
        status: ExpenseVoucherStatusFilter.completed,
        from: DateTime(2026, 11, 1),
        to: DateTime(2026, 11, 30),
      ),
    );

    verifyCall(
      status: ExpenseVoucherStatusFilter.completed,
      from: DateTime(2026, 11, 1),
      to: DateTime(2026, 11, 30),
    );
  });

  test('paging maps to skip', () async {
    serve([for (var i = 50; i >= 1; i--) aVoucherSummary(id: i)]);

    final page = await read(
      await container(),
      const ExpenseVouchersFilter(pageIndex: 1),
    );

    expect(page.items, hasLength(20));
    expect(page.items.first.id, 30);
    expect(page.total, 50);
    expect(page.pageIndex, 1);
    verifyCall(skip: 20);
  });

  test('a page past the end is clamped to the last page', () async {
    serve([for (var i = 25; i >= 1; i--) aVoucherSummary(id: i)]);

    final page = await read(
      await container(),
      const ExpenseVouchersFilter(pageIndex: 7),
    );

    expect(page.pageIndex, 1);
    expect(page.items, hasLength(5));
  });

  test('a failure becomes an AsyncError carrying the AppError', () async {
    whenList().thenAnswer((_) async => throw const AppError.network());
    final c = await container();
    final provider = expenseVouchersListControllerProvider(
      const ExpenseVouchersFilter(),
    );
    c.listen(provider, (_, _) {});

    await expectLater(c.read(provider.future), throwsA(isA<NetworkError>()));
    expect(c.read(provider), isA<AsyncError<ExpenseVoucherPage>>());
  });
}
