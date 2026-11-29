import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/features/purchases/data/supplier_payment_repository_impl.dart';
import 'package:mbe_ui/features/purchases/domain/repositories/supplier_payment_repository.dart';
import 'package:mbe_ui/features/purchases/presentation/supplier_payments/supplier_payment_detail_controller.dart';

import 'supplier_payment_fixtures.dart';

class MockSupplierPaymentRepository extends Mock
    implements SupplierPaymentRepository {}

/// Spec 082 research R16.
void main() {
  late MockSupplierPaymentRepository repository;
  late ProviderContainer container;
  final provider = supplierPaymentDetailControllerProvider(501);

  setUp(() {
    repository = MockSupplierPaymentRepository();
    container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        supplierPaymentRepositoryProvider.overrideWithValue(repository),
      ],
    );
    addTearDown(container.dispose);
  });

  test('loads the payment by id', () async {
    when(() => repository.get(501)).thenAnswer((_) async => payment());

    final loaded = await container.read(provider.future);

    expect(loaded.id, 501);
    expect(loaded.applications, hasLength(1));
  });

  test('a missing payment keeps the NotFound error', () async {
    when(() => repository.get(501)).thenThrow(const AppError.notFound());
    final sub = container.listen(provider, (_, _) {});
    addTearDown(sub.close);

    await expectLater(
      container.read(provider.future),
      throwsA(isA<NotFoundError>()),
    );
  });

  test('put shows the server answer without another GET', () async {
    when(() => repository.get(501)).thenAnswer((_) async => payment());
    await container.read(provider.future);

    container.read(provider.notifier).put(cancelledPayment());

    expect(container.read(provider).value!.head.isCancelled, isTrue);
    verify(() => repository.get(501)).called(1);
  });

  test('refresh re-fetches and keeps the old payment meanwhile', () async {
    when(() => repository.get(501)).thenAnswer((_) async => payment());
    await container.read(provider.future);
    when(() => repository.get(501)).thenAnswer((_) async => cancelledPayment());

    await container.read(provider.notifier).refresh();

    expect(container.read(provider).value!.head.isCancelled, isTrue);
    verify(() => repository.get(501)).called(2);
  });
}
