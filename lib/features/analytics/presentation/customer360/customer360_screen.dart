import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/access/access_right.dart';
import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/formatting/entity_ref.dart';
import 'package:mbe_ui/core/formatting/formatters_provider.dart';
import 'package:mbe_ui/core/layout/breakpoints.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/core/widgets/applied_filter_field.dart';
import 'package:mbe_ui/core/widgets/catalog_entity_picker.dart';
import 'package:mbe_ui/core/widgets/catalog_filter_bar.dart';
import 'package:mbe_ui/core/widgets/catalog_filter_sheet.dart';
import 'package:mbe_ui/core/widgets/filter_field_grid.dart';
import 'package:mbe_ui/core/widgets/info_banner.dart';
import 'package:mbe_ui/core/widgets/list_state_views.dart';
import 'package:mbe_ui/core/widgets/record_back_button.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/accounts_scope.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/analytics/domain/range_period.dart';
import 'package:mbe_ui/features/analytics/domain/entities/customer360.dart';
import 'package:mbe_ui/features/analytics/domain/export_job.dart';
import 'package:mbe_ui/features/analytics/domain/saved_view_target.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';
import 'package:mbe_ui/features/analytics/presentation/customer360/customer360_period_chips.dart';
import 'package:mbe_ui/features/analytics/presentation/customer360/customer360_providers.dart';
import 'package:mbe_ui/features/analytics/presentation/customer360/customer360_sections.dart';
import 'package:mbe_ui/features/analytics/presentation/export/export_dialog.dart';
import 'package:mbe_ui/features/analytics/presentation/views/save_view_button.dart';
import 'package:mbe_ui/features/catalog/data/facility_repository_impl.dart';
import 'package:mbe_ui/features/catalog/domain/entities/facility_list_item.dart';
import 'package:mbe_ui/features/analytics/presentation/history_missing_note.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// Cliente 360 (spec 088 US3, contracts/ui-contract.md "Cliente 360"): one
/// customer's sales, refunds, payments, margin, today's aging, top products,
/// refunds and credit, for a period, as `GET /analytics/customers/{id}`
/// answers. A section the server leaves out (the user lacks its family) is
/// absent.
///
/// A top-level page pushed over the screen that opened it, gated by any
/// read pair of the sales or receivables family (`canOpenCustomer360`, see
/// `_routeGate`). A record view in one vertical scroll; its period chips sit
/// inline (the §VI exception it shares with Tablero) and the app bar has no
/// actions. Period and branch live in the address (`from`, `to`,
/// `facility`); every change replaces it, so back still leaves the page.
///
/// [customerId] is null for an address that doesn't parse, which shows the
/// not-found state.
class Customer360Screen extends ConsumerWidget {
  const Customer360Screen({
    super.key,
    required this.customerId,
    required this.query,
  });

  final int? customerId;
  final ListQuery query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final id = customerId;
    if (id == null) {
      return Scaffold(
        appBar: AppBar(
          leading: const RecordBackButton(fallback: analyticsPath),
          title: Text(l10n.customer360Title),
        ),
        body: const _NotFound(),
      );
    }

    final today = ref.watch(analyticsTodayProvider);
    final q = Customer360Query.fromQuery(query, id, today);
    final state = ref.watch(customer360Provider(q.requestKey));
    // 2: Customers read. Without it the header isn't requested.
    final readsCustomer = ref
        .watch(accessControlProvider)
        .can(SystemObject.customers, AccessRight.read);
    final header = readsCustomer
        ? ref.watch(customer360HeaderProvider(id)).value
        : null;
    final data = state.value;
    final notFound = state.hasError && _isNotFound(state.error);

    void apply(Customer360Query next) =>
        context.replace(customer360Path(id, query: next.toQuery(today)));

