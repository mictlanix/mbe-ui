import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import 'package:mbe_ui/core/domain/entity_status.dart';
import 'package:mbe_ui/core/access/privilege.dart';
import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/access/user.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/core/network/dio_client.dart';
import 'package:mbe_ui/core/storage/token_storage.dart';
import 'package:mbe_ui/core/widgets/catalog_filter_bar.dart';
import 'package:mbe_ui/core/widgets/product_photo.dart';
import 'package:mbe_ui/features/auth/data/auth_repository_impl.dart';
import 'package:mbe_ui/features/auth/domain/repositories/auth_repository.dart';
import 'package:mbe_ui/features/catalog/data/label_repository_impl.dart';
import 'package:mbe_ui/features/catalog/data/product_repository_impl.dart';
import 'package:mbe_ui/features/catalog/data/supplier_repository_impl.dart';
import 'package:mbe_ui/features/catalog/domain/entities/label_item.dart';
import 'package:mbe_ui/features/catalog/domain/entities/product_label_facet.dart';
import 'package:mbe_ui/features/catalog/domain/entities/product_list_item.dart';
import 'package:mbe_ui/features/catalog/domain/entities/supplier.dart';
import 'package:mbe_ui/features/catalog/domain/entities/supplier_list_item.dart';
import 'package:mbe_ui/features/catalog/domain/repositories/product_repository.dart';
import 'package:mbe_ui/features/catalog/domain/repositories/supplier_repository.dart';
import 'package:mbe_ui/features/catalog/presentation/products_list_screen.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

import '../../../helpers/network_image_stub.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

class MockTokenStorage extends Mock implements TokenStorage {}

class MockProductRepository extends Mock implements ProductRepository {}

class MockSupplierRepository extends Mock implements SupplierRepository {}

const _readOnlyUser = User(
  userId: 'reader',
  email: 'reader@example.com',
  administrator: false,
  status: EntityStatus.active,
  sessionVersion: 1,
  privileges: [Privilege(systemObject: SystemObject.products, rawValue: 2)],
);

const _fullAccessUser = User(
  userId: 'editor',
  email: 'editor@example.com',
  administrator: false,
  status: EntityStatus.active,
  sessionVersion: 1,
  privileges: [Privilege(systemObject: SystemObject.products, rawValue: 15)],
);

const _fullAccessUserWithPricing = User(
  userId: 'editor-pricing',
  email: 'editor-pricing@example.com',
  administrator: false,
  status: EntityStatus.active,
  sessionVersion: 1,
  privileges: [
    Privilege(systemObject: SystemObject.products, rawValue: 15),
    Privilege(systemObject: SystemObject.pricing, rawValue: 2),
  ],
);

const _testProducts = [
  ProductListItem(
    productId: 1,
    code: 'SKU-001',
    name: 'Widget',
    unitOfMeasurementCode: 'PCE',
    unitOfMeasurementName: 'Piece',
    taxRate: '0.16',
    status: EntityStatus.active,
    photo: 'http://test/images/widget.png',
  ),
  ProductListItem(
    productId: 2,
    code: 'SKU-002',
    name: 'Gadget',
    unitOfMeasurementCode: 'PCE',
    unitOfMeasurementName: 'Piece',
    taxRate: '0.16',
    status: EntityStatus.inactive,
  ),
];

