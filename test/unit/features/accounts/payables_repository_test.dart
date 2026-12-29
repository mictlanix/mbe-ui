import 'dart:convert';

import 'package:decimal/decimal.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/features/accounts/data/payables_repository_impl.dart';
import 'package:mbe_ui/features/accounts/domain/accounts_filter.dart';
import 'package:mbe_ui/features/accounts/domain/entities/party_account.dart';

import 'payables_fixtures.dart';
import 'receivables_fixtures.dart';

PayablesRepositoryImpl _repositoryWith(
  Future<ResponseBody> Function(RequestOptions options) handler,
) => PayablesRepositoryImpl(fakeDio(handler));

void main() {
  group('list', () {
    test('maps a company-wide page, its totals and its cutoff', () async {
      final repository = _repositoryWith(
        (_) async => okJson(payablesPageJson()),
      );

      final page = await repository.list(
        sort: AccountsSort.owed,
        overdueOnly: false,
        skip: 0,
        limit: 50,
      );

      expect(page.total, 2);
      expect(page.scope.allFacilities, isTrue);
      expect(page.scope.facilityId, isNull);
      expect(page.cutoff, DateTime(2027, 1, 4));
      expect(page.totals!.owed, Decimal.parse('824450.00'));

      final first = page.items.first;
      expect(first.partyId, 318);
      expect(first.name, 'Aceros del Bajío');
      expect(first.salesAgentId, isNull);
      expect(first.salesAgentName, isNull);
      expect(first.credit, Decimal.parse('25000.00'));
      expect(first.net, Decimal.parse('615000.00'));
      expect(first.overLimit, isTrue);

      final noLimit = page.items.last;
      expect(noLimit.creditLimit, isNull);
      expect(noLimit.utilization, isNull);
      expect(noLimit.availableCredit, isNull);
      expect(noLimit.overLimit, isFalse);
    });

    test('before go-live the cutoff is null and nothing is listed', () async {
      final repository = _repositoryWith(
        (_) async => okJson(payablesPageJson(items: const [], cutoff: null)),
      );

      final page = await repository.list(
        sort: AccountsSort.owed,
        overdueOnly: false,
        skip: 0,
        limit: 50,
      );

      expect(page.cutoff, isNull);
      expect(page.items, isEmpty);
      expect(page.total, 0);
    });

    test(
      'sends the party, the sort and the paging, and nothing else',
      () async {
        final requests = <RequestOptions>[];
        final repository = _repositoryWith((options) async {
          requests.add(options);
          return okJson(payablesPageJson());
        });

        await repository.list(
          sort: AccountsSort.oldest,
          overdueOnly: true,
          partyId: 318,
          skip: 50,
          limit: 50,
        );

        final request = requests.single;
        expect(request.path, endsWith('/accounts-payable'));
        expect(request.queryParameters, {
          'party': 318,
          'overdue': true,
          'sort': 'oldest',
          'skip': 50,
          'limit': 50,
        });
        expect(request.queryParameters.containsKey('facility'), isFalse);
        expect(request.queryParameters.containsKey('sales_agent'), isFalse);
      },
    );

    test(
      'omits "overdue" when it is off and clamps the limit to 200',
      () async {
        final requests = <RequestOptions>[];
        final repository = _repositoryWith((options) async {
          requests.add(options);
          return okJson(payablesPageJson());
        });

        await repository.list(
          sort: AccountsSort.owed,
          overdueOnly: false,
          skip: 0,
          limit: 500,
        );

        expect(requests.single.queryParameters.containsKey('overdue'), isFalse);
        expect(requests.single.queryParameters['limit'], 200);
      },
    );

    test('an unparseable amount is a mapping error, never a guess', () async {
      final repository = _repositoryWith(
        (_) async => okJson(
          payablesPageJson(items: [supplierSummaryJson(owed: 'abc')], total: 1),
        ),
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
        return okJson(supplierDetailJson());
      });

      final account = await repository.account(supplierId: 318);

      expect(requests.single.path, endsWith('/accounts-payable/318'));
      expect(requests.single.queryParameters, isEmpty);
      expect(account.summary.partyId, 318);
      expect(account.documents, hasLength(3));

      final first = account.documents.first;
      expect(first.id, 412);
      expect(first.serial, isNull);
      expect(first.facilityId, isNull);
      expect(first.facilityCode, isNull);
      expect(first.salespersonId, isNull);
      expect(first.dueDate, DateTime(2027, 2, 14));
      expect(first.bucket, AgingBucket.days1to30);
      expect(first.linked.map((l) => l.label), ['CEN-88']);
      expect(first.deductions, Decimal.zero);
      expect(first.balance, Decimal.parse('220000.00'));

      final two = account.documents[1];
      expect(two.linked.map((l) => l.label), ['CEN-95', 'SUR-14']);
      expect(two.applied, Decimal.parse('80000.00'));

      final payment = account.payments.single;
      expect(payment.id, 212);
      expect(payment.methodCode, 3);
      expect(payment.unapplied, Decimal.parse('25000.00'));
    });

    test('an order with no confirmed receipt has no due date', () async {
      final repository = _repositoryWith(
        (_) async => okJson(supplierDetailJson()),
      );

      final account = await repository.account(supplierId: 318);

      final noReceipt = account.documents.last;
      expect(noReceipt.id, 447);
      expect(noReceipt.dueDate, isNull);
      expect(noReceipt.daysPastDue, 0);
      expect(noReceipt.bucket, AgingBucket.current);
      expect(noReceipt.linked, isEmpty);
    });

    test('a missing supplier answers as an AppError with its code', () async {
      final repository = _repositoryWith(
        (_) async => okJson({
          'type': 'about:blank',
          'title': 'Not Found',
          'status': 404,
          'code': 'resource.not_found',
          'params': {'resource': 'supplier', 'id': 99},
        }, 404),
      );

      await expectLater(
        repository.account(supplierId: 99),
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
            'sent_at': '2027-02-01T11:42:00',
            'to': ['ventas@example.test', 'contador@example.test'],
          });
        });

        final receipt = await repository.emailStatement(
          supplierId: 318,
          contactIds: [11],
          to: ['contador@example.test'],
        );

        final request = requests.single;
        expect(request.method, 'POST');
        expect(request.path, endsWith('/accounts-payable/318/statement/email'));
        final body = request.data is String
            ? jsonDecode(request.data as String)
            : request.data;
        expect(body, {
          'contacts': [11],
          'to': ['contador@example.test'],
        });
        expect(receipt.recipients, [
          'ventas@example.test',
          'contador@example.test',
        ]);
        expect(receipt.sentAt, DateTime(2027, 2, 1, 11, 42));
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
          supplierId: 318,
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