    final d = ref.watch(formattersProvider).display;
    final bar = CatalogFilterBar(
      actions: [
        SaveViewButton(
          key: const Key('customer360_save_view'),
          iconOnly: true,
          target: CustomerTarget.from(
            q,
            scope: ref.watch(accountsScopeProvider),
            today: ref.watch(analyticsTodayProvider),
          ),
        ),
        _ExportAction(
          onPressed: data == null || state.isLoading
              ? null
              : () => _export(context, ref, q, data, header?.code),
        ),
      ],
      filters: [
        Customer360PeriodChips(
          start: q.start,
          end: q.end,
          chosen: q.period,
          onChanged: (start, end, chosen) =>
              _applyPeriod(context, q, start, end, chosen, apply),
        ),
        _BranchButton(query: q, onChanged: apply),
      ],
      caption: Text(
        l10n.customer360ScopeLine(
          d.date(data?.start ?? q.start),
          d.date(data?.end ?? q.end),
        ),
        key: const Key('customer360_scope'),
      ),
    );
    // The body, or a message that fills what is left of the page.
    final (Widget content, bool fills) = switch (state) {
      AsyncValue(:final value?) when !state.isLoading => (
        _Body(data: value, query: q),
        false,
      ),
      AsyncValue(hasError: true, :final error)
          when !state.isLoading && error is AppError =>
        (
          ListFailedView(
            error: error,
            retryLabel: l10n.retryButton,
            onRetry: () => ref.invalidate(customer360Provider(q.requestKey)),
          ),
          true,
        ),
      _ => (
        const Center(
          key: Key('customer360_loading'),
          child: CircularProgressIndicator(),
        ),
        true,
      ),
    };

    return Scaffold(
      appBar: AppBar(
        leading: const RecordBackButton(fallback: analyticsPath),
        // Tall enough for the second line from the start, so the page doesn't
        // move when the customer arrives.
        toolbarHeight: readsCustomer ? _twoLineBarHeight(context) : null,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              data?.customerName ?? l10n.customer360Title,
              key: const Key('customer360_title'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            if (header != null)
              Text(
                l10n.customer360Subline(header.code, header.creditDays),
                key: const Key('customer360_subline'),
                style: _sublineStyle(context),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
          ],
        ),
      ),
      body: notFound
          ? const _NotFound()
          : _layout(context, bar, content, fills: fills),
    );
  }

  /// Regular tier: the bar stays put and the body scrolls under it. Compact tier: the whole page scrolls as one (§VI, T036), so
  /// the bar at the largest text never squeezes the sections out.
  Widget _layout(
    BuildContext context,
    Widget bar,
    Widget content, {
    required bool fills,
  }) {
    if (LayoutBreakpoints.isCompact(context)) {
      return CustomScrollView(
        key: const Key('customer360_scroll'),
        slivers: [
          SliverToBoxAdapter(child: bar),
          if (fills)
            SliverFillRemaining(hasScrollBody: false, child: content)
          else
            SliverToBoxAdapter(child: content),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        bar,
        Expanded(
          child: fills
              ? content
              : SingleChildScrollView(
                  key: const Key('customer360_scroll'),
                  child: content,
                ),
        ),
      ],
    );
  }

  /// Validates a picked range as Tablero does (085 FR-007): a refused one
  /// leaves the period as it is. A range the server refuses (before its
  /// history) is requested and shows the server's localized message.
  void _applyPeriod(
    BuildContext context,
    Customer360Query q,
    DateTime start,
    DateTime end,
    RangePeriod? chosen,
    void Function(Customer360Query) apply,
  ) {
    final problem = DashboardChoice(
      period: CustomPeriod(start, end),
    ).validate();
    if (problem != null) {
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          key: const Key('customer360_period_problem'),
          content: Text(switch (problem) {
            PeriodProblem.endBeforeStart => l10n.analyticsPeriodEndBeforeStart,
            PeriodProblem.tooLong => l10n.analyticsPeriodTooLong,
          }),
        ),
      );
      return;
    }
    apply(q.copyWith(start: start, end: end, period: chosen));
  }

  void _export(
    BuildContext context,
    WidgetRef ref,
    Customer360Query q,
    Customer360 data,
    String? code,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final d = ref.read(formattersProvider).display;
    showAnalyticsExportDialog(
      context,
      source: CustomerExportSource(
        q.toRequest(),
        noun: l10n.analyticsDimensionCustomer,
        customerCode: code,
      ),
      title: data.customerName,
      // The rows the file's sections hold, as far as the screen knows them.
      total:
          (data.topProducts?.items.length ?? 0) +
          (data.aging?.ranges.length ?? 0),
      scope: l10n.customer360ScopeLine(d.date(data.start), d.date(data.end)),
    );
  }
}

