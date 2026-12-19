import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:data_table_2/data_table_2.dart' show ColumnSize;

import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/core/formatting/app_formatters.dart';
import 'package:mbe_ui/core/formatting/formatters_provider.dart';
import 'package:mbe_ui/core/layout/breakpoints.dart';
import 'package:mbe_ui/core/widgets/data_table_view.dart';
import 'package:mbe_ui/core/widgets/kpi_tiles.dart';
import 'package:mbe_ui/features/analytics/domain/entities/fiscal_suppliers.dart';
import 'package:mbe_ui/features/analytics/domain/fiscal_suppliers_query.dart';
import 'package:mbe_ui/features/analytics/presentation/customer360/customer360_sections.dart'
    show Customer360Card;
import 'package:mbe_ui/features/analytics/presentation/fiscal/fiscal_section_error.dart';
import 'package:mbe_ui/features/analytics/presentation/fiscal/fiscal_suppliers_providers.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

String fiscalTypeLabel(AppLocalizations l10n, FiscalDocumentType type) =>
    switch (type) {
      FiscalDocumentType.invoice => l10n.fiscalTypeInvoice,
      FiscalDocumentType.creditNote => l10n.fiscalTypeCreditNote,
      FiscalDocumentType.paymentReceipt => l10n.fiscalTypePaymentReceipt,
    };

/// Facturación (spec 091 US1, contracts/ui-contract.md): the period's KPI row
/// and the table by document type, for the period, branch and issuer in
/// [query]. Its own loading and failure states, so Compras keeps showing.
/// Built only for a user with the fiscal family (23 or 48).
class InvoicingSection extends ConsumerWidget {
  const InvoicingSection({super.key, required this.query});

  final FiscalSuppliersQuery query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final spacing = theme.spacing;
    final key = query.invoicingKey;
    final summary = ref.watch(invoicingSummaryProvider(key));

    return Column(
      key: const Key('fiscal_invoicing'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: spacing.fieldGapVertical,
      children: [
        Text(l10n.fiscalInvoicingTitle, style: theme.textTheme.titleLarge),
        switch (summary) {
          AsyncValue(:final value?) when !summary.isLoading => _Kpis(
            summary: value,
          ),
          AsyncValue(:final error?) when !summary.isLoading =>
            FiscalSectionError(
              key: const Key('fiscal_invoicing_error'),
              error: error,
              onRetry: () => ref.invalidate(invoicingSummaryProvider(key)),
            ),
          _ => const Center(
            key: Key('fiscal_invoicing_loading'),
            child: CircularProgressIndicator(),
          ),
        },
        if (query.issuer != null)
          Text(
            l10n.fiscalIssuerCaption,
            key: const Key('fiscal_issuer_caption'),
            style: theme.textTheme.bodySmall,
          ),
        _TypeTable(query: query),
      ],
    );
  }
}

/// The KPI row: Facturado, Facturas, IVA trasladado and Ventas sin
/// facturar, with Cobertura and Retraso promedio in the paged group. With an
/// issuer chosen the sales-side figures were not asked for, so Ventas sin
/// facturar and the group are absent (research R4).
class _Kpis extends ConsumerWidget {
  const _Kpis({required this.summary});

  final InvoicingSummary summary;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final d = ref.watch(formattersProvider).display;
    final compact = LayoutBreakpoints.isCompact(context);
    final salesSide = !summary.issuerScoped;

    Widget row(double? tileWidth) => KpiTileRow(
      key: const Key('fiscal_kpis'),
      fillRow: !compact,
      tileWidth: tileWidth,
      groupSpan: compact ? 2 : 1,
      tiles: [
        KpiTile(
          key: const Key('fiscal_kpi_invoiced'),
          icon: Icons.receipt_long_outlined,
          label: l10n.analyticsMeasureInvoiced,
          value: d.currency(summary.invoiced),
        ),
        KpiTile(
          key: const Key('fiscal_kpi_invoices'),
          icon: Icons.confirmation_number_outlined,
          label: l10n.analyticsMeasureInvoices,
          value: summary.invoices == null
              ? emptyValuePlaceholder
              : d.count(summary.invoices!),
        ),
        KpiTile(
          key: const Key('fiscal_kpi_output_vat'),
          icon: Icons.account_balance_outlined,
          label: l10n.analyticsMeasureOutputVat,
          value: d.currency(summary.outputVat),
        ),
        if (salesSide)
          KpiTile(
            key: const Key('fiscal_kpi_uninvoiced'),
            icon: Icons.pending_actions_outlined,
            label: l10n.analyticsMeasureUninvoicedSales,
            value: d.currency(summary.uninvoicedSales),
          ),
      ],
      group: salesSide
          ? KpiTileGroup(
              key: const Key('fiscal_kpi_more'),
              previousButtonKey: const Key('fiscal_kpi_more_previous'),
              nextButtonKey: const Key('fiscal_kpi_more_next'),
              tiles: [
                KpiTile(
                  key: const Key('fiscal_kpi_coverage'),
                  icon: Icons.percent,
                  label: l10n.analyticsMeasureInvoiceCoverage,
                  value: d.percent(summary.coverage),
                ),
                KpiTile(
                  key: const Key('fiscal_kpi_lag'),
                  icon: Icons.schedule,
                  label: l10n.fiscalKpiLag,
                  value: summary.lagDays == null
                      ? emptyValuePlaceholder
                      : l10n.fiscalDays(d.quantity(summary.lagDays)),
                ),
              ],
            )
          : null,
    );
    if (!compact) return row(null);
    return LayoutBuilder(
      builder: (context, constraints) =>
          row(KpiTileRow.twoUpWidth(constraints.maxWidth)),
    );
  }
}

