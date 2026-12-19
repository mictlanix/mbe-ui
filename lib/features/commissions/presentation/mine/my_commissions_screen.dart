import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/core/formatting/formatters_provider.dart';
import 'package:mbe_ui/core/widgets/fact_strip_row.dart';
import 'package:mbe_ui/features/commissions/domain/entities/commission_analytics.dart';
import 'package:mbe_ui/features/commissions/domain/entities/commission_period.dart';
import 'package:mbe_ui/features/commissions/presentation/periods/commission_analytics_providers.dart';
import 'package:mbe_ui/features/commissions/presentation/periods/commission_analytics_section.dart';
import 'package:mbe_ui/features/commissions/presentation/periods/commission_export_button.dart';
import 'package:mbe_ui/features/commissions/presentation/periods/commission_period_status_chip.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

const myCommissionsPath = '/my-commissions';

/// `/my-commissions/:year/:month[?agrupar=...]` (spec 090 research R10).
String myCommissionsMonthPath(
  CommissionMonth month, {
  CommissionGroupBy? groupBy,
}) {
  final base = '$myCommissionsPath/${month.year}/${month.month}';
  return groupBy == null || groupBy == CommissionGroupBy.label
      ? base
      : '$base?agrupar=${groupBy.wire}';
}

/// The Mis comisiones routes. `/my-commissions` opens the current month; an
/// invalid year or month, or one after the current month, does the same.
/// Gated by [CommissionAgentGate] through the router's prefix rule.
GoRoute myCommissionsRoute() => GoRoute(
  path: myCommissionsPath,
  redirect: (context, state) => state.uri.path == myCommissionsPath
      ? myCommissionsMonthPath(_currentMonth())
      : null,
  routes: [
    GoRoute(
      path: ':year/:month',
      redirect: (context, state) => _monthOf(state) == null
          ? myCommissionsMonthPath(_currentMonth())
          : null,
      builder: (context, state) => MyCommissionsScreen(
        month: _monthOf(state)!,
        groupBy: CommissionGroupBy.fromWire(
          state.uri.queryParameters['agrupar'],
          // The agent grouping is not offered here: the default is Etiqueta.
          agentChosen: true,
        ),
      ),
    ),
  ],
);

CommissionMonth _currentMonth() {
  final now = DateTime.now();
  return CommissionMonth(year: now.year, month: now.month);
}

CommissionMonth? _monthOf(GoRouterState state) {
  final year = int.tryParse(state.pathParameters['year'] ?? '');
  final month = int.tryParse(state.pathParameters['month'] ?? '');
  if (year == null || month == null || month < 1 || month > 12) return null;
  final parsed = CommissionMonth(year: year, month: month);
  return parsed.isAfterCurrent(DateTime.now()) ? null : parsed;
}

/// Mis comisiones: a commission agent's own month, from the analytics the
/// server scopes to them (spec 090 US6). No audit line, actions, agent
/// filter or lines table: the month's period belongs to the commissions
/// administrators.
class MyCommissionsScreen extends ConsumerWidget {
  const MyCommissionsScreen({
    super.key,
    required this.month,
    required this.groupBy,
  });

  final CommissionMonth month;
  final CommissionGroupBy groupBy;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final spacing = Theme.of(context).spacing;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.myCommissionsTitle)),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: spacing.fieldGapVertical,
        children: [
          Padding(
            padding: EdgeInsets.only(
              left: spacing.cardPadding,
              right: spacing.cardPadding,
              top: spacing.sm,
            ),
            child: _Strip(month: month),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: spacing.cardPadding,
                vertical: spacing.screenMargin,
              ),
              child: CommissionAnalyticsSection(
                month: month,
                groupBy: groupBy,
                own: true,
                onGroupBy: (g) =>
                    context.replace(myCommissionsMonthPath(month, groupBy: g)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// ‹ month › and, when the server marks the month provisional, the badge.
class _Strip extends ConsumerWidget {
  const _Strip({required this.month});

  final CommissionMonth month;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final fmt = ref.watch(formattersProvider);
    // simplified: device local time, as the Comisiones month screen.
    final showNext = !month.next.isAfterCurrent(DateTime.now());
    final series = ref
        .watch(commissionSeriesProvider(CommissionSeriesKey(month: month)))
        .value;
    CommissionSeriesPoint? slot;
    if (series != null) {
      for (final point in series.slots) {
        if (point != null && point.month == month) slot = point;
      }
    }
    return FactStripRow(
      key: const Key('my_commissions_strip'),
      facts: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              key: const Key('commission_previous_month'),
              icon: const Icon(Icons.chevron_left),
              tooltip: l10n.commissionPreviousMonthTooltip,
              onPressed: () =>
                  context.replace(myCommissionsMonthPath(month.previous)),
            ),
            Flexible(
              child: Text(
                fmt.display.monthYear(
                  month.year,
                  month.month,
                  capitalize: true,
                ),
                key: const Key('commission_month_name'),
                style: theme.textTheme.titleMedium,
                // Two lines at most: beside the buttons of a phone's strip
                // the name wraps instead of being cut.
                maxLines: 2,
              ),
            ),
            if (showNext)
              IconButton(
                key: const Key('commission_next_month'),
                icon: const Icon(Icons.chevron_right),
                tooltip: l10n.commissionNextMonthTooltip,
                onPressed: () =>
                    context.replace(myCommissionsMonthPath(month.next)),
              ),
          ],
        ),
        if (slot != null && slot.provisional) const CommissionProvisionalChip(),
      ],
      trailing: Align(
        alignment: AlignmentDirectional.centerEnd,
        child: CommissionExportButton(month: month),
      ),
    );
  }
}