TextStyle? _sublineStyle(BuildContext context) {
  final theme = Theme.of(context);
  return theme.textTheme.bodySmall?.copyWith(
    color: theme.colorScheme.onSurfaceVariant,
  );
}

/// The app bar's height with the code and credit days under the name (#561),
/// at the user's text size. [AppBar] caps its title's text at 1.34 times.
double _twoLineBarHeight(BuildContext context) {
  final theme = Theme.of(context);
  final scaler = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.34);
  double line(TextStyle? style) {
    final painter = TextPainter(
      text: TextSpan(text: 'X', style: style),
      textDirection: Directionality.of(context),
      textScaler: scaler,
    );
    final height = painter.preferredLineHeight;
    painter.dispose();
    return height;
  }

  final lines =
      line(theme.appBarTheme.titleTextStyle ?? theme.textTheme.titleLarge) +
      line(_sublineStyle(context));
  return math.max(kToolbarHeight, lines + 2 * theme.spacing.xs);
}

/// `resource.not_found`: the customer doesn't exist.
bool _isNotFound(Object? error) =>
    error is AppError &&
    (error is NotFoundError ||
        error.problem?.code == api.ErrorCode.resourcePeriodNotFound);

/// The KPI row and the sections; the screen scrolls them.
/// Regular tier: two columns, Crédito on the right. Compact tier (T036):
/// one column, Crédito, Antigüedad, Productos, Devoluciones.
class _Body extends ConsumerWidget {
  const _Body({required this.data, required this.query});

  final Customer360 data;
  final Customer360Query query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spacing = Theme.of(context).spacing;
    // 22: CustomerRefunds read. The refunds belong to the sales family, so
    // they show beside the sales sections only.
    final showsRefunds =
        data.sales != null &&
        ref
            .watch(accessControlProvider)
            .can(SystemObject.customerRefunds, AccessRight.read);
    final facilityId = query.facilityId;
    final top = data.topProducts;

    final credit = data.aging == null
        ? null
        : Customer360CreditCard(data: data);
    final left = [
      if (data.aging != null)
        Customer360AgingCard(data: data, facilityId: facilityId),
      if (data.sales != null && top != null)
        Customer360TopProductsSection(top: top),
      if (showsRefunds)
        Customer360RefundsSection(data: data, facilityId: facilityId),
    ];

    Widget column(List<Widget> children) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: spacing.sectionGap,
      children: children,
    );

    final compact = LayoutBreakpoints.isCompact(context);
    final sections = compact
        ? column([?credit, ...left])
        : credit == null
        ? column(left)
        : Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: spacing.sectionGap,
            children: [
              Expanded(flex: 2, child: column(left)),
              Expanded(child: credit),
            ],
          );

    return Padding(
      padding: EdgeInsets.fromLTRB(
        spacing.cardPadding,
        spacing.xs,
        spacing.cardPadding,
        spacing.sectionGap,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: spacing.sectionGap,
        children: [
          if (data.missingMonthEnds.isNotEmpty)
            HistoryMissingNote(
              key: const Key('customer360_history_missing'),
              monthEnds: data.missingMonthEnds,
            ),
          if (data.sales != null)
            Customer360KpiRow(data: data, facilityId: facilityId),
          sections,
        ],
      ),
    );
  }
}

/// The branch, for a user who sees more than one (wide scope, spec 083
/// research R6): a badged filters button whose panel holds "Sucursal"
/// `customer360_facility`, as Tablero's does. A scoped user's requests are
/// scoped by the server, so the button is absent.
class _BranchButton extends ConsumerWidget {
  const _BranchButton({required this.query, required this.onChanged});

