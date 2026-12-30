import 'package:data_table_2/data_table_2.dart';
import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/core/formatting/app_formatters.dart'
    show emptyValuePlaceholder;
import 'package:mbe_ui/core/formatting/formatters_provider.dart';
import 'package:mbe_ui/core/layout/breakpoints.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/core/widgets/charts/analytics_bar_chart.dart';
import 'package:mbe_ui/core/widgets/data_table_view.dart';
import 'package:mbe_ui/core/widgets/error_banner.dart';
import 'package:mbe_ui/core/widgets/kpi_tiles.dart';
import 'package:mbe_ui/core/widgets/list_state_views.dart' show toAppError;
import 'package:mbe_ui/features/analytics/domain/commission_detail_link.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart'
    show CustomPeriod;
import 'package:mbe_ui/features/analytics/domain/detail_query.dart'
    show canOpenDetail, wireOf;
import 'package:mbe_ui/features/analytics/domain/explore_definition.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';
import 'package:mbe_ui/features/commissions/domain/entities/commission_analytics.dart';
import 'package:mbe_ui/features/commissions/domain/entities/commission_period.dart';
import 'package:mbe_ui/features/commissions/domain/entities/commission_settings.dart';
import 'package:mbe_ui/features/commissions/presentation/periods/commission_analytics_providers.dart';
import 'package:mbe_ui/features/commissions/presentation/periods/commission_line_panel.dart'
    show commissionSchemeLabel;
import 'package:mbe_ui/features/commissions/presentation/shared/commission_lookups.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// A month's commissions from the analytics (spec 090 US1, US2, US4): one
/// KPI row (Comisión, Base, Partidas), "Agrupar por", and the table of the
/// chosen grouping with the month's total row. Every figure is the
/// server's; nothing here adds or derives one (FR-013).
///
/// Shared by Comisiones del mes and Mis comisiones. With [own] the user is a
/// commission agent without Commissions (112): the server answers only their
/// lines, so the agent grouping, the scheme column and the agent chip do not
/// exist.
///
/// A figure opens the commission lines behind it (`canOpenDetail`) unless it
/// is zero or the row has no value to list by. An agent row, in the agent
/// grouping, chooses the agent through [onChooseAgent] instead (spec 078).
class CommissionAnalyticsSection extends ConsumerWidget {
  const CommissionAnalyticsSection({
    super.key,
    required this.month,
    this.agentId,
    required this.groupBy,
    required this.onGroupBy,
    this.onChooseAgent,
    this.own = false,
  });

  final CommissionMonth month;

  /// The agent chosen on the month screen, or null.
  final int? agentId;
  final CommissionGroupBy groupBy;
  final ValueChanged<CommissionGroupBy> onGroupBy;
  final ValueChanged<int>? onChooseAgent;
  final bool own;

  CommissionSummaryKey get _key =>
      CommissionSummaryKey(month: month, agentId: agentId, groupBy: groupBy);

  DateTime get _start => DateTime(month.year, month.month);
  DateTime get _end => DateTime(month.year, month.month + 1, 0);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final spacing = Theme.of(context).spacing;
    final state = ref.watch(commissionSummaryProvider(_key));
    final summary = state.value;
    final access = ref.watch(accessControlProvider);
    final canOpen = canOpenDetail(access, api.DetailKind.commissionLines);

    void open([List<({api.DimensionKey dimension, String value})>? filters]) =>
        context.push(
          commissionLinesDetailLocation(
            start: _start,
            end: _end,
            agentId: agentId,
            filters: filters ?? const [],
          ),
        );

