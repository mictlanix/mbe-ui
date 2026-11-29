import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/features/purchases/data/supplier_payment_repository_impl.dart';
import 'package:mbe_ui/features/purchases/domain/entities/supplier_payment.dart';
import 'package:mbe_ui/features/purchases/domain/repositories/supplier_payment_repository.dart';
import 'package:mbe_ui/features/purchases/presentation/supplier_payments/supplier_payments_filter.dart';
import 'package:mbe_ui/features/purchases/presentation/supplier_payments/supplier_payments_list_controller.dart';

import 'supplier_payment_fixtures.dart';

class MockSupplierPaymentRepository extends Mock
    implements SupplierPaymentRepository {}

/// Spec 082 FR-003, research R5.
void main() {
  late MockSupplierPaymentRepository repository;

  setUp(() => repository = MockSupplierPaymentRepository());

  ProviderContainer container() {
    final c = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        supplierPaymentRepositoryProvider.overrideWithValue(repository),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  When<Future<SupplierPaymentPage>> whenList() => when(
    () => repository.list(
      supplierId: any(named: 'supplierId'),
      facilityId: any(named: 'facilityId'),
      method: any(named: 'method'),
      status: any(named: 'status'),
      from: any(named: 'from'),
      to: any(named: 'to'),
      skip: any(named: 'skip'),
      limit: any(named: 'limit'),
    ),
  );

  void serve(List<SupplierPaymentSummary> rows) {
    whenList().thenAnswer((invocation) async {
      final skip = invocation.namedArguments[#skip] as int;
      final limit = invocation.namedArguments[#limit] as int;
      final end = (skip + limit).clamp(0, rows.length);
      return SupplierPaymentPage(
        items: skip >= rows.length ? const [] : rows.sublist(skip, end),
        total: rows.length,
        pageIndex: skip ~/ limit,
        pageSize: limit,
      );
    });
  }

  test('loads the first page of 20, with total and no filter', () async {
    serve([for (var i = 1; i <= 45; i++) paymentSummary(id: i)]);

    final page = await container().read(
      supplierPaymentsListControllerProvider(
        const SupplierPaymentsFilter(),
      ).future,
    );

    expect(page.items, hasLength(20));
    expect(page.total, 45);
    expect(page.pageIndex, 0);
    verify(
      () => repository.list(
        supplierId: null,
        facilityId: null,
        method: null,
        status: null,
        from: null,
        to: null,
        skip: 0,
        limit: 20,
      ),
    ).called(1);
  });

  test('sends every facet and the page offset', () async {
    serve([for (var i = 1; i <= 45; i++) paymentSummary(id: i)]);
    final filter = SupplierPaymentsFilter(
      supplierId: 12,
      facilityId: 2,
      method: 3,
      status: SupplierPaymentStatus.cancelled,
      from: DateTime(2026, 11, 1),
      to: DateTime(2026, 11, 30),
      pageIndex: 1,
    );

    await container().read(
      supplierPaymentsListControllerProvider(filter).future,
    );

    verify(
      () => repository.list(
        supplierId: 12,
        facilityId: 2,
        method: 3,
        status: SupplierPaymentStatus.cancelled,
        from: DateTime(2026, 11, 1),
        to: DateTime(2026, 11, 30),
        skip: 20,
        limit: 20,
      ),
    ).called(1);
  });

  test('a page past the end falls back to the last page', () async {
    serve([for (var i = 1; i <= 25; i++) paymentSummary(id: i)]);

    final page = await container().read(
      supplierPaymentsListControllerProvider(
        const SupplierPaymentsFilter(pageIndex: 5),
      ).future,
    );

    expect(page.pageIndex, 1);
    expect(page.items, hasLength(5));
  });

  test('an empty server answers an empty page', () async {
    serve(const []);

    final page = await container().read(
      supplierPaymentsListControllerProvider(
        const SupplierPaymentsFilter(),
      ).future,
    );

    expect(page.items, isEmpty);
    expect(page.total, 0);
  });

  test('a failure keeps the AppError, and a retry loads', () async {
    whenList().thenThrow(const AppError.server());
    final c = container();
    const filter = SupplierPaymentsFilter();
    final provider = supplierPaymentsListControllerProvider(filter);
    final sub = c.listen(provider, (_, _) {});
    addTearDown(sub.close);

    await expectLater(c.read(provider.future), throwsA(isA<AppError>()));
    expect(c.read(provider).error, isA<AppError>());

    serve([paymentSummary()]);
    c.invalidate(provider);
    expect((await c.read(provider.future)).items, hasLength(1));
  });
}
