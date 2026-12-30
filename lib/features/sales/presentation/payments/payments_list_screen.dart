import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/access/access_right.dart';
import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/core/documents/presentation/document_actions.dart';
import 'package:mbe_ui/core/domain/payment_method.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/formatting/app_formatters.dart';
import 'package:mbe_ui/core/formatting/entity_ref.dart';
import 'package:mbe_ui/core/formatting/formatters_provider.dart';
import 'package:mbe_ui/core/layout/breakpoints.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/core/navigation/list_search_submit.dart';
import 'package:mbe_ui/core/widgets/catalog_action_icons.dart';
import 'package:mbe_ui/core/widgets/catalog_entity_picker.dart';
import 'package:mbe_ui/core/widgets/catalog_filter_bar.dart';
import 'package:mbe_ui/core/widgets/catalog_filter_sheet.dart';
import 'package:mbe_ui/core/widgets/catalog_search_bar.dart';
import 'package:mbe_ui/core/widgets/data_table_view.dart';
import 'package:mbe_ui/core/widgets/date_range_filter_chip.dart';
import 'package:mbe_ui/core/widgets/export_button.dart';
import 'package:mbe_ui/core/widgets/filter_field_grid.dart';
import 'package:mbe_ui/core/widgets/list_state_views.dart';
import 'package:mbe_ui/features/analytics/domain/detail_query.dart';
import 'package:mbe_ui/features/analytics/domain/payments_detail_link.dart';
import 'package:mbe_ui/features/analytics/presentation/detail/detail_providers.dart';
import 'package:mbe_ui/features/analytics/presentation/export/export_dialog.dart';
import 'package:mbe_ui/features/sales/domain/entities/payments_summary.dart';
import 'package:mbe_ui/features/sales/presentation/payments/payments_summary_provider.dart';
import 'package:mbe_ui/features/sales/presentation/payments/payments_summary_strip.dart';
import 'package:mbe_ui/features/catalog/data/customer_repository_impl.dart';
import 'package:mbe_ui/features/catalog/domain/entities/customer_list_item.dart';
import 'package:mbe_ui/features/catalog/data/facility_repository_impl.dart';
import 'package:mbe_ui/features/sales/data/cash_session_repository_impl.dart';
import 'package:mbe_ui/features/sales/domain/entities/cash_session.dart';
import 'package:mbe_ui/features/sales/domain/entities/customer_payment.dart';
import 'package:mbe_ui/features/sales/domain/payment_type.dart';
import 'package:mbe_ui/features/sales/presentation/payments/payment_link_providers.dart';
import 'package:mbe_ui/features/sales/presentation/payments/payment_widgets.dart';
import 'package:mbe_ui/features/sales/presentation/payments/payments_filter.dart';
import 'package:mbe_ui/features/sales/presentation/payments/record_payment_dialog.dart';
import 'package:mbe_ui/features/sales/presentation/payments/payments_list_controller.dart';
import 'package:mbe_ui/features/sales/presentation/register_controller.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';
import 'package:mbe_ui/core/design/design_theme_extensions.dart';

const paymentsPath = '/sales/payments';

/// Pagos: the facility's customer payments, newest first (spec 054 US1).
///
/// A standard list screen — filter row, list, pagination — and read-only: a
/// row opens the payment's own screen, and nothing here creates, verifies or
/// reverses a payment (FR-003). Gated by Customer Payments (8) read.
///
/// Both scopes have a search box: the facility scope searches by customer name
/// (`GET /customer-payments?search=`, spec 055), and a Payments Editor reader
/// can switch to the all-facilities scope (spec 054 US3), whose endpoint
/// searches by reference.
class PaymentsListScreen extends ConsumerWidget {
  const PaymentsListScreen({super.key, required this.query});

