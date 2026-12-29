import 'package:mbe_ui/features/inventory/domain/entities/kardex.dart';

/// One analytics kardex row, as the server sends it. [withCost] sends the
/// running `value` and the `movement_value` (null when null); without it
/// neither key is sent.
Map<String, Object?> kardexRowJson({
  String date = '2026-11-10T09:30:00',
  int movementType = 4,
  String source = 'warehouse_receipt',
  int reference = 57,
  int? documentId = 57,
  String? folio,
  String quantity = '5.0000',
  String balance = '15.0000',
  bool withCost = true,
  String? value = '138.00',
  String? movementValue = '46.00',
}) => {
  'date': date,
  'movement_type': movementType,
  'source': source,
  'reference': reference,
  'document_id': documentId,
  'folio': folio,
  'quantity': quantity,
  'balance': balance,
  if (withCost) 'value': value,
  if (withCost) 'movement_value': movementValue,
};

/// A kardex page, as the server sends it: opening 10, one receipt of 5 and
/// closing 15. [total] is the whole range's row count, so a two-page kardex
/// is a first page with [total] above its rows.
Map<String, Object?> kardexResponseJson({
  List<Map<String, Object?>>? rows,
  int? total,
  String opening = '10.0000',
  String closing = '15.0000',
  bool withCost = true,
  String? unitCost = '9.20',
  String unitsIn = '5.0000',
  String unitsOut = '0.0000',
  String? openingValue = '92.00',
  String? closingValue = '138.00',
}) {
  final items = rows ?? [kardexRowJson(withCost: withCost)];
  return {
    'as_of': '2026-12-17T10:00:00Z',
    'product': 7,
    'warehouse': 3,
    'warehouse_name': 'Almacén 3',
    'start': '2026-10-19',
    'end': '2026-11-17',
    'opening': opening,
    if (withCost) 'unit_cost': unitCost,
    'rows': items,
    'total': total ?? items.length,
    'closing': closing,
    'units_in': unitsIn,
    'units_out': unitsOut,
    if (withCost) 'opening_value': openingValue,
    if (withCost) 'closing_value': closingValue,
  };
}

/// A domain kardex entry: a receipt of 5 unless overridden.
KardexEntry aKardexEntry({
  DateTime? date,
  int movementType = 4,
  int? documentId = 57,
  String? folio,
  int reference = 57,
  String quantity = '5.0000',
  String balance = '15.0000',
  String? balanceValue = '138.00',
  String? movementValue = '46.00',
}) => KardexEntry(
  date: date ?? DateTime(2026, 11, 10, 9, 30),
  movementType: movementType,
  documentId: documentId,
  folio: folio,
  reference: reference,
  quantity: quantity,
  balance: balance,
  balanceValue: balanceValue,
  movementValue: movementValue,
);

/// A domain kardex page: one receipt of 5 (none out), opening 10, closing 15.
KardexPage aKardexPage({
  List<KardexEntry>? rows,
  int? total,
  int pageIndex = 0,
  String opening = '10.0000',
  String closing = '15.0000',
  String? unitCost = '9.20',
  String unitsIn = '5.0000',
  String unitsOut = '0.0000',
  String? openingValue = '92.00',
  String? closingValue = '138.00',
}) {
  final entries = rows ?? [aKardexEntry()];
  return KardexPage(
    asOf: DateTime(2026, 12, 17, 10),
    warehouseName: 'Almacén 3',
    opening: opening,
    closing: closing,
    unitsIn: unitsIn,
    unitsOut: unitsOut,
    openingValue: openingValue,
    closingValue: closingValue,
    total: total ?? entries.length,
    pageIndex: pageIndex,
    rows: entries,
    unitCost: unitCost,
  );
}