    return Column(
      key: const Key('commission_analytics'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: spacing.sectionGap,
      children: [
        if (summary == null && state.hasError)
          _SectionFailed(
            key: const Key('commission_summary_error'),
            error: toAppError(state.error!),
            onRetry: () => ref.invalidate(commissionSummaryProvider(_key)),
          )
        else ...[
          _Kpis(summary: summary, onOpen: canOpen ? () => open() : null),
          // An agent's own figures are only theirs (#628).
          if (!own && (summary?.branchOnly ?? false))
            Text(
              l10n.commissionBranchOnly,
              key: const Key('commission_branch_only'),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          _GroupByChoice(
            groupBy: groupBy,
            agentOffered: !own && agentId == null,
            onChanged: onGroupBy,
          ),
          if (summary != null)
            _GroupTable(
              summary: summary,
              groupBy: groupBy,
              showScheme: !own,
              canOpen: canOpen,
              onChooseAgent: onChooseAgent,
              onOpenRow: (row) => open([
                for (final f in row.drill)
                  if (_dimensionOf(f.dimension) case final d?)
                    (dimension: d, value: f.value),
              ]),
            ),
        ],
        // Its own failure leaves the figures and the table alone.
        _SeriesCard(
          month: month,
          agentId: agentId,
          // An agent without 112 cannot open Explorar.
          explore: !own,
        ),
      ],
    );
  }
}

/// The API dimension for a drill filter's wire name (`label`,
/// `commission_participation`), or null for one this app does not know.
api.DimensionKey? _dimensionOf(String wire) =>
    api.DimensionKey.values.where((d) => wireOf(d) == wire).firstOrNull;

bool _nonZero(String? amount) {
  final value = amount == null ? null : Decimal.tryParse(amount);
  return value != null && value != Decimal.zero;
}

/// Comisión, Base and Partidas as one KPI row. While loading ([summary]
/// null) every value reads "—". Comisión opens the month's commission lines
/// unless it is zero.
class _Kpis extends ConsumerWidget {
  const _Kpis({required this.summary, required this.onOpen});

  final CommissionSummary? summary;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final d = ref.watch(formattersProvider).display;
    final s = summary;
    final lines = s?.lines;
    return KpiTileRow(
      key: const Key('commission_kpis'),
      tiles: [
        KpiTile(
          key: const Key('commission_kpi_commission'),
          icon: Icons.paid_outlined,
          value: d.currency(s?.commission),
          label: l10n.commissionColumnCommission,
          onTap: _nonZero(s?.commission) ? onOpen : null,
        ),
        KpiTile(
          key: const Key('commission_kpi_base'),
          icon: Icons.account_balance_wallet_outlined,
          value: d.currency(s?.base),
          label: l10n.commissionColumnBase,
        ),
        KpiTile(
          key: const Key('commission_kpi_lines'),
          icon: Icons.list_alt_outlined,
          value: lines == null ? emptyValuePlaceholder : d.count(lines),
          label: l10n.commissionColumnItems,
        ),
      ],
    );
  }
}

/// "Agrupar por": Agente (when offered), Etiqueta, Participación.
class _GroupByChoice extends StatelessWidget {
  const _GroupByChoice({
    required this.groupBy,
    required this.agentOffered,
    required this.onChanged,
  });

  final CommissionGroupBy groupBy;
  final bool agentOffered;
  final ValueChanged<CommissionGroupBy> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final spacing = Theme.of(context).spacing;
    final offered = [
      if (agentOffered) CommissionGroupBy.agent,
      CommissionGroupBy.label,
      CommissionGroupBy.participation,
    ];
    final selected = offered.contains(groupBy) ? groupBy : offered.first;
    String name(CommissionGroupBy g) => switch (g) {
      CommissionGroupBy.agent => l10n.commissionColumnAgent,
      CommissionGroupBy.label => l10n.commissionColumnLabel,
      CommissionGroupBy.participation => l10n.commissionColumnParticipation,
    };
    return Wrap(
      spacing: spacing.md,
      runSpacing: spacing.sm,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(l10n.commissionGroupBy),
        SegmentedButton<CommissionGroupBy>(
          key: const Key('commission_group_by'),
          showSelectedIcon: false,
          segments: [
            for (final g in offered)
              ButtonSegment(
                value: g,
                label: Text(name(g)),
                // A key per segment, for tests and for the largest text.
                icon: SizedBox.shrink(key: Key('commission_group_${g.wire}')),
              ),
          ],
          selected: {selected},
          onSelectionChanged: (s) => onChanged(s.first),
        ),
      ],
    );
  }
}