  final ListQuery query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final access = ref.watch(accessControlProvider);
    final canSearchAll = access.can(
      SystemObject.paymentsEditor,
      AccessRight.read,
    );
    final filter = PaymentsFilter.fromQuery(
      query,
      canSearchAllFacilities: canSearchAll,
    );
    final allFacilities = filter.scope == PaymentsScope.allFacilities;
    final canRecord = access.can(
      SystemObject.customerPayments,
      AccessRight.create,
    );
    final compact = LayoutBreakpoints.isCompact(context);
    final pageAsync = ref.watch(paymentsListControllerProvider(filter));
    // Spec 089: the summary and Exportar… need the payments family (33 or
    // 109); without it Pagos is the list alone, as before.
    final canSummary = canSeePaymentsSummary(access);
    final summaryKey = canSummary
        ? paymentsSummaryKey(
            filter,
            spansBranches: paymentsSummarySpansBranches(access, filter),
            userFacilityId: ref.watch(userFacilityIdProvider),
          )
        : null;
    final unapplied = unappliedFilters(filter);
    // Exportar… (research R5): a period, CustomerPayments read (the export
    // is the payments detail) and no list filter the file can't apply, so
    // it never holds rows the list hides.
    final exportKey =
        summaryKey != null &&
            unapplied.isEmpty &&
            canOpenDetail(access, api.DetailKind.payments)
        ? summaryKey
        : null;
    final fmt = ref.watch(formattersProvider);
    final spacing = Theme.of(context).spacing;
    // "Clear all" keeps the scope: leaving "all facilities" is the switch's
    // job, not a filter's.
    final clearedPath = paymentsQueryForScope(
      const ListQuery(),
      filter.scope,
    ).toUri(paymentsPath).toString();

