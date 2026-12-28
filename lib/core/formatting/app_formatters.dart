import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:mbe_ui/core/config/formatting_settings.dart';

/// The single point every screen reaches through to format a value for
/// display (spec 028 FR-001/FR-002; contracts/formatting-surface.md).
/// Supersedes `MoneyFormatters` and the display helpers in
/// `features/sales/domain/money.dart` — no other file constructs a
/// `DateFormat`/`NumberFormat` or calls `toStringAsFixed` for display
/// (enforced by `test/unit/core/formatting_guard_test.dart`).
///
/// Built once from the resolved locale and the deployment's
/// [FormattingSettings], then resolved **once per build** via
/// `formattersProvider` and closed over — never reconstructed per cell
/// (research.md R1).
class AppFormatters {
  AppFormatters({required Locale locale, required FormattingSettings settings})
    : display = DisplayFormatters(locale: locale, settings: settings),
      field = FieldFormatters(settings: settings);

  /// Read-only rendering: currency, percent, date, date-time, quantity.
  /// Carries symbols, fixed decimals, locale separators — never round-trips.
  final DisplayFormatters display;

  /// Editable-field rendering: price, rate, quantity. No currency symbol;
  /// each has a `parse*` inverse (contracts/formatting-surface.md).
  final FieldFormatters field;
}

/// The placeholder every formatter renders for `null` or unparseable input,
/// replacing the three behaviors that disagreed before this feature: a
/// formatted zero (`MoneyFormatters`), the raw input unchanged (`money.dart`),
/// and a hand-written `'—'` (`cash_sessions_screen.dart`).
const emptyValuePlaceholder = '—';

/// `display.*` — read-only rendering (contracts/formatting-surface.md).
class DisplayFormatters {
  DisplayFormatters({
    required Locale locale,
    required FormattingSettings settings,
  }) : _settings = settings,
       _currency = NumberFormat.currency(
         locale: locale.toString(),
         symbol: settings.currencySymbol,
         decimalDigits: settings.currencyDecimalDigits,
       ),
       _percent = NumberFormat.decimalPatternDigits(
         locale: locale.toString(),
         decimalDigits: settings.percentDecimalDigits,
       ),
       _times = NumberFormat.decimalPatternDigits(
         locale: locale.toString(),
         decimalDigits: 2,
       ),
       _date = DateFormat(settings.datePattern, locale.toString()),
       _dateTime = DateFormat(settings.dateTimePattern, locale.toString()),
       _count = NumberFormat.decimalPattern(locale.toString()),
       _monthYear = DateFormat.yMMMM(locale.toString()),
       _monthName = DateFormat.LLLL(locale.toString());

  final FormattingSettings _settings;
  final NumberFormat _currency;
  final NumberFormat _percent;
  final NumberFormat _times;
  final DateFormat _date;
  final DateFormat _dateTime;
  final NumberFormat _count;
  final DateFormat _monthYear;
  final DateFormat _monthName;

  /// A monetary amount, e.g. `"120.5"` → `"$120.50"` (defaults). `null` or
  /// unparseable → [emptyValuePlaceholder].
  String currency(String? value) {
    if (value == null) return emptyValuePlaceholder;
    final parsed = Decimal.tryParse(value);
    if (parsed == null) return emptyValuePlaceholder;
    return _currency.format(parsed.toDouble());
  }

  /// A stored rate as a percentage with symbol, e.g. `"0.16"` → `"16.00 %"`
  /// (defaults) — two decimals always, so a column of rates reads aligned
  /// rather than a ragged mix of `16` and `7.5`. `null` or unparseable →
  /// [emptyValuePlaceholder].
  ///
  /// ⚠ Deliberately **not** `NumberFormat.percentPattern`, which renders a
  /// bare `16%` with no configurable decimal count. That was one of the two
  /// disagreeing percent behaviors this surface exists to unify — this
  /// method keeps `money.dart`'s `"16.00 %"` shape, the one `.env.template`
  /// documents (research.md R4).
  String percent(String? value) {
    if (value == null) return emptyValuePlaceholder;
    final parsed = Decimal.tryParse(value);
    if (parsed == null) return emptyValuePlaceholder;
    final asPercent = (parsed * Decimal.fromInt(100)).toDouble();
    return '${_percent.format(asPercent)} %';
  }

