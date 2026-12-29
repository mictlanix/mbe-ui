import 'dart:convert';

import 'package:decimal/decimal.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/domain/currency.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/features/accounts/data/receivables_repository_impl.dart';
import 'package:mbe_ui/features/accounts/domain/accounts_filter.dart';
import 'package:mbe_ui/features/accounts/domain/entities/party_account.dart';

import 'receivables_fixtures.dart';

ReceivablesRepositoryImpl _repositoryWith(
  Future<ResponseBody> Function(RequestOptions options) handler,
) => ReceivablesRepositoryImpl(fakeDio(handler));

void main() {
  group('list', () {
    test('maps a page, its scope and its totals', () async {
      final repository = _repositoryWith((_) async => okJson(pageJson()));

      final page = await repository.list(
        sort: AccountsSort.owed,
        overdueOnly: false,
        skip: 0,
        limit: 50,
      );

      expect(page.total, 2);
      expect(page.scope.allFacilities, isTrue);
      expect(page.scope.facilityId, isNull);
      expect(page.totals!.owed, Decimal.parse('147420.00'));
      expect(page.totals!.buckets.days1to30, Decimal.parse('30000.00'));

      final first = page.items.first;
      expect(first.partyId, 7);
      expect(first.name, 'Constructora Rivera');
      expect(first.salesAgentName, 'Laura Paz');
      expect(first.owed, Decimal.parse('96400.00'));
      expect(first.credit, Decimal.parse('1500.00'));
      expect(first.net, Decimal.parse('94900.00'));
      expect(first.oldest, DateTime(2026, 8, 14));
      expect(first.creditDays, 30);
      expect(first.overLimit, isTrue);
    });

    test(
      'maps the cutoff, and leaves it null when absent (spec 084)',
      () async {
        Future<AccountsPage> read(Map<String, Object?> json) => _repositoryWith(
          (_) async => okJson(json),
        ).list(sort: AccountsSort.owed, overdueOnly: false, skip: 0, limit: 50);

        expect((await read(pageJson())).cutoff, isNull);
        expect(
          (await read(pageJson(cutoff: '2027-01-04T00:00:00'))).cutoff,
          DateTime(2027, 1, 4),
        );
      },
    );

    test('maps every aging bucket from its wire key', () async {
      final repository = _repositoryWith(
        (_) async => okJson(
          pageJson(
            items: [
              summaryJson(
                buckets: bucketsJson(
                  current: '1.00',
                  d1: '2.00',
                  d2: '3.00',
                  d3: '4.00',
                  d4: '5.00',
                ),
              ),
            ],
            total: 1,
          ),
        ),
      );

      final page = await repository.list(
        sort: AccountsSort.owed,
        overdueOnly: false,
        skip: 0,
        limit: 50,
      );

      final buckets = page.items.single.buckets;
      expect(buckets.current, Decimal.parse('1.00'));
      expect(buckets.days1to30, Decimal.parse('2.00'));
      expect(buckets.days31to60, Decimal.parse('3.00'));
      expect(buckets.days61to90, Decimal.parse('4.00'));
      expect(buckets.over90, Decimal.parse('5.00'));
    });

    test(
      'keeps the nullable fields null for a customer with no limit',
      () async {
        final repository = _repositoryWith(
          (_) async =>
              okJson(pageJson(items: [noLimitSummaryJson()], total: 1)),
        );

        final row = (await repository.list(
          sort: AccountsSort.owed,
          overdueOnly: false,
          skip: 0,
          limit: 50,
        )).items.single;

        expect(row.creditLimit, isNull);
        expect(row.creditDays, isNull);
        expect(row.utilization, isNull);
        expect(row.availableCredit, isNull);
        expect(row.salesAgentName, isNull);
        expect(row.overLimit, isFalse);
      },
    );

    test('sends every filter, and omits "overdue" when it is off', () async {
      final requests = <RequestOptions>[];
      final repository = _repositoryWith((options) async {
        requests.add(options);
        return okJson(pageJson());
      });

      await repository.list(
        sort: AccountsSort.overdue,
        overdueOnly: true,
        partyId: 7,
        salesAgentId: 3,
        facilityId: 51,
        skip: 100,
        limit: 50,
      );
      expect(requests.last.path, endsWith('/accounts-receivable'));
      expect(requests.last.queryParameters, {
        'party': 7,
        'overdue': true,
        'facility': 51,
        'sales_agent': 3,
        'sort': 'overdue',
        'skip': 100,
        'limit': 50,
      });

      await repository.list(
        sort: AccountsSort.owed,
        overdueOnly: false,
        skip: 0,
        limit: 50,
      );
      expect(requests.last.queryParameters, {
        'sort': 'owed',
        'skip': 0,
        'limit': 50,
      });
    });

    test('clamps the limit to the server ceiling of 200', () async {
      final requests = <RequestOptions>[];
      final repository = _repositoryWith((options) async {
        requests.add(options);
        return okJson(pageJson());
      });

      await repository.list(
        sort: AccountsSort.owed,
        overdueOnly: false,
        skip: 0,
        limit: 1000,
      );

      expect(requests.single.queryParameters['limit'], 200);
    });

    test('a facility refusal keeps its code and resource', () async {
      final repository = _repositoryWith((_) async => otherFacilityRefusal());

      await expectLater(
        repository.list(
          sort: AccountsSort.owed,
          overdueOnly: false,
          facilityId: 99,
          skip: 0,
          limit: 50,
        ),
        throwsA(
          isA<AppError>()
              .having(
                (e) => e.problem?.code,
                'code',
                api.ErrorCode.facilityPeriodOtherFacility,
              )
              .having(
                (e) => e.problem?.params['resource'],
                'resource',
                'receivable',
              ),
        ),
      );
    });

    test('an unparseable amount is a mapping error, never a guess', () async {
      final repository = _repositoryWith(
        (_) async =>
            okJson(pageJson(items: [summaryJson(owed: 'abc')], total: 1)),
      );

      await expectLater(
        repository.list(
          sort: AccountsSort.owed,
          overdueOnly: false,
          skip: 0,
          limit: 50,
        ),
        throwsA(isA<AppError>()),
      );
    });
  });

  group('account', () {
    test('maps the figures, the open orders and the payments', () async {
      final requests = <RequestOptions>[];
      final repository = _repositoryWith((options) async {
        requests.add(options);
        return okJson(detailJson());
      });

      final account = await repository.account(customerId: 7);

      expect(requests.single.path, endsWith('/accounts-receivable/7'));
      expect(requests.single.queryParameters, isEmpty);
      expect(account.summary.partyId, 7);

      final order = account.documents.single;
      expect(order.id, 881);
      expect(order.folio, 'CEN-881');
      expect(order.dueDate, DateTime(2026, 9, 13));
      expect(order.daysPastDue, 77);
      expect(order.bucket, AgingBucket.days61to90);
      expect(order.facilityCode, 'CEN');
      expect(order.salespersonId, 3);
      expect(order.salespersonName, isNull);
      expect(order.linked.single.label, 'A-1204');
      expect(order.currency, Currency.mxn);
      expect(order.total, Decimal.parse('20000.00'));
      expect(order.balance, Decimal.parse('10000.00'));
      // The server's own invariant, preserved through the mapping (SC-002).
      expect(order.total - order.deductions - order.applied, order.balance);

      final payment = account.payments.single;
      expect(payment.id, 4410);
      expect(payment.methodCode, 3);
      expect(payment.currency, Currency.mxn);
      expect(payment.unapplied, Decimal.parse('1500.00'));
    });

    test(
      'the folio is #id when the serial or facility code is missing',
      () async {
        final repository = _repositoryWith(
          (_) async => okJson(
            detailJson(
              documents: [
                documentJson(id: 5, serial: null),
                documentJson(id: 6, facilityCode: null),
              ],
            ),
          ),
        );

        final account = await repository.account(customerId: 7);

        expect(account.documents.map((d) => d.folio), ['#5', '#6']);
      },
    );

    test(
      'maps the server\'s salesperson name, and null from an older server',
      () async {
        final repository = _repositoryWith(
          (_) async => okJson(
            detailJson(
              documents: [
                documentJson(id: 5, salespersonName: 'Ana López'),
                documentJson(id: 6),
              ],
            ),
          ),
        );

        final documents = (await repository.account(customerId: 7)).documents;

        expect(documents.first.salespersonName, 'Ana López');
        expect(documents.last.salespersonName, isNull);
        expect(documents.last.salespersonId, 3);
      },
    );

    test('an unknown bucket is kept raw instead of guessed', () async {
      final repository = _repositoryWith(
        (_) async =>
            okJson(detailJson(documents: [documentJson(bucket: '120+')])),
      );

      final order = (await repository.account(customerId: 7)).documents.single;

      expect(order.bucket, AgingBucket.unknown);
      expect(order.bucketWire, '120+');
    });

    test(
      'maps a dollar order, and a missing due date and payment method',
      () async {
        final repository = _repositoryWith(
          (_) async => okJson(
            detailJson(
              documents: [documentJson(currency: 1, dueDate: null)],
              payments: [paymentJson(method: null, currency: 1)],
            ),
          ),
        );

        final account = await repository.account(customerId: 7);

        expect(account.documents.single.currency, Currency.usd);
        expect(account.documents.single.dueDate, isNull);
        expect(account.payments.single.currency, Currency.usd);
        expect(account.payments.single.methodCode, isNull);
      },
    );

    test('a missing customer answers as an AppError with its code', () async {
      final repository = _repositoryWith(
        (_) async => okJson({
          'type': 'about:blank',
          'title': 'Not Found',
          'status': 404,
          'code': 'resource.not_found',
          'params': {'resource': 'customer', 'id': 99},
        }, 404),
      );

      await expectLater(
        repository.account(customerId: 99),
        throwsA(
          isA<AppError>().having(
            (e) => e.problem?.code,
            'code',
            api.ErrorCode.resourcePeriodNotFound,
          ),
        ),
      );
    });
  });

  group('emailStatement', () {
    test(
      'sends contact ids and typed addresses apart, and maps the receipt',
      () async {
        final requests = <RequestOptions>[];
        final repository = _repositoryWith((options) async {
          requests.add(options);
          return okJson({
            'sent_at': '2026-11-29T11:42:00',
            'to': ['mariana@example.test', 'contador@example.test'],
          });
        });

        final receipt = await repository.emailStatement(
          customerId: 7,
          contactIds: [11],
          to: ['contador@example.test'],
        );

        final request = requests.single;
        expect(request.method, 'POST');
        expect(
          request.path,
          endsWith('/accounts-receivable/7/statement/email'),
        );
        final body = request.data is String
            ? jsonDecode(request.data as String)
            : request.data;
        expect(body, {
          'contacts': [11],
          'to': ['contador@example.test'],
        });
        expect(receipt.recipients, [
          'mariana@example.test',
          'contador@example.test',
        ]);
        expect(receipt.sentAt, DateTime(2026, 11, 29, 11, 42));
      },
    );

    test('a refusal keeps its code (no mailer configured)', () async {
      final repository = _repositoryWith(
        (_) async => okJson({
          'type': 'about:blank',
          'title': 'Service Unavailable',
          'status': 503,
          'code': 'email.not_configured',
        }, 503),
      );

      await expectLater(
        repository.emailStatement(
          customerId: 7,
          contactIds: const [],
          to: ['a@example.test'],
        ),
        throwsA(
          isA<AppError>().having(
            (e) => e.problem?.code,
            'code',
            api.ErrorCode.emailPeriodNotConfigured,
          ),
        ),
      );
    });
  });
}
