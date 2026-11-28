import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;
import 'package:mocktail/mocktail.dart';

import 'package:mbe_ui/core/access/user.dart';
import 'package:mbe_ui/core/errors/api_problem.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/features/sales/domain/entities/current_session.dart';
import 'package:mbe_ui/features/sales/domain/entities/expense_voucher.dart';
import 'package:mbe_ui/features/sales/presentation/expense_vouchers/expense_vouchers_list_screen.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

import '../../../../unit/features/sales/expense_vouchers/expense_voucher_fixtures.dart';
import 'expense_vouchers_harness.dart';

/// Spec 081 US1 (T013): the Tickets de gasto list's default view. The route
/// gate is covered in `app_router_test.dart` (T018).
void main() {
  late ExpenseVouchersHarness h;
  late AppLocalizations l10n;

  setUpAll(() async {
    l10n = await AppLocalizations.delegate.load(const Locale('es'));
    registerFallbackValue(ExpenseVoucherStatusFilter.draft);
  });

  setUp(() => h = ExpenseVouchersHarness());

  final reader = ExpenseVouchersHarness.user(voucherRights: 2);
  final creator = ExpenseVouchersHarness.user(voucherRights: 3);
  final admin = ExpenseVouchersHarness.user(administrator: true);

  final rows = [
    aVoucherSummary(
      id: 410,
      creatorName: 'Ana Perez Gonzalez de la Cruz y Asociados',
      lineCount: 3,
      total: '1240.00',
    ),
    aVoucherSummary(
      id: 409,
      state: ExpenseVoucherState.confirmed,
      creatorName: null,
      creatorId: 8,
      facilityId: 3,
      lineCount: 12,
      total: '18903.50',
    ),
    aVoucherSummary(id: 408, state: ExpenseVoucherState.cancelled),
    aVoucherSummary(id: 407, state: ExpenseVoucherState.voided),
  ];

  Future<void> pumpList(
    WidgetTester tester, {
    required User who,
    CurrentSession? session,
    Size surface = const Size(1400, 1000),
  }) => h.pump(tester, who: who, session: session, surface: surface);

  testWidgets('a row per voucher with its columns, names and chips', (
    tester,
  ) async {
    h.serve(rows);
    await pumpList(tester, who: reader);

    for (final header in [
      l10n.expenseVoucherColNumber,
      l10n.expenseVoucherColDate,
      l10n.expenseVoucherColCreator,
      l10n.expenseVoucherColStatus,
      l10n.expenseVoucherColLines,
      l10n.expenseVoucherColTotal,
    ]) {
      expect(find.text(header), findsWidgets, reason: header);
    }
    expect(find.text('410'), findsOneWidget);
    expect(find.text('409'), findsOneWidget);
    // The creator's name, or `#<id>` when the server sent none.
    expect(find.text('#8'), findsOneWidget);
    expect(find.text('Ana Perez'), findsNWidgets(2));
    expect(tester.widget<Text>(key('expense_voucher_lines_409')).data, '12');
    expect(
      tester.widget<Text>(key('expense_voucher_total_409')).data,
      contains('18,903.50'),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('a long creator name is truncated with the full name in a '
      'tooltip; the total never is', (tester) async {
    h.serve(rows);
    await pumpList(tester, who: reader);

    const long = 'Ana Perez Gonzalez de la Cruz y Asociados';
    expect(
      tester.widget<Text>(find.text(long)).overflow,
      TextOverflow.ellipsis,
    );
    expect(
      find.byWidgetPredicate((w) => w is Tooltip && w.message == long),
      findsOneWidget,
    );
    final total = tester.widget<Text>(key('expense_voucher_total_410'));
    expect(total.overflow, isNull);
    expect(total.softWrap, isFalse);
  });

  testWidgets('Sucursal is shown to an administrator', (tester) async {
    h.serve(rows);
    await pumpList(tester, who: admin);

    expect(find.text(l10n.expenseVoucherColFacility), findsOneWidget);
    expect(find.text('Sucursal 3'), findsOneWidget);
  });

  testWidgets('Sucursal is absent for anyone else', (tester) async {
    h.serve(rows);
    await pumpList(tester, who: creator);

    expect(find.text(l10n.expenseVoucherColFacility), findsNothing);
    expect(find.text('Sucursal 3'), findsNothing);
  });

  testWidgets('the four states show distinct chips', (tester) async {
    h.serve(rows);
    await pumpList(tester, who: reader);

    expect(find.text(l10n.expenseVoucherStatusDraft), findsOneWidget);
    expect(find.text(l10n.expenseVoucherStatusConfirmed), findsOneWidget);
    expect(find.text(l10n.expenseVoucherStatusCancelled), findsOneWidget);
    expect(find.text(l10n.expenseVoucherStatusVoided), findsOneWidget);
    expect(key('expense_voucher_status_chip'), findsNWidgets(4));
  });

  testWidgets('the default view sends no filters, 20 per page', (tester) async {
    h.serve(rows);
    await pumpList(tester, who: reader);

    expect(h.listCalls.single, (
      status: null,
      facility: null,
      creator: null,
      skip: 0,
      limit: 20,
    ));
  });

  testWidgets('rows carry no icons (§VI document reading)', (tester) async {
    h.serve(rows);
    await pumpList(tester, who: creator);

    expect(find.byIcon(Icons.edit_outlined), findsNothing);
    expect(find.byIcon(Icons.delete_outline), findsNothing);
  });

  testWidgets('a row tap opens the voucher', (tester) async {
    h.serve(rows);
    final router = await h.pump(tester, who: reader);

    await tester.tap(find.text('409'));
    await tester.pumpAndSettle();

    expect(router.state.uri.path, '$expenseVouchersPath/409');
  });

  testWidgets('the filter row has no search control (§VI)', (tester) async {
    h.serve(rows);
    await pumpList(tester, who: creator);

    expect(find.byType(TextField), findsNothing);
    expect(find.byIcon(Icons.search), findsNothing);
  });

  group('"Nuevo ticket"', () {
    FilledButton button(WidgetTester tester) => tester.widget<FilledButton>(
      find.ancestor(
        of: find.text(l10n.expenseVoucherNewAction),
        matching: find.byType(FilledButton),
      ),
    );

    testWidgets('is enabled with a valid session and no banner', (
      tester,
    ) async {
      h.serve(rows);
      await pumpList(tester, who: creator);

      expect(button(tester).onPressed, isNotNull);
      expect(key('voucher_session_banner'), findsNothing);
    });

    testWidgets('is absent without create on 82', (tester) async {
      h.serve(rows);
      await pumpList(tester, who: reader);

      expect(key('expense_vouchers_new_button'), findsNothing);
      expect(key('voucher_session_banner'), findsNothing);
    });

    testWidgets('is disabled with a banner without a session', (tester) async {
      h.serve(rows);
      await pumpList(
        tester,
        who: creator,
        session: const CurrentSession(state: SessionState.none),
      );

      expect(button(tester).onPressed, isNull);
      expect(find.text(l10n.expenseVoucherBannerNoSession), findsOneWidget);
      expect(key('voucher_session_banner_view'), findsNothing);
    });

    testWidgets('is disabled with the stale banner and its link for a stale '
        'session', (tester) async {
      h.serve(rows);
      final router = await h.pump(
        tester,
        who: creator,
        session: CurrentSession(
          state: SessionState.stale,
          session: aCashSession(61),
        ),
      );

      expect(button(tester).onPressed, isNull);
      expect(
        find.text(l10n.expenseVoucherBannerStaleSession('61')),
        findsOneWidget,
      );

      await tester.tap(key('voucher_session_banner_view'));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/sales/cash-sessions/61');
    });

    testWidgets('creates a draft and opens it', (tester) async {
      h.serve(rows);
      when(
        () => h.vouchers.create(),
      ).thenAnswer((_) async => aVoucher(id: 555));
      final router = await h.pump(tester, who: creator);

      await tester.tap(key('expense_vouchers_new_button'));
      await tester.pumpAndSettle();

      verify(() => h.vouchers.create()).called(1);
      expect(router.state.uri.path, '$expenseVouchersPath/555');
    });

    testWidgets('a refusal shows from its code and stays on the list', (
      tester,
    ) async {
      h.serve(rows);
      when(() => h.vouchers.create()).thenAnswer(
        (_) async => throw const AppError.validation(
          [],
          'SERVER TEXT',
          ApiProblem(
            codeName: 'cash_session.not_open',
            code: api.ErrorCode.cashSessionPeriodNotOpen,
            detail: 'SERVER TEXT',
          ),
        ),
      );
      final router = await h.pump(tester, who: creator);

      await tester.tap(key('expense_vouchers_new_button'));
      await tester.pumpAndSettle();

      expect(key('expense_vouchers_create_error'), findsOneWidget);
      expect(find.text('SERVER TEXT'), findsNothing);
      expect(router.state.uri.path, expenseVouchersPath);
    });
  });

  testWidgets('the empty state says there are no vouchers', (tester) async {
    h.serve(const []);
    await pumpList(tester, who: reader);

    expect(find.text(l10n.expenseVoucherEmpty), findsOneWidget);
  });

  testWidgets('a filtered list with nothing found offers "Limpiar filtros"', (
    tester,
  ) async {
    h.serve(const []);
    final router = await h.pump(
      tester,
      who: reader,
      location: '$expenseVouchersPath?status=draft',
    );

    await tester.tap(find.text(l10n.clearFiltersButton));
    await tester.pumpAndSettle();

    expect(router.state.uri.toString(), expenseVouchersPath);
  });

  testWidgets('shows a spinner while loading', (tester) async {
    final pending = Completer<ExpenseVoucherPage>();
    when(
      () => h.vouchers.list(
        status: any(named: 'status'),
        facility: any(named: 'facility'),
        creator: any(named: 'creator'),
        from: any(named: 'from'),
        to: any(named: 'to'),
        skip: any(named: 'skip'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer((_) => pending.future);

    await h.pump(tester, who: reader, settle: false);
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    pending.complete(aVoucherPage(items: const []));
    await tester.pumpAndSettle();
  });

  testWidgets('a failure shows the error and offers a retry', (tester) async {
    var calls = 0;
    when(
      () => h.vouchers.list(
        status: any(named: 'status'),
        facility: any(named: 'facility'),
        creator: any(named: 'creator'),
        from: any(named: 'from'),
        to: any(named: 'to'),
        skip: any(named: 'skip'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer((_) async {
      if (calls++ == 0) throw const AppError.network();
      return aVoucherPage(items: rows);
    });
    await pumpList(tester, who: reader);
    expect(find.text(l10n.retryButton), findsOneWidget);

    await tester.tap(find.text(l10n.retryButton));
    await tester.pumpAndSettle();

    expect(find.text('410'), findsOneWidget);
  });
}
