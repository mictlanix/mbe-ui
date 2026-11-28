import 'dart:convert';
import 'dart:typed_data';

import 'package:decimal/decimal.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/features/sales/data/expense_voucher_repository_impl.dart';
import 'package:mbe_ui/features/sales/domain/entities/expense_voucher.dart';

const _jsonHeaders = {
  Headers.contentTypeHeader: [Headers.jsonContentType],
};

Map<String, Object?> _summaryJson({
  int id = 410,
  String status = 'draft',
  bool voided = false,
  String date = '2026-11-28T10:15:00',
  String? comment,
  String total = '150.00',
}) => {
  'expense_voucher_id': id,
  'status': status,
  'voided': voided,
  'facility': 2,
  'cash_session': 77,
  'creator': 5,
  'creator_name': 'Ana Perez',
  'date': date,
  'comment': comment,
  'total': total,
  'line_count': 1,
};

Map<String, Object?> _lineJson({String? comment}) => {
  'expense_voucher_detail_id': 900,
  'expense': 7,
  'expense_name': 'Papeleria',
  'amount': '150.00',
  'comment': comment,
};

Map<String, Object?> _voucherJson({
  String status = 'draft',
  bool voided = false,
  String date = '2026-11-28T10:15:00',
  String? comment,
  Object? lines,
}) => {
  ..._summaryJson(status: status, voided: voided, date: date, comment: comment),
  'lines': lines,
};

ResponseBody _ok(Object? body, [int code = 200]) =>
    ResponseBody.fromString(jsonEncode(body), code, headers: _jsonHeaders);

