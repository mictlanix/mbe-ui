import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/access/access_right.dart';
import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/domain/payment_method.dart';
import 'package:mbe_ui/core/formatting/entity_ref.dart';
import 'package:mbe_ui/features/analytics/domain/detail_query.dart' show wireOf;
import 'package:mbe_ui/features/analytics/domain/explore_result.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_labels.dart';
import 'package:mbe_ui/features/catalog/data/customer_repository_impl.dart';
import 'package:mbe_ui/features/catalog/data/employee_repository_impl.dart';
import 'package:mbe_ui/features/catalog/data/facility_repository_impl.dart';
import 'package:mbe_ui/features/catalog/data/label_repository_impl.dart';
import 'package:mbe_ui/features/catalog/data/product_repository_impl.dart';
import 'package:mbe_ui/features/catalog/data/supplier_repository_impl.dart';
import 'package:mbe_ui/features/catalog/data/warehouse_repository_impl.dart';
import 'package:mbe_ui/features/commissions/presentation/shared/commission_lookups.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// Whether this user may list [dimension]'s values, to pick one or to read
/// its name. With [commissions] the labels are the commission labels.
bool canListFilterValues(
  AccessControlService access,
  api.DimensionKey dimension, {
  bool commissions = false,
}) => switch (dimension) {
  // Customers (2) read: the picker lists the customer catalog.
  api.DimensionKey.customer => access.can(
    SystemObject.customers,
    AccessRight.read,
  ),
  // Employees (6) read, or an administrator: it lists salespeople.
  api.DimensionKey.salesperson =>
    access.isAdministrator ||
        access.can(SystemObject.employees, AccessRight.read),
  // Products (0) read: it lists the product catalog.
  api.DimensionKey.product => access.can(
    SystemObject.products,
    AccessRight.read,
  ),
  // Suppliers (3) read: it lists the supplier catalog.
  api.DimensionKey.supplier => access.can(
    SystemObject.suppliers,
    AccessRight.read,
  ),
  // Warehouses (4) read, as the inventory screens (071).
  api.DimensionKey.warehouse => access.can(
    SystemObject.warehouses,
    AccessRight.read,
  ),
  // Labels (1) read: it lists every label. Commissions (112) read for the
  // commission labels.
  api.DimensionKey.label => access.can(
    commissions ? SystemObject.commissionsBySalesPerson : SystemObject.labels,
    AccessRight.read,
  ),
  // A fixed list in the app: no right needed.
  api.DimensionKey.paymentMethod => true,
  _ => false,
};

/// The record a dimension's value identifies, null for one without a record.
EntityKind? _entityKind(api.DimensionKey dimension) => switch (dimension) {
  api.DimensionKey.facility => EntityKind.facility,
  api.DimensionKey.salesperson => EntityKind.employee,
  api.DimensionKey.warehouse => EntityKind.warehouse,
  api.DimensionKey.customer => EntityKind.customer,
  api.DimensionKey.product => EntityKind.product,
  api.DimensionKey.supplier => EntityKind.supplier,
  api.DimensionKey.label => EntityKind.label,
  _ => null,
};

/// A filter value's name when only its id is known: the name read by id (only
/// with the catalog's right, so no request is refused), else the record's
/// kind and number. Watches the name, so call it from a build.
///
/// [commissions] says the value belongs to commissions, whose labels are
/// another catalog than the products' with overlapping ids (#626).
String filterValueName(
  AppLocalizations l10n,
  WidgetRef ref,
  api.DimensionKey dimension,
  String value, {
  bool commissions = false,
}) {
  if (dimension == api.DimensionKey.paymentMethod) {
    final code = int.tryParse(value);
    return code == null ? value : paymentMethodLabel(l10n, code);
  }
  final id = int.tryParse(value);
  final kind = _entityKind(dimension);
  // Brand, model and the other dimensions without a record: the value is
  // the name.
  if (id == null || kind == null) return value;
  final access = ref.watch(accessControlProvider);
  final canRead = dimension == api.DimensionKey.facility
      // Facilities (29) read, as Tablero's branch picker.
      ? access.isAdministrator ||
            access.can(SystemObject.facilities, AccessRight.read)
      : canListFilterValues(access, dimension, commissions: commissions);
  final String? name = !canRead
      ? null
      : switch (dimension) {
          api.DimensionKey.facility =>
            ref.watch(facilityDisplayNameProvider(id)).value,
          api.DimensionKey.salesperson =>
            ref.watch(employeeDisplayNameProvider(id)).value,
          api.DimensionKey.warehouse =>
            ref.watch(warehouseDisplayNameProvider(id)).value,
          api.DimensionKey.customer =>
            ref.watch(customerDisplayNameProvider(id)).value,
          api.DimensionKey.product =>
            ref.watch(productByIdProvider(id)).value?.name,
          api.DimensionKey.supplier =>
            ref.watch(supplierDisplayNameProvider(id)).value,
          api.DimensionKey.label when commissions =>
            ref
                .watch(commissionLabelsProvider)
                .value
                ?.where((l) => l.id == id)
                .firstOrNull
                ?.name,
          api.DimensionKey.label =>
            ref
                .watch(allLabelsProvider)
                .value
                ?.where((l) => l.labelId == id)
                .firstOrNull
                ?.name,
          _ => null,
        };
  return name ?? entityRef(l10n, kind, id);
}

/// Whether [value]'s text says what it is without its dimension: a record,
/// brand, model or payment method.
bool _isNamed(api.DimensionKey dimension, String value) =>
    value.isNotEmpty &&
    (_entityKind(dimension) != null ||
        dimension == api.DimensionKey.brand ||
        dimension == api.DimensionKey.model ||
        dimension == api.DimensionKey.paymentMethod);

/// A filter's value alone: [name] when it is already known, the name read by
/// id, or the dimension's own text for the value.
String filterValueText(
  AppLocalizations l10n,
  WidgetRef ref,
  api.DimensionKey dimension,
  String value, {
  String? name,
  bool commissions = false,
}) {
  if (_isNamed(dimension, value)) {
    return name ??
        filterValueName(l10n, ref, dimension, value, commissions: commissions);
  }
  return rowKeyLabel(
    l10n,
    RowKey(
      dimension: dimension,
      value: value.isEmpty ? null : value,
      label: value,
    ),
  );
}

/// A filter as a scope line names it: a record, brand, model or payment
/// method by its name alone, anything else with its dimension, since "3" or
/// "Sin valor" says nothing on its own.
String filterScopeText(
  AppLocalizations l10n,
  WidgetRef ref,
  api.DimensionKey dimension,
  String value, {
  String? name,
  bool commissions = false,
}) {
  final text = filterValueText(
    l10n,
    ref,
    dimension,
    value,
    name: name,
    commissions: commissions,
  );
  return _isNamed(dimension, value)
      ? text
      : '${dimensionLabel(l10n, wireOf(dimension))}: $text';
}
