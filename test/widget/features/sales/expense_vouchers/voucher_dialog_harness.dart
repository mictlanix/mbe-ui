import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mbe_ui/core/config/app_settings_provider.dart';
import 'package:mbe_ui/core/errors/api_problem.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/storage/shared_preferences_provider.dart';
import 'package:mbe_ui/features/catalog/data/expense_repository_impl.dart';
import 'package:mbe_ui/features/catalog/domain/repositories/expense_repository.dart';
import 'package:mbe_ui/features/sales/presentation/expense_vouchers/expense_voucher_actions.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

class MockExpenseRepository extends Mock implements ExpenseRepository {}

/// The voucher actions with every write recorded and answered with
/// [refusal] (`null`: it went through).
class FakeVoucherActions extends ExpenseVoucherActions {
  /// Every write, oldest first: its name, then its arguments.
  final writes = <List<Object?>>[];
  AppError? refusal;

  Future<AppError?> _record(String name, List<Object?> args) async {
    writes.add([name, ...args]);
    return refusal;
  }

  @override
  Future<AppError?> updateNotes(int id, String? comment) =>
      _record('updateNotes', [id, comment]);

  @override
  Future<AppError?> addLine(
    int id, {
    required int expenseId,
    required Decimal amount,
    String? comment,
  }) => _record('addLine', [id, expenseId, amount, comment]);

  @override
  Future<AppError?> updateLine(
    int id,
    int lineId, {
    int? expenseId,
    Decimal? amount,
    String? comment,
  }) => _record('updateLine', [id, lineId, expenseId, amount, comment]);

  @override
  Future<AppError?> removeLine(int id, int lineId) =>
      _record('removeLine', [id, lineId]);

  @override
  Future<AppError?> confirm(int id) => _record('confirm', [id]);

  @override
  Future<AppError?> voidVoucher(int id, String reason) =>
      _record('voidVoucher', [id, reason]);

  @override
  Future<AppError?> cancel(int id) => _record('cancel', [id]);
}

/// A coded refusal carrying English server text that must never be shown.
AppError aVoucherRefusal(api.ErrorCode code, String codeName) =>
    AppError.validation(
      [],
      'SERVER TEXT',
      ApiProblem(codeName: codeName, code: code, detail: 'SERVER TEXT'),
    );

/// Pumps a page with one button, `open_dialog`, that runs [open] and keeps
/// its result in [result]. Returns the fake the dialogs write through.
class VoucherDialogHarness {
  final actions = FakeVoucherActions();
  final expenses = MockExpenseRepository();

  /// What the last dialog closed with: `null` until it closes.
  bool? result;

  Future<void> pump(
    WidgetTester tester,
    Future<bool> Function(BuildContext context) open,
  ) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          expenseVoucherActionsProvider.overrideWith(() => actions),
          expenseRepositoryProvider.overrideWithValue(expenses),
          inputDebounceProvider.overrideWithValue(
            const Duration(milliseconds: 100),
          ),
        ],
        child: MaterialApp(
          locale: const Locale('es', 'MX'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                key: const Key('open_dialog'),
                onPressed: () async => result = await open(context),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('open_dialog')));
    await tester.pumpAndSettle();
  }
}

Finder key(String k) => find.byKey(Key(k));
