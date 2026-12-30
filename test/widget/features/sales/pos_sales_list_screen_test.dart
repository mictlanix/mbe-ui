import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import 'package:mbe_ui/core/access/privilege.dart';
import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/access/user.dart';
import 'package:mbe_ui/core/access/user_settings.dart';
import 'package:mbe_ui/core/design/text_scale.dart';
import 'package:mbe_ui/core/documents/data/document_source_impl.dart';
import 'package:mbe_ui/core/documents/data/printing_document_output.dart';
import 'package:mbe_ui/core/documents/domain/document_kind.dart';
import 'package:mbe_ui/core/documents/presentation/document_preview_dialog.dart';
import 'package:mbe_ui/core/domain/entity_status.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/core/widgets/date_range_filter_chip.dart';
import 'package:mbe_ui/features/auth/domain/entities/auth_session.dart';
import 'package:mbe_ui/features/auth/presentation/session/auth_notifier.dart';
import 'package:mbe_ui/features/catalog/data/customer_repository_impl.dart';
import 'package:mbe_ui/features/catalog/domain/repositories/customer_repository.dart';
import 'package:mbe_ui/features/sales/domain/entities/open_sale.dart';
import 'package:mbe_ui/features/sales/data/cash_session_repository_impl.dart';
import 'package:mbe_ui/features/sales/domain/entities/cash_session.dart';
import 'package:mbe_ui/features/sales/domain/entities/current_session.dart';
import 'package:mbe_ui/features/sales/domain/entities/sale.dart';
import 'package:mbe_ui/features/sales/domain/entities/sale_origin.dart';
import 'package:mbe_ui/features/sales/domain/repositories/cash_session_repository.dart';
import 'package:mbe_ui/features/sales/domain/repositories/sales_order_repository.dart';
import 'package:mbe_ui/features/sales/presentation/pos_sales_list_screen.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

import '../../../unit/core/documents/document_fakes.dart';
import '../../../golden/golden_harness.dart';
import 'pos_test_harness.dart';

class MockCashSessionRepository extends Mock implements CashSessionRepository {}

class MockCustomerRepository extends Mock implements CustomerRepository {}

class _FixedAuthNotifier extends AuthNotifier {
  _FixedAuthNotifier(this._state);

  final AuthState _state;

  @override
  Future<AuthState> build() async => _state;
}

const _pointSale = 3;

User _user({
  bool canUpdateSalesOrders = true,
  bool canReadSalesOrders = false,
  bool canCreatePos = true,
  int? pointSaleId = _pointSale,
}) => User(
  userId: 'cashier-1',
  email: 'cashier@example.com',
  administrator: false,
  status: EntityStatus.active,
  sessionVersion: 1,
  settings: pointSaleId == null ? null : UserSettings(pointSaleId: pointSaleId),
  privileges: [
    if (canUpdateSalesOrders || canReadSalesOrders)
      Privilege(
        systemObject: SystemObject.salesOrders,
        rawValue: (canUpdateSalesOrders ? 4 : 0) | (canReadSalesOrders ? 2 : 0),
      ),
    if (canCreatePos)
      const Privilege(systemObject: SystemObject.pos, rawValue: 1),
  ],
);

CashSession _staleSession() => CashSession(
  cashSessionId: 77,
  cashDrawerId: 1,
  cashDrawerName: 'Caja 1',
  cashDrawerCode: 'CJ1',
  cashierId: 100,
  cashierName: 'Ana López',
  start: DateTime(2026, 8, 4, 9),
  openingAmount: '500',
);