  final Customer360Query query;
  final ValueChanged<Customer360Query> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(accountsScopeProvider) is! WideAccountsScope) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context)!;
    final count = query.facilityId == null ? 0 : 1;
    return Badge.count(
      count: count,
      isLabelVisible: count > 0,
      child: IconButton.outlined(
        key: const Key('customer360_filters'),
        icon: const Icon(Icons.tune),
        tooltip: l10n.filtersTooltip,
        onPressed: () => showCatalogFilterSheet<Customer360Query>(
          context,
          title: l10n.filtersButton,
          clearAllLabel: l10n.clearAllFilters,
          applyLabel: l10n.applyFilters,
          initial: query,
          cleared: query.copyWith(facilityId: null),
          onApply: onChanged,
          builder: (draft, onDraft) =>
              _BranchPanel(query: draft, onChanged: onDraft),
        ),
      ),
    );
  }
}

/// "Sucursal": the facility picker with Facilities (29) read, and "Todas las
/// sucursales" to go back to every branch; without it, a chosen branch shows
/// read-only with a ✕ (#462).
class _BranchPanel extends ConsumerWidget {
  const _BranchPanel({required this.query, required this.onChanged});

  final Customer360Query query;
  final ValueChanged<Customer360Query> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final spacing = Theme.of(context).spacing;
    final access = ref.watch(accessControlProvider);
    // 29: Facilities read lists the branches.
    final canPick = access.can(SystemObject.facilities, AccessRight.read);
    final facilityId = query.facilityId;

    return FilterFieldGrid(
      children: [
        if (canPick)
          WideFilterField(
            child: Row(
              spacing: spacing.sm,
              children: [
                Expanded(
                  child: CatalogEntityPicker<FacilityListItem>(
                    key: const Key('customer360_facility'),
                    label: l10n.analyticsBranch,
                    displayStringForOption: (f) => f.name,
                    optionsBuilder: (search) async {
                      final result = await ref
                          .read(facilityRepositoryProvider)
                          .list(search: search.isEmpty ? null : search);
                      return result.items;
                    },
                    onSelected: (f) =>
                        onChanged(query.copyWith(facilityId: f.facilityId)),
                    initialDisplayText: facilityId == null
                        ? l10n.analyticsAllBranches
                        : ref
                                  .watch(
                                    facilityDisplayNameProvider(facilityId),
                                  )
                                  .value ??
                              entityRef(l10n, EntityKind.facility, facilityId),
                  ),
                ),
                if (facilityId != null)
                  TextButton(
                    key: const Key('customer360_facility_all'),
                    onPressed: () =>
                        onChanged(query.copyWith(facilityId: null)),
                    child: Text(l10n.analyticsAllBranches),
                  ),
              ],
            ),
          )
        else if (facilityId != null)
          WideFilterField(
            child: AppliedFilterField(
              key: const Key('customer360_facility_applied'),
              label: l10n.analyticsBranch,
              value: entityRef(l10n, EntityKind.facility, facilityId),
              removeTooltip: l10n.removeFilterTooltip,
              onRemove: () => onChanged(query.copyWith(facilityId: null)),
            ),
          ),
      ],
    );
  }
}

/// Exportar… `customer360_export`: a tonal button at expanded width and up,
/// an icon below, as Explorar's. [onPressed] is null while loading.
class _ExportAction extends StatelessWidget {
  const _ExportAction({required this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    const key = Key('customer360_export');
    if (!LayoutBreakpoints.isExpanded(context)) {
      return IconButton(
        key: key,
        icon: const Icon(Icons.download_outlined),
        tooltip: l10n.analyticsExploreExport,
        onPressed: onPressed,
      );
    }
    return FilledButton.tonalIcon(
      key: key,
      icon: const Icon(Icons.download_outlined),
      label: Text(l10n.analyticsExploreExport),
      onPressed: onPressed,
    );
  }
}

/// "Cliente no encontrado", with the way back.
class _NotFound extends StatelessWidget {
  const _NotFound();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final spacing = Theme.of(context).spacing;
    return Padding(
      padding: EdgeInsets.all(spacing.screenMargin),
      child: Column(
        key: const Key('customer360_not_found'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [InfoBanner(message: l10n.customer360NotFound)],
      ),
    );
  }
}
