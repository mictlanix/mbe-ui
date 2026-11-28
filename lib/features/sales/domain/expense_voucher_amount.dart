import 'package:decimal/decimal.dart';

/// Checks a voucher line's amount before it is sent (spec 081 US1 #6): a
/// decimal above 0 with at most 2 decimals, written with a dot like every
/// other amount field in the app. Returns the parsed value, or `null` when
/// the text is not acceptable (the server would refuse it with a 422).
Decimal? validateVoucherAmount(String text) {
  final parsed = Decimal.tryParse(text.trim());
  if (parsed == null || parsed <= Decimal.zero) return null;
  if (parsed.scale > 2) return null;
  return parsed;
}
