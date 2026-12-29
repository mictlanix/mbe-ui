import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;
import 'package:go_router/go_router.dart';

import 'package:mbe_ui/app/router/shell_safe_router.dart';
import 'package:mbe_ui/core/access/user.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/auth/domain/entities/auth_session.dart';
import 'package:mbe_ui/features/auth/presentation/session/auth_notifier.dart';
import 'package:mbe_ui/features/catalog/data/facility_repository_impl.dart';
import 'package:mbe_ui/features/catalog/data/product_repository_impl.dart';
import 'package:mbe_ui/features/catalog/data/warehouse_repository_impl.dart';
import 'package:mbe_ui/features/inventory/data/kardex_repository_impl.dart';
import 'package:mbe_ui/features/inventory/data/stock_analytics_repository_impl.dart';
import 'package:mbe_ui/features/inventory/domain/entities/stock_analytics.dart';
import 'package:mbe_ui/features/inventory/presentation/kardex/kardex_screen.dart';
import 'package:mbe_ui/features/inventory/presentation/kardex/kardex_selection.dart';
import 'package:mbe_ui/features/inventory/presentation/stock/stock_list_screen.dart';
import 'package:mbe_ui/features/sales/presentation/payments/payment_link_providers.dart';

import '../unit/features/inventory/fake_kardex_repository.dart';
import '../unit/features/inventory/fake_stock_analytics_repository.dart';
import '../unit/features/inventory/kardex_fixtures.dart';
import '../unit/features/inventory/stock_fixtures.dart';
import '../widget/features/inventory/inventory_harness.dart'
    show InventoryHarness, aProduct, aWarehouse;
import 'golden_harness.dart';

class _FixedAuthNotifier extends AuthNotifier {
  _FixedAuthNotifier(this._user);
  final User _user;
  @override
  Future<AuthState> build() async =>
      AuthState.authenticated(token: 't', user: _user);
}

/// Stock (67) and Kardex (32) read, with the cost privilege (39 read).
User _costUser() => InventoryHarness.stockUser(kardex: 2, cost: true);

/// Spec 087 T030 — Existencias (Todo, with cost) and the Kardex (with
/// cost), light and dark, compact (narrow) and expanded (wide), over a
/// router so the screens can write their address. Faked data, today fixed.
void main() {
  late FakeStockAnalyticsRepository stock;
  late FakeKardexRepository kardex;

  setUpAll(loadGoldenFonts);
  setUp(() {
    stock = FakeStockAnalyticsRepository()
      ..listResult = aStockAnalyticsPage(
        items: [
          aStockPair(),
          aStockPair(
            productId: 8,
            productCode: 'B-200',
            productName: 'Varilla corrugada 3/8 x 12 m',
            value: null,
            unitCost: null,
          ),
          aStockPair(
            productId: 9,
            productCode: 'C-300',
            productName: 'Cemento gris 50 kg',
            onHand: '0.0000',
            available: '-1.0000',
            cover: '0.0000',
            value: '0.00',
            flags: {api.DetailFlag.stockOut},
          ),
          aStockPair(
            productId: 10,
            productCode: 'D-400',
            productName: 'Alambre recocido',
            onHand: '3.0000',
            available: '3.0000',
            suggested: '12.0000',
            cover: '2.0000',
            value: '45.00',
            flags: {api.DetailFlag.belowReorder},
          ),
        ],
        sums: const {
          'quantity': '159110.4251',
          'suggested': '1044.1604',
          'value': '6159998.60',
        },
      )
      ..countHandler = (_, view) async => switch (view) {
        StockView.all => 6963,
        StockView.reorder => 79,
        StockView.stockOut => 57,
        StockView.dead => 4468,
        StockView.slow => 383,
        StockView.uncosted => 283,
      };
    kardex = FakeKardexRepository()
      ..pageResult = aKardexPage(
        opening: '10.0000',
        closing: '12.0000',
        unitsIn: '5.0000',
        unitsOut: '3.0000',
        openingValue: '92.00',
        closingValue: '110.40',
        rows: [
          aKardexEntry(folio: '57'),
          aKardexEntry(
            date: DateTime(2026, 11, 12, 16, 5),
            movementType: 8,
            documentId: 58,
            folio: '58',
            reference: 58,
            quantity: '-3.0000',
            balance: '12.0000',
            balanceValue: '110.40',
            movementValue: '-27.60',
          ),
        ],
      );
  });

  Future<void> matrix(
    WidgetTester tester,
    String name,
    String location,
    Widget Function(GoRouterState state) screen,
  ) => expectGoldenMatrix(
    tester,
    name,
    (brightness, width) {
      final router = ShellSafeGoRouter(
        initialLocation: location,
        routes: [
          GoRoute(
            path: Uri.parse(location).path,
            builder: (_, state) => Scaffold(body: screen(state)),
          ),
        ],
      );
      addTearDown(router.dispose);
      return Router.withConfig(
        key: ValueKey('$brightness$width'),
        config: router,
      );
    },
    overrides: [
      authProvider.overrideWith(() => _FixedAuthNotifier(_costUser())),
      stockAnalyticsRepositoryProvider.overrideWithValue(stock),
      kardexRepositoryProvider.overrideWithValue(kardex),
      analyticsTodayProvider.overrideWithValue(DateTime(2026, 12, 17)),
      warehouseByIdProvider.overrideWith((ref, id) async => aWarehouse(id)),
      warehouseDisplayNameProvider.overrideWith(
        (ref, id) async => 'Almacén $id',
      ),
      facilityDisplayNameProvider.overrideWith(
        (ref, id) async => 'Sucursal $id',
      ),
      productByIdProvider.overrideWith((ref, id) async => aProduct(id)),
      orderLinkTargetProvider.overrideWith((ref, id) async => null),
    ],
  );

  testWidgets('Existencias: Todo, with cost', (tester) async {
    await matrix(
      tester,
      'inventory_stock',
      '$stockPath?warehouse=3',
      (state) => StockListScreen(query: ListQuery.fromUri(state.uri)),
    );
  });

  testWidgets('Kardex: with cost', (tester) async {
    await matrix(
      tester,
      'inventory_kardex',
      '$kardexPath?product=7&warehouse=3&from=2026-10-19&to=2026-11-17',
      (state) => KardexScreen(selection: KardexSelection.fromUri(state.uri)),
    );
  });
}
