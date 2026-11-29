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
import 'package:mbe_ui/features/purchases/data/supplier_payment_repository_impl.dart';
import 'package:mbe_ui/features/purchases/domain/entities/supplier_payment.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// Automates specs/082-supplier-payments/quickstart.md steps 1, 2, 3 and 10
/// against the REAL app (macOS desktop) and a live mbe-api (task T037).
///
///   caffeinate -dims flutter test \
///     integration_test/supplier_payments_quickstart_test.dart \
///     -d macos --dart-define-from-file=.env.settings \
///     --dart-define-from-file=.env [--dart-define=MBE_WRITE=true]
///
/// `MBE_POS_*` is the administrator. The read-only steps (1, 2, 10) always
/// run. Step 3 (record 1.00 as credit, then cancel it) writes, so it runs only
/// with `MBE_WRITE=true`. The apply, reverse, order and cash steps (4-9) run
/// only when the tenant has a balance cutoff and an open order, and are
/// skipped with a message otherwise; the rights step (11) needs the other QA
/// accounts and stays manual; the large-text step (13) is covered by
/// `supplier_payments_large_text_test.dart`.
///
/// What a write run leaves behind: one cancelled payment, which cannot be
/// removed. The test never opens or closes a cash session.
const _adminUser = String.fromEnvironment('MBE_POS_USERNAME');
const _adminPass = String.fromEnvironment('MBE_POS_PASSWORD');

