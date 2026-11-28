import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/features/sales/domain/expense_voucher_amount.dart';

void main() {
  group('validateVoucherAmount', () {
    test('accepts an amount above 0 with up to 2 decimals', () {
      expect(validateVoucherAmount('350'), Decimal.parse('350'));
      expect(validateVoucherAmount('350.5'), Decimal.parse('350.5'));
      expect(validateVoucherAmount('350.00'), Decimal.parse('350'));
      expect(validateVoucherAmount('0.01'), Decimal.parse('0.01'));
    });

    test('trims surrounding spaces', () {
      expect(validateVoucherAmount('  12.30 '), Decimal.parse('12.3'));
    });

    test('rejects empty, zero and negative amounts', () {
      expect(validateVoucherAmount(''), isNull);
      expect(validateVoucherAmount('   '), isNull);
      expect(validateVoucherAmount('0'), isNull);
      expect(validateVoucherAmount('0.00'), isNull);
      expect(validateVoucherAmount('-5'), isNull);
    });

    test('rejects more than 2 decimals', () {
      expect(validateVoucherAmount('1.234'), isNull);
      expect(validateVoucherAmount('0.001'), isNull);
    });

    test('rejects text and a comma decimal separator', () {
      expect(validateVoucherAmount('abc'), isNull);
      expect(validateVoucherAmount('1,5'), isNull);
      expect(validateVoucherAmount('1.5x'), isNull);
    });
  });
}
