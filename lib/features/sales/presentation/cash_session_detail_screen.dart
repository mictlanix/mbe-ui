import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/access/access_right.dart';
import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/documents/domain/document_kind.dart';
import 'package:mbe_ui/core/documents/domain/document_ref.dart';
import 'package:mbe_ui/core/documents/presentation/document_actions.dart';
import 'package:mbe_ui/core/domain/payment_method.dart';
import 'package:mbe_ui/core/formatting/app_formatters.dart';
import 'package:mbe_ui/core/formatting/formatters_provider.dart';
import 'package:mbe_ui/core/layout/breakpoints.dart';
import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/core/widgets/status_chip.dart';
import 'package:mbe_ui/features/sales/domain/denominations.dart';
import 'package:mbe_ui/core/widgets/error_banner.dart';
import 'package:mbe_ui/core/widgets/form_error_banner.dart';
import 'package:mbe_ui/core/widgets/list_state_views.dart';
import 'package:mbe_ui/features/sales/domain/cash_session_status.dart';
import 'package:mbe_ui/features/sales/domain/entities/cash_session.dart';
import 'package:mbe_ui/features/sales/presentation/cash_session_detail_controller.dart';
import 'package:mbe_ui/features/sales/presentation/close_session_form_controller.dart';
import 'package:mbe_ui/features/sales/presentation/widgets/cash_session_status_chip.dart';
import 'package:mbe_ui/features/sales/presentation/widgets/denomination_count_table.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';
import 'package:mbe_ui/core/widgets/record_back_button.dart';

/// The session summary + count/close screen (contracts/cash-session-screens.md
/// §2). No `forceReadOnly` param, unlike every other detail route — a
/// session has no editable form, so there is no read-only/edit distinction
/// to toggle.
class CashSessionDetailScreen extends ConsumerWidget {
  const CashSessionDetailScreen({super.key, required this.cashSessionId});

  final int cashSessionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final sessionAsync = ref.watch(
      cashSessionDetailControllerProvider(cashSessionId),
    );

    final session = sessionAsync.value;
    // Wide: the status chip sits beside the title (#415); compact shows it
    // at the top of the body instead.
    final titleChip = session != null && !LayoutBreakpoints.isCompact(context);

    return Scaffold(
      appBar: AppBar(
        leading: const RecordBackButton(fallback: '/sales/cash-sessions'),
        title: Row(
          spacing: Theme.of(context).spacing.sm,
          children: [
            Flexible(child: Text(l10n.cashSessionViewTitle)),
            if (titleChip)
              CashSessionStatusChip(
                status: cashSessionStatusOf(session, today: DateTime.now()),
              ),
          ],
        ),
      ),
      body: sessionAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Padding(
          padding: const EdgeInsets.all(24),
          child: ErrorBanner(error: toAppError(error)),
        ),
        data: (session) => _DetailBody(session: session),
      ),
    );
  }
}

/// The screen's content (#415). Wide: the Conteo de efectivo card fills the
/// window, ending in its totals bar with the close button last, and the
/// Resumen card sits on its right (they stack, count first, when there
/// isn't room). Compact: the facts, payments and one count table scroll,
/// and the totals bar is pinned to the bottom.
class _DetailBody extends ConsumerWidget {
  const _DetailBody({required this.session});

  final CashSession session;

  /// The shortest window in which the count fills the height, its totals
  /// bar at the bottom; shorter ones scroll.
  static const minFillHeight = 420.0;

  /// The Resumen card's width beside the count card.
  static const summaryWidth = 340.0;

  /// The narrowest the count card gets before the cards stack.
  static const countMinWidth = 560.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final spacing = Theme.of(context).spacing;
    final status = cashSessionStatusOf(session, today: DateTime.now());
    final access = ref.watch(accessControlProvider);
    final canClose = access.can(
      SystemObject.cashSessionClose,
      AccessRight.update,
    );
    final open = status != CashSessionStatus.closed;
    final counting = open && canClose;
    final compact = LayoutBreakpoints.isCompact(context);