/// A table row: a server row, or the month's total.
class _TableRow {
  const _TableRow({
    this.value,
    this.name,
    this.commission,
    this.base,
    this.lines,
    this.source,
  });

  final String? value;
  final String? name;
  final String? commission;
  final String? base;
  final int? lines;

  /// The server's row; null for the total row.
  final CommissionGroupRow? source;

  bool get isTotal => source == null;
}

/// The grouped table with its last "Total del mes" row. A phone shows name
/// and commission rows in a card (constitution §VI).
class _GroupTable extends ConsumerWidget {
  const _GroupTable({
    required this.summary,
    required this.groupBy,
    required this.showScheme,
    required this.canOpen,
    required this.onChooseAgent,
    required this.onOpenRow,
  });

  final CommissionSummary summary;
  final CommissionGroupBy groupBy;
  final bool showScheme;
  final bool canOpen;
  final ValueChanged<int>? onChooseAgent;
  final ValueChanged<CommissionGroupRow> onOpenRow;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final d = ref.watch(formattersProvider).display;
    if (summary.rows.isEmpty) {
      return Text(
        l10n.commissionMonthEmpty,
        key: const Key('commission_month_empty'),
      );
    }
    // Only for the scheme: an agent without 112 may not read the list (#630).
    final agents = showScheme
        ? ref.watch(commissionAgentsProvider).value ?? const []
        : const <CommissionAgent>[];

    String nameOf(CommissionGroupRow r) => r.value == null
        ? (groupBy == CommissionGroupBy.label
              ? l10n.commissionNoLabel
              : emptyValuePlaceholder)
        : r.label ?? emptyValuePlaceholder;

    final rows = [
      for (final r in summary.rows)
        _TableRow(
          value: r.value,
          name: nameOf(r),
          commission: r.commission,
          base: r.base,
          lines: r.lines,
          source: r,
        ),
      _TableRow(
        name: l10n.commissionMonthTotal,
        commission: summary.commission,
        base: summary.base,
        lines: summary.lines,
      ),
    ];

    bool tappable(_TableRow r) {
      if (r.isTotal) return false;
      if (groupBy == CommissionGroupBy.agent) {
        return onChooseAgent != null && int.tryParse(r.value ?? '') != null;
      }
      // The `(none)` label row lists its lines by the empty value, so any
      // row with a drill opens.
      return canOpen &&
          _nonZero(r.commission) &&
          (r.source?.drill.isNotEmpty ?? false);
    }

    void tap(_TableRow r) {
      final source = r.source;
      if (source == null) return;
      if (groupBy == CommissionGroupBy.agent) {
        final id = int.tryParse(r.value ?? '');
        if (id != null) onChooseAgent?.call(id);
        return;
      }
      onOpenRow(source);
    }

    String money(String? v) => d.currency(v);
    String count(int? n) => n == null ? emptyValuePlaceholder : d.count(n);