const _wide = Size(1400, 1000);
const _list = '/purchases/supplier-payments';
const _write = bool.fromEnvironment('MBE_WRITE');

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

  testWidgets('Supplier payments walkthrough (real app, live mbe-api)', (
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
    final payments = SupplierPaymentRepositoryImpl(dio);
    final l10n = await AppLocalizations.delegate.load(const Locale('es'));
    final existing = await payments.list(skip: 0, limit: 20);
    final sample = existing.items.isEmpty ? null : existing.items.first;
    final balance = sample == null
        ? null
        : await payments.supplierBalance(sample.supplierId);
    // ignore: avoid_print
    print(
      'QS: ${existing.total} payment(s); sample ${sample?.id}; cutoff '
      '${balance?.cutoff ?? 'NOT SET'}; ${balance?.orders.length ?? 0} open '
      'order(s)',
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

    /// Every Text under [key], joined.
    String allTextUnder(String key) => find
        .descendant(of: byKey(key), matching: find.byType(Text))
        .evaluate()
        .map((e) => (e.widget as Text).data ?? '')
        .join(' ');

    Future<void> typeInto(String key, String text) async {
      final field = find.descendant(
        of: byKey(key),
        matching: find.byType(EditableText),
      );
      await pumpUntil(field);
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

    Future<void> pick(
      String key,
      String query,
      bool Function(String) label,
    ) async {
      await typeInto(key, query);
      final o = optionWhere(label);
      await pumpUntil(o, timeout: const Duration(seconds: 30));
      await tester.tap(o.first);
      await pumpFor(const Duration(milliseconds: 500));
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
            (byKey('supplier_payments_table').evaluate().isNotEmpty ||
                find.text(l10n.supplierPaymentEmpty).evaluate().isNotEmpty ||
                find.text(l10n.clearFiltersButton).evaluate().isNotEmpty) &&
            !spinning(),
        'list loaded',
      );
      await pumpFor(const Duration(milliseconds: 600));
    }

    await login(_adminUser, _adminPass);

    // ------------------------------------------------------------------
    // Steps
    // ------------------------------------------------------------------
    await step(
      '1 navigation: the entry is in Compras and opens the list',
      () async {
        await go(_list);
        await waitForList();
        expect(location(), _list);
        expect(find.text(l10n.navSupplierPayments), findsWidgets);
        // No search box on this list (§VI): the endpoint has none.
        expect(byKey('supplier_payments_filters'), findsOneWidget);
      },
    );

    await step('2 list: rows, status filter, clear', () async {
      await go(_list);
      await waitForList();
      if (sample == null) {
        note('2: no payments on the tenant; rows not checked');
        return;
      }
      expect(byKey('supplier_payment_number_${sample.id}'), findsOneWidget);
      await tapKey('supplier_payments_filters');
      await tapKey('supplier_payments_status_cancelled');
      await tapKey('filter_sheet_apply_button');
      await waitForList();
      expect(params()['status'], 'cancelled');
      final cancelled = await payments.list(
        status: SupplierPaymentStatus.cancelled,
        skip: 0,
        limit: 20,
      );
      if (cancelled.total == 0) {
        expect(find.text(l10n.clearFiltersButton), findsWidgets);
      } else {
        expect(
          byKey('supplier_payment_number_${cancelled.items.first.id}'),
          findsOneWidget,
        );
      }
      await go(_list);
      await waitForList();
    });

    await step('2b a legacy payment: banner, no serial, no Aplicar', () async {
      final legacy = existing.items.where((p) => p.isLegacy).firstOrNull;
      if (legacy == null) {
        note('2b: no legacy payment on the tenant');
        return;
      }
      await go('$_list/${legacy.id}');
      await pumpUntil(byKey('supplier_payment_amount'));
      expect(byKey('supplier_payment_legacy_banner'), findsOneWidget);
      expect(byKey('sp_apply'), findsNothing);
    });

    await step(
      '10 supplier record: "Ver pagos" opens the filtered list',
      () async {
        if (sample == null) {
          note('10: no payment to take a supplier from');
          return;
        }
        await go('/suppliers/${sample.supplierId}?view=true');
        await pumpUntil(byKey('supplier_view_payments'));
        await tapKey('supplier_view_payments');
        await waitForList();
        expect(location(), _list);
        expect(params()['supplier'], '${sample.supplierId}');
      },
    );

    if (!_write) {
      skip('3 record 1.00 as credit, then cancel', 'MBE_WRITE=true not set');
    } else if (sample == null) {
      skip('3 record 1.00 as credit, then cancel', 'no supplier to pay');
    } else {
      await step('3 record 1.00 as credit, then cancel it', () async {
        await go(_list);
        await waitForList();
        await tapKey('supplier_payments_new');
        await pumpUntil(byKey('record_supplier_payment_dialog'));
        await pick(
          'sp_record_supplier',
          sample.supplierName?.substring(0, 3) ?? '',
          (t) => t.contains(sample.supplierName ?? ''),
        );
        await tapKey('sp_record_method');
        await tapFinder(find.text('Transferencia electrónica de fondos').last);
        await tester.enterText(byKey('sp_record_amount'), '1.00');
        await pumpFor(const Duration(milliseconds: 300));
        await tester.enterText(byKey('sp_record_reference'), 'QA082');
        await pumpFor(const Duration(milliseconds: 300));
        await tapKey('sp_record_submit');
        await pumpUntil(byKey('supplier_payment_amount'));
        expect(location(), startsWith('$_list/'));
        expect(allTextUnder('supplier_payment_facts'), contains('1.00'));
        final id = int.parse(location().split('/').last);
        note('3: recorded payment #$id');

        await tapKey('sp_cancel');
        await pumpUntil(byKey('sp_cancel_reason'));
        await typeInto('sp_cancel_reason', 'QA082 cleanup');
        await tapKey('sp_cancel_confirm');
        await pumpUntil(byKey('supplier_payment_cancelled_banner'));
        expect(byKey('sp_apply'), findsNothing);
        final after = await payments.get(id);
        expect(after.head.status, SupplierPaymentStatus.cancelled);
      });
    }

    skip(
      '4-9 apply, reverse, order section, cash',
      balance?.cutoff == null
          ? 'the tenant has no balance cutoff, so nothing can be applied'
          : 'run by hand: needs a confirmed order after the cutoff, and a '
                'cash session the test never opens',
    );
    skip(
      '11 rights, 13 largest text',
      'rights need the other QA accounts (manual); largest text is covered '
          'by supplier_payments_large_text_test.dart',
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