    final filterBar = CatalogFilterBar(
      // The facility scope searches by customer name and the
      // all-facilities scope by reference (spec 055 FR-009, FR-011). The
      // box is the same widget in both, so it is re-created when the
      // scope changes: its text comes from the address, which a switch
      // clears (FR-012).
      search: KeyedSubtree(
        key: ValueKey(filter.scope),
        child: CatalogSearchBar(
          key: const Key('payments_search_field'),
          label: allFacilities
              ? l10n.paymentsSearchReferenceHint
              : l10n.paymentsSearchCustomerHint,
          searchTooltip: l10n.searchButtonTooltip,
          initialValue:
              (allFacilities ? filter.reference : filter.customerSearch) ?? '',
          onSubmitted: (value) => submitCatalogSearch(
            context: context,
            query: query,
            path: paymentsPath,
            submitted: value,
            current:
                (allFacilities ? filter.reference : filter.customerSearch) ??
                '',
            refresh: () =>
                ref.invalidate(paymentsListControllerProvider(filter)),
          ),
        ),
      ),
      // The scope switch exists only for a Payments Editor reader —
      // absent, not disabled, for everyone else (FR-002). "Registrar
      // pago" likewise needs Customer Payments create (spec 059 FR-010).
      actions: [
        if (exportKey != null) _PaymentsExportButton(summaryKey: exportKey),
        if (canRecord)
          FilledButton.icon(
            key: const Key('payments_record_button'),
            icon: const Icon(Icons.add),
            label: Text(
              compact
                  ? l10n.paymentRecordActionShort
                  : l10n.paymentRecordAction,
            ),
            onPressed: () => showRecordPaymentDialog(context),
          ),
        if (canSearchAll)
          SegmentedButton<PaymentsScope>(
            key: const Key('payments_scope_switch'),
            showSelectedIcon: false,
            segments: [
              ButtonSegment(
                value: PaymentsScope.facility,
                label: Text(l10n.paymentsScopeFacility),
              ),
              ButtonSegment(
                value: PaymentsScope.allFacilities,
                label: Text(l10n.paymentsScopeAll),
              ),
            ],
            selected: {filter.scope},
            onSelectionChanged: (selection) => context.go(
              paymentsQueryForScope(
                query,
                selection.first,
              ).toUri(paymentsPath).toString(),
            ),
          ),
      ],
      filters: [
        Badge.count(
          count: filter.activeFilterCount,
          isLabelVisible: filter.hasActiveFilters,
          child: IconButton.outlined(
            key: const Key('payments_filter_button'),
            icon: const Icon(Icons.tune),
            tooltip: l10n.filtersTooltip,
            onPressed: () => showCatalogFilterSheet<ListQuery>(
              context,
              title: l10n.filtersButton,
              clearAllLabel: l10n.clearAllFilters,
              applyLabel: l10n.applyFilters,
              initial: query.copyWith(pageIndex: 0),
              cleared: paymentsQueryForScope(
                const ListQuery(),
                filter.scope,
              ).copyWith(search: query.search),
              onApply: (applied) {
                // "Resumen por" doesn't change the list, so choosing only
                // that keeps the page.
                final sameList =
                    applied.withFacet('summary', null) ==
                    query.withFacet('summary', null).copyWith(pageIndex: 0);
                final next = sameList
                    ? applied.copyWith(pageIndex: query.pageIndex)
                    : applied;
                context.go(next.toUri(paymentsPath).toString());
              },
              builder: (draft, onChanged) => _PaymentsFiltersPanel(
                query: draft,
                canSearchAllFacilities: canSearchAll,
                onChanged: onChanged,
              ),
            ),
          ),
        ),
      ],
    );
    // The summary shares the filter bar's and the table's inset, so the
    // screen has one leading edge (#446).
    final summary = canSummary
        ? Padding(
            padding: EdgeInsets.symmetric(horizontal: spacing.cardPadding),
            child: PaymentsSummaryStrip(
              summaryKey: summaryKey,
              unapplied: unapplied,
              canOpen: canOpenDetail(access, api.DetailKind.payments),
            ),
          )
        : null;
    final list =
        // A refusal is not a failure (spec 055 FR-016): the user isn't
        // allowed these payments, and asking again won't change that.
        _isForbidden(pageAsync)
        ? const _ListForbidden()
        : CatalogListStateView<CustomerPayment>(
            state: pageAsync,
            // The filter's own reading, not `query.isFiltered`: it knows which
            // scope the address's `search` belongs to, and that nothing but
            // the facets and that search narrows the list.
            isFiltered: filter.isNarrowed,
            emptyMessage: l10n.paymentsListEmpty,
            clearFiltersLabel: l10n.clearFiltersButton,
            onClearFilters: () => context.go(clearedPath),
            retryLabel: l10n.retryButton,
            onRetry: () =>
                ref.invalidate(paymentsListControllerProvider(filter)),
            onData: (page) => DataTableView<CustomerPayment>(
              key: const Key('payments_table'),
              columns: [
                DataTableColumn.id(
                  label: l10n.paymentsColumnFolio,
                  fixedWidth: 90,
                  text: (p) => '${p.serial}',
                ),
                DataTableColumn.timestamp(
                  label: l10n.paymentsColumnDate,
                  size: ColumnSize.L,
                  text: (p) => fmt.display.dateTime(p.date),
                ),
                if (allFacilities)
                  DataTableColumn(
                    label: l10n.paymentsColumnFacility,
                    size: ColumnSize.M,
                    cellBuilder: (context, p) => _FacilityNameCell(
                      facilityId: p.facilityId,
                      name: p.facilityName,
                    ),
                  ),
                DataTableColumn(
                  label: l10n.paymentsColumnCustomer,
                  size: ColumnSize.L,
                  cellBuilder: (context, p) => PaymentCustomerName(
                    customerId: p.customerId,
                    name: p.customerName,
                  ),
                ),
                // The amounts are as wide as the page's widest, so none is cut
                // (#618).
                DataTableColumn.fitted(
                  label: l10n.paymentsColumnAmount,
                  numeric: true,
                  fitText: (p) => paymentAmountLabel(fmt, p.amount, p.currency),
                  cellBuilder: (context, p) =>
                      Text(paymentAmountLabel(fmt, p.amount, p.currency)),
                ),
                DataTableColumn(
                  label: l10n.paymentsColumnMethod,
                  size: ColumnSize.L,
                  cellBuilder: (context, p) => PaymentMethodText(payment: p),
                ),
                DataTableColumn.text(
                  label: l10n.paymentsColumnReference,
                  size: ColumnSize.M,
                  text: (p) => p.reference ?? emptyValuePlaceholder,
                ),
                DataTableColumn(
                  label: l10n.paymentsColumnType,
                  size: ColumnSize.M,
                  cellBuilder: (context, p) =>
                      Text(paymentTypeLabel(l10n, p.type)),
                ),
                DataTableColumn.fitted(
                  label: l10n.paymentsColumnUnapplied,
                  numeric: true,
                  fitText: (p) =>
                      paymentAmountLabel(fmt, p.unapplied, p.currency),
                  cellBuilder: (context, p) =>
                      Text(paymentAmountLabel(fmt, p.unapplied, p.currency)),
                ),
                DataTableColumn(
                  label: l10n.paymentsColumnVerified,
                  // An icon, not a chip (spec 055): only the header
                  // needs the room.
                  fixedWidth: 110,
                  cellBuilder: (context, p) =>
                      PaymentVerifiedIcon(verified: p.isVerified),
                ),
              ],
              rows: page.items,
              pagination: page,
              shrinkWrap: compact,
              onPageChanged: (pageIndex) => context.go(
                query
                    .copyWith(pageIndex: pageIndex)
                    .toUri(paymentsPath)
                    .toString(),
              ),
              // A payment is read-only here (spec 054 FR-003), so a row has no
              // Edit: the row tap opens the payment, and the only icon is the
              // ticket of a credit payment or advance (spec 055 FR-002).
              rowActionsBuilder: (context, p) => buildCatalogRowActions(
                editTooltip: l10n.editActionTooltip,
                extraActions: [
                  if (canShowPaymentTicket(access, p))
                    CatalogRowAction(
                      key: Key('payment_view_ticket_${p.customerPaymentId}'),
                      icon: Icons.receipt_long_outlined,
                      tooltip: l10n.paymentViewTicketTooltip,
                      onPressed: () => ref
                          .read(documentActionsProvider)
                          .preview(context, paymentTicketRef(l10n, p)),
                    ),
                ],
              ),
              onRowTap: (p) =>
                  context.push('$paymentsPath/${p.customerPaymentId}'),
            ),
          );

