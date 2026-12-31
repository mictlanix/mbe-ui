import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mbe_ui/core/access/privilege.dart';
import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/access/user.dart';
import 'package:mbe_ui/core/access/user_settings.dart';
import 'package:mbe_ui/core/documents/data/document_source_impl.dart';
import 'package:mbe_ui/core/documents/data/printing_document_output.dart';
import 'package:mbe_ui/core/documents/domain/document_kind.dart';
import 'package:mbe_ui/core/documents/presentation/document_preview_dialog.dart';
import 'package:mbe_ui/core/domain/entity_status.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;
import 'package:mbe_ui/core/errors/api_problem.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/storage/shared_preferences_provider.dart';
import 'package:mbe_ui/core/widgets/status_chip.dart';
import 'package:mbe_ui/features/auth/domain/entities/auth_session.dart';
import 'package:mbe_ui/features/auth/presentation/session/auth_notifier.dart';
import 'package:mbe_ui/features/catalog/data/customer_repository_impl.dart';
import 'package:mbe_ui/features/catalog/data/employee_repository_impl.dart';
import 'package:mbe_ui/features/catalog/data/facility_repository_impl.dart';
import 'package:mbe_ui/features/catalog/data/payment_method_option_repository_impl.dart';
import 'package:mbe_ui/features/catalog/domain/entities/payment_method_option.dart';
import 'package:mbe_ui/features/invoicing/data/fiscal_document_repository_impl.dart';
import 'package:mbe_ui/features/invoicing/domain/repositories/fiscal_document_repository.dart';
import 'package:mbe_ui/features/sales/data/customer_payment_repository_impl.dart';
import 'package:mbe_ui/features/sales/domain/entities/customer_payment.dart';
import 'package:mbe_ui/features/sales/domain/entities/outstanding_order.dart';
import 'package:mbe_ui/features/sales/domain/payment_type.dart';
import 'package:mbe_ui/features/sales/presentation/payments/payment_detail_screen.dart';
import 'package:mbe_ui/features/sales/presentation/payments/payment_link_providers.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

import '../../../unit/core/documents/document_fakes.dart';
import 'payments_list_screen_test.dart';

class _MockFiscalDocuments extends Mock implements FiscalDocumentRepository {}

class _FixedAuthNotifier extends AuthNotifier {
  _FixedAuthNotifier(this._state);
  final AuthState _state;
  @override
  Future<AuthState> build() async => _state;
}

User _user({
  bool pos = false,
  bool editor = false,
  bool customerPaymentsRead = true,
  int paymentRights = 2,
  int verificationRights = 0,
  int fiscalDocumentsRights = 0,
  int? facilityId = 9,
}) => User(
  userId: 'u1',
  email: 'u1@example.com',
  administrator: false,
  status: EntityStatus.active,
  sessionVersion: 1,
  settings: facilityId == null ? null : UserSettings(facilityId: facilityId),
  privileges: [
    if (customerPaymentsRead)
      Privilege(
        systemObject: SystemObject.customerPayments,
        rawValue: paymentRights,
      ),
    if (pos) const Privilege(systemObject: SystemObject.pos, rawValue: 2),
    if (editor)
      const Privilege(systemObject: SystemObject.paymentsEditor, rawValue: 2),
    if (fiscalDocumentsRights > 0)
      Privilege(
        systemObject: SystemObject.fiscalDocuments,
        rawValue: fiscalDocumentsRights,
      ),
    if (verificationRights > 0)
      Privilege(
        systemObject: SystemObject.paymentsVerification,
        rawValue: verificationRights,
      ),
  ],
);

PaymentApplication _app(
  int id,
  int saleId,
  String amount, {
  bool reversed = false,
  int? applierId,
}) => PaymentApplication(
  id: id,
  saleId: saleId,
  amount: amount,
  change: '0.00',
  applierId: applierId,
  date: DateTime(2026, 8, 6, 10),
  reversed: reversed,
);

