import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mbe_ui/core/access/privilege.dart';
import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/access/user.dart';
import 'package:mbe_ui/core/domain/entity_status.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/storage/shared_preferences_provider.dart';
import 'package:mbe_ui/features/auth/domain/entities/auth_session.dart';
import 'package:mbe_ui/features/auth/presentation/session/auth_notifier.dart';
import 'package:mbe_ui/features/sales/data/payments_summary_repository_impl.dart';
import 'package:mbe_ui/features/sales/domain/entities/payments_summary.dart';
import 'package:mbe_ui/features/sales/presentation/payments/payments_summary_provider.dart';
import 'package:mbe_ui/features/sales/presentation/payments/payments_summary_strip.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

import '../../../unit/features/sales/fake_payments_summary_repository.dart';
import '../../../unit/features/sales/payments_summary_fixtures.dart';

class _FixedAuthNotifier extends AuthNotifier {
  _FixedAuthNotifier(this._state);
  final AuthState _state;
  @override
  Future<AuthState> build() async => _state;
}

/// Spec 089 US1 (T009, T012): the strip itself, from a faked repository.
void main() {
  late FakePaymentsSummaryRepository repository;
  late AppLocalizations l10n;

  setUpAll(() async {
    l10n = await AppLocalizations.delegate.load(const Locale('es'));
  });
  setUp(() => repository = FakePaymentsSummaryRepository());

  final key = PaymentsSummaryKey(
    start: DateTime(2025, 3, 1),
    end: DateTime(2025, 3, 31),
    facilityId: 51,
  );
  final branchKey = key.copyWith(facilityId: null, by: SummaryBy.facility);

  /// A reader of the payments family (Received payments, 33).
  final reader = User(
    userId: 'u',
    email: 'u@example.com',
    administrator: false,
    status: EntityStatus.active,
    sessionVersion: 1,
    privileges: const [
      Privilege(systemObject: SystemObject.receivedPayments, rawValue: 2),
    ],
  );

  Future<ProviderContainer> pump(
    WidgetTester tester, {
    required PaymentsSummaryKey? summaryKey,
    List<UnappliedFilter> unapplied = const [],
    Size surface = const Size(1400, 1000),
    bool settle = true,
    List<Override> extra = const [],
  }) async {
    tester.view.physicalSize = surface;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        authProvider.overrideWith(
          () => _FixedAuthNotifier(
            AuthState.authenticated(token: 't', user: reader),
          ),
        ),
        paymentsSummaryRepositoryProvider.overrideWithValue(repository),
        ...extra,
      ],
    );
    addTearDown(container.dispose);
    await container.read(authProvider.future);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: const Locale('es', 'MX'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SingleChildScrollView(
              child: PaymentsSummaryStrip(
                summaryKey: summaryKey,
                unapplied: unapplied,
                canOpen: false,
              ),
            ),
          ),
        ),
      ),
    );
    settle ? await tester.pumpAndSettle() : await tester.pump();
    return container;
  }

  Finder byKey(String k) => find.byKey(Key(k));
  String caption(WidgetTester tester) =>
      tester.widget<Text>(byKey('payments_summary_caption')).data!;

  Future<void> next(WidgetTester tester) async {
    await tester.tap(byKey('payments_summary_group_next'));
    await tester.pumpAndSettle();
  }

  group('the figures', () {
    testWidgets('three tiles and the first row of the group, from the fake', (
      tester,
    ) async {
      await pump(tester, summaryKey: key);

      expect(repository.calls, [key]);
      expect(byKey('payments_summary'), findsOneWidget);
      expect(byKey('payments_summary_group'), findsOneWidget);
      for (final k in [
        'payments_kpi_payments',
        'payments_kpi_collected',
        'payments_kpi_refunds_paid_out',
      ]) {
        expect(byKey(k), findsOneWidget, reason: k);
      }
      expect(find.text('414'), findsOneWidget);
      expect(find.text(r'$5,900,709.47'), findsOneWidget);
      expect(find.text(r'$1,200.00'), findsOneWidget);
      expect(find.text(l10n.analyticsMeasurePayments), findsOneWidget);
      expect(find.text(l10n.analyticsMeasureCollected), findsOneWidget);
      expect(find.text(l10n.paymentsKpiRefundsPaidOut), findsOneWidget);
    });

    testWidgets('the group pages the rows in the server\'s order, the zero '
        'row first and as sent', (tester) async {
      await pump(tester, summaryKey: key);

      // Row 0: the zero row, labelled in the app's words, "No aplica".
      expect(find.text(l10n.paymentMethodNa), findsOneWidget);
      expect(find.text(r'$0.00'), findsOneWidget);
      expect(find.byTooltip(l10n.paymentsSummaryRowCount('0')), findsOneWidget);
      expect(byKey('payments_summary_group_position'), findsOneWidget);
      expect(find.text('1 / 4'), findsOneWidget);

      await next(tester);
      expect(find.text(l10n.paymentMethodCash), findsOneWidget);
      expect(find.text(r'$1,969,580.62'), findsOneWidget);
      expect(
        find.byTooltip(l10n.paymentsSummaryRowCount('305')),
        findsOneWidget,
      );

      await next(tester);
      expect(find.text(r'$3,394,472.85'), findsOneWidget);
      await next(tester);
      expect(find.text(r'$536,656.00'), findsOneWidget);
      expect(find.text('4 / 4'), findsOneWidget);
    });

    testWidgets('a method row is labelled by its code, not the server\'s '
        'label', (tester) async {
      repository.result = const PaymentsSummary(
        payments: 1,
        collected: '10.00',
        refundsPaidOut: '0.00',
        rows: [
          SummaryRow(
            value: '1',
            label: 'LABEL DEL SERVIDOR',
            payments: 1,
            collected: '10.00',
          ),
        ],
      );
      await pump(tester, summaryKey: key);

      expect(find.text(l10n.paymentMethodCash), findsOneWidget);
      expect(find.text('LABEL DEL SERVIDOR'), findsNothing);
    });

    testWidgets('by branch the server\'s names label the rows', (tester) async {
      await pump(tester, summaryKey: branchKey);

      expect(repository.calls.single.by, SummaryBy.facility);
      expect(find.text('Sucursal 1'), findsOneWidget);
      await next(tester);
      expect(find.text('Sucursal 2'), findsOneWidget);
      expect(find.text(r'$200.00'), findsOneWidget);
    });

    testWidgets('an empty value reads "Sin valor" and Otros comes last', (
      tester,
    ) async {
      repository.result = const PaymentsSummary(
        payments: 5,
        collected: '70.00',
        refundsPaidOut: '0.00',
        rows: [
          SummaryRow(value: '', label: '', payments: 3, collected: '30.00'),
        ],
        others: SummaryRow(
          value: '',
          label: 'x',
          payments: 2,
          collected: '40.00',
        ),
      );
      await pump(tester, summaryKey: key);

      expect(find.text(l10n.paymentsSummaryNoValue), findsOneWidget);
      expect(find.text('1 / 2'), findsOneWidget);
      await next(tester);
      expect(find.text(l10n.paymentsSummaryOthers), findsOneWidget);
      expect(byKey('payments_summary_row_others'), findsOneWidget);
      expect(find.text(r'$40.00'), findsOneWidget);
    });

    testWidgets('a summary with no rows shows the three tiles and no group', (
      tester,
    ) async {
      repository.result = const PaymentsSummary(
        payments: 0,
        collected: '0.00',
        refundsPaidOut: '0.00',
      );
      await pump(tester, summaryKey: key);

      expect(byKey('payments_summary'), findsOneWidget);
      expect(byKey('payments_summary_group'), findsNothing);
      expect(find.text('0'), findsOneWidget);
    });

    testWidgets('the group pages across more rows than one page', (
      tester,
    ) async {
      repository.branchResult = aBranchSummary(count: 12);
      await pump(tester, summaryKey: branchKey);

      expect(find.text('1 / 12'), findsOneWidget);
      expect(find.text('Sucursal 1'), findsOneWidget);
      for (var i = 0; i < 11; i++) {
        await next(tester);
      }
      expect(find.text('12 / 12'), findsOneWidget);
      expect(find.text('Sucursal 12'), findsOneWidget);
      // The last page has no next.
      expect(
        tester
            .widget<IconButton>(byKey('payments_summary_group_next'))
            .onPressed,
        isNull,
      );
      await tester.tap(byKey('payments_summary_group_previous'));
      await tester.pumpAndSettle();
      expect(find.text('11 / 12'), findsOneWidget);
    });
  });

  group('without a period', () {
    testWidgets('says to choose one and asks for nothing', (tester) async {
      await pump(tester, summaryKey: null);

      expect(byKey('payments_summary_needs_period'), findsOneWidget);
      expect(find.text(l10n.paymentsSummaryNeedsPeriod), findsOneWidget);
      expect(byKey('payments_summary'), findsNothing);
      expect(repository.calls, isEmpty);
    });
  });

  group('a failed summary', () {
    testWidgets('shows the message and Reintentar, which asks again', (
      tester,
    ) async {
      var failing = true;
      repository.handler = (k) async {
        if (failing) throw const AppError.network();
        return aPaymentsSummary();
      };
      await pump(tester, summaryKey: key);

      expect(byKey('payments_summary_failed'), findsOneWidget);
      expect(byKey('payments_summary_retry'), findsOneWidget);
      expect(byKey('payments_summary'), findsNothing);
      expect(repository.calls, hasLength(1));

      failing = false;
      await tester.tap(byKey('payments_summary_retry'));
      await tester.pumpAndSettle();

      expect(repository.calls, hasLength(2));
      expect(byKey('payments_summary_failed'), findsNothing);
      expect(byKey('payments_summary'), findsOneWidget);
    });
  });

  group('the caption', () {
    testWidgets('always says what the figures count', (tester) async {
      await pump(tester, summaryKey: key);

      expect(caption(tester), l10n.paymentsSummaryCaption);
      expect(caption(tester), isNot(contains(l10n.paymentsSummaryBranchOnly)));
    });

    testWidgets('names Verificación when it is active', (tester) async {
      await pump(
        tester,
        summaryKey: key,
        unapplied: [UnappliedFilter.verified],
      );

      expect(
        caption(tester),
        contains(
          l10n.paymentsSummaryNotApplied(l10n.paymentsSummaryFilterVerified),
        ),
      );
    });

    testWidgets('names the search box when it is active', (tester) async {
      await pump(tester, summaryKey: key, unapplied: [UnappliedFilter.search]);

      expect(
        caption(tester),
        contains(
          l10n.paymentsSummaryNotApplied(l10n.paymentsSummaryFilterSearch),
        ),
      );
    });

    testWidgets('names both, joined', (tester) async {
      await pump(tester, summaryKey: key, unapplied: UnappliedFilter.values);

      expect(
        caption(tester),
        contains(
          l10n.paymentsSummaryNotApplied(
            '${l10n.paymentsSummaryFilterVerified}, '
            '${l10n.paymentsSummaryFilterSearch}',
          ),
        ),
      );
    });

    testWidgets('says "Solo tu sucursal." when the server limited the '
        'answer', (tester) async {
      repository.result = aPaymentsSummary(branchOnly: true);
      await pump(tester, summaryKey: key);

      expect(caption(tester), contains(l10n.paymentsSummaryBranchOnly));
      expect(caption(tester), startsWith(l10n.paymentsSummaryCaption));
    });
  });

  group('on a phone', () {
    testWidgets('the figures read as facts, with the first row of the group', (
      tester,
    ) async {
      await pump(tester, summaryKey: key, surface: const Size(390, 844));

      expect(byKey('payments_summary'), findsOneWidget);
      expect(find.text(r'$5,900,709.47'), findsOneWidget);
      expect(find.text(l10n.paymentMethodNa), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
