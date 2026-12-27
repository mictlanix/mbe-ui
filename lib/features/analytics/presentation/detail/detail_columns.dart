import 'package:data_table_2/data_table_2.dart' show ColumnSize;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/access/access_right.dart';
import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/domain/payment_method.dart';
import 'package:mbe_ui/core/formatting/app_formatters.dart';
import 'package:mbe_ui/core/formatting/entity_ref.dart';
import 'package:mbe_ui/core/widgets/data_table_view.dart';
import 'package:mbe_ui/core/widgets/record_id_text.dart';
import 'package:mbe_ui/features/analytics/data/analytics_mapper.dart'
    show mapReceivableOrderRow;
import 'package:mbe_ui/features/analytics/domain/detail_query.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_labels.dart'
    show agingBucketLabel;
import 'package:mbe_ui/core/widgets/status_chip.dart';
import 'package:mbe_ui/features/catalog/data/employee_repository_impl.dart';
import 'package:mbe_ui/features/catalog/data/facility_repository_impl.dart';
import 'package:mbe_ui/features/catalog/data/warehouse_repository_impl.dart';
import 'package:mbe_ui/features/invoicing/presentation/fiscal_documents_list_screen.dart'
    show fiscalDocumentsPath;
import 'package:mbe_ui/features/inventory/presentation/kardex/kardex_sources.dart'
    show kardexSourceLabel;
import 'package:mbe_ui/features/purchases/presentation/orders/purchase_order_detail_screen.dart'
    show purchaseOrdersPath;
import 'package:mbe_ui/features/sales/presentation/payments/payment_link_providers.dart'
    show orderLinkTargetProvider;
import 'package:mbe_ui/features/sales/presentation/payments/payments_list_screen.dart'
    show paymentsPath;
import 'package:mbe_ui/features/sales/presentation/refunds/refunds_list_screen.dart'
    show refundsPath;
import 'package:mbe_ui/l10n/app_localizations.dart';

/// The drill-down kinds built: the ones the dashboard's alerts open (research
/// R13 "Scope"), the movements behind Explorar's movement cells (spec 087
/// research R7), and the open credit orders behind receivables figures
/// (spec 088 research R3), and the payments behind Pagos' and Explorar's
/// payments figures (spec 089 research R4), and the commission lines behind
/// the commissions figures (spec 090 research R8), and the fiscal documents,
/// unbilled sales lines and purchase lines behind the fiscal and purchases
/// figures (spec 091 research R6). Any other kind shows the not-found state.
const kBuiltDetailKinds = {
  api.DetailKind.orders,
  api.DetailKind.lines,
  api.DetailKind.refunds,
  api.DetailKind.stock,
  api.DetailKind.movements,
  api.DetailKind.receivables,
  api.DetailKind.payments,
  api.DetailKind.commissionLines,
  api.DetailKind.invoices,
  api.DetailKind.uninvoicedLines,
  api.DetailKind.purchases,
};

/// What a list's `amount` is: gross sales, before refunds, for orders and
/// their lines (#530); plain "Importe" for the rest.
String detailAmountLabel(AppLocalizations l10n, api.DetailKind kind) =>
    kind == api.DetailKind.orders || kind == api.DetailKind.lines
    ? l10n.analyticsMeasureGrossSales
    : l10n.analyticsDetailAmount;

