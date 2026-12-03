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
import 'package:mbe_ui/core/documents/presentation/document_preview_dialog.dart';
import 'package:mbe_ui/core/network/dio_client.dart';
import 'package:mbe_ui/core/storage/shared_preferences_provider.dart';
import 'package:mbe_ui/core/storage/token_storage.dart';
import 'package:mbe_ui/features/accounts/data/payables_repository_impl.dart';
import 'package:mbe_ui/features/accounts/domain/accounts_filter.dart';
import 'package:mbe_ui/features/auth/data/auth_repository_impl.dart';
import 'package:mbe_ui/features/catalog/data/supplier_repository_impl.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// Automates specs/084-accounts-payable/quickstart.md steps 1, 2 (before
/// go-live, or the populated summary when the tenant has a cutoff), 3, 4, 8 and
/// the validation half of 9 against the REAL app (macOS desktop) and a live
/// mbe-api (task T023).
///
///   caffeinate -dims flutter test \
///     integration_test/accounts_payable_quickstart_test.dart \
///     -d macos --dart-define-from-file=.env.settings \
///     --dart-define-from-file=.env
///
/// `MBE_POS_*` is the administrator. Every step is read-only: the email step
/// checks the dialog's validation and closes it without sending. The populated
/// steps (3, 5, 6) need a tenant with a balance cutoff, which no API sets, so
/// they are skipped with the reason when there is none and are covered by unit
/// and widget tests; the rights-limited reader (7) is in
/// `test/integration/accounts_payable_live_test.dart`; the largest text (10)
/// in `test/widget/features/accounts/payables_large_text_test.dart`.
const _adminUser = String.fromEnvironment('MBE_POS_USERNAME');
const _adminPass = String.fromEnvironment('MBE_POS_PASSWORD');

