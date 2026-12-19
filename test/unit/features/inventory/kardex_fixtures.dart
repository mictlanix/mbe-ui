import 'package:mbe_ui/features/inventory/domain/entities/kardex.dart';

/// One analytics kardex row, as the server sends it. [withCost] sends the
/// running `value` (null when [value] is null); without it the key is not
/// sent.
Map<String, Object?> kardexRowJson({
  String date = '2026-11-10T09:30:00',
  int movementType = 4,
  String source = 'warehouse_receipt',
  int reference = 57,
  int? documentId = 57,
  String quantity = '5.0000',
  String balance = '15.0000',
  bool withCost = true,
  String? value = '138.00',
}) => {
  'date': date,
  'movement_type': movementType,
  'source': source,
  'reference': reference,
  'document_id': documentId,
  'quantity': quantity,
  'balance': balance,
  if (withCost) 'value': value,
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
    // Required since mbe-api#387; the app reads its totals from the
    // movements detail, so these only need to parse.
    'units_in': '5.0000',
    'units_out': '0.0000',
  };
}

/// The movements detail's answer: only its sums matter.
Map<String, Object?> movementsDetailJson({
  String unitsIn = '5.0000',
  String unitsOut = '0.0000',
}) => {
  'as_of': '2026-12-17T10:00:00Z',
  'items': <Object>[],
  'total': 1,
  'sums': {'units_in': unitsIn, 'units_out': unitsOut},
};

/// A domain kardex entry: a receipt of 5 unless overridden.
KardexEntry aKardexEntry({
  DateTime? date,
  int movementType = 4,
  int? documentId = 57,
  int reference = 57,
  String quantity = '5.0000',
  String balance = '15.0000',
  String? balanceValue = '138.00',
}) => KardexEntry(
  date: date ?? DateTime(2026, 11, 10, 9, 30),
  movementType: movementType,
  documentId: documentId,
  reference: reference,
  quantity: quantity,
  balance: balance,
  balanceValue: balanceValue,
);

/// A domain kardex page: one receipt, opening 10, closing 15.
KardexPage aKardexPage({
  List<KardexEntry>? rows,
  int? total,
  int pageIndex = 0,
  String opening = '10.0000',
  String closing = '15.0000',
  String? unitCost = '9.20',
}) {
  final entries = rows ?? [aKardexEntry()];
  return KardexPage(
    asOf: DateTime(2026, 12, 17, 10),
    warehouseName: 'Almacén 3',
    opening: opening,
    closing: closing,
    total: total ?? entries.length,
    pageIndex: pageIndex,
    rows: entries,
    unitCost: unitCost,
  );
}

/// The range's totals: 5 in, none out.
KardexTotals aKardexTotals({
  String? unitsIn = '5.0000',
  String? unitsOut = '0.0000',
}) => KardexTotals(unitsIn: unitsIn, unitsOut: unitsOut);
