import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/access/access_right.dart';
import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/formatting/entity_ref.dart';
import 'package:mbe_ui/core/formatting/formatters_provider.dart';
import 'package:mbe_ui/core/layout/breakpoints.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/core/widgets/catalog_entity_picker.dart';
import 'package:mbe_ui/core/widgets/catalog_filter_bar.dart';
import 'package:mbe_ui/core/widgets/catalog_filter_sheet.dart';
import 'package:mbe_ui/core/widgets/data_table_view.dart';
import 'package:mbe_ui/core/widgets/date_range_filter_chip.dart';
import 'package:mbe_ui/core/widgets/error_banner.dart';
import 'package:mbe_ui/core/widgets/filter_field_grid.dart';
import 'package:mbe_ui/core/widgets/list_state_views.dart';
import 'package:mbe_ui/core/widgets/record_id_text.dart';
import 'package:mbe_ui/features/catalog/data/employee_repository_impl.dart';
import 'package:mbe_ui/features/catalog/data/facility_repository_impl.dart';
import 'package:mbe_ui/features/catalog/domain/entities/employee_list_item.dart';
import 'package:mbe_ui/features/catalog/domain/entities/facility_list_item.dart';
import 'package:mbe_ui/features/sales/domain/entities/expense_voucher.dart';
import 'package:mbe_ui/features/sales/presentation/current_session_controller.dart';
import 'package:mbe_ui/features/sales/presentation/expense_vouchers/expense_voucher_actions.dart';
import 'package:mbe_ui/features/sales/presentation/expense_vouchers/expense_voucher_availability.dart';
import 'package:mbe_ui/features/sales/presentation/expense_vouchers/expense_voucher_status_chip.dart';
import 'package:mbe_ui/features/sales/presentation/expense_vouchers/expense_vouchers_filter.dart';
import 'package:mbe_ui/features/sales/presentation/expense_vouchers/expense_vouchers_list_controller.dart';
import 'package:mbe_ui/features/sales/presentation/expense_vouchers/voucher_current_employee.dart';
import 'package:mbe_ui/features/sales/presentation/expense_vouchers/voucher_facility_name.dart';
import 'package:mbe_ui/features/sales/presentation/expense_vouchers/voucher_session_banner.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

const expenseVouchersPath = '/sales/expense-vouchers';

/// Tickets de gasto: the vouchers the server returns for the user, newest
/// first (spec 081 US1, contracts/ui-contract.md "List screen"). Gated by
/// ExpenseTicket (SystemObject 82) read, at the route.
///
/// A voucher is a document, so a row has no icons and its tap opens the
/// detail screen (§VI document reading). The API has no text search, so the
/// filter row has no search control.
class ExpenseVouchersListScreen extends ConsumerStatefulWidget {
  const ExpenseVouchersListScreen({super.key, required this.query});

  final ListQuery query;

  @override
  ConsumerState<ExpenseVouchersListScreen> createState() =>
      _ExpenseVouchersListScreenState();
}

