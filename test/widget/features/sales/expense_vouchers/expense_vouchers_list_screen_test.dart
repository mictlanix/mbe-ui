import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:flutter_riverpod/misc.dart' show Override;

import 'package:mbe_ui/core/access/user.dart';
import 'package:mbe_ui/core/errors/api_problem.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/domain/entity_status.dart';
import 'package:mbe_ui/core/domain/facility_type.dart';
import 'package:mbe_ui/features/catalog/data/employee_repository_impl.dart';
import 'package:mbe_ui/features/catalog/data/facility_repository_impl.dart';
import 'package:mbe_ui/features/catalog/domain/entities/employee_list_item.dart';
import 'package:mbe_ui/features/catalog/domain/entities/facility_list_item.dart';
import 'package:mbe_ui/features/catalog/domain/repositories/employee_repository.dart';
import 'package:mbe_ui/features/catalog/domain/repositories/facility_repository.dart';
import 'package:mbe_ui/features/sales/domain/entities/current_session.dart';
import 'package:mbe_ui/features/sales/domain/entities/expense_voucher.dart';
import 'package:mbe_ui/features/sales/presentation/expense_vouchers/expense_vouchers_list_screen.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

import '../../../../unit/features/sales/expense_vouchers/expense_voucher_fixtures.dart';
import 'expense_vouchers_harness.dart';

class _MockEmployees extends Mock implements EmployeeRepository {}

