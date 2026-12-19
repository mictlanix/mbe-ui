import 'package:data_table_2/data_table_2.dart' show ColumnSize;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/access/access_right.dart';
import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/core/formatting/app_formatters.dart';
import 'package:mbe_ui/core/formatting/entity_ref.dart';
import 'package:mbe_ui/core/formatting/formatters_provider.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/core/widgets/data_table_view.dart';
import 'package:mbe_ui/features/analytics/domain/analytics_family.dart';
import 'package:mbe_ui/features/analytics/domain/detail_query.dart';
import 'package:mbe_ui/features/analytics/domain/entities/fiscal_suppliers.dart';
import 'package:mbe_ui/features/analytics/domain/fiscal_suppliers_query.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';
import 'package:mbe_ui/features/analytics/presentation/customer360/customer360_sections.dart'
    show Customer360Card;
import 'package:mbe_ui/features/analytics/presentation/fiscal/fiscal_section_error.dart';
import 'package:mbe_ui/features/analytics/presentation/fiscal/fiscal_suppliers_providers.dart';
import 'package:mbe_ui/features/catalog/data/supplier_repository_impl.dart'
    show supplierDisplayNameProvider;
import 'package:mbe_ui/l10n/app_localizations.dart';

String purchasesGroupLabel(AppLocalizations l10n, PurchasesGroupBy group) =>
    switch (group) {
      PurchasesGroupBy.supplier => l10n.fiscalFilterSupplier,
      PurchasesGroupBy.product => l10n.fiscalFilterProduct,
      PurchasesGroupBy.month => l10n.fiscalGroupMonth,
    };

/// What a table line is: a received row, the server's Otros row or the Total.
enum _LineKind { regular, others, total }

class _Line {
  const _Line(this.kind, this.row);

  final _LineKind kind;
  final PurchasesRow row;

  bool get isSummary => kind != _LineKind.regular;

  /// The id the cells' keys carry: the row's value, `others` or `total`.
  String get id => switch (kind) {
    _LineKind.regular => row.value ?? '',
    _LineKind.others => 'others',
    _LineKind.total => 'total',
  };
}

/// Compras por proveedor (spec 091 US3, contracts/ui-contract.md): purchases
/// grouped by supplier, product or month for the period and branch in
/// [query], with the server's figures and its total row. Its own loading and
/// failure states, so Facturación keeps showing. Built only for a user with
/// the purchases family (20 or 75).
class PurchasesSection extends ConsumerWidget {
  const PurchasesSection({
    super.key,
    required this.query,
    required this.onGroupBy,
  });

  final FiscalSuppliersQuery query;
  final ValueChanged<PurchasesGroupBy> onGroupBy;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final spacing = theme.spacing;
    final cost = holdsCost(ref.watch(accessControlProvider));
    final key = query.purchasesKey;
    final table = ref.watch(purchasesTableProvider(key, cost));

    return Column(
      key: const Key('fiscal_purchases'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: spacing.fieldGapVertical,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.fiscalPurchasesTitle,
                style: theme.textTheme.titleLarge,
              ),
            ),
            TextButton.icon(
              key: const Key('fiscal_purchases_explore'),
              icon: const Icon(Icons.open_in_new),
              label: Text(l10n.fiscalOpenExplore),
              onPressed: () => context.push(
                query
                    .purchasesExplore(cost: cost)
                    .toQuery()
                    .toUri(analyticsExplorePath)
                    .toString(),
              ),
            ),
          ],
        ),
        _GroupBy(group: query.groupBy, onChanged: onGroupBy),
        switch (table) {
          AsyncValue(:final value?) when !table.isLoading => _PurchasesTable(
            query: key,
            table: value,
          ),
          AsyncValue(:final error?) when !table.isLoading => FiscalSectionError(
            key: const Key('fiscal_purchases_error'),
            error: error,
            onRetry: () => ref.invalidate(purchasesTableProvider(key, cost)),
          ),
          _ => const Center(
            key: Key('fiscal_purchases_loading'),
            child: CircularProgressIndicator(),
          ),
        },
        if (!query.canAskSalePrice)
          Text(
            l10n.fiscalSupplierCaption,
            key: const Key('fiscal_supplier_caption'),
            style: theme.textTheme.bodySmall,
          ),
        Text(
          l10n.fiscalPurchasesNote,
          key: const Key('fiscal_purchases_note'),
          style: theme.textTheme.bodySmall,
        ),
      ],
    );
  }
}