void main() {
  late MockSalesOrderRepository salesOrders;
  late MockCashSessionRepository cashSessions;
  late MockCustomerRepository customers;

  setUp(() {
    salesOrders = MockSalesOrderRepository();
    cashSessions = MockCashSessionRepository();
    customers = MockCustomerRepository();
    // Nothing here should ever reach for a customer: the Cliente column
    // reads the name mbe-api joins onto the row (#173). Stubbed to throw so
    // a regression that reintroduces the per-row lookup fails loudly rather
    // than quietly costing a request per row.
    when(
      () => customers.get(customerId: any(named: 'customerId')),
    ).thenAnswer((_) async => throw const AppError.notFound());
    // The register's open-sales set (`openSalesSelectorControllerProvider`)
    // is watched for `saleIsWorkable`'s resumable-ids fallback — stubbed
    // empty by default so it resolves without needing delivery/facility
    // overrides too (its paid-bucket short-circuits on an empty list).
    for (final status in SaleStatus.values) {
      if (status == SaleStatus.cancelled) continue;
      when(
        () => salesOrders.listOpen(
          pointSale: any(named: 'pointSale'),
          status: status,
          dateFrom: any(named: 'dateFrom'),
        ),
      ).thenAnswer((_) async => const OpenSalePage(items: [], total: 0));
    }
    when(
      () => cashSessions.getCurrent(),
    ).thenAnswer((_) async => const CurrentSession(state: SessionState.open));
  });

  Future<void> pumpList(
    WidgetTester tester, {
    ListQuery query = const ListQuery(),
    User? user,
    bool sessionOpen = true,
    List<Override> overrides = const [],
    Size surface = const Size(1200, 2400),
  }) async {
    when(() => cashSessions.getCurrent()).thenAnswer(
      (_) async => CurrentSession(
        state: sessionOpen ? SessionState.open : SessionState.none,
      ),
    );
    await pumpPos(
      tester,
      PosSalesListScreen(query: query),
      overrides: [
        authProvider.overrideWith(
          () => _FixedAuthNotifier(
            AuthState.authenticated(token: 't', user: user ?? _user()),
          ),
        ),
        salesOrderOverride(salesOrders),
        cashSessionRepositoryProvider.overrideWithValue(cashSessions),
        customerRepositoryProvider.overrideWithValue(customers),
        ...overrides,
      ],
      surface: surface,
    );
  }

  // A real `GoRouter`, for tests that actually trigger a `context.go` (the
  // filter drawer's own navigation calls) rather than only inspecting
  // widget state — `pumpList`/`pumpPos` above have no GoRouter in their
  // tree at all, which is fine for read-only assertions but throws the
  // moment anything calls `context.go`.
  Future<GoRouter> pumpListRouted(
    WidgetTester tester, {
    ListQuery query = const ListQuery(),
    TextSizeLevel? textLevel,
  }) async {
    when(
      () => cashSessions.getCurrent(),
    ).thenAnswer((_) async => const CurrentSession(state: SessionState.open));
    final (router, _) = await pumpPosRouted(
      tester,
      initialLocation: query.toUri('/sales/pos').toString(),
      textLevel: textLevel,
      overrides: [
        authProvider.overrideWith(
          () => _FixedAuthNotifier(
            AuthState.authenticated(token: 't', user: _user()),
          ),
        ),
        salesOrderOverride(salesOrders),
        cashSessionRepositoryProvider.overrideWithValue(cashSessions),
        customerRepositoryProvider.overrideWithValue(customers),
      ],
    );
    return router;
  }

  group('PosSalesListScreen — rows and Edit gating (FR-006, FR-006a)', () {
    testWidgets('a draft sale shows an Edit icon', (tester) async {
      stubListSales(
        salesOrders,
        page: testSalesPage([testOpenSale(id: 1, status: SaleStatus.draft)]),
      );
      await pumpList(tester);

      expect(find.byIcon(Icons.edit_outlined), findsOneWidget);
    });

    testWidgets('a completed sale with a balance shows an Edit icon', (
      tester,
    ) async {
      stubListSales(
        salesOrders,
        page: testSalesPage([
          testOpenSale(id: 2, status: SaleStatus.completed, balance: '50.00'),
        ]),
      );
      await pumpList(tester);

      expect(find.byIcon(Icons.edit_outlined), findsOneWidget);
    });

    testWidgets(
      'a finished (paid, zero balance, not in the resumable set) sale shows no Edit icon',
      (tester) async {
        stubListSales(
          salesOrders,
          page: testSalesPage([
            testOpenSale(id: 3, status: SaleStatus.paid, balance: '0'),
          ]),
        );
        await pumpList(tester);

        expect(find.byIcon(Icons.edit_outlined), findsNothing);
      },
    );

    testWidgets('a cancelled sale shows no Edit icon', (tester) async {
      stubListSales(
        salesOrders,
        page: testSalesPage([
          testOpenSale(id: 4, status: SaleStatus.cancelled),
        ]),
      );
      await pumpList(tester);

      expect(find.byIcon(Icons.edit_outlined), findsNothing);
    });

    testWidgets(
      'a workable sale still shows no Edit icon without the salesOrders update privilege',
      (tester) async {
        stubListSales(
          salesOrders,
          page: testSalesPage([testOpenSale(id: 1, status: SaleStatus.draft)]),
        );
        await pumpList(tester, user: _user(canUpdateSalesOrders: false));

        expect(find.byIcon(Icons.edit_outlined), findsNothing);
      },
    );

    testWidgets('every row renders its status chip, total and balance', (
      tester,
    ) async {
      stubListSales(
        salesOrders,
        page: testSalesPage([
          testOpenSale(
            id: 5,
            status: SaleStatus.draft,
            customerName: 'Acme Corp',
            total: '116.00',
          ),
        ]),
      );
      await pumpList(tester);

      expect(find.text('Acme Corp'), findsOneWidget);
      expect(
        find.byKey(const Key('pos_sale_status_chip_draft')),
        findsOneWidget,
      );
      // spec 028: this used to render "116,00 $" (Spain-style comma
      // decimal) because this screen's own `Localizations.localeOf(context)
      // .toString()` resolved to bare 'es' (Flutter drops the country
      // subtag when matching `supportedLocales`' bare `Locale('es')` entry),
      // not 'es_MX'. `formattersProvider` reads `resolvedLocaleProvider`
      // instead, which preserves the country subtag (research.md R1/R9) —
      // so this now renders genuine es-MX: "$116.00".
      expect(find.textContaining(r'$116.00'), findsWidgets);
    });

    testWidgets(
      'the Cliente column names the customer from the joined display name — '
      'the shape every ordinary row has',
      (tester) async {
        // `customer_name` is the per-document override, null on every
        // ordinary sale (mictlanix/mbe-api#172). mbe-api#173 joins the
        // customer's own name onto the summary instead, which is what this
        // column reads — and why nothing here resolves a customer per row.
        stubListSales(
          salesOrders,
          page: testSalesPage([
            testOpenSale(
              id: 7,
              customerName: null,
              customerDisplayName: 'FERRETERÍA LOS PINOS',
            ),
          ]),
        );
        await pumpList(tester);
        await tester.pumpAndSettle();

        expect(find.text('FERRETERÍA LOS PINOS'), findsOneWidget);
        expect(find.text('—'), findsNothing);
        verifyNever(() => customers.get(customerId: any(named: 'customerId')));
      },
    );

    testWidgets(
      'a sale carrying a name override shows that instead — the document '
      'deliberately names someone else',
      (tester) async {
        stubListSales(
          salesOrders,
          page: testSalesPage([
            testOpenSale(
              id: 8,
              customerName: 'OBRA LOS ENCINOS',
              customerDisplayName: 'FERRETERÍA LOS PINOS',
            ),
          ]),
        );
        await pumpList(tester);
        await tester.pumpAndSettle();

        expect(find.text('OBRA LOS ENCINOS'), findsOneWidget);
        expect(find.text('FERRETERÍA LOS PINOS'), findsNothing);
      },
    );

    testWidgets(
      'a row from an mbe-api older than #173 still falls back rather than '
      'breaking',
      (tester) async {
        stubListSales(
          salesOrders,
          page: testSalesPage([
            testOpenSale(id: 9, customerName: null, customerDisplayName: null),
          ]),
        );
        await pumpList(tester);
        await tester.pumpAndSettle();

        expect(find.text('—'), findsOneWidget);
      },
    );
  });

  group('PosSalesListScreen — date range default and empty states', () {
    testWidgets('defaults to today and shows the "no sales today" message '
        'when empty', (tester) async {
      stubListSales(salesOrders, page: testSalesPage(const []));
      await pumpList(tester);
      await tester.pumpAndSettle();

      final l10n = await AppLocalizations.delegate.load(
        const Locale('es', 'MX'),
      );
      expect(find.text(l10n.posSalesEmptyToday), findsOneWidget);
      // The date-range/status facets moved into the shared filter drawer
      // (spec 027 US4) — no inline chip renders any more; the badged button
      // is what's visible in the filter row, with no badge count since
      // today's default range and "every status" are both inactive.
      expect(find.byKey(const Key('pos_sales_filter_button')), findsOneWidget);
      expect(find.text(l10n.dateRangeFilterToday), findsNothing);
      final badge = tester.widget<Badge>(find.byType(Badge));
      expect(badge.isLabelVisible, isFalse);
    });

    testWidgets('the date filter reads "Hoy" for today', (tester) async {
      stubListSales(salesOrders, page: testSalesPage(const []));
      await pumpList(tester);
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('pos_sales_filter_button')));
      await tester.pumpAndSettle();

      expect(find.text('Hoy'), findsOneWidget);
    });

    testWidgets(
      'a date-range facet shows the shared generic filtered-empty message '
      'instead of the "no sales today" one',
      (tester) async {
        stubListSales(salesOrders, page: testSalesPage(const []));
        await pumpList(
          tester,
          query: const ListQuery(
            facets: {
              'date-from': ['2026-08-01'],
            },
          ),
        );
        await tester.pumpAndSettle();

        final l10n = await AppLocalizations.delegate.load(
          const Locale('es', 'MX'),
        );
        // `emptyMessage` renders only in the plain-empty state
        // (list_state_views.dart) — a filtered result gets the shared
        // generic message every other catalog uses.
        expect(find.text(l10n.filteredEmptyTitle), findsOneWidget);
        expect(find.text(l10n.posSalesEmptyToday), findsNothing);
      },
    );
  });

  group('PosSalesListScreen — filter drawer (spec 027 US4/FR-025/FR-026)', () {
    testWidgets(
      'no inline facet chips — only the search box, primary action and one '
      'badged filters button',
      (tester) async {
        stubListSales(salesOrders, page: testSalesPage(const []));
        await pumpList(tester);
        await tester.pumpAndSettle();

        expect(find.byType(DateRangeFilterChip), findsNothing);
        expect(
          find.byKey(const Key('pos_sales_status_filter_chip')),
          findsNothing,
        );
        expect(find.byKey(const Key('pos_sales_search_field')), findsOneWidget);
        expect(
          find.byKey(const Key('pos_sales_new_sale_button')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('pos_sales_filter_button')),
          findsOneWidget,
        );
      },
    );

    testWidgets('the badge reflects an active status facet', (tester) async {
      stubListSales(salesOrders, page: testSalesPage(const []));
      await pumpList(
        tester,
        query: const ListQuery(
          facets: {
            'status': ['draft'],
          },
        ),
      );
      await tester.pumpAndSettle();

      final badge = tester.widget<Badge>(find.byType(Badge));
      expect(badge.isLabelVisible, isTrue);
      expect((badge.label as Text?)?.data, '1');
    });

    testWidgets(
      'opening the drawer and choosing a status navigates to a URL carrying '
      'that facet',
      (tester) async {
        stubListSales(salesOrders, page: testSalesPage(const []));
        await pumpListRouted(tester);
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('pos_sales_filter_button')));
        await tester.pumpAndSettle();

        await tester.tap(
          find.byKey(const Key('pos_sales_filter_status_draft')),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('filter_sheet_apply_button')));
        await tester.pumpAndSettle();
        verify(
          () => salesOrders.listSales(
            pointSale: any(named: 'pointSale'),
            status: SaleStatus.draft,
            dateFrom: any(named: 'dateFrom'),
            dateTo: any(named: 'dateTo'),
            search: any(named: 'search'),
            skip: any(named: 'skip'),
            limit: any(named: 'limit'),
            origin: any(named: 'origin'),
          ),
        ).called(greaterThan(0));
      },
    );

    testWidgets(
      'clear-all from the drawer returns to today\'s range and no status — '
      'never an unbounded range',
      (tester) async {
        stubListSales(salesOrders, page: testSalesPage(const []));
        await pumpListRouted(
          tester,
          query: const ListQuery(
            facets: {
              'date-from': ['2026-08-01'],
              'date-to': ['2026-08-01'],
              'status': ['draft'],
            },
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('pos_sales_filter_button')));
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const Key('filter_sheet_clear_all_button')),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('filter_sheet_apply_button')));
        await tester.pumpAndSettle();
        final badge = tester.widget<Badge>(find.byType(Badge));
        expect(badge.isLabelVisible, isFalse);
      },
    );
  });

  group('PosSalesListScreen — origin scoping (spec 041, amended)', () {
    testWidgets(
      'every request asks for point-of-sale origin only — unconditionally, '
      'with no facet offered for it, so back-office orders and orders with '
      'no recorded origin are both absent from the register\'s list',
      (tester) async {
        stubListSales(salesOrders, page: testSalesPage(const []));
        await pumpList(tester);
        await tester.pumpAndSettle();

        verify(
          () => salesOrders.listSales(
            pointSale: any(named: 'pointSale'),
            status: any(named: 'status'),
            dateFrom: any(named: 'dateFrom'),
            dateTo: any(named: 'dateTo'),
            search: any(named: 'search'),
            skip: any(named: 'skip'),
            limit: any(named: 'limit'),
            origin: SaleOrigin.pointOfSale,
          ),
        ).called(1);
      },
    );

    testWidgets(
      'the filter drawer offers no origin control — the scoping is fixed, '
      'not a facet',
      (tester) async {
        stubListSales(salesOrders, page: testSalesPage(const []));
        await pumpListRouted(tester);
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('pos_sales_filter_button')));
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('pos_sales_filter_hide_back_office')),
          findsNothing,
        );
      },
    );
  });

  group('PosSalesListScreen — no register configured', () {
    testWidgets('explains a register is needed and issues no query', (
      tester,
    ) async {
      await pumpList(tester, user: _user(pointSaleId: null));

      expect(find.byKey(const Key('pos_sales_no_register')), findsOneWidget);
      verifyNever(
        () => salesOrders.listSales(
          pointSale: any(named: 'pointSale'),
          status: any(named: 'status'),
          dateFrom: any(named: 'dateFrom'),
          dateTo: any(named: 'dateTo'),
          search: any(named: 'search'),
          skip: any(named: 'skip'),
          limit: any(named: 'limit'),
          origin: any(named: 'origin'),
        ),
      );
    });
  });

  group(
    'PosSalesListScreen — "Nueva venta" (contracts/pos-sales-list.md §7)',
    () {
      testWidgets('enabled with an open cash session', (tester) async {
        stubListSales(salesOrders, page: testSalesPage(const []));
        await pumpList(tester, sessionOpen: true);
        await tester.pumpAndSettle();

        final button = tester.widget<FilledButton>(
          find.byKey(const Key('pos_sales_new_sale_button')),
        );
        expect(button.onPressed, isNotNull);
      });

      testWidgets('disabled with no cash session', (tester) async {
        stubListSales(salesOrders, page: testSalesPage(const []));
        await pumpList(tester, sessionOpen: false);
        await tester.pumpAndSettle();

        final button = tester.widget<FilledButton>(
          find.byKey(const Key('pos_sales_new_sale_button')),
        );
        expect(button.onPressed, isNull);
      });

      testWidgets('absent without the pos create privilege', (tester) async {
        stubListSales(salesOrders, page: testSalesPage(const []));
        await pumpList(tester, user: _user(canCreatePos: false));
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('pos_sales_new_sale_button')),
          findsNothing,
        );
      });

      testWidgets(
        'enabled with a stale session (the tap redirects, spec 047)',
        (tester) async {
          stubListSales(salesOrders, page: testSalesPage(const []));
          when(() => cashSessions.getCurrent()).thenAnswer(
            (_) async => CurrentSession(
              state: SessionState.stale,
              session: _staleSession(),
            ),
          );
          await pumpList(tester);
          await tester.pumpAndSettle();

          final button = tester.widget<FilledButton>(
            find.byKey(const Key('pos_sales_new_sale_button')),
          );
          expect(button.onPressed, isNotNull);
        },
      );

      testWidgets('with a stale session, tapping lands on that session\'s close '
          'screen with the explanation (spec 047 C1)', (tester) async {
        stubListSales(salesOrders, page: testSalesPage(const []));
        final router = await pumpListRouted(tester);
        when(() => cashSessions.getCurrent()).thenAnswer(
          (_) async => CurrentSession(
            state: SessionState.stale,
            session: _staleSession(),
          ),
        );

        await tester.tap(find.byKey(const Key('pos_sales_new_sale_button')));
        await tester.pumpAndSettle();

        expect(router.state.uri.path, '/sales/cash-sessions/77');
        expect(find.text('cash-session-77'), findsOneWidget);
        // Pushed, so Back leads out of the close screen (found live: `go`
        // left a top-level screen with no way back).
        expect(router.canPop(), isTrue);
        expect(
          find.text(
            'Tu sesión de caja está vencida. Ciérrala para continuar vendiendo.',
          ),
          findsOneWidget,
        );
      });

      testWidgets('with an open session, tapping opens /sales/pos/new', (
        tester,
      ) async {
        stubListSales(salesOrders, page: testSalesPage(const []));
        final router = await pumpListRouted(tester);

        await tester.tap(find.byKey(const Key('pos_sales_new_sale_button')));
        await tester.pumpAndSettle();

        expect(router.state.uri.path, '/sales/pos/new');
      });
    },
  );

  group('PosSalesListScreen — "Ver ticket" row action (spec 044 US4)', () {
    late FakeDocumentSource source;
    late FakeDocumentOutput output;

    setUp(() {
      source = FakeDocumentSource();
      output = FakeDocumentOutput();
    });

    List<Override> documentOverrides() => [
      documentSourceProvider.overrideWithValue(source),
      documentOutputProvider.overrideWithValue(output),
    ];

    final ticketIcon = find.byIcon(Icons.receipt_long_outlined);

    testWidgets('every saved sale gets a "Ver ticket" icon — draft, paid and '
        'cancelled alike — for a user who may read sales orders (FR-003)', (
      tester,
    ) async {
      stubListSales(
        salesOrders,
        page: testSalesPage([
          testOpenSale(id: 1, status: SaleStatus.draft),
          testOpenSale(id: 2, status: SaleStatus.paid, serial: 1234),
          testOpenSale(id: 3, status: SaleStatus.cancelled),
        ]),
      );
      await pumpList(
        tester,
        user: _user(canReadSalesOrders: true),
        overrides: documentOverrides(),
      );

      expect(ticketIcon, findsNWidgets(3));
      expect(find.byTooltip('Ver ticket'), findsNWidgets(3));
    });

    testWidgets('is absent — not disabled — without sales-orders read '
        '(FR-040)', (tester) async {
      stubListSales(
        salesOrders,
        page: testSalesPage([testOpenSale(id: 1, status: SaleStatus.draft)]),
      );
      await pumpList(tester, user: _user(), overrides: documentOverrides());

      expect(ticketIcon, findsNothing);
    });

    testWidgets('a row that also has Edit still shows exactly two icons and '
        'no overflow menu (US4-4)', (tester) async {
      stubListSales(
        salesOrders,
        page: testSalesPage([testOpenSale(id: 1, status: SaleStatus.draft)]),
      );
      await pumpList(
        tester,
        user: _user(canReadSalesOrders: true),
        overrides: documentOverrides(),
      );

      expect(find.byIcon(Icons.edit_outlined), findsOneWidget);
      expect(ticketIcon, findsOneWidget);
      expect(find.byIcon(Icons.more_vert), findsNothing);
    });

    testWidgets('pressing it opens that sale\'s ticket in the preview, and '
        'does not also open the sale (US4-2)', (tester) async {
      stubListSales(
        salesOrders,
        page: testSalesPage([
          testOpenSale(id: 1, status: SaleStatus.draft),
          testOpenSale(id: 2, status: SaleStatus.paid, serial: 1234),
        ]),
      );
      await pumpList(
        tester,
        user: _user(canReadSalesOrders: true),
        overrides: documentOverrides(),
      );

      // `pumpList` has no router: had the tap also reached the row's own
      // tap handler, opening the sale would have thrown here.
      await tester.tap(ticketIcon.last);
      await tester.pumpAndSettle();

      expect(find.byType(DocumentPreviewDialog), findsOneWidget);
      expect(source.fetched, hasLength(1));
      expect(source.fetched.single.kind, DocumentKind.saleTicket);
      expect(source.fetched.single.recordId, 2);
      expect(source.fetched.single.title, 'Ticket · Folio #1234');
    });

    testWidgets('a sale with no folio yet is titled by its id, padded to '
        'eight digits like the server\'s file name (US4-3)', (tester) async {
      stubListSales(
        salesOrders,
        page: testSalesPage([testOpenSale(id: 7, status: SaleStatus.draft)]),
      );
      await pumpList(
        tester,
        user: _user(canReadSalesOrders: true),
        overrides: documentOverrides(),
      );

      await tester.tap(ticketIcon);
      await tester.pumpAndSettle();

      expect(source.fetched.single.recordId, 7);
      expect(source.fetched.single.title, 'Ticket · Folio #00000007');
    });
  });

  group('PosSalesListScreen — column fit (#192)', () {
    // The test font draws every glyph a full em wide, which says nothing
    // about whether a real label fits.
    setUpAll(loadGoldenFonts);

    List<OpenSale> everyStatus() => [
      for (final (i, status) in SaleStatus.values.indexed)
        testOpenSale(id: i + 1, serial: 10000 + i, status: status),
    ];

    for (final level in [TextSizeLevel.normal, TextSizeLevel.extraLarge]) {
      testWidgets('no status chip is clipped at a desktop width '
          '(${level.name} text)', (tester) async {
        stubListSales(salesOrders, page: testSalesPage(everyStatus()));
        await pumpListRouted(tester, textLevel: level);

        for (final status in SaleStatus.values) {
          final chip = tester.renderObject<RenderBox>(
            find.byKey(Key('pos_sale_status_chip_${status.name}')),
          );
          expect(
            chip.size.width,
            greaterThanOrEqualTo(
              chip.getMaxIntrinsicWidth(double.infinity) - 0.5,
            ),
            reason: '${status.name} chip is narrower than its label',
          );
        }
      });
    }
  });
}
