import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/core/formatting/app_formatters.dart';
import 'package:mbe_ui/core/formatting/formatters_provider.dart';
import 'package:mbe_ui/core/layout/breakpoints.dart';
import 'package:mbe_ui/core/widgets/compact_field.dart';
import 'package:mbe_ui/core/widgets/fact_strip_row.dart';
import 'package:mbe_ui/core/widgets/info_banner.dart';
import 'package:mbe_ui/core/widgets/kpi_tiles.dart';
import 'package:mbe_ui/features/accounts/domain/entities/party_account.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/accounts_scope.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/utilization_cell.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// The head of a customer's account (spec 083 FR-007, FR-010): the customer's
/// figures as the server gives them, and the scope note.
///
/// 1. owed, overdue, credit and net, as Home's tiles (#342);
/// 2. limit, credit days, used, available and the oldest order;
/// 3. the five aging buckets, with [actions] on the trailing edge.
///
/// At the Compact tier the second and third rows fold behind "Más detalles",
/// as the order header does (spec 049). [actions] stay in view, so a phone user
/// can still open or send the statement.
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

    Widget money(String label, String keyName, Object amount) => CompactField(
      label: label,
      child: Text(
        fmt.display.currency(amount.toString()),
        key: Key('receivable_account_$keyName'),
        softWrap: false,
      ),
    );

    KpiTile tile(IconData icon, String label, String keyName, Object amount) =>
        KpiTile(
          key: Key('receivable_account_$keyName'),
          icon: icon,
          value: fmt.display.currency(amount.toString()),
          label: label,
        );

    Widget noLimitOr(String label, String keyName, Object? amount) =>
        CompactField(
          label: label,
          child: Text(
            amount == null
                ? l10n.receivablesNoLimit
                : fmt.display.currency(amount.toString()),
            key: Key('receivable_account_$keyName'),
            softWrap: false,
          ),
        );

    final buckets = s.buckets;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: spacing.fieldGapVertical,
      children: [
        // The account's main figures are Home's tiles (#342).
        KpiTileRow(
          key: const Key('receivable_account_figures'),
          tiles: [
            tile(
              Icons.account_balance_wallet_outlined,
              l10n.receivablesColOwed,
              'owed',
              s.owed,
            ),
            tile(
              Icons.event_busy_outlined,
              l10n.receivablesColOverdue,
              'overdue',
              s.overdue,
            ),
            tile(
              Icons.credit_score_outlined,
              l10n.receivableCredit,
              'credit',
              s.credit,
            ),
            tile(
              Icons.calculate_outlined,
              l10n.receivablesColNet,
              'net',
              s.net,
            ),
          ],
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
          FactStripRow(
            key: const Key('receivable_account_limits'),
            facts: [
              noLimitOr(l10n.receivableCreditLimit, 'limit', s.creditLimit),
              CompactField(
                label: l10n.receivableCreditDays,
                child: Text(
                  s.creditDays == null
                      ? emptyValuePlaceholder
                      : fmt.display.count(s.creditDays!),
                  key: const Key('receivable_account_days'),
                  softWrap: false,
                ),
              ),
              CompactField(
                label: l10n.receivablesColUtilization,
                child: UtilizationCell(
                  key: const Key('receivable_account_utilization'),
                  summary: s,
                ),
              ),
              noLimitOr(
                l10n.receivableAvailable,
                'available',
                s.availableCredit,
              ),
              CompactField(
                label: l10n.receivableOldest,
                child: Text(
                  fmt.display.date(s.oldest),
                  key: const Key('receivable_account_oldest'),
                  softWrap: false,
                ),
              ),
            ],
            trailing: const SizedBox.shrink(),
          ),
        if (showDetails)
          FactStripRow(
            key: const Key('receivable_account_buckets'),
            facts: [
              money(
                l10n.receivablesColCurrent,
                'bucket_current',
                buckets.current,
              ),
              money(
                l10n.receivablesColBucket1,
                'bucket_1_30',
                buckets.days1to30,
              ),
              money(
                l10n.receivablesColBucket2,
                'bucket_31_60',
                buckets.days31to60,
              ),
              money(
                l10n.receivablesColBucket3,
                'bucket_61_90',
                buckets.days61to90,
              ),
              money(
                l10n.receivablesColBucket4,
                'bucket_90_plus',
                buckets.over90,
              ),
            ],
            trailing: widget.actions ?? const SizedBox.shrink(),
            // Two buttons stay on one line; the facts wrap instead (spec 053).
            trailingMaxShare: 0.5,
          ),
        // Compact, folded: the actions still need a home.
        if (!showDetails && widget.actions != null)
          Align(alignment: Alignment.centerLeft, child: widget.actions),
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
