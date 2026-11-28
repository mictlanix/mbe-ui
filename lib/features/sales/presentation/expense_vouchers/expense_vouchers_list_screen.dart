import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/formatting/formatters_provider.dart';
import 'package:mbe_ui/core/layout/breakpoints.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/core/widgets/catalog_filter_bar.dart';
import 'package:mbe_ui/core/widgets/data_table_view.dart';
import 'package:mbe_ui/core/widgets/error_banner.dart';
import 'package:mbe_ui/core/widgets/list_state_views.dart';
import 'package:mbe_ui/core/widgets/record_id_text.dart';
import 'package:mbe_ui/features/sales/domain/entities/expense_voucher.dart';
import 'package:mbe_ui/features/sales/presentation/current_session_controller.dart';
import 'package:mbe_ui/features/sales/presentation/expense_vouchers/expense_voucher_actions.dart';
import 'package:mbe_ui/features/sales/presentation/expense_vouchers/expense_voucher_availability.dart';
import 'package:mbe_ui/features/sales/presentation/expense_vouchers/expense_voucher_status_chip.dart';
import 'package:mbe_ui/features/sales/presentation/expense_vouchers/expense_vouchers_filter.dart';
import 'package:mbe_ui/features/sales/presentation/expense_vouchers/expense_vouchers_list_controller.dart';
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
        // §VI: the row holds only "Nuevo ticket" for now; the filters button
        // joins it with the drawer (T021). No search: the API has none.
        CatalogFilterBar(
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
                  numeric: true,
                  cellBuilder: (context, v) => RecordIdText(
                    '${v.id}',
                    key: Key('expense_voucher_number_${v.id}'),
                    textAlign: TextAlign.end,
                  ),
                ),
                if (!compact)
                  DataTableColumn.timestamp(
                    label: l10n.expenseVoucherColDate,
                    size: ColumnSize.S,
                    text: (v) => fmt.display.dateTime(v.date),
                  ),
                // Truncated with a tooltip; `#<id>` when the name is unknown.
                DataTableColumn.text(
                  label: l10n.expenseVoucherColCreator,
                  size: ColumnSize.L,
                  text: (v) {
                    final name = v.creatorName;
                    return name == null || name.isEmpty
                        ? '#${v.creatorId}'
                        : name;
                  },
                ),
                DataTableColumn(
                  label: l10n.expenseVoucherColStatus,
                  size: ColumnSize.S,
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