  /// How many times over, with two decimals, e.g. `"0.4091"` → `"0.41×"`.
  /// `null` or unparseable → [emptyValuePlaceholder].
  String times(String? value) {
    final parsed = value == null ? null : Decimal.tryParse(value);
    if (parsed == null) return emptyValuePlaceholder;
    return '${_times.format(parsed.toDouble())}×';
  }

  /// A difference of two rates as unsigned percentage points, with
  /// [percent]'s scaling and decimals and no `%` sign, e.g. `"-0.0110"` →
  /// `"1.10"` (the caller shows the sign and the unit). `null` or
  /// unparseable → [emptyValuePlaceholder].
  String percentPoints(String? fraction) {
    if (fraction == null) return emptyValuePlaceholder;
    final parsed = Decimal.tryParse(fraction);
    if (parsed == null) return emptyValuePlaceholder;
    return _percent.format((parsed.abs() * Decimal.fromInt(100)).toDouble());
  }

  /// A date, e.g. `2026-08-17` (ISO default). `null` → [emptyValuePlaceholder].
  String date(DateTime? value) {
    if (value == null) return emptyValuePlaceholder;
    return _date.format(value);
  }

  /// A date plus time-of-day, e.g. `2026-08-17 14:30` (ISO default). `null`
  /// → [emptyValuePlaceholder].
  String dateTime(DateTime? value) {
    if (value == null) return emptyValuePlaceholder;
    return _dateTime.format(value);
  }

  /// A quantity with trailing zeros dropped and the locale's separators, e.g.
  /// `"3.0000"` → `"3"`, `"12500.5000"` → `"12,500.5"`. `null` or unparseable → [emptyValuePlaceholder].
  ///
  /// [FormattingSettings.quantityDecimalDigits] `0` (the default) means
  /// "natural precision, trailing zeros dropped, never rounded" — today's
  /// exact behavior. A value greater than `0` caps the shown precision at
  /// that many decimals (still with trailing zeros dropped within the cap),
  /// for a deployment whose quantities carry unreasonably long precision.
  ///
  /// For reading only: a field to edit takes [FieldFormatters.quantity], whose
  /// text parses back (#508).
  String quantity(String? value) {
    final plain = _formatQuantity(value, _settings.quantityDecimalDigits);
    if (plain == emptyValuePlaceholder) return plain;
    final [whole, ...fraction] = plain.split('.');
    return [
      whole.replaceAllMapped(_thousands, (_) => _count.symbols.GROUP_SEP),
      ...fraction,
    ].join(_count.symbols.DECIMAL_SEP);
  }

  /// Every position in a run of digits with a multiple of three after it.
  static final _thousands = RegExp(r'\B(?=(\d{3})+$)');

  /// A whole-number count with locale grouping, e.g. `4312` → `"4,312"`
  /// (en, es-MX). Not [quantity], which takes a decimal string — this is the
  /// only formatter here for a plain integer (specs/034-price-list-retirement-ui research.md R3). A count
  /// is always present or its row isn't rendered, so there is no `null`
  /// case and no [emptyValuePlaceholder].
  String count(int value) => _count.format(value);

  /// A month and year in the locale's own form, e.g. `"octubre de 2026"`
  /// (es) / `"October 2026"` (en). Spanish keeps the month lowercase, so the
  /// default reads right inside a sentence; [capitalize] uppercases the first
  /// letter for a title, a table cell or the start of a sentence
  /// (`"Octubre de 2026"`). A [month] outside 1-12 →
  /// [emptyValuePlaceholder].
  String monthYear(int year, int month, {bool capitalize = false}) {
    if (month < 1 || month > 12) return emptyValuePlaceholder;
    final text = _monthYear.format(DateTime(year, month));
    return capitalize ? text[0].toUpperCase() + text.substring(1) : text;
  }

  /// A month's name on its own, in its stand-alone form, e.g. `"octubre"`
  /// (es) / `"October"` (en), for a month picker that has its year beside
  /// it. [capitalize] as in [monthYear]. A [month] outside 1-12 →
  /// [emptyValuePlaceholder].
  String monthName(int month, {bool capitalize = false}) {
    if (month < 1 || month > 12) return emptyValuePlaceholder;
    final text = _monthName.format(DateTime(2000, month));
    return capitalize ? text[0].toUpperCase() + text.substring(1) : text;
  }

