import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;
import 'package:mocktail/mocktail.dart';

import 'package:mbe_ui/core/errors/api_problem.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/features/inventory/data/inventory_receipt_repository_impl.dart';
import 'package:mbe_ui/features/inventory/domain/entities/inventory_document_status.dart';
import 'package:mbe_ui/features/inventory/domain/entities/inventory_receipt.dart';
import 'package:mbe_ui/features/inventory/domain/receipt_cost_warning.dart';
import 'package:mbe_ui/features/inventory/domain/repositories/inventory_receipt_repository.dart';
import 'package:mbe_ui/features/inventory/presentation/receipts/inventory_receipt_actions.dart';
import 'package:mbe_ui/features/inventory/presentation/receipts/inventory_receipt_detail_controller.dart';
import 'package:mbe_ui/features/inventory/presentation/shared/inventory_documents_filter.dart';
import 'package:mbe_ui/features/inventory/presentation/receipts/inventory_receipts_list_controller.dart';

import 'package:mbe_ui/features/purchases/domain/entities/purchase_order.dart';
import 'package:mbe_ui/features/purchases/presentation/orders/purchase_order_detail_controller.dart';
import 'package:mbe_ui/features/purchases/presentation/orders/purchase_orders_filter.dart';
import 'package:mbe_ui/features/purchases/presentation/orders/purchase_orders_list_controller.dart';

import '../purchases/purchase_order_fixtures.dart' show anOrder;
import 'inventory_receipt_fixtures.dart';

class MockInventoryReceiptRepository extends Mock
    implements InventoryReceiptRepository {}

const _id = 318;

var _listBuilds = 0;
var _orderBuilds = 0;
var _orderListBuilds = 0;
const _orderId = 410;

class _CountingOrder extends PurchaseOrderDetailController {
  @override
  Future<PurchaseOrder> build(int id) async {
    _orderBuilds++;
    return anOrder();
  }
}

class _CountingOrderList extends PurchaseOrdersListController {
  @override
  Future<PurchaseOrderPage> build(PurchaseOrdersFilter filter) async {
    _orderListBuilds++;
    return const PurchaseOrderPage(
      items: [],
      total: 0,
      pageIndex: 0,
      pageSize: 20,
    );
  }
}

class _CountingList extends InventoryReceiptsListController {
  @override
  Future<InventoryReceiptPage> build(InventoryDocumentsFilter filter) async {
    _listBuilds++;
    return const InventoryReceiptPage(
      items: [],
      total: 0,
      pageIndex: 0,
      pageSize: 20,
    );
  }
}

AppError _refusal(String codeName, api.ErrorCode code) => AppError.validation(
  [],
  codeName,
  ApiProblem(codeName: codeName, code: code),
);