    if (!compact) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: spacing.fieldGapVertical,
        children: [
          filterBar,
          ?summary,
          Expanded(child: list),
        ],
      );
    }
    // A phone (spec 089 US7, as specs 087 and 088): the summary's facts can
    // outgrow the screen at a large text size, so the whole screen is one
    // vertical scroll. The table is sized to its rows and scrolls sideways
    // inside itself; loading, failed and empty fill what is left.
    final shown = pageAsync.hasError ? null : pageAsync.value;
    return CustomScrollView(
      key: const Key('payments_compact_scroll'),
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: spacing.fieldGapVertical,
            children: [filterBar, ?summary],
          ),
        ),
        SliverToBoxAdapter(child: SizedBox(height: spacing.fieldGapVertical)),
        if (shown != null && shown.items.isNotEmpty && !_isForbidden(pageAsync))
          SliverToBoxAdapter(child: list)
        else
          SliverFillRemaining(hasScrollBody: false, child: list),
      ],
    );
  }
}

/// Exportar… (spec 089 US4, research R5): the payments detail with no flag
/// over the summary's period, branch and filters, through 085's export. The
/// server's first page gives the count, so it waits for that and stays off
/// for an empty list.
class _PaymentsExportButton extends ConsumerWidget {
  const _PaymentsExportButton({required this.summaryKey});

  final PaymentsSummaryKey summaryKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final k = summaryKey;
    final source = paymentsExportSource(
      start: k.start,
      end: k.end,
      facilityId: k.facilityId,
      customerId: k.customerId,
      methodCode: k.methodCode,
      cashSessionId: k.cashSessionId,
    );
    final detail = ref.watch(detailPageProvider(source.query));
    final VoidCallback? onPressed = switch (detail.value) {
      final DetailPage page when !detail.isLoading && page.page.total > 0 =>
        () {
          final d = ref.read(formattersProvider).display;
          final facilityId = k.facilityId;
          final branch = facilityId == null
              ? l10n.analyticsAllBranches
              : ref.read(facilityDisplayNameProvider(facilityId)).value ??
                    entityRef(l10n, EntityKind.facility, facilityId);
          showAnalyticsExportDialog(
            context,
            source: source,
            title: l10n.paymentsMenuTitle,
            total: page.page.total,
            // No VAT text: it doesn't affect payments (#617).
            scope:
                '${l10n.dateRangeFilterRange(d.date(k.start), d.date(k.end))}'
                ' · $branch',
          );
        },
      _ => null,
    };
    // Pagos' action row already holds the scope switch and Registrar pago:
    // with larger text the labelled button no longer fits beside them, so
    // it takes the compact form (icon and tooltip) there too.
    return ExportButton(
      buttonKey: const Key('payments_export'),
      compact:
          LayoutBreakpoints.isCompact(context) ||
          MediaQuery.textScalerOf(context).scale(1) > 1,
      onPressed: onPressed,
    );
  }
}