    if (counting) {
      final formState = ref.watch(closeSessionFormControllerProvider);
      // Seeded from inside this build(), which is what watches the provider
      // — seeding from a StatefulWidget's initState risks the seed landing
      // on a transient, zero-listener autoDispose instance that gets
      // disposed before this widget ever mounts (research.md §19). Guarded
      // by `cashSessionId == null` so it never re-fires once loaded.
      if (formState.cashSessionId == null) {
        final controller = ref.read(
          closeSessionFormControllerProvider.notifier,
        );
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => controller.loadSession(session),
        );
      }
    }

    final supervisorRequired = open && !canClose
        ? Text(
            l10n.cashSessionSupervisorRequiredMessage,
            key: const Key('cash_session_supervisor_required_message'),
          )
        : null;

    if (compact) {
      final body = SingleChildScrollView(
        padding: EdgeInsets.all(spacing.screenMargin),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: spacing.md,
          children: [
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: CashSessionStatusChip(status: status),
            ),
            _FactsGrid(session: session),
            Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: EdgeInsets.all(spacing.md),
                child: _Payments(session: session, status: status),
              ),
            ),
            if (counting) ...[
              Text(
                l10n.cashSessionCountTitle,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [_CloseError(), _CountTables(columns: 1)],
              ),
            ],
            ?supervisorRequired,
          ],
        ),
      );
      if (!counting) return body;
      return Column(
        children: [
          Expanded(child: body),
          _TotalsBar(session: session, compact: true),
        ],
      );
    }

    final summary = _SummaryCard(session: session, status: status);
    final content = LayoutBuilder(
      builder: (context, constraints) {
        final inner = constraints.maxWidth - 2 * spacing.lg;
        final side = inner >= summaryWidth + spacing.lg + countMinWidth;
        // A closed session has only the summary: it stays at the start.
        if (!counting && supervisorRequired == null) {
          return SingleChildScrollView(
            padding: EdgeInsets.all(spacing.lg),
            child: Align(
              alignment: AlignmentDirectional.topStart,
              child: SizedBox(
                width: side ? summaryWidth : null,
                child: summary,
              ),
            ),
          );
        }
        final fill = side && constraints.maxHeight >= minFillHeight;
        final Widget work = counting
            ? _CountCard(session: session, fill: fill)
            : supervisorRequired!;
        // Side by side, the count fills the window above the totals bar,
        // the summary the pane on its right edge.
        if (fill) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Padding(
                  padding: EdgeInsets.all(spacing.lg),
                  child: work,
                ),
              ),
              SizedBox(
                width: summaryWidth,
                child: _SummaryCard(
                  session: session,
                  status: status,
                  rail: true,
                ),
              ),
            ],
          );
        }
        return SingleChildScrollView(
          padding: EdgeInsets.all(spacing.lg),
          child: side
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: spacing.lg,
                  children: [
                    Expanded(child: work),
                    SizedBox(width: summaryWidth, child: summary),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: spacing.lg,
                  children: [work, summary],
                ),
        );
      },
    );
    if (!counting) return content;
    // The totals bar spans the window's bottom edge, as the sales order
    // footer does (#415 review).
    return Column(
      children: [
        Expanded(child: content),
        _TotalsBar(session: session, compact: false),
      ],
    );
  }
}

/// The cut of [session], titled with its id padded as mbe-api pads the file
/// name (`corte-000123.pdf`).
DocumentRef _cutRef(AppLocalizations l10n, CashSession session) => DocumentRef(
  kind: DocumentKind.cashCut,
  recordId: session.cashSessionId,
  title: l10n.documentCashCutTitle(
    session.cashSessionId.toString().padLeft(6, '0'),
  ),
);

/// The session's facts, label and value, in order: Caja, Cajero, Inicio,
/// then Fin and Cerrada por once closed, and Monto inicial.
List<(String, String)> _facts(
  AppLocalizations l10n,
  AppFormatters fmt,
  CashSession session,
) => [
  (l10n.cashSessionDrawerFieldLabel, session.cashDrawerName),
  (l10n.cashSessionCashierFieldLabel, session.cashierName),
  (l10n.cashSessionStartFieldLabel, fmt.display.dateTime(session.start)),
  if (session.end != null)
    (l10n.cashSessionEndFieldLabel, fmt.display.dateTime(session.end)),
  if (session.cashSupervisorName case final name?)
    (l10n.cashSessionClosedByFieldLabel, name),
  (
    l10n.cashSessionOpeningAmountFieldLabel,
    fmt.display.currency(session.openingAmount),
  ),
];