/// Agrupar por: Proveedor, Producto or Mes, the choice kept in the address.
class _GroupBy extends StatelessWidget {
  const _GroupBy({required this.group, required this.onChanged});

  final PurchasesGroupBy group;
  final ValueChanged<PurchasesGroupBy> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: theme.spacing.xs,
      children: [
        Text(l10n.analyticsExploreGroupBy, style: theme.textTheme.labelLarge),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SegmentedButton<PurchasesGroupBy>(
            key: const Key('fiscal_group'),
            showSelectedIcon: false,
            segments: [
              for (final g in PurchasesGroupBy.values)
                ButtonSegment(
                  value: g,
                  label: Text(
                    purchasesGroupLabel(l10n, g),
                    key: Key('fiscal_group_${g.name}'),
                  ),
                ),
            ],
            selected: {group},
            onSelectionChanged: (s) => onChanged(s.first),
          ),
        ),
      ],
    );
  }
}

/// The table: the grouping's first column, then Compras, Órdenes, Pedido,
/// Recibido and P. compra prom., and P. venta prom. and Diferencia where the
/// server was asked for them (by product or month; the difference only with
/// the cost privilege). Every figure is the server's; the last row is its
/// total.
class _PurchasesTable extends ConsumerWidget {
  const _PurchasesTable({required this.query, required this.table});

  final FiscalSuppliersQuery query;
  final PurchasesTable table;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final fmt = ref.watch(formattersProvider);
    final d = fmt.display;
    final access = ref.watch(accessControlProvider);
    final group = query.groupBy;

    if (table.rows.isEmpty) {
      return Customer360Card(
        title: purchasesGroupLabel(l10n, group),
        child: Text(
          l10n.fiscalPurchasesEmpty,
          key: const Key('fiscal_purchases_empty'),
        ),
      );
    }

    final others = table.others;
    final lines = [
      for (final r in table.rows) _Line(_LineKind.regular, r),
      if (others != null) _Line(_LineKind.others, others),
      _Line(_LineKind.total, table.totals),
    ];

    final cellStyle =
        theme.dataTableTheme.dataTextStyle ?? theme.textTheme.bodyMedium;
    final boldCell = cellStyle?.copyWith(fontWeight: FontWeight.bold);

    Widget bold(_Line line, Widget child) => line.isSummary
        ? DefaultTextStyle.merge(
            style: const TextStyle(fontWeight: FontWeight.bold),
            child: child,
          )
        : child;

    /// The Compras cell opens the purchase lines behind the row, for the
    /// period and branch: only for a received row, a non-zero figure and a
    /// user who may open the kind.
    VoidCallback? tapFor(_Line line) {
      if (line.isSummary || line.row.value == null) return null;
      if (!canOpenDetail(access, api.DetailKind.purchases)) return null;
      if ((num.tryParse(line.row.purchases ?? '') ?? 0) == 0) return null;
      final target = _rowTarget(query, group, line.row.value!);
      if (target == null) return null;
      return () => context.push(target.toUri(analyticsDetailPath).toString());
    }

    DataTableColumn<_Line> figure(
      String name,
      String label,
      String Function(PurchasesRow r) text, {
      bool tappable = false,
    }) => DataTableColumn<_Line>(
      label: label,
      numeric: true,
      // As wide as its widest shown figure, measured bold, so none is cut.
      fixedWidth: textColumnWidth(context, [
        for (final l in lines) text(l.row),
        label,
      ], style: boldCell),
      cellBuilder: (context, line) {
        final onTap = tappable ? tapFor(line) : null;
        final cell = Text(
          text(line.row),
          key: Key('fiscal_purchases_${line.id}_$name'),
          softWrap: false,
          maxLines: 1,
          style: onTap == null
              ? null
              : TextStyle(color: theme.colorScheme.primary),
        );
        return bold(
          line,
          onTap == null ? cell : InkWell(onTap: onTap, child: cell),
        );
      },
    );

