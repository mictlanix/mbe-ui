import 'package:mbe_ui/core/formatting/app_formatters.dart';
import 'package:mbe_ui/features/analytics/domain/entities/saved_view.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// The name of a period key in the period dropdown and the list (spec 092).
String viewPeriodKeyLabel(AppLocalizations l10n, ViewPeriodKey key) =>
    switch (key) {
      ViewPeriodKey.today => l10n.analyticsPeriodToday,
      ViewPeriodKey.yesterday => l10n.savedViewPeriodYesterday,
      ViewPeriodKey.thisWeek => l10n.analyticsPeriodThisWeek,
      ViewPeriodKey.thisMonth => l10n.analyticsPeriodThisMonth,
      ViewPeriodKey.thisQuarter => l10n.savedViewPeriodThisQuarter,
      ViewPeriodKey.thisYear => l10n.analyticsPeriodThisYear,
      ViewPeriodKey.lastWeek => l10n.savedViewPeriodLastWeek,
      ViewPeriodKey.lastMonth => l10n.analyticsPeriodLastMonth,
      ViewPeriodKey.lastQuarter => l10n.savedViewPeriodLastQuarter,
      ViewPeriodKey.lastYear => l10n.savedViewPeriodLastYear,
      ViewPeriodKey.lastNDays => l10n.savedViewPeriodLastNDays,
      ViewPeriodKey.fixed => l10n.savedViewPeriodFixed,
    };

/// A saved period as the list shows it: the key's name, "Últimos N días", or
/// the two dates through the formatters.
String viewPeriodLabel(
  AppLocalizations l10n,
  AppFormatters fmt,
  ViewPeriod period,
) => switch (period.key) {
  ViewPeriodKey.lastNDays when period.days != null =>
    l10n.savedViewPeriodLastNDaysValue(fmt.display.count(period.days!)),
  ViewPeriodKey.fixed when period.start != null && period.end != null =>
    l10n.savedViewPeriodFixedValue(
      fmt.display.date(period.start),
      fmt.display.date(period.end),
    ),
  _ => viewPeriodKeyLabel(l10n, period.key),
};

String savedViewKindLabel(AppLocalizations l10n, SavedViewKind kind) =>
    switch (kind) {
      SavedViewKind.report => l10n.savedViewKindReport,
      SavedViewKind.dashboard => l10n.savedViewKindDashboard,
      SavedViewKind.detail => l10n.savedViewKindDetail,
      SavedViewKind.customer => l10n.savedViewKindCustomer,
    };

/// Why a view would no longer open, from the refusal's code.
String viewProblemLabel(AppLocalizations l10n, String code) =>
    code == 'analytics.period_invalid'
    ? l10n.savedViewProblemPeriod
    : l10n.savedViewProblemDefinition;
