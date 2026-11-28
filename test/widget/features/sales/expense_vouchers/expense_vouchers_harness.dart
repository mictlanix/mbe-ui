import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mbe_ui/core/access/privilege.dart';
import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/access/user.dart';
import 'package:mbe_ui/core/config/app_settings_provider.dart';
import 'package:mbe_ui/core/domain/entity_status.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/core/storage/shared_preferences_provider.dart';
import 'package:mbe_ui/features/auth/domain/entities/auth_session.dart';
import 'package:mbe_ui/features/auth/presentation/session/auth_notifier.dart';
import 'package:mbe_ui/features/catalog/data/employee_repository_impl.dart';
import 'package:mbe_ui/features/catalog/data/facility_repository_impl.dart';
import 'package:mbe_ui/features/sales/data/cash_session_repository_impl.dart';
import 'package:mbe_ui/features/sales/data/expense_voucher_repository_impl.dart';
import 'package:mbe_ui/features/sales/domain/entities/cash_session.dart';
import 'package:mbe_ui/features/sales/domain/entities/current_session.dart';
import 'package:mbe_ui/features/sales/domain/entities/expense_voucher.dart';
import 'package:mbe_ui/features/sales/domain/repositories/cash_session_repository.dart';
import 'package:mbe_ui/features/sales/domain/repositories/expense_voucher_repository.dart';
import 'package:mbe_ui/features/sales/presentation/expense_vouchers/expense_voucher_detail_screen.dart';
import 'package:mbe_ui/features/sales/presentation/expense_vouchers/expense_vouchers_list_screen.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

class MockExpenseVoucherRepository extends Mock
    implements ExpenseVoucherRepository {}

class MockCashSessionRepository extends Mock implements CashSessionRepository {}

class _FixedAuthNotifier extends AuthNotifier {
  _FixedAuthNotifier(this._state);
  final AuthState _state;
  @override
  Future<AuthState> build() async => _state;
}

/// One voucher `list` call's parts, as the list screen sent them.
typedef VoucherListCall = ({
  ExpenseVoucherStatusFilter? status,
  int? facility,
  int? creator,
  int skip,
  int limit,
});

/// A cash session for the caller's current session.
CashSession aCashSession(int id) => CashSession(
  cashSessionId: id,
  cashDrawerId: 1,
  cashDrawerName: 'Caja 1',
  cashDrawerCode: 'CJ1',
  cashierId: 5,
  cashierName: 'Ana Perez',
  start: DateTime(2026, 11, 28, 9),
  openingAmount: '500',
);

/// The Tickets de gasto screens (spec 081), with the voucher and cash
/// session repositories mocked. The session user is configurable: its
/// ExpenseTicket (82) rights and whether it is an administrator. The caller's
/// cash session defaults to an open one.
///
/// The display-name providers answer "Sucursal {id}".
class ExpenseVouchersHarness {
  final vouchers = MockExpenseVoucherRepository();
  final sessions = MockCashSessionRepository();

  /// Every vouchers `list` call, oldest first.
  final listCalls = <VoucherListCall>[];

  /// The `(from, to)` of every vouchers `list` call, parallel to
  /// [listCalls] (kept apart so [VoucherListCall] stays as the detail tests
  /// know it).
  final listRanges = <(DateTime?, DateTime?)>[];

  /// The last [pump]'s providers.
  late ProviderContainer container;

  /// The session user. [voucherRights] is the raw ExpenseTicket (82) right
  /// (15 = create, read, update and delete).
  static User user({
    int voucherRights = 3,
    bool administrator = false,

    /// Read on Employees (6): the drawer's creator picker.
    bool employeesRead = false,
  }) => User(
    userId: 'clerk',
    email: 'clerk@example.com',
    employeeId: 5,
    administrator: administrator,
    status: EntityStatus.active,
    sessionVersion: 1,
    privileges: [
      if (voucherRights != 0)
        Privilege(
          systemObject: SystemObject.expenseTicket,
          rawValue: voucherRights,
        ),
      if (employeesRead)
        const Privilege(systemObject: SystemObject.employees, rawValue: 2),
    ],
  );

