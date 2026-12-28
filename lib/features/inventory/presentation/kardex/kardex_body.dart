import 'package:data_table_2/data_table_2.dart';
import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/core/formatting/app_formatters.dart';
import 'package:mbe_ui/core/formatting/formatters_provider.dart';
import 'package:mbe_ui/core/layout/breakpoints.dart';
import 'package:mbe_ui/core/widgets/catalog_pagination.dart';
import 'package:mbe_ui/core/widgets/data_table_view.dart';
import 'package:mbe_ui/core/widgets/kpi_tiles.dart';
import 'package:mbe_ui/core/widgets/list_state_views.dart';
import 'package:mbe_ui/features/analytics/domain/analytics_family.dart';
import 'package:mbe_ui/features/analytics/domain/export_job.dart';
import 'package:mbe_ui/features/analytics/presentation/export/export_dialog.dart';
import 'package:mbe_ui/features/inventory/domain/entities/kardex.dart';
import 'package:mbe_ui/features/inventory/presentation/kardex/kardex_controller.dart';
import 'package:mbe_ui/features/inventory/presentation/kardex/kardex_selection.dart';
import 'package:mbe_ui/features/inventory/presentation/kardex/kardex_sources.dart';
import 'package:mbe_ui/features/sales/presentation/payments/payment_link_providers.dart'
    show orderLinkTargetProvider;
import 'package:mbe_ui/l10n/app_localizations.dart';

/// A `ready` selection's kardex (spec 087 US4, contracts/ui-contract.md
/// "Kardex"): the cards, then the page's movements, paged by the server.
/// The page is [kardexPageProvider], which also carries the range's totals.
///
/// With [sliver] (a phone) it builds a sliver for the screen's scroll view:
/// the cards and the table sized to its rows, so the whole screen scrolls
/// and the table scrolls sideways inside itself.
class KardexReadyView extends ConsumerWidget {
  const KardexReadyView({
    super.key,
    required this.selection,
    required this.onPageChanged,
    this.sliver = false,
  });

  final KardexSelection selection;

  final bool sliver;

  /// Called with the 0-based page to show; the screen writes it to the URL.
  final ValueChanged<int> onPageChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final page = ref.watch(kardexPageProvider(selection));

    void retry() => ref.invalidate(kardexPageProvider(selection));

    Widget fill(Widget child) => sliver
        ? SliverFillRemaining(hasScrollBody: false, child: child)
        : child;

    final error = page.error;
    if (error != null) {
      return fill(
        ListFailedView(
          error: toAppError(error),
          retryLabel: l10n.retryButton,
          onRetry: retry,
        ),
      );
    }
    final data = page.value;
    if (data == null || page.isLoading) {
      return fill(const Center(child: CircularProgressIndicator()));
    }
    final body = _KardexBody(
      page: data,
      onPageChanged: onPageChanged,
      shrinkWrap: sliver,
    );
    return sliver ? SliverToBoxAdapter(child: body) : body;
  }
}

/// Exportar… (`kardex_export`): the whole range as a file, through 085's
/// export dialog. Disabled until a page with rows is shown.
class KardexExportButton extends ConsumerWidget {
  const KardexExportButton({
    super.key,
    required this.selection,
    required this.productLabel,
    required this.productCode,
  });

  final KardexSelection selection;

  /// "{code} {name}", or the product's kind and number, for the scope line.
  final String productLabel;

