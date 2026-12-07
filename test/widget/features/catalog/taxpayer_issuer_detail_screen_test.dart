import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mbe_api_client/mbe_api_client.dart' hide EntityStatus;
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/access/privilege.dart';
import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/access/user.dart';
import 'package:mbe_ui/core/domain/entity_status.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/widgets/responsive_form_grid.dart';
import 'package:mbe_ui/core/storage/shared_preferences_provider.dart';
import 'package:mbe_ui/features/auth/domain/entities/auth_session.dart';
import 'package:mbe_ui/features/catalog/data/sat_catalog_repository_impl.dart';
import 'package:mbe_ui/features/catalog/data/taxpayer_batch_repository_impl.dart';
import 'package:mbe_ui/features/catalog/data/taxpayer_certificate_repository_impl.dart';
import 'package:mbe_ui/features/catalog/data/taxpayer_issuer_repository_impl.dart';
import 'package:mbe_ui/features/catalog/domain/entities/fiscal_document_kind.dart';
import 'package:mbe_ui/features/catalog/domain/entities/taxpayer_batch.dart';
import 'package:mbe_ui/features/catalog/domain/entities/taxpayer_certificate.dart';
import 'package:mbe_ui/features/catalog/domain/entities/sat_catalog_item.dart';
import 'package:mbe_ui/features/catalog/domain/entities/taxpayer_issuer.dart';
import 'package:mbe_ui/features/catalog/domain/repositories/sat_catalog_repository.dart';
import 'package:mbe_ui/features/catalog/domain/repositories/taxpayer_batch_repository.dart';
import 'package:mbe_ui/features/catalog/domain/repositories/taxpayer_certificate_repository.dart';
import 'package:mbe_ui/features/catalog/domain/repositories/taxpayer_issuer_repository.dart';
import 'package:mbe_ui/features/catalog/presentation/taxpayer_issuer_detail_screen.dart';
import 'package:mbe_ui/features/catalog/presentation/taxpayer_issuer_form_controller.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

class MockTaxpayerIssuerRepository extends Mock
    implements TaxpayerIssuerRepository {}

class MockSatCatalogRepository extends Mock implements SatCatalogRepository {}

class MockTaxpayerCertificateRepository extends Mock
    implements TaxpayerCertificateRepository {}

class MockTaxpayerBatchRepository extends Mock
    implements TaxpayerBatchRepository {}

const _fullAccessUser = User(
  userId: 'editor',
  email: 'editor@example.com',
  administrator: false,
  status: EntityStatus.active,
  sessionVersion: 1,
  privileges: [Privilege(systemObject: SystemObject.taxpayers, rawValue: 15)],
);

const _readOnlyUser = User(
  userId: 'reader',
  email: 'reader@example.com',
  administrator: false,
  status: EntityStatus.active,
  sessionVersion: 1,
  privileges: [Privilege(systemObject: SystemObject.taxpayers, rawValue: 2)],
);

const _issuer = TaxpayerIssuer(
  rfc: 'XAXX010101000',
  name: 'Acme Corp',
  provider: FiscalCertificationProvider.number0,
);

AccessControlService _accessFor(User user) =>
    AccessControlService(AuthState.authenticated(token: 't', user: user));