/// The table's columns for [kind] (research R13). Folio and Fecha are mono
/// and lead; money and quantities are right-aligned and never cut. Costo and
/// Margen appear only when [page]'s sums carry them, and the stock Valor
/// column only when a shown row's figures have `value`. The first column's
/// cell is keyed `analytics_detail_row_<id>`.
List<DataTableColumn<api.AnalyticsDetailItem>> detailColumns({
  required AppLocalizations l10n,
  required AppFormatters fmt,
  required api.DetailKind kind,
  api.DetailFlag? flag,
  required DetailPage page,

  /// Whether the commission lines name their agent: a holder of Commissions
  /// (112) sees every agent's; an agent without it sees only their own, so
  /// the column would say nothing (spec 090 research R8).
  bool showAgent = true,
}) {
  final d = fmt.display;

  DataTableColumn<api.AnalyticsDetailItem> folio() =>
      DataTableColumn<api.AnalyticsDetailItem>(
        label: l10n.analyticsColFolio,
        size: ColumnSize.S,
        cellBuilder: (context, i) {
          final text = i.folio ?? emptyValuePlaceholder;
          return Tooltip(
            message: text,
            child: RecordIdText(
              text,
              key: Key('analytics_detail_row_${i.id}'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          );
        },
      );

  DataTableColumn<api.AnalyticsDetailItem> date() =>
      DataTableColumn<api.AnalyticsDetailItem>.timestamp(
        label: l10n.analyticsColDate,
        text: (i) => d.date(i.date?.toLocal()),
      );

  DataTableColumn<api.AnalyticsDetailItem> money(
    String label,
    String? Function(api.AnalyticsDetailItem) value,
  ) => DataTableColumn<api.AnalyticsDetailItem>.fitted(
    label: label,
    numeric: true,
    fitText: (i) => d.currency(value(i)),
    cellBuilder: (context, i) => Text(d.currency(value(i))),
  );

  DataTableColumn<api.AnalyticsDetailItem> quantity(
    String label,
    String? Function(api.AnalyticsDetailItem) value,
  ) => DataTableColumn<api.AnalyticsDetailItem>.fitted(
    label: label,
    numeric: true,
    fitText: (i) => d.quantity(value(i)),
    cellBuilder: (context, i) => Text(d.quantity(value(i))),
  );

  DataTableColumn<api.AnalyticsDetailItem> facility() =>
      DataTableColumn<api.AnalyticsDetailItem>(
        label: l10n.analyticsBranch,
        size: ColumnSize.S,
        cellBuilder: (context, i) => _FacilityName(id: i.facility),
      );

  DataTableColumn<api.AnalyticsDetailItem> customer() =>
      DataTableColumn<api.AnalyticsDetailItem>.text(
        label: l10n.analyticsColCustomer,
        size: ColumnSize.L,
        text: (i) => i.customerName ?? emptyValuePlaceholder,
      );

  DataTableColumn<api.AnalyticsDetailItem> product({bool first = false}) =>
      DataTableColumn<api.AnalyticsDetailItem>(
        label: l10n.analyticsColProduct,
        size: ColumnSize.L,
        cellBuilder: (context, i) {
          final text = [
            i.productCode,
            i.productName,
          ].whereType<String>().join(' ');
          final shown = text.isEmpty ? emptyValuePlaceholder : text;
          return Tooltip(
            message: shown,
            child: Text(
              shown,
              key: first ? Key('analytics_detail_row_${i.id}') : null,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          );
        },
      );

  DataTableColumn<api.AnalyticsDetailItem> salesperson() =>
      DataTableColumn<api.AnalyticsDetailItem>(
        label: l10n.analyticsColSalesperson,
        size: ColumnSize.M,
        cellBuilder: (context, i) => _EmployeeName(id: i.salesperson),
      );

  final amountLabel = flag == api.DetailFlag.overdue
      ? l10n.analyticsDetailBalance
      : detailAmountLabel(l10n, kind);

  switch (kind) {
    case api.DetailKind.orders:
      return [
        folio(),
        date(),
        facility(),
        customer(),
        salesperson(),
        money(amountLabel, (i) => i.amount),
      ];
    case api.DetailKind.lines:
      return [
        folio(),
        date(),
        product(),
        quantity(l10n.analyticsDetailQuantity, (i) => i.quantity),
        money(amountLabel, (i) => i.amount),
        if (page.showsCost) money(l10n.analyticsDetailCost, (i) => i.cost),
        if (page.showsMargin)
          money(l10n.analyticsDetailMargin, (i) => i.margin),
      ];
    case api.DetailKind.refunds:
      return [
        folio(),
        date(),
        facility(),
        customer(),
        quantity(l10n.analyticsDetailQuantity, (i) => i.quantity),
        money(amountLabel, (i) => i.amount),
      ];
    case api.DetailKind.stock:
      String? figure(api.AnalyticsDetailItem i, String key) =>
          i.figures?.values[key];
      final showsValue = page.page.items.any(
        (i) => i.figures?.values.containsKey('value') ?? false,
      );
      return [
        product(first: true),
        DataTableColumn<api.AnalyticsDetailItem>(
          label: l10n.analyticsColWarehouse,
          size: ColumnSize.M,
          cellBuilder: (context, i) => _WarehouseName(id: i.warehouse),
        ),
        // On hand is a figure; the row's own quantity stands in when the
        // server sends it there instead.
        quantity(
          l10n.analyticsColStockOnHand,
          (i) => i.figures?.values.containsKey('on_hand') ?? false
              ? figure(i, 'on_hand')
              : i.quantity,
        ),
        quantity(
          l10n.analyticsColStockReorderPoint,
          (i) => figure(i, 'reorder_point'),
        ),
        quantity(
          l10n.analyticsColStockSuggested,
          (i) => figure(i, 'suggested'),
        ),
        DataTableColumn<api.AnalyticsDetailItem>.timestamp(
          label: l10n.analyticsColStockLastMovement,
          text: (i) =>
              d.date(DateTime.tryParse(figure(i, 'last_movement') ?? '')),
        ),
        if (showsValue)
          money(l10n.analyticsColStockValue, (i) => figure(i, 'value')),
      ];
    case api.DetailKind.movements:
      return [
        folio(),
        date(),
        // Origen by the movement type's number, never the server's `source`
        // name (§III); a missing or unreadable number is a dash.
        DataTableColumn<api.AnalyticsDetailItem>.text(
          label: l10n.inventoryKardexColumnSource,
          size: ColumnSize.M,
          text: (i) =>
              switch (int.tryParse(i.figures?.values['movement_type'] ?? '')) {
                final type? => kardexSourceLabel(l10n, type),
                null => emptyValuePlaceholder,
              },
        ),
        DataTableColumn<api.AnalyticsDetailItem>(
          label: l10n.analyticsColWarehouse,
          size: ColumnSize.M,
          cellBuilder: (context, i) => _WarehouseName(id: i.warehouse),
        ),
        product(),
        // Signed as the server sends it: negative for an outgoing movement.
        quantity(l10n.analyticsDetailQuantity, (i) => i.quantity),
      ];
    case api.DetailKind.receivables:
      // Spec 088 research R6: the open credit orders, each the server's
      // balance, due date, days past due and range.
      return [
        folio(),
        date(),
        facility(),
        customer(),
        salesperson(),
        money(l10n.receivablesBalance, (i) => i.amount),
        DataTableColumn<api.AnalyticsDetailItem>.timestamp(
          label: l10n.receivablesDetailColDueDate,
          text: (i) => d.date(mapReceivableOrderRow(i).dueDate),
        ),
        DataTableColumn<api.AnalyticsDetailItem>.fitted(
          label: l10n.receivablesDetailColDaysOverdue,
          numeric: true,
          fitText: (i) => _days(fmt, i),
          cellBuilder: (context, i) => Text(_days(fmt, i)),
        ),
        DataTableColumn<api.AnalyticsDetailItem>.text(
          label: l10n.receivablesDetailColRange,
          size: ColumnSize.S,
          text: (i) => switch (mapReceivableOrderRow(i).bucket) {
            final b? => agingBucketLabel(l10n, b),
            null => emptyValuePlaceholder,
          },
        ),
      ];
    case api.DetailKind.payments:
      // Spec 089: the payments behind a Pagos or Explorar figure. The method
      // by its code, never the server's label (§III).
      return [
        folio(),
        date(),
        customer(),
        DataTableColumn<api.AnalyticsDetailItem>.text(
          label: l10n.paymentsColumnMethod,
          size: ColumnSize.M,
          text: (i) => switch (i.paymentMethod) {
            final code? => paymentMethodLabel(l10n, code),
            null => emptyValuePlaceholder,
          },
        ),
        facility(),
        money(l10n.analyticsDetailAmount, (i) => i.amount),
      ];
    case api.DetailKind.commissionLines:
      // Spec 090: the lines behind a commission figure. Values are the
      // server's: the commission is the row's `amount`, the rest are in its
      // figures. A refund keeps its negative amounts.
      String? figure(api.AnalyticsDetailItem i, String key) =>
          i.figures?.values[key];
      return [
        DataTableColumn<api.AnalyticsDetailItem>(
          label: l10n.commissionColumnOrder,
          size: ColumnSize.S,
          cellBuilder: (context, i) {
            final text = i.folio ?? emptyValuePlaceholder;
            final refund = figure(i, 'movement') == 'refund';
            return Tooltip(
              message: text,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (refund)
                    Tooltip(
                      message: l10n.commissionRefund,
                      child: const Icon(
                        Icons.undo,
                        size: 16,
                        key: Key('analytics_detail_refund_icon'),
                      ),
                    ),
                  Flexible(
                    child: RecordIdText(
                      text,
                      key: Key('analytics_detail_row_${i.id}'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        DataTableColumn<api.AnalyticsDetailItem>.timestamp(
          label: l10n.commissionColumnPaid,
          text: (i) => d.date(i.date?.toLocal()),
        ),
        if (showAgent)
          DataTableColumn<api.AnalyticsDetailItem>(
            label: l10n.analyticsDetailCommissionAgent,
            size: ColumnSize.M,
            // simplified: the agent's name comes from the employee lookup,
            // one read per id; when the detail carries the name (mbe-api#395), show it and drop the lookup.
            cellBuilder: (context, i) => _EmployeeName(id: i.salesperson),
          ),
        customer(),
        product(),
        DataTableColumn<api.AnalyticsDetailItem>.text(
          label: l10n.commissionColumnLabel,
          size: ColumnSize.M,
          text: (i) => figure(i, 'label_name') ?? l10n.commissionNoLabel,
        ),
        DataTableColumn<api.AnalyticsDetailItem>.text(
          label: l10n.commissionColumnParticipation,
          size: ColumnSize.M,
          text: (i) => figure(i, 'participation_name') ?? emptyValuePlaceholder,
        ),
        money(l10n.commissionColumnBase, (i) => figure(i, 'base')),
        DataTableColumn<api.AnalyticsDetailItem>.fitted(
          label: l10n.commissionColumnRate,
          numeric: true,
          fitText: (i) => d.percent(figure(i, 'rate')),
          cellBuilder: (context, i) => Text(d.percent(figure(i, 'rate'))),
        ),
        money(l10n.commissionColumnCommission, (i) => i.amount),
      ];
    case api.DetailKind.invoices:
      // Spec 091 research R6: the fiscal documents, each figure the server's.
      String? figure(api.AnalyticsDetailItem i, String key) =>
          i.figures?.values[key];
      return [
        folio(),
        date(),
        DataTableColumn<api.AnalyticsDetailItem>.text(
          label: l10n.fiscalDocumentColType,
          size: ColumnSize.M,
          text: (i) => switch (figure(i, 'type')) {
            'invoice' => l10n.fiscalTypeInvoice,
            'credit_note' => l10n.fiscalTypeCreditNote,
            'payment_receipt' => l10n.fiscalTypePaymentReceipt,
            _ => emptyValuePlaceholder,
          },
        ),
        DataTableColumn<api.AnalyticsDetailItem>(
          label: l10n.fiscalDocumentColStatus,
          size: ColumnSize.M,
          cellBuilder: (context, i) =>
              _fiscalStatusChip(l10n, figure(i, 'status')),
        ),
        DataTableColumn<api.AnalyticsDetailItem>(
          label: l10n.fiscalDocumentColIssuer,
          size: ColumnSize.M,
          cellBuilder: (context, i) =>
              _MonoCell(figure(i, 'issuer') ?? emptyValuePlaceholder),
        ),
        customer(),
        DataTableColumn<api.AnalyticsDetailItem>(
          label: l10n.fiscalDocumentFactUuid,
          size: ColumnSize.L,
          cellBuilder: (context, i) =>
              _MonoCell(figure(i, 'uuid') ?? emptyValuePlaceholder),
        ),
        money(l10n.fiscalDocumentTotalSubtotal, (i) => figure(i, 'subtotal')),
        money(l10n.analyticsColVat, (i) => figure(i, 'vat')),
        money(l10n.fiscalDocumentColTotal, (i) => figure(i, 'total')),
      ];
    case api.DetailKind.uninvoicedLines:
      // Spec 091 research R6: the sale lines not yet invoiced.
      String? figure(api.AnalyticsDetailItem i, String key) =>
          i.figures?.values[key];
      return [
        folio(),
        date(),
        customer(),
        product(),
        quantity(l10n.analyticsColSold, (i) => figure(i, 'sold')),
        quantity(
          l10n.analyticsColInvoicedQuantity,
          (i) => figure(i, 'invoiced'),
        ),
        money(l10n.analyticsDetailAmount, (i) => i.amount),
        quantity(l10n.analyticsColDaysToInvoice, (i) => figure(i, 'lag_days')),
      ];
    case api.DetailKind.purchases:
      // Spec 091 research R6: the purchase lines. The supplier's name is the
      // server's (`supplier_name`); a line's price history is its figures.
      String? figure(api.AnalyticsDetailItem i, String key) =>
          i.figures?.values[key];
      return [
        folio(),
        date(),
        DataTableColumn<api.AnalyticsDetailItem>.text(
          label: l10n.fiscalFilterSupplier,
          size: ColumnSize.L,
          text: (i) => figure(i, 'supplier_name') ?? emptyValuePlaceholder,
        ),
        product(),
        quantity(l10n.analyticsDetailQuantity, (i) => i.quantity),
        quantity(l10n.fiscalColReceived, (i) => figure(i, 'received')),
        money(l10n.analyticsColUnitPrice, (i) => figure(i, 'unit_price')),
        money(
          l10n.analyticsColPreviousPrice,
          (i) => figure(i, 'previous_price'),
        ),
        DataTableColumn<api.AnalyticsDetailItem>.fitted(
          label: l10n.analyticsColPriceChange,
          numeric: true,
          fitText: (i) => d.percent(figure(i, 'change_pct')),
          cellBuilder: (context, i) => Text(d.percent(figure(i, 'change_pct'))),
        ),
        money(l10n.analyticsDetailAmount, (i) => i.amount),
      ];
    default:
      return const [];
  }
}

/// A fiscal document's status as the drill-down shows it: the server's
/// `stamped`, `cancelled` or `pending`; anything else is a dash.
Widget _fiscalStatusChip(AppLocalizations l10n, String? status) {
  final (label, tone) = switch (status) {
    'stamped' => (l10n.fiscalRowStamped, StatusTone.success),
    'cancelled' => (l10n.fiscalRowCancelled, StatusTone.error),
    'pending' => (l10n.fiscalRowPending, StatusTone.warning),
    _ => (null, null),
  };
  if (label == null || tone == null) return const Text(emptyValuePlaceholder);
  return StatusChip<String>(
    key: Key('analytics_detail_status_$status'),
    value: status!,
    label: label,
    tone: tone,
  );
}

/// A receivables row's days past due, or a dash when the server sent none.
String _days(AppFormatters fmt, api.AnalyticsDetailItem i) =>
    switch (mapReceivableOrderRow(i).daysPastDue) {
      final n? => fmt.display.count(n),
      null => emptyValuePlaceholder,
    };

/// Whether [kind]'s rows open a document for this user (FR-021): orders,
/// lines and receivables with SalesOrders (7) read, refunds with
/// CustomerRefunds (22) read; stock rows have no document. Without it the
/// table gets no `onRowTap`, so no row shows a hover target.
bool detailRowsOpen(AccessControlService access, api.DetailKind kind) =>
    switch (kind) {
      api.DetailKind.orders ||
      api.DetailKind.lines ||
      api.DetailKind.receivables ||
      // A commission line opens its sales order (spec 090 research R8).
      api.DetailKind.commissionLines => access.can(
        SystemObject.salesOrders,
        AccessRight.read,
      ),
      api.DetailKind.refunds => access.can(
        SystemObject.customerRefunds,
        AccessRight.read,
      ),
      api.DetailKind.payments => access.can(
        SystemObject.customerPayments,
        AccessRight.read,
      ),
      // Spec 091: a fiscal document, a sales order (the unbilled line's) and
      // a purchase order, each with its own read right.
      api.DetailKind.invoices => access.can(
        SystemObject.fiscalDocuments,
        AccessRight.read,
      ),
      api.DetailKind.uninvoicedLines => access.can(
        SystemObject.salesOrders,
        AccessRight.read,
      ),
      api.DetailKind.purchases => access.can(
        SystemObject.purchasesOrders,
        AccessRight.read,
      ),
      _ => false,
    };

/// Where a drill-down row opens, or null (research R13 "Row tap"):
/// - orders, lines and receivables: [orderLinkTargetProvider] of the order,
///   which picks Pedidos or the register and is null without the right to
///   either;
/// - refunds: `/sales/refunds/<id>` with CustomerRefunds (22) read;
/// - stock, and any other kind: none.
final detailRowTargetProvider =
    FutureProvider.family<String?, api.AnalyticsDetailItem>((ref, item) async {
      switch (item.kind) {
        case api.DetailKind.orders ||
            api.DetailKind.lines ||
            api.DetailKind.receivables ||
            api.DetailKind.commissionLines:
          // A line's `id` is the line; its order is `document_id`. An order
          // or a receivable is the order itself.
          final orderId =
              item.documentId ??
              (item.kind == api.DetailKind.lines ||
                      item.kind == api.DetailKind.commissionLines
                  ? null
                  : item.id);
          if (orderId == null) return null;
          return ref.watch(orderLinkTargetProvider(orderId).future);
        case api.DetailKind.refunds:
          return ref
                  .watch(accessControlProvider)
                  .can(SystemObject.customerRefunds, AccessRight.read)
              ? '$refundsPath/${item.id}'
              : null;
        // Spec 089: the payment's own screen, with CustomerPayments (8)
        // read. `document_id` is the payment; `id` stands in without it.
        case api.DetailKind.payments:
          return ref
                  .watch(accessControlProvider)
                  .can(SystemObject.customerPayments, AccessRight.read)
              ? '$paymentsPath/${item.documentId ?? item.id}'
              : null;
        // Spec 091: the fiscal document (`document_id`), with FiscalDocuments
        // (23) read.
        case api.DetailKind.invoices:
          return ref
                  .watch(accessControlProvider)
                  .can(SystemObject.fiscalDocuments, AccessRight.read)
              ? '$fiscalDocumentsPath/${item.documentId ?? item.id}'
              : null;
        // The unbilled line's order is `document_id`.
        case api.DetailKind.uninvoicedLines:
          final orderId = item.documentId;
          if (orderId == null) return null;
          return ref.watch(orderLinkTargetProvider(orderId).future);
        // The purchase line's order is `document_id`, with PurchasesOrders
        // (20) read.
        case api.DetailKind.purchases:
          final orderId = item.documentId;
          if (orderId == null) return null;
          return ref
                  .watch(accessControlProvider)
                  .can(SystemObject.purchasesOrders, AccessRight.read)
              ? '$purchaseOrdersPath/$orderId'
              : null;
        default:
          return null;
      }
    });

/// A facility's name with Facilities (29) read, otherwise (or while it
/// loads, or when it can't be read) "Sucursal #id" through `entityRef`.
class _FacilityName extends ConsumerWidget {
  const _FacilityName({required this.id});

  final int? id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = this.id;
    final l10n = AppLocalizations.of(context)!;
    if (id == null) return const _Cell(emptyValuePlaceholder);
    final canRead = ref
        .watch(accessControlProvider)
        .can(SystemObject.facilities, AccessRight.read);
    final name = canRead
        ? ref.watch(facilityDisplayNameProvider(id)).value
        : null;
    return _Cell(name ?? entityRef(l10n, EntityKind.facility, id));
  }
}

/// A warehouse's name with Warehouses (4) read, otherwise "Almacén #id".
class _WarehouseName extends ConsumerWidget {
  const _WarehouseName({required this.id});

  final int? id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = this.id;
    final l10n = AppLocalizations.of(context)!;
    if (id == null) return const _Cell(emptyValuePlaceholder);
    final canRead = ref
        .watch(accessControlProvider)
        .can(SystemObject.warehouses, AccessRight.read);
    final name = canRead
        ? ref.watch(warehouseDisplayNameProvider(id)).value
        : null;
    return _Cell(name ?? entityRef(l10n, EntityKind.warehouse, id));
  }
}

/// A salesperson's name with Employees (6) read, otherwise "Empleado #id".
class _EmployeeName extends ConsumerWidget {
  const _EmployeeName({required this.id});

  final int? id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = this.id;
    final l10n = AppLocalizations.of(context)!;
    if (id == null) return const _Cell(emptyValuePlaceholder);
    final canRead = ref
        .watch(accessControlProvider)
        .can(SystemObject.employees, AccessRight.read);
    final name = canRead
        ? ref.watch(employeeDisplayNameProvider(id)).value
        : null;
    return _Cell(name ?? entityRef(l10n, EntityKind.employee, id));
  }
}

/// A one-line monospace cell (an RFC, a UUID) with the full value on hover.
class _MonoCell extends StatelessWidget {
  const _MonoCell(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: text,
    child: RecordIdText(text, maxLines: 1, overflow: TextOverflow.ellipsis),
  );
}

/// A one-line text cell with the full value on hover.
class _Cell extends StatelessWidget {
  const _Cell(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: text,
    child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis),
  );
}