const _wide = Size(1400, 1000);
const _list = '/purchases/payables';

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

  testWidgets('Accounts payable walkthrough (real app, live mbe-api)', (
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
    final payables = PayablesRepositoryImpl(dio);
    final suppliers = SupplierRepositoryImpl(dio);
    final l10n = await AppLocalizations.delegate.load(const Locale('es'));
    final page = await payables.list(
      sort: AccountsSort.owed,
      overdueOnly: false,
      skip: 0,
      limit: 5,
    );
    final first = page.items.isEmpty ? null : page.items.first;
    // An account deep link works with nothing open, so before go-live the
    // first supplier of the catalog stands in.
    final supplierId =
        first?.partyId ??
        (await suppliers.list(limit: 1)).items.firstOrNull?.supplierId;
    // ignore: avoid_print
    print(
      'QS: cutoff ${page.cutoff}, ${page.total} supplier(s) owed; '
      'account supplier $supplierId',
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

    Future<void> typeInto(String key, String text) async {
      final field = find.descendant(
        of: byKey(key),
        matching: find.byType(EditableText),
      );
      await pumpUntil(field);
      await tester.enterText(field.first, text);
      await pumpFor(const Duration(milliseconds: 300));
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

    Future<void> waitForSummary() async {
      // The cutoff band is there in every state of a loaded summary.
      await pumpUntilTrue(
        () => byKey('payables_cutoff').evaluate().isNotEmpty && !spinning(),
        'summary loaded',
      );
      await pumpFor(const Duration(milliseconds: 600));
    }

    Future<void> waitForAccount() async {
      await pumpUntilTrue(
        () =>
            byKey('receivable_account_figures').evaluate().isNotEmpty &&
            !spinning(),
        'account loaded',
      );
      await pumpFor(const Duration(milliseconds: 600));
    }

    await login(_adminUser, _adminPass);

    // ------------------------------------------------------------------
    // Steps
    // ------------------------------------------------------------------
    await step('1 navigation: the entry is in Compras and opens', () async {
      await go(_list);
      await waitForSummary();
      expect(location(), _list);
      expect(find.text(l10n.payablesMenuTitle), findsWidgets);
      // No search box on this list (§VI): the endpoint has none.
      expect(byKey('payables_filters_button'), findsOneWidget);
    });

    if (page.cutoff == null) {
      await step('2 before go-live: the band says so, nothing is '
          'listed', () async {
        await go(_list);
        await waitForSummary();
        expect(find.text(l10n.payablesCutoffNotSet), findsOneWidget);
        expect(byKey('receivables_totals'), findsNothing);
        expect(byKey('payables_table'), findsNothing);
        expect(find.text(l10n.payablesEmpty), findsNothing);
      });
      skip(
        '3 summary, 5 apply, 6 refusal',
        'the tenant has no balance cutoff (no API sets it), so no purchase '
            'order counts: covered by unit and widget tests',
      );
    } else {
      await step('2 summary: the cutoff, the totals, the rows', () async {
        await go(_list);
        await waitForSummary();
        expect(byKey('payables_cutoff'), findsOneWidget);
        if (first != null) {
          expect(byKey('receivables_totals'), findsOneWidget);
          expect(byKey('payables_row_${first.partyId}'), findsOneWidget);
        } else {
          expect(find.text(l10n.payablesEmpty), findsOneWidget);
        }
      });
    }

    await step('3 filters: overdue only writes the address, Limpiar '
        'clears it', () async {
      await go(_list);
      await waitForSummary();
      await tapKey('payables_filters_button');
      await tapKey('payables_overdue_only');
      await pumpUntilTrue(
        () => params()['overdue'] == '1',
        'overdue=1 in the address',
      );
      // No agent or facility control, ever.
      expect(byKey('payables_filter_agent'), findsNothing);
      expect(byKey('payables_filter_facility'), findsNothing);
      await tapKey('filter_sheet_clear_all_button');
      await pumpUntilTrue(() => params().isEmpty, 'a bare address');
      // The drawer is a side sheet, not a Dialog: close it with its own
      // button so it doesn't cover the next step.
      await tapKey('filter_sheet_apply_button');
      await waitForSummary();
    });

    if (supplierId == null) {
      skip('4, 8, 9', 'the tenant has no supplier to open an account for');
    } else {
      await step('4 account: the header, the orders, the statement '
          'actions', () async {
        await go('$_list/$supplierId');
        await waitForAccount();
        expect(byKey('payable_statement_view'), findsOneWidget);
        expect(byKey('payable_statement_email'), findsOneWidget);
        expect(
          byKey('payable_orders_table').evaluate().isNotEmpty ||
              byKey('payable_orders_empty').evaluate().isNotEmpty,
          isTrue,
        );
        // No facility, so no scope note; AppBar.actions stays empty (§VI).
        expect(byKey('receivable_account_scope'), findsNothing);
        final bar = tester.widget<AppBar>(find.byType(AppBar).last);
        expect(bar.actions ?? const <Widget>[], isEmpty);
      });

      await step('8 statement: the PDF opens in the shared viewer', () async {
        await go('$_list/$supplierId');
        await waitForAccount();
        await tapKey('payable_statement_view');
        await pumpUntil(
          find.byType(DocumentPreviewDialog),
          timeout: const Duration(seconds: 60),
        );
        await pumpUntilTrue(
          () => !spinning(),
          'the statement rendered',
          timeout: const Duration(seconds: 60),
        );
        await recover();
      });

      await step('9 email: an invalid address is refused, nothing is '
          'sent', () async {
        await go('$_list/$supplierId');
        await waitForAccount();
        await tapKey('payable_statement_email');
        await pumpUntil(byKey('email_recipients_dialog'));
        await typeInto('email_recipient_input', 'no-es-un-correo');
        await tapKey('email_recipient_add');
        expect(find.text(l10n.emailRecipientsInvalid), findsOneWidget);
        await tapFinder(find.text(l10n.cancelButton));
        await pumpUntilTrue(
          () => byKey('email_recipients_dialog').evaluate().isEmpty,
          'the dialog closed',
        );
      });
    }

    skip(
      '7, 10',
      'the rights-limited reader (7) is in accounts_payable_live_test.dart; '
          'the largest text (10) in payables_large_text_test.dart',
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
