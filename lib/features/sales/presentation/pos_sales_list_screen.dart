import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/access/access_right.dart';
import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/documents/domain/document_kind.dart';
import 'package:mbe_ui/core/documents/domain/document_ref.dart';
import 'package:mbe_ui/core/documents/presentation/document_actions.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/core/navigation/list_search_submit.dart';
import 'package:mbe_ui/core/widgets/catalog_action_icons.dart';
import 'package:mbe_ui/core/widgets/catalog_filter_bar.dart';
import 'package:mbe_ui/core/widgets/catalog_filter_sheet.dart';
import 'package:mbe_ui/core/widgets/catalog_search_bar.dart';
import 'package:mbe_ui/core/widgets/data_table_view.dart';
import 'package:mbe_ui/core/widgets/date_range_filter_chip.dart';
import 'package:mbe_ui/core/formatting/formatters_provider.dart';
import 'package:mbe_ui/core/widgets/filter_field_grid.dart';
import 'package:mbe_ui/core/widgets/list_state_views.dart';
import 'package:mbe_ui/features/sales/domain/entities/current_session.dart';
import 'package:mbe_ui/features/sales/domain/entities/open_sale.dart';
import 'package:mbe_ui/features/sales/domain/entities/sale.dart';
import 'package:mbe_ui/features/sales/domain/sale_workability.dart';
import 'package:mbe_ui/features/sales/presentation/current_session_controller.dart';
import 'package:mbe_ui/features/sales/presentation/open_sales_selector_controller.dart';
import 'package:mbe_ui/features/sales/presentation/pos_sales_list_controller.dart';
import 'package:mbe_ui/features/sales/presentation/register_controller.dart';
import 'package:mbe_ui/features/sales/presentation/widgets/pos_sale_status_chip.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

const _posPath = '/sales/pos';

/// The register's sales (spec 023 contracts/pos-sales-list.md) — what
/// `/sales/pos` renders now that the sale itself lives at the top-level
/// `/sales/pos/new` / `/sales/pos/:saleId` routes (`PosWorkspaceScreen`).
///
/// [query] is decoded from the route by the router builder, exactly like
/// every other catalog list screen — the URL is this screen's only source of
/// view state.
class PosSalesListScreen extends ConsumerWidget {
  const PosSalesListScreen({super.key, required this.query});

  final ListQuery query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final pointSale = ref.watch(registerPointSaleProvider);