  /// Shared by [quantity], which then adds the locale's separators, and
  /// [FieldFormatters.quantity] (data-model.md §2.1/§2.2).
  static String _formatQuantity(String? value, int decimalDigits) {
    if (value == null) return emptyValuePlaceholder;
    final parsed = Decimal.tryParse(value);
    if (parsed == null) return emptyValuePlaceholder;
    if (decimalDigits <= 0) return parsed.toString();
    return Decimal.parse(parsed.toStringAsFixed(decimalDigits)).toString();
  }
}

/// `field.*` — editable-field rendering, with inverses
/// (contracts/formatting-surface.md). No currency symbol; nothing a caller
/// would have to type around or that would break re-parsing.
@immutable
class FieldFormatters {
  const FieldFormatters({required FormattingSettings settings})
    : _settings = settings;

  final FormattingSettings _settings;

  /// A unit price at [FormattingSettings.currencyDecimalDigits] decimals
  /// (`2` by default): `"50.0000000"` → `"50.00"`. Not currency — this feeds
  /// an editable field, where a symbol prefix would have to be typed around;
  /// [DisplayFormatters.currency] stays the choice for read-only amounts.
  ///
  /// ⚠ Rounds to the configured precision. The round-trip guarantee
  /// (`parsePrice(price(v)) == v`) holds for the domain's real values,
  /// which never carry genuine precision beyond [FormattingSettings.currencyDecimalDigits]
  /// — a wire string like `"50.0000000"` pads with trailing zeros, it does
  /// not carry seven significant decimal digits. If a value ever did exceed
  /// that precision, this method would round it for *display*, but the
  /// caller must still send back the original unrounded value when the user
  /// has not edited the field (spec.md Edge Cases) — that is a UI-level
  /// rule this formatter cannot enforce on its own.
  String price(String value) =>
      _formatFixed(value, _settings.currencyDecimalDigits);

  /// Inverse of [price]. Returns `null` for input it cannot read, so the
  /// caller rejects the edit rather than sending nonsense.
  String? parsePrice(String value) => _parseFixed(value);

  /// A stored rate rendered as the percentage the cashier thinks in, full
  /// precision, no rounding, no `%` suffix: `"0.1600"` → `"16"`,
  /// `"0.075"` → `"7.5"`. Rates are stored `0 ≤ r ≤ 1`; every label in the
  /// capture grid reads `%`, so the two must not disagree.
  String rate(String value) {
    final parsed = Decimal.tryParse(value.trim());
    if (parsed == null) return value;
    return (parsed * Decimal.fromInt(100)).toString();
  }

  /// Inverse of [rate]: `"16"` → `"0.16"`. Returns `null` for input it
  /// cannot read, so the caller rejects the edit rather than sending
  /// nonsense — the behavior `parsePercentAsRate` already had.
  String? parseRate(String value) {
    final parsed = Decimal.tryParse(value.trim());
    if (parsed == null) return null;
    return (parsed / Decimal.fromInt(100))
        .toDecimal(scaleOnInfinitePrecision: 6)
        .toString();
  }

  /// A quantity with trailing zeros dropped — the digits of
  /// [DisplayFormatters.quantity] without grouping, so it parses back; no `—`
  /// placeholder, since a field being edited is never null.
  String quantity(String value) =>
      DisplayFormatters._formatQuantity(value, _settings.quantityDecimalDigits);

  /// Inverse of [quantity]. Returns `null` for input it cannot read.
  String? parseQuantity(String value) {
    final parsed = Decimal.tryParse(value.trim());
    if (parsed == null) return null;
    return parsed.toString();
  }

  String _formatFixed(String value, int decimalDigits) {
    final parsed = Decimal.tryParse(value);
    if (parsed == null) return value;
    return parsed.toStringAsFixed(decimalDigits);
  }

  String? _parseFixed(String value) {
    final parsed = Decimal.tryParse(value.trim());
    if (parsed == null) return null;
    return parsed.toString();
  }
}
