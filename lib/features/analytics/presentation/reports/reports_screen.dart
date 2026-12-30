import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/core/widgets/catalog_filter_bar.dart';
import 'package:mbe_ui/core/widgets/catalog_search_bar.dart';
import 'package:mbe_ui/core/widgets/list_state_views.dart';
import 'package:mbe_ui/features/analytics/domain/explore_definition.dart'
    show NeedChoice;
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/analytics/domain/detail_query.dart';
import 'package:mbe_ui/features/analytics/domain/ready_reports.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';
import 'package:mbe_ui/features/analytics/presentation/explore/explore_providers.dart';
import 'package:mbe_ui/features/analytics/presentation/reports/report_choice_dialog.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// Reportes (spec 086 US2, contracts/ui-contract.md "ReportsScreen"). Gated
/// at the route by any measure family's read right.
///
/// A card per group holding the reports the user may open (FR-017, FR-019),
/// filtered by the search in the address (FR-020). The list is bounded, so
/// it has no pagination. An Explorar report goes to Explorar set up as the
/// report; a document list opens 085's drill-down for Este mes, after the
/// choice dialog when it needs one (research R9); an Inventario screen
/// report goes to Existencias or the Kardex (spec 087 research R8), a
/// Clientes y cobranza one to Cuentas por cobrar or, after the customer
/// choice, Cliente 360 (spec 088 research R9).
class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key, required this.query});

  final ListQuery query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final catalog = ref.watch(exploreCatalogProvider);

    final Widget body;
    if (catalog.hasValue) {
      body = _ReportList(
        reports: [
          for (final r in kReadyReports)
            if (r.listed(
              catalog.requireValue,
              ref.watch(accessControlProvider),
            ))
              r,
        ],
        search: query.search,
      );
    } else if (catalog.hasError) {
      body = ListFailedView(
        error: toAppError(catalog.error),
        retryLabel: l10n.retryButton,
        onRetry: () => ref.invalidate(exploreCatalogProvider),
      );
    } else {
      body = const Center(child: CircularProgressIndicator());
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CatalogFilterBar(
          search: CatalogSearchBar(
            key: const Key('reports_search'),
            label: l10n.analyticsReportsSearchHint,
            searchTooltip: l10n.searchButtonTooltip,
            initialValue: query.search,
            onSubmitted: (value) => context.go(
              query
                  .copyWith(search: value.trim(), pageIndex: 0)
                  .toUri(analyticsReportsPath)
                  .toString(),
            ),
          ),
        ),
        Expanded(child: body),
      ],
    );
  }
}

class _ReportList extends ConsumerWidget {
  const _ReportList({required this.reports, required this.search});

  /// The listed reports, in display order.
  final List<ReadyReport> reports;
  final String search;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final spacing = theme.spacing;

    if (reports.isEmpty) {
      return ListEmptyView(
        key: const Key('reports_none'),
        message: l10n.analyticsReportsNone,
      );
    }
    final groups = groupReports([
      for (final r in reports)
        if (r.matches(search, l10n)) r,
    ]);
    if (groups.isEmpty) {
      return ListEmptyView(
        key: const Key('reports_no_match'),
        message: l10n.analyticsReportsNoMatch(search.trim()),
      );
    }

    return ListView(
      padding: EdgeInsets.fromLTRB(
        spacing.cardPadding,
        spacing.xs,
        spacing.cardPadding,
        spacing.sectionGap,
      ),
      children: [
        for (final MapEntry(key: group, value: items) in groups.entries)
          Padding(
            padding: EdgeInsets.only(bottom: spacing.sectionGap),
            child: Card(
              key: Key('reports_group_${group.name}'),
              margin: EdgeInsets.zero,
              clipBehavior: Clip.antiAlias,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      spacing.cardPadding,
                      spacing.cardPadding,
                      spacing.cardPadding,
                      spacing.xs,
                    ),
                    child: Text(
                      reportGroupTitle(group, l10n),
                      style: theme.typeRoles.sectionHeading,
                    ),
                  ),
                  for (final report in items)
                    ListTile(
                      key: Key('reports_item_${report.id}'),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: spacing.cardPadding,
                      ),
                      title: Text(report.title(l10n)),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _open(context, ref, report),
                    ),
                  SizedBox(height: spacing.xs),
                ],
              ),
            ),
          ),
      ],
    );
  }

  /// Opens [report] (research R9): Explorar, Existencias, the Kardex, Cuentas
  /// por cobrar and Productos are shell branches, so they are gone to; the
  /// drill-down and Cliente 360 are top-level routes, pushed as Tablero
  /// does.
  Future<void> _open(
    BuildContext context,
    WidgetRef ref,
    ReadyReport report,
  ) async {
    switch (report.target) {
      case final ExploreTarget target:
        final definition = target.definition(ref.read(analyticsTodayProvider));
        context.go(definition.toQuery().toUri(analyticsExplorePath).toString());
      case final ScreenTarget target when target.needs.isEmpty:
        context.go(target.locationOn(ref.read(analyticsTodayProvider)));
      case final ScreenTarget target:
        // Cliente 360 asks for a customer ("Ver análisis"), Productos por
        // proveedor for a supplier ("Ver productos").
        final l10n = AppLocalizations.of(context)!;
        final choice = await showReportChoiceDialog(
          context,
          needs: target.needs,
          title: report.title(l10n),
          confirmLabel: target.needs.contains(NeedChoice.supplier)
              ? l10n.fiscalViewProducts
              : l10n.customer360ViewAnalytics,
        );
        if (choice == null || !context.mounted) return;
        final location = target.locationFor(choice);
        if (target.needs.contains(NeedChoice.supplier)) {
          context.go(location);
        } else {
          unawaited(context.push(location));
        }
      case DocumentTarget(:final kind, :final needs):
        final filters = <({api.DimensionKey dimension, String value})>[];
        if (needs.isNotEmpty) {
          final choice = await showReportChoiceDialog(context);
          if (choice == null || !context.mounted) return;
          if (choice.customerId case final id?) {
            filters.add((
              dimension: api.DimensionKey.customer,
              value: id.toString(),
            ));
          }
          if (choice.salespersonId case final id?) {
            filters.add((
              dimension: api.DimensionKey.salesperson,
              value: id.toString(),
            ));
          }
        }
        // Este mes, as every report without a period of its own.
        final (start, end) = const DashboardChoice().resolve(
          ref.read(analyticsTodayProvider),
        );
        final detail = DetailQuery(
          kind: kind,
          start: start,
          end: end,
          filters: filters,
        );
        unawaited(context.push(detail.toUri(analyticsDetailPath).toString()));
    }
  }
}