    // FR-003 / Edge Cases: distinct from "no sales in range" — no query is
    // issued at all when the signed-in user has no register configured.
    if (pointSale == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            key: const Key('pos_sales_no_register'),
            l10n.posSalesNoRegister,
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    // Read once and reused: the filter's default range and every "is this
    // filtered?" question below must be judged against the same instant.
    final today = DateTime.now();
    final filter = PosSalesFilter.fromQuery(query, today: today);
    final pageAsync = ref.watch(
      posSalesListControllerProvider(pointSale, filter),
    );

    // The register's open-sales set — already computed for today by the
    // header selector's own provider — is exactly what `saleIsWorkable`
    // needs for the one case a summary alone cannot decide (a zero-balance
    // paid sale). An unresolved/failed lookup degrades to an *empty* set,
    // per `saleIsWorkable`'s own contract — not a gate on the whole
    // workability check: a draft or a completed sale with a balance is
    // workable independent of this set, and must not be held hostage by it
    // still loading.
    final resumableIds =
        ref
            .watch(openSalesSelectorControllerProvider(pointSale))
            .value
            ?.map((sale) => sale.id)
            .toSet() ??
        const <int>{};

    final access = ref.watch(accessControlProvider);
    final canUpdate = access.can(SystemObject.salesOrders, AccessRight.update);
    final canCreate = access.can(SystemObject.pos, AccessRight.create);
    final canViewTicket = canOpenDocument(access, DocumentKind.saleTicket);
    final sessionOpen =
        ref.watch(currentSessionControllerProvider).value?.state !=
        SessionState.none;
    final fmt = ref.watch(formattersProvider);

    void goTo(ListQuery updated) =>
        context.go(updated.toUri(_posPath).toString());

    // spec 047 FR-001/FR-002 (contracts C1): the cached state may be hours
    // old, so it is re-read at the tap. Open starts a sale; stale goes to
    // that session's close screen with the reason; none keeps the button's
    // own disabled explanation.
    Future<void> startNewSale() async {
      final messenger = ScaffoldMessenger.of(context);
      final router = GoRouter.of(context);
      final current = await ref.refresh(
        currentSessionControllerProvider.future,
      );
      switch (current.state) {
        case SessionState.open:
          await router.push('$_posPath/new');
        case SessionState.stale:
          messenger.showSnackBar(
            SnackBar(content: Text(l10n.posSessionExpiredRedirect)),
          );
          // Pushed, not `go`: the close screen is a top-level route with no
          // side navigation, so replacing the stack left no way back.
          await router.push(
            '/sales/cash-sessions/${current.session!.cashSessionId}',
          );
        case SessionState.none:
          messenger.showSnackBar(
            SnackBar(content: Text(l10n.posSalesNewSaleBlockedNoSession)),
          );
      }
    }

    Future<void> openSale(int saleId) async {
      await context.push('$_posPath/$saleId');
      if (!context.mounted) return;
      // FR-009: a sale finished or abandoned in the workspace must not still
      // read as open once the cashier is back on the list.
      ref.invalidate(posSalesListControllerProvider(pointSale, filter));
      ref.invalidate(openSalesSelectorControllerProvider(pointSale));
    }

    return Column(
      children: [
        CatalogFilterBar(
          search: CatalogSearchBar(
            key: const Key('pos_sales_search_field'),
            label: l10n.posSalesSearchLabel,
            searchTooltip: l10n.searchButtonTooltip,
            initialValue: filter.search,
            onSubmitted: (value) => submitCatalogSearch(
              context: context,
              query: query,
              path: _posPath,
              submitted: value,
              current: filter.search,
              refresh: () => ref.invalidate(
                posSalesListControllerProvider(pointSale, filter),
              ),
            ),
          ),
          actions: [
            _NewSaleAction(
              canCreate: canCreate,
              sessionOpen: sessionOpen,
              onPressed: startNewSale,
            ),
          ],
          filters: [
            Badge.count(
              count: filter.activeFilterCount(today),
              isLabelVisible: filter.hasActiveFilters(today),
              child: IconButton.outlined(
                key: const Key('pos_sales_filter_button'),
                icon: const Icon(Icons.tune),
                tooltip: l10n.filtersTooltip,
                onPressed: () => showCatalogFilterSheet(
                  context,
                  title: l10n.filtersButton,
                  clearAllLabel: l10n.clearAllFilters,
                  applyLabel: l10n.applyFilters,
                  onClearAll: () => goTo(
                    query
                        .withFacet('date-from', null)
                        .withFacet('date-to', null)
                        .withFacet('status', null)
                        .copyWith(pageIndex: 0),
                  ),
                  builder: (_) => CurrentListQueryBuilder(
                    builder: (context, currentQuery) => _PosSalesFiltersPanel(
                      query: currentQuery,
                      today: today,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        Expanded(
          child: CatalogListStateView<OpenSale>(
            state: pageAsync,
            // `emptyMessage` renders only for the plain (unfiltered) empty
            // state — a filtered-empty result gets the shared generic
            // message every other catalog uses, driven by `isFiltered`
            // alone (list_state_views.dart), not a second custom string.
            isFiltered:
                !filter.isToday(today) ||
                filter.status != null ||
                filter.search.isNotEmpty,
            emptyMessage: l10n.posSalesEmptyToday,
            clearFiltersLabel: l10n.clearFiltersButton,
            onClearFilters: () => context.go(_posPath),
            retryLabel: l10n.retryButton,
            onRetry: () => ref.invalidate(
              posSalesListControllerProvider(pointSale, filter),
            ),
            onData: (page) => DataTableView<OpenSale>(
              key: const Key('pos_sales_list_table'),
              columns: [
                DataTableColumn.id(
                  label: l10n.posSalesColumnReference,
                  size: ColumnSize.S,
                  text: (sale) => '${sale.serial ?? sale.id}',
                ),
                DataTableColumn.timestamp(
                  label: l10n.posSalesColumnDate,
                  size: ColumnSize.M,
                  text: (sale) => fmt.display.dateTime(sale.date),
                ),
                DataTableColumn.text(
                  label: l10n.posSalesColumnCustomer,
                  text: posSaleCustomerLabel,
                  size: ColumnSize.L,
                ),
                DataTableColumn(
                  label: l10n.posSalesColumnStatus,
                  // A status badge is never truncated (constitution §VI);
                  // a proportional width clipped "Pagada" to "Pagac"
                  // (#192). Fits the widest label plus the cell padding; the
                  // table grows it with the text size (spec 027, #330).
                  fixedWidth: statusColumnWidth(context, [
                    for (final s in SaleStatus.values)
                      posSaleStatusLabel(l10n, s),
                  ]),
                  cellBuilder: (context, sale) =>
                      PosSaleStatusChip(status: sale.status),
                ),
                DataTableColumn(
                  label: l10n.posSalesColumnTotal,
                  numeric: true,
                  size: ColumnSize.S,
                  cellBuilder: (context, sale) =>
                      Text(fmt.display.currency(sale.total)),
                ),
                DataTableColumn(
                  label: l10n.posSalesColumnBalance,
                  numeric: true,
                  size: ColumnSize.S,
                  cellBuilder: (context, sale) =>
                      Text(fmt.display.currency(sale.balance)),
                ),
              ],
              rows: page.items,
              pagination: page,
              onPageChanged: (pageIndex) => context.go(
                query.copyWith(pageIndex: pageIndex).toUri(_posPath).toString(),
              ),
              rowActionsBuilder: (context, sale) {
                // A draft or a completed sale with a balance is workable
                // independent of `resumableIds` — only a zero-balance paid
                // sale actually consults it, and an unresolved set then
                // reads as provisionally not workable (data-model §3)
                // rather than offering an Edit that would land on a
                // refusal.
                final workable = saleIsWorkable(
                  sale,
                  resumableIds: resumableIds,
                );
                // Absent uniformly whether the reason is the RBAC privilege
                // or the sale's own state (constitution §VI: a row action a
                // user cannot use is hidden, never shown disabled) — the
                // status chip already tells a cashier *why* a finished or
                // cancelled sale has no Edit icon, so nothing here repeats it.
                return buildCatalogRowActions(
                  editTooltip: l10n.editActionTooltip,
                  onEdit: canUpdate && workable
                      ? () => openSale(sale.id)
                      : null,
                  // spec 044 FR-003: the one extra row action Principle VI
                  // allows beyond Edit — a ticket for every saved sale, in
                  // any state (the server prints the pre-payment ticket for a
                  // draft and the receipt for a completed one). Absent, not
                  // disabled, without sales-orders read.
                  extraActions: [
                    if (canViewTicket)
                      CatalogRowAction(
                        key: Key('pos_sale_view_ticket_${sale.id}'),
                        icon: Icons.receipt_long_outlined,
                        tooltip: l10n.posSaleViewTicketTooltip,
                        onPressed: () => ref
                            .read(documentActionsProvider)
                            .preview(
                              context,
                              saleTicketRef(
                                l10n,
                                id: sale.id,
                                serial: sale.serial,
                              ),
                            ),
                      ),
                  ],
                );
              },
              // FR-006a: a stray click always opens the sale, read-only for
              // anything the row's own Edit icon would not offer — the
              // workspace itself decides editable vs. read-only from the
              // sale's status, not this list.
              onRowTap: (sale) => openSale(sale.id),
            ),
          ),
        ),
      ],
    );
  }
}

/// The list's primary action (contracts/pos-sales-list.md §7): enabled with
/// an open/stale cash session, disabled with a reason when there is none,
/// absent without the `pos` create privilege.
class _NewSaleAction extends StatelessWidget {
  const _NewSaleAction({
    required this.canCreate,
    required this.sessionOpen,
    required this.onPressed,
  });

  final bool canCreate;
  final bool sessionOpen;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    if (!canCreate) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;

    final button = FilledButton.icon(
      key: const Key('pos_sales_new_sale_button'),
      icon: Icon(CatalogAction.create.icon),
      label: Text(l10n.posSalesNewSaleAction),
      onPressed: sessionOpen ? onPressed : null,
    );
    if (sessionOpen) return button;
    return Tooltip(
      message: l10n.posSalesNewSaleBlockedNoSession,
      child: button,
    );
  }
}

/// The list's two facets (spec 027 US4, contracts/pos-sales-list.md §4):
/// date range and status, moved off the filter row into the shared drawer
/// (constitution §VI) — mirroring `cash_sessions_screen.dart`'s
/// `_CashSessionFiltersPanel`. `search` has no facet here: it stays in the
/// filter row's own search box, outside the drawer.
class _PosSalesFiltersPanel extends StatelessWidget {
  const _PosSalesFiltersPanel({required this.query, required this.today});

  final ListQuery query;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final filter = PosSalesFilter.fromQuery(query, today: today);
    final l10n = AppLocalizations.of(context)!;

    void goTo(ListQuery updated) =>
        context.go(updated.toUri(_posPath).toString());

    return FilterFieldGrid(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Text(
              l10n.dateRangeFilterLabel,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            DateRangeFilterChip(
              from: filter.from,
              to: filter.to,
              isToday: filter.isToday(today),
              onChanged: (range) => goTo(
                query
                    .withFacet(
                      'date-from',
                      encodePosSalesDateFacet(range.start),
                    )
                    .withFacet('date-to', encodePosSalesDateFacet(range.end))
                    .copyWith(pageIndex: 0),
              ),
              onClear: () => goTo(
                query
                    .withFacet('date-from', null)
                    .withFacet('date-to', null)
                    .copyWith(pageIndex: 0),
              ),
            ),
          ],
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Text(
              l10n.posSalesStatusFilterLabel,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  key: const Key('pos_sales_filter_status_all'),
                  label: Text(l10n.posSalesStatusFilterAll),
                  selected: filter.status == null,
                  onSelected: (_) => goTo(
                    query.withFacet('status', null).copyWith(pageIndex: 0),
                  ),
                ),
                for (final status in SaleStatus.values)
                  ChoiceChip(
                    key: Key('pos_sales_filter_status_${status.name}'),
                    label: Text(posSaleStatusLabel(l10n, status)),
                    selected: filter.status == status,
                    onSelected: (_) => goTo(
                      query
                          .withFacet('status', status.name)
                          .copyWith(pageIndex: 0),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

/// The ticket of a sale, titled by its folio, or by its id padded as mbe-api
/// pads the file name (`ticket-00000007.pdf`) while it has none yet.
DocumentRef saleTicketRef(
  AppLocalizations l10n, {
  required int id,
  int? serial,
}) => DocumentRef(
  kind: DocumentKind.saleTicket,
  recordId: id,
  title: l10n.documentTicketTitle(
    serial?.toString() ?? id.toString().padLeft(8, '0'),
  ),
);