/// Wide: Resumen — drawer and cashier under the title, the other facts as
/// label/value rows, then the payments taken this shift and, on a closed
/// session, "Ver corte". As a [rail] it is the window's right-hand pane, the
/// sales order Entrega step's Distribución pane: its own raised surface, a
/// hairline on its left, full height, scrolling on its own (#415 review).
/// Otherwise it is a card.
class _SummaryCard extends ConsumerWidget {
  const _SummaryCard({
    required this.session,
    required this.status,
    this.rail = false,
  });

  final CashSession session;
  final CashSessionStatus status;
  final bool rail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final spacing = theme.spacing;
    final typeRoles = theme.typeRoles;
    final fmt = ref.watch(formattersProvider);
    final muted = TextStyle(color: theme.colorScheme.onSurfaceVariant);
    final rule = Divider(height: 1, color: theme.colorScheme.outlineVariant);
    final header = Padding(
      padding: EdgeInsets.only(top: spacing.md, bottom: spacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.cashSessionSummaryTitle, style: typeRoles.sectionHeading),
          Text(
            '${session.cashDrawerName} · ${session.cashierName}',
            style: typeRoles.metricLabel,
          ),
        ],
      ),
    );
    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        header,
        rule,
        // Caja and Cajero are in the subtitle.
        for (final (label, value) in _facts(l10n, fmt, session).skip(2)) ...[
          Padding(
            padding: EdgeInsets.symmetric(vertical: spacing.sm),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: spacing.sm,
              children: [
                Text(label, style: muted),
                Expanded(child: Text(value, textAlign: TextAlign.end)),
              ],
            ),
          ),
          rule,
        ],
        SizedBox(height: spacing.md),
        _Payments(session: session, status: status),
      ],
    );
    if (rail) {
      return Container(
        key: const Key('cash_session_summary_card'),
        decoration: BoxDecoration(
          color: theme.elevations.raised.surfaceColor,
          border: Border(
            left: BorderSide(color: theme.colorScheme.outlineVariant),
          ),
        ),
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            spacing.md,
            spacing.none,
            spacing.md,
            spacing.md,
          ),
          child: body,
        ),
      );
    }
    return Card(
      key: const Key('cash_session_summary_card'),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          spacing.lg,
          spacing.xs,
          spacing.lg,
          spacing.lg,
        ),
        child: body,
      ),
    );
  }
}

/// Compact: the facts in a two-column grid.
class _FactsGrid extends ConsumerWidget {
  const _FactsGrid({required this.session});

  final CashSession session;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final spacing = theme.spacing;
    final fmt = ref.watch(formattersProvider);
    final facts = _facts(l10n, fmt, session);
    Widget fact((String, String)? f) => f == null
        ? const SizedBox.shrink()
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                f.$1,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              Text(f.$2),
            ],
          );
    return Column(
      spacing: spacing.xs,
      children: [
        for (var i = 0; i < facts.length; i += 2)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: spacing.md,
            children: [
              Expanded(child: fact(facts[i])),
              Expanded(child: fact(i + 1 < facts.length ? facts[i + 1] : null)),
            ],
          ),
      ],
    );
  }
}

/// "Pagos recibidos en este turno": one row per method, or "Sin pagos en
/// este turno."; then, on a closed session, "Ver corte" under the amounts.
class _Payments extends ConsumerWidget {
  const _Payments({required this.session, required this.status});

