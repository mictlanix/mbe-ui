import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:mbe_ui/app/router/shell_safe_router.dart';
import 'package:mbe_ui/core/access/user.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/features/analytics/data/analytics_repository_impl.dart';
import 'package:mbe_ui/features/analytics/data/fiscal_suppliers_repository_impl.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/analytics/domain/entities/fiscal_suppliers.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';
import 'package:mbe_ui/features/analytics/presentation/fiscal/fiscal_suppliers_screen.dart';
import 'package:mbe_ui/features/auth/domain/entities/auth_session.dart';
import 'package:mbe_ui/features/auth/presentation/session/auth_notifier.dart';
import 'package:mbe_ui/features/catalog/data/facility_repository_impl.dart';
import 'package:mbe_ui/features/catalog/data/supplier_repository_impl.dart';
import 'package:mbe_ui/features/inventory/presentation/kardex/kardex_controller.dart'
    show kardexProductLabelProvider;

import '../unit/features/analytics/fake_analytics_repository.dart';
import '../unit/features/analytics/fake_fiscal_suppliers_repository.dart';
import '../unit/features/analytics/fiscal_suppliers_fixtures.dart';
import '../widget/features/analytics/analytics_harness.dart'
    show AnalyticsHarness;
import 'golden_harness.dart';

class _FixedAuthNotifier extends AuthNotifier {
  _FixedAuthNotifier(this._user);
  final User _user;
  @override
  Future<AuthState> build() async =>
      AuthState.authenticated(token: 't', user: _user);
}

/// Spec 091 T032: Fiscal y proveedores with both sections, an issuer chosen,
/// Compras by product and by month, the branch caption, an empty period and
/// a failed section, light and dark, narrow and wide. Faked data, today
/// fixed.
///
/// Goldens are checked on the CI machine (mbe-ui#209), not locally.
void main() {
  // Tall, so Compras under Facturación is in the picture.
  const height = 2200.0;

  late FakeFiscalSuppliersRepository fake;

  setUpAll(loadGoldenFonts);
  setUp(() => fake = FakeFiscalSuppliersRepository());

  Future<void> matrix(
    WidgetTester tester,
    String name,
    String location,
  ) => expectGoldenMatrix(
    tester,
    name,
    (brightness, width) {
      final router = ShellSafeGoRouter(
        initialLocation: location,
        routes: [
          GoRoute(
            path: analyticsFiscalPath,
            builder: (_, state) => Scaffold(
              body: FiscalSuppliersScreen(query: ListQuery.fromUri(state.uri)),
            ),
          ),
        ],
      );
      addTearDown(router.dispose);
      return Router.withConfig(
        key: ValueKey('$brightness$width'),
        config: router,
      );
    },
    height: height,
    overrides: <Override>[
      authProvider.overrideWith(
        () => _FixedAuthNotifier(AnalyticsHarness.admin()),
      ),
      fiscalSuppliersRepositoryProvider.overrideWithValue(fake),
      analyticsRepositoryProvider.overrideWithValue(FakeAnalyticsRepository()),
      analyticsTodayProvider.overrideWithValue(DateTime(2026, 12, 18)),
      facilityDisplayNameProvider.overrideWith(
        (ref, id) async => 'Sucursal $id',
      ),
      supplierDisplayNameProvider.overrideWith(
        (ref, id) async => 'DEACERO, S.A. DE C.V.',
      ),
      kardexProductLabelProvider.overrideWith(
        (ref, id) async => 'CLASTDCC4MS CLAVO',
      ),
    ],
  );

  PurchasesTable rows(List<(String, String)> labels) => aPurchasesTable(
    salePrice: true,
    spread: true,
    rows: [
      for (final (value, label) in labels)
        aPurchasesRow(
          value: value,
          label: label,
          salePrice: true,
          spread: true,
        ),
    ],
  );

  testWidgets('both sections, by supplier', (tester) async {
    fake.counts = {'invoice/stamped': 17, 'invoice/cancelled': 19};
    await matrix(tester, 'fiscal_suppliers_default', analyticsFiscalPath);
  });

  testWidgets('an issuer chosen', (tester) async {
    await matrix(
      tester,
      'fiscal_suppliers_issuer',
      '$analyticsFiscalPath?emisor=DRA2110148A1',
    );
  });

  testWidgets('Compras by product', (tester) async {
    fake.purchasesResult = rows([
      ('7', 'CLASTDCC4MS CLAVO'),
      ('8', 'VARILLA 3/8'),
    ]);
    await matrix(
      tester,
      'fiscal_suppliers_by_product',
      '$analyticsFiscalPath?agrupar=producto',
    );
  });

  testWidgets('Compras by month', (tester) async {
    fake.purchasesResult = rows([
      ('2026-10-01', 'octubre 2026'),
      ('2026-11-01', 'noviembre 2026'),
    ]);
    await matrix(
      tester,
      'fiscal_suppliers_by_month',
      '$analyticsFiscalPath?agrupar=mes',
    );
  });

  testWidgets('the branch caption', (tester) async {
    fake.summaryResult = const InvoicingSummary(
      invoiced: '469.03',
      invoices: 17,
      outputVat: '74.97',
      uninvoicedSales: '172.43',
      coverage: '0.4898',
      lagDays: '1.0',
      servedFacility: 51,
    );
    await matrix(tester, 'fiscal_suppliers_branch', analyticsFiscalPath);
  });

  testWidgets('an empty period', (tester) async {
    fake.summaryResult = const InvoicingSummary(
      invoiced: '0',
      invoices: 0,
      outputVat: '0',
      uninvoicedSales: '0',
    );
    fake.typesResult = const DocumentTypeFigures(
      invoiceCounts: {},
      invoiceTotal: '0',
    );
    fake.purchasesResult = const PurchasesTable(
      rows: [],
      totals: PurchasesRow(
        value: '',
        label: '',
        purchases: '0',
        orders: 0,
        ordered: '0',
        received: '0',
        drill: [],
      ),
    );
    await matrix(tester, 'fiscal_suppliers_empty', analyticsFiscalPath);
  });

  testWidgets('a section failed', (tester) async {
    fake.purchasesHandler = (_, _) async => throw const AppError.server();
    await matrix(tester, 'fiscal_suppliers_error', analyticsFiscalPath);
  });
}