/// Whether the server refused the list outright (403): mbe-api now checks the
/// facility of a list request itself (mbe-api#273). The client never asks for
/// another facility without Payments Editor read, so this is rare — an access
/// change in mid-session — but a retry button on it would be wrong.
bool _isForbidden(AsyncValue<Object?> page) {
  final error = page.error;
  return error != null &&
      switch (toAppError(error)) {
        ServerError(statusCode: 403) => true,
        _ => false,
      };
}

/// The list's "not allowed" state: a message and nothing to retry.
class _ListForbidden extends StatelessWidget {
  const _ListForbidden();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final spacing = Theme.of(context).spacing;
    return Center(
      child: Padding(
        padding: EdgeInsets.all(spacing.screenMargin),
        child: Text(
          l10n.paymentsListForbidden,
          key: const Key('payments_list_forbidden'),
          style: Theme.of(context).textTheme.bodyLarge,
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

/// A facility's name, falling back to its number while loading or when it
/// can't be resolved.
class _FacilityNameCell extends ConsumerWidget {
  const _FacilityNameCell({required this.facilityId, this.name});

  final int facilityId;

  /// The server's joined name, shown before any lookup.
  final String? name;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text =
        name ??
        ref.watch(facilityDisplayNameProvider(facilityId)).value ??
        entityRef(
          AppLocalizations.of(context)!,
          EntityKind.facility,
          facilityId,
        );
    return Tooltip(
      message: text,
      child: Text(text, overflow: TextOverflow.ellipsis, maxLines: 1),
    );
  }
}

/// The drawer's facets (FR-006, FR-007, FR-006a).
///
/// In the all-facilities scope only the customer and the date range are
/// offered — the endpoint has no other filters (FR-012).
class _PaymentsFiltersPanel extends ConsumerWidget {
  const _PaymentsFiltersPanel({
    required this.query,
    required this.onChanged,
    required this.canSearchAllFacilities,
  });

  final ListQuery query;
  final ValueChanged<ListQuery> onChanged;
  final bool canSearchAllFacilities;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = PaymentsFilter.fromQuery(
      query,
      canSearchAllFacilities: canSearchAllFacilities,
    );
    final allFacilities = filter.scope == PaymentsScope.allFacilities;
    final l10n = AppLocalizations.of(context)!;
    final access = ref.watch(accessControlProvider);
    final spacing = Theme.of(context).spacing;
    final titleStyle = Theme.of(context).textTheme.titleSmall;

    final customerName = filter.customerId == null
        ? null
        : ref.watch(customerDisplayNameProvider(filter.customerId!)).value;
    // Spec 089 research R3: "Resumen por" only for a user who sees the
    // summary, and only when it can span branches.
    final offersSummaryBy =
        canSeePaymentsSummary(access) &&
        paymentsSummarySpansBranches(access, filter);
    final sessionLabel = filter.cashSessionId == null
        ? null
        : ref.watch(cashSessionLabelProvider(filter.cashSessionId!)).value;

    return FilterFieldGrid(
      children: [
        WideFilterField(
          child: CatalogEntityPicker<CustomerListItem>(
            key: const Key('payments_filter_customer'),
            label: l10n.paymentsFilterCustomer,
            displayStringForOption: (c) => '${c.code} — ${c.name}',
            optionsBuilder: (search) async {
              final result = await ref
                  .read(customerRepositoryProvider)
                  .list(search: search.isEmpty ? null : search, limit: 10);
              return result.items;
            },
            onSelected: (c) => onChanged(
              query
                  .withFacet('customer', '${c.customerId}')
                  .copyWith(pageIndex: 0),
            ),
            initialDisplayText: customerName ?? filter.customerId?.toString(),
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: spacing.sm,
          children: [
            Text(l10n.paymentsFilterDate, style: titleStyle),
            DateRangeFilterChip(
              from: filter.dateFrom,
              to: filter.dateTo,
              isToday: false,
              onChanged: (range) => onChanged(
                query
                    .withFacet(
                      'date-from',
                      encodePaymentsDateFacet(range.start),
                    )
                    .withFacet('date-to', encodePaymentsDateFacet(range.end))
                    .copyWith(pageIndex: 0),
              ),
              onClear: () => onChanged(
                query
                    .withFacet('date-from', null)
                    .withFacet('date-to', null)
                    .copyWith(pageIndex: 0),
              ),
            ),
          ],
        ),
        if (offersSummaryBy)
          DropdownButtonFormField<SummaryBy>(
            key: Key('payments_filter_summary_by_${filter.summaryBy.wire}'),
            style: Theme.of(context).dropdownValue,
            initialValue: filter.summaryBy,
            isExpanded: true,
            decoration: InputDecoration(labelText: l10n.paymentsSummaryBy),
            items: [
              DropdownMenuItem(
                value: SummaryBy.method,
                child: Text(l10n.paymentsSummaryByMethod),
              ),
              DropdownMenuItem(
                value: SummaryBy.facility,
                child: Text(l10n.paymentsSummaryByFacility),
              ),
            ],
            onChanged: (by) => onChanged(
              query.withFacet(
                'summary',
                by == null || by == SummaryBy.method ? null : by.wire,
              ),
            ),
          ),
        if (!allFacilities)
          DropdownButtonFormField<int?>(
            key: Key('payments_filter_method_${filter.methodCode}'),
            style: Theme.of(context).dropdownValue,
            initialValue: filter.methodCode,
            isExpanded: true,
            decoration: InputDecoration(labelText: l10n.paymentsFilterMethod),
            items: [
              DropdownMenuItem<int?>(
                value: null,
                child: Text(l10n.paymentsFilterMethodAll),
              ),
              for (final method in PaymentMethod.values)
                DropdownMenuItem<int?>(
                  value: method.code,
                  child: Text(paymentMethodLabel(l10n, method.code)),
                ),
            ],
            onChanged: (code) => onChanged(
              query
                  .withFacet('method', code == null ? null : '$code')
                  .copyWith(pageIndex: 0),
            ),
          ),
        if (!allFacilities)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: spacing.sm,
            children: [
              Text(l10n.paymentsFilterVerified, style: titleStyle),
              Wrap(
                spacing: spacing.sm,
                runSpacing: spacing.sm,
                children: [
                  for (final (key, label, value) in [
                    ('any', l10n.paymentsVerifiedAny, null),
                    ('yes', l10n.paymentsVerifiedYes, true),
                    ('no', l10n.paymentsVerifiedNo, false),
                  ])
                    ChoiceChip(
                      key: Key('payments_filter_verified_$key'),
                      label: Text(label),
                      selected: filter.verified == value,
                      onSelected: (_) => onChanged(
                        query
                            .withFacet(
                              'verified',
                              value == null ? null : '$value',
                            )
                            .copyWith(pageIndex: 0),
                      ),
                    ),
                ],
              ),
            ],
          ),
        // The cash-session lookups are gated by POS (44) read on the server,
        // so the facet is absent — not disabled — without it (FR-006a). Like the
        // method and verified facets it is offered in the facility scope only.
        if (!allFacilities && access.can(SystemObject.pos, AccessRight.read))
          WideFilterField(
            child: CatalogEntityPicker<CashSession>(
              key: const Key('payments_filter_cash_session'),
              label: l10n.paymentsFilterCashSession,
              displayStringForOption: (s) =>
                  cashSessionLabel(s, ref.read(formattersProvider)),
              optionsBuilder: (search) => cashSessionPickerOptions(
                ref.read(cashSessionRepositoryProvider),
                facilityId: ref.read(userFacilityIdProvider),
                query: search,
              ),
              onSelected: (s) => onChanged(
                query
                    .withFacet('cash-session', '${s.cashSessionId}')
                    .copyWith(pageIndex: 0),
              ),
              initialDisplayText:
                  sessionLabel ??
                  (filter.cashSessionId == null
                      ? null
                      : '#${filter.cashSessionId}'),
            ),
          ),
      ],
    );
  }
}