void main() {
  test('list sends every filter and the paging, the dates as dates, and maps '
      'the page', () async {
    final requests = <RequestOptions>[];
    final repository = _repositoryWith((options) async {
      requests.add(options);
      return _ok({
        'items': [_summaryJson(comment: 'caja')],
        'total': 41,
      });
    });

    final page = await repository.list(
      status: ExpenseVoucherStatusFilter.completed,
      facility: 2,
      creator: 5,
      from: DateTime(2026, 11, 1),
      to: DateTime(2026, 11, 28, 23, 59),
      skip: 40,
      limit: 20,
    );

    expect(requests.single.queryParameters, {
      'status': 'completed',
      'facility': 2,
      'creator': 5,
      'from': '2026-11-01',
      'to': '2026-11-28',
      'skip': 40,
      'limit': 20,
    });
    expect(page.total, 41);
    expect(page.pageIndex, 2);
    expect(page.pageSize, 20);
    final row = page.items.single;
    expect(row.id, 410);
    expect(row.total, Decimal.parse('150.00'));
    expect(row.creatorName, 'Ana Perez');
    expect(row.comment, 'caja');
    expect(row.date, DateTime(2026, 11, 28, 10, 15));
  });

  test('list sends no filter by default', () async {
    final requests = <RequestOptions>[];
    final repository = _repositoryWith((options) async {
      requests.add(options);
      return _ok({'items': <Object?>[], 'total': 0});
    });

    await repository.list(skip: 0, limit: 20);

    expect(requests.single.queryParameters, {'skip': 0, 'limit': 20});
  });

  test('the four states come from status and voided', () async {
    final cases = {
      ('draft', false): ExpenseVoucherState.draft,
      ('completed', false): ExpenseVoucherState.confirmed,
      ('cancelled', false): ExpenseVoucherState.cancelled,
      ('cancelled', true): ExpenseVoucherState.voided,
    };
    for (final entry in cases.entries) {
      final (status, voided) = entry.key;
      final voucher = await _repositoryWith(
        (options) async => _ok(_voucherJson(status: status, voided: voided)),
      ).get(410);
      expect(voucher.state, entry.value, reason: '$status voided=$voided');

      final page = await _repositoryWith(
        (options) async => _ok({
          'items': [_summaryJson(status: status, voided: voided)],
          'total': 1,
        }),
      ).list(skip: 0, limit: 20);
      expect(page.items.single.state, entry.value);
    }
  });

  test('an unknown status is a mapping error, never a guess', () async {
    final repository = _repositoryWith(
      (options) async => _ok(_voucherJson(status: 'paid')),
    );

    await expectLater(repository.get(410), throwsA(isA<AppError>()));
  });

  test('wire decimal strings are parsed to Decimal', () async {
    final repository = _repositoryWith(
      (options) async => _ok({
        ..._voucherJson(
          lines: [
            {..._lineJson(), 'amount': '1234.50'},
          ],
        ),
        'total': '1234.50',
      }),
    );

    final voucher = await repository.get(410);

    expect(voucher.total, Decimal.parse('1234.50'));
    expect(voucher.lines.single.amount, Decimal.parse('1234.50'));
    expect(voucher.lines.single.expenseName, 'Papeleria');
  });

  test('a null lines reads as empty', () async {
    final voucher = await _repositoryWith(
      (options) async => _ok(_voucherJson(lines: null)),
    ).get(410);

    expect(voucher.lines, isEmpty);
  });

  test('an empty comment reads as null, a real one is kept', () async {
    final voucher = await _repositoryWith(
      (options) async => _ok(
        _voucherJson(
          comment: '',
          lines: [_lineJson(comment: '')],
        ),
      ),
    ).get(410);
    expect(voucher.comment, isNull);
    expect(voucher.lines.single.comment, isNull);

    final kept = await _repositoryWith(
      (options) async => _ok(
        _voucherJson(
          comment: 'nota',
          lines: [_lineJson(comment: 'linea')],
        ),
      ),
    ).get(410);
    expect(kept.comment, 'nota');
    expect(kept.lines.single.comment, 'linea');
  });

  test('create sends an empty body and maps the voucher', () async {
    final requests = <RequestOptions>[];
    final repository = _repositoryWith((options) async {
      requests.add(options);
      return _ok(_voucherJson(lines: <Object?>[]));
    });

    final voucher = await repository.create();

    expect(requests.single.method, 'POST');
    expect(requests.single.path, endsWith('/expense-vouchers'));
    expect(_decoded(requests.single.data), <String, Object?>{});
    expect(voucher.id, 410);
  });

  test('updateNotes sends the note, and "" for a null or blank one', () async {
    final bodies = <Object?>[];
    final repository = _repositoryWith((options) async {
      bodies.add(options.data);
      return _ok(_voucherJson());
    });

    await repository.updateNotes(410, 'caja chica');
    await repository.updateNotes(410, null);
    await repository.updateNotes(410, '   ');

    expect(_decoded(bodies[0]), {'comment': 'caja chica'});
    expect(_decoded(bodies[1]), {'comment': ''});
    expect(_decoded(bodies[2]), {'comment': ''});
  });

  test('addLine sends the amount as a decimal string', () async {
    final requests = <RequestOptions>[];
    final repository = _repositoryWith((options) async {
      requests.add(options);
      return _ok(_voucherJson());
    });

    await repository.addLine(
      410,
      expenseId: 7,
      amount: Decimal.parse('150.5'),
      comment: 'hojas',
    );

    expect(requests.single.path, endsWith('/expense-vouchers/410/lines'));
    expect(_decoded(requests.single.data), {
      'expense': 7,
      'amount': '150.5',
      'comment': 'hojas',
    });
  });

  test('updateLine sends only the given fields, the amount as a string, and '
      '"" for a blank comment', () async {
    final bodies = <Object?>[];
    final paths = <String>[];
    final repository = _repositoryWith((options) async {
      bodies.add(options.data);
      paths.add(options.path);
      return _ok(_voucherJson());
    });

    await repository.updateLine(410, 900, expenseId: 8);
    await repository.updateLine(410, 900, amount: Decimal.parse('20.25'));
    await repository.updateLine(410, 900, comment: '  ');
    await repository.updateLine(410, 900, comment: 'otra');

    expect(paths.first, endsWith('/expense-vouchers/410/lines/900'));
    expect(_decoded(bodies[0]), {'expense': 8});
    expect(_decoded(bodies[1]), {'amount': '20.25'});
    expect(_decoded(bodies[2]), {'comment': ''});
    expect(_decoded(bodies[3]), {'comment': 'otra'});
  });

  test('removeLine, confirm and cancel call their endpoints', () async {
    final requests = <RequestOptions>[];
    final repository = _repositoryWith((options) async {
      requests.add(options);
      return _ok(_voucherJson());
    });

    await repository.removeLine(410, 900);
    await repository.confirm(410);
    await repository.cancel(410);

    expect(
      [for (final r in requests) '${r.method} ${r.path}'],
      [
        'DELETE /api/v1/expense-vouchers/410/lines/900',
        'POST /api/v1/expense-vouchers/410/confirm',
        'POST /api/v1/expense-vouchers/410/cancel',
      ],
    );
  });

  test('voidVoucher sends the reason trimmed', () async {
    final requests = <RequestOptions>[];
    final repository = _repositoryWith((options) async {
      requests.add(options);
      return _ok(_voucherJson(status: 'cancelled', voided: true));
    });

    final voucher = await repository.voidVoucher(410, '  error de captura \n');

    expect(requests.single.path, endsWith('/expense-vouchers/410/void'));
    expect(_decoded(requests.single.data), {'reason': 'error de captura'});
    expect(voucher.state, ExpenseVoucherState.voided);
  });

  test(
    'the date keeps its calendar day, also near midnight (spec 043)',
    () async {
      for (final wire in [
        '2026-11-28T00:00:00',
        '2026-11-28T00:00:01',
        '2026-11-28T23:59:59',
      ]) {
        final voucher = await _repositoryWith(
          (options) async => _ok(_voucherJson(date: wire)),
        ).get(410);
        final day = voucher.date;
        expect((day.year, day.month, day.day), (2026, 11, 28), reason: wire);
      }

      // A range edge late in the day is still sent as that calendar day.
      final requests = <RequestOptions>[];
      await _repositoryWith((options) async {
        requests.add(options);
        return _ok({'items': <Object?>[], 'total': 0});
      }).list(
        from: DateTime(2026, 11, 28, 0, 0, 1),
        to: DateTime(2026, 11, 28, 23, 59, 59),
        skip: 0,
        limit: 20,
      );
      expect(requests.single.queryParameters['from'], '2026-11-28');
      expect(requests.single.queryParameters['to'], '2026-11-28');
    },
  );

  test('a refusal becomes an AppError carrying its code', () async {
    final repository = _repositoryWith(
      (options) async => _ok({
        'detail': 'The session is not open',
        'code': 'cash_session.not_open',
      }, 409),
    );

    await expectLater(
      repository.confirm(410),
      throwsA(
        isA<AppError>().having(
          (e) => e.problem?.code,
          'code',
          api.ErrorCode.cashSessionPeriodNotOpen,
        ),
      ),
    );
  });
}

Object? _decoded(Object? data) => data is String ? jsonDecode(data) : data;

ExpenseVoucherRepositoryImpl _repositoryWith(
  Future<ResponseBody> Function(RequestOptions options) handler,
) {
  final dio = Dio(BaseOptions(baseUrl: 'http://test'))
    ..httpClientAdapter = _FakeHttpClientAdapter(handler);
  return ExpenseVoucherRepositoryImpl(dio);
}

class _FakeHttpClientAdapter implements HttpClientAdapter {
  _FakeHttpClientAdapter(this._handler);

  final Future<ResponseBody> Function(RequestOptions options) _handler;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) => _handler(options);

  @override
  void close({bool force = false}) {}
}