class _ExpenseVouchersListScreenState
    extends ConsumerState<ExpenseVouchersListScreen> {
  /// The refusal of the last Nuevo ticket, shown under the filter row.
  AppError? _createError;
  bool _creating = false;

  Future<void> _create() async {
    setState(() {
      _creating = true;
      _createError = null;
    });
    final (:error, :id) = await ref
        .read(expenseVoucherActionsProvider.notifier)
        .create();
    if (!mounted) return;
    setState(() {
      _creating = false;
      _createError = error;
    });
    if (id != null) context.push('$expenseVouchersPath/$id');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final spacing = Theme.of(context).spacing;
    final access = ref.watch(accessControlProvider);
    final query = widget.query;
    final filter = ExpenseVouchersFilter.fromQuery(query);
    final pageAsync = ref.watch(expenseVouchersListControllerProvider(filter));
    final fmt = ref.watch(formattersProvider);
    final compact = LayoutBreakpoints.isCompact(context);
    final clearedPath = const ListQuery().toUri(expenseVouchersPath).toString();

    // ExpenseTicket (82) create, and a valid cash session (FR-002, R5). While
    // the session loads the button is shown disabled, with no banner yet.
    final session = ref.watch(currentSessionControllerProvider);
    final availability = canCreateVoucher(access, session.value);
    final sessionKnown = session.hasValue;
    final banner = !sessionKnown
        ? null
        : switch (availability) {
            CreateVoucherAvailability.noSession => const VoucherSessionBanner(
              kind: VoucherSessionBannerKind.noSession,
            ),
            CreateVoucherAvailability.staleSession => VoucherSessionBanner(
              kind: VoucherSessionBannerKind.stale,
              sessionId: session.value?.session?.cashSessionId,
            ),
            _ => null,
          };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: spacing.fieldGapVertical,
      children: [
        // §VI: the row holds the filters button and "Nuevo ticket"; every
        // facet lives in the drawer. No search: the API has none.
        CatalogFilterBar(
          filters: [
            Badge.count(
              count: filter.activeFilterCount,
              isLabelVisible: filter.activeFilterCount > 0,
              child: IconButton.outlined(
                key: const Key('expense_vouchers_filter_button'),
                icon: const Icon(Icons.tune),
                tooltip: l10n.filtersTooltip,
                onPressed: () => showCatalogFilterSheet<ListQuery>(
                  context,
                  title: l10n.filtersButton,
                  clearAllLabel: l10n.clearAllFilters,
                  applyLabel: l10n.applyFilters,
                  initial: query.copyWith(pageIndex: 0),
                  cleared: const ListQuery(),
                  onApply: (applied) =>
                      context.go(applied.toUri(expenseVouchersPath).toString()),
                  builder: (draft, onChanged) => _ExpenseVouchersFiltersPanel(
                    query: draft,
                    onChanged: onChanged,
                  ),
                ),
              ),
            ),
          ],
          actions: [
            if (availability != CreateVoucherAvailability.absent)
              FilledButton.icon(
                key: const Key('expense_vouchers_new_button'),
                onPressed:
                    availability == CreateVoucherAvailability.enabled &&
                        !_creating
                    ? _create
                    : null,
                icon: const Icon(Icons.add),
                label: Text(l10n.expenseVoucherNewAction),
              ),
          ],
        ),
        if (banner != null)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: spacing.cardPadding),
            child: banner,
          ),
        if (_createError case final error?)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: spacing.cardPadding),
            child: ErrorBanner(
              key: const Key('expense_vouchers_create_error'),
              error: error,
              onDismiss: () => setState(() => _createError = null),
            ),
          ),
        Expanded(
          child: CatalogListStateView<ExpenseVoucherSummary>(
            state: pageAsync,
            isFiltered: filter.isNarrowed,
            emptyMessage: l10n.expenseVoucherEmpty,
            clearFiltersLabel: l10n.clearFiltersButton,
            onClearFilters: () => context.go(clearedPath),
            retryLabel: l10n.retryButton,
            onRetry: () =>
                ref.invalidate(expenseVouchersListControllerProvider(filter)),
            onData: (page) => DataTableView<ExpenseVoucherSummary>(
              key: const Key('expense_vouchers_table'),
              columns: [
                DataTableColumn(
                  label: l10n.expenseVoucherColNumber,
                  size: ColumnSize.S,
                  cellBuilder: (context, v) => RecordIdText(
                    '${v.id}',
                    key: Key('expense_voucher_number_${v.id}'),
                  ),
                ),
                if (!compact)
                  DataTableColumn.timestamp(
                    label: l10n.expenseVoucherColDate,
                    size: ColumnSize.S,
                    text: (v) => fmt.display.dateTime(v.date),
                  ),
                // Truncated with a tooltip; kind and number when the name is unknown.
                DataTableColumn.text(
                  label: l10n.expenseVoucherColCreator,
                  size: ColumnSize.L,
                  text: (v) {
                    final name = v.creatorName;
                    return name == null || name.isEmpty
                        ? entityRef(l10n, EntityKind.employee, v.creatorId)
                        : name;
                  },
                ),
                DataTableColumn(
                  label: l10n.expenseVoucherColStatus,
                  fixedWidth: statusColumnWidth(context, [
                    for (final s in ExpenseVoucherState.values)
                      expenseVoucherStateLabel(l10n, s),
                  ]),
                  cellBuilder: (context, v) =>
                      ExpenseVoucherStatusChip(state: v.state),
                ),
                // Administrators only: anyone else is scoped to a facility.
                if (!compact && access.isAdministrator)
                  DataTableColumn(
                    label: l10n.expenseVoucherColFacility,
                    size: ColumnSize.M,
                    cellBuilder: (context, v) =>
                        VoucherFacilityName(facilityId: v.facilityId),
                  ),
                if (!compact)
                  DataTableColumn(
                    label: l10n.expenseVoucherColLines,
                    size: ColumnSize.S,
                    numeric: true,
                    cellBuilder: (context, v) => Text(
                      fmt.display.count(v.lineCount),
                      key: Key('expense_voucher_lines_${v.id}'),
                    ),
                  ),
                // Never truncated.
                DataTableColumn(
                  label: l10n.expenseVoucherColTotal,
                  size: ColumnSize.M,
                  numeric: true,
                  cellBuilder: (context, v) => Text(
                    fmt.display.currency(v.total.toString()),
                    key: Key('expense_voucher_total_${v.id}'),
                    softWrap: false,
                  ),
                ),
              ],
              rows: page.items,
              pagination: page,
              onPageChanged: (pageIndex) => context.go(
                query
                    .copyWith(pageIndex: pageIndex)
                    .toUri(expenseVouchersPath)
                    .toString(),
              ),
              onRowTap: (v) => context.push('$expenseVouchersPath/${v.id}'),
            ),
          ),
        ),
      ],
    );
  }
}

/// The drawer's facets (research R12): Mostrar, Estado, Creó (Employees read),
/// Fecha and, for administrators, Sucursal. Each change writes the URL and
/// returns to the first page. "Mis tickets" and a picked creator exclude each
/// other ([ExpenseVouchersFilter.withMine], [ExpenseVouchersFilter.withCreator]).
class _ExpenseVouchersFiltersPanel extends ConsumerWidget {
  const _ExpenseVouchersFiltersPanel({
    required this.query,
    required this.onChanged,
  });

