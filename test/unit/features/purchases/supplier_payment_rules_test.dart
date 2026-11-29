import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/features/purchases/domain/entities/supplier_payment.dart';
import 'package:mbe_ui/features/purchases/domain/supplier_payment_rules.dart';

Decimal d(String v) => Decimal.parse(v);

SupplierBalanceOrder order(int id, String balance) => SupplierBalanceOrder(
  orderId: id,
  confirmed: DateTime(2026, 1, id),
  total: d(balance),
  applied: Decimal.zero,
  balance: d(balance),
);

void main() {
  group('parseAmount', () {
    test('accepts an amount above 0 with at most 2 decimals', () {
      expect(parseAmount('10'), d('10'));
      expect(parseAmount(' 10.5 '), d('10.5'));
      expect(parseAmount('0.01'), d('0.01'));
    });

    test('refuses 0, negatives, 3 decimals and text', () {
      expect(parseAmount('0'), isNull);
      expect(parseAmount('-1'), isNull);
      expect(parseAmount('1.234'), isNull);
      expect(parseAmount('abc'), isNull);
      expect(parseAmount(''), isNull);
    });
  });

  group('spreadOldestFirst', () {
    final orders = [order(1, '100'), order(2, '50'), order(3, '25')];

    test('fills each order in turn up to its balance', () {
      expect(spreadOldestFirst(d('120'), orders), {1: d('100'), 2: d('20')});
    });

    test('an exact fit leaves the next order out', () {
      expect(spreadOldestFirst(d('100'), orders), {1: d('100')});
    });

    test('an amount above every balance fills them all', () {
      expect(spreadOldestFirst(d('500'), orders), {
        1: d('100'),
        2: d('50'),
        3: d('25'),
      });
    });

    test('a small amount goes to the first order only', () {
      expect(spreadOldestFirst(d('0.01'), orders), {1: d('0.01')});
    });

    test('no orders spreads nothing', () {
      expect(spreadOldestFirst(d('10'), const []), isEmpty);
    });
  });

  group('validateApplications', () {
    final orders = [order(1, '100'), order(2, '50')];

    test('sums the typed rows and ignores blanks', () {
      final check = validateApplications(
        typed: {1: '60', 2: ' '},
        orders: orders,
        bound: d('100'),
      );
      expect(check.isValid, isTrue);
      expect(check.amounts, {1: d('60')});
      expect(check.applied, d('60'));
    });

    test('flags a row above its order balance', () {
      final check = validateApplications(
        typed: {2: '50.01'},
        orders: orders,
        bound: d('500'),
      );
      expect(check.rowErrors, {2: ApplicationRowError.aboveBalance});
      expect(check.amounts, isEmpty);
    });

    test('flags a row that is not a valid amount', () {
      final check = validateApplications(
        typed: {1: '0', 2: '1.234'},
        orders: orders,
        bound: d('500'),
      );
      expect(check.rowErrors, {
        1: ApplicationRowError.invalid,
        2: ApplicationRowError.invalid,
      });
    });

    test('flags a total above the bound', () {
      final check = validateApplications(
        typed: {1: '100', 2: '50'},
        orders: orders,
        bound: d('120'),
      );
      expect(check.footerError, ApplicationFooterError.aboveBound);
      expect(check.applied, d('150'));
    });

    test('a total equal to the bound is valid', () {
      final check = validateApplications(
        typed: {1: '100', 2: '20'},
        orders: orders,
        bound: d('120'),
      );
      expect(check.isValid, isTrue);
    });

    test('skips the bound check while the bound is unknown', () {
      final check = validateApplications(
        typed: {1: '100'},
        orders: orders,
        bound: null,
      );
      expect(check.footerError, isNull);
    });

    test('refuses more than 50 rows', () {
      final many = [for (var i = 1; i <= 51; i++) order(i, '1')];
      final check = validateApplications(
        typed: {for (final o in many) o.orderId: '1'},
        orders: many,
        bound: d('1000'),
      );
      expect(check.footerError, ApplicationFooterError.tooMany);
    });

    test('exactly 50 rows is allowed', () {
      final many = [for (var i = 1; i <= 50; i++) order(i, '1')];
      final check = validateApplications(
        typed: {for (final o in many) o.orderId: '1'},
        orders: many,
        bound: d('1000'),
      );
      expect(check.isValid, isTrue);
    });
  });
}