  /// The file name's product part.
  final String productCode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final ready = selection.state == KardexSelectionState.ready;
    final page = ready ? ref.watch(kardexPageProvider(selection)) : null;
    final data = page?.value;
    final VoidCallback? onPressed =
        data == null || page!.isLoading || page.hasError || data.total == 0
        ? null
        : () {
            final fmt = ref.read(formattersProvider);
            showAnalyticsExportDialog(
              context,
              source: KardexExportSource(
                // The whole range: the export ignores the page.
                selection.copyWith(pageIndex: 0).toKardexRequest(),
                productCode: productCode,
              ),
              title: l10n.navInventoryKardex,
              total: data.total,
              scope: [
                productLabel,
                ?data.warehouseName,
                l10n.dateRangeFilterRange(
                  fmt.display.date(selection.from),
                  fmt.display.date(selection.to),
                ),
              ].join(' · '),
            );
          };
    const key = Key('kardex_export');
    if (!LayoutBreakpoints.isExpanded(context)) {
      return IconButton.outlined(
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

/// The cards, then the movements in the server's order.
class _KardexBody extends ConsumerWidget {
  const _KardexBody({
    required this.page,
    required this.onPageChanged,
    required this.shrinkWrap,
  });

  final KardexPage page;
  final ValueChanged<int> onPageChanged;

  /// The table sized to its rows, inside a scrolling screen.
  final bool shrinkWrap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final spacing = theme.spacing;
    final fmt = ref.watch(formattersProvider);
    final access = ref.watch(accessControlProvider);
    // Cost (37, 38 or 39 read, or administrator): the unit cost card and
    // Saldo valor (research R11). Without it the server sends neither.
    final withCost = holdsCost(access);

    // Negative figures stay negative (FR-016).
    String quantity(String? value) => fmt.display.quantity(value);

    // Values at today's cost; an uncosted product shows none, never zero.
    String money(String? value) => switch (value) {
      final v? => fmt.display.currency(v),
      null => l10n.inventoryStockNoCost,
    };

    final cards = [
      (
        Icons.history,
        l10n.inventoryKardexSummaryOpening,
        quantity(page.opening),
        'kardex_opening',
      ),
      (
        Icons.add_circle_outline,
        l10n.inventoryKardexSummaryIn,
        quantity(page.unitsIn),
        'kardex_in',
      ),
      (
        Icons.remove_circle_outline,
        l10n.inventoryKardexSummaryOut,
        quantity(page.unitsOut),
        'kardex_out',
      ),
      (
        Icons.inventory_2_outlined,
        l10n.inventoryKardexSummaryClosing,
        quantity(page.closing),
        'kardex_closing',
      ),
    ];
    // With cost, one paged card: today's unit cost and the range's values
    // at it (research R5, mbe-api#387). An uncosted product says so, never
    // zero.
    final costCards = [
      (
        Icons.sell_outlined,
        l10n.inventoryKardexSummaryUnitCost,
        money(page.unitCost),
        'kardex_unit_cost',
      ),
      (
        Icons.account_balance_wallet_outlined,
        l10n.inventoryKardexSummaryOpeningValue,
        money(page.openingValue),
        'kardex_opening_value',
      ),
      (
        Icons.savings_outlined,
        l10n.inventoryKardexSummaryClosingValue,
        money(page.closingValue),
        'kardex_closing_value',
      ),
    ];

    // A sales order's destination is fetched; its cell watches it, so by the
    // time a row can be tapped it's here.
    String? route(KardexEntry m) {
      final ref0 = _documentRef(m);
      return isKardexSalesOrder(ref0)
          ? ref.read(orderLinkTargetProvider(ref0!.id)).value
          : kardexDocumentRoute(ref0, access);
    }

    final linkStyle = TextStyle(
      color: theme.colorScheme.primary,
      decoration: TextDecoration.underline,
      decorationColor: theme.colorScheme.primary,
    );

    DataTableColumn<KardexEntry> figureColumn(
      String label,
      String Function(KardexEntry m) value,
    ) => DataTableColumn(
      label: label,
      size: ColumnSize.S,
      numeric: true,
      cellBuilder: (context, m) => Text(value(m), textAlign: TextAlign.end),
    );

    DataTableColumn<KardexEntry> moneyColumn(
      String label,
      String? Function(KardexEntry m) value,
    ) {
      String text(KardexEntry m) => switch (value(m)) {
        final v? => fmt.display.currency(v),
        null => '',
      };
      return DataTableColumn.fitted(
        label: label,
        numeric: true,
        fitText: text,
        cellBuilder: (context, m) => Text(text(m), textAlign: TextAlign.end),
      );
    }

    final Widget table = page.total == 0
        ? ListEmptyView(message: l10n.inventoryKardexEmpty)
        : DataTableView<KardexEntry>(
            key: const Key('kardex_table'),
            rows: page.rows,
            shrinkWrap: shrinkWrap,
            pagination: CatalogPage<KardexEntry>(
              items: page.rows,
              total: page.total,
              pageIndex: page.pageIndex,
              pageSize: kardexPageSize,
            ),
            onPageChanged: onPageChanged,
            onRowTap: (m) {
              final target = route(m);
              if (target != null) context.push(target);
            },
            columns: [
              DataTableColumn.timestamp(
                label: l10n.inventoryKardexColumnDate,
                text: (m) => fmt.display.dateTime(m.date),
              ),
              DataTableColumn.text(
                label: l10n.inventoryKardexColumnSource,
                text: (m) => kardexSourceLabel(l10n, m.movementType),
              ),
              // The number alone, always whole: Origen, beside it, says the
              // type (#585).
              DataTableColumn.fitted(
                label: l10n.inventoryKardexColumnDocument,
                fitText: _documentNumber,
                cellBuilder: (context, m) {
                  final number = _documentNumber(m);
                  final label = _documentLabel(l10n, m);
                  if (isKardexSalesOrder(_documentRef(m))) {
                    return _SalesOrderDocumentCell(
                      entry: m,
                      number: number,
                      label: label,
                      linkStyle: linkStyle,
                    );
                  }
                  return route(m) == null
                      ? Text(number, semanticsLabel: label)
                      : Text(
                          number,
                          key: _documentKey(m),
                          semanticsLabel: label,
                          style: linkStyle,
                        );
                },
              ),
              // One of Entrada and Salida is filled per row, unsigned;
              // a zero one is left blank (wireframes).
              figureColumn(
                l10n.inventoryKardexColumnIn,
                (m) => _sign(m) > 0 ? quantity(m.quantity) : '',
              ),
              figureColumn(
                l10n.inventoryKardexColumnOut,
                (m) => _sign(m) < 0
                    ? quantity(m.quantity.replaceFirst('-', ''))
                    : '',
              ),
              figureColumn(
                l10n.inventoryKardexColumnBalance,
                (m) => quantity(m.balance),
              ),
              if (withCost)
                // The running balance at today's cost; empty for an
                // uncosted product, never zero. Fitted: an amount reads whole.
                moneyColumn(
                  l10n.inventoryKardexColumnBalanceValue,
                  (m) => m.balanceValue,
                ),
              if (withCost)
                // The movement at today's cost, signed like the quantity;
                // empty for an uncosted product.
                moneyColumn(
                  l10n.inventoryKardexColumnMovementValue,
                  (m) => m.movementValue,
                ),
            ],
          );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: spacing.fieldGapVertical,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: spacing.cardPadding),
          // A phone wraps the cards two by two (T029).
          child: LayoutBuilder(
            builder: (context, constraints) => KpiTileRow(
              key: const Key('kardex_summary'),
              tileWidth: LayoutBreakpoints.isCompact(context)
                  ? KpiTileRow.twoUpWidth(constraints.maxWidth)
                  : null,
              // A phone gives the paged cost card the whole row, for its
              // arrows and a long amount.
              groupSpan: LayoutBreakpoints.isCompact(context) ? 2 : 1,
              tiles: [
                for (final (icon, label, value, key) in cards)
                  KpiTile(
                    key: Key(key),
                    icon: icon,
                    value: value,
                    label: label,
                  ),
              ],
              group: withCost
                  ? KpiTileGroup(
                      key: const Key('kardex_cost'),
                      previousButtonKey: const Key('kardex_cost_previous'),
                      nextButtonKey: const Key('kardex_cost_next'),
                      tiles: [
                        for (final (icon, label, value, key) in costCards)
                          KpiTile(
                            key: Key(key),
                            icon: icon,
                            value: value,
                            label: label,
                          ),
                      ],
                    )
                  : null,
            ),
          ),
        ),
        if (shrinkWrap) table else Expanded(child: table),
      ],
    );
  }
}

