import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mbe_ui/app/app.dart';
import 'package:mbe_ui/app/router/app_router.dart';
import 'package:mbe_ui/core/network/dio_client.dart';
import 'package:mbe_ui/core/storage/shared_preferences_provider.dart';
import 'package:mbe_ui/core/storage/token_storage.dart';
import 'package:mbe_ui/features/auth/data/auth_repository_impl.dart';
import 'package:mbe_ui/features/catalog/data/expense_repository_impl.dart';
import 'package:mbe_ui/features/sales/data/cash_session_repository_impl.dart';
import 'package:mbe_ui/features/sales/data/expense_voucher_repository_impl.dart';
import 'package:mbe_ui/features/sales/domain/entities/current_session.dart';
import 'package:mbe_ui/features/sales/domain/entities/expense_voucher.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// Automates specs/081-expense-vouchers/quickstart.md steps 1-10 and 13
/// against the REAL app (macOS desktop) and a live mbe-api (task T028).
///
///   caffeinate -dims flutter test \
///     integration_test/expense_vouchers_quickstart_test.dart \
///     -d macos --dart-define-from-file=.env.settings \
///     --dart-define-from-file=.env
///
/// `MBE_POS_*` is the administrator (employee id 1). The test NEVER opens or
/// closes a cash session. The read-only steps (1, 2, 10) always run; the
/// write steps (3-9) run only when the account's current session is `open`
/// and are skipped with a message otherwise. Step 13 (closing a session) is
/// never automated and stays manual (T031).
///
/// What a write run leaves behind: one voided voucher (step 8) and one
/// cancelled draft (step 9); neither can be removed.
const _adminUser = String.fromEnvironment('MBE_POS_USERNAME');
const _adminPass = String.fromEnvironment('MBE_POS_PASSWORD');

const _wide = Size(1400, 1000);
const _list = '/sales/expense-vouchers';

enum _Outcome { pass, fail, skip }