    if (LayoutBreakpoints.isCompact(context)) {
      final theme = Theme.of(context);
      // Enlarged text: the amount takes its own line, never truncated.
      final ownLine = MediaQuery.textScalerOf(context).scale(1) > 1;
      Widget amountOf(_TableRow r) => Text(
        money(r.commission),
        style: theme.textTheme.titleSmall?.copyWith(
          fontWeight: r.isTotal ? FontWeight.bold : null,
        ),
      );
      return Card(
        key: const Key('commission_groups_table'),
        // The page's own inset is the leading edge (#446).
        margin: EdgeInsets.zero,
        child: Column(
          children: [
            for (final r in rows)
              ListTile(
                key: Key(
                  r.isTotal
                      ? 'commission_group_total'
                      : 'commission_group_row_${r.value ?? 'none'}',
                ),
                title: r.isTotal
                    ? Text(
                        r.name!,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      )
                    : _NameCell(
                        row: r,
                        asAgent: groupBy == CommissionGroupBy.agent,
                      ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (ownLine) amountOf(r),
                    Text(
                      '${l10n.commissionColumnItems} ${count(r.lines)} · '
                      '${l10n.commissionColumnBase} ${money(r.base)}',
                    ),
                  ],
                ),
                trailing: ownLine ? null : amountOf(r),
                onTap: tappable(r) ? () => tap(r) : null,
              ),
          ],
        ),
      );
    }

    TextStyle? bold(_TableRow r) =>
        r.isTotal ? const TextStyle(fontWeight: FontWeight.bold) : null;

    DataTableColumn<_TableRow> amount(
      String label,
      String? Function(_TableRow) of,
    ) => DataTableColumn<_TableRow>.fitted(
      label: label,
      numeric: true,
      fitText: (r) => money(of(r)),
      cellBuilder: (context, r) =>
          Text(money(of(r)), maxLines: 1, style: bold(r)),
    );

    final firstLabel = switch (groupBy) {
      CommissionGroupBy.agent => l10n.commissionColumnAgent,
      CommissionGroupBy.label => l10n.commissionColumnLabel,
      CommissionGroupBy.participation => l10n.commissionColumnParticipation,
    };
    return DataTableView<_TableRow>(
      key: const Key('commission_groups_table'),
      margin: EdgeInsets.zero,
      shrinkWrap: true,
      rows: rows,
      onRowTap: tap,
      rowTappable: tappable,
      columns: [
        DataTableColumn<_TableRow>(
          label: firstLabel,
          size: ColumnSize.L,
          cellBuilder: (context, r) => r.isTotal
              ? Text(r.name!, style: bold(r))
              : _NameCell(row: r, asAgent: groupBy == CommissionGroupBy.agent),
        ),
        if (groupBy == CommissionGroupBy.agent && showScheme)
          DataTableColumn<_TableRow>.text(
            label: l10n.commissionColumnScheme,
            size: ColumnSize.M,
            text: (r) {
              final id = int.tryParse(r.value ?? '');
              if (id == null) return '';
              for (final a in agents) {
                if (a.employeeId == id) {
                  return commissionSchemeLabel(l10n, a.scheme);
                }
              }
              return emptyValuePlaceholder;
            },
          ),
        amount(l10n.commissionColumnBase, (r) => r.base),
        DataTableColumn<_TableRow>.fitted(
          label: l10n.commissionColumnItems,
          numeric: true,
          fitText: (r) => count(r.lines),
          cellBuilder: (context, r) =>
              Text(count(r.lines), maxLines: 1, style: bold(r)),
        ),
        amount(l10n.commissionColumnCommission, (r) => r.commission),
      ],
    );
  }
}

/// A row's name: an agent through the lookups (the server's name first), any
/// other grouping the server's name.
class _NameCell extends StatelessWidget {
  const _NameCell({required this.row, required this.asAgent});

  final _TableRow row;
  final bool asAgent;

  @override
  Widget build(BuildContext context) {
    final id = asAgent ? int.tryParse(row.value ?? '') : null;
    // The server's name first; without one the lookups name the agent.
    if (id != null) {
      return CommissionAgentName(agentId: id, name: row.source?.label);
    }
    final name = row.name ?? emptyValuePlaceholder;
    return Tooltip(
      message: name,
      child: Text(name, overflow: TextOverflow.ellipsis, maxLines: 1),
    );
  }
}

/// A failed summary, in place of the figures: the message for the server's
/// code and Reintentar. The rest of the screen keeps working.
class _SectionFailed extends StatelessWidget {
  const _SectionFailed({
    super.key,
    required this.error,
    required this.onRetry,
    this.retryKey = const Key('commission_summary_retry'),
  });