  final ListQuery query;
  final ValueChanged<ListQuery> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final access = ref.watch(accessControlProvider);
    // Employees (6) read: the creator picker lists employees.
    final canReadEmployees = access.can(
      SystemObject.employees,
      AccessRight.read,
    );
    final canPickFacility = access.isAdministrator;
    final hasEmployee = ref.watch(currentEmployeeIdProvider) != null;
    final filter = ExpenseVouchersFilter.fromQuery(query);
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final spacing = theme.spacing;
    final creatorId = filter.creatorId;
    final facilityId = filter.facilityId;
    final creatorName = creatorId == null || !canReadEmployees
        ? null
        : ref.watch(employeeDisplayNameProvider(creatorId)).value;
    final facilityName = facilityId == null || !canPickFacility
        ? null
        : ref.watch(facilityDisplayNameProvider(facilityId)).value;

    void goTo(ExpenseVouchersFilter updated) => onChanged(updated.toQuery());

    Widget facet(String label, Widget child) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: spacing.sm,
      children: [
        Text(label, style: theme.textTheme.titleSmall),
        child,
      ],
    );

    return FilterFieldGrid(
      children: [
        // "Mis tickets" needs an employee id to filter by.
        if (hasEmployee)
          facet(
            l10n.expenseVoucherFacetScope,
            Wrap(
              key: const Key('expense_vouchers_scope_filter'),
              spacing: spacing.sm,
              runSpacing: spacing.sm,
              children: [
                ChoiceChip(
                  key: const Key('expense_vouchers_scope_mine'),
                  label: Text(l10n.expenseVoucherScopeMine),
                  selected: filter.mine,
                  onSelected: (_) => goTo(filter.withMine(true)),
                ),
                ChoiceChip(
                  key: const Key('expense_vouchers_scope_all'),
                  label: Text(l10n.expenseVoucherScopeAll),
                  selected: !filter.mine,
                  onSelected: (_) => goTo(filter.withMine(false)),
                ),
              ],
            ),
          ),
        facet(
          l10n.expenseVoucherFacetStatus,
          Wrap(
            key: const Key('expense_vouchers_status_filter'),
            spacing: spacing.sm,
            runSpacing: spacing.sm,
            children: [
              for (final (status, label) in [
                (
                  ExpenseVoucherStatusFilter.draft,
                  l10n.expenseVoucherStatusDraft,
                ),
                (
                  ExpenseVoucherStatusFilter.completed,
                  l10n.expenseVoucherStatusConfirmed,
                ),
                (
                  ExpenseVoucherStatusFilter.cancelled,
                  l10n.expenseVoucherStatusFilterCancelled,
                ),
              ])
                ChoiceChip(
                  key: Key('expense_vouchers_status_${status.name}'),
                  label: Text(label),
                  selected: filter.status == status,
                  // Tapping the selected chip again clears the facet.
                  onSelected: (selected) => goTo(
                    filter.copyWith(
                      status: selected ? status : null,
                      pageIndex: 0,
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (canReadEmployees)
          WideFilterField(
            child: CatalogEntityPicker<EmployeeListItem>(
              key: const Key('expense_vouchers_creator_filter'),
              label: l10n.expenseVoucherFacetCreator,
              displayStringForOption: (e) => e.fullName,
              optionsBuilder: (search) async {
                final result = await ref
                    .read(employeeRepositoryProvider)
                    .list(search: search.isEmpty ? null : search);
                return result.items;
              },
              onSelected: (e) => goTo(filter.withCreator(e.employeeId)),
              initialDisplayText:
                  creatorName ??
                  (creatorId == null
                      ? null
                      : entityRef(l10n, EntityKind.employee, creatorId)),
            ),
          ),
        facet(
          l10n.expenseVoucherFacetDate,
          DateRangeFilterChip(
            key: const Key('expense_vouchers_date_filter'),
            from: filter.from,
            to: filter.to,
            isToday: false,
            onChanged: (range) => goTo(
              filter.copyWith(from: range.start, to: range.end, pageIndex: 0),
            ),
            onClear: () =>
                goTo(filter.copyWith(from: null, to: null, pageIndex: 0)),
          ),
        ),
        // Administrators only: anyone else is scoped by the server.
        if (canPickFacility)
          WideFilterField(
            child: CatalogEntityPicker<FacilityListItem>(
              key: const Key('expense_vouchers_facility_filter'),
              label: l10n.expenseVoucherFacetFacility,
              displayStringForOption: (f) => f.name,
              optionsBuilder: (search) async {
                final result = await ref
                    .read(facilityRepositoryProvider)
                    .list(search: search.isEmpty ? null : search);
                return result.items;
              },
              onSelected: (f) =>
                  goTo(filter.copyWith(facilityId: f.facilityId, pageIndex: 0)),
              initialDisplayText:
                  facilityName ??
                  (facilityId == null
                      ? null
                      : entityRef(l10n, EntityKind.facility, facilityId)),
            ),
          ),
      ],
    );
  }
}
