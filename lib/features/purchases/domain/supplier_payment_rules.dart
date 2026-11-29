import 'package:decimal/decimal.dart';

import 'package:mbe_ui/features/purchases/domain/entities/supplier_payment.dart';

/// The server accepts 1 to 50 applications per request (spec 082 FR-008).
const maxApplicationsPerRequest = 50;

/// An amount the user typed: above 0 and at most 2 decimals, else null.
/// Compared at 2 decimals with `Decimal`, never `double` (research R8).
Decimal? parseAmount(String text) {
  final value = Decimal.tryParse(text.trim());
  if (value == null || value <= Decimal.zero || value.scale > 2) return null;
  return value;
}

/// Spreads [amount] over [orders] in the order given, each up to its balance,
/// until [amount] runs out. Orders that get nothing are left out.
Map<int, Decimal> spreadOldestFirst(
  Decimal amount,
  List<SupplierBalanceOrder> orders,
) {
  final spread = <int, Decimal>{};
  var left = amount;
  for (final order in orders) {
    if (left <= Decimal.zero) break;
    if (order.balance <= Decimal.zero) continue;
    final share = left < order.balance ? left : order.balance;
    spread[order.orderId] = share;
    left -= share;
  }
  return spread;
}

/// Why one row's amount is refused.
enum ApplicationRowError {
  /// Not above 0, or more than 2 decimals, or not a number.
  invalid,

  /// More than that order's balance.
  aboveBalance,
}

/// Why the whole set is refused.
enum ApplicationFooterError {
  /// The applied total is more than the bound (the payment amount when
  /// recording, its credit when applying).
  aboveBound,

  /// More than [maxApplicationsPerRequest] rows.
  tooMany,
}

/// The outcome of checking a form's per-order amounts.
class ApplicationsCheck {
  const ApplicationsCheck({
    required this.amounts,
    required this.applied,
    required this.rowErrors,
    required this.footerError,
  });

  /// The non-blank rows that parsed, by order id, in the table's order.
  final Map<int, Decimal> amounts;

  /// The sum of [amounts].
  final Decimal applied;

  /// One error per refused row. A blank row is not applied and has no error.
  final Map<int, ApplicationRowError> rowErrors;
  final ApplicationFooterError? footerError;

  bool get isValid => rowErrors.isEmpty && footerError == null;
}

/// Checks the per-order amounts typed in the orders block. [typed] is each
/// order's text by id (a blank or missing entry is not applied). [bound] is
/// the payment amount when recording and the payment's credit when applying;
/// pass null while the payment amount isn't valid yet to skip that check.
ApplicationsCheck validateApplications({
  required Map<int, String> typed,
  required List<SupplierBalanceOrder> orders,
  required Decimal? bound,
}) {
  final amounts = <int, Decimal>{};
  final rowErrors = <int, ApplicationRowError>{};
  var applied = Decimal.zero;
  for (final order in orders) {
    final text = (typed[order.orderId] ?? '').trim();
    if (text.isEmpty) continue;
    final value = parseAmount(text);
    if (value == null) {
      rowErrors[order.orderId] = ApplicationRowError.invalid;
    } else if (value > order.balance) {
      rowErrors[order.orderId] = ApplicationRowError.aboveBalance;
    } else {
      amounts[order.orderId] = value;
      applied += value;
    }
  }
  ApplicationFooterError? footer;
  if (amounts.length + rowErrors.length > maxApplicationsPerRequest) {
    footer = ApplicationFooterError.tooMany;
  } else if (bound != null && applied > bound) {
    footer = ApplicationFooterError.aboveBound;
  }
  return ApplicationsCheck(
    amounts: amounts,
    applied: applied,
    rowErrors: rowErrors,
    footerError: footer,
  );
}