/// The table by document type: Factura, Nota de crédito and Recibo de pago
/// against Timbrados, Cancelados, Pendientes and Total (research R5).
/// Factura's counts and totals come from the query. The other types' stamped
/// and cancelled counts are the `invoices` drill-down's totals; their pending
/// counts are not asked for (the server's pending-only filter fails,
/// mbe-api#399) and read "—", as does the credit-note total (no measure).
/// No total row: the KPI row carries the period's totals.
class _TypeTable extends ConsumerWidget {
  const _TypeTable({required this.query});

  final FiscalSuppliersQuery query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final key = query.invoicingKey;
    final figures = ref.watch(documentTypesProvider(key));
    final d = ref.watch(formattersProvider).display;

    final Widget child = switch (figures) {
      AsyncValue(:final value?) when !figures.isLoading =>
        DataTableView<FiscalDocumentType>(
          key: const Key('fiscal_types'),
          shrinkWrap: true,
          margin: EdgeInsets.zero,
          rows: FiscalDocumentType.values,
          columns: [
            DataTableColumn<FiscalDocumentType>.text(
              label: l10n.fiscalTypeColumn,
              size: ColumnSize.L,
              text: (t) => fiscalTypeLabel(l10n, t),
            ),
            for (final status in FiscalDocumentStatus.values)
              DataTableColumn<FiscalDocumentType>(
                label: switch (status) {
                  FiscalDocumentStatus.stamped => l10n.fiscalStatusStamped,
                  FiscalDocumentStatus.cancelled => l10n.fiscalStatusCancelled,
                  FiscalDocumentStatus.pending => l10n.fiscalStatusPending,
                },
                numeric: true,
                size: ColumnSize.S,
                cellBuilder: (context, t) => _CountCell(
                  query: key,
                  type: t,
                  status: status,
                  invoiceCount: value.invoiceCounts[status] ?? 0,
                ),
              ),
            DataTableColumn<FiscalDocumentType>.fitted(
              label: l10n.fiscalTotalColumn,
              numeric: true,
              fitText: (t) => _totalText(d, value, t),
              cellBuilder: (context, t) => _TotalCell(figures: value, type: t),
            ),
          ],
        ),
      AsyncValue(:final error?) when !figures.isLoading => FiscalSectionError(
        key: const Key('fiscal_types_error'),
        error: error,
        onRetry: () => ref.invalidate(documentTypesProvider(key)),
      ),
      _ => const Center(
        key: Key('fiscal_types_loading'),
        child: CircularProgressIndicator(),
      ),
    };
    return Customer360Card(
      key: const Key('fiscal_types_card'),
      title: l10n.analyticsDimensionDocumentType,
      child: child,
    );
  }
}

/// The text of a row's Total, as the server sent it ("—" when it has none).
String _totalText(
  DisplayFormatters d,
  DocumentTypeFigures figures,
  FiscalDocumentType type,
) => switch (type) {
  FiscalDocumentType.invoice => d.currency(figures.invoiceTotal),
  FiscalDocumentType.creditNote => emptyValuePlaceholder,
  FiscalDocumentType.paymentReceipt => d.currency(figures.receiptTotal),
};

class _TotalCell extends ConsumerWidget {
  const _TotalCell({required this.figures, required this.type});

  final DocumentTypeFigures figures;
  final FiscalDocumentType type;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final d = ref.watch(formattersProvider).display;
    final text = Text(
      _totalText(d, figures, type),
      key: Key('fiscal_type_${type.wire}_total'),
    );
    return type == FiscalDocumentType.creditNote
        ? Tooltip(message: l10n.fiscalCreditNoteTotalTooltip, child: text)
        : text;
  }
}

/// One count cell `fiscal_type_<type>_<status>`. Factura's counts are the
/// query's. A credit note's or receipt's stamped and cancelled counts are the
/// drill-down's total for that cell; a failed one shows "—" and retries on
/// tap. Pendientes of those types is never asked for.
class _CountCell extends ConsumerWidget {
  const _CountCell({
    required this.query,
    required this.type,
    required this.status,
    required this.invoiceCount,
  });

  final FiscalSuppliersQuery query;
  final FiscalDocumentType type;
  final FiscalDocumentStatus status;
  final int invoiceCount;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final d = ref.watch(formattersProvider).display;
    final cellKey = Key('fiscal_type_${type.wire}_${status.wire}');

    if (type == FiscalDocumentType.invoice) {
      return Text(d.count(invoiceCount), key: cellKey);
    }
    // simplified: the server's pending-only drill-down fails (mbe-api#399),
    // so Pendientes of these types isn't requested; ask for it when fixed.
    if (status == FiscalDocumentStatus.pending) {
      return Tooltip(
        message: l10n.fiscalPendingTooltip,
        child: Text(emptyValuePlaceholder, key: cellKey),
      );
    }
    final count = ref.watch(documentCountProvider(query, type, status));
    return switch (count) {
      AsyncValue(:final value?) when !count.isLoading => Text(
        d.count(value),
        key: cellKey,
      ),
      AsyncValue(hasError: true) when !count.isLoading => Tooltip(
        message: l10n.fiscalCountFailed,
        child: InkWell(
          key: Key('fiscal_type_${type.wire}_${status.wire}_retry'),
          onTap: () =>
              ref.invalidate(documentCountProvider(query, type, status)),
          child: Text(emptyValuePlaceholder, key: cellKey),
        ),
      ),
      _ => SizedBox.square(
        dimension: 14,
        child: CircularProgressIndicator(key: cellKey, strokeWidth: 2),
      ),
    };
  }
}