  final CashSession session;
  final CashSessionStatus status;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final spacing = theme.spacing;
    final fmt = ref.watch(formattersProvider);
    final access = ref.watch(accessControlProvider);
    final muted = TextStyle(color: theme.colorScheme.onSurfaceVariant);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: spacing.xs,
      children: [
        Text(
          l10n.cashSessionPaymentsByMethodLabel,
          style: theme.textTheme.titleSmall,
        ),
        if (session.paymentsByMethod.isEmpty)
          Text(
            l10n.cashSessionNoPaymentsMessage,
            key: const Key('cash_session_no_payments'),
            style: muted,
          ),
        for (final total in session.paymentsByMethod)
          Row(
            spacing: spacing.sm,
            children: [
              Expanded(
                child: Text(
                  paymentMethodLabel(l10n, total.method),
                  style: muted,
                ),
              ),
              Text(fmt.display.currency(total.total), style: _figures),
            ],
          ),
        // spec 044 FR-006: the cut of a closed session, viewable again at
        // any time, under the amounts it summarizes. Absent — not disabled
        // — without point-of-sale read.
        if (status == CashSessionStatus.closed &&
            canOpenDocument(access, DocumentKind.cashCut))
          Padding(
            padding: EdgeInsets.only(top: spacing.xs),
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: OutlinedButton.icon(
                key: const Key('cash_session_view_cut_button'),
                onPressed: () => ref
                    .read(documentActionsProvider)
                    .preview(context, _cutRef(l10n, session)),
                icon: const Icon(Icons.receipt_long_outlined),
                label: Text(l10n.cashSessionViewCutAction),
              ),
            ),
          ),
      ],
    );
  }
}

const _figures = TextStyle(fontFeatures: [FontFeature.tabularFigures()]);

/// Wide: Conteo de efectivo — bills and coins side by side when they fit,
/// then the totals bar with the close button last.
class _CountCard extends StatelessWidget {
  const _CountCard({required this.session, required this.fill});

  final CashSession session;

  /// Fills the height it is given, the tables scrolling inside.
  final bool fill;

  /// The widest a bills or coins table gets, so a denomination stays close
  /// to its subtotal however wide the card is.
  static const tableMaxWidth = 420.0;

  /// The narrowest a bills or coins table gets beside the other.
  static const tableMinWidth = 260.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final spacing = theme.spacing;
    final tables = Padding(
      padding: EdgeInsets.fromLTRB(spacing.lg, 0, spacing.lg, spacing.lg),
      child: Align(
        alignment: AlignmentDirectional.topStart,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 2 * tableMaxWidth + spacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _CloseError(),
              LayoutBuilder(
                builder: (context, constraints) => _CountTables(
                  columns:
                      constraints.maxWidth >= 2 * tableMinWidth + spacing.xl
                      ? 2
                      : 1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
    return Card(
      key: const Key('cash_session_count_card'),
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              spacing.lg,
              spacing.lg,
              spacing.lg,
              spacing.md,
            ),
            child: Wrap(
              spacing: spacing.sm,
              crossAxisAlignment: WrapCrossAlignment.end,
              children: [
                Text(
                  l10n.cashSessionCountTitle,
                  style: theme.textTheme.titleMedium,
                ),
                Text(
                  l10n.cashSessionCountHint,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (fill)
            Expanded(child: SingleChildScrollView(child: tables))
          else
            tables,
        ],
      ),
    );
  }
}

/// The close form's refusal, when there is one, with the gap under it: it
/// sits in a column without spacing, so an absent banner leaves no gap.
class _CloseError extends ConsumerWidget {
  const _CloseError();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final formState = ref.watch(closeSessionFormControllerProvider);
    final error = formState.error;
    if (error == null) return const SizedBox.shrink();
    return Padding(
      padding: EdgeInsets.only(bottom: Theme.of(context).spacing.md),
      child: FormErrorBanner(
        headline: _localizeCloseFormError(l10n, error),
        cause: formState.errorCause,
      ),
    );
  }
}

/// The count: bills and coins as two tables side by side ([columns] 2), or
/// every denomination in one table ([columns] 1).
class _CountTables extends ConsumerWidget {
  const _CountTables({required this.columns});

  final int columns;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final spacing = Theme.of(context).spacing;
    final formState = ref.watch(closeSessionFormControllerProvider);
    final controller = ref.read(closeSessionFormControllerProvider.notifier);
    DenominationCountTable table(String heading, List<String> rows) =>
        DenominationCountTable(
          heading: heading,
          denominations: rows,
          quantities: formState.quantities,
          onQuantityChanged: controller.quantityChanged,
          enabled: !formState.submitting,
        );
    if (columns == 1) {
      return table(l10n.cashSessionDenominationHeader, kMxnDenominations);
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: spacing.xl,
      children: [
        Expanded(child: table(l10n.cashSessionBillsHeader, kMxnBills)),
        Expanded(child: table(l10n.cashSessionCoinsHeader, kMxnCoins)),
      ],
    );
  }
}

/// The footer (#415): Total contado │ Efectivo esperado (ⓘ: how it is
/// computed), then Diferencia — the dominant, right-aligned figure, with its
/// Exacto/Faltante/Sobrante chip — and "Cerrar caja" last. It looks like the
/// sales order footer ([SaleTotalsBar]): its own raised surface with a
/// hairline on top, spanning the window's bottom edge, small uppercase
/// labels over tabular figures, one rule between the groups and the same
/// extended button. [compact] (phones) puts the counted and expected
/// figures on a line above the difference and the button.
class _TotalsBar extends ConsumerWidget {
  const _TotalsBar({required this.session, required this.compact});