  final Object error;
  final VoidCallback onRetry;
  final Key retryKey;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final spacing = Theme.of(context).spacing;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: spacing.sm,
      children: [
        ErrorBanner(error: toAppError(error)),
        TextButton(
          key: retryKey,
          onPressed: onRetry,
          child: Text(l10n.retryButton),
        ),
      ],
    );
  }
}

/// "Últimos 6 meses": the month and the five before it, oldest first, a
/// month with no lines as an empty slot. A provisional month is drawn
/// lighter ("Claro = provisional."). The bar's length is a plot position
/// only: every text is the server's figure, formatted (FR-013).
class _SeriesCard extends ConsumerWidget {
  const _SeriesCard({
    required this.month,
    required this.agentId,
    required this.explore,
  });

  final CommissionMonth month;
  final int? agentId;
  final bool explore;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final spacing = theme.spacing;
    final key = CommissionSeriesKey(month: month, agentId: agentId);
    final state = ref.watch(commissionSeriesProvider(key));
    final series = state.value;
    final d = ref.watch(formattersProvider).display;

    final Widget body;
    if (series != null) {
      String name(int i) =>
          d.monthName(series.months[i].month, capitalize: true);
      String tooltip(int i) {
        final point = series.slots[i];
        final head = d.monthYear(
          series.months[i].year,
          series.months[i].month,
          capitalize: true,
        );
        if (point == null) return '$head\n${l10n.commissionSeriesNoLines}';
        final status = point.provisional
            ? l10n.commissionProvisional
            : l10n.commissionStatusClosed;
        return '$head\n${d.currency(point.commission)}\n$status';
      }

      body = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: spacing.sm,
        children: [
          AnalyticsBarChart(
            values: [
              for (final point in series.slots)
                point == null
                    ? 0
                    : Decimal.tryParse(point.commission)?.toDouble() ?? 0,
            ],
            faded: {
              for (final (i, point) in series.slots.indexed)
                if (point != null && point.provisional) i,
            },
            label: name,
            tooltip: tooltip,
            emptyText: l10n.commissionSeriesNoLines,
          ),
          Text(
            l10n.commissionSeriesLegend,
            key: const Key('commission_series_legend'),
            style: theme.textTheme.bodySmall,
          ),
        ],
      );
    } else if (state.hasError) {
      body = _SectionFailed(
        key: const Key('commission_series_error'),
        error: toAppError(state.error!),
        onRetry: () => ref.invalidate(commissionSeriesProvider(key)),
        retryKey: const Key('commission_series_retry'),
      );
    } else {
      body = const Center(child: CircularProgressIndicator());
    }

    return Card(
      key: const Key('commission_series'),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: EdgeInsets.all(spacing.cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: spacing.sm,
          children: [
            // A Wrap: with larger text or at phone width the link goes
            // under the title instead of overflowing.
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  l10n.commissionSeriesTitle,
                  style: theme.textTheme.titleMedium,
                ),
                if (explore && series != null)
                  TextButton(
                    key: const Key('commission_series_explore'),
                    onPressed: () => context.go(_exploreLocation(key)),
                    child: Text(l10n.commissionSeriesOpenExplore),
                  ),
              ],
            ),
            body,
          ],
        ),
      ),
    );
  }
}

/// Explorar with the commission by month over the chart's six months and
/// the chosen agent, the way Reportes opens a ready-made report.
String _exploreLocation(CommissionSeriesKey key) => ExploreDefinition(
  period: CustomPeriod(key.start, key.end),
  comparison: ExploreComparison.none,
  measures: const [api.MeasureKey.commission],
  dimensions: const [api.DimensionKey.date],
  grain: api.Grain.month,
  filters: [
    if (key.agentId != null)
      ExploreFilter(
        dimension: api.DimensionKey.salesperson,
        value: '${key.agentId}',
      ),
  ],
).toQuery().toUri(analyticsExplorePath).toString();