class _Result {
  _Result(this.name, this.outcome, this.detail);
  final String name;
  final _Outcome outcome;
  final String detail;
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('Expense vouchers walkthrough (real app, live mbe-api)', (
    tester,
  ) async {
    if (_adminUser.isEmpty || _adminPass.isEmpty) {
      markTestSkipped('MBE_POS_USERNAME/_PASSWORD dart-defines are required.');
      return;
    }
    // Frame watchdog: when the app window is not frontmost, macOS can stop
    // delivering frames and every pump then waits forever. Drives a frame by
    // hand after ~1.5 s without one; changes nothing when frames flow.
    var kicks = 0;
    var lastTs = binding.currentSystemFrameTimeStamp;
    var lastWall = DateTime.now();
    DateTime? stalledSince;
    final watchdog = Timer.periodic(const Duration(milliseconds: 250), (_) {
      final ts = binding.currentSystemFrameTimeStamp;
      final now = DateTime.now();
      if (ts != lastTs) {
        lastTs = ts;
        lastWall = now;
      }
      if (!binding.hasScheduledFrame ||
          binding.schedulerPhase != SchedulerPhase.idle) {
        stalledSince = null;
        return;
      }
      stalledSince ??= now;
      if (now.difference(stalledSince!) < const Duration(milliseconds: 1500)) {
        return;
      }
      final raw = lastTs + now.difference(lastWall);
      lastTs = raw;
      lastWall = now;
      stalledSince = null;
      kicks++;
      binding.handleBeginFrame(raw);
      binding.handleDrawFrame();
    });
    addTearDown(() {
      watchdog.cancel();
      // ignore: avoid_print
      print('QS: frame watchdog drove $kicks frame(s)');
    });
    final dio = Dio(BaseOptions(baseUrl: apiBaseUrl));
    final auth = AuthRepositoryImpl(dio);
    final token = await auth.login(username: _adminUser, password: _adminPass);
    dio.options.headers['Authorization'] = 'Bearer $token';
    final vouchers = ExpenseVoucherRepositoryImpl(dio);
    final current = await CashSessionRepositoryImpl(dio).getCurrent();
    final l10n = await AppLocalizations.delegate.load(const Locale('es'));
    final expense = (await ExpenseRepositoryImpl(
      dio,
    ).list(limit: 20)).items.firstWhere((e) => e.name.trim().length >= 3);
    final confirmedBefore = await vouchers.list(
      status: ExpenseVoucherStatusFilter.completed,
      skip: 0,
      limit: 20,
    );
    // ignore: avoid_print
    print(
      'QS: session state ${current.state.name} '
      '#${current.session?.cashSessionId}; expense "${expense.name}"; '
      '${confirmedBefore.total} confirmed voucher(s)',
    );

    // App boot (mirrors lib/main.dart)
    // ------------------------------------------------------------------
    await initializeDateFormatting();
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    await TokenStorage().clear();

    tester.view.physicalSize = _wide;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      ProviderScope(
        retry: (retryCount, error) => null,
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: const App(),
      ),
    );

    ProviderContainer container() =>
        ProviderScope.containerOf(tester.element(find.byType(App)));
    GoRouter router() => container().read(goRouterProvider);
    String location() =>
        router().routerDelegate.currentConfiguration.last.matchedLocation;
    Map<String, String> params() => router().state.uri.queryParameters;
    // ------------------------------------------------------------------
    // Harness helpers
    // ------------------------------------------------------------------
    Future<void> pumpFor(Duration d) async {
      final end = DateTime.now().add(d);
      while (DateTime.now().isBefore(end)) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    Future<void> pumpUntilTrue(
      bool Function() cond,
      String what, {
      Duration timeout = const Duration(seconds: 40),
    }) async {
      final end = DateTime.now().add(timeout);
      while (true) {
        await tester.pump(const Duration(milliseconds: 100));
        if (cond()) return;
        if (DateTime.now().isAfter(end)) {
          throw TestFailure('Timed out waiting for: $what');
        }
      }
    }

    Future<void> pumpUntil(Finder f, {Duration? timeout}) => pumpUntilTrue(
      () => f.evaluate().isNotEmpty,
      '$f',
      timeout: timeout ?? const Duration(seconds: 40),
    );

    Future<void> pumpUntilGone(Finder f) =>
        pumpUntilTrue(() => f.evaluate().isEmpty, 'gone: $f');

    Finder byKey(String k) => find.byKey(Key(k));
    bool spinning() =>
        find.byType(CircularProgressIndicator).evaluate().isNotEmpty;

    Future<void> tapFinder(Finder f) async {
      await pumpUntil(f);
      await tester.ensureVisible(f.first);
      await pumpFor(const Duration(milliseconds: 300));
      await pumpUntil(f.hitTestable());
      await tester.tap(f.hitTestable().first);
      await pumpFor(const Duration(milliseconds: 400));
    }

    Future<void> tapKey(String k) => tapFinder(byKey(k));

    bool enabled(String key) =>
        tester.widget<ButtonStyleButton>(byKey(key)).onPressed != null;

    /// Every Text under [key], joined.
    String allTextUnder(String key) => find
        .descendant(
          of: byKey(key),
          matching: find.byType(Text),
          matchRoot: true,
        )
        .evaluate()
        .map((e) => (e.widget as Text).data ?? '')
        .join(' ');

    Future<void> typeInto(String key, String text) async {
      final field = find.descendant(
        of: byKey(key),
        matching: find.byType(EditableText),
      );
      await pumpUntil(field);
      // A second enterText on a field that kept focus did not reach it on
      // macOS (the amount stayed "0"); tapping re-attaches text input.
      await tester.tap(field.first);
      await pumpFor(const Duration(milliseconds: 200));
      await tester.enterText(field.first, text);
      await pumpFor(const Duration(milliseconds: 300));
    }

    /// A suggestion row whose text satisfies [test]: a `ListTile` (pickers
    /// with a subtitle) or a row of Flutter's plain options view.
    Finder optionWhere(bool Function(String) test) => find.descendant(
      of: find.byWidgetPredicate(
        (w) =>
            w is ListTile ||
            w.runtimeType.toString().startsWith('_AutocompleteOptions<'),
      ),
      matching: find.byWidgetPredicate(
        (w) => w is Text && w.data != null && test(w.data!),
      ),
    );

    String fieldText(String key) => find
        .descendant(of: byKey(key), matching: find.byType(EditableText))
        .evaluate()
        .map((e) => (e.widget as EditableText).controller.text)
        .join('|');

    Future<void> pick(
      String key,
      String query,
      bool Function(String) label,
    ) async {
      await typeInto(key, query);
      final o = optionWhere(label);
      await pumpUntil(o, timeout: const Duration(seconds: 30));
      // A tap on the option did not register on macOS; Enter selects the
      // highlighted (first) option, which [query] narrows to [label]'s.
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await pumpFor(const Duration(milliseconds: 600));
    }

    Future<void> login(String user, String pass) async {
      await pumpUntilTrue(
        () => byKey('login_username_field').hitTestable().evaluate().isNotEmpty,
        'login screen',
      );
      await tester.enterText(byKey('login_username_field').hitTestable(), user);
      await tester.enterText(byKey('login_password_field').hitTestable(), pass);
      await pumpFor(const Duration(milliseconds: 200));
      await tester.tap(byKey('login_password_field').hitTestable());
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await pumpUntilTrue(
        () => byKey('login_username_field').evaluate().isEmpty,
        'login to finish',
      );
      await pumpFor(const Duration(seconds: 1));
    }

    Future<void> go(String path) async {
      router().go(path);
      await pumpFor(const Duration(milliseconds: 500));
    }

    Future<void> recover() async {
      for (var i = 0; i < 4; i++) {
        final dlg = find.byType(Dialog);
        if (dlg.evaluate().isEmpty) break;
        Navigator.of(tester.element(dlg.first), rootNavigator: true).pop();
        await pumpFor(const Duration(milliseconds: 400));
      }
      tester.takeException();
    }

    void note(String text) {
      // ignore: avoid_print
      print('QS: $text');
    }

    final results = <_Result>[];
    Future<void> step(String name, Future<void> Function() body) async {
      try {
        await body();
        final ex = tester.takeException();
        if (ex != null) throw TestFailure('framework exception: ${_short(ex)}');
        results.add(_Result(name, _Outcome.pass, 'ok'));
      } catch (e) {
        await recover();
        results.add(_Result(name, _Outcome.fail, _short(e)));
      }
      // ignore: avoid_print
      print(
        'QS-STEP ${results.last.outcome.name.toUpperCase()} '
        '${results.last.name} :: ${results.last.detail}',
      );
    }

    void skip(String name, String why) {
      results.add(_Result(name, _Outcome.skip, why));
      // ignore: avoid_print
      print('QS-STEP SKIP $name :: $why');
    }

    Future<void> waitForList() async {
      await pumpUntilTrue(
        () =>
            (byKey('expense_vouchers_table').evaluate().isNotEmpty ||
                find.text(l10n.expenseVoucherEmpty).evaluate().isNotEmpty) &&
            !spinning(),
        'list loaded',
      );
      await pumpFor(const Duration(milliseconds: 600));
    }

    Set<int> listRows() => find
        .descendant(
          of: byKey('expense_vouchers_table'),
          matching: find.byWidgetPredicate(
            (w) =>
                w.key is ValueKey<String> &&
                (w.key! as ValueKey<String>).value.startsWith(
                  'expense_voucher_number_',
                ),
          ),
        )
        .evaluate()
        .map(
          (e) => int.parse(
            (e.widget.key! as ValueKey<String>).value.substring(
              'expense_voucher_number_'.length,
            ),
          ),
        )
        .toSet();

    Future<void> openVoucher(int id) async {
      await go(_list);
      await go('$_list/$id');
      await pumpUntil(byKey('expense_voucher_facts'));
      await pumpFor(const Duration(milliseconds: 600));
    }

    String chip() => allTextUnder('expense_voucher_status_chip');

    int openId() => int.parse(location().split('/').last);

    Future<void> submitLine(String amount) async {
      await tapKey('expense_voucher_add_line');
      await pumpUntil(byKey('expense_line_dialog'));
      await pick(
        'expense_line_expense',
        expense.name.trim().substring(0, 3),
        (t) => t.trim() == expense.name.trim(),
      );
      await typeInto('expense_line_amount', amount);
    }

    note('logging in as admin');
    await login(_adminUser, _adminPass);

    // ---- 1: navigation ----------------------------------------------------
    await step(
      '1 Tickets de gasto follows Cortes de caja and opens the list',
      () async {
        await pumpUntil(byKey('nav_dest_expense-vouchers'));
        expect(
          find.descendant(
            of: byKey('nav_dest_expense-vouchers'),
            matching: find.text(l10n.navExpenseVouchers),
          ),
          findsOneWidget,
        );
        expect(
          tester.getTopLeft(byKey('nav_dest_cash-sessions')).dy,
          lessThan(tester.getTopLeft(byKey('nav_dest_expense-vouchers')).dy),
        );
        await tapKey('nav_dest_expense-vouchers');
        await waitForList();
        expect(location(), _list);
      },
    );

    // ---- 2: the session banner and Nuevo ticket ----------------------------
    await step('2 session state ${current.state.name}: banner and Nuevo '
        'ticket match', () async {
      await go(_list);
      await waitForList();
      await pumpUntil(byKey('expense_vouchers_new_button'));
      if (current.state == SessionState.open) {
        expect(byKey('voucher_session_banner'), findsNothing);
        expect(enabled('expense_vouchers_new_button'), isTrue);
      } else {
        await pumpUntil(byKey('voucher_session_banner'));
        expect(enabled('expense_vouchers_new_button'), isFalse);
        if (current.state == SessionState.stale) {
          expect(byKey('voucher_session_banner_view'), findsOneWidget);
          expect(
            allTextUnder('voucher_session_banner'),
            contains('${current.session!.cashSessionId}'),
          );
        }
      }
    });

    // ---- 3-9: writes, only with an open session ----------------------------
    if (current.state != SessionState.open) {
      final why =
          'the account session is ${current.state.name}, not open (the test '
          'never opens or closes a session)';
      for (final s in [
        '3 create a draft',
        '4 lines, validation and running total',
        '5 notes',
        '6 confirm',
        '7 print',
        '8 void',
        '9 cancel a draft',
      ]) {
        skip(s, why);
      }
    } else {
      var id = 0;
      await step(
        '3 Nuevo ticket creates a draft; Confirmar disabled',
        () async {
          await tapKey('expense_vouchers_new_button');
          await pumpUntil(byKey('expense_voucher_facts'));
          id = openId();
          expect(chip(), contains(l10n.expenseVoucherStatusDraft));
          expect(enabled('expense_voucher_confirm'), isFalse);
        },
      );
      await step('4 lines: 0 and 1.234 refused, 350.00 saved, second line '
          'removed', () async {
        await submitLine('0');
        await tapKey('expense_line_submit');
        expect(byKey('expense_line_dialog'), findsOneWidget);
        await typeInto('expense_line_amount', '1.234');
        await tapKey('expense_line_submit');
        expect(byKey('expense_line_dialog'), findsOneWidget);
        await typeInto('expense_line_amount', '350.00');
        if (!enabled('expense_line_submit')) {
          throw TestFailure(
            'Agregar disabled with 350.00: expense '
            '"${fieldText('expense_line_expense')}", amount '
            '"${fieldText('expense_line_amount')}"',
          );
        }
        await tapKey('expense_line_submit');
        await pumpUntilGone(byKey('expense_line_dialog'));
        await pumpUntilTrue(
          () => allTextUnder('expense_voucher_total').contains('350'),
          'total 350',
        );
        await submitLine('10.00');
        await tapKey('expense_line_submit');
        await pumpUntilGone(byKey('expense_line_dialog'));
        final two = await vouchers.get(id);
        expect(two.lines, hasLength(2));
        await tapKey('expense_voucher_line_remove_${two.lines.last.id}');
        await tapKey('voucher_line_remove_submit');
        await pumpUntilGone(byKey('voucher_line_remove_dialog'));
        await pumpUntilTrue(
          () => allTextUnder('expense_voucher_total').contains('350'),
          'total back to 350',
        );
        expect((await vouchers.get(id)).lines, hasLength(1));
      });
      await step('5 notes set and cleared', () async {
        await tapKey('expense_voucher_edit_notes');
        await typeInto('voucher_notes_field', 'QA081 nota');
        await tapKey('voucher_notes_submit');
        await pumpUntilGone(byKey('voucher_notes_dialog'));
        await pumpUntilTrue(
          () => find.text('QA081 nota').evaluate().isNotEmpty,
          'notes shown',
        );
        await tapKey('expense_voucher_edit_notes');
        await typeInto('voucher_notes_field', '');
        await tapKey('voucher_notes_submit');
        await pumpUntilGone(byKey('voucher_notes_dialog'));
        expect((await vouchers.get(id)).comment ?? '', isEmpty);
      });
      await step('6 confirm: Confirmado and read-only', () async {
        await tapKey('expense_voucher_confirm');
        await pumpUntil(byKey('voucher_confirm_dialog'));
        await tapKey('voucher_confirm_submit');
        await pumpUntilGone(byKey('voucher_confirm_dialog'));
        await pumpUntilTrue(
          () => chip().contains(l10n.expenseVoucherStatusConfirmed),
          'Confirmado chip',
        );
        expect(byKey('expense_voucher_confirm'), findsNothing);
        expect(byKey('expense_voucher_add_line'), findsNothing);
      });
      await step('7 print opens the ticket preview', () async {
        await tapKey('expense_voucher_print');
        await pumpFor(const Duration(seconds: 3));
      });
      await step('8 void with a reason: Anulado, no actions', () async {
        await recover();
        await openVoucher(id);
        await tapKey('expense_voucher_void');
        await pumpUntil(byKey('voucher_void_dialog'));
        expect(
          tester
              .widget<ButtonStyleButton>(byKey('voucher_void_submit'))
              .onPressed,
          isNull,
        );
        await typeInto('voucher_void_reason', 'QA081 prueba');
        await tapKey('voucher_void_submit');
        await pumpUntilGone(byKey('voucher_void_dialog'));
        await pumpUntilTrue(
          () => chip().contains(l10n.expenseVoucherStatusVoided),
          'Anulado chip',
        );
        expect(byKey('expense_voucher_void'), findsNothing);
        expect(byKey('expense_voucher_cancel'), findsNothing);
      });
      await step('9 cancel a fresh draft: Cancelado, no actions', () async {
        await go(_list);
        await waitForList();
        await tapKey('expense_vouchers_new_button');
        await pumpUntil(byKey('expense_voucher_facts'));
        await tapKey('expense_voucher_cancel');
        await tapKey('voucher_cancel_submit');
        await pumpUntilTrue(
          () => chip().contains(l10n.expenseVoucherStatusCancelled),
          'Cancelado chip',
        );
        expect(byKey('expense_voucher_cancel'), findsNothing);
      });
    }

    // ---- 10: the list -------------------------------------------------------
    await step('10 list, drawer facets, Estado Confirmado narrows, detail '
        'is read-only with Imprimir', () async {
      await go(_list);
      await waitForList();
      await tapKey('expense_vouchers_filter_button');
      await pumpUntil(byKey('expense_vouchers_status_filter'));
      expect(byKey('expense_vouchers_scope_filter'), findsOneWidget);
      expect(byKey('expense_vouchers_date_filter'), findsOneWidget);
      expect(byKey('expense_vouchers_creator_filter'), findsOneWidget);
      expect(byKey('expense_vouchers_facility_filter'), findsOneWidget);
      for (final label in [
        l10n.expenseVoucherFacetScope,
        l10n.expenseVoucherFacetStatus,
        l10n.expenseVoucherFacetDate,
      ]) {
        expect(find.text(label), findsWidgets);
      }
      await tapKey('expense_vouchers_status_completed');
      await tapKey('filter_sheet_apply_button');
      await waitForList();
      expect(params()['status'], 'completed');
      final expected = (await vouchers.list(
        status: ExpenseVoucherStatusFilter.completed,
        skip: 0,
        limit: 20,
      )).items.map((v) => v.id).toSet();
      if (expected.isEmpty) {
        expect(find.text(l10n.expenseVoucherEmpty), findsNothing);
        note('10: no confirmed vouchers on the tenant; detail not opened');
        return;
      }
      await pumpUntilTrue(
        () =>
            listRows().length == expected.length &&
            listRows().containsAll(expected),
        'only confirmed rows $expected; have ${listRows()}',
      );
      final first = expected.reduce((a, b) => a > b ? a : b);
      await openVoucher(first);
      expect(chip(), contains(l10n.expenseVoucherStatusConfirmed));
      expect(byKey('expense_voucher_confirm'), findsNothing);
      expect(byKey('expense_voucher_add_line'), findsNothing);
      expect(byKey('expense_voucher_print'), findsOneWidget);
    });

    skip(
      '13 closed session: Anular gone, only Imprimir',
      'closing a cash '
          'session is a shared-data action the test never performs (manual, '
          'T031)',
    );

    note('==== RESULTS ====');
    for (final r in results) {
      note(
        '${r.outcome.name.toUpperCase().padRight(4)} ${r.name} :: ${r.detail}',
      );
    }
    final failed = results.where((r) => r.outcome == _Outcome.fail).toList();
    expect(
      failed,
      isEmpty,
      reason: failed.map((r) => '${r.name}: ${r.detail}').join('\n'),
    );
  }, timeout: const Timeout(Duration(minutes: 15)));
}

String _short(Object e) {
  final s = e.toString().replaceAll('\n', ' ');
  return s.length > 400 ? '${s.substring(0, 400)}...' : s;
}
