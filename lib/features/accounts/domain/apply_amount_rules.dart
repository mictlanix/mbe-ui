import 'package:decimal/decimal.dart';

/// Why an amount typed into "Aplicar pago" is refused (spec 083 FR-012,
/// data-model "Validation: apply amount"). Each has its own message.
enum ApplyAmountError {
  /// Blank, or not a number.
  empty,

  /// Zero or less.
  notPositive,

  /// More than 2 decimals.
  tooManyDecimals,

  /// More than the order's balance.
  aboveBalance,

  /// More than what is left of the payment.
  aboveUnapplied,
}

/// What the dialog proposes: the smaller of the order's [balance] and the
/// payment's [unapplied] amount. Both are the server's figures; this only
/// picks one.
Decimal defaultApplyAmount(Decimal balance, Decimal unapplied) =>
    balance <= unapplied ? balance : unapplied;

/// An amount as typed, or null when it is blank or not a number. Exact
/// decimals, never `double`. A thousands separator is not accepted: the
/// server's decimal string has none, and es-MX uses the comma for it.
Decimal? parseApplyAmount(String text) {
  final trimmed = text.trim();
  return trimmed.isEmpty ? null : Decimal.tryParse(trimmed);
}

/// Whether [text] may be applied to an order owing [balance] from a payment
/// with [unapplied] left, or what is wrong with it. Compared at 2 decimals.
/// When it is above both, the balance is the one named.
ApplyAmountError? validateApplyAmount(
  String text, {
  required Decimal balance,
  required Decimal unapplied,
}) {
  final value = parseApplyAmount(text);
  if (value == null) return ApplyAmountError.empty;
  if (value <= Decimal.zero) return ApplyAmountError.notPositive;
  if (value.scale > 2) return ApplyAmountError.tooManyDecimals;
  if (value > balance) return ApplyAmountError.aboveBalance;
  if (value > unapplied) return ApplyAmountError.aboveUnapplied;
  return null;
}