  final CashSession session;
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final spacing = theme.spacing;
    final scheme = theme.colorScheme;
    final typeRoles = theme.typeRoles;
    final fmt = ref.watch(formattersProvider);
    final formState = ref.watch(closeSessionFormControllerProvider);
    final difference = num.tryParse(formState.difference) ?? 0;

    // One labelled figure, as SaleTotalsBar draws its groups.
    Widget group({
      required Key key,
      required String label,
      required String value,
      InlineSpan? labelTrailing,
      Widget? valueTrailing,
      CrossAxisAlignment align = CrossAxisAlignment.start,
      TextStyle? valueStyle,
    }) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: align,
      children: [
        Text.rich(
          TextSpan(
            children: [
              TextSpan(text: label.toUpperCase()),
              if (labelTrailing != null) ...[
                const TextSpan(text: ' '),
                labelTrailing,
              ],
            ],
          ),
          style: typeRoles.metricLabel.copyWith(
            letterSpacing: 0.8,
            color: scheme.onSurfaceVariant,
          ),
        ),
        Wrap(
          spacing: spacing.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(value, key: key, style: valueStyle ?? typeRoles.money),
            ?valueTrailing,
          ],
        ),
      ],
    );

    final counted = group(
      key: const Key('cash_session_counted_total'),
      label: l10n.cashSessionCountedTotalLabel,
      value: fmt.display.currency(formState.countedTotal),
    );
    final expected = group(
      key: const Key('cash_session_expected_cash'),
      label: l10n.cashSessionExpectedCashLabel,
      value: fmt.display.currency(formState.expectedCash),
      labelTrailing: WidgetSpan(
        alignment: PlaceholderAlignment.middle,
        child: Tooltip(
          key: const Key('cash_session_advisory_note'),
          message: l10n.cashSessionAdvisoryNote,
          triggerMode: TooltipTriggerMode.tap,
          child: Icon(
            Icons.info_outline,
            size: 14,
            color: scheme.onSurfaceVariant,
          ),
        ),
      ),
    );
    final chip = StatusChip<String>(
      key: const Key('cash_session_difference_chip'),
      value: 'difference',
      label: difference > 0
          ? l10n.cashSessionDifferenceOver
          : difference < 0
          ? l10n.cashSessionDifferenceShort
          : l10n.cashSessionDifferenceZero,
      tone: difference > 0
          ? StatusTone.warning
          : difference < 0
          ? StatusTone.error
          : StatusTone.neutral,
    );
    final differenceGroup = group(
      key: const Key('cash_session_difference'),
      label: l10n.cashSessionDifferenceLabel,
      value: fmt.display.currency(formState.difference),
      valueTrailing: chip,
      align: compact ? CrossAxisAlignment.start : CrossAxisAlignment.end,
      valueStyle: compact ? null : typeRoles.metricValue,
    );
    final close = FloatingActionButton.extended(
      key: const Key('cash_session_close_button'),
      heroTag: null,
      onPressed: formState.submitting
          ? null
          : () => _handleClose(context, ref, session),
      label: formState.submitting
          ? const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Text(l10n.cashSessionCloseButtonLabel),
    );
    // The single rule between counted and expected, as the sales footer's.
    final rule = Container(width: 1, height: 44, color: scheme.outlineVariant);

    return Container(
      key: const Key('cash_session_totals_bar'),
      decoration: BoxDecoration(
        color: theme.elevations.raised.surfaceColor,
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: spacing.screenMargin,
            vertical: spacing.sm,
          ),
          child: compact
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: spacing.xs,
                  children: [
                    Wrap(
                      spacing: spacing.lg,
                      runSpacing: spacing.xs,
                      children: [counted, expected],
                    ),
                    Row(
                      spacing: spacing.md,
                      children: [
                        Expanded(child: differenceGroup),
                        close,
                      ],
                    ),
                  ],
                )
              : Row(
                  children: [
                    Expanded(
                      child: Wrap(
                        spacing: spacing.lg,
                        runSpacing: spacing.xs,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [counted, rule, expected],
                      ),
                    ),
                    SizedBox(width: spacing.lg),
                    differenceGroup,
                    SizedBox(width: spacing.lg),
                    close,
                  ],
                ),
        ),
      ),
    );
  }
}

