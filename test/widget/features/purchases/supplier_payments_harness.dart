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
import 'package:mbe_ui/core/access/user_settings.dart';
import 'package:mbe_ui/core/config/app_settings_provider.dart';
import 'package:mbe_ui/core/domain/entity_status.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/core/storage/shared_preferences_provider.dart';
import 'package:mbe_ui/features/auth/domain/entities/auth_session.dart';
import 'package:mbe_ui/features/auth/presentation/session/auth_notifier.dart';
import 'package:mbe_ui/features/catalog/data/employee_repository_impl.dart';
import 'package:mbe_ui/features/catalog/data/facility_repository_impl.dart';
import 'package:mbe_ui/features/catalog/data/supplier_repository_impl.dart';
import 'package:mbe_ui/features/catalog/domain/repositories/facility_repository.dart';
import 'package:mbe_ui/features/catalog/domain/repositories/supplier_repository.dart';
import 'package:mbe_ui/features/purchases/data/supplier_payment_repository_impl.dart';
import 'package:mbe_ui/features/purchases/domain/entities/supplier_payment.dart';
import 'package:mbe_ui/features/purchases/domain/repositories/supplier_payment_repository.dart';
import 'package:mbe_ui/features/purchases/presentation/supplier_payments/supplier_payment_detail_screen.dart';
import 'package:mbe_ui/features/purchases/presentation/supplier_payments/supplier_payments_list_screen.dart';
import 'package:mbe_ui/features/purchases/presentation/supplier_payments/supplier_payments_paths.dart';
import 'package:mbe_ui/features/sales/data/cash_session_repository_impl.dart';
import 'package:mbe_ui/features/sales/domain/entities/cash_session.dart';
import 'package:mbe_ui/features/sales/domain/entities/current_session.dart';
import 'package:mbe_ui/features/sales/domain/repositories/cash_session_repository.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

class MockSupplierPaymentRepository extends Mock
    implements SupplierPaymentRepository {}

class MockCashSessionRepository extends Mock implements CashSessionRepository {}

class MockSupplierRepository extends Mock implements SupplierRepository {}

class MockFacilityRepository extends Mock implements FacilityRepository {}

class _FixedAuthNotifier extends AuthNotifier {
  _FixedAuthNotifier(this._state);
  final AuthState _state;
  @override
  Future<AuthState> build() async => _state;
}

/// One payments `list` call's parts, as the list screen sent them.
typedef PaymentListCall = ({
  int? supplierId,
  int? facilityId,
  int? method,
  SupplierPaymentStatus? status,
  int skip,
  int limit,
});

/// A cash session: open by default, closed when [end] is given.
CashSession aCashSession(int id, {DateTime? end}) => CashSession(
  cashSessionId: id,
  cashDrawerId: 1,
  cashDrawerName: 'Caja 1',
  cashDrawerCode: 'CJ1',
  cashierId: 5,
  cashierName: 'Ana Perez',
  start: DateTime(2026, 11, 28, 9),
  end: end,
  openingAmount: '500',
);

/// The supplier payments screens (spec 082), with the payment, supplier and
/// cash session repositories mocked. The session user is configurable: its
/// SupplierPayment (21) rights, its other reads, whether it is an
/// administrator and its facility. The caller's cash session defaults to an
/// open one.
///
/// The display-name providers answer "Sucursal {id}", "Empleado {id}" and
/// "Proveedor {id}".
class SupplierPaymentsHarness {
  final payments = MockSupplierPaymentRepository();
  final suppliers = MockSupplierRepository();
  final sessions = MockCashSessionRepository();
  final facilities = MockFacilityRepository();

  /// Every payments `list` call, oldest first.
  final listCalls = <PaymentListCall>[];

  /// The last [pump]'s providers.
  late ProviderContainer container;

  /// The session user. [paymentRights] is the raw SupplierPayment (21) right
  /// (15 = create, read, update and delete); [orderRights] the raw
  /// PurchasesOrders (20) right.
  static User user({
    int paymentRights = 15,
    int orderRights = 2,
    bool posRead = true,
    bool suppliersRead = true,
    bool facilitiesRead = true,
    bool administrator = false,
    int? facilityId = 2,
  }) => User(
    userId: 'clerk',
    email: 'clerk@example.com',
    employeeId: 5,
    administrator: administrator,
    status: EntityStatus.active,
    sessionVersion: 1,
    settings: UserSettings(facilityId: facilityId),
    privileges: [
      if (paymentRights != 0)
        Privilege(
          systemObject: SystemObject.supplierPayment,
          rawValue: paymentRights,
        ),
      if (orderRights != 0)
        Privilege(
          systemObject: SystemObject.purchasesOrders,
          rawValue: orderRights,
        ),
      if (posRead) const Privilege(systemObject: SystemObject.pos, rawValue: 2),
      if (suppliersRead)
        const Privilege(systemObject: SystemObject.suppliers, rawValue: 2),
      if (facilitiesRead)
        const Privilege(systemObject: SystemObject.facilities, rawValue: 2),
    ],
  );

