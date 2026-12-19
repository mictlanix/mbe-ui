import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/features/sales/data/payments_summary_repository_impl.dart';
import 'package:mbe_ui/features/sales/domain/entities/payments_summary.dart';

import '../accounts/receivables_fixtures.dart' show fakeDio, okJson;
import 'payments_summary_fixtures.dart';

PaymentsSummaryRepositoryImpl _repo(
  Future<ResponseBody> Function(RequestOptions options) handler,
) => PaymentsSummaryRepositoryImpl(fakeDio(handler));

final _start = DateTime(2025, 3, 1);
final _end = DateTime(2025, 3, 31);

PaymentsSummaryKey _key({
  int? facilityId = 51,
  int? customerId,
  int? methodCode,
  int? cashSessionId,
  SummaryBy by = SummaryBy.method,
}) => PaymentsSummaryKey(
  start: _start,
  end: _end,
  facilityId: facilityId,
  customerId: customerId,
  methodCode: methodCode,
  cashSessionId: cashSessionId,
  by: by,
);

/// Spec 089 T005: the query Pagos' summary sends and how the answer maps.
void main() {
  group('paymentsSummaryRequest', () {
    test('three measures, the period, the branch and no comparison', () {
      final r = paymentsSummaryRequest(_key());
      expect(r.measures.toList(), [
        api.MeasureKey.payments,
        api.MeasureKey.collected,
        api.MeasureKey.refundsPaidOut,
      ]);
      expect(r.start.toString(), '2025-03-01');
      expect(r.end.toString(), '2025-03-31');
      expect(r.facility, 51);
      expect(r.comparison, isNull);
      expect(r.filters?.toList() ?? [], isEmpty);
    });

    test('by method groups by payment_method, by branch by facility', () {
      expect(paymentsSummaryRequest(_key()).dimensions!.toList(), [
        api.DimensionKey.paymentMethod,
      ]);
      expect(
        paymentsSummaryRequest(
          _key(by: SummaryBy.facility),
        ).dimensions!.toList(),
        [api.DimensionKey.facility],
      );
    });

    test('every branch sends no facility', () {
      expect(paymentsSummaryRequest(_key(facilityId: null)).facility, isNull);
    });

    test('customer, method and cash session become filters', () {
      final r = paymentsSummaryRequest(
        _key(customerId: 7, methodCode: 4, cashSessionId: 77),
      );
      expect(
        [
          for (final f in r.filters!)
            '${f.dimension.name}=${f.values.join(',')}',
        ],
        ['customer=7', 'paymentMethod=4', 'cashSession=77'],
      );
    });
  });

  group('summary over the wire', () {
    test('posts to the analytics query route with the request body', () async {
      final requests = <RequestOptions>[];
      final repo = _repo((o) async {
        requests.add(o);
        return okJson(paymentsSummaryResponseJson(facility: 51));
      });

      await repo.summary(_key(customerId: 7));

      final r = requests.single;
      expect(r.method, 'POST');
      expect(r.path, '/api/v1/analytics/query');
      final body = r.data as Map<String, Object?>;
      expect(body['measures'], ['payments', 'collected', 'refunds_paid_out']);
      expect(body['dimensions'], ['payment_method']);
      expect(body['start'], '2025-03-01');
      expect(body['end'], '2025-03-31');
      expect(body['facility'], 51);
      expect(body.containsKey('comparison'), isFalse);
      expect(body['filters'], [
        {
          'dimension': 'customer',
          'values': ['7'],
        },
      ]);
    });

    test(
      'maps totals and rows in the server\'s order, the zero row kept',
      () async {
        final repo = _repo(
          (_) async => okJson(paymentsSummaryResponseJson(facility: 51)),
        );

        final s = await repo.summary(_key());

        expect(s, aPaymentsSummary());
        expect([for (final r in s.rows) r.value], ['0', '1', '3', '4']);
        expect(s.rows.first.payments, 0);
        expect(s.rows.first.collected, '0.00');
        expect(s.others, isNull);
      },
    );

    test('maps others, and a null value as the empty value', () async {
      final repo = _repo(
        (_) async => okJson(
          paymentsSummaryResponseJson(
            rows: [(null, 'Sin valor', '3', '30.00')],
            others: (null, 'Otros', '2', '40.00'),
          ),
        ),
      );

      final s = await repo.summary(_key(facilityId: 51));

      expect(s.rows.single.value, '');
      expect(
        s.others,
        const SummaryRow(
          value: '',
          label: 'Otros',
          payments: 2,
          collected: '40.00',
        ),
      );
    });

    test('a count the server leaves out stays null', () async {
      final repo = _repo(
        (_) async => okJson(
          paymentsSummaryResponseJson(
            totals: {
              'payments': null,
              'collected': '0.00',
              'refunds_paid_out': '0.00',
            },
            rows: const [],
          ),
        ),
      );

      final s = await repo.summary(_key());

      expect(s.payments, isNull);
      expect(s.collected, '0.00');
      expect(s.rows, isEmpty);
    });

    test('a refusal becomes a coded AppError', () async {
      final repo = _repo(
        (_) async => okJson({
          'type': 'about:blank',
          'title': 'Forbidden',
          'status': 403,
          'code': 'facility.other_facility',
          'params': <String, Object?>{},
        }, 403),
      );

      await expectLater(
        repo.summary(_key(facilityId: 9)),
        throwsA(
          isA<AppError>().having(
            (e) => e.problem?.code,
            'code',
            api.ErrorCode.facilityPeriodOtherFacility,
          ),
        ),
      );
    });

    test('a server failure becomes a server AppError', () async {
      final repo = _repo((_) async => okJson({'title': 'boom'}, 500));
      await expectLater(repo.summary(_key()), throwsA(isA<ServerError>()));
    });
  });

  group('mapPaymentsSummary branchOnly', () {
    Future<PaymentsSummary> ask(PaymentsSummaryKey key, {int? echoed}) => _repo(
      (_) async => okJson(paymentsSummaryResponseJson(facility: echoed)),
    ).summary(key);

    test('every branch asked and one echoed: branch only', () async {
      expect(
        (await ask(_key(facilityId: null), echoed: 51)).branchOnly,
        isTrue,
      );
    });

    test('every branch asked and none echoed: not branch only', () async {
      expect((await ask(_key(facilityId: null))).branchOnly, isFalse);
    });

    test('a facility asked: never branch only', () async {
      expect((await ask(_key(), echoed: 51)).branchOnly, isFalse);
    });
  });
}
