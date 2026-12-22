import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/errors/api_problem.dart';
import 'package:mbe_ui/core/errors/localize_problem.dart';

import 'problem_test_env.dart';

/// Spec 085 contracts/error-messages.md: the six analytics codes the Tablero,
/// the drill-down and the export can receive, and the `analytics_export`
/// resource a not-found names. Spec 086: the five Explorar's query adds.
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
  test('too many dimensions names the limit', () {
    const params = {'max': 3, 'given': 4};
    expect(
      es(api.ErrorCode.analyticsPeriodTooManyDimensions, params),
      'Puedes agrupar por 3 dimensiones como máximo.',
    );
    expect(
      en(api.ErrorCode.analyticsPeriodTooManyDimensions, params),
      contains('3'),
    );
  });

  test('a dimension that does not apply names both by the app names', () {
    const params = {'measure': 'net_sales', 'dimension': 'salesperson'};
    final text = es(
      api.ErrorCode.analyticsPeriodDimensionNotApplicable,
      params,
    );
    expect(text, contains('«Ventas netas»'));
    expect(text, contains('«Vendedor»'));
    expect(text, isNot(contains('net_sales')));
    expect(
      en(api.ErrorCode.analyticsPeriodDimensionNotApplicable, params),
      contains('"Salesperson"'),
    );
  });

  test('an unknown measure or dimension key shows itself', () {
    final text = es(api.ErrorCode.analyticsPeriodDimensionNotApplicable, {
      'measure': 'future_measure',
      'dimension': 'future_dimension',
    });
    expect(text, contains('«future_measure»'));
    expect(text, contains('«future_dimension»'));
  });

  test('an invalid sort names the measure or dimension without the sign', () {
    expect(
      es(api.ErrorCode.analyticsPeriodSortInvalid, {'sort': '-net_sales'}),
      'No se puede ordenar por «Ventas netas».',
    );
    expect(
      es(api.ErrorCode.analyticsPeriodSortInvalid, {'sort': 'salesperson'}),
      contains('«Vendedor»'),
    );
    expect(
      es(api.ErrorCode.analyticsPeriodSortInvalid, {'sort': '-mystery'}),
      contains('«mystery»'),
    );
  });

  test('the month-end and stock-option sentences read in both languages', () {
    for (final code in [
      api.ErrorCode.analyticsPeriodPeriodNotMonthEnd,
      api.ErrorCode.analyticsPeriodStockOptionsInvalid,
    ]) {
      expect(es(code), isNotNull);
      expect(en(code), isNotNull);
      expect(es(code), isNot(en(code)));
    }
  });

  test('a missing Explorar param gives no message', () {
    expect(es(api.ErrorCode.analyticsPeriodTooManyDimensions), isNull);
    expect(
      es(api.ErrorCode.analyticsPeriodDimensionNotApplicable, {
        'measure': 'net_sales',
      }),
      isNull,
    );
    expect(es(api.ErrorCode.analyticsPeriodSortInvalid), isNull);
  });

  group('spec 092: views and schedules', () {
    test('an invalid view names the field by its first path segment', () {
      expect(
        es(api.ErrorCode.analyticsPeriodViewInvalid, {'key': 'measures.0'}),
        'La vista ya no es válida: medidas.',
      );
      expect(
        es(api.ErrorCode.analyticsPeriodViewInvalid, {
          'key': 'comparison.str-enum[Comparison]',
        }),
        contains('comparación'),
      );
      expect(
        en(api.ErrorCode.analyticsPeriodViewInvalid, {'key': 'customer'}),
        'The view is no longer valid: customer.',
      );
    });

    test(
      'an unknown field reads its definition and the reason is never shown',
      () {
        final text = es(api.ErrorCode.analyticsPeriodViewInvalid, {
          'key': 'zzz',
          'reason': 'Field required',
        });
        expect(text, 'La vista ya no es válida: su definición.');
        expect(text, isNot(contains('required')));
        expect(
          es(api.ErrorCode.analyticsPeriodViewInvalid),
          contains('su definición'),
        );
      },
    );

    test('an ineligible recipient is named with the family', () {
      const params = {'user': 'qanoaccess', 'family': 'sales'};
      expect(
        es(api.ErrorCode.analyticsPeriodRecipientIneligible, params),
        'qanoaccess no tiene acceso a Ventas.',
      );
      expect(
        en(api.ErrorCode.analyticsPeriodRecipientIneligible, params),
        'qanoaccess has no access to Sales.',
      );
      expect(
        es(api.ErrorCode.analyticsPeriodRecipientIneligible, {
          ...params,
          'family': 'mystery',
        }),
        contains('mystery'),
      );
    });

    test('an ineligible recipient without its params has no message', () {
      expect(es(api.ErrorCode.analyticsPeriodRecipientIneligible), isNull);
    });

    test('an attachment over the limit', () {
      expect(
        es(api.ErrorCode.analyticsPeriodAttachmentTooLarge),
        'El archivo pasó el límite para enviarse por correo.',
      );
    });

    test('a view and a schedule are nouns a not-found can name', () {
      expect(resourceNoun('analytics_view', env.es), 'vista');
      expect(resourceNoun('analytics_view', env.es, count: 2), 'vistas');
      expect(resourceGender('analytics_view', env.es), 'feminine');
      expect(resourceNoun('analytics_schedule', env.es), 'envío programado');
      expect(resourceGender('analytics_schedule', env.es), 'masculine');
    });
  });
}