void main() {
  late MockTaxpayerIssuerRepository repository;
  late MockSatCatalogRepository satRepository;
  late MockTaxpayerCertificateRepository certificateRepository;
  late MockTaxpayerBatchRepository batchRepository;

  setUp(() {
    repository = MockTaxpayerIssuerRepository();
    satRepository = MockSatCatalogRepository();
    certificateRepository = MockTaxpayerCertificateRepository();
    batchRepository = MockTaxpayerBatchRepository();
    when(
      () => certificateRepository.listForIssuer(any()),
    ).thenAnswer((_) async => const <TaxpayerCertificate>[]);
    when(
      () => batchRepository.listForIssuer(any()),
    ).thenAnswer((_) async => const <TaxpayerBatch>[]);
  });

  Future<void> pumpScreen(
    WidgetTester tester, {
    required User signedInAs,
    String? rfc,
    bool forceReadOnly = false,
    List<TaxpayerCertificate> certificates = const [],
    Size? size,
  }) async {
    if (size != null) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
    }
    when(
      () => certificateRepository.listForIssuer(any()),
    ).thenAnswer((_) async => certificates);
    if (rfc != null) {
      when(() => repository.getDetail(rfc)).thenAnswer((_) async => _issuer);
    }

    SharedPreferences.setMockInitialValues({});
    final sharedPreferences = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          sharedPreferencesProvider.overrideWithValue(sharedPreferences),
          taxpayerIssuerRepositoryProvider.overrideWithValue(repository),
          satCatalogRepositoryProvider.overrideWithValue(satRepository),
          taxpayerCertificateRepositoryProvider.overrideWithValue(
            certificateRepository,
          ),
          taxpayerBatchRepositoryProvider.overrideWithValue(batchRepository),
          accessControlProvider.overrideWithValue(_accessFor(signedInAs)),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: TaxpayerIssuerDetailScreen(
              rfc: rfc,
              forceReadOnly: forceReadOnly,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('RFC is editable on create', (tester) async {
    await pumpScreen(tester, signedInAs: _fullAccessUser);

    final rfcField = tester.widget<TextFormField>(
      find.byKey(const Key('rfc_field')),
    );
    expect(rfcField.enabled, isTrue);
  });

  testWidgets('RFC is disabled once editing an existing issuer (FR-012)', (
    tester,
  ) async {
    await pumpScreen(tester, signedInAs: _fullAccessUser, rfc: 'XAXX010101000');

    final rfcField = tester.widget<TextFormField>(
      find.byKey(const Key('rfc_field')),
    );
    expect(rfcField.enabled, isFalse);
  });

  testWidgets('the Certificates section is ABSENT on the create form '
      '(FR-025, Acceptance Scenario 2)', (tester) async {
    await pumpScreen(tester, signedInAs: _fullAccessUser);

    expect(find.byType(TextFormField).evaluate().isNotEmpty, isTrue);
    expect(find.text('Certificates'), findsNothing);
  });

  testWidgets('the Certificates section IS present on an existing issuer', (
    tester,
  ) async {
    await pumpScreen(tester, signedInAs: _fullAccessUser, rfc: 'XAXX010101000');

    final l10n = await AppLocalizations.delegate.load(const Locale('en'));
    expect(find.text(l10n.certificatesSectionTitle), findsOneWidget);
  });

  testWidgets('the Series section is ABSENT on the create form (spec 065 '
      'FR-005)', (tester) async {
    await pumpScreen(tester, signedInAs: _fullAccessUser);

    final l10n = await AppLocalizations.delegate.load(const Locale('en'));
    expect(find.text(l10n.taxpayerBatchesSectionTitle), findsNothing);
    verifyNever(() => batchRepository.listForIssuer(any()));
  });

  testWidgets('the Series section IS present on an existing issuer, after '
      'Certificates (spec 065 FR-001)', (tester) async {
    await pumpScreen(tester, signedInAs: _fullAccessUser, rfc: 'XAXX010101000');

    final l10n = await AppLocalizations.delegate.load(const Locale('en'));
    expect(find.text(l10n.taxpayerBatchesSectionTitle), findsOneWidget);
    expect(
      tester.getTopLeft(find.text(l10n.taxpayerBatchesSectionTitle)).dy,
      greaterThan(
        tester.getTopLeft(find.text(l10n.certificatesSectionTitle)).dy,
      ),
    );
    verify(() => batchRepository.listForIssuer('XAXX010101000')).called(1);
  });

  testWidgets('on a phone both embedded tables fit without a layout error '
      '(spec 065 compact tier)', (tester) async {
    when(() => batchRepository.listForIssuer(any())).thenAnswer(
      (_) async => [
        const TaxpayerBatch(
          taxpayerBatchId: 1,
          taxpayer: 'XAXX010101000',
          series: 'A',
          typeCode: 0,
          kind: FiscalDocumentKind.invoice,
          template: TaxpayerBatchTemplate(name: 'Factura'),
          inUse: true,
        ),
      ],
    );
    await pumpScreen(
      tester,
      signedInAs: _fullAccessUser,
      rfc: 'XAXX010101000',
      certificates: [
        TaxpayerCertificate(
          taxpayerCertificateId: '00001000000203341766',
          taxpayer: 'XAXX010101000',
          validFrom: DateTime(2025, 1, 1),
          validTo: DateTime(2029, 1, 1),
          status: EntityStatus.active,
        ),
      ],
      size: const Size(400, 2400),
    );

    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('taxpayer_batches_table')), findsOneWidget);
  });

  // Spec 049 US5 (FR-020, FR-021, C5): the embedded table lines up with the
  // form above it and never scrolls on its own.
  for (final count in [1, 8]) {
    for (final width in [1024.0, 1600.0]) {
      testWidgets('the certificates table ($count at ${width.toInt()}px) '
          'shares the first form field\'s edges and has no inner vertical '
          'scroll', (tester) async {
        await pumpScreen(
          tester,
          signedInAs: _fullAccessUser,
          rfc: 'XAXX010101000',
          size: Size(width, 1400),
          certificates: [
            for (var i = 0; i < count; i++)
              TaxpayerCertificate(
                taxpayerCertificateId: '0000100000020334176$i',
                taxpayer: 'XAXX010101000',
                validFrom: DateTime(2025, 1, 1),
                validTo: DateTime(2029, 1, 1),
                status: EntityStatus.active,
              ),
          ],
        );

        final table = tester.getRect(
          find.byKey(const Key('taxpayer_certificates_table')),
        );
        final field = tester.getRect(find.byKey(const Key('rfc_field')));
        final grid = tester.getRect(
          find
              .descendant(
                of: find.byType(ResponsiveFormGrid),
                matching: find.byType(Wrap),
              )
              .first,
        );
        expect(table.left, closeTo(field.left, 1));
        expect(table.right, closeTo(grid.right, 1));

        final inner = tester.stateList<ScrollableState>(
          find.descendant(
            of: find.byKey(const Key('taxpayer_certificates_table')),
            matching: find.byType(Scrollable),
          ),
        );
        for (final scrollable in inner.where(
          (s) => s.position.axis == Axis.vertical,
        )) {
          expect(scrollable.position.maxScrollExtent, 0);
        }
      });
    }
  }

  testWidgets('a user without update privilege gets no edit toggle', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      signedInAs: _readOnlyUser,
      rfc: 'XAXX010101000',
      forceReadOnly: true,
    );

    expect(find.byKey(const Key('edit_taxpayer_issuer_button')), findsNothing);
  });

  testWidgets(
    'a privileged user sees the edit toggle in the record action area, not '
    'the AppBar (017-ui-consistency-filters, constitution v1.10.0)',
    (tester) async {
      await pumpScreen(
        tester,
        signedInAs: _fullAccessUser,
        rfc: 'XAXX010101000',
        forceReadOnly: true,
      );

      expect(
        find.byKey(const Key('edit_taxpayer_issuer_button')),
        findsOneWidget,
      );

      final appBar = tester.widget<AppBar>(find.byType(AppBar));
      expect(appBar.actions, anyOf(isNull, isEmpty));
    },
  );

  testWidgets('delete requires a confirmation dialog before submit (FR-016)', (
    tester,
  ) async {
    when(
      () => repository.getDetail('XAXX010101000'),
    ).thenAnswer((_) async => _issuer);
    when(() => repository.delete('XAXX010101000')).thenAnswer((_) async {});

    final router = GoRouter(
      initialLocation: '/taxpayer-issuers',
      routes: [
        GoRoute(
          path: '/taxpayer-issuers',
          builder: (_, _) =>
              const Scaffold(body: Text('taxpayer issuers list')),
        ),
        GoRoute(
          path: '/taxpayer-issuers/:rfc',
          builder: (_, state) =>
              TaxpayerIssuerDetailScreen(rfc: state.pathParameters['rfc']),
        ),
      ],
    );

    SharedPreferences.setMockInitialValues({});
    final sharedPreferences = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          sharedPreferencesProvider.overrideWithValue(sharedPreferences),
          taxpayerIssuerRepositoryProvider.overrideWithValue(repository),
          satCatalogRepositoryProvider.overrideWithValue(satRepository),
          taxpayerCertificateRepositoryProvider.overrideWithValue(
            certificateRepository,
          ),
          taxpayerBatchRepositoryProvider.overrideWithValue(batchRepository),
          accessControlProvider.overrideWithValue(_accessFor(_fullAccessUser)),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pumpAndSettle();
    router.push('/taxpayer-issuers/XAXX010101000');
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('delete_taxpayer_issuer_button')));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsOneWidget);
    verifyNever(() => repository.delete('XAXX010101000'));

    await tester.tap(
      find.byKey(const Key('confirm_delete_taxpayer_issuer_button')),
    );
    await tester.pumpAndSettle();

    verify(() => repository.delete('XAXX010101000')).called(1);
    expect(find.text('taxpayer issuers list'), findsOneWidget);
  });

  testWidgets('a duplicate-RFC server rejection is surfaced on the form '
      'without discarding input (FR-017)', (tester) async {
    when(
      () => repository.create(
        rfc: any(named: 'rfc'),
        name: any(named: 'name'),
        regime: any(named: 'regime'),
        provider: any(named: 'provider'),
        postalCode: any(named: 'postalCode'),
        comment: any(named: 'comment'),
      ),
    ).thenThrow(
      const AppError.validation([
        FieldError(
          loc: ['body', 'taxpayer_issuer_id'],
          msg: 'Taxpayer issuer already exists',
          type: 'value_error',
        ),
      ]),
    );

    SharedPreferences.setMockInitialValues({});
    final sharedPreferences = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        sharedPreferencesProvider.overrideWithValue(sharedPreferences),
        taxpayerIssuerRepositoryProvider.overrideWithValue(repository),
        satCatalogRepositoryProvider.overrideWithValue(satRepository),
        taxpayerCertificateRepositoryProvider.overrideWithValue(
          certificateRepository,
        ),
        accessControlProvider.overrideWithValue(_accessFor(_fullAccessUser)),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(body: TaxpayerIssuerDetailScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    container
        .read(taxpayerIssuerFormControllerProvider.notifier)
        .regimeSelected('601', 'General de Ley');
    await tester.enterText(find.byKey(const Key('rfc_field')), 'XAXX010101000');
    await tester.enterText(find.byKey(const Key('name_field')), 'Duplicate');

    await tester.tap(find.byKey(const Key('save_button')));
    await tester.pumpAndSettle();

    expect(find.text('Duplicate'), findsOneWidget);
    expect(find.text('Taxpayer issuer already exists'), findsOneWidget);
  });

  testWidgets('a rebuild while closing after a save pops only the detail '
      'screen (#350)', (tester) async {
    // A regime, so the save passes validation.
    when(() => repository.getDetail('XAXX010101000')).thenAnswer(
      (_) async => _issuer.copyWith(
        regime: const SatCatalogItem(
          code: '601',
          description: 'General de Ley',
        ),
      ),
    );
    when(
      () => repository.update(
        rfc: any(named: 'rfc'),
        name: any(named: 'name'),
        regime: any(named: 'regime'),
        provider: any(named: 'provider'),
        postalCode: any(named: 'postalCode'),
        comment: any(named: 'comment'),
      ),
    ).thenAnswer((_) async => _issuer);

    // home → the list → the detail, so a second pop would also close the
    // list.
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const Scaffold(body: Text('home')),
        ),
        GoRoute(
          path: '/taxpayer-issuers',
          builder: (_, _) =>
              const Scaffold(body: Text('taxpayer issuers list')),
        ),
        GoRoute(
          path: '/taxpayer-issuers/:rfc',
          builder: (_, state) => Scaffold(
            body: TaxpayerIssuerDetailScreen(rfc: state.pathParameters['rfc']),
          ),
        ),
      ],
    );

    SharedPreferences.setMockInitialValues({});
    final sharedPreferences = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          sharedPreferencesProvider.overrideWithValue(sharedPreferences),
          taxpayerIssuerRepositoryProvider.overrideWithValue(repository),
          satCatalogRepositoryProvider.overrideWithValue(satRepository),
          taxpayerCertificateRepositoryProvider.overrideWithValue(
            certificateRepository,
          ),
          taxpayerBatchRepositoryProvider.overrideWithValue(batchRepository),
          accessControlProvider.overrideWithValue(_accessFor(_fullAccessUser)),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pumpAndSettle();
    router.push('/taxpayer-issuers');
    await tester.pumpAndSettle();
    router.push('/taxpayer-issuers/XAXX010101000');
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('name_field')), 'Acme SA');
    await tester.pump();
    final name = tester.widget<TextField>(
      find.descendant(
        of: find.byKey(const Key('name_field')),
        matching: find.byType(TextField),
      ),
    );

    await tester.tap(find.byKey(const Key('save_button')));
    await tester.pump(); // the save answers and the screen starts closing
    await tester.pump(const Duration(milliseconds: 50));
    name.onChanged!('Acme SA de CV'); // a state change rebuilds the screen
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(TaxpayerIssuerDetailScreen), findsNothing);
    expect(find.text('taxpayer issuers list'), findsOneWidget);
  });
}