/// Spec 054 US2, FR-003, FR-013–FR-015: the read-only payment screen.
void main() {
  late PaymentsMocks mocks;
  late AppLocalizations l10n;

  setUpAll(() async {
    l10n = await AppLocalizations.delegate.load(const Locale('es'));
  });

  setUp(() {
    mocks = PaymentsMocks();
    when(
      () => mocks.payments.listApplications(
        customerPaymentId: any(named: 'customerPaymentId'),
      ),
    ).thenAnswer((_) async => const []);
  });

  void stubGet(CustomerPayment payment) => when(
    () => mocks.payments.get(customerPaymentId: payment.customerPaymentId),
  ).thenAnswer((_) async => payment);

  void stubApps(List<PaymentApplication> apps) => when(
    () => mocks.payments.listApplications(customerPaymentId: 501),
  ).thenAnswer((_) async => apps);

  Future<GoRouter> pumpDetail(
    WidgetTester tester, {
    User? user,
    String location = '/sales/payments/501',
    int? paymentId = 501,
    Map<int, String?> orderTargets = const {},
    List<Override> extraOverrides = const [],
    Size size = const Size(1400, 1400),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // A test may show several payments: let the previous one go first.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        authProvider.overrideWith(
          () => _FixedAuthNotifier(
            AuthState.authenticated(token: 't', user: user ?? _user()),
          ),
        ),
        customerPaymentRepositoryProvider.overrideWithValue(mocks.payments),
        customerRepositoryProvider.overrideWithValue(mocks.customers),
        paymentMethodOptionRepositoryProvider.overrideWithValue(mocks.options),
        facilityDisplayNameProvider.overrideWith(
          (ref, id) async => 'Sucursal Centro',
        ),
        employeeDisplayNameProvider.overrideWith(
          (ref, id) async => 'Luis Reyes',
        ),
        orderLinkTargetProvider.overrideWith(
          (ref, saleId) async => orderTargets[saleId],
        ),
        ...extraOverrides,
      ],
    );
    addTearDown(container.dispose);

    final router = GoRouter(
      initialLocation: location,
      routes: [
        GoRoute(
          path: '/sales/payments',
          builder: (_, _) => const Scaffold(body: Text('payments-list')),
        ),
        GoRoute(
          path: '/sales/payments/:paymentId',
          builder: (context, state) => PaymentDetailScreen(
            paymentId: int.tryParse(state.pathParameters['paymentId']!),
          ),
        ),
        GoRoute(
          path: '/sales/orders/:id',
          builder: (_, s) =>
              Scaffold(body: Text('order-${s.pathParameters['id']}')),
        ),
        GoRoute(
          path: '/sales/cash-sessions/:id',
          builder: (_, s) =>
              Scaffold(body: Text('session-${s.pathParameters['id']}')),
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
    await tester.pumpAndSettle();
    return router;
  }

  Finder inKey(String key, Finder matching) =>
      find.descendant(of: find.byKey(Key(key)), matching: matching);

  group('header and summary', () {
    testWidgets('shows "Pago N", the verified chip and the three amounts, '
        'Aplicado excluding reversed applications', (tester) async {
      stubGet(
        testPayment(verifierId: 5, unapplied: '200.00', amount: '500.00'),
      );
      stubApps([
        _app(1, 10, '200.00'),
        _app(2, 11, '100.00'),
        _app(3, 12, '999.00', reversed: true),
      ]);

      await pumpDetail(tester);

      expect(find.text(l10n.paymentViewTitle), findsOneWidget);
      expect(find.text('Pago 501'), findsOneWidget);
      expect(find.byKey(const Key('payment_chip_verified')), findsOneWidget);
      expect(
        inKey('payment_summary_amount', find.text(r'$500.00 MXN')),
        findsOneWidget,
      );
      expect(
        inKey('payment_summary_applied', find.text(r'$300.00 MXN')),
        findsOneWidget,
      );
      expect(
        inKey('payment_summary_unapplied', find.text(r'$200.00 MXN')),
        findsOneWidget,
      );
    });

    testWidgets('an unverified payment shows the unverified chip', (
      tester,
    ) async {
      stubGet(testPayment(verifierId: null));

      await pumpDetail(tester);

      expect(find.byKey(const Key('payment_chip_unverified')), findsOneWidget);
    });
  });

  group('customer name (spec 055 FR-007)', () {
    testWidgets('shows the name that came with the payment, with no lookup', (
      tester,
    ) async {
      stubGet(testPayment(customerName: 'Ana López'));

      await pumpDetail(tester);

      expect(find.text('Ana López'), findsOneWidget);
      verifyNever(
        () => mocks.customers.get(customerId: any(named: 'customerId')),
      );
    });

    testWidgets('looks the customer up when the payment has no name', (
      tester,
    ) async {
      stubGet(testPayment());

      await pumpDetail(tester);

      expect(find.text('Aceros del Bajío'), findsOneWidget);
      verify(() => mocks.customers.get(customerId: 7)).called(1);
    });
  });

  group('fields', () {
    testWidgets('shows every field with resolved names', (tester) async {
      when(() => mocks.options.get(paymentMethodOptionId: 3)).thenAnswer(
        (_) async => const PaymentMethodOption(
          paymentMethodOptionId: 3,
          facilityId: 9,
          facilityName: 'Main Store',
          name: '3 MSI',
          numberOfPayments: 3,
          displayOnTicket: true,
          paymentMethod: 4,
          status: EntityStatus.active,
        ),
      );
      stubGet(
        testPayment(
          methodCode: 4,
          paymentOptionId: 3,
          reference: 'REF-99',
          verifierId: 5,
        ).copyWith(cashSessionId: 77),
      );

      await pumpDetail(tester);

      expect(find.text('Aceros del Bajío'), findsOneWidget);
      expect(find.text('2026-08-05 09:30'), findsOneWidget);
      expect(find.text('3 MSI'), findsOneWidget);
      expect(find.text('REF-99'), findsOneWidget);
      expect(find.text(l10n.paymentTypeImmediate), findsOneWidget);
      expect(find.text('Sucursal Centro'), findsOneWidget);
      expect(find.text('Luis Reyes'), findsOneWidget);
      expect(find.text('#77'), findsOneWidget);
    });

    testWidgets('empty fields show "—": no option, reference, cash session or '
        'verifier', (tester) async {
      stubGet(testPayment());

      await pumpDetail(tester);

      // Option, reference, cash session and verifier.
      expect(find.text('—'), findsNWidgets(4));
    });

    testWidgets('a rejected payment shows its last rejection: when, who and '
        'why (mbe-api#310)', (tester) async {
      stubGet(
        testPayment().copyWith(
          lastRejection: PaymentRejection(
            reason: 'Sin comprobante',
            rejectedById: 5,
            rejectedAt: DateTime(2026, 11, 14, 9, 30),
          ),
        ),
      );

      await pumpDetail(tester);

      expect(find.text(l10n.paymentFieldLastRejection), findsOneWidget);
      expect(find.text('2026-11-14 09:30 · Luis Reyes'), findsOneWidget);
      expect(find.text('Sin comprobante'), findsOneWidget);
    });

    testWidgets('a payment never rejected has no last-rejection field', (
      tester,
    ) async {
      stubGet(testPayment());

      await pumpDetail(tester);

      expect(find.text(l10n.paymentFieldLastRejection), findsNothing);
    });

    testWidgets('an option or employee that cannot be resolved falls back to '
        'its number', (tester) async {
      // `mocks.options.get` throws for the unstubbed option.
      stubGet(testPayment(paymentOptionId: 3));

      await pumpDetail(tester);

      expect(find.text('Forma de pago #3'), findsOneWidget);
    });
  });

  group('cash-session link', () {
    testWidgets('is a link with POS read and opens the session', (
      tester,
    ) async {
      stubGet(testPayment().copyWith(cashSessionId: 77));

      final router = await pumpDetail(tester, user: _user(pos: true));
      await tester.tap(find.byKey(const Key('payment_cash_session_link')));
      await tester.pumpAndSettle();

      expect(router.state.uri.path, '/sales/cash-sessions/77');
    });

    testWidgets('is plain text without POS read', (tester) async {
      stubGet(testPayment().copyWith(cashSessionId: 77));

      await pumpDetail(tester, user: _user(pos: false));

      expect(find.byKey(const Key('payment_cash_session_link')), findsNothing);
      expect(find.text('#77'), findsOneWidget);
    });
  });

  group('applications', () {
    testWidgets('reversed ones are muted and carry the "Revertida" chip, live '
        'ones do not', (tester) async {
      stubGet(testPayment());
      stubApps([_app(1, 10, '200.00'), _app(3, 12, '999.00', reversed: true)]);

      await pumpDetail(tester);

      expect(find.byKey(const Key('payment_chip_reversed')), findsOneWidget);
      final disabled = Theme.of(
        tester.element(find.byKey(const Key('payment_applications_table'))),
      ).disabledColor;
      expect(
        tester.widget<Text>(find.text(r'$999.00 MXN')).style?.color,
        disabled,
      );
      expect(
        tester
            .widget<Text>(
              inKey('payment_applications_table', find.text(r'$200.00 MXN')),
            )
            .style
            ?.color,
        isNot(disabled),
      );
    });

    testWidgets('the "Revertida" chip is never cut (#475)', (tester) async {
      stubGet(testPayment());
      stubApps([_app(1, 10, '200.00'), _app(3, 12, '999.00', reversed: true)]);

      await pumpDetail(tester);

      final chip = find.byKey(const Key('payment_chip_reversed'));
      // A column narrower than the chip squeezes it, and the cell clips the
      // label; the column is as wide as the chip, so it keeps its full width.
      final context = tester.element(chip);
      final fullWidth = StatusChip.widthFor(context, [
        AppLocalizations.of(context)!.paymentApplicationReversed,
      ]);
      // widthFor rounds the measured width up to a whole pixel.
      expect(tester.getSize(chip).width, greaterThan(fullWidth - 1));
    });

    testWidgets('an empty list shows the "not applied" message', (
      tester,
    ) async {
      stubGet(testPayment(unapplied: '1250.00'));

      await pumpDetail(tester);

      expect(
        find.byKey(const Key('payment_applications_empty')),
        findsOneWidget,
      );
      expect(find.text(l10n.paymentApplicationsEmpty), findsOneWidget);
      expect(
        inKey('payment_summary_applied', find.text(r'$0.00 MXN')),
        findsOneWidget,
      );
    });

    testWidgets('order numbers are links only where a route is available, '
        'plain "#id" otherwise', (tester) async {
      stubGet(testPayment());
      stubApps([_app(1, 10, '200.00'), _app(2, 11, '100.00')]);

      final router = await pumpDetail(
        tester,
        orderTargets: {10: '/sales/orders/10'},
      );

      expect(find.byKey(const Key('payment_order_link_10')), findsOneWidget);
      expect(find.byKey(const Key('payment_order_link_11')), findsNothing);
      expect(find.text('#11'), findsOneWidget);

      await tester.tap(find.byKey(const Key('payment_order_link_10')));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/sales/orders/10');
    });

    testWidgets('the applier shows by name, or "—" when unknown', (
      tester,
    ) async {
      stubGet(testPayment());
      stubApps([_app(1, 10, '200.00', applierId: 5), _app(2, 11, '100.00')]);

      await pumpDetail(tester);

      expect(find.text('Luis Reyes'), findsOneWidget);
      // Option, reference, cash session, verifier and the second applier.
      expect(find.text('—'), findsWidgets);
    });

    testWidgets('a failure shows an inline error with retry while the '
        'payment\'s fields stay visible', (tester) async {
      stubGet(testPayment(reference: 'REF-99'));
      when(
        () => mocks.payments.listApplications(customerPaymentId: 501),
      ).thenThrow(const AppError.server());

      await pumpDetail(tester);

      expect(find.text('Pago 501'), findsOneWidget);
      expect(find.text('REF-99'), findsOneWidget);
      expect(find.text(l10n.retryButton), findsOneWidget);
      // The total is unknown, not a wrong figure.
      expect(inKey('payment_summary_applied', find.text('—')), findsOneWidget);

      stubApps(const []);
      await tester.tap(find.text(l10n.retryButton));
      await tester.pumpAndSettle();

      expect(find.text(l10n.retryButton), findsNothing);
      expect(
        find.byKey(const Key('payment_applications_empty')),
        findsOneWidget,
      );
      expect(find.text('REF-99'), findsOneWidget);
    });
  });

  group('not found and failure', () {
    testWidgets('a 404 shows the not-found state', (tester) async {
      when(
        () => mocks.payments.get(customerPaymentId: 501),
      ).thenThrow(const AppError.notFound());

      await pumpDetail(tester);

      expect(find.byKey(const Key('payment_not_found')), findsOneWidget);
      expect(find.text(l10n.paymentBackToList), findsOneWidget);
      // spec 055 FR-015: a refusal is not a failure, so there is nothing to
      // retry.
      expect(find.byKey(const Key('list_state_retry_button')), findsNothing);
      expect(find.text(l10n.paymentNotFound(501)), findsOneWidget);
    });

    testWidgets('"Volver a Pagos" returns to the list', (tester) async {
      when(
        () => mocks.payments.get(customerPaymentId: 501),
      ).thenThrow(const AppError.notFound());

      final router = await pumpDetail(tester);
      await tester.tap(find.text(l10n.paymentBackToList));
      await tester.pumpAndSettle();

      expect(router.state.uri.path, '/sales/payments');
    });

    testWidgets('a non-numeric id shows not-found without any request', (
      tester,
    ) async {
      await pumpDetail(
        tester,
        location: '/sales/payments/abc',
        paymentId: null,
      );

      expect(find.byKey(const Key('payment_not_found')), findsOneWidget);
      verifyZeroInteractions(mocks.payments);
    });

    testWidgets('another facility\'s payment is not found without Payments '
        'Editor read, and its applications are never requested', (
      tester,
    ) async {
      stubGet(testPayment().copyWith(facilityId: 4));

      await pumpDetail(tester, user: _user(facilityId: 9));

      expect(find.byKey(const Key('payment_not_found')), findsOneWidget);
      expect(find.text('Pago 501'), findsNothing);
      verifyNever(
        () => mocks.payments.listApplications(
          customerPaymentId: any(named: 'customerPaymentId'),
        ),
      );
    });

    testWidgets('a user with no facility is refused the same way', (
      tester,
    ) async {
      stubGet(testPayment());

      await pumpDetail(tester, user: _user(facilityId: null));

      expect(find.byKey(const Key('payment_not_found')), findsOneWidget);
    });

    testWidgets('a Payments Editor reader may open another facility\'s '
        'payment', (tester) async {
      stubGet(testPayment().copyWith(facilityId: 4));

      await pumpDetail(tester, user: _user(facilityId: 9, editor: true));

      expect(find.byKey(const Key('payment_not_found')), findsNothing);
      expect(find.text('Pago 501'), findsOneWidget);
    });

    testWidgets('a generic load failure shows the retry view, and retry '
        'loads the payment', (tester) async {
      when(
        () => mocks.payments.get(customerPaymentId: 501),
      ).thenThrow(const AppError.server());

      await pumpDetail(tester);

      expect(find.text(l10n.retryButton), findsOneWidget);
      expect(find.byKey(const Key('payment_not_found')), findsNothing);

      stubGet(testPayment());
      await tester.tap(find.text(l10n.retryButton));
      await tester.pumpAndSettle();

      expect(find.text('Pago 501'), findsOneWidget);
    });
  });

  group('read-only (FR-003)', () {
    testWidgets('has no verify, reject, reverse or edit control', (
      tester,
    ) async {
      stubGet(testPayment(verifierId: 5));
      stubApps([_app(1, 10, '200.00'), _app(2, 11, '5.00', reversed: true)]);

      await pumpDetail(
        tester,
        user: _user(pos: true, editor: true),
        orderTargets: {10: '/sales/orders/10'},
      );

      final appBar = tester.widget<AppBar>(find.byType(AppBar));
      expect(appBar.actions ?? const [], isEmpty);
      // The back arrow (#392) is navigation, not an action.
      final backArrow = find.descendant(
        of: find.byKey(const Key('record_back_button')),
        matching: find.byWidgetPredicate((w) => w is IconButton),
        matchRoot: true,
      );
      final appBarButtons = find.descendant(
        of: find.byType(AppBar),
        matching: find.byWidgetPredicate(
          (w) =>
              w is ElevatedButton ||
              w is FilledButton ||
              w is IconButton ||
              w is TextButton,
        ),
      );
      expect(
        appBarButtons.evaluate().toSet().difference(
          backArrow.evaluate().toSet(),
        ),
        isEmpty,
      );
      final action = RegExp('verif|rechaz|revert|editar', caseSensitive: false);
      final buttons = find.byWidgetPredicate(
        (w) =>
            w is ElevatedButton ||
            w is FilledButton ||
            w is OutlinedButton ||
            w is TextButton ||
            w is IconButton,
      );
      for (final button in buttons.evaluate()) {
        final texts = find.descendant(
          of: find.byWidget(button.widget),
          matching: find.byType(Text),
        );
        for (final t in texts.evaluate()) {
          expect(action.hasMatch((t.widget as Text).data ?? ''), isFalse);
        }
      }
      expect(find.byIcon(Icons.edit_outlined), findsNothing);
      expect(find.byType(Checkbox), findsNothing);
    });
  });

  group('layout (FR-019)', () {
    PaymentApplication app(int id, String amount, {bool reversed = false}) =>
        PaymentApplication(
          id: id,
          saleId: 5000 + id,
          amount: amount,
          change: '0.00',
          applierId: 4,
          date: DateTime(2026, 8, 5, 10),
          reversed: reversed,
        );

    for (final (name, size) in [
      ('Expanded', const Size(1280, 900)),
      ('phone', const Size(400, 800)),
    ]) {
      testWidgets('$name width: pumps with no overflow, applications '
          'included', (tester) async {
        stubGet(testPayment(paymentOptionId: 3, reference: 'SPEI 0123456789'));
        stubApps([app(1, '1000.00'), app(2, '250.50', reversed: true)]);
        await pumpDetail(tester);
        tester.view.physicalSize = size;
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(
          find.byKey(const Key('payment_applications_table')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('payment_summary_applied')),
          findsOneWidget,
        );
      });
    }

    // Wider than the field grid's max content width, where a centred grid
    // or a card margin would push the bands off the header's left edge.
    testWidgets('header, fields and applications share one left edge', (
      tester,
    ) async {
      stubGet(testPayment());
      stubApps([app(1, '1000.00')]);
      await pumpDetail(tester);
      tester.view.physicalSize = const Size(2000, 1000);
      await tester.pumpAndSettle();

      final left = tester
          .getTopLeft(find.byKey(const Key('payment_summary_amount')))
          .dx;
      expect(tester.getTopLeft(find.text('Aceros del Bajío')).dx, left);
      expect(
        tester
            .getTopLeft(find.byKey(const Key('payment_applications_table')))
            .dx,
        left,
      );
    });
  });
  group('ticket (spec 055 FR-001, FR-003, FR-005, FR-006)', () {
    late FakeDocumentSource source;
    late FakeDocumentOutput output;

    setUp(() {
      source = FakeDocumentSource();
      output = FakeDocumentOutput();
    });

    List<Override> documents() => [
      documentSourceProvider.overrideWithValue(source),
      documentOutputProvider.overrideWithValue(output),
    ];

    const button = Key('payment_view_ticket_button');

    testWidgets('a credit payment and an advance offer it', (tester) async {
      for (final type in [
        PaymentType.creditPayment,
        PaymentType.paymentInAdvance,
      ]) {
        stubGet(testPayment(type: type));
        await pumpDetail(tester, extraOverrides: documents());
        expect(find.byKey(button), findsOneWidget, reason: type.name);
      }
    });

    testWidgets('every other type has no ticket button', (tester) async {
      for (final type in [
        PaymentType.na,
        PaymentType.immediate,
        PaymentType.creditNote,
        PaymentType.expense,
      ]) {
        stubGet(testPayment(type: type));
        await pumpDetail(tester, extraOverrides: documents());
        expect(find.byKey(button), findsNothing, reason: type.name);
      }
    });

    testWidgets('it is absent without Customer Payments read', (tester) async {
      stubGet(testPayment(type: PaymentType.creditPayment));

      await pumpDetail(
        tester,
        user: _user(customerPaymentsRead: false, editor: true),
        extraOverrides: documents(),
      );

      expect(find.byKey(button), findsNothing);
    });

    testWidgets('pressing it opens the preview for that payment', (
      tester,
    ) async {
      stubGet(testPayment(type: PaymentType.creditPayment));
      await pumpDetail(tester, extraOverrides: documents());

      await tester.ensureVisible(find.byKey(button));
      await tester.tap(find.byKey(button));
      await tester.pumpAndSettle();

      expect(find.byType(DocumentPreviewDialog), findsOneWidget);
      expect(source.fetched, hasLength(1));
      expect(source.fetched.single.kind, DocumentKind.customerPaymentTicket);
      expect(source.fetched.single.recordId, 501);
      expect(source.fetched.single.title, 'Ticket de pago · #501');
    });

    testWidgets('a refusal shows the server\'s message and prints nothing', (
      tester,
    ) async {
      source.handler = (_) => Future.error(
        const AppError.server(
          statusCode: 409,
          message: 'A IMMEDIATE payment has no ticket',
        ),
      );
      stubGet(testPayment(type: PaymentType.creditPayment));
      await pumpDetail(tester, extraOverrides: documents());

      await tester.ensureVisible(find.byKey(button));
      await tester.tap(find.byKey(button));
      await tester.pumpAndSettle();

      expect(find.byType(DocumentPreviewDialog), findsOneWidget);
      expect(find.text('A IMMEDIATE payment has no ticket'), findsOneWidget);
      expect(output.printed, isEmpty);
      expect(output.rastered, isEmpty);
    });
  });

  group('payments editor (spec 059)', () {
    const create = 1;
    const read = 2;
    const update = 4;
    const applyButton = Key('payment_apply_button');

    void stubReverse() => when(
      () => mocks.payments.reverseApplication(
        customerPaymentId: any(named: 'customerPaymentId'),
        applicationId: any(named: 'applicationId'),
        reason: any(named: 'reason'),
      ),
    ).thenAnswer((_) async {});

    group('"Aplicar a pedido" (FR-005)', () {
      testWidgets('is offered with money left, in the user\'s facility, '
          'to a user who can create', (tester) async {
        stubGet(testPayment(unapplied: '200.00'));

        await pumpDetail(tester, user: _user(paymentRights: read | create));

        expect(find.byKey(applyButton), findsOneWidget);
      });

      testWidgets('is hidden when nothing, or only a cent, is left', (
        tester,
      ) async {
        for (final left in ['0.00', '0.01']) {
          stubGet(testPayment(unapplied: left));

          await pumpDetail(tester, user: _user(paymentRights: read | create));

          expect(find.byKey(applyButton), findsNothing, reason: left);
        }
      });

      testWidgets('is offered on another facility\'s payment to a Payments '
          'Editor reader (mbe-api#308)', (tester) async {
        stubGet(testPayment(unapplied: '200.00').copyWith(facilityId: 3));

        await pumpDetail(
          tester,
          user: _user(paymentRights: read | create, editor: true),
        );

        expect(find.text('Pago 501'), findsOneWidget);
        expect(find.byKey(applyButton), findsOneWidget);
      });

      testWidgets('is hidden without Customer Payments create', (tester) async {
        stubGet(testPayment(unapplied: '200.00'));

        await pumpDetail(tester, user: _user(paymentRights: read | update));

        expect(find.byKey(applyButton), findsNothing);
      });

      testWidgets('opens the apply dialog', (tester) async {
        stubGet(testPayment(unapplied: '200.00'));
        when(
          () => mocks.payments.listOutstandingOrders(
            customerId: any(named: 'customerId'),
            facilityId: any(named: 'facilityId'),
            search: any(named: 'search'),
            skip: any(named: 'skip'),
            limit: any(named: 'limit'),
          ),
        ).thenAnswer(
          (_) async => const OutstandingOrderPage(items: [], total: 0),
        );

        await pumpDetail(tester, user: _user(paymentRights: read | create));
        await tester.tap(find.byKey(applyButton));
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('apply_payment_dialog')), findsOneWidget);
      });
    });

    group('reverse (FR-001)', () {
      testWidgets('is offered on live applications only, to a user who can '
          'update', (tester) async {
        stubGet(testPayment());
        stubApps([
          _app(1, 10, '200.00'),
          _app(2, 11, '100.00', reversed: true),
        ]);

        await pumpDetail(tester, user: _user(paymentRights: read | update));

        expect(
          find.byKey(const Key('payment_application_reverse_1')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('payment_application_reverse_2')),
          findsNothing,
        );
      });

      testWidgets('is absent, with no empty column, without Customer Payments '
          'update', (tester) async {
        stubGet(testPayment());
        stubApps([_app(1, 10, '200.00')]);

        await pumpDetail(tester, user: _user(paymentRights: read | create));

        expect(
          find.byKey(const Key('payment_application_reverse_1')),
          findsNothing,
        );
        expect(find.byIcon(Icons.undo), findsNothing);
      });

      testWidgets('asks for a reason that names the amount and the order, '
          'reverses with it and reloads the payment', (tester) async {
        stubGet(testPayment(unapplied: '0.00'));
        stubApps([_app(1, 10, '200.00')]);
        stubReverse();

        await pumpDetail(tester, user: _user(paymentRights: read | update));
        await tester.tap(
          find.byKey(const Key('payment_application_reverse_1')),
        );
        await tester.pumpAndSettle();

        expect(
          find.text(r'$200.00 MXN aplicados al pedido #10.'),
          findsOneWidget,
        );

        await tester.enterText(
          find.byKey(const Key('reversal_reason_field')),
          'Aplicado al pedido equivocado',
        );
        await tester.pump();
        await tester.tap(find.byKey(const Key('reversal_reason_confirm')));
        await tester.pumpAndSettle();

        verify(
          () => mocks.payments.reverseApplication(
            customerPaymentId: 501,
            applicationId: 1,
            reason: 'Aplicado al pedido equivocado',
          ),
        ).called(1);
        expect(find.byKey(const Key('reversal_reason_dialog')), findsNothing);
        expect(find.text('Aplicación revertida'), findsOneWidget);
        // The payment and its applications were read again.
        verify(
          () => mocks.payments.get(customerPaymentId: 501),
        ).called(greaterThanOrEqualTo(1));
        verify(
          () => mocks.payments.listApplications(customerPaymentId: 501),
        ).called(greaterThanOrEqualTo(1));
      });

      testWidgets('a refusal stays in the dialog and the payment is reloaded', (
        tester,
      ) async {
        stubGet(testPayment());
        stubApps([_app(1, 10, '200.00')]);
        when(
          () => mocks.payments.reverseApplication(
            customerPaymentId: any(named: 'customerPaymentId'),
            applicationId: any(named: 'applicationId'),
            reason: any(named: 'reason'),
          ),
        ).thenThrow(const AppError.server());

        await pumpDetail(tester, user: _user(paymentRights: read | update));
        await tester.tap(
          find.byKey(const Key('payment_application_reverse_1')),
        );
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const Key('reversal_reason_field')),
          'Motivo',
        );
        await tester.pump();
        await tester.tap(find.byKey(const Key('reversal_reason_confirm')));
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('reversal_reason_dialog')), findsOneWidget);
        expect(find.text('Aplicación revertida'), findsNothing);
        // Reloaded: a refusal means the screen was out of date.
        verify(
          () => mocks.payments.get(customerPaymentId: 501),
        ).called(greaterThanOrEqualTo(1));
      });

      testWidgets('an already-reversed refusal closes the dialog and says so '
          '(#425)', (tester) async {
        stubGet(testPayment());
        stubApps([_app(1, 10, '200.00')]);
        when(
          () => mocks.payments.reverseApplication(
            customerPaymentId: any(named: 'customerPaymentId'),
            applicationId: any(named: 'applicationId'),
            reason: any(named: 'reason'),
          ),
        ).thenThrow(
          AppError.validation(
            [],
            'SERVER TEXT',
            ApiProblem(
              codeName: 'payment_period.application_reversed',
              code: api.ErrorCode.paymentPeriodApplicationReversed,
              detail: 'SERVER TEXT',
            ),
          ),
        );

        await pumpDetail(tester, user: _user(paymentRights: read | update));
        await tester.tap(
          find.byKey(const Key('payment_application_reverse_1')),
        );
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const Key('reversal_reason_field')),
          'Motivo',
        );
        await tester.pump();
        await tester.tap(find.byKey(const Key('reversal_reason_confirm')));
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('reversal_reason_dialog')), findsNothing);
        expect(
          find.text('Esta aplicación ya estaba revertida.'),
          findsOneWidget,
        );
        expect(find.text('SERVER TEXT'), findsNothing);
      });
    });

    testWidgets('a freshly recorded credit payment or advance offers its '
        'ticket (FR-014)', (tester) async {
      for (final type in [
        PaymentType.creditPayment,
        PaymentType.paymentInAdvance,
      ]) {
        stubGet(testPayment(type: type, unapplied: '200.00'));

        await pumpDetail(tester, user: _user(paymentRights: read | create));

        expect(
          find.byKey(const Key('payment_view_ticket_button')),
          findsOneWidget,
          reason: type.name,
        );
      }
    });
  });

  group('verify and reject (spec 060 FR-013)', () {
    const verifyRights = 2 | 4; // read + update

    testWidgets('both buttons show on an unverified payment, to a user with '
        'Payments Verification update', (tester) async {
      stubGet(testPayment(verifierId: null));
      await pumpDetail(tester, user: _user(verificationRights: verifyRights));

      expect(find.byKey(const Key('payment_verify_button')), findsOneWidget);
      expect(find.byKey(const Key('payment_reject_button')), findsOneWidget);
    });

    testWidgets('neither shows on a verified payment', (tester) async {
      stubGet(testPayment(verifierId: 5));
      await pumpDetail(tester, user: _user(verificationRights: verifyRights));

      expect(find.byKey(const Key('payment_verify_button')), findsNothing);
      expect(find.byKey(const Key('payment_reject_button')), findsNothing);
    });

    testWidgets('neither shows with read only', (tester) async {
      stubGet(testPayment(verifierId: null));
      await pumpDetail(tester, user: _user(verificationRights: 2));

      expect(find.byKey(const Key('payment_verify_button')), findsNothing);
      expect(find.byKey(const Key('payment_reject_button')), findsNothing);
    });

    testWidgets('neither shows without any Payments Verification right, '
        'whatever the Customer Payments rights', (tester) async {
      stubGet(testPayment(verifierId: null));
      await pumpDetail(tester, user: _user(paymentRights: 2 | 4, editor: true));

      expect(find.byKey(const Key('payment_verify_button')), findsNothing);
      expect(find.byKey(const Key('payment_reject_button')), findsNothing);
    });

    testWidgets('verifying reloads the view as verified, by name, and the '
        'buttons go', (tester) async {
      var verified = false;
      when(
        () => mocks.payments.get(customerPaymentId: 501),
      ).thenAnswer((_) async => testPayment(verifierId: verified ? 5 : null));
      when(() => mocks.payments.verify(customerPaymentId: 501)).thenAnswer((
        _,
      ) async {
        verified = true;
        return testPayment(verifierId: 5);
      });
      await pumpDetail(tester, user: _user(verificationRights: verifyRights));
      expect(find.text('Sin verificar'), findsOneWidget);

      await tester.tap(find.byKey(const Key('payment_verify_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('verify_payment_confirm')));
      await tester.pumpAndSettle();

      verify(() => mocks.payments.verify(customerPaymentId: 501)).called(1);
      expect(find.text('Verificado'), findsOneWidget);
      expect(find.text('Luis Reyes'), findsOneWidget);
      expect(find.byKey(const Key('payment_verify_button')), findsNothing);
      expect(find.byKey(const Key('payment_reject_button')), findsNothing);
      expect(find.text('Pago 501 verificado.'), findsOneWidget);
    });

    testWidgets('rejecting sends the trimmed reason and the payment stays '
        'unverified, buttons included', (tester) async {
      stubGet(testPayment(verifierId: null));
      when(
        () => mocks.payments.reject(
          customerPaymentId: 501,
          reason: any(named: 'reason'),
        ),
      ).thenAnswer((_) async => testPayment(verifierId: null));
      await pumpDetail(tester, user: _user(verificationRights: verifyRights));

      await tester.tap(find.byKey(const Key('payment_reject_button')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('reject_reason_field')),
        '  No aparece  ',
      );
      await tester.pump();
      await tester.tap(find.byKey(const Key('reject_payment_confirm')));
      await tester.pumpAndSettle();

      verify(
        () =>
            mocks.payments.reject(customerPaymentId: 501, reason: 'No aparece'),
      ).called(1);
      expect(find.text('Sin verificar'), findsOneWidget);
      expect(find.byKey(const Key('payment_verify_button')), findsOneWidget);
      expect(find.byKey(const Key('payment_reject_button')), findsOneWidget);
      expect(
        find.textContaining('sigue sin verificar y seguirá en la lista'),
        findsOneWidget,
      );
    });

    testWidgets('on a phone the buttons wrap with their full labels, with no '
        'overflow', (tester) async {
      stubGet(testPayment(verifierId: null));
      await pumpDetail(
        tester,
        user: _user(verificationRights: verifyRights),
        size: const Size(420, 900),
      );

      expect(find.text('Verificar'), findsOneWidget);
      expect(find.text('Rechazar'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('"Emitir complemento de pago" (spec 074 C34, FR-001, FR-017)', () {
    const issue = Key('payment_issue_receipt_button');

    testWidgets('is offered with Create on fiscal documents, in every payment '
        'state', (tester) async {
      for (final payment in [
        testPayment(verifierId: 3),
        testPayment(verifierId: null),
        testPayment(unapplied: '300.00'),
      ]) {
        stubGet(payment);
        await pumpDetail(tester, user: _user(fiscalDocumentsRights: 3));

        expect(find.byKey(issue), findsOneWidget);
        expect(find.text(l10n.paymentIssueReceiptAction), findsOneWidget);
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('is absent with Update only, and with no fiscal documents '
        'right', (tester) async {
      stubGet(testPayment());
      await pumpDetail(tester, user: _user(fiscalDocumentsRights: 2));
      expect(find.byKey(issue), findsNothing);
    });

    testWidgets('is absent without any fiscal documents right', (tester) async {
      stubGet(testPayment());
      await pumpDetail(tester);
      expect(find.byKey(issue), findsNothing);
    });

    testWidgets('sits beside "Aplicar" without disturbing it', (tester) async {
      stubGet(testPayment(unapplied: '300.00'));
      await pumpDetail(
        tester,
        user: _user(fiscalDocumentsRights: 3, paymentRights: 3),
      );

      expect(find.byKey(const Key('payment_apply_button')), findsOneWidget);
      expect(find.byKey(issue), findsOneWidget);
    });

    testWidgets('opens the create dialog for this payment', (tester) async {
      stubGet(testPayment(customerName: 'Aceros del Bajío'));
      await pumpDetail(
        tester,
        user: _user(fiscalDocumentsRights: 3),
        extraOverrides: [
          fiscalDocumentRepositoryProvider.overrideWithValue(
            _MockFiscalDocuments(),
          ),
        ],
      );

      await tester.tap(find.byKey(issue));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('new_invoice_dialog')), findsOneWidget);
      expect(
        tester
            .widget<Text>(find.byKey(const Key('responsive_dialog_title')))
            .data,
        l10n.fiscalDocumentIssueReceiptTitle,
      );
      expect(
        find.byKey(const Key('new_receipt_payment_summary')),
        findsOneWidget,
      );
      expect(find.textContaining('Pago #501'), findsOneWidget);
    });
  });
}