    return Customer360Card(
      title: purchasesGroupLabel(l10n, group),
      child: DataTableView<_Line>(
        key: const Key('fiscal_purchases_table'),
        shrinkWrap: true,
        margin: EdgeInsets.zero,
        rows: lines,
        columns: [
          DataTableColumn<_Line>(
            label: purchasesGroupLabel(l10n, group),
            size: ColumnSize.L,
            cellBuilder: (context, line) =>
                bold(line, _FirstCell(group: group, line: line, fmt: fmt)),
          ),
          figure(
            'amount',
            l10n.fiscalColPurchases,
            (r) => d.currency(r.purchases),
            tappable: true,
          ),
          figure(
            'orders',
            l10n.fiscalColOrders,
            (r) =>
                r.orders == null ? emptyValuePlaceholder : d.count(r.orders!),
          ),
          figure(
            'ordered',
            l10n.fiscalColOrdered,
            (r) => d.quantity(r.ordered),
          ),
          figure(
            'received',
            l10n.fiscalColReceived,
            (r) => d.quantity(r.received),
          ),
          figure(
            'avg_purchase',
            l10n.fiscalColAvgPurchase,
            (r) => d.currency(r.avgPurchasePrice),
          ),
          if (table.hasSalePrice)
            figure(
              'avg_sale',
              l10n.fiscalColAvgSale,
              (r) => d.currency(r.avgSalePrice),
            ),
          if (table.hasSpread)
            figure(
              'spread',
              l10n.fiscalColSpread,
              (r) => d.percent(r.spreadPct),
            ),
        ],
      ),
    );
  }
}

/// The first column: the supplier's name, the product's label or the month,
/// and Otros or Total on a summary row. The cell is keyed by the row.
class _FirstCell extends ConsumerWidget {
  const _FirstCell({
    required this.group,
    required this.line,
    required this.fmt,
  });

  final PurchasesGroupBy group;
  final _Line line;
  final AppFormatters fmt;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final key = Key(
      line.kind == _LineKind.total
          ? 'fiscal_purchases_total'
          : 'fiscal_purchases_row_${line.id}',
    );
    final text = switch (line.kind) {
      _LineKind.total => l10n.fiscalPurchasesTotal,
      _LineKind.others => l10n.analyticsOthers,
      _LineKind.regular => switch (group) {
        PurchasesGroupBy.supplier => _supplierName(l10n, ref, line.row),
        PurchasesGroupBy.product => line.row.label ?? line.row.value ?? '',
        PurchasesGroupBy.month => _monthName(fmt, line.row),
      },
    };
    return Tooltip(
      message: text,
      child: Text(text, key: key, maxLines: 1, overflow: TextOverflow.ellipsis),
    );
  }
}

/// A supplier row's name. The server labels these rows with the id.
// simplified: the name comes from the supplier lookup with Suppliers (3)
// read, else "Proveedor #id"; when the server sends names (mbe-api#399),
// show its label and drop the lookup.
String _supplierName(AppLocalizations l10n, WidgetRef ref, PurchasesRow row) {
  final id = int.tryParse(row.value ?? '');
  if (id == null) return row.label ?? row.value ?? emptyValuePlaceholder;
  final canRead = ref
      .watch(accessControlProvider)
      .can(SystemObject.suppliers, AccessRight.read);
  final name = canRead
      ? ref.watch(supplierDisplayNameProvider(id)).value
      : null;
  return name ?? entityRef(l10n, EntityKind.supplier, id);
}

/// A month row's name: the server's key is the month's first day.
String _monthName(AppFormatters fmt, PurchasesRow row) {
  final first = DateTime.tryParse(row.value ?? '');
  if (first == null) return row.label ?? emptyValuePlaceholder;
  return fmt.display.monthYear(first.year, first.month, capitalize: true);
}

/// The purchase lines behind a received row: its supplier or product, or the
/// month's days inside the period. Null when a month's key is unreadable.
DetailQuery? _rowTarget(
  FiscalSuppliersQuery query,
  PurchasesGroupBy group,
  String value,
) => switch (group) {
  PurchasesGroupBy.supplier => query.purchasesDetail(
    extra: [(dimension: api.DimensionKey.supplier, value: value)],
  ),
  PurchasesGroupBy.product => query.purchasesDetail(
    extra: [(dimension: api.DimensionKey.product, value: value)],
  ),
  PurchasesGroupBy.month => _monthTarget(query, value),
};

DetailQuery? _monthTarget(FiscalSuppliersQuery query, String value) {
  final first = DateTime.tryParse(value);
  if (first == null) return null;
  final last = DateTime(first.year, first.month + 1, 0);
  return query.purchasesDetail(
    from: first.isAfter(query.start) ? first : query.start,
    to: last.isBefore(query.end) ? last : query.end,
  );
}