  /// Serves [rows] from `list` as one page of [total] (the row count by
  /// default), recording each call.
  void serve(List<SupplierPaymentSummary> rows, {int? total}) {
    when(
      () => payments.list(
        supplierId: any(named: 'supplierId'),
        facilityId: any(named: 'facilityId'),
        method: any(named: 'method'),
        status: any(named: 'status'),
        from: any(named: 'from'),
        to: any(named: 'to'),
        skip: any(named: 'skip'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer((i) async {
      final skip = i.namedArguments[#skip] as int;
      final limit = i.namedArguments[#limit] as int;
      listCalls.add((
        supplierId: i.namedArguments[#supplierId] as int?,
        facilityId: i.namedArguments[#facilityId] as int?,
        method: i.namedArguments[#method] as int?,
        status: i.namedArguments[#status] as SupplierPaymentStatus?,
        skip: skip,
        limit: limit,
      ));
      return SupplierPaymentPage(
        items: rows,
        total: total ?? rows.length,
        pageIndex: skip ~/ limit,
        pageSize: limit,
      );
    });
  }

  /// Answers [p] from `get`.
  void stubPayment(SupplierPayment p) =>
      when(() => payments.get(p.id)).thenAnswer((_) async => p);

  /// Answers [balance] from the supplier balance read.
  void serveBalance(SupplierBalance balance) => when(
    () => payments.supplierBalance(balance.supplierId),
  ).thenAnswer((_) async => balance);

  /// Answers [order] from the order payments read.
  void serveOrderPayments(PurchaseOrderPayments order) => when(
    () => payments.orderPayments(order.orderId),
  ).thenAnswer((_) async => order);

  /// Answers [current] from the caller's `getCurrent`.
  void serveSession(CurrentSession current) =>
      when(() => sessions.getCurrent()).thenAnswer((_) async => current);

  /// Answers [session] from `get`.
  void serveCashSession(CashSession session) => when(
    () => sessions.get(cashSessionId: session.cashSessionId),
  ).thenAnswer((_) async => session);

  /// Pumps the app at [location] (the list by default). [settle] false pumps
  /// one frame only, to see a loading state.
  Future<GoRouter> pump(
    WidgetTester tester, {
    User? who,
    CurrentSession? session,
    String? location,

    /// A widget to show on its own at `/`, in place of a screen.
    Widget? child,
    Size surface = const Size(1400, 1000),
    bool settle = true,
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
        supplierPaymentRepositoryProvider.overrideWithValue(payments),
        supplierRepositoryProvider.overrideWithValue(suppliers),
        facilityRepositoryProvider.overrideWithValue(facilities),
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
        supplierDisplayNameProvider.overrideWith(
          (ref, id) async => 'Proveedor $id',
        ),
        ...extraOverrides,
      ],
    );
    addTearDown(container.dispose);
    await container.read(authProvider.future);
    final router = GoRouter(
      initialLocation: location ?? (child == null ? supplierPaymentsPath : '/'),
      routes: [
        if (child != null)
          GoRoute(
            path: '/',
            builder: (_, _) => Scaffold(body: child),
          ),
        GoRoute(
          path: supplierPaymentsPath,
          builder: (_, s) => Scaffold(
            body: SupplierPaymentsListScreen(query: ListQuery.fromUri(s.uri)),
          ),
        ),
        GoRoute(
          path: '$supplierPaymentsPath/:id',
          builder: (_, s) => SupplierPaymentDetailScreen(
            paymentId: int.tryParse(s.pathParameters['id'] ?? ''),
          ),
        ),
        // Stand-ins: the order link and the session link only need to land.
        GoRoute(
          path: '/purchases/orders/:id',
          builder: (_, s) => Scaffold(
            body: Text(
              'order ${s.pathParameters['id']}',
              key: const Key('order_stand_in'),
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