  /// Serves [rows] from `list` as one page of [total] (the row count by
  /// default), recording each call.
  void serve(List<ExpenseVoucherSummary> rows, {int? total}) {
    when(
      () => vouchers.list(
        status: any(named: 'status'),
        facility: any(named: 'facility'),
        creator: any(named: 'creator'),
        from: any(named: 'from'),
        to: any(named: 'to'),
        skip: any(named: 'skip'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer((i) async {
      final skip = i.namedArguments[#skip] as int;
      final limit = i.namedArguments[#limit] as int;
      listRanges.add((
        i.namedArguments[#from] as DateTime?,
        i.namedArguments[#to] as DateTime?,
      ));
      listCalls.add((
        status: i.namedArguments[#status] as ExpenseVoucherStatusFilter?,
        facility: i.namedArguments[#facility] as int?,
        creator: i.namedArguments[#creator] as int?,
        skip: skip,
        limit: limit,
      ));
      return ExpenseVoucherPage(
        items: rows,
        total: total ?? rows.length,
        pageIndex: skip ~/ limit,
        pageSize: limit,
      );
    });
  }

  /// Answers [current] from the caller's `getCurrent`.
  void serveSession(CurrentSession current) =>
      when(() => sessions.getCurrent()).thenAnswer((_) async => current);

  /// Pumps the app at [location] (the list by default). [settle] false pumps
  /// one frame only, to see a loading state.
  Future<GoRouter> pump(
    WidgetTester tester, {
    User? who,
    CurrentSession? session,
    String location = expenseVouchersPath,
    Size surface = const Size(1400, 1000),
    bool settle = true,

    /// Routes the detail address to the real [ExpenseVoucherDetailScreen]
    /// rather than the stand-in the list tests tap through to.
    bool realDetail = false,
    List<Override> extraOverrides = const [],
  }) async {
    serveSession(
      session ??
          CurrentSession(state: SessionState.open, session: aCashSession(77)),
    );
    tester.view.physicalSize = surface;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        authProvider.overrideWith(
          () => _FixedAuthNotifier(
            AuthState.authenticated(token: 't', user: who ?? user()),
          ),
        ),
        expenseVoucherRepositoryProvider.overrideWithValue(vouchers),
        cashSessionRepositoryProvider.overrideWithValue(sessions),
        inputDebounceProvider.overrideWithValue(
          const Duration(milliseconds: 100),
        ),
        facilityDisplayNameProvider.overrideWith(
          (ref, id) async => 'Sucursal $id',
        ),
        employeeDisplayNameProvider.overrideWith(
          (ref, id) async => 'Empleado $id',
        ),
        ...extraOverrides,
      ],
    );
    addTearDown(container.dispose);
    await container.read(authProvider.future);
    final router = GoRouter(
      initialLocation: location,
      routes: [
        GoRoute(
          path: expenseVouchersPath,
          builder: (_, s) => Scaffold(
            body: ExpenseVouchersListScreen(query: ListQuery.fromUri(s.uri)),
          ),
        ),
        // Stand-ins: the list tests' row tap lands on a stub, and the stale
        // banner links to the session's close screen.
        GoRoute(
          path: '$expenseVouchersPath/:id',
          builder: (_, s) => realDetail
              ? ExpenseVoucherDetailScreen(
                  voucherId: int.tryParse(s.pathParameters['id'] ?? ''),
                )
              : Scaffold(
                  body: Text(
                    'voucher ${s.pathParameters['id']}',
                    key: const Key('voucher_stand_in'),
                  ),
                ),
        ),
        GoRoute(
          path: '/sales/cash-sessions/:id',
          builder: (_, s) => Scaffold(
            body: Text(
              'session ${s.pathParameters['id']}',
              key: const Key('session_stand_in'),
            ),
          ),
        ),
      ],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          routerConfig: router,
          locale: const Locale('es', 'MX'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    settle ? await tester.pumpAndSettle() : await tester.pump();
    return router;
  }
}

Finder key(String k) => find.byKey(Key(k));
