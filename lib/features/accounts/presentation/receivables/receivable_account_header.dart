import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/core/formatting/app_formatters.dart';
import 'package:mbe_ui/core/formatting/formatters_provider.dart';
import 'package:mbe_ui/core/layout/breakpoints.dart';
import 'package:mbe_ui/core/widgets/info_banner.dart';
import 'package:mbe_ui/core/widgets/kpi_tiles.dart';
import 'package:mbe_ui/features/accounts/domain/entities/party_account.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/accounts_scope.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// The head of a customer's account (spec 083 FR-007, FR-010): the customer's
/// figures as the server gives them, and the scope note.
///
/// The figures are Home's KPI tiles (#342, #476), in two rows whose columns
/// line up:
/// 1. owed, overdue, credit, net, limit and available;
/// 2. credit days, used, the oldest order, current, and the four overdue
///    buckets one at a time in a paged card two columns wide.
///
/// [actions] sit under the tiles, at the trailing edge. At the Compact tier
/// everything after the first four tiles folds behind "Más detalles", as the
/// order header does (spec 049); [actions] stay in view, so a phone user can
/// still open or send the statement.
class ReceivableAccountHeader extends ConsumerStatefulWidget {
  const ReceivableAccountHeader({
    super.key,
    required this.summary,
    this.actions,
    this.showScopeNote = true,
  });

  final PartyAccountSummary summary;

  /// The statement buttons. Filled by the screen; absent here when the user
  /// can't act (it never is: Read on 18 is the screen's own gate).
  final Widget? actions;

  /// The facility-scope line under the figures. Payables are company-wide, so
  /// spec 084 turns it off, and the scope provider is then never read (a user
  /// with no facility would otherwise be in a state that means nothing there).
  final bool showScopeNote;

  @override
  ConsumerState<ReceivableAccountHeader> createState() =>
      _ReceivableAccountHeaderState();
}

class _ReceivableAccountHeaderState
    extends ConsumerState<ReceivableAccountHeader> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final spacing = Theme.of(context).spacing;
    final fmt = ref.watch(formattersProvider);
    final compact = LayoutBreakpoints.isCompact(context);
    final s = widget.summary;
    final showDetails = !compact || _expanded;

    String money(Object amount) => fmt.display.currency(amount.toString());
    KpiTile tile(IconData icon, String label, String keyName, String value) =>
        KpiTile(
          key: Key('receivable_account_$keyName'),
          icon: icon,
          value: value,
          label: label,
        );
    String noLimitOr(Object? amount) =>
        amount == null ? l10n.receivablesNoLimit : money(amount);

    final buckets = s.buckets;
    final over = s.overLimit;
    final headline = [
      tile(
        Icons.account_balance_wallet_outlined,
        l10n.receivablesColOwed,
        'owed',
        money(s.owed),
      ),
      tile(
        Icons.event_busy_outlined,
        l10n.receivablesColOverdue,
        'overdue',
        money(s.overdue),
      ),
      tile(
        Icons.credit_score_outlined,
        l10n.receivableCredit,
        'credit',
        money(s.credit),
      ),
      tile(
        Icons.calculate_outlined,
        l10n.receivablesColNet,
        'net',
        money(s.net),
      ),
    ];
    final limits = [
      tile(
        Icons.credit_card_outlined,
        l10n.receivableCreditLimit,
        'limit',
        noLimitOr(s.creditLimit),
      ),
      tile(
        Icons.savings_outlined,
        l10n.receivableAvailable,
        'available',
        noLimitOr(s.availableCredit),
      ),
    ];
    final details = [
      tile(
        Icons.date_range_outlined,
        l10n.receivableCreditDays,
        'days',
        s.creditDays == null
            ? emptyValuePlaceholder
            : fmt.display.count(s.creditDays!),
      ),
      // UtilizationCell's figure as a tile: past the limit the warning icon
      // and the error tone, and the available credit on hover.
      KpiTile(
        key: const Key('receivable_account_utilization'),
        icon: over ? Icons.warning_amber_rounded : Icons.data_usage_outlined,
        value: s.utilization == null
            ? l10n.receivablesNoLimit
            : fmt.display.percent(s.utilization.toString()),
        label: l10n.receivablesColUtilization,
        alert: over ? l10n.receivablesOverLimit : null,
        tooltip: s.utilization == null
            ? null
            : l10n.receivablesAvailableTooltip(
                fmt.display.currency(s.availableCredit?.toString()),
              ),
      ),
      tile(
        Icons.history_outlined,
        l10n.receivableOldest,
        'oldest',
        fmt.display.date(s.oldest),
      ),
      tile(
        Icons.event_available_outlined,
        l10n.receivablesColCurrent,
        'bucket_current',
        money(buckets.current),
      ),
    ];
    // A bucket card shows one bucket at a time, so its label says the range.
    final overdue = KpiTileGroup(
      key: const Key('receivable_account_buckets'),
      previousButtonKey: const Key('receivable_account_buckets_previous'),
      nextButtonKey: const Key('receivable_account_buckets_next'),
      positionKey: const Key('receivable_account_buckets_position'),
      tiles: [
        tile(
          Icons.schedule,
          l10n.receivablesTileBucket1,
          'bucket_1_30',
          money(buckets.days1to30),
        ),
        tile(
          Icons.schedule,
          l10n.receivablesTileBucket2,
          'bucket_31_60',
          money(buckets.days31to60),
        ),
        tile(
          Icons.schedule,
          l10n.receivablesTileBucket3,
          'bucket_61_90',
          money(buckets.days61to90),
        ),
        tile(
          Icons.schedule,
          l10n.receivablesTileBucket4,
          'bucket_90_plus',
          money(buckets.over90),
        ),
      ],
    );
    // One width for both rows, and the bucket card two columns wide, so the
    // rows have six columns each and line up, filled or wrapped.
    final width = KpiTileRow.widthFor(context, [
      for (final t in [...headline, ...limits, ...details, ...overdue.tiles])
        t.value,
    ]);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: spacing.fieldGapVertical,
      children: [
        KpiTileRow(
          key: const Key('receivable_account_figures'),
          tiles: [...headline, if (showDetails) ...limits],
          tileWidth: width,
          fillRow: true,
        ),
        if (compact)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              key: const Key('receivable_account_details_toggle'),
              onPressed: () => setState(() => _expanded = !_expanded),
              child: Text(
                _expanded
                    ? l10n.receivableLessDetails
                    : l10n.receivableMoreDetails,
              ),
            ),
          ),
        if (showDetails)
          KpiTileRow(
            key: const Key('receivable_account_details'),
            tiles: details,
            group: overdue,
            groupSpan: 2,
            tileWidth: width,
            fillRow: true,
          ),
        if (widget.actions != null)
          Align(
            key: const Key('receivable_account_actions'),
            alignment: compact
                ? AlignmentDirectional.centerStart
                : AlignmentDirectional.centerEnd,
            child: widget.actions,
          ),
        if (widget.showScopeNote)
          InfoBanner(
            key: const Key('receivable_account_scope'),
            // Utilization, available credit and the statement count every
            // facility whatever the viewer's scope (FR-010, FR-016). A wide user
            // sees every facility anyway, so the line just says so.
            message: ref.watch(accountsScopeProvider) is WideAccountsScope
                ? l10n.receivablesScopeAll
                : l10n.receivablesScopeNoteScoped,
          ),
      ],
    );
  }
}