/// Spec 067 contracts/repository.md "Actions notifier", research R6 and R7
/// (T011).
void main() {
  late MockInventoryReceiptRepository repository;
  late ProviderContainer container;
  final detail = inventoryReceiptDetailControllerProvider(_id);
  final written = aReceipt(comment: 'written');

  setUpAll(() => registerFallbackValue(Decimal.zero));

  setUp(() async {
    repository = MockInventoryReceiptRepository();
    _listBuilds = 0;
    _orderBuilds = 0;
    _orderListBuilds = 0;
    when(() => repository.get(_id)).thenAnswer((_) async => aReceipt());
    container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        inventoryReceiptRepositoryProvider.overrideWithValue(repository),
        inventoryReceiptsListControllerProvider(
          const InventoryDocumentsFilter(),
        ).overrideWith(_CountingList.new),
        purchaseOrderDetailControllerProvider(
          _orderId,
        ).overrideWith(_CountingOrder.new),
        purchaseOrdersListControllerProvider(
          const PurchaseOrdersFilter(),
        ).overrideWith(_CountingOrderList.new),
      ],
    );
    addTearDown(container.dispose);
    // The screens keep these alive.
    container.listen(detail, (_, _) {});
    container.listen(
      inventoryReceiptsListControllerProvider(const InventoryDocumentsFilter()),
      (_, _) {},
    );
    await container.read(detail.future);
    await container.read(
      inventoryReceiptsListControllerProvider(
        const InventoryDocumentsFilter(),
      ).future,
    );
    clearInteractions(repository);
  });

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  InventoryReceiptActions actions() =>
      container.read(inventoryReceiptActionsProvider.notifier);

  /// Each action on the receipt, the repository call it makes, and its error.
  final cases =
      <
        String,
        ({
          Future<AppError?> Function(InventoryReceiptActions a) act,
          Future<InventoryReceipt> Function() call,
        })
      >{
        'updateHeader': (
          act: (a) => a.updateHeader(_id, comment: 'n'),
          call: () => repository.updateHeader(_id, comment: 'n'),
        ),
        'addLine': (
          act: (a) => a.addLine(_id, productId: 7, quantity: Decimal.one),
          call: () =>
              repository.addLine(_id, productId: 7, quantity: Decimal.one),
        ),
        'updateLine': (
          act: (a) => a.updateLine(_id, 900, quantity: Decimal.ten),
          call: () => repository.updateLine(_id, 900, quantity: Decimal.ten),
        ),
        'removeLine': (
          act: (a) => a.removeLine(_id, 900),
          call: () => repository.removeLine(_id, 900),
        ),
        'confirm': (
          act: (a) async => (await a.confirm(_id)).error,
          call: () => repository.confirm(_id),
        ),
        'cancel': (
          act: (a) async => (await a.cancel(_id)).error,
          call: () => repository.cancel(_id),
        ),
        'complementary': (
          act: (a) async => (await a.complementary(_id)).error,
          call: () => repository.complementary(_id),
        ),
      };

  for (final MapEntry(key: name, value: c) in cases.entries) {
    group(name, () {
      test('on success shows the returned receipt and refreshes the '
          'list', () async {
        when(c.call).thenAnswer((_) async => written);

        expect(await c.act(actions()), isNull);
        await settle();

        expect(container.read(detail).value, written);
        expect(_listBuilds, 2);
        verifyNever(() => repository.get(_id));
      });

      test('passes a refusal through and touches nothing', () async {
        final refusal = _refusal(
          'warehouse.in_transit_location',
          api.ErrorCode.warehousePeriodInTransitLocation,
        );
        when(c.call).thenAnswer((_) async => throw refusal);

        expect(await c.act(actions()), refusal);
        await settle();

        expect(container.read(detail).value, aReceipt());
        expect(_listBuilds, 1);
        verifyNever(() => repository.get(_id));
      });

      for (final (codeName, code) in [
        ('document.not_editable', api.ErrorCode.documentPeriodNotEditable),
        (
          'inventory_document.already_cancelled',
          api.ErrorCode.inventoryDocumentPeriodAlreadyCancelled,
        ),
        ('lock.busy', api.ErrorCode.lockPeriodBusy),
      ]) {
        test('re-fetches the receipt after $codeName', () async {
          when(c.call).thenAnswer((_) async => throw _refusal(codeName, code));
          when(() => repository.get(_id)).thenAnswer(
            (_) async => aReceipt(status: InventoryDocumentStatus.completed),
          );

          expect(await c.act(actions()), isNotNull);

          verify(() => repository.get(_id)).called(1);
          expect(
            container.read(detail).value?.status,
            InventoryDocumentStatus.completed,
          );
        });
      }
    });
  }

  test('create answers the new id and refreshes the list', () async {
    when(
      () => repository.create(warehouseId: 3, comment: 'n'),
    ).thenAnswer((_) async => aReceipt(id: 401));

    final result = await actions().create(warehouseId: 3, comment: 'n');
    await settle();

    expect(result.error, isNull);
    expect(result.id, 401);
    expect(_listBuilds, 2);
    expect(
      container.exists(inventoryReceiptDetailControllerProvider(401)),
      isFalse,
    );
  });

  test('create passes a refusal through, with no id', () async {
    final refusal = _refusal(
      'warehouse.in_transit_location',
      api.ErrorCode.warehousePeriodInTransitLocation,
    );
    when(
      () => repository.create(warehouseId: 3, comment: null),
    ).thenAnswer((_) async => throw refusal);

    final result = await actions().create(warehouseId: 3);

    expect(result.error, refusal);
    expect(result.id, isNull);
    expect(_listBuilds, 1);
  });

  test('complementary answers the id of the receipt it returned', () async {
    when(
      () => repository.complementary(_id),
    ).thenAnswer((_) async => aReceipt(id: 402, purchaseOrderId: 55));

    final result = await actions().complementary(_id);

    expect(result.error, isNull);
    expect(result.id, 402);
    expect(container.read(detail).value, aReceipt());
  });

  group('costWarnings', () {
    const zeroPrice = (
      kind: ReceiptCostWarningKind.zeroPrice,
      productCode: 'A1',
      receipt: null,
    );
    const notRestored = (
      kind: ReceiptCostWarningKind.notRestored,
      productCode: 'B2',
      receipt: '1044',
    );

    test('carry the response\'s cost warnings', () async {
      when(
        () => repository.confirm(_id),
      ).thenAnswer((_) async => aReceipt(costWarnings: [zeroPrice]));
      when(
        () => repository.cancel(_id),
      ).thenAnswer((_) async => aReceipt(costWarnings: [notRestored]));

      expect((await actions().confirm(_id)).costWarnings, [zeroPrice]);
      expect((await actions().cancel(_id)).costWarnings, [notRestored]);
    });

    test('are empty when the response has none', () async {
      when(() => repository.confirm(_id)).thenAnswer((_) async => aReceipt());

      expect((await actions().confirm(_id)).costWarnings, isEmpty);
    });

    test('are empty on a refusal', () async {
      when(
        () => repository.confirm(_id),
      ).thenAnswer((_) async => throw const AppError.network());

      final result = await actions().confirm(_id);

      expect(result.error, isA<NetworkError>());
      expect(result.costWarnings, isEmpty);
    });
  });

  group('linked purchase order (#413)', () {
    Future<void> watchOrder() async {
      container
        ..listen(purchaseOrderDetailControllerProvider(_orderId), (_, _) {})
        ..listen(
          purchaseOrdersListControllerProvider(const PurchaseOrdersFilter()),
          (_, _) {},
        );
      await settle();
    }

    test('a write on a linked receipt reloads the order and the orders '
        'list', () async {
      await watchOrder();
      when(() => repository.confirm(_id)).thenAnswer(
        (_) async => aReceipt(
          status: InventoryDocumentStatus.completed,
          purchaseOrderId: _orderId,
        ),
      );

      expect((await actions().confirm(_id)).error, isNull);
      await settle();

      expect(_orderBuilds, 2);
      expect(_orderListBuilds, 2);
    });

    test('an unlinked receipt leaves the orders alone', () async {
      await watchOrder();
      when(() => repository.confirm(_id)).thenAnswer((_) async => written);

      expect((await actions().confirm(_id)).error, isNull);
      await settle();

      expect(_orderBuilds, 1);
      expect(_orderListBuilds, 1);
    });
  });
}
