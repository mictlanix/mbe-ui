import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/features/accounts/domain/apply_amount_rules.dart';

Decimal d(String v) => Decimal.parse(v);

ApplyAmountError? check(
  String text, {
  String balance = '10000.00',
  String unapplied = '1500.00',
}) => validateApplyAmount(text, balance: d(balance), unapplied: d(unapplied));

void main() {
  group('defaultApplyAmount', () {
    test('is the smaller of the balance and what is left of the payment', () {
      expect(defaultApplyAmount(d('10000.00'), d('1500.00')), d('1500.00'));
      expect(defaultApplyAmount(d('600.00'), d('1500.00')), d('600.00'));
    });

    test('is that amount when both are equal', () {
      expect(defaultApplyAmount(d('900.00'), d('900.00')), d('900.00'));
    });
  });

  group('parseApplyAmount', () {
    test('reads a plain decimal, with or without padding', () {
      expect(parseApplyAmount('1500'), d('1500'));
      expect(parseApplyAmount('  1500.50 '), d('1500.5'));
    });

    test('is null for blank text and for anything that is not a number', () {
      expect(parseApplyAmount(''), isNull);
      expect(parseApplyAmount('   '), isNull);
      expect(parseApplyAmount('abc'), isNull);
      expect(parseApplyAmount('12 34'), isNull);
    });

    test('refuses a thousands separator rather than guess its meaning', () {
      expect(parseApplyAmount('1,500.00'), isNull);
    });
  });

  group('validateApplyAmount', () {
    test('accepts an amount within both limits', () {
      expect(check('1000'), isNull);
      expect(check('0.01'), isNull);
    });

    test('accepts exactly each limit', () {
      expect(check('1500.00'), isNull);
      expect(check('900.00', balance: '900.00', unapplied: '5000.00'), isNull);
    });

    test('blank and non-numeric text are "empty"', () {
      expect(check(''), ApplyAmountError.empty);
      expect(check('abc'), ApplyAmountError.empty);
      expect(check('1,000'), ApplyAmountError.empty);
    });

    test('zero and below are "not positive"', () {
      expect(check('0'), ApplyAmountError.notPositive);
      expect(check('0.00'), ApplyAmountError.notPositive);
      expect(check('-5'), ApplyAmountError.notPositive);
    });

    test('more than two decimals is refused, even a tiny one', () {
      expect(check('1.001'), ApplyAmountError.tooManyDecimals);
      expect(check('0.001'), ApplyAmountError.tooManyDecimals);
    });

    test('a trailing zero is not a third decimal', () {
      expect(check('1.500'), isNull);
    });

    test('above the balance names the balance', () {
      expect(
        check('1000.01', balance: '1000.00', unapplied: '5000.00'),
        ApplyAmountError.aboveBalance,
      );
    });

    test('above what is left of the payment names the payment', () {
      expect(check('1500.01'), ApplyAmountError.aboveUnapplied);
    });

    test('above both names the balance', () {
      expect(
        check('9000', balance: '1000.00', unapplied: '1500.00'),
        ApplyAmountError.aboveBalance,
      );
    });

    test('compares exactly, with no floating-point drift', () {
      // 0.1 + 0.2 style drift must not make 0.3 look above 0.30.
      expect(check('0.3', balance: '0.30', unapplied: '0.30'), isNull);
      expect(
        check('0.31', balance: '0.30', unapplied: '0.30'),
        ApplyAmountError.aboveBalance,
      );
    });
  });
}