void main() {
  late MockAuthRepository authRepository;
  late MockTokenStorage tokenStorage;
  late MockProductRepository productRepository;
  late MockSupplierRepository supplierRepository;

  setUpAll(stubNetworkImages);

  setUp(() {
    authRepository = MockAuthRepository();
    tokenStorage = MockTokenStorage();
    productRepository = MockProductRepository();
    supplierRepository = MockSupplierRepository();
    when(() => tokenStorage.read()).thenAnswer((_) async => 'test-token');
  });

  Future<void> pumpScreen(
    WidgetTester tester, {
    required User signedInAs,
    List<ProductListItem> products = _testProducts,
    List<LabelItem> labels = const [],
    // `null` (default) => every label in [labels] is reported available, so
    // existing/unrelated tests keep today's all-enabled behavior. Tests
    // exercising the facet-driven enable/disable pass an explicit list.
    List<ProductLabelFacet>? labelFacets,
    ListQuery query = const ListQuery(),

    /// Pins the app's locale, for a test asserting a string is *localized*
    /// rather than hardcoded English.
    Locale? locale,
  }) async {
    when(() => authRepository.me()).thenAnswer((_) async => signedInAs);
    when(
      () => productRepository.list(
        search: any(named: 'search'),
        status: any(named: 'status'),
        stockable: any(named: 'stockable'),
        salable: any(named: 'salable'),
        purchasable: any(named: 'purchasable'),
        supplier: any(named: 'supplier'),
        labels: any(named: 'labels'),
        skip: any(named: 'skip'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer(
      (_) async => ProductListResult(items: products, total: products.length),
    );
    final effectiveFacets =
        labelFacets ??
        labels
            .map((l) => ProductLabelFacet(labelId: l.labelId, count: 1))
            .toList();
    when(
      () => productRepository.productLabelFacets(
        search: any(named: 'search'),
        status: any(named: 'status'),
        stockable: any(named: 'stockable'),
        salable: any(named: 'salable'),
        purchasable: any(named: 'purchasable'),
        labels: any(named: 'labels'),
      ),
    ).thenAnswer((_) async => effectiveFacets);

    // Mirrors production's shape (app_router.dart): the list lives inside
    // its own `StatefulShellBranch`, with its own nested Navigator distinct
    // from the outer/root one. The filter sheet attaches to the root
    // Navigator (`useRootNavigator: true`, catalog_filter_sheet.dart) so it
    // survives a same-branch `context.go` on every live filter change — a
    // flat single-Navigator router would conflate the two and tear the
    // sheet down after the first change.
    final router = GoRouter(
      initialLocation: query.toUri('/products').toString(),
      routes: [
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) => navigationShell,
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/products',
                  builder: (_, state) => Scaffold(
                    body: ProductsListScreen(
                      query: ListQuery.fromUri(state.uri),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          authRepositoryProvider.overrideWithValue(authRepository),
          tokenStorageProvider.overrideWithValue(tokenStorage),
          productRepositoryProvider.overrideWithValue(productRepository),
          supplierRepositoryProvider.overrideWithValue(supplierRepository),
          allLabelsProvider.overrideWith((_) async => labels),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Like [pumpScreen], but backed by a real `GoRouter` so tests can assert
  /// on where a row click/action navigates (FR-003, FR-004). The
  /// destination route renders the matched URI as text so tests can assert
  /// on it directly.
  Future<void> pumpScreenWithRouter(
    WidgetTester tester, {
    required User signedInAs,
    List<ProductListItem> products = _testProducts,
  }) async {
    // Desktop width, so the row actions are on screen rather than past the
    // sideways scroll a narrow table now gets (#330).
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    when(() => authRepository.me()).thenAnswer((_) async => signedInAs);
    when(
      () => productRepository.list(
        search: any(named: 'search'),
        status: any(named: 'status'),
        stockable: any(named: 'stockable'),
        salable: any(named: 'salable'),
        purchasable: any(named: 'purchasable'),
        supplier: any(named: 'supplier'),
        labels: any(named: 'labels'),
        skip: any(named: 'skip'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer(
      (_) async => ProductListResult(items: products, total: products.length),
    );

    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (_, state) => Scaffold(
            body: ProductsListScreen(query: ListQuery.fromUri(state.uri)),
          ),
        ),
        GoRoute(
          path: '/products/:productId',
          builder: (_, state) => Scaffold(body: Text(state.uri.toString())),
        ),
        GoRoute(
          path: '/products/:productId/pricing',
          builder: (_, state) => Scaffold(body: Text(state.uri.toString())),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          authRepositoryProvider.overrideWithValue(authRepository),
          tokenStorageProvider.overrideWithValue(tokenStorage),
          productRepositoryProvider.overrideWithValue(productRepository),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Opens the filter panel by tapping the Filters button (facets now live in
  /// a sheet rather than inline; FR-001/FR-003).
  Future<void> openFilterSheet(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('products_filter_button')));
    await tester.pumpAndSettle();
  }

  /// Finds a label [FilterChip] by its label name, tolerant of the "Name
  /// (count)" suffix `LabelMultiPicker` appends when a facet count is known
  /// (spec 009) — exact-text finders would break once a count is shown.
  Finder chipFinder(String labelName) => find.byWidgetPredicate(
    (w) => w is FilterChip && (w.label as Text).data!.startsWith(labelName),
  );

  /// Taps a label chip, scrolling it into view first: the labels sit at the
  /// bottom of the filter dialog, below the default test window (#406).
  Future<void> tapChip(WidgetTester tester, String labelName) async {
    await tester.ensureVisible(chipFinder(labelName));
    await tester.pumpAndSettle();
    await tester.tap(chipFinder(labelName));
  }

  testWidgets('shows products with their status (FR-001, FR-002)', (
    tester,
  ) async {
    await pumpScreen(tester, signedInAs: _readOnlyUser);

    expect(find.text('SKU-001'), findsOneWidget);
    expect(find.text('Widget'), findsOneWidget);
    expect(find.text('SKU-002'), findsOneWidget);
    expect(find.text('Active'), findsOneWidget);
    expect(find.byKey(const Key('status_badge_inactive')), findsOneWidget);
    expect(find.text('Inactive'), findsOneWidget);
  });

  testWidgets(
    'shows a ProductPhoto per row, with the placeholder for a product with '
    'no photo (FR-001, FR-002)',
    (tester) async {
      await pumpScreen(tester, signedInAs: _readOnlyUser);

      final photos = tester
          .widgetList<ProductPhoto>(
            find.descendant(
              of: find.byKey(const Key('products_table')),
              matching: find.byType(ProductPhoto),
            ),
          )
          .toList();

      expect(photos, hasLength(_testProducts.length));
      expect(photos[0].photoUrl, 'http://test/images/widget.png');
      // Sized to the shared 44 px row less a 1.2 px inset above and below
      // (046-catalog-improvements FR-018), not the 84 px default.
      expect(photos[0].size, moreOrLessEquals(41.6));
      expect(photos[1].photoUrl, isNull);
    },
  );

  // macOS resolves the pointer density, Android the touch one.
  testWidgets(
    'the thumbnail sits inside its row with an equal, non-zero gap above and '
    'below (FR-018, constitution §VI)',
    variant: TargetPlatformVariant(const {
      TargetPlatform.macOS,
      TargetPlatform.android,
    }),
    (tester) async {
      await pumpScreen(tester, signedInAs: _readOnlyUser);

      final photo = tester.getRect(
        find
            .descendant(
              of: find.byKey(const Key('products_table')),
              matching: find.byType(ProductPhoto),
            )
            .first,
      );
      final row = tester.getRect(
        find
            .ancestor(
              of: find.byType(ProductPhoto).first,
              matching: find.byType(TableRowInkWell),
            )
            .first,
      );
      final above = photo.top - row.top;
      final below = row.bottom - photo.bottom;
      expect(above, greaterThan(0));
      expect(above, moreOrLessEquals(below, epsilon: 0.5));
      expect(photo.left - row.left, greaterThan(0));
    },
  );

  testWidgets('clicking a photo opens its enlarged preview and does not open '
      'the product (FR-014, FR-016)', (tester) async {
    await pumpScreenWithRouter(tester, signedInAs: _fullAccessUser);
    await pumpUntilImagesLoad(tester);

    await tester.tap(find.byType(ProductPhoto).first);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('photo_preview_dialog')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('photo_preview_dialog')),
        matching: find.text('Widget'),
      ),
      findsOneWidget,
    );
    expect(find.text('/products/1?view=true'), findsNothing);

    await tester.tap(find.byKey(const Key('photo_preview_close')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('photo_preview_dialog')), findsNothing);
  });

  testWidgets('a product with no photo opens no preview (FR-017)', (
    tester,
  ) async {
    await pumpScreenWithRouter(tester, signedInAs: _fullAccessUser);
    await pumpUntilImagesLoad(tester);

    await tester.tap(find.byType(ProductPhoto).last, warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('photo_preview_dialog')), findsNothing);
  });

  testWidgets(
    'shows the search field and a Filters button; facets live in the sheet '
    '(FR-001, FR-002, FR-003)',
    (tester) async {
      await pumpScreen(tester, signedInAs: _readOnlyUser);

      // At rest: only the search box and the Filters button — no inline facets.
      expect(find.byKey(const Key('products_search_field')), findsOneWidget);
      expect(find.byKey(const Key('products_filter_button')), findsOneWidget);
      expect(
        find.byKey(const Key('products_filter_status_inactive')),
        findsNothing,
      );
      expect(find.byKey(const Key('products_filter_stockable')), findsNothing);

      // Opening the panel reveals every facet control.
      await openFilterSheet(tester);
      expect(
        find.byKey(const Key('products_filter_status_inactive')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('products_filter_stockable')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('products_filter_salable')), findsOneWidget);
      expect(
        find.byKey(const Key('products_filter_purchasable')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('products_filter_perishable')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('products_filter_seriable')), findsOneWidget);
      expect(
        find.byKey(const Key('products_filter_invoiceable')),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'the Filters button badge counts active facets and clears via Clear all '
    '(FR-003, FR-004)',
    (tester) async {
      await pumpScreen(tester, signedInAs: _readOnlyUser);

      Badge filterBadge() => tester.widget<Badge>(
        find.ancestor(
          of: find.byKey(const Key('products_filter_button')),
          matching: find.byType(Badge),
        ),
      );

      // spec 035 FR-001/FR-002/FR-006: the badge now shows "1" at rest, not
      // no badge — the default-applied Active status counts as an active
      // filter, same as an explicit choice would, so an empty-looking list
      // is never mistaken for an empty catalog.
      expect(filterBadge().isLabelVisible, isTrue);
      expect(
        filterBadge().label,
        isA<Text>().having((t) => t.data, 'data', '1'),
      );

      // Activate the stockable facet -> badge shows a count of 2 (the
      // default status, plus stockable).
      await openFilterSheet(tester);
      await tester.tap(find.byKey(const Key('products_filter_stockable')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('filter_sheet_apply_button')));
      await tester.pumpAndSettle();
      expect(filterBadge().isLabelVisible, isTrue);
      expect(
        filterBadge().label,
        isA<Text>().having((t) => t.data, 'data', '2'),
      );

      // Clear all resets every facet to its own default — status's default
      // is Active, not "no filter" — so the chip avatar on the *stockable*
      // facet clears, but the badge itself still reads "1" for the
      // reapplied status default, not zero.
      await openFilterSheet(tester);
      await tester.tap(find.byKey(const Key('filter_sheet_clear_all_button')));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<FilterChip>(
              find.byKey(const Key('products_filter_stockable')),
            )
            .avatar,
        isNull,
      );
      await tester.tap(find.byKey(const Key('filter_sheet_apply_button')));
      await tester.pumpAndSettle();
      expect(filterBadge().isLabelVisible, isTrue);
      expect(
        filterBadge().label,
        isA<Text>().having((t) => t.data, 'data', '1'),
      );
    },
  );

  testWidgets(
    'opens a right-anchored side sheet with facets on a wide viewport '
    '(FR-005)',
    (tester) async {
      // >= 840 logical px selects the side-sheet (showGeneralDialog) branch.
      tester.view.physicalSize = const Size(1400, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await pumpScreen(tester, signedInAs: _readOnlyUser);
      await openFilterSheet(tester);

      // The side-sheet chrome (titled header with a close button) and the
      // facets are present.
      expect(
        find.byKey(const Key('filter_sheet_close_button')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('products_filter_stockable')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('filter_sheet_apply_button')),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'does not re-query while typing; queries only on submit (FR-010)',
    (tester) async {
      await pumpScreen(tester, signedInAs: _readOnlyUser);
      clearInteractions(productRepository);

      await tester.enterText(
        find.byKey(const Key('products_search_field')),
        'widget',
      );
      await tester.pump();

      verifyNever(
        () => productRepository.list(
          search: any(named: 'search'),
          status: any(named: 'status'),
          stockable: any(named: 'stockable'),
          salable: any(named: 'salable'),
          purchasable: any(named: 'purchasable'),
          supplier: any(named: 'supplier'),
          labels: any(named: 'labels'),
          skip: any(named: 'skip'),
          limit: any(named: 'limit'),
        ),
      );

      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();

      verify(
        () => productRepository.list(
          search: 'widget',
          // spec 035 FR-001/FR-002: an unmodified status facet now defaults
          // to Active, not "no filter".
          status: EntityStatus.active,
          stockable: null,
          salable: null,
          purchasable: null,
          supplier: null,
          labels: const [],
          skip: 0,
          limit: 20,
        ),
      ).called(1);
    },
  );

  testWidgets(
    'cycles the stockable filter through null -> true -> false -> null',
    (tester) async {
      await pumpScreen(tester, signedInAs: _readOnlyUser);
      await openFilterSheet(tester);
      final chipFinder = find.byKey(const Key('products_filter_stockable'));

      await tester.tap(chipFinder);
      await tester.pumpAndSettle();
      expect(
        tester.widget<FilterChip>(chipFinder).avatar,
        isA<Icon>().having((i) => i.icon, 'icon', Icons.check),
      );

      await tester.tap(chipFinder);
      await tester.pumpAndSettle();
      expect(
        tester.widget<FilterChip>(chipFinder).avatar,
        isA<Icon>().having((i) => i.icon, 'icon', Icons.close),
      );

      await tester.tap(chipFinder);
      await tester.pumpAndSettle();
      expect(tester.widget<FilterChip>(chipFinder).avatar, isNull);
    },
  );

  testWidgets('the label filter is multi-select, not a single-choice dropdown '
      '(FR-007)', (tester) async {
    await pumpScreen(
      tester,
      signedInAs: _readOnlyUser,
      labels: const [
        LabelItem(labelId: 1, name: 'Clearance'),
        LabelItem(labelId: 2, name: 'Seasonal'),
      ],
    );
    await openFilterSheet(tester);

    expect(find.byType(DropdownButton<int?>), findsNothing);
    expect(find.byKey(const Key('products_filter_label')), findsOneWidget);
    expect(chipFinder('Clearance'), findsOneWidget);
    expect(chipFinder('Seasonal'), findsOneWidget);
  });

  testWidgets(
    'selecting two labels sends both and narrows the list to products '
    'carrying all of them — AND, not OR (spec 009 FR-001, FR-002; also '
    'counts 2 toward the badge, FR-008, FR-009)',
    (tester) async {
      const clearance = LabelItem(labelId: 1, name: 'Clearance');
      const seasonal = LabelItem(labelId: 2, name: 'Seasonal');
      final bothProducts = _testProducts; // 2 items with labels [1]
      final narrowedProduct = [_testProducts.first]; // only 1 has both

      await pumpScreen(
        tester,
        signedInAs: _readOnlyUser,
        labels: const [clearance, seasonal],
      );
      // Selecting just Clearance -> both fixture products (server-side AND
      // with a single label is a no-op narrowing).
      when(
        () => productRepository.list(
          search: any(named: 'search'),
          status: any(named: 'status'),
          stockable: any(named: 'stockable'),
          salable: any(named: 'salable'),
          purchasable: any(named: 'purchasable'),
          supplier: any(named: 'supplier'),
          labels: [1],
          skip: any(named: 'skip'),
          limit: any(named: 'limit'),
        ),
      ).thenAnswer(
        (_) async =>
            ProductListResult(items: bothProducts, total: bothProducts.length),
      );
      // Adding Seasonal (AND) -> narrows to the single product with both.
      when(
        () => productRepository.list(
          search: any(named: 'search'),
          status: any(named: 'status'),
          stockable: any(named: 'stockable'),
          salable: any(named: 'salable'),
          purchasable: any(named: 'purchasable'),
          supplier: any(named: 'supplier'),
          labels: [1, 2],
          skip: any(named: 'skip'),
          limit: any(named: 'limit'),
        ),
      ).thenAnswer(
        (_) async => ProductListResult(
          items: narrowedProduct,
          total: narrowedProduct.length,
        ),
      );
      await openFilterSheet(tester);

      await tapChip(tester, 'Clearance');
      await tester.pumpAndSettle();
      expect(find.text('SKU-001'), findsOneWidget);
      expect(find.text('SKU-002'), findsOneWidget);

      await tapChip(tester, 'Seasonal');
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('filter_sheet_apply_button')));
      await tester.pumpAndSettle();
      verify(
        () => productRepository.list(
          search: any(named: 'search'),
          status: any(named: 'status'),
          stockable: any(named: 'stockable'),
          salable: any(named: 'salable'),
          purchasable: any(named: 'purchasable'),
          supplier: any(named: 'supplier'),
          labels: [1, 2],
          skip: any(named: 'skip'),
          limit: any(named: 'limit'),
        ),
      ).called(greaterThanOrEqualTo(1));
      // Combining labels narrowed the list, it did not broaden it (AND).
      expect(find.text('SKU-001'), findsOneWidget);
      expect(find.text('SKU-002'), findsNothing);

      final filterBadge = tester.widget<Badge>(
        find.ancestor(
          of: find.byKey(const Key('products_filter_button')),
          matching: find.byType(Badge),
        ),
      );
      // spec 035 FR-001/FR-002/FR-006: "3", not "2" — the default-applied
      // Active status counts toward the badge alongside the two labels.
      expect(filterBadge.label, isA<Text>().having((t) => t.data, 'data', '3'));
    },
  );

  testWidgets(
    'Clear all empties the label selection along with the other facets',
    (tester) async {
      await pumpScreen(
        tester,
        signedInAs: _readOnlyUser,
        labels: const [LabelItem(labelId: 1, name: 'Clearance')],
      );
      await openFilterSheet(tester);

      await tapChip(tester, 'Clearance');
      await tester.pumpAndSettle();
      expect(
        tester.widget<FilterChip>(chipFinder('Clearance')).selected,
        isTrue,
      );

      await tester.tap(find.byKey(const Key('filter_sheet_clear_all_button')));
      await tester.pumpAndSettle();

      expect(
        tester.widget<FilterChip>(chipFinder('Clearance')).selected,
        isFalse,
      );
    },
  );

  group('faceted label availability (spec 009)', () {
    bool chipInteractive(WidgetTester tester, String label) =>
        tester.widget<FilterChip>(chipFinder(label)).onSelected != null;

    testWidgets(
      'selecting a label disables labels that no longer co-occur, while the '
      'selected one and its co-occurring labels stay interactive (FR-003, '
      'FR-004, FR-006)',
      (tester) async {
        const trupper = LabelItem(labelId: 1, name: 'Trupper');
        const dewalt = LabelItem(labelId: 2, name: 'DeWalt');
        const makita = LabelItem(labelId: 3, name: 'Makita');

        await pumpScreen(
          tester,
          signedInAs: _readOnlyUser,
          labels: const [trupper, dewalt, makita],
        );
        // With Trupper selected, only Trupper+DeWalt co-occur; Makita does not.
        when(
          () => productRepository.productLabelFacets(
            search: any(named: 'search'),
            status: any(named: 'status'),
            stockable: any(named: 'stockable'),
            salable: any(named: 'salable'),
            purchasable: any(named: 'purchasable'),
            labels: [1],
          ),
        ).thenAnswer(
          (_) async => const [
            ProductLabelFacet(labelId: 1, count: 2),
            ProductLabelFacet(labelId: 2, count: 1),
          ],
        );
        await openFilterSheet(tester);

        await tapChip(tester, 'Trupper');
        await tester.pumpAndSettle();

        expect(chipInteractive(tester, 'Trupper'), isTrue); // selected
        expect(chipInteractive(tester, 'DeWalt'), isTrue); // available
        expect(chipInteractive(tester, 'Makita'), isFalse); // unavailable
      },
    );

    testWidgets(
      'available label chips show their matching-product count from the '
      'live facet lookup',
      (tester) async {
        const trupper = LabelItem(labelId: 1, name: 'Trupper');
        const dewalt = LabelItem(labelId: 2, name: 'DeWalt');
        const makita = LabelItem(labelId: 3, name: 'Makita');

        await pumpScreen(
          tester,
          signedInAs: _readOnlyUser,
          labels: const [trupper, dewalt, makita],
        );
        when(
          () => productRepository.productLabelFacets(
            search: any(named: 'search'),
            status: any(named: 'status'),
            stockable: any(named: 'stockable'),
            salable: any(named: 'salable'),
            purchasable: any(named: 'purchasable'),
            labels: [1],
          ),
        ).thenAnswer(
          (_) async => const [
            ProductLabelFacet(labelId: 1, count: 42),
            ProductLabelFacet(labelId: 2, count: 7),
          ],
        );
        await openFilterSheet(tester);

        await tapChip(tester, 'Trupper');
        await tester.pumpAndSettle();

        expect(
          (tester.widget<FilterChip>(chipFinder('Trupper')).label as Text).data,
          'Trupper (42)',
        );
        expect(
          (tester.widget<FilterChip>(chipFinder('DeWalt')).label as Text).data,
          'DeWalt (7)',
        );
        // Disabled/unavailable chips show no count (FR-004).
        expect(
          (tester.widget<FilterChip>(chipFinder('Makita')).label as Text).data,
          'Makita',
        );
      },
    );

    testWidgets('while the facet lookup is loading or fails, every label stays '
        'selectable — fail open (FR-010)', (tester) async {
      const trupper = LabelItem(labelId: 1, name: 'Trupper');
      const makita = LabelItem(labelId: 2, name: 'Makita');

      await pumpScreen(
        tester,
        signedInAs: _readOnlyUser,
        labels: const [trupper, makita],
      );
      when(
        () => productRepository.productLabelFacets(
          search: any(named: 'search'),
          status: any(named: 'status'),
          stockable: any(named: 'stockable'),
          salable: any(named: 'salable'),
          purchasable: any(named: 'purchasable'),
          labels: any(named: 'labels'),
        ),
      ).thenThrow(const AppError.server());
      await openFilterSheet(tester);

      expect(chipInteractive(tester, 'Trupper'), isTrue);
      expect(chipInteractive(tester, 'Makita'), isTrue);
    });

    testWidgets('deselecting a label re-enables labels that co-occur with the '
        'remaining selection (FR-007)', (tester) async {
      const trupper = LabelItem(labelId: 1, name: 'Trupper');
      const dewalt = LabelItem(labelId: 2, name: 'DeWalt');
      const makita = LabelItem(labelId: 3, name: 'Makita');

      await pumpScreen(
        tester,
        signedInAs: _readOnlyUser,
        labels: const [trupper, dewalt, makita],
      );
      when(
        () => productRepository.productLabelFacets(
          search: any(named: 'search'),
          status: any(named: 'status'),
          stockable: any(named: 'stockable'),
          salable: any(named: 'salable'),
          purchasable: any(named: 'purchasable'),
          labels: [1, 2],
        ),
      ).thenAnswer(
        (_) async => const [
          ProductLabelFacet(labelId: 1, count: 1),
          ProductLabelFacet(labelId: 2, count: 1),
        ],
      );
      when(
        () => productRepository.productLabelFacets(
          search: any(named: 'search'),
          status: any(named: 'status'),
          stockable: any(named: 'stockable'),
          salable: any(named: 'salable'),
          purchasable: any(named: 'purchasable'),
          labels: [1],
        ),
      ).thenAnswer(
        (_) async => const [
          ProductLabelFacet(labelId: 1, count: 2),
          ProductLabelFacet(labelId: 2, count: 1),
          ProductLabelFacet(labelId: 3, count: 1),
        ],
      );
      await openFilterSheet(tester);

      await tapChip(tester, 'Trupper');
      await tester.pumpAndSettle();
      await tapChip(tester, 'DeWalt');
      await tester.pumpAndSettle();
      expect(chipInteractive(tester, 'Makita'), isFalse);

      await tapChip(tester, 'DeWalt');
      await tester.pumpAndSettle();

      expect(chipInteractive(tester, 'Makita'), isTrue);
    });

    testWidgets('Clear all restores the all-enabled label drawer (FR-008)', (
      tester,
    ) async {
      const trupper = LabelItem(labelId: 1, name: 'Trupper');
      const makita = LabelItem(labelId: 2, name: 'Makita');

      await pumpScreen(
        tester,
        signedInAs: _readOnlyUser,
        labels: const [trupper, makita],
      );
      when(
        () => productRepository.productLabelFacets(
          search: any(named: 'search'),
          status: any(named: 'status'),
          stockable: any(named: 'stockable'),
          salable: any(named: 'salable'),
          purchasable: any(named: 'purchasable'),
          labels: [1],
        ),
      ).thenAnswer(
        (_) async => const [ProductLabelFacet(labelId: 1, count: 1)],
      );
      await openFilterSheet(tester);

      await tapChip(tester, 'Trupper');
      await tester.pumpAndSettle();
      expect(chipInteractive(tester, 'Makita'), isFalse);

      await tester.tap(find.byKey(const Key('filter_sheet_clear_all_button')));
      await tester.pumpAndSettle();

      expect(chipInteractive(tester, 'Trupper'), isTrue);
      expect(chipInteractive(tester, 'Makita'), isTrue);
    });
  });

  testWidgets(
    'shows an empty state when there are no matches, genuinely unfiltered '
    '(status=all)',
    (tester) async {
      await pumpScreen(
        tester,
        signedInAs: _readOnlyUser,
        products: const [],
        query: const ListQuery(
          facets: {
            'status': ['all'],
          },
        ),
      );

      expect(find.text('No products found.'), findsOneWidget);
    },
  );

  testWidgets(
    'an empty result under the default-applied Active status shows the '
    '"no matches" view, not "No products found" — the default could be '
    'hiding inactive/archived products the client cannot see (spec 035 '
    'FR-003/FR-006, Edge Cases)',
    (tester) async {
      await pumpScreen(tester, signedInAs: _readOnlyUser, products: const []);

      expect(
        find.byKey(const Key('list_state_filtered_empty')),
        findsOneWidget,
      );
      expect(find.text('No products found.'), findsNothing);
    },
  );

  testWidgets('shows the New product action for a user with create right', (
    tester,
  ) async {
    await pumpScreen(tester, signedInAs: _fullAccessUser);

    expect(find.byKey(const Key('new_product_button')), findsOneWidget);
  });

  testWidgets(
    'Add and Merge sit beside the search bar (not the app bar), Add primary '
    '(spec 010 US4)',
    (tester) async {
      const mergeUser = User(
        userId: 'merger',
        email: 'merger@example.com',
        administrator: false,
        status: EntityStatus.active,
        sessionVersion: 1,
        privileges: [
          Privilege(systemObject: SystemObject.products, rawValue: 3),
          Privilege(systemObject: SystemObject.productsMerge, rawValue: 1),
        ],
      );
      await pumpScreen(tester, signedInAs: mergeUser);

      // Both live inside the filter bar region; there is no AppBar (shell owns
      // it). Add is emphasised as the primary (FilledButton) action.
      expect(find.byType(AppBar), findsNothing);
      expect(
        find.descendant(
          of: find.byType(CatalogFilterBar),
          matching: find.byKey(const Key('new_product_button')),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(CatalogFilterBar),
          matching: find.byKey(const Key('merge_products_button')),
        ),
        findsOneWidget,
      );
      expect(
        tester.widget(find.byKey(const Key('new_product_button'))),
        isA<FilledButton>(),
      );
    },
  );

  testWidgets(
    'hides the New product action for a user without products.create',
    (tester) async {
      await pumpScreen(tester, signedInAs: _readOnlyUser);

      expect(find.byKey(const Key('new_product_button')), findsNothing);
    },
  );

  testWidgets('shows only the Edit row action for a user with update rights '
      '(FR-001, FR-002)', (tester) async {
    await pumpScreen(tester, signedInAs: _fullAccessUser);

    final rowActionIcons = {Icons.edit_outlined, Icons.delete_outline};
    final icons = tester
        .widgetList<IconButton>(
          find.descendant(
            of: find.byKey(const Key('products_table')),
            matching: find.byType(IconButton),
          ),
        )
        .map((b) => (b.icon as Icon).icon)
        .where(rowActionIcons.contains)
        .toList();

    // One Edit icon per row (both rows), never a Delete icon.
    expect(icons, [Icons.edit_outlined, Icons.edit_outlined]);
  });

  testWidgets('omits the Edit row action for a read-only user (FR-004)', (
    tester,
  ) async {
    await pumpScreen(tester, signedInAs: _readOnlyUser);

    final rowActionIcons = {Icons.edit_outlined, Icons.delete_outline};
    final icons = tester
        .widgetList<IconButton>(
          find.descendant(
            of: find.byKey(const Key('products_table')),
            matching: find.byType(IconButton),
          ),
        )
        .map((b) => (b.icon as Icon).icon)
        .where(rowActionIcons.contains)
        .toList();

    expect(icons, isEmpty);
  });

  testWidgets(
    'shows a "view pricing" row action beside Edit for a user with pricing '
    'read access (constitution §VI, v1.7.0)',
    (tester) async {
      await pumpScreen(tester, signedInAs: _fullAccessUserWithPricing);

      final icons = tester
          .widgetList<IconButton>(
            find.descendant(
              of: find.byKey(const Key('products_table')),
              matching: find.byType(IconButton),
            ),
          )
          .map((b) => (b.icon as Icon).icon)
          .where({Icons.edit_outlined, Icons.sell_outlined}.contains)
          .toList();

      // Edit then View pricing, one row apart, for each of the two rows —
      // still at most two direct row icons, no overflow menu needed.
      expect(icons, [
        Icons.edit_outlined,
        Icons.sell_outlined,
        Icons.edit_outlined,
        Icons.sell_outlined,
      ]);
      expect(find.byType(PopupMenuButton<VoidCallback>), findsNothing);
    },
  );

  testWidgets(
    'omits the "view pricing" row action without pricing read access',
    (tester) async {
      await pumpScreen(tester, signedInAs: _fullAccessUser);

      expect(find.byIcon(Icons.sell_outlined), findsNothing);
    },
  );

  int frozen(WidgetTester tester) => tester
      .widget<DataTable2>(
        find.descendant(
          of: find.byKey(const Key('products_table')),
          matching: find.byType(DataTable2),
        ),
      )
      .fixedLeftColumns;

  testWidgets('no column is frozen while the table fits (#330)', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await pumpScreen(tester, signedInAs: _readOnlyUser);

    expect(frozen(tester), 0);
  });

  testWidgets('too narrow to fit, the photo and the code stay in view while '
      'the rest scrolls sideways (#330)', (tester) async {
    tester.view.physicalSize = const Size(700, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await pumpScreen(tester, signedInAs: _readOnlyUser);

    expect(frozen(tester), 2);
  });

  testWidgets(
    'shows the photo as the first column with a blank header (FR-019)',
    (tester) async {
      await pumpScreen(tester, signedInAs: _readOnlyUser);

      final headerRow = tester.widget<DataTable2>(
        find.descendant(
          of: find.byKey(const Key('products_table')),
          matching: find.byType(DataTable2),
        ),
      );
      // A header is its label in one line, with a tooltip (#330).
      final labels = headerRow.columns
          .map(
            (c) => switch (c.label) {
              Tooltip(:final message) => message ?? '',
              Text(:final data) => data ?? '',
              _ => '',
            },
          )
          .toList();

      expect(labels.first, '');
      // Every column between the photo and the trailing row-actions column
      // (which also has no header, by existing design) has a label.
      expect(
        labels.sublist(1, labels.length - 1).every((l) => l.isNotEmpty),
        isTrue,
      );

      // The photo cell sits to the left of the code cell in each row.
      final photoLeft = tester
          .getTopLeft(
            find
                .descendant(
                  of: find.byKey(const Key('products_table')),
                  matching: find.byType(ProductPhoto),
                )
                .first,
          )
          .dx;
      final codeLeft = tester.getTopLeft(find.text('SKU-001')).dx;
      expect(photoLeft, lessThan(codeLeft));
    },
  );

  testWidgets(
    'copies the product code to the clipboard with a confirmation (FR-020)',
    (tester) async {
      // Mocked directly rather than round-tripping through
      // Clipboard.getData(): this Flutter SDK's test binding doesn't
      // auto-provide a response for the platform clipboard-read channel,
      // so awaiting it hangs indefinitely. Capturing the Clipboard.setData
      // call is sufficient to verify the copied value.
      String? copiedText;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copiedText = (call.arguments as Map)['text'] as String?;
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );

      await pumpScreen(tester, signedInAs: _readOnlyUser);

      // Invoked directly rather than via tester.tap(): PaginatedDataTable2's
      // scrollable render tree makes precise hit-testing of small nested
      // cell widgets unreliable in the test environment. This still
      // exercises the real onPressed behavior.
      final button = tester.widget<IconButton>(
        find.byKey(const Key('copy_code_button_1')),
      );
      button.onPressed!();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 750));

      expect(copiedText, 'SKU-001');
      expect(find.text('Code copied to clipboard'), findsOneWidget);
    },
  );

  testWidgets(
    'tapping a row opens the product read-only, not the editable form '
    '(FR-003)',
    (tester) async {
      await pumpScreenWithRouter(tester, signedInAs: _fullAccessUser);

      await tester.tap(find.text('Widget'));
      await tester.pumpAndSettle();

      expect(find.text('/products/1?view=true'), findsOneWidget);
    },
  );

  testWidgets('the Edit row action opens the product editable form (FR-004)', (
    tester,
  ) async {
    await pumpScreenWithRouter(tester, signedInAs: _fullAccessUser);

    await tester.tap(find.byIcon(Icons.edit_outlined).first);
    await tester.pumpAndSettle();

    expect(find.text('/products/1'), findsOneWidget);
  });

  testWidgets(
    'the "view pricing" row action pushes /products/:productId/pricing with '
    'the product preselected',
    (tester) async {
      await pumpScreenWithRouter(
        tester,
        signedInAs: _fullAccessUserWithPricing,
      );

      await tester.tap(find.byIcon(Icons.sell_outlined).first);
      await tester.pumpAndSettle();

      final matches = tester.widgetList<Text>(find.byType(Text));
      expect(
        matches
            .map((t) => t.data)
            .where((d) => d != null && d.startsWith('/products/1/pricing?')),
        hasLength(1),
      );
      final destination = matches
          .map((t) => t.data!)
          .firstWhere((d) => d.startsWith('/products/1/pricing?'));
      expect(
        Uri.parse(destination).queryParameters['product-display-text'],
        'SKU-001 — Widget',
      );
    },
  );

  testWidgets(
    'shows the Merge entry point for a user with productsMerge/create '
    '(specs/008-merge-products FR-012)',
    (tester) async {
      const mergeUser = User(
        userId: 'merger',
        email: 'merger@example.com',
        administrator: false,
        status: EntityStatus.active,
        sessionVersion: 1,
        privileges: [
          Privilege(systemObject: SystemObject.products, rawValue: 2),
          Privilege(systemObject: SystemObject.productsMerge, rawValue: 1),
        ],
      );
      await pumpScreen(tester, signedInAs: mergeUser);

      expect(find.byKey(const Key('merge_products_button')), findsOneWidget);
    },
  );

  testWidgets(
    'hides the Merge entry point for a user without productsMerge/create '
    '(specs/008-merge-products FR-012)',
    (tester) async {
      await pumpScreen(tester, signedInAs: _fullAccessUser);

      expect(find.byKey(const Key('merge_products_button')), findsNothing);
    },
  );

  group('supplier facet (017-ui-consistency-filters US2, FR-012)', () {
    testWidgets(
      'renders via the shared CatalogEntityPicker, not a bespoke widget '
      '(FR-013)',
      (tester) async {
        await pumpScreen(tester, signedInAs: _fullAccessUser);

        await tester.tap(find.byKey(const Key('products_filter_button')));
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('products_filter_supplier')),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'combines with the label and status facets, reaching the repository '
      'together, and round-trips through the URL with its resolved display '
      'name (data-model.md §4)',
      (tester) async {
        when(() => supplierRepository.get(supplierId: 5)).thenAnswer(
          (_) async => const Supplier(
            supplierId: 5,
            code: 'SUP-005',
            name: 'Acme Supplies',
            creditLimit: '0',
            creditDays: 0,
          ),
        );

        await pumpScreen(
          tester,
          signedInAs: _fullAccessUser,
          products: [_testProducts.first],
          query: const ListQuery(
            facets: {
              'status': ['active'],
              'supplier': ['5'],
              'label': ['3'],
            },
          ),
        );

        verify(
          () => productRepository.list(
            search: any(named: 'search'),
            status: EntityStatus.active,
            stockable: any(named: 'stockable'),
            salable: any(named: 'salable'),
            purchasable: any(named: 'purchasable'),
            supplier: 5,
            labels: [3],
            skip: any(named: 'skip'),
            limit: any(named: 'limit'),
          ),
        ).called(greaterThanOrEqualTo(1));
        expect(find.text('1–1 of 1'), findsOneWidget);

        await tester.tap(find.byKey(const Key('products_filter_button')));
        await tester.pumpAndSettle();

        expect(
          find.descendant(
            of: find.byKey(const Key('products_filter_supplier')),
            matching: find.text('SUP-005 — Acme Supplies'),
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets('selecting a supplier navigates to a URL carrying that facet', (
      tester,
    ) async {
      when(
        () => supplierRepository.list(search: any(named: 'search')),
      ).thenAnswer(
        (_) async => const SupplierListResult(
          items: [
            SupplierListItem(
              supplierId: 5,
              code: 'SUP-005',
              name: 'Acme Supplies',
            ),
          ],
          total: 1,
        ),
      );

      final router = GoRouter(
        initialLocation: '/products',
        routes: [
          StatefulShellRoute.indexedStack(
            builder: (context, state, navigationShell) => navigationShell,
            branches: [
              StatefulShellBranch(
                routes: [
                  GoRoute(
                    path: '/products',
                    builder: (_, state) => Scaffold(
                      body: ProductsListScreen(
                        query: ListQuery.fromUri(state.uri),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      );
      when(() => authRepository.me()).thenAnswer((_) async => _fullAccessUser);
      when(
        () => productRepository.list(
          search: any(named: 'search'),
          status: any(named: 'status'),
          stockable: any(named: 'stockable'),
          salable: any(named: 'salable'),
          purchasable: any(named: 'purchasable'),
          supplier: any(named: 'supplier'),
          labels: any(named: 'labels'),
          skip: any(named: 'skip'),
          limit: any(named: 'limit'),
        ),
      ).thenAnswer(
        (_) async => ProductListResult(
          items: _testProducts,
          total: _testProducts.length,
        ),
      );
      when(
        () => productRepository.productLabelFacets(
          search: any(named: 'search'),
          status: any(named: 'status'),
          stockable: any(named: 'stockable'),
          salable: any(named: 'salable'),
          purchasable: any(named: 'purchasable'),
          labels: any(named: 'labels'),
        ),
      ).thenAnswer((_) async => const []);

      await tester.pumpWidget(
        ProviderScope(
          retry: (_, _) => null,
          overrides: [
            authRepositoryProvider.overrideWithValue(authRepository),
            tokenStorageProvider.overrideWithValue(tokenStorage),
            productRepositoryProvider.overrideWithValue(productRepository),
            supplierRepositoryProvider.overrideWithValue(supplierRepository),
            allLabelsProvider.overrideWith((_) async => []),
          ],
          child: MaterialApp.router(
            routerConfig: router,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('products_filter_button')));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.descendant(
          of: find.byKey(const Key('products_filter_supplier')),
          matching: find.byType(TextFormField),
        ),
        'Acme',
      );
      await tester.pumpAndSettle(const Duration(milliseconds: 400));

      await tester.tap(find.text('SUP-005 — Acme Supplies').last);
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('filter_sheet_apply_button')));
      await tester.pumpAndSettle();
      expect(
        router.routeInformationProvider.value.uri.toString(),
        '/products?supplier=5',
      );
    });
  });

  group('filter drawer structure (spec 033 US6)', () {
    testWidgets(
      'the tri-state attribute chips carry a section heading, like every '
      'other group in the drawer (FR-030)',
      (tester) async {
        await pumpScreen(tester, signedInAs: _fullAccessUser);
        await openFilterSheet(tester);

        final l10n = await AppLocalizations.delegate.load(const Locale('en'));
        expect(find.text(l10n.productsAttributesFilterLabel), findsOneWidget);
      },
    );

    testWidgets(
      'every section carries a heading — status, attributes, supplier and '
      'labels alike; the supplier one was the last missing (FR-030)',
      (tester) async {
        await pumpScreen(
          tester,
          signedInAs: _fullAccessUser,
          labels: const [LabelItem(labelId: 1, name: 'Clearance')],
        );
        await openFilterSheet(tester);

        final l10n = await AppLocalizations.delegate.load(const Locale('en'));
        for (final heading in [
          l10n.statusFilterLabel,
          l10n.productsAttributesFilterLabel,
          l10n.productsSupplierFilter,
          l10n.productsLabelFilter,
        ]) {
          expect(
            find.text(heading),
            findsWidgets,
            reason: 'the "$heading" section must be titled like the others',
          );
        }
      },
    );

    testWidgets(
      'the supplier field says what to do rather than repeating the section '
      'heading above it',
      (tester) async {
        await pumpScreen(tester, signedInAs: _fullAccessUser);
        await openFilterSheet(tester);

        final l10n = await AppLocalizations.delegate.load(const Locale('en'));
        expect(find.text(l10n.productsSupplierSearchHint), findsOneWidget);
      },
    );

    testWidgets('the heading is localized, not a hardcoded English string', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        signedInAs: _fullAccessUser,
        locale: const Locale('es'),
      );
      await openFilterSheet(tester);

      final es = await AppLocalizations.delegate.load(const Locale('es'));
      expect(find.text(es.productsAttributesFilterLabel), findsOneWidget);
      expect(es.productsAttributesFilterLabel, isNot('Product attributes'));
    });

    testWidgets(
      'the sections read status → attributes → supplier → labels (FR-031)',
      (tester) async {
        await pumpScreen(
          tester,
          signedInAs: _fullAccessUser,
          labels: const [LabelItem(labelId: 1, name: 'Clearance')],
        );
        await openFilterSheet(tester);

        double topOf(Finder finder) => tester.getTopLeft(finder).dy;

        // Anchored on keys, not on heading text: "Status" is also a column
        // header in the table behind the sheet, so the text finder is
        // ambiguous while the drawer is open.
        final status = topOf(
          find.byKey(const Key('products_filter_status_all')),
        );
        final attributes = topOf(
          find.byKey(const Key('products_filter_stockable')),
        );
        final supplier = topOf(
          find.byKey(const Key('products_filter_supplier')),
        );
        final labels = topOf(find.byKey(const Key('products_filter_label')));

        expect(status, lessThan(attributes));
        expect(attributes, lessThan(supplier));
        expect(
          supplier,
          lessThan(labels),
          reason: 'supplier must precede labels (spec 033 FR-031)',
        );
      },
    );

    testWidgets(
      'a deployment with no labels still shows supplier — the labels section '
      'is the conditional one, and it no longer sits between',
      (tester) async {
        await pumpScreen(tester, signedInAs: _fullAccessUser, labels: const []);
        await openFilterSheet(tester);

        expect(
          find.byKey(const Key('products_filter_supplier')),
          findsOneWidget,
        );
        expect(find.byKey(const Key('products_filter_label')), findsNothing);
      },
    );
  });
}