/// A sales order's number: a link once `orderLinkTargetProvider`
/// finds where the user can open it (the register for a register sale, else
/// Pedidos), plain text otherwise (#344).
class _SalesOrderDocumentCell extends ConsumerWidget {
  const _SalesOrderDocumentCell({
    required this.entry,
    required this.number,
    required this.label,
    required this.linkStyle,
  });

  final KardexEntry entry;
  final String number;

  /// What a screen reader says: the type and the number.
  final String label;
  final TextStyle linkStyle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final target = ref.watch(orderLinkTargetProvider(entry.documentId!)).value;
    return target == null
        ? Text(number, semanticsLabel: label)
        : Text(
            number,
            key: _documentKey(entry),
            semanticsLabel: label,
            style: linkStyle,
          );
  }
}

/// The row's document, for a link: its type and id (research R4). No id, no
/// link.
KardexDocumentRef? _documentRef(KardexEntry m) => switch (m.documentId) {
  final id? => KardexDocumentRef(type: m.movementType, id: id),
  null => null,
};

Key _documentKey(KardexEntry m) =>
    Key('kardex_doc_${m.movementType}_${m.documentId}');

/// The document's number, else the row's reference when it has one, else "—".
String _documentNumber(KardexEntry m) =>
    (m.documentId ?? (m.reference != 0 ? m.reference : null))?.toString() ??
    emptyValuePlaceholder;

/// "{tipo} {número}", what a screen reader says for the number.
String _documentLabel(AppLocalizations l10n, KardexEntry m) {
  final number = _documentNumber(m);
  return number == emptyValuePlaceholder
      ? number
      : l10n.inventoryKardexDocumentRef(
          kardexSourceLabel(l10n, m.movementType),
          number,
        );
}

/// The movement's direction: 1 in, -1 out, 0 neither.
int _sign(KardexEntry m) =>
    (Decimal.tryParse(m.quantity) ?? Decimal.zero).compareTo(Decimal.zero);
