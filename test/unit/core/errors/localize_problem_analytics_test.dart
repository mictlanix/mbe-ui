import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/errors/api_problem.dart';
import 'package:mbe_ui/core/errors/localize_problem.dart';

import 'problem_test_env.dart';

/// Spec 085 contracts/error-messages.md: the six analytics codes the Tablero,
/// the drill-down and the export can receive, and the `analytics_export`
/// resource a not-found names.
void main() {
  late ProblemEnv env;

  setUpAll(() async => env = await ProblemEnv.load());

  String? es(api.ErrorCode code, [Map<String, Object?> params = const {}]) =>
      localizeProblem(
        ApiProblem(codeName: code.name, code: code, params: params),
        env.es,
        env.fmtEs,
      );
  String? en(api.ErrorCode code, [Map<String, Object?> params = const {}]) =>
      localizeProblem(
        ApiProblem(codeName: code.name, code: code, params: params),
        env.en,
        env.fmtEn,
      );

  test('a PDF over the row limit names both counts', () {
    const params = {'rows': 3482, 'max_rows': 2000};
    final text = es(api.ErrorCode.analyticsPeriodPdfTooLarge, params);
    expect(text, contains('2,000'));
    expect(text, contains('3,482'));
    expect(text, contains('Excel'));
    expect(
      en(api.ErrorCode.analyticsPeriodPdfTooLarge, params),
      contains('2,000'),
    );
  });

  test('a period before the stock history names the history and its date', () {
    const params = {
      'history': 'stock',
      'requested': '2025-01-01',
      'earliest': '2025-02-07',
    };
    final text = es(api.ErrorCode.analyticsPeriodBeforeHistory, params);
    expect(text, contains('inventario'));
    expect(text, contains('2025-02-07'));
    expect(
      es(api.ErrorCode.analyticsPeriodBeforeHistory, {
        ...params,
        'history': 'receivables',
      }),
      contains('cuentas por cobrar'),
    );
    expect(
      en(api.ErrorCode.analyticsPeriodBeforeHistory, params),
      contains('inventory'),
    );
  });

  test('an unknown history gives no message', () {
    expect(
      es(api.ErrorCode.analyticsPeriodBeforeHistory, {
        'history': 'payroll',
        'earliest': '2025-02-07',
      }),
      isNull,
    );
  });

  test('an expired export names when it expired', () {
    final text = es(api.ErrorCode.analyticsPeriodExportExpired, {
      'expiry_time': '2026-12-15T10:42:00',
    });
    expect(text, contains('2026-12-15'));
  });

  test('an invalid period names the longest span', () {
    expect(
      es(api.ErrorCode.analyticsPeriodPeriodInvalid, {'max_days': 1826}),
      contains('1,826'),
    );
  });

  test('the fixed sentences read in both languages', () {
    for (final code in [
      api.ErrorCode.analyticsPeriodExportNotReady,
      api.ErrorCode.analyticsPeriodExportSourceInvalid,
    ]) {
      expect(es(code), isNotNull);
      expect(en(code), isNotNull);
      expect(es(code), isNot(en(code)));
    }
  });

  test('a missing param gives no message', () {
    expect(es(api.ErrorCode.analyticsPeriodPdfTooLarge), isNull);
    expect(es(api.ErrorCode.analyticsPeriodExportExpired), isNull);
    expect(es(api.ErrorCode.analyticsPeriodPeriodInvalid), isNull);
  });

  test('a not-found export names the export', () {
    final text = es(api.ErrorCode.resourcePeriodNotFound, {
      'resource': 'analytics_export',
    });
    expect(text, contains('exportación'));
  });
}
