import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/features/inventory/data/kardex_repository_impl.dart';
import 'package:mbe_ui/features/inventory/presentation/kardex/kardex_controller.dart';
import 'package:mbe_ui/features/inventory/presentation/kardex/kardex_selection.dart';

import 'fake_kardex_repository.dart';
import 'kardex_fixtures.dart';

/// Spec 087 US4 (T018): the kardex page and its totals.
void main() {
  late FakeKardexRepository repository;

  setUp(() => repository = FakeKardexRepository());

  ProviderContainer container() {
    final c = ProviderContainer(
      retry: (_, _) => null,
      overrides: [kardexRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(c.dispose);
    return c;
  }

  final from = DateTime(2026, 10, 19);
  final to = DateTime(2026, 11, 17);
  final ready = KardexSelection(
    productId: 7,
    warehouseId: 3,
    from: from,
    to: to,
  );

  group('no request unless the selection is ready', () {
    final cases = {
      'incomplete (no product)': KardexSelection(
        warehouseId: 3,
        from: from,
        to: to,
      ),
      'incomplete (no warehouse)': KardexSelection(
        productId: 7,
        from: from,
        to: to,
      ),
      'reversed': ready.copyWith(from: to, to: from),
      'before history': ready.copyWith(from: DateTime(2025, 2, 6)),
    };
    for (final MapEntry(key: name, value: selection) in cases.entries) {
      test(name, () async {
        final c = container();

        expect(await c.read(kardexPageProvider(selection).future), isNull);
        expect(await c.read(kardexTotalsProvider(selection).future), isNull);
        expect(repository.pageCalls, isEmpty);
        expect(repository.totalsCalls, isEmpty);
      });
    }
  });

  test(
    'a ready page asks with its selection and passes the page through',
    () async {
      final page = aKardexPage(total: 120, pageIndex: 1);
      repository.pageResult = page;
      final second = ready.copyWith(pageIndex: 1);

      final result = await container().read(kardexPageProvider(second).future);

      expect(result, page);
      expect(repository.pageCalls, [second]);
    },
  );

  test('page 2 skips 50 rows', () async {
    final second = ready.copyWith(pageIndex: 1);

    await container().read(kardexPageProvider(second).future);

    final request = repository.pageCalls.single.toKardexRequest();
    expect(request.skip, 50);
    expect(request.limit, 50);
  });

  test('a two-year range is ready and asks', () async {
    final long = ready.copyWith(from: DateTime(2025, 2, 7));

    expect(long.state, KardexSelectionState.ready);
    await container().read(kardexPageProvider(long).future);

    expect(repository.pageCalls, [long]);
  });

  test('totals are asked once per range, whatever the page', () async {
    final c = container();
    // As the screen keys it: each page's selection without its page.
    final subs = [
      for (final index in [0, 1, 2])
        c.listen(
          kardexTotalsProvider(
            ready.copyWith(pageIndex: index).copyWith(pageIndex: 0),
          ),
          (_, _) {},
        ),
    ];
    addTearDown(() {
      for (final s in subs) {
        s.close();
      }
    });

    final totals = await c.read(kardexTotalsProvider(ready).future);

    expect(totals, aKardexTotals());
    expect(repository.totalsCalls, [ready]);

    // Another range asks again.
    final other = ready.copyWith(to: DateTime(2026, 11, 30));
    await c.read(kardexTotalsProvider(other).future);
    expect(repository.totalsCalls, [ready, other]);
  });

  test('an error is kept as an AppError', () async {
    repository.pageHandler = (_) async => throw const AppError.network();
    final c = container();
    final sub = c.listen(kardexPageProvider(ready), (_, _) {});
    addTearDown(sub.close);

    await expectLater(
      c.read(kardexPageProvider(ready).future),
      throwsA(isA<NetworkError>()),
    );
    expect(c.read(kardexPageProvider(ready)).error, isA<AppError>());
  });
}