class _MockFacilities extends Mock implements FacilityRepository {}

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
    // The creator's name, or kind and number when the server sent none.
    expect(find.text('Empleado #8'), findsOneWidget);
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

  group('filters (US3, T021)', () {
    final reader5 = ExpenseVouchersHarness.user(
      voucherRights: 2,
      employeesRead: true,
    );

    Finder filterBadge() => find.ancestor(
      of: key('expense_vouchers_filter_button'),
      matching: find.byType(Badge),
    );

    Future<void> openDrawer(WidgetTester tester) async {
      await tester.tap(key('expense_vouchers_filter_button'));
      await tester.pumpAndSettle();
    }

    Future<GoRouter> pumpAt(
      WidgetTester tester, {
      required User who,
      String location = expenseVouchersPath,
      List<Override> extraOverrides = const [],
    }) async {
      h.serve(rows);
      return h.pump(
        tester,
        who: who,
        location: location,
        extraOverrides: extraOverrides,
      );
    }

    Map<String, String> params(GoRouter router) =>
        router.state.uri.queryParameters;

    testWidgets('the filter row holds the filters button and no search (§VI)', (
      tester,
    ) async {
      await pumpAt(tester, who: creator);

      expect(key('expense_vouchers_filter_button'), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
      expect(find.byIcon(Icons.search), findsNothing);
      // Every facet is in the drawer, none inline.
      expect(find.byType(ChoiceChip), findsNothing);
      expect(tester.widget<Badge>(filterBadge()).isLabelVisible, isFalse);
    });

    testWidgets('the drawer shows Mostrar, Estado and Fecha to a plain reader; '
        'no search field inside', (tester) async {
      await pumpAt(tester, who: reader);
      await openDrawer(tester);

      expect(key('expense_vouchers_scope_filter'), findsOneWidget);
      expect(key('expense_vouchers_status_filter'), findsOneWidget);
      expect(key('expense_vouchers_date_filter'), findsOneWidget);
      expect(key('expense_vouchers_creator_filter'), findsNothing);
      expect(key('expense_vouchers_facility_filter'), findsNothing);
      expect(find.byType(TextField), findsNothing);
      expect(find.text(l10n.expenseVoucherStatusDraft), findsWidgets);
      expect(find.text(l10n.expenseVoucherStatusConfirmed), findsWidgets);
      expect(
        find.text(l10n.expenseVoucherStatusFilterCancelled),
        findsOneWidget,
      );
    });

    testWidgets('Creó appears with read on Employees (6), Sucursal only for '
        'an administrator', (tester) async {
      await pumpAt(tester, who: reader5);
      await openDrawer(tester);
      expect(key('expense_vouchers_creator_filter'), findsOneWidget);
      expect(key('expense_vouchers_facility_filter'), findsNothing);
    });

    testWidgets('an administrator sees every control', (tester) async {
      await pumpAt(tester, who: admin);
      await openDrawer(tester);

      for (final k in ['scope', 'status', 'creator', 'date', 'facility']) {
        expect(key('expense_vouchers_${k}_filter'), findsOneWidget, reason: k);
      }
    });

    testWidgets('Mis tickets is hidden for a user with no employee id', (
      tester,
    ) async {
      await pumpAt(tester, who: reader.copyWith(employeeId: null));
      await openDrawer(tester);

      expect(key('expense_vouchers_scope_mine'), findsNothing);
      expect(key('expense_vouchers_status_filter'), findsOneWidget);
    });

    testWidgets('Mis tickets sends the signed-in employee as creator and adds '
        'one to the badge', (tester) async {
      final router = await pumpAt(tester, who: reader);
      await openDrawer(tester);

      await tester.tap(key('expense_vouchers_scope_mine'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('filter_sheet_apply_button')));
      await tester.pumpAndSettle();
      expect(params(router)['mine'], 'true');
      expect(h.listCalls.last.creator, 5);

      expect(
        find.descendant(of: filterBadge(), matching: find.text('1')),
        findsOneWidget,
      );
    });

    for (final (status, query) in [
      (ExpenseVoucherStatusFilter.draft, 'draft'),
      (ExpenseVoucherStatusFilter.completed, 'completed'),
      (ExpenseVoucherStatusFilter.cancelled, 'cancelled'),
    ]) {
      testWidgets('the $query state chip sends its status', (tester) async {
        final router = await pumpAt(tester, who: reader);
        await openDrawer(tester);

        await tester.tap(key('expense_vouchers_status_$query'));
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('filter_sheet_apply_button')));
        await tester.pumpAndSettle();
        expect(params(router)['status'], query);
        expect(h.listCalls.last.status, status);
      });
    }

    testWidgets('a state is single-select and tapping it again clears it', (
      tester,
    ) async {
      final router = await pumpAt(tester, who: reader);
      await openDrawer(tester);

      await tester.tap(key('expense_vouchers_status_draft'));
      await tester.pumpAndSettle();
      await tester.tap(key('expense_vouchers_status_completed'));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<ChoiceChip>(key('expense_vouchers_status_draft'))
            .selected,
        isFalse,
      );
      await tester.tap(find.byKey(const Key('filter_sheet_apply_button')));
      await tester.pumpAndSettle();
      expect(params(router)['status'], 'completed');

      await openDrawer(tester);
      await tester.tap(key('expense_vouchers_status_completed'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('filter_sheet_apply_button')));
      await tester.pumpAndSettle();
      expect(params(router).containsKey('status'), isFalse);
      expect(h.listCalls.last.status, isNull);
    });

    testWidgets('"Cancelado/Anulado" shows both kinds of row', (tester) async {
      final router = await pumpAt(tester, who: reader);
      h.serve([
        aVoucherSummary(id: 408, state: ExpenseVoucherState.cancelled),
        aVoucherSummary(id: 407, state: ExpenseVoucherState.voided),
      ]);
      await openDrawer(tester);

      await tester.tap(key('expense_vouchers_status_cancelled'));
      await tester.pumpAndSettle();
      await tester.tap(key('filter_sheet_apply_button'));
      await tester.pumpAndSettle();

      expect(params(router)['status'], 'cancelled');
      expect(find.text(l10n.expenseVoucherStatusCancelled), findsOneWidget);
      expect(find.text(l10n.expenseVoucherStatusVoided), findsOneWidget);
    });

    testWidgets('a date range reaches the repository and counts as one', (
      tester,
    ) async {
      final router = await pumpAt(tester, who: reader);
      await openDrawer(tester);

      await tester.tap(key('date_range_filter_chip'));
      await tester.pumpAndSettle();
      final dialog = find.byType(DateRangePickerDialog);
      final now = DateTime.now();
      final endDay = now.day >= 2 ? 2 : 1;
      await tester.tap(
        find.descendant(of: dialog, matching: find.text('1')).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(of: dialog, matching: find.text('$endDay')).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.text(
          MaterialLocalizations.of(tester.element(dialog)).saveButtonLabel,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('filter_sheet_apply_button')));
      await tester.pumpAndSettle();
      expect(params(router)['from'], isNotNull);
      expect(params(router)['to'], isNotNull);
      expect(h.listRanges.last.$1, DateTime(now.year, now.month, 1));
      expect(h.listRanges.last.$2, DateTime(now.year, now.month, endDay));

      expect(
        find.descendant(of: filterBadge(), matching: find.text('1')),
        findsOneWidget,
      );
    });

    testWidgets('a creator picked by name sends it and clears Mis tickets', (
      tester,
    ) async {
      final employees = _MockEmployees();
      when(
        () => employees.list(
          search: any(named: 'search'),
          status: any(named: 'status'),
          salesPerson: any(named: 'salesPerson'),
          skip: any(named: 'skip'),
          limit: any(named: 'limit'),
        ),
      ).thenAnswer(
        (_) async => const EmployeeListResult(
          items: [
            EmployeeListItem(
              employeeId: 9,
              fullName: 'Luis Mora',
              nickname: 'luis',
              status: EntityStatus.active,
              salesPerson: false,
            ),
          ],
          total: 1,
        ),
      );
      final router = await pumpAt(
        tester,
        who: reader5,
        location: '$expenseVouchersPath?mine=true',
        extraOverrides: [
          employeeRepositoryProvider.overrideWithValue(employees),
        ],
      );
      await openDrawer(tester);
      expect(h.listCalls.last.creator, 5);

      await tester.enterText(
        find.descendant(
          of: key('expense_vouchers_creator_filter'),
          matching: find.byType(TextField),
        ),
        'Lu',
      );
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Luis Mora').last);
      await tester.pumpAndSettle();

      expect(
        tester.widget<ChoiceChip>(key('expense_vouchers_scope_mine')).selected,
        isFalse,
      );
      await tester.tap(find.byKey(const Key('filter_sheet_apply_button')));
      await tester.pumpAndSettle();
      expect(params(router)['creator'], '9');
      expect(params(router).containsKey('mine'), isFalse);
      expect(h.listCalls.last.creator, 9);
    });

    testWidgets('turning Mis tickets on clears a picked creator', (
      tester,
    ) async {
      final router = await pumpAt(
        tester,
        who: reader5,
        location: '$expenseVouchersPath?creator=9',
      );
      await openDrawer(tester);

      await tester.tap(key('expense_vouchers_scope_mine'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('filter_sheet_apply_button')));
      await tester.pumpAndSettle();
      expect(params(router)['mine'], 'true');
      expect(params(router).containsKey('creator'), isFalse);
      expect(h.listCalls.last.creator, 5);
    });

    testWidgets('an administrator picks a facility and it is sent', (
      tester,
    ) async {
      final facilities = _MockFacilities();
      when(
        () => facilities.list(
          search: any(named: 'search'),
          status: any(named: 'status'),
          skip: any(named: 'skip'),
          limit: any(named: 'limit'),
        ),
      ).thenAnswer(
        (_) async => const FacilityListResult(
          items: [
            FacilityListItem(
              facilityId: 3,
              code: 'SUC3',
              name: 'Matriz Norte',
              type: FacilityType.store,
              status: EntityStatus.active,
            ),
          ],
          total: 1,
        ),
      );
      final router = await pumpAt(
        tester,
        who: admin,
        extraOverrides: [
          facilityRepositoryProvider.overrideWithValue(facilities),
        ],
      );
      await openDrawer(tester);

      await tester.enterText(
        find.descendant(
          of: key('expense_vouchers_facility_filter'),
          matching: find.byType(TextField),
        ),
        'Ma',
      );
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Matriz Norte').last);
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('filter_sheet_apply_button')));
      await tester.pumpAndSettle();
      expect(params(router)['facility'], '3');
      expect(h.listCalls.last.facility, 3);
    });

    testWidgets('a non-administrator\'s request never carries facility', (
      tester,
    ) async {
      await pumpAt(
        tester,
        who: reader,
        location: '$expenseVouchersPath?facility=3',
      );

      expect(h.listCalls.last.facility, isNull);
    });

    testWidgets('every facet in the address reaches the repository and the '
        'badge counts each, the range as one', (tester) async {
      await pumpAt(
        tester,
        who: admin,
        location:
            '$expenseVouchersPath?creator=9&status=draft&facility=3'
            '&from=2026-11-01&to=2026-11-26',
      );

      expect(h.listCalls.last, (
        status: ExpenseVoucherStatusFilter.draft,
        facility: 3,
        creator: 9,
        skip: 0,
        limit: 20,
      ));
      expect(h.listRanges.last, (
        DateTime(2026, 11, 1),
        DateTime(2026, 11, 26),
      ));
      // Creator, state, facility and the range.
      expect(
        find.descendant(of: filterBadge(), matching: find.text('4')),
        findsOneWidget,
      );
    });

    testWidgets('"Limpiar todo" in the drawer resets every facet', (
      tester,
    ) async {
      final router = await pumpAt(
        tester,
        who: reader,
        location: '$expenseVouchersPath?mine=true&status=draft',
      );
      await openDrawer(tester);

      await tester.tap(find.text(l10n.clearAllFilters));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('filter_sheet_apply_button')));
      await tester.pumpAndSettle();
      expect(params(router), isEmpty);
      expect(h.listCalls.last.status, isNull);
      expect(h.listCalls.last.creator, isNull);
    });
  });
}