/// Closes the session after the empty-count check, then offers its cut.
Future<void> _handleClose(
  BuildContext context,
  WidgetRef ref,
  CashSession session,
) async {
  final l10n = AppLocalizations.of(context)!;
  final fmt = ref.read(formattersProvider);
  final controller = ref.read(closeSessionFormControllerProvider.notifier);
  final quantities = ref.read(closeSessionFormControllerProvider).quantities;
  final allZero = quantities.values.every((q) => q == 0);

  if (allZero) {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.cashSessionEmptyCountConfirmTitle),
        content: Text(l10n.cashSessionEmptyCountConfirmMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancelButton),
          ),
          FilledButton(
            key: const Key('cash_session_confirm_empty_count_button'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.cashSessionConfirmEmptyCountButton),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
  }

  await controller.submit();
  if (!context.mounted) return;

  final state = ref.read(closeSessionFormControllerProvider);
  if (!state.closed) return;

  // spec 044: closing refreshes the detail to its closed state, which
  // unmounts this section while the dialog below is still up. So what is
  // needed after the dialog is captured before it: the root navigator's
  // context and the actions object both outlive this widget, and neither
  // reads this widget's `ref` or `context` afterwards.
  final rootContext = Navigator.of(context, rootNavigator: true).context;
  final documentActions = ref.read(documentActionsProvider);
  final canViewCut = canOpenDocument(
    ref.read(accessControlProvider),
    DocumentKind.cashCut,
  );

  final viewCut = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(l10n.cashSessionCloseSuccessTitle),
      content: Text(
        l10n.cashSessionCloseSuccessMessage(
          fmt.display.currency(state.countedTotal),
          fmt.display.currency(state.expectedCash),
          fmt.display.currency(state.difference),
        ),
      ),
      actions: [
        if (canViewCut)
          OutlinedButton(
            key: const Key('cash_session_view_cut_dialog_button'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.cashSessionViewCutAction),
          ),
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(l10n.okButton),
        ),
      ],
    ),
  );

  // The dialog is gone before the preview opens, so they never stack
  // (FR-005).
  if (viewCut == true && rootContext.mounted) {
    await documentActions.preview(rootContext, _cutRef(l10n, session));
  }
}

String _localizeCloseFormError(AppLocalizations l10n, String code) {
  switch (code) {
    case CloseSessionFormErrorCode.quantityInvalid:
      return l10n.cashSessionQuantityInvalidError;
    case CloseSessionFormErrorCode.alreadyClosed:
      return l10n.cashSessionAlreadyClosedError;
    case CloseSessionFormErrorCode.sessionNotFound:
      return l10n.cashSessionSessionNotFoundError;
    case CloseSessionFormErrorCode.closePermissionDenied:
      return l10n.cashSessionClosePermissionDeniedError;
    case CloseSessionFormErrorCode.closeFailed:
      return l10n.cashSessionCloseFailedError;
    default:
      return code;
  }
}
