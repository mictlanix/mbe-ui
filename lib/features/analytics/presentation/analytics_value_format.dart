import 'package:decimal/decimal.dart';

import 'package:mbe_ui/core/formatting/app_formatters.dart';
import 'package:mbe_ui/core/widgets/kpi_tiles.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_figures.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

// Every figure is the server's, formatted, never recomputed (FR-012, research
// R10). Decimal strings are read with `Decimal`, never through `double`.

/// The units of the three KPI keys that aren't catalog measures.
const Map<String, MeasureUnit> _kpiFallbackUnits = {
  'collected_today': MeasureUnit.money,
  'stock_value': MeasureUnit.money,
  'dso': MeasureUnit.days,
};

/// A KPI's unit: the catalog measure with the same key, else its fixed
/// fallback, else [MeasureUnit.unknown] (data-model §Measure units).
MeasureUnit unitForKpi(String key, Map<String, MeasureUnit> catalog) =>
    catalog[key] ?? _kpiFallbackUnits[key] ?? MeasureUnit.unknown;

/// [value] formatted by [unit]; null or unreadable shows
/// [emptyValuePlaceholder]. An unknown unit formats as a quantity.
String formatValue(
  AppFormatters fmt,
  AppLocalizations l10n,
  MeasureUnit unit,
  String? value,
) {
  if (value == null) return emptyValuePlaceholder;
  return switch (unit) {
    MeasureUnit.money => fmt.display.currency(value),
    MeasureUnit.ratio => fmt.display.percent(value),
    MeasureUnit.count => _count(fmt, value),
    MeasureUnit.quantity || MeasureUnit.unknown => fmt.display.quantity(value),
    MeasureUnit.days => _days(fmt, l10n, value),
  };
}

/// A count arrives as a decimal string (`"1482.0000"`), so it is read with
/// `Decimal` and truncated, only to format it.
String _count(AppFormatters fmt, String value) {
  final parsed = Decimal.tryParse(value);
  if (parsed == null) return emptyValuePlaceholder;
  return fmt.display.count(parsed.truncate().toBigInt().toInt());
}

String _days(AppFormatters fmt, AppLocalizations l10n, String value) {
  final quantity = fmt.display.quantity(value);
  return quantity == emptyValuePlaceholder
      ? quantity
      : l10n.analyticsDays(quantity);
}

/// The KPI's change against the comparison, or null when there is nothing to
/// draw: no comparison (FR-010), or no readable change.
///
/// A ratio shows `change` (a difference of fractions) in percentage points;
/// every other unit shows `change_pct` as a percentage. The text is the
/// unsigned magnitude and the direction the received string's sign: the app
/// compares nothing itself (FR-012).
KpiChange? kpiChange(
  AppFormatters fmt,
  AppLocalizations l10n,
  MeasureUnit unit,
  KpiFigure kpi,
) {
  if (kpi.comparison == null) return null;
  final ratio = unit == MeasureUnit.ratio;
  final raw = ratio ? kpi.change : kpi.changePct;
  final parsed = raw == null ? null : Decimal.tryParse(raw);
  if (parsed == null) return null;
  return KpiChange(
    text: ratio
        ? l10n.analyticsChangePoints(fmt.display.percentPoints(raw))
        : fmt.display.percent(parsed.abs().toString()),
    direction: switch (parsed.sign) {
      > 0 => KpiChangeDirection.up,
      < 0 => KpiChangeDirection.down,
      _ => KpiChangeDirection.flat,
    },
  );
}

/// A file's size in KB, or in MB from a megabyte up (spec 092). Whole units
/// through the formatters; a file under 1 KB reads "1 KB".
String formatFileSize(AppLocalizations l10n, AppFormatters fmt, int bytes) {
  const kb = 1024;
  const mb = 1024 * 1024;
  if (bytes >= mb) return l10n.fileSizeMb(fmt.display.count(bytes ~/ mb));
  final kilobytes = bytes <= kb ? 1 : (bytes + kb ~/ 2) ~/ kb;
  return l10n.fileSizeKb(fmt.display.count(kilobytes));
}
