import 'package:mbe_ui/l10n/app_localizations.dart';

/// The kinds of related record a screen can name only by number.
enum EntityKind {
  warehouse,
  facility,
  supplier,
  customer,
  employee,
  product,
  label,
  expense,
  paymentMethod,
  vehicle,
  vehicleOperator,
  contact,
  address,
}

/// What a screen shows for a related record whose name it can't read (no
/// catalog right, a deleted record, a failed request): its kind and number,
/// "Warehouse #12" / "Almacén #12", never a bare "#12" (#429).
///
/// Not for a document's own number (a folio, "Draft #12", a sales order or
/// cash session referenced by number): there the number is the name.
String entityRef(AppLocalizations l10n, EntityKind kind, int id) =>
    l10n.entityRefLabel(kind.name, '$id');
